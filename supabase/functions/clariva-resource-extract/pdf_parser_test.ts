import * as pdfjs from "npm:pdfjs-dist@4.10.38/legacy/build/pdf.mjs";

function makeOnePagePdf(text: string): Uint8Array {
  const stream = `BT /F1 12 Tf 20 100 Td (${text.replace(/[()\\\\]/g, "\\$&")}) Tj ET`;
  const objects = [
    "<< /Type /Catalog /Pages 2 0 R >>",
    "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
    "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 144] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>",
    "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
    `<< /Length ${new TextEncoder().encode(stream).length} >>\nstream\n${stream}\nendstream`,
  ];
  let source = "%PDF-1.4\n";
  const offsets = [0];
  for (let index = 0; index < objects.length; index++) {
    offsets.push(new TextEncoder().encode(source).length);
    source += `${index + 1} 0 obj\n${objects[index]}\nendobj\n`;
  }
  const xrefOffset = new TextEncoder().encode(source).length;
  source += `xref\n0 ${objects.length + 1}\n0000000000 65535 f \n`;
  for (const offset of offsets.slice(1)) source += `${String(offset).padStart(10, "0")} 00000 n \n`;
  source += `trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n${xrefOffset}\n%%EOF`;
  return new TextEncoder().encode(source);
}

Deno.test("PDF.js extracts text from a minimal text-based PDF", async () => {
  const getDocument = (pdfjs as unknown as { getDocument: (options: Record<string, unknown>) => { promise: Promise<any> } }).getDocument;
  const document = await getDocument({
    data: makeOnePagePdf("Clariva PDF extraction parser test"),
    disableWorker: true,
    useSystemFonts: false,
    disableFontFace: true,
    isEvalSupported: false,
    stopAtErrors: true,
    verbosity: 0,
  }).promise;
  try {
    if (document.numPages !== 1) throw new Error("Expected one page.");
    const page = await document.getPage(1);
    const textContent = await page.getTextContent();
    const extracted = (textContent.items || []).map((item: any) => item.str || "").join(" ");
    if (!extracted.includes("Clariva PDF extraction parser test")) {
      throw new Error("PDF.js did not return the expected source text.");
    }
  } finally {
    await document.destroy();
  }
});
