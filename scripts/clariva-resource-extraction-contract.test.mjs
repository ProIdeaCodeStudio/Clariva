import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";

const worker = await readFile("supabase/functions/clariva-resource-extract/index.ts", "utf8");
const migration = await readFile("supabase/migrations/20261222190000_learning_resource_extraction_worker_rpcs.sql", "utf8");
const helper = await readFile("supabase/functions/clariva-resource-extract/processing.ts", "utf8");

assert.match(worker, /payload\?\.role === "service_role"/, "worker must require a gateway-verified service_role JWT");
assert.match(worker, /claim_learning_resource_processing_jobs/, "worker must claim jobs through the atomic claim RPC");
assert.match(worker, /clariva-resources/, "worker must use the private resource bucket");
assert.match(worker, /MAX_PDF_BYTES/, "worker must enforce the 50 MiB resource limit");
assert.match(worker, /complete_learning_resource_extraction/, "worker must use atomic extraction finalization");
assert.match(worker, /fail_learning_resource_extraction/, "worker must record failures through the lease-aware RPC");
assert.doesNotMatch(worker, /api\.groq\.com|openrouter\.ai|workers\.ai/, "PDF extraction must not call AI providers");
assert.match(helper, /page_start/, "chunks must retain page provenance");
assert.match(helper, /content_sha256/, "chunk data must carry content hashes");
assert.match(migration, /for update/, "finalization must lock the active job row");
assert.match(migration, /lease_token = p_lease_token/, "finalization must reject stale lease tokens");
assert.match(migration, /delete from public\.learning_resource_chunks/, "reprocessing must replace rather than duplicate chunks");
assert.match(migration, /revoke all on function public\.complete_learning_resource_extraction/, "completion RPC must not be browser-callable");
assert.match(migration, /grant execute on function public\.complete_learning_resource_extraction[\s\S]*?to service_role/, "completion RPC must be service-role only");

console.log("Clariva resource extraction worker contract passed.");
