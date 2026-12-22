export type PageText = { pageNumber: number; text: string };
export type ExtractedChunk = {
  chunk_index: number;
  content: string;
  page_start: number;
  page_end: number;
  content_sha256: string;
};

export const MAX_PDF_BYTES = 50 * 1024 * 1024;
export const MAX_PDF_PAGES = 300;
export const MAX_PAGE_CHARACTERS = 20_000;
export const MAX_TOTAL_CHARACTERS = 2_000_000;
export const MAX_CHUNK_CHARACTERS = 6_000;
export const CHUNK_OVERLAP_CHARACTERS = 500;
export const MAX_CHUNKS = 500;

export function validateResourcePath(path: string): boolean {
  if (!path || path.includes("\\") || path.includes("?") || path.includes("#") || path.startsWith("/")) return false;
  const parts = path.split("/");
  if (parts.length !== 4 || parts[0] !== "resources") return false;
  if (!["100", "200", "300", "400", "500"].includes(parts[1])) return false;
  if (!["1", "2"].includes(parts[2])) return false;
  return /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}-.+\.pdf$/i.test(parts[3]);
}

export function hasPdfHeader(bytes: Uint8Array): boolean {
  const limit = Math.min(bytes.length - 4, 1024);
  for (let i = 0; i <= limit; i++) {
    if (bytes[i] === 0x25 && bytes[i + 1] === 0x50 && bytes[i + 2] === 0x44 &&
      bytes[i + 3] === 0x46 && bytes[i + 4] === 0x2d) return true;
  }
  return false;
}

export function normalizePageText(value: string): string {
  return value
    .replace(/\u00ad/g, "")
    .replace(/\u00a0/g, " ")
    .replace(/\r\n?/g, "\n")
    .split("\n")
    .map(line => line.replace(/[\t ]+/g, " ").trim())
    .join("\n")
    .replace(/\n{3,}/g, "\n\n")
    .trim();
}

function chooseChunkEnd(text: string, start: number, maxLength: number): number {
  let end = Math.min(start + maxLength, text.length);
  if (end === text.length) return end;
  const floor = start + Math.floor(maxLength * 0.55);
  const paragraph = text.lastIndexOf("\n\n", end);
  if (paragraph >= floor) return paragraph;
  const line = text.lastIndexOf("\n", end);
  if (line >= floor) return line;
  const space = text.lastIndexOf(" ", end);
  if (space >= floor) return space;
  return end;
}

export function chunkPageText(
  pages: PageText[],
  maxLength = MAX_CHUNK_CHARACTERS,
  overlap = CHUNK_OVERLAP_CHARACTERS,
): Array<Omit<ExtractedChunk, "content_sha256">> {
  if (!Number.isInteger(maxLength) || maxLength < 100 || !Number.isInteger(overlap) || overlap < 0 || overlap >= maxLength) {
    throw new Error("Invalid chunk configuration.");
  }
  const chunks: Array<Omit<ExtractedChunk, "content_sha256">> = [];
  for (const page of pages) {
    const text = normalizePageText(page.text);
    if (!text) continue;
    let start = 0;
    while (start < text.length) {
      const end = chooseChunkEnd(text, start, maxLength);
      const content = text.slice(start, end).trim();
      if (content) {
        chunks.push({
          chunk_index: chunks.length,
          content,
          page_start: page.pageNumber,
          page_end: page.pageNumber,
        });
      }
      if (end >= text.length) break;
      const next = Math.max(start + 1, end - overlap);
      start = next;
    }
  }
  return chunks;
}

export function meaningfulCharacterCount(pages: PageText[]): number {
  return pages.reduce((sum, page) => sum + (page.text.match(/[\p{L}\p{N}]/gu) || []).length, 0);
}

export async function sha256Hex(bytes: Uint8Array): Promise<string> {
  const copy = new Uint8Array(bytes.length);
  copy.set(bytes);
  const digest = await crypto.subtle.digest("SHA-256", copy.buffer);
  return Array.from(new Uint8Array(digest), byte => byte.toString(16).padStart(2, "0")).join("");
}
