# Clariva AI Study Assistant

## Current integration

Clariva's website calls one protected Supabase Edge Function (\`clariva-ai\`); the browser never calls model providers directly. The default provider chain is Groq → Cloudflare Workers AI → optional OpenRouter. Groq is primary when \`GROQ_API_KEY\` is configured. Cloudflare is the first fallback. OpenRouter is attempted last only when \`OPENROUTER_API_KEY\` is configured. The optional \`AI_PRIMARY_PROVIDER\` setting can select \`groq\`, \`cloudflare\` or \`openrouter\`; the default remains Groq whenever its key is present.

The providers use:
- Groq: \`qwen/qwen3.8-27b\`
- Cloudflare: \`@cf/meta/llama-3.3-70b-instruct-fp8-fast\`
- OpenRouter: \`openrouter/free\`, which selects an available free model.

OpenRouter requests set \`data_collection: "deny"\` and \`zdr: true\`. If no free endpoint meets those privacy requirements, OpenRouter must fail closed rather than route to a provider that does not meet them. No paid model ID is configured.

## Response rendering

The widget safely renders headings, bold, italic, strikethrough, ordered/unordered lists, inline code and fenced code blocks using DOM elements and text nodes. LaTeX inline and display equations are typeset through MathJax, loaded on demand only when a response contains math. Arbitrary HTML from model output is never interpreted.

The conversation pane uses contained overscroll and vertical touch scrolling so scrolling a long response does not chain to the page behind the floating widget. The generated-output target is 1,400 tokens.

## Provider failover and quotas

The Edge Function attempts the preferred provider, then the remaining configured providers in order. Automatic fallback occurs only for retryable network, capacity, timeout or server failures. Authentication, configuration and invalid-request failures do not trigger fallback. Provider credentials remain server-side in Supabase Edge Function secrets.

Published provider limits can change and may vary by account:
- Groq's current published free-tier table lists 10 RPM, 100 RPD, 8K TPM and 200K TPD for GPT-OSS 120B. Qwen 3.8 27B was removed as the primary because Groq labels it a Preview model; preview models can change or be removed and are not recommended for production. Exact account limits are shown in the Groq console and can change.
- Cloudflare Workers AI Free allocation is 10,000 Neurons per day, shared across the account.
- OpenRouter free models currently list 50 requests/day and 20 requests/minute; failed free-model requests also count toward the daily allowance.

Clariva's application safeguards remain at five requests per account per day and 25 requests globally per day until the expanded provider chain has been verified in production. Provider failover increases resilience, but the application quota is a separate limit and must be raised deliberately after usage and capacity are observed.

## Usage telemetry and owner monitoring

The private table \`private.clariva_ai_usage_events\` records provider, model, input/output/total token counts, estimated Cloudflare Neurons, latency, success, HTTP status and a short error code. It does not store prompts or generated answers.

The Owner Dashboard exposes a verified-owner-only reporting RPC for 7/14/30-day aggregates by provider/model, daily usage, success/failure counts, token totals, estimated Cloudflare Neurons, average latency and the latest 25 provider attempts. It excludes student identifiers, prompts and generated answers. Direct access to the telemetry table remains blocked for authenticated and anonymous users.

A production test on 18 December 2026 recorded Groq returning HTTP 502, followed by a successful Cloudflare response (HTTP 200). This confirmed the existing two-provider fallback path. OpenRouter remains inactive until its API key is added to Supabase Edge Function secrets.

## Scope and limitations

- The assistant does not yet retrieve or cite Clariva's private course resources.
- Uploaded-file summarisation and automatic question generation are not part of this chat integration.
- Answers are AI-generated and may be incomplete or incorrect. Students should verify important information against lecturer guidance and official course materials.
- Generated practice questions must not be represented as official past questions.
- The assistant requires a signed-in, verified Clariva account.
- Conversation history remains in page memory and is not persisted as a separate chat record.

## Security

- Provider credentials are stored as Supabase Edge Function secrets: \`GROQ_API_KEY\`, optional \`OPENROUTER_API_KEY\`, and the existing Cloudflare account/token secrets.
- The Edge Function validates the Supabase session and independently checks the user's verified Clariva profile.
- The browser never receives provider credentials.
- The server validates message size and history, applies application quotas, bounds generated output, and records provider usage metadata.
- Telemetry RPC writes are service-role-only. Owner reporting is restricted to verified owner accounts.
