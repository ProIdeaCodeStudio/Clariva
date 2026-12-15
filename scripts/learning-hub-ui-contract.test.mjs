import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

const html = readFileSync('LearningHub.html', 'utf8');
const js = readFileSync('LearningHub.js', 'utf8');
const learningCss = readFileSync('LearningHub.css', 'utf8');
const globalCss = readFileSync('Stylesheet.css', 'utf8');

for (const [id, label] of [
  ['learning-mode', 'Select practice type'],
  ['learning-level', 'Select academic level'],
  ['learning-course', 'Select a course'],
  ['learning-count', 'Select question count'],
  ['learning-duration', 'Select time limit']
]) {
  assert.match(html, new RegExp('id="' + id + '"[^>]*required'));
  assert.ok(html.includes(label), id + ' must start with a neutral placeholder');
}

assert.match(html, /CBT — timed exam simulation/);
assert.match(html, /Quick Quiz — untimed revision/);
assert.match(html, /id="learning-workspace"[^>]*hidden/);
assert.match(html, /id="learning-quick-quiz"[^>]*hidden/);
assert.match(html, /id="learning-session-actions"/);
assert.match(js, /const effectiveDuration=Number\(data\.duration_seconds\?\?duration\)/);
assert.match(js, /renderQuickQuiz\(\)/);
assert.match(js, /state\.mode=mode/);
assert.match(js, /learning-workspace-title/);
assert.match(js, /learning-return-setup/);
assert.match(learningCss, /\.learning-workspace/);
assert.match(learningCss, /\.learning-quiz-question/);

for (const selector of [
  '.document-share-dialog{',
  '.document-share-dialog::backdrop',
  '.document-share-panel{',
  '.document-share-result input{',
  '.document-share-link-row{'
]) assert.ok(globalCss.includes(selector), 'Missing share-dialog style: ' + selector);

console.log('Learning Hub and document-sharing UI contract checks passed.');
