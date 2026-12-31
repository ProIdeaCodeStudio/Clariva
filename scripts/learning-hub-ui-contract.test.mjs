import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

const html = readFileSync('LearningHub.html', 'utf8');
const js = readFileSync('LearningHub.js', 'utf8');
const learningCss = readFileSync('LearningHub.css', 'utf8');
const globalCss = readFileSync('Stylesheet.css', 'utf8');
const migration = readFileSync('supabase/migrations/20261216220000_learning_hub_dependencies_and_counts.sql', 'utf8');
const widget = readFileSync('ClarivaAIWidget.js', 'utf8');
const widgetCss = readFileSync('ClarivaAIWidget.css', 'utf8');
const aiFunction = readFileSync('supabase/functions/clariva-ai/index.ts', 'utf8');
const serviceWorker = readFileSync('service-worker.js', 'utf8');

for (const [id, label] of [
  ['learning-mode', 'Select practice type'],
  ['learning-level', 'Select academic level'],
  ['learning-course', 'Select a course'],
  ['learning-count', 'Select a course first']
]) {
  assert.match(html, new RegExp('id="' + id + '"[^>]*required'));
  assert.ok(html.includes(label), id + ' must start with a neutral placeholder');
}

assert.match(html, /CBT — timed exam simulation/);
assert.match(html, /Quick Quiz — untimed revision/);
assert.match(html, /id="learning-workspace"[^>]*hidden/);
assert.match(html, /id="learning-quick-quiz"[^>]*hidden/);
assert.match(html, /id="learning-session-actions"/);
assert.match(js, /const effectiveDuration=duration/);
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
assert.match(js, /QUIZ_COUNTS=\[40,45,50,60\]/);
assert.match(js, /count===40\?20:count===45\?25:30/);
assert.match(js, /p_duration_seconds:duration/);
assert.match(migration, /p_question_count not in \(40,45,50,60\)/);
assert.match(migration, /p_question_count not in \(40,45,50,60\)/);
assert.match(migration, /when 40 then 1200[\s\S]*when 45 then 1500[\s\S]*when 50 then 1800[\s\S]*when 60 then 1800/);
assert.match(migration, /v_duration_seconds:=null/);
assert.match(migration, /<>p_question_count/);

assert.match(html, /id="learning-open-global-ai"/);
assert.match(js, /state\.sessionActive\|\|state\.sessionCompleted/);
assert.match(js, /availableQuestions/);
assert.match(js, /function refreshTopics\(\)/);
assert.match(js, /window\.openClarivaAI/);
assert.match(learningCss, /\.learning-tabs\[hidden\].*display:none!important/);
assert.match(widget, /functions\.invoke\('clariva-ai'/);
assert.ok(!aiFunction.includes('\\`'), 'AI Edge Function must not contain escaped template delimiters');
assert.match(aiFunction, /function callGroq\(/);
assert.match(aiFunction, /function callCloudflare\(/);
assert.match(aiFunction, /record_clariva_ai_usage/);
assert.match(aiFunction, /failure\.retryable/);
assert.match(widget, /function renderMarkdown\(/);
assert.match(widget, /'strong':token\.startsWith\('~~'\)/);
assert.match(widget, /textContent=code\.join/);
assert.match(widgetCss, /\.clariva-ai-message\.is-assistant strong/);
assert.match(widget, /clariva-ai-form.*addEventListener\('submit',send,true\)/);
assert.match(widget, /auth\.getUser\(\)/);
assert.match(widget, /data\.Verified!==true/);
assert.match(widgetCss, /position:fixed/);
assert.match(widgetCss, /clariva-ai-float/);
assert.match(serviceWorker, /clariva-app-shell-v70/);
assert.match(serviceWorker, /Clariva-New-Year-Greetings-2026\\.jpg/);
for (const page of ['index.html','Undergraduates.html','AdminDashboard.html','OwnerDashboard.html','LearningHub.html','SharedDocument.html','privacy.html','terms.html','reset-password.html']) {
  const pageHtml = readFileSync(page, 'utf8');
  assert.match(pageHtml, /ClarivaAIWidget\.js\?v=20261218-1/);
  assert.match(pageHtml, /ClarivaAIWidget\.css\?v=20261218-1/);
}

console.log('Learning Hub dependent selectors, session state, global AI widget and server count contract checks passed.');
