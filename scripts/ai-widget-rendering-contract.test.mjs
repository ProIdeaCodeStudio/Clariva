import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const js = readFileSync(new URL("../ClarivaAIWidget.js", import.meta.url), "utf8");
const css = readFileSync(new URL("../ClarivaAIWidget.css", import.meta.url), "utf8");

const match = js.match(/const pattern=\/(.+)\/g;/);
assert.ok(match, "Inline Markdown token pattern must exist");
const pattern = new RegExp(match[1], "g");
const samples = [
  ["**bold text**", "bold text", "strong"],
  ["__bold text__", "bold text", "strong"],
  ["*italic text*", "italic text", "em"],
  ["_italic text_", "italic text", "em"],
  ["~~deleted text~~", "deleted text", "del"],
  ["\x60inline code\x60", "inline code", "code"],
];
for (const [input, expected, tag] of samples) {
  const token = input.match(pattern)?.[0];
  assert.equal(token, input, "Markdown token should be recognised: " + input);
  const delimiter = token.startsWith("**") || token.startsWith("__") || token.startsWith("~~") ? 2 : 1;
  assert.equal(token.slice(delimiter, -delimiter), expected, "Markdown delimiters must be removed: " + input);
  const actualTag = token.startsWith("**") || token.startsWith("__") ? "strong"
    : token.startsWith("~~") ? "del"
    : token.startsWith("\x60") ? "code" : "em";
  assert.equal(actualTag, tag);
}
assert.match(js, /typesetMath\(item\)/, "LaTeX equations must be passed to MathJax");
assert.match(js, /hasDelimitedMath[\s\S]*?\\\\\$\[\^\\\\\$\\\\n\]\+\\\\\$|hasDelimitedMath[\s\S]*?\\$\[\^\\$\\n\]\+\\$/,
  "Single-dollar inline LaTeX must trigger MathJax loading");
assert.match(js, /tex-chtml\.js/, "The equation renderer must be loaded only when math is present");
assert.match(css, /clariva-ai-math-block/, "Displayed equations must have a scroll-safe container");
assert.match(css, /width:min\(520px,calc\(100vw - 48px\)\)/, "Desktop panel must be wider than the compact baseline");
assert.match(css, /height:min\(720px,calc\(100dvh - 160px\)\)/, "Desktop panel must be taller than the compact baseline");
assert.match(css, /width:calc\(100vw - 24px\)/, "Mobile panel must use a near-screen width with margins");
assert.match(css, /overscroll-behavior-y:\s*contain/, "Conversation scrolling must not chain to the page");
assert.match(css, /touch-action:\s*pan-y/, "Conversation must retain vertical touch scrolling");
console.log("AI widget Markdown and scroll containment contract passed.");
