import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

const read = path => readFileSync(path, 'utf8');
const edge = read('supabase/functions/document-share/index.ts');
const resources = read('StudentResources.js');
const page = read('Undergraduates.html');
const loginPage = read('index.html');
const auth = read('script.js');
const shared = read('SharedDocument.js');
const migration = read('supabase/migrations/20261215100023_document_share_links_no_expiry.sql');

assert.match(edge, /if \(action === "create"\)/);
assert.match(edge, /if \(action === "list"\)/);
assert.match(edge, /if \(action === "revoke"\)/);
assert.match(edge, /if \(action === "redeem"\)/);
assert.match(edge, /randomToken\(\)/);
assert.match(edge, /hashToken\(token\)/);
assert.doesNotMatch(edge, /expires_in_days|expires_at|has expired/);

assert.match(resources, /shareButton\.textContent = 'Share'/);
assert.match(resources, /openShareDialog\(resource\)/);
assert.match(resources, /pdf-reader-share/);
assert.match(resources, /document-share-copy/);
assert.match(resources, /document-share-native/);
assert.match(resources, /document-share-create/);
assert.match(page, /id="pdf-reader-share"/);
assert.match(page, /id="document-share-dialog"/);
assert.match(page, /Links stay active until you revoke them/);

assert.match(auth, /emailRedirectTo: getClarivaSharedDocumentRedirect\(\)/);
assert.match(auth, /auth\.resend\(/);
assert.match(auth, /resend-confirmation-button/);
assert.match(loginPage, /id="resend-confirmation-button"/);
assert.match(auth, /if \(continueToPendingSharedDocument\(\)\) return;/);
assert.match(auth, /reset-password\.html\?share=/);
assert.match(shared, /confirmation link will bring you back to this shared document/);
assert.doesNotMatch(shared, /expires_at|has expired/);

assert.match(migration, /ALTER COLUMN expires_at DROP NOT NULL/);
assert.match(migration, /SET expires_at = NULL/);
assert.match(migration, /DROP INDEX IF EXISTS public\.document_share_links_expiry_idx/);

console.log('Document-sharing release contract checks passed.');
