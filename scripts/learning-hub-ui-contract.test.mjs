import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

const html = readFileSync('LearningHub.html', 'utf8');
const js = readFileSync('LearningHub.js', 'utf8');
const learningCss = readFileSync('LearningHub.css', 'utf8');
const globalCss = readFileSync('Stylesheet.css', 'utf8');
const migration = readFileSync('supabase/migrations/20261215202838_learning_mode_question_counts_and_automatic_timing.sql', 'utf8');

for (const [id, label] of [
  ['learning-mode', 'Select practice type'],
  ['learning-level', 'Select academic level'],
  ['learning-course', 'Select a course'],
  ['learning-count', 'Select question count']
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

assert.match(html, /id="learning-duration-wrap"[^>]*hidden/);
assert.match(html, /id="learning-duration-display"/);
assert.doesNotMatch(html, /id="learning-duration"/);
assert.match(js, /CBT_COUNTS=\[40,45,50,60\]/);
assert.match(js, /QUIZ_COUNTS=\[20,30,40,60,100\]/);
assert.match(js, /count===40\?20:count===45\?25:30/);
assert.match(js, /p_duration_seconds:duration/);
assert.match(migration, /p_question_count not in \(40,45,50,60\)/);
assert.match(migration, /p_question_count not in \(20,30,40,60,100\)/);
assert.match(migration, /when 40 then 1200[\s\S]*when 45 then 1500[\s\S]*when 50 then 1800[\s\S]*when 60 then 1800/);
assert.match(migration, /v_duration_seconds := null/);
assert.match(migration, /<> p_question_count/);

assert.match(html, /id="learning-ai-thread"/);
assert.match(html, /id="learning-ai-prompt"[^>]*maxlength="4000"/);
assert.match(html, /id="learning-ai-send"/);
assert.doesNotMatch(html, /AI integration is not connected yet/);
assert.match(js, /functions\.invoke\('clariva-ai'/);
assert.match(js, /state\.aiMessages\.slice\(-4\)/);
assert.match(js, /function renderAiMessages\(\)/);
assert.match(learningCss, /\.learning-ai-thread/);

console.log('Learning Hub mode-specific counts, automatic CBT timing and sharing UI contract checks passed.');
