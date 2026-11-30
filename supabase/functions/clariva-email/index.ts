import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "https://proideacodestudio.github.io",
  "Access-Control-Allow-Headers": "content-type, x-clariva-email-secret",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);

  const expectedSecret = Deno.env.get("CLARIVA_EMAIL_DISPATCH_SECRET") || "";
  const suppliedSecret = req.headers.get("x-clariva-email-secret") || "";
  if (!expectedSecret || suppliedSecret.length !== expectedSecret.length) {
    return json({ error: "Unauthorized" }, 401);
  }
  const [expectedHash, suppliedHash] = await Promise.all([
    crypto.subtle.digest("SHA-256", new TextEncoder().encode(expectedSecret)),
    crypto.subtle.digest("SHA-256", new TextEncoder().encode(suppliedSecret)),
  ]);
  const a = new Uint8Array(expectedHash), b = new Uint8Array(suppliedHash);
  let mismatch = 0;
  for (let i = 0; i < a.length; i++) mismatch |= a[i] ^ b[i];
  if (mismatch !== 0) return json({ error: "Unauthorized" }, 401);

  let payload: { action?: string } = {};
  try { payload = await req.json(); } catch { return json({ error: "Invalid JSON" }, 400); }
  if (payload.action !== "dispatch_pending") return json({ error: "Unsupported action" }, 400);

  const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const resendApiKey = Deno.env.get("RESEND_API_KEY") || "";
  const fromEmail = Deno.env.get("CLARIVA_FROM_EMAIL") || "";
  if (!supabaseUrl || !serviceRoleKey) return json({ error: "Server configuration incomplete" }, 500);
  if (!resendApiKey || !fromEmail) return json({ accepted: false, reason: "Email provider is not configured" }, 503);

  const admin = createClient(supabaseUrl, serviceRoleKey, { auth: { persistSession: false, autoRefreshToken: false } });
  // Recover claims abandoned by a crashed worker. Resend idempotency keys prevent duplicate delivery
  // if the previous attempt reached Resend but failed before the outbox status update.
  await admin.from("clariva_email_outbox")
    .update({ status: "pending" })
    .eq("status", "processing")
    .lt("attempted_at", new Date(Date.now() - 15 * 60_000).toISOString());

  const { data: rows, error: selectError } = await admin
    .from("clariva_email_outbox")
    .select("id,recipient_email,subject,html,attempts")
    .eq("status", "pending")
    .lte("next_attempt_at", new Date().toISOString())
    .order("created_at", { ascending: true })
    .limit(20);
  if (selectError) return json({ error: "Could not read email queue" }, 500);

  let sent = 0, failed = 0;
  for (const row of rows || []) {
    const { data: claimed, error: claimError } = await admin
      .from("clariva_email_outbox")
      .update({ status: "processing", attempted_at: new Date().toISOString(), attempts: row.attempts + 1 })
      .eq("id", row.id).eq("status", "pending").select("id").maybeSingle();
    if (claimError || !claimed) continue;

    try {
      const response = await fetch("https://api.resend.com/emails", {
        method: "POST",
        headers: { Authorization: `Bearer ${resendApiKey}`, "Content-Type": "application/json", "Idempotency-Key": `clariva-email-${row.id}` },
        body: JSON.stringify({ from: fromEmail, to: [row.recipient_email], subject: row.subject, html: row.html }),
      });
      if (!response.ok) {
        const detail = (await response.text()).slice(0, 500);
        throw new Error(`Resend HTTP ${response.status}: ${detail}`);
      }
      await admin.from("clariva_email_outbox")
        .update({ status: "sent", sent_at: new Date().toISOString(), last_error: null }).eq("id", row.id);
      sent++;
    } catch (error) {
      const attempt = row.attempts + 1;
      const delayMinutes = Math.min(60 * 24, 5 * Math.pow(2, Math.min(attempt - 1, 8)));
      await admin.from("clariva_email_outbox").update({
        status: attempt >= 8 ? "failed" : "pending",
        next_attempt_at: new Date(Date.now() + delayMinutes * 60_000).toISOString(),
        last_error: String(error).slice(0, 1000),
      }).eq("id", row.id);
      failed++;
    }
  }
  return json({ accepted: true, processed: (rows || []).length, sent, failed });
});
