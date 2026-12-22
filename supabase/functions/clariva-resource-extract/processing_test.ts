import {
  chunkPageText,
  hasPdfHeader,
  meaningfulCharacterCount,
  normalizePageText,
  validateResourcePath,
} from "./processing.ts";

Deno.test("accepts the current Clariva private resource object path", () => {
  if (!validateResourcePath("resources/200/1/123e4567-e89b-42d3-a456-426614174000-MTS201-notes.pdf")) {
    throw new Error("Expected valid resource path.");
  }
});

Deno.test("rejects URLs, traversal, wrong bucket and non-PDF paths", () => {
  const invalid = [
    "https://example.com/file.pdf",
    "../resources/200/1/file.pdf",
    "resources/200/1/../../file.pdf",
    "other-bucket/200/1/123e4567-e89b-42d3-a456-426614174000-notes.pdf",
    "resources/200/1/123e4567-e89b-42d3-a456-426614174000-notes.docx",
    "resources/200/1/123e4567-e89b-42d3-a456-426614174000-notes.pdf?token=x",
  ];
  for (const path of invalid) if (validateResourcePath(path)) throw new Error("Accepted unsafe path: " + path);
});

Deno.test("recognises a PDF signature near the start of the object", () => {
  const valid = new TextEncoder().encode("%PDF-1.7\nbody");
  const invalid = new TextEncoder().encode("not a pdf");
  if (!hasPdfHeader(valid) || hasPdfHeader(invalid)) throw new Error("PDF signature check failed.");
});

Deno.test("normalises whitespace without stripping engineering symbols", () => {
  const result = normalizePageText("  V = IR\r\n\r\n  ∑ F = ma\u00a0 ");
  if (result !== "V = IR\n\n∑ F = ma") throw new Error("Unexpected normalized text: " + result);
});

Deno.test("chunks preserve page provenance and stay within configured size", () => {
  const text = ("Laplace transform: F(s) = ∫₀∞ f(t)e⁻ˢᵗ dt.\n\n").repeat(260);
  const chunks = chunkPageText([{ pageNumber: 4, text }], 500, 50);
  if (chunks.length < 2) throw new Error("Expected multiple chunks.");
  if (chunks.some(chunk => chunk.content.length > 500 || chunk.page_start !== 4 || chunk.page_end !== 4)) {
    throw new Error("Chunk bounds or page provenance failed.");
  }
  if (chunks.some((chunk, index) => chunk.chunk_index !== index)) throw new Error("Chunk indexes are not contiguous.");
});

Deno.test("detects scanned or image-only pages with insufficient text", () => {
  const pages = [{ pageNumber: 1, text: " " }, { pageNumber: 2, text: "—" }];
  if (meaningfulCharacterCount(pages) !== 0) throw new Error("Expected no meaningful text.");
});
