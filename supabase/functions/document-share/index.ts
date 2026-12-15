import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "https://proideacodestudio.github.io",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Vary": "Origin"
};
const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...corsHeaders, "Content-Type": "application/json" } });

function toBase64Url(bytes: Uint8Array) {
  let binary = "";
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/g, "");
}
async function hashToken(token: string) {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(token));
  return Array.from(new Uint8Array(digest)).map(byte => byte.toString(16).padStart(2, "0")).join("");
}
function randomToken() {
  const bytes = crypto.getRandomValues(new Uint8Array(32));
  return toBase64Url(bytes);
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "Method not allowed." }, 405);
  const origin = req.headers.get("origin");
  if (origin && origin !== "https://proideacodestudio.github.io") return json({ error: "Origin not allowed." }, 403);

  const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const authHeader = req.headers.get("Authorization");
  if (!authHeader?.startsWith("Bearer ")) return json({ error: "Sign in to continue." }, 401);

  const authClient = createClient(supabaseUrl, anonKey, {
    global: { headers: { Authorization: authHeader } },
    auth: { persistSession: false, autoRefreshToken: false }
  });
  const { data: authData, error: authError } = await authClient.auth.getUser();
  if (authError || !authData.user) return json({ error: "Your session is invalid. Sign in again." }, 401);
  const userId = authData.user.id;
  const admin = createClient(supabaseUrl, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false }
  });

  try {
    const body = await req.json();
    const action = String(body?.action || "");
    const { data: profile, error: profileError } = await admin
      .from("students").select('Verified, Role, Level, password_reset_required')
      .eq("user_id", userId).maybeSingle();
    if (profileError) throw profileError;
    if (!profile || profile.Verified !== true) return json({ error: "Verify your email address before sharing or opening shared documents." }, 403);
    if (profile.password_reset_required === true) return json({ error: "Complete your required password update before sharing or opening shared documents." }, 403);
    const role = String(profile.Role || "").toLowerCase();
    if (!["student", "admin", "owner"].includes(role)) return json({ error: "This account cannot access shared documents." }, 403);

    if (action === "create") {
      const resourceId = String(body?.resource_id || "");
      if (!/^[0-9a-f-]{36}$/i.test(resourceId)) return json({ error: "A valid document is required." }, 400);
      const { data: resource, error } = await admin.from("Resources")
        .select("id, title, file_name, file_url, level, resource_type, visibility")
        .eq("id", resourceId).maybeSingle();
      if (error) throw error;
      if (!resource || resource.visibility !== true || !resource.file_url) return json({ error: "This document is not available for sharing." }, 404);
      const isPdf = String(resource.file_name || "").toLowerCase().endsWith(".pdf") ||
        String(resource.resource_type || "").toLowerCase().includes("pdf");
      if (!isPdf) return json({ error: "Only PDF learning resources can be shared with a document link." }, 415);
      if (role === "student") {
        const studentLevel = Number.parseInt(String(profile.Level || ""), 10);
        const resourceLevel = Number(resource.level);
        if (!Number.isFinite(studentLevel) || !Number.isFinite(resourceLevel) || resourceLevel > studentLevel) {
          return json({ error: "You cannot share a document outside your academic access." }, 403);
        }
      }
      const token = randomToken();
      const tokenHash = await hashToken(token);
      const { data: link, error: insertError } = await admin.from("document_share_links")
        .insert({ resource_id: resourceId, created_by: userId, token_hash: tokenHash })
        .select("id, created_at").single();
      if (insertError) throw insertError;
      return json({
        share_url: "https://proideacodestudio.github.io/Clariva/SharedDocument.html?share=" + encodeURIComponent(token),
        link_id: link.id,
        created_at: link.created_at,
        title: resource.title || resource.file_name || "Shared document"
      });
    }

    if (action === "list") {
      const resourceId = String(body?.resource_id || "");
      if (!/^[0-9a-f-]{36}$/i.test(resourceId)) return json({ error: "A valid document is required." }, 400);
      const { data: resource, error } = await admin.from("Resources")
        .select("id, title, file_name, file_url, level, resource_type, visibility")
        .eq("id", resourceId).maybeSingle();
      if (error) throw error;
      if (!resource || resource.visibility !== true || !resource.file_url) return json({ error: "This document is not available for sharing." }, 404);
      const isPdf = String(resource.file_name || "").toLowerCase().endsWith(".pdf") ||
        String(resource.resource_type || "").toLowerCase().includes("pdf");
      if (!isPdf) return json({ error: "Only PDF learning resources can be shared with a document link." }, 415);
      if (role === "student") {
        const studentLevel = Number.parseInt(String(profile.Level || ""), 10);
        const resourceLevel = Number(resource.level);
        if (!Number.isFinite(studentLevel) || !Number.isFinite(resourceLevel) || resourceLevel > studentLevel) {
          return json({ error: "You cannot manage sharing for a document outside your academic access." }, 403);
        }
      }
      const { data: links, error: linksError } = await admin.from("document_share_links")
        .select("id, created_at, revoked_at")
        .eq("resource_id", resourceId)
        .eq("created_by", userId)
        .order("created_at", { ascending: false })
        .limit(20);
      if (linksError) throw linksError;
      return json({
        links: (links || []).map(link => ({
          id: link.id,
          created_at: link.created_at,
          revoked: Boolean(link.revoked_at)
        }))
      });
    }

    if (action === "revoke") {
      const linkId = String(body?.link_id || "");
      if (!/^[0-9a-f-]{36}$/i.test(linkId)) return json({ error: "A valid share link is required." }, 400);
      const { data, error } = await admin.from("document_share_links")
        .update({ revoked_at: new Date().toISOString() })
        .eq("id", linkId).eq("created_by", userId).is("revoked_at", null)
        .select("id").maybeSingle();
      if (error) throw error;
      if (!data) return json({ error: "The link was not found or has already been revoked." }, 404);
      return json({ revoked: true });
    }

    if (action === "redeem") {
      const token = String(body?.token || "");
      if (!/^[A-Za-z0-9_-]{40,60}$/.test(token)) return json({ error: "This sharing link is invalid." }, 400);
      const tokenHash = await hashToken(token);
      const { data: link, error } = await admin.from("document_share_links")
        .select("id, resource_id, revoked_at")
        .eq("token_hash", tokenHash).maybeSingle();
      if (error) throw error;
      if (!link || link.revoked_at) {
        return json({ error: "This sharing link has been revoked or is no longer available." }, 404);
      }
      const { data: resource, error: resourceError } = await admin.from("Resources")
        .select("id, title, file_name, file_url, resource_type")
        .eq("id", link.resource_id).eq("visibility", true).maybeSingle();
      if (resourceError) throw resourceError;
      if (!resource?.file_url) return json({ error: "This document is no longer available." }, 404);
      const isPdf = String(resource.file_name || "").toLowerCase().endsWith(".pdf") ||
        String(resource.resource_type || "").toLowerCase().includes("pdf");
      if (!isPdf) return json({ error: "This shared item is not a PDF document." }, 415);
      const { data: signed, error: signedError } = await admin.storage
        .from("clariva-resources").createSignedUrl(resource.file_url, 3600);
      if (signedError) throw signedError;
       return json({
        signed_url: signed.signedUrl,
        title: resource.title || resource.file_name || "Shared document",
        file_name: resource.file_name || "document.pdf",
        expires_in: 3600
      });
    }

    return json({ error: "Unsupported sharing action." }, 400);
  } catch (error) {
    console.error("Document sharing operation failed:", error);
    return json({ error: "The document-sharing request could not be completed. Try again." }, 500);
  }
});
