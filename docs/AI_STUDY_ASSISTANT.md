# Clariva AI Study Assistant

## Initial integration

The Learning Hub AI Study Assistant is connected through a Supabase Edge Function to Cloudflare Workers AI. Provider credentials remain in Supabase Edge Function secrets and are never sent to the browser.

The initial release accepts text prompts and short conversational history. It is intended to explain concepts, work through technical or mathematical questions step by step, and support general study guidance.

## Scope and limitations

- This first release does not yet retrieve or cite Clariva's private course resources.
- Uploaded-file summarisation and automatic question generation are not part of this initial chat integration.
- Answers are AI-generated and may be incomplete or incorrect. Students should verify important information against lecturer guidance and official course materials.
- Generated practice questions must not be represented as official past questions.
- The assistant requires a signed-in, verified Clariva account.
- Usage is capped at five requests per account per day and 25 requests across Clariva per day during the initial pilot. These are application safeguards; Cloudflare's account-level free allowance and model eligibility remain separate constraints.

## Model and cost controls

The initial integration uses Cloudflare-hosted `@cf/meta/llama-3.3-70b-instruct-fp8-fast`, selected instead of the DeepSeek V4.1 Flash sample model because Cloudflare's current pricing documentation identifies the latter as requiring a paid Workers plan or prepaid AI Gateway credits. The Llama model is subject to the Workers AI free daily Neuron allowance and Cloudflare's current service terms. Monitor usage in the Cloudflare Workers AI dashboard before increasing the pilot limits.

## Security

- The Cloudflare token and account identifier are server-side Supabase secrets.
- The Edge Function requires Supabase JWT verification and independently checks the user's verified Clariva profile.
- The browser never receives provider credentials.
- The server validates message size and history, enforces daily quotas, and limits generated output length.

## Website-wide assistant

The assistant is also exposed through a floating Clariva AI control on the signed-in student, administrator, owner and Learning Hub pages. The widget checks the active Supabase session and the user's verified Clariva profile before rendering. It calls the same protected `clariva-ai` Edge Function and uses the same pilot quotas; conversation history remains in page memory and is not persisted as a separate chat record.
