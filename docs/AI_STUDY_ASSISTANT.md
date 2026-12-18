# Clariva AI Study Assistant

## Current integration

Clariva's website calls one protected Supabase Edge Function (\`clariva-ai\`); the browser never calls model providers directly. The function supports Groq's OpenAI-compatible Chat Completions API, Cloudflare Workers AI and an optional OpenRouter tertiary fallback. When a \`GROQ_API_KEY\` is configured, Groq is the default primary provider; otherwise Cloudflare is used. Set \`AI_PRIMARY_PROVIDER=groq\` or \`cloudflare\` to choose the preferred provider. Provider credentials remain server-side in Supabase Edge Function secrets and are never sent to the browser.

The current release supports text prompts and short conversational history, with safely rendered Markdown for headings, emphasis, lists and code blocks. The generated-output target is 1,400 tokens. Groq uses \`qwen/qwen3.8-27b\`; Cloudflare fallback uses \`@cf/meta/llama-3.3-70b-instruct-fp8-fast\`. Provider/model service limits can still end a response early.

## Scope and limitations

- This first release does not retrieve or cite Clariva's private course resources.
- Uploaded-file summarisation and automatic question generation are not yet part of this chat integration.
- Answers are AI-generated and may be incomplete or incorrect. Students should verify important information against lecturer guidance and official course materials.
- Generated practice questions must not be represented as official past questions.
- The assistant requires a signed-in, verified Clariva account.
- Application safeguards currently cap usage at five requests per account per day and 25 requests across Clariva per day. These are separate from Cloudflare's account-level free allocation and model eligibility.

## Provider and quota strategy

The Supabase Edge Function is Clariva's provider-independent API layer. Groq is the default primary when its server-side key is configured; Cloudflare is attempted next, followed by OpenRouter when configured. Each provider is attempted only after a retryable capacity, network or server failure from the preceding provider. Invalid requests and authentication/configuration errors do not trigger automatic fallback. Invalid requests and authentication/configuration errors do not trigger automatic fallback. The response contract remains provider-neutral, so the frontend does not need provider-specific logic. This is not a self-hosted model; inference is still performed by the selected provider.

Groq documents free-tier limits by model and organization, including requests per minute/day and tokens per minute/day. Its published free-tier table currently lists `qwen/qwen3.8-27b` with 30 RPM, 1,000 RPD, 8K TPM and 200K TPD; exact account limits can vary. Cloudflare Workers AI's published Free allocation is 10,000 Neurons per day, shared across the account. Provider limits can change and may be shared with other projects on the same account. OpenRouter's free model tier currently lists 50 requests/day and 20 requests/minute; failed free-model requests also count toward the daily allowance. The OpenRouter request is explicitly restricted with `data_collection: deny` and `zdr: true`; if no endpoint satisfies those privacy controls, it must fail rather than route to an unqualified provider. Its key is optional and remains server-side as `OPENROUTER_API_KEY`. Never put provider API keys in browser code.

A private telemetry table records provider, model, input/output/total token counts, estimated Cloudflare Neurons, latency, status and a short error code. It does not store prompts or generated answers. The existing five-per-user / 25-global daily app quotas remain in place temporarily while provider telemetry and rate controls are validated; do not remove them until usage has been observed in production.

## Security

- Provider credentials are stored as Supabase Edge Function secrets (\`GROQ_API_KEY\`, and the existing Cloudflare account/token secrets).
- The Edge Function validates the Supabase session and independently checks the user's verified Clariva profile.
- The browser never receives provider credentials.
- The server validates message size and history, applies the current application quotas, bounds generated output, and records provider usage metadata.
- Assistant Markdown is converted to DOM elements using text nodes; arbitrary HTML from model output is not executed.

## Website-wide assistant

The assistant is available through a floating Clariva AI control on signed-in student, administrator, owner and Learning Hub pages. The widget checks the active Supabase session and verified Clariva profile before rendering. Conversation history remains in page memory and is not persisted as a separate chat record.
