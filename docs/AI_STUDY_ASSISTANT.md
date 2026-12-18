# Clariva AI Study Assistant

## Current integration

Clariva's website calls one protected Supabase Edge Function (\`clariva-ai\`); the browser never calls model providers directly. The function supports Groq's OpenAI-compatible Chat Completions API and Cloudflare Workers AI. When a \`GROQ_API_KEY\` is configured, Groq is the default primary provider; otherwise Cloudflare is used. Set \`AI_PRIMARY_PROVIDER=groq\` or \`cloudflare\` to choose the preferred provider. Provider credentials remain server-side in Supabase Edge Function secrets and are never sent to the browser.

The current release supports text prompts and short conversational history, with safely rendered Markdown for headings, emphasis, lists and code blocks. The generated-output target is 1,400 tokens. Groq uses \`qwen/qwen3.8-27b\`; Cloudflare fallback uses \`@cf/meta/llama-3.3-70b-instruct-fp8-fast\`. Provider/model service limits can still end a response early.

## Scope and limitations

- This first release does not retrieve or cite Clariva's private course resources.
- Uploaded-file summarisation and automatic question generation are not yet part of this chat integration.
- Answers are AI-generated and may be incomplete or incorrect. Students should verify important information against lecturer guidance and official course materials.
- Generated practice questions must not be represented as official past questions.
- The assistant requires a signed-in, verified Clariva account.
- Application safeguards currently cap usage at five requests per account per day and 25 requests across Clariva per day. These are separate from Cloudflare's account-level free allocation and model eligibility.

## Provider and quota strategy

The Supabase Edge Function is Clariva's own API layer: the browser calls Clariva, not the model provider directly. This keeps provider keys private and allows the backend to switch models or providers without rebuilding the front end. It is not a self-hosted language model; inference is still performed by the configured provider.

Cloudflare Workers AI's published Free allocation is 10,000 Neurons per day, shared across the account. Increasing or removing Clariva's application-level caps cannot remove that provider limit. Before adopting another provider, compare free-tier eligibility, request/token limits, acceptable-use terms, data handling, model quality, reliability and production suitability. A multi-provider router with controlled fallback is possible, but every provider's free tier remains limited and can change. Never put provider API keys in browser code.

## Security

- Provider credentials are stored as Supabase Edge Function secrets (\`GROQ_API_KEY\`, and the existing Cloudflare account/token secrets).
- The Edge Function validates the Supabase session and independently checks the user's verified Clariva profile.
- The browser never receives provider credentials.
- The server validates message size and history, applies the current application quotas, bounds generated output, and records provider usage metadata.
- Assistant Markdown is converted to DOM elements using text nodes; arbitrary HTML from model output is not executed.

## Website-wide assistant

The assistant is available through a floating Clariva AI control on signed-in student, administrator, owner and Learning Hub pages. The widget checks the active Supabase session and verified Clariva profile before rendering. Conversation history remains in page memory and is not persisted as a separate chat record.
