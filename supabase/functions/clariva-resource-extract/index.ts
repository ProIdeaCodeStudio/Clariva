import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";
import * as pdfjs from "npm:pdfjs-dist@4.10.38/legacy/build/pdf.mjs";
import {
  chunkPageText,
  hasPdfHeader,
  MAX_CHUNKS,
  MAX_PAGE_CHARACTERS,
  MAX_PDF_BYTES,
  MAX_PDF_PAGES,
  MAX_TOTAL_CHARACTERS,
  meaningfulCharacterCount,
  normalizePageText,
  sha256Hex,
  validateResourcePath,
  type PageText,
} from "./processing.ts";

const BUCKET = "clariva-resources";
const PARSER_NAME = "pdfjs-dist";
const PARSER_VERSION = "4.10.38";
const APP_MAX_BATCH = 3;

type ClaimedJob = {
  job_id: string;
  resource_id: string;
  lease_token: string;
  attempt_number: number;
  source_version_key: string;
  file_url: string;
  file_name: string | null;
  file_size: number | null;
  resource_title: string | null;
  course_code: string | null;
  course_title: string | null;
  department: string | null;
  level: number | null;
  semester: number | null;
};

class ProcessingFailure extends Error {
  code: string;
  retryable: boolean;
  documentStatus: "failed" | "needs_ocr";
  constructor(code: string, retryable: boolean, documentStatus: "failed" | "needs_ocr" = "failed") {
    super(code);
    this.code = code;
    this.retryable = retryable;
    this.documentStatus = documentStatus;
  }
}

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json", "Cache-Control": "no-store" },
  });
}

// Supabase's gateway verifies the JWT before this handler runs. Restrict the
// endpoint to the service_role claim so ordinary signed-in users cannot claim jobs.
function isServiceRoleRequest(req: Request): boolean {
  const authorization = req.headers.get("authorization") || "";
  const token = authorization.replace(/^Bearer\s+/i, "");
  const parts = token.split(".");
  if (parts.length !== 3) return false;
  try {
    const payload = JSON.parse(atob(parts[1].replace(/-/g, "+").replace(/_/g, "/")));
    return payload?.role === "service_role";
  } catch {
    return false;
  }
}

function metadataFor(job: ClaimedJob, resource: Record<string, unknown>, bytes?: Uint8Array, hash?: string) {
  return {
    source_version_key: job.source_version_key,
    source_file_path: String(resource.file_url || job.file_url),
    source_file_name: String(resource.file_name || job.file_name || ""),
    source_file_size: bytes?.byteLength ?? Number(resource.file_size || job.file_size || 0),
    content_sha256: hash ?? null,
    parser_name: PARSER_NAME,
    parser_version: PARSER_VERSION,
    page_count: null,
    extracted_character_count: null,
  };
}

async function extractPdf(bytes: Uint8Array): Promise<{ pages: PageText[]; pageCount: number; characterCount: number }> {
  const getDocument = (pdfjs as unknown as { getDocument: (options: Record<string, unknown>) => { promise: Promise<any> } }).getDocument;
  const loadingTask = getDocument({
    data: bytes,
    disableWorker: true,
    useSystemFonts: false,
    disableFontFace: true,
    isEvalSupported: false,
    stopAtErrors: true,
    verbosity: 0,
  });
  let document: any;
  try {
    document = await loadingTask.promise;
    const pageCount = Number(document.numPages);
    if (!Number.isInteger(pageCount) || pageCount < 1) throw new ProcessingFailure("pdf_empty", false);
    if (pageCount > MAX_PDF_PAGES) throw new ProcessingFailure("pdf_page_limit_exceeded", false);
    const pages: PageText[] = [];
    let characterCount = 0;
    for (let pageNumber = 1; pageNumber <= pageCount; pageNumber++) {
      const page = await document.getPage(pageNumber);
      const textContent = await page.getTextContent({ includeMarkedContent: false });
      const text = normalizePageText((textContent.items || []).map((item: any) => {
        if (typeof item?.str !== "string") return "";
        return item.str + (item.hasEOL ? "\n" : " ");
      }).join(""));
      if (text.length > MAX_PAGE_CHARACTERS) throw new ProcessingFailure("pdf_page_text_limit_exceeded", false);
      characterCount += text.length;
      if (characterCount > MAX_TOTAL_CHARACTERS) throw new ProcessingFailure("pdf_text_limit_exceeded", false);
      pages.push({ pageNumber, text });
      page.cleanup?.();
    }
    return { pages, pageCount, characterCount };
  } catch (error) {
    if (error instanceof ProcessingFailure) throw error;
    throw new ProcessingFailure("pdf_parse_failed", false);
  } finally {
    try { await document?.destroy?.(); } catch { /* parser cleanup is best-effort */ }
  }
}

async function failJob(admin: any, job: ClaimedJob, code: string, retryable: boolean, documentStatus: "failed" | "needs_ocr", metadata: Record<string, unknown>) {
  const { data, error } = await admin.rpc("fail_learning_resource_extraction", {
    p_job_id: job.job_id,
    p_lease_token: job.lease_token,
    p_failure_code: code,
    p_retryable: retryable,
    p_document_status: documentStatus,
    p_document: metadata,
  });
  if (error) throw new Error("failure_recording_failed");
  return data === true;
}

async function processJob(admin: any, job: ClaimedJob) {
  const { data: resource, error: resourceError } = await admin
    .from("Resources")
    .select("id,file_url,file_name,file_size,title,course_code,course_title,department,level,semester")
    .eq("id", job.resource_id)
    .maybeSingle();
  if (resourceError) throw new ProcessingFailure("resource_lookup_failed", true);
  if (!resource) throw new ProcessingFailure("resource_missing", false);

  const path = String(resource.file_url || "");
  const baseMetadata = metadataFor(job, resource);
  const pathParts = path.split("/");
  if (path !== job.file_url || !validateResourcePath(path) ||
      pathParts[1] !== String(resource.level || "") || pathParts[2] !== String(resource.semester || "")) {
    throw new ProcessingFailure("invalid_storage_path", false);
  }
  if (!String(resource.file_name || "").toLowerCase().endsWith(".pdf")) throw new ProcessingFailure("unsupported_file_type", false);
  const recordedSize = Number(resource.file_size || 0);
  if (recordedSize < 1 || recordedSize > MAX_PDF_BYTES) throw new ProcessingFailure("invalid_file_size", false);

  const { data: blob, error: downloadError } = await admin.storage.from(BUCKET).download(path);
  if (downloadError || !blob) throw new ProcessingFailure("storage_download_failed", true);
  if (blob.size < 1 || blob.size > MAX_PDF_BYTES || blob.size !== recordedSize) {
    throw new ProcessingFailure("storage_size_mismatch", false);
  }

  const bytes = new Uint8Array(await blob.arrayBuffer());
  if (!hasPdfHeader(bytes)) throw new ProcessingFailure("invalid_pdf_signature", false);
  const sourceHash = await sha256Hex(bytes);
  const extracted = await extractPdf(bytes);
  if (meaningfulCharacterCount(extracted.pages) < 80) {
    const needsOcrMetadata = {
      ...baseMetadata,
      source_file_size: bytes.byteLength,
      content_sha256: sourceHash,
      page_count: extracted.pageCount,
      extracted_character_count: extracted.characterCount,
    };
    await failJob(admin, job, "needs_ocr", false, "needs_ocr", needsOcrMetadata);
    return { status: "needs_ocr" };
  }

  const rawChunks = chunkPageText(extracted.pages);
  if (!rawChunks.length || rawChunks.length > MAX_CHUNKS) throw new ProcessingFailure("pdf_chunk_limit_exceeded", false);
  const chunks = await Promise.all(rawChunks.map(async chunk => ({
    ...chunk,
    content_sha256: await sha256Hex(new TextEncoder().encode(chunk.content)),
  })));
  const documentMetadata = {
    ...baseMetadata,
    source_file_size: bytes.byteLength,
    content_sha256: sourceHash,
    page_count: extracted.pageCount,
    extracted_character_count: extracted.characterCount,
  };
  const { data: completed, error: commitError } = await admin.rpc("complete_learning_resource_extraction", {
    p_job_id: job.job_id,
    p_lease_token: job.lease_token,
    p_document: documentMetadata,
    p_chunks: chunks,
  });
  if (commitError) throw new ProcessingFailure("extraction_commit_failed", true);
  if (completed !== true) return { status: "lease_lost" };
  return { status: "completed", pages: extracted.pageCount, chunks: chunks.length };
}

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") return json({ error: "Method not allowed." }, 405);
  if (!isServiceRoleRequest(req)) return json({ error: "Forbidden." }, 403);

  const supabaseUrl = Deno.env.get("SUPABASE_URL") || "";
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") || "";
  if (!supabaseUrl || !serviceRoleKey) return json({ error: "Worker configuration unavailable." }, 500);
  const admin = createClient(supabaseUrl, serviceRoleKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  let batchSize = 1;
  try {
    const body = await req.json().catch(() => ({}));
    if (body?.batch_size !== undefined) {
      batchSize = Number(body.batch_size);
      if (!Number.isInteger(batchSize) || batchSize < 1 || batchSize > APP_MAX_BATCH) {
        return json({ error: "Invalid batch size." }, 400);
      }
    }
  } catch {
    return json({ error: "Invalid request body." }, 400);
  }

  const { data: jobs, error: claimError } = await admin.rpc("claim_learning_resource_processing_jobs", {
    p_batch_size: batchSize,
  });
  if (claimError) {
    console.error("Clariva resource worker could not claim jobs.");
    return json({ error: "Job claim failed." }, 500);
  }

  const results: Array<Record<string, unknown>> = [];
  for (const job of (jobs || []) as ClaimedJob[]) {
    try {
      results.push({ job_id: job.job_id, ...(await processJob(admin, job)) });
    } catch (error) {
      const failure = error instanceof ProcessingFailure
        ? error
        : new ProcessingFailure("unexpected_worker_failure", true);
      try {
        const { data: resource } = await admin.from("Resources")
          .select("file_url,file_name,file_size").eq("id", job.resource_id).maybeSingle();
        const metadata = metadataFor(job, resource || {});
        const recorded = await failJob(admin, job, failure.code, failure.retryable, failure.documentStatus, metadata);
        results.push({ job_id: job.job_id, status: recorded ? (failure.retryable ? "retry_scheduled_or_failed" : failure.documentStatus) : "lease_lost" });
      } catch {
        // Leave the lease to expire if failure recording itself is unavailable.
        console.error("Clariva resource worker could not record a safe failure outcome.");
        results.push({ job_id: job.job_id, status: "failure_recording_pending" });
      }
    }
  }

  return json({ claimed: (jobs || []).length, results });
});
