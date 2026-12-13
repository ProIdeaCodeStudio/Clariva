# Secure document sharing

## User flow
1. A verified Clariva user selects **Share secure link** on an online PDF resource card.
2. The authenticated `document-share` Edge Function checks the user's profile and resource-level access, creates a random 256-bit token, stores only its SHA-256 hash, and returns a link that expires after seven days.
3. A recipient opening the link is sent to the Clariva account gate if they are not signed in. Existing users sign in; new users register and receive an email-confirmation link whose redirect preserves the original share token.
4. The `SharedDocument.html` route checks the verified account and redeems the token server-side. It receives a one-hour signed URL to the private `clariva-resources` object and displays the PDF.
5. The shared route does not load the dashboard tour and does not add the document to IndexedDB/offline saves. It checks connectivity and renews access periodically.
6. The creator can revoke the share link from the same resource card on the browser/device where the link was created.

## Security model
- Raw bearer tokens are generated once and never stored in the database.
- Share records are inaccessible to `PUBLIC`, `anon` and `authenticated` roles; only the Edge Function's service-role client accesses them.
- The Edge Function validates the caller's Supabase JWT and requires a verified Clariva profile with no outstanding required password reset for create, revoke and redeem.
- Student creators may share only published resources within their own academic-level access. Admins and owners may share published resources.
- Recipients must have a verified Clariva account. The share token is an explicit document grant and is not constrained by the recipient's course/level.
- Signed Storage URLs expire after one hour; the page revalidates the share token every 30 seconds while connected and refreshes the embedded Storage URL before it expires.
- Links expire after seven days by default. The endpoint bounds requested expiry to 1–30 days.
- Revocation is restricted to the account that created the link.

## Required Supabase Auth configuration
Add this redirect pattern to Supabase Authentication → URL Configuration → Redirect URLs so the share-token query string is allowed:

`https://proideacodestudio.github.io/Clariva/SharedDocument.html**`

Keep the existing site-root redirect URL as well.

The existing site root redirect must remain allowed. The share token is carried as a query parameter and must be preserved by the auth redirect.

## Deployment record and remaining verification
The implementation is merged in PR #116. The production migration is recorded under version `20261211182755` and the Edge Function `document-share` is active at version 1 with JWT verification enabled. `SharedDocument.html` and `SharedDocument.js` are on `main`.

The Auth redirect allow-list still needs an independent read-back, followed by end-to-end tests with a verified creator, an existing recipient, a newly registered recipient, an unverified recipient, an expired link, a revoked link, and a student whose level would not normally expose the document. Also test sign-in and email-confirmation links on Android Chrome and the installed PWA.

## Important limitation
The shared PDF is intentionally not available offline. The route hides the viewer on browser offline events and revalidates the share token every 30 seconds. The underlying Storage URL remains valid for up to one hour after issue, so revocation blocks renewal and hides the in-app viewer, but a previously copied signed URL may remain usable until its one-hour expiry. A browser may also retain already-rendered PDF content in memory; the application does not promise DRM-style prevention of screenshots, copying, or saving by an authenticated recipient.
