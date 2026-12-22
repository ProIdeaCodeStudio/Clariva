import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const source = readFileSync(new URL("../supabase/functions/clariva-ai/index.ts", import.meta.url), "utf8");
const ownerJs = readFileSync(new URL("../OwnerDashboard.js", import.meta.url), "utf8");
const ownerHtml = readFileSync(new URL("../OwnerDashboard.html", import.meta.url), "utf8");
assert.match(source, /const GROQ_MODEL = "openai\/gpt-oss-120b"/, "Groq primary must use a production model, not a preview model");
assert.match(source, /OPENROUTER_API_KEY/, "OpenRouter key must be read server-side");
assert.match(source, /const OPENROUTER_MODEL = "openrouter\/free"/, "Only OpenRouter's free model router may be used");
assert.match(source, /zdr:\s*true/, "OpenRouter must require zero-data-retention endpoints");
assert.match(source, /fallbackOrder: ProviderName\[\].*?\["cloudflare", "openrouter"\]/s, "Groq must fall back to Cloudflare then OpenRouter");
assert.match(source, /provider: "openrouter" as const/, "OpenRouter usage must be attributed separately");
assert.match(source, /p_provider: details\.provider/, "Provider telemetry must record the selected provider");
assert.match(ownerJs, /owner_clariva_ai_usage_overview/, "Owner dashboard must call the protected usage RPC");
assert.match(ownerHtml, /id="owner-ai-usage"/, "Owner dashboard must expose the provider usage section");
assert.match(ownerHtml, /owner-ai-provider-list/, "Owner dashboard must display provider/model breakdown");
assert.match(ownerHtml, /owner-ai-daily-list/, "Owner dashboard must display daily provider usage");
assert.match(ownerJs, /renderAIDailyRows\(summary\.daily_usage/, "Owner dashboard must render daily provider usage");
console.log("Clariva AI provider failover contract passed.");

const widget = readFileSync(new URL("../ClarivaAIWidget.js", import.meta.url), "utf8");
assert.match(widget, /get_clariva_ai_quota_status/, "Learners must see remaining daily quota when the widget opens");
assert.ok(widget.includes("error.context&&typeof error.context.json==='function'"), "The widget must read structured quota responses from Supabase FunctionsHttpError responses");
assert.match(widget, /AI requests remaining today/, "The widget must show a remaining-request count");
assert.match(widget, /Your usage limit will reset tomorrow\./, "Personal exhaustion must use considerate reset wording");
assert.match(widget, /Clariva's daily AI usage limit has been reached/, "Platform exhaustion must have a distinct learner-facing message");
assert.match(widget, /quotaStatusText\(quota\)/, "Quota status must be refreshed and formatted when the widget opens");
assert.doesNotMatch(widget, /quota\.error\|\|'The request could not be completed\.'/ , "Raw server quota explanations must not be shown to learners");
assert.match(widget, /The AI assistant is temporarily unavailable\. Please try again shortly\./, "Provider and unexpected failures must use neutral learner-facing wording");
