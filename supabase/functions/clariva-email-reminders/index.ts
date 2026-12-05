import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });

const constantTimeEqual = (left: string, right: string) => {
  const encoder = new TextEncoder();
  const a = encoder.encode(left);
  const b = encoder.encode(right);
  if (a.length !== b.length) return false;
  let difference = 0;
  for (let i = 0; i < a.length; i++) difference |= a[i] ^ b[i];
  return difference === 0;
};

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") return json({ error: "Method not allowed." }, 405);

  const expectedSecret = Deno.env.get("CLARIVA_DISPATCH_SECRET") || "";
  const suppliedSecret = req.headers.get("x-clariva-dispatch-secret") || "";
  if (expectedSecret.length < 32 || !constantTimeEqual(suppliedSecret, expectedSecret)) {
    return json({ error: "Service authorization is required." }, 403);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!supabaseUrl || !anonKey || !serviceKey) {
    return json({ error: "Email reminder service configuration is incomplete." }, 503);
  }

  const admin = createClient(supabaseUrl, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const authClient = createClient(supabaseUrl, anonKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  const { data: reminders, error: claimError } = await admin.rpc(
    "claim_clariva_email_verification_reminders",
  );
  if (claimError) {
    console.error("Email reminder claim failed:", claimError);
    return json({ error: "Unable to claim due email reminders." }, 500);
  }

  let sent = 0;
  let failed = 0;
  let skippedVerified = 0;

  for (const reminder of reminders || []) {
    let status: "sent" | "failed" = "failed";
    let failureReason = "Email reminder could not be sent.";

    try {
      const { data: userData, error: userError } =
        await admin.auth.admin.getUserById(reminder.user_id);

      if (userError || !userData?.user) {
        failureReason = "Account could not be found at send time.";
      } else if (userData.user.email_confirmed_at) {
        skippedVerified++;
        failureReason = "Account was verified before reminder delivery.";
      } else if (!userData.user.email) {
        failureReason = "Account has no email address.";
      } else {
        const { error: resendError } = await authClient.auth.resend({
          type: "signup",
          email: userData.user.email,
          options: {
            emailRedirectTo: "https://proideacodestudio.github.io/Clariva/",
          },
        });

        if (resendError) {
          failureReason = resendError.message || failureReason;
        } else {
          status = "sent";
          sent++;
        }
      }
    } catch (error) {
      failureReason = error instanceof Error ? error.message : String(error);
    }

    const { error: finishError } = await admin.rpc(
      "finish_clariva_email_verification_reminder",
      {
        p_attempt_id: reminder.attempt_id,
        p_status: status,
        p_error_message: status === "failed" ? failureReason : null,
      },
    );

    if (finishError) {
      console.error("Email reminder result could not be recorded:", finishError);
    }
    if (status === "failed") failed++;
  }

  return json({
    ok: true,
    claimed: reminders?.length || 0,
    sent,
    failed,
    skippedVerified,
  });
});
