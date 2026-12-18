import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const source = readFileSync(new URL("../supabase/functions/clariva-ai/index.ts", import.meta.url), "utf8");
assert.match(source, /OPENROUTER_API_KEY/, "OpenRouter key must be read server-side");
assert.match(source, /const OPENROUTER_MODEL = "openrouter\/free"/, "Only OpenRouter's free model router may be used");
assert.match(source, /data_collection:\s*"deny"/, "OpenRouter must exclude providers that collect/train on inputs");
assert.match(source, /zdr:\s*true/, "OpenRouter must require zero-data-retention endpoints");
assert.match(source, /fallbackOrder: ProviderName\[\].*?\["cloudflare", "openrouter"\]/s, "Groq must fall back to Cloudflare then OpenRouter");
assert.match(source, /provider: "openrouter" as const/, "OpenRouter usage must be attributed separately");
assert.match(source, /p_provider: details\.provider/, "Provider telemetry must record the selected provider");
console.log("Clariva AI provider failover contract passed.");
