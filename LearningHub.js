(() => {
'use strict';
const $ = id => document.getElementById(id);
const CBT_COUNTS=[40,45,50,60],QUIZ_COUNTS=[40,45,50,60];
const cbtMinutes=count=>count===40?20:count===45?25:30;
function refreshQuestionCounts(){
 const mode=$('learning-mode').value,counts=mode==='cbt'?CBT_COUNTS:mode==='quiz'?QUIZ_COUNTS:[];
 const course=$('learning-course').value,topic=$('learning-topic').value;
 const pool=state.availableQuestions.filter(q=>String(q.course_code||'').toUpperCase()===String(course).toUpperCase()&&(!topic||q.topic===topic));
 const select=$('learning-count'),previous=Number(select.value);
 select.replaceChildren(new Option('Select question count','',{selected:true,disabled:true}));
 counts.forEach(n=>{const option=new Option(n+' questions'+(pool.length<n?' · '+pool.length+' available':''),String(n));option.disabled=pool.length<n;select.add(option);});
 select.disabled=!mode||!course;
 if(counts.includes(previous)&&pool.length>=previous)select.value=String(previous);
 const hint=$('learning-count-hint');
 if(hint)hint.textContent=!course?'Choose a level and course first.':pool.length?'This selection currently has '+pool.length+' eligible question'+(pool.length===1?'':'s')+'.':'No eligible questions are available for this selection yet.';
 refreshCbtTiming();
}
function refreshCbtTiming(){
 const cbt=$('learning-mode').value==='cbt',count=Number($('learning-count').value);
 $('learning-duration-wrap').hidden=!cbt||!CBT_COUNTS.includes(count);
 if(cbt&&CBT_COUNTS.includes(count))$('learning-duration-display').textContent=cbtMinutes(count)+' minutes';
}
const state = {client:null,user:null,profile:null,questions:[],availableQuestions:[],answers:{},attemptId:null,sessionActive:false,sessionCompleted:false,currentIndex:0,timerId:null,secondsLeft:0,decks:[],cards:[],cardIndex:0,showingBack:false,mode:'',maxLevel:100};
function status(message,error=false){const n=$('learning-global-status');if(n){n.textContent=message||'';n.dataset.state=error?'error':'info';}}
function panelStatus(message,error=false){const n=$('learning-question-status');n.textContent=message;n.dataset.state=error?'error':'info';}
function formatTime(s){return String(Math.floor(s/60)).padStart(2,'0')+':'+String(s%60).padStart(2,'0');}
function switchPanel(id){if(state.sessionActive||state.sessionCompleted)return;document.querySelectorAll('.learning-tab').forEach(b=>{const active=b.dataset.panel===id;b.classList.toggle('is-active',active);b.setAttribute('aria-selected',String(active));});document.querySelectorAll('.learning-panel').forEach(p=>p.hidden=p.id!==id);}
const optionId=o=>String(o?.id??o?.option_id??'');
const optionText=o=>String(o?.text??o?.label??o?.value??'');
async function initialise(){
 if(typeof supabaseClient==='undefined'||!supabaseClient){status('Clariva authentication is unavailable. Refresh the page and try again.',true);return;}
 state.client=supabaseClient;
 const {data:userData,error:userError}=await state.client.auth.getUser();
 if(userError||!userData?.user){window.location.replace('index.html#step-1');return;}
 state.user=userData.user;
 const {data:profile,error:profileError}=await state.client.from('students').select('Level,Role,Verified').eq('user_id',state.user.id).single();
 if(profileError||!profile||profile.Verified!==true){status('Your verified Clariva profile could not be loaded. Please sign in again.',true);return;}
 state.profile=profile;
 const role=String(profile.Role||'').toLowerCase();
 const currentLevel=['admin','owner'].includes(role)?500:Number.parseInt(String(profile.Level||'').replace(/\D/g,''),10);
 if(!Number.isInteger(currentLevel)||currentLevel<100){status('Your academic level is not available. Please update your academic profile.',true);return;}
 $('learning-profile-line').textContent=(profile.Level||'Academic profile')+' · '+(role==='student'?'Student account':'Administrative preview');
 state.maxLevel=currentLevel;
 Array.from($('learning-level').options).forEach(o=>{if(o.value)o.disabled=Number(o.value)>currentLevel;});
 $('learning-course').disabled=true;$('learning-topic').disabled=true;$('learning-count').disabled=true;
 await loadDecks(currentLevel);
}
async function loadAvailableCourses(level){
 const select=$('learning-course'),topic=$('learning-topic');select.disabled=true;topic.disabled=true;state.availableQuestions=[];
 select.replaceChildren(new Option('Loading courses…','',{selected:true,disabled:true}));
 topic.replaceChildren(new Option('Select a course first','',{selected:true,disabled:true}));
 $('learning-count').replaceChildren(new Option('Select a course first','',{selected:true,disabled:true}));$('learning-count').disabled=true;
 panelStatus('Checking the available question bank for '+level+' Level…');
 const {data,error}=await state.client.from('learning_questions').select('course_code,course_title,level,topic').or('review_status.in.(approved,published),and(provenance_class.eq.AI_GENERATED,review_status.not.in.(retired,superseded,rejected,quarantined))').eq('level',level).order('course_code');
 if(error){select.replaceChildren(new Option('Courses unavailable','',{selected:true,disabled:true}));panelStatus('The question bank could not be loaded yet. Please try again later.',true);console.warn(error);return;}
 state.availableQuestions=data||[];const unique=new Map();
 state.availableQuestions.forEach(r=>{const k=String(r.course_code||'').trim().toUpperCase();if(k&&!unique.has(k))unique.set(k,{...r,course_code:k});});
 select.replaceChildren(new Option(unique.size?'Select a course':'No courses available at this level','',{selected:true,disabled:true}));
 [...unique.values()].sort((a,b)=>a.course_code.localeCompare(b.course_code)).forEach(c=>select.add(new Option(c.course_title?c.course_code+' — '+c.course_title:c.course_code,c.course_code)));
 select.disabled=unique.size===0;const pill=document.querySelector('.learning-status-pill');
 if(unique.size){pill.textContent=unique.size+' course'+(unique.size===1?'':'s')+' available';panelStatus('Choose a course from the available '+level+' Level question bank.');}
 else{pill.textContent='Question bank in preparation';panelStatus('No practice questions are available for '+level+' Level yet.');}
 refreshTopics();
}
function refreshTopics(){
 const course=$('learning-course').value,select=$('learning-topic');
 const topics=[...new Set(state.availableQuestions.filter(q=>String(q.course_code||'').toUpperCase()===String(course).toUpperCase()).map(q=>String(q.topic||'').trim()).filter(Boolean))].sort((a,b)=>a.localeCompare(b));
 select.replaceChildren(new Option(course?'All topics':'Select a course first',''));
 topics.forEach(topic=>select.add(new Option(topic,topic)));
 select.disabled=!course||topics.length===0;refreshQuestionCounts();
}
async function startSession(event){
 event.preventDefault();if(state.attemptId)return;
 const mode=$('learning-mode').value,level=Number($('learning-level').value),count=Number($('learning-count').value),duration=mode==='cbt'?cbtMinutes(count)*60:null;
 const allowedCounts=mode==='cbt'?CBT_COUNTS:QUIZ_COUNTS;
 if(!mode||!Number.isInteger(level)||!allowedCounts.includes(count)||!$('learning-course').value){panelStatus('Complete each required selection before starting.',true);return;}
 const selectedCourse=$('learning-course').value,selectedTopic=$('learning-topic').value||null;
 const availableCount=state.availableQuestions.filter(q=>String(q.course_code||'').toUpperCase()===selectedCourse.toUpperCase()&&(!selectedTopic||q.topic===selectedTopic)).length;
 if(availableCount<count){panelStatus('This selection has '+availableCount+' eligible questions. Choose a course or topic with at least '+count+' questions.',true);return;}
 if(level>state.maxLevel){panelStatus('You can only practise your current or an earlier academic level.',true);return;}
 $('learning-start').disabled=true;panelStatus('Preparing your practice session…');
 const {data,error}=await state.client.rpc('start_learning_session',{p_mode:mode,p_level:level,p_department:null,p_course_code:selectedCourse,p_topic:selectedTopic,p_question_count:count,p_duration_seconds:duration});
 $('learning-start').disabled=false;
 if(error){panelStatus(error.message||'A practice session could not be started.',true);return;}
 const returnedQuestions=Array.isArray(data?.questions)?data.questions:[];
 if(!returnedQuestions.length){panelStatus('No questions were returned for this selection. Please choose another course or topic.',true);return;}
 if(mode==='cbt'&&Number(data.duration_seconds??duration)!==duration){panelStatus('The selected CBT time limit was not applied. Please try again.',true);return;}
 state.attemptId=data.attempt_id;state.questions=returnedQuestions;state.answers={};state.currentIndex=0;state.mode=mode;state.sessionActive=true;state.sessionCompleted=false;
 $('learning-session-form').hidden=true;$('learning-results').hidden=true;$('learning-workspace').hidden=false;document.body.classList.add('learning-session-active');window.scrollTo({top:0,behavior:'smooth'});
 $('learning-hero')?.setAttribute('hidden','');document.querySelector('.learning-tabs').hidden=true;
 document.querySelectorAll('.learning-panel').forEach(p=>p.hidden=true);
 $('learning-workspace-title').textContent=mode==='cbt'?'CBT practice':'Quick Quiz';
 $('learning-workspace-mode').textContent=mode==='cbt'?'TIMED CBT':'QUICK QUIZ';
 $('learning-workspace-description').textContent=mode==='cbt'?'Exam simulation · one question at a time · results after submission':'Untimed revision · all selected questions · results and explanations after submission';
 $('learning-session').hidden=mode!=='cbt';$('learning-quick-quiz').hidden=mode!=='quiz';
 $('learning-results').hidden=true;$('learning-return-setup').hidden=true;
 $('learning-previous').hidden=mode!=='cbt';$('learning-next').hidden=mode!=='cbt';$('learning-submit').hidden=false;$('learning-submit').textContent='Submit answers';
 if(mode==='cbt'){
   const effectiveDuration=duration;
   state.secondsLeft=effectiveDuration;$('learning-timer').textContent=formatTime(effectiveDuration);
   state.timerId=window.setInterval(()=>{state.secondsLeft--;$('learning-timer').textContent=formatTime(Math.max(0,state.secondsLeft));if(state.secondsLeft<=0)submitSession(true);},1000);
   renderQuestion();
 }else{
   $('learning-timer').textContent='';renderQuickQuiz();
 }
}
function renderQuestion(){
 const q=state.questions[state.currentIndex];if(!q)return;const total=state.questions.length;
 $('learning-progress').textContent='Question '+(state.currentIndex+1)+' of '+total;$('learning-progress-bar').style.width=((state.currentIndex+1)/total*100)+'%';const provenance=$('learning-question-provenance');const isAiGenerated=q.provenance_class==='AI_GENERATED';provenance.hidden=!isAiGenerated;provenance.textContent=isAiGenerated?'AI-generated practice question':'';$('learning-question-stem').textContent=q.stem;
 const box=$('learning-options');box.replaceChildren();
 (Array.isArray(q.options)?q.options:[]).forEach(o=>{const id=optionId(o),label=document.createElement('label');label.className='learning-option';const input=document.createElement('input');input.type='radio';input.name='learning-answer';input.value=id;input.checked=state.answers[q.id]===id;input.addEventListener('change',()=>state.answers[q.id]=id);const text=document.createElement('span');text.textContent=optionText(o);label.append(input,text);box.append(label);});
 $('learning-previous').disabled=state.currentIndex===0;$('learning-next').hidden=state.currentIndex===total-1;$('learning-submit').hidden=state.currentIndex!==total-1;
}
function renderQuickQuiz(){
 const box=$('learning-quick-questions');box.replaceChildren();
 state.questions.forEach((q,index)=>{
  const article=document.createElement('article');article.className='learning-quiz-question';
  const heading=document.createElement('h3');heading.textContent=(index+1)+'. '+q.stem;article.append(heading);
  if(q.provenance_class==='AI_GENERATED'){const label=document.createElement('p');label.className='learning-inline-status';label.textContent='AI-generated practice question';article.append(label);}
  const options=document.createElement('div');options.className='learning-options';
  (Array.isArray(q.options)?q.options:[]).forEach(o=>{
   const id=optionId(o),label=document.createElement('label');label.className='learning-option';
   const input=document.createElement('input');input.type='radio';input.name='learning-quiz-answer-'+q.id;input.value=id;input.checked=state.answers[q.id]===id;
   input.addEventListener('change',()=>{state.answers[q.id]=id;});
   const text=document.createElement('span');text.textContent=optionText(o);label.append(input,text);options.append(label);
  });
  article.append(options);box.append(article);
 });
 $('learning-previous').hidden=true;$('learning-next').hidden=true;$('learning-submit').hidden=false;
}
function moveQuestion(d){const n=state.currentIndex+d;if(n<0||n>=state.questions.length)return;state.currentIndex=n;renderQuestion();window.scrollTo({top:0,behavior:'smooth'});}
async function submitSession(timeExpired=false){
 if(!state.attemptId)return;if(state.timerId)window.clearInterval(state.timerId);
 $('learning-submit').disabled=true;$('learning-next').disabled=true;$('learning-previous').disabled=true;
 const answers=Object.entries(state.answers).map(([question_id,selected_option_id])=>({question_id,selected_option_id}));
 const {data,error}=await state.client.rpc('submit_learning_session',{p_attempt_id:state.attemptId,p_answers:answers});
 if(error){$('learning-submit').disabled=false;$('learning-next').disabled=false;$('learning-previous').disabled=false;$('learning-submit').hidden=false;$('learning-submit').textContent='Retry submission';status(error.message||'Your answers could not be submitted. Please retry.',true);return;}
 $('learning-session').hidden=true;$('learning-quick-quiz').hidden=true;$('learning-session-actions').hidden=true;$('learning-results').hidden=false;renderResults(data,timeExpired||data.expired===true);state.attemptId=null;state.sessionActive=false;state.sessionCompleted=true;$('learning-return-setup').hidden=false;
 $('learning-submit').disabled=false;$('learning-next').disabled=false;$('learning-previous').disabled=false;panelStatus('Your practice session has been submitted.');
}
function renderResults(result,timeExpired){
 const box=$('learning-results');box.replaceChildren();const h=document.createElement('h3');h.textContent=timeExpired?'Time is up — your answers were submitted':'Practice complete';
 const score=document.createElement('p');score.className='learning-result-score';score.textContent=result.score+' / '+result.maximum_score;
 const pct=document.createElement('p');pct.textContent=result.percentage+'% · '+result.correct_count+' correct out of '+result.question_count;box.append(h,score,pct);
 const map=new Map((result.results||[]).map(r=>[r.question_id,r]));
 state.questions.forEach((q,i)=>{const r=map.get(q.id),article=document.createElement('article');article.className='learning-result-item';const title=document.createElement('strong');title.textContent=(i+1)+'. '+q.stem;
 const correct=q.options.find(o=>optionId(o)===r?.correct_option_id),selected=q.options.find(o=>optionId(o)===r?.selected_option_id);
 const answer=document.createElement('p');answer.textContent=(r?.is_correct?'Correct. ':'Not quite. ')+'Correct answer: '+(correct?optionText(correct):'Not available')+(selected?' · Your answer: '+optionText(selected):' · Not answered');
 const explanation=document.createElement('p');explanation.textContent=r?.explanation||'No explanation has been added for this question yet.';article.append(title,answer,explanation);box.append(article);});
 const note=document.createElement('p');note.className='learning-inline-status';note.textContent='Review the explanations above before starting another practice session.';box.append(note);
}
async function loadDecks(maxLevel){
 const {data,error}=await state.client.from('learning_content_decks')
  .select('id,title,course_code,course_title,level,semester,topic,description')
  .eq('is_published',true).lte('level',maxLevel)
  .order('level').order('semester').order('course_code').order('title');
 if(error){$('learning-flashcard-status').textContent='Curated flashcards are being prepared. Please try again later.';console.warn('Curated deck query failed:',error);return;}
 state.decks=data||[];
 const select=$('learning-review-deck'),previous=select.value;
 select.replaceChildren(new Option('Select a course deck','',{selected:true,disabled:true}));
 state.decks.forEach(d=>{
  const label=[d.course_code,d.course_title,d.topic,d.title].filter(Boolean).join(' — ');
  select.add(new Option(label,d.id));
 });
 if(state.decks.some(d=>d.id===previous))select.value=previous;
 if(state.decks.length){
  $('learning-flashcard-empty').textContent='Choose a course deck to begin reviewing centrally prepared flashcards.';
  if(select.value)await loadReviewDeck(select.value);
 }else{
  $('learning-flashcard').hidden=true;
  $('learning-flashcard-empty').textContent='Course flashcards are being prepared. They will appear here automatically when available.';
 }
}
async function loadReviewDeck(deckId){
 if(!deckId){state.cards=[];$('learning-flashcard').hidden=true;$('learning-flashcard-empty').hidden=false;return;}
 const {data,error}=await state.client.from('learning_content_cards')
  .select('id,front,back,position,deck_id').eq('deck_id',deckId).eq('is_published',true).order('position');
 if(error){status('Flashcards could not be loaded.',true);console.warn(error);return;}
 const cards=data||[];
 const {data:progress,error:progressError}=await state.client.from('learning_card_progress')
  .select('card_id,review_count,last_reviewed_at').eq('user_id',state.user.id).in('card_id',cards.map(c=>c.id));
 if(progressError){status('Your flashcard review progress could not be loaded.',true);console.warn(progressError);return;}
 const progressByCard=new Map((progress||[]).map(p=>[p.card_id,p]));
 state.cards=cards.map(c=>({...c,review_count:progressByCard.get(c.id)?.review_count||0}));
 state.cardIndex=0;state.showingBack=false;
 $('learning-flashcard-empty').hidden=state.cards.length>0;
 $('learning-flashcard').hidden=state.cards.length===0;
 $('learning-shuffle').disabled=state.cards.length<2;
 if(state.cards.length)renderFlashcard();
 else $('learning-flashcard-empty').textContent='There are no published cards in this course deck yet.';
}
function renderFlashcard(){
 const c=state.cards[state.cardIndex];if(!c)return;$('learning-card-counter').textContent='CARD '+(state.cardIndex+1)+' OF '+state.cards.length;
 $('learning-card-text').textContent=state.showingBack?c.back:c.front;$('learning-card-flip').querySelector('.learning-card-side-label').textContent=state.showingBack?'ANSWER':'PROMPT';
 $('learning-card-flip').querySelector('.learning-card-hint').textContent=state.showingBack?'Tap to see the prompt':'Tap to reveal answer';
 $('learning-card-prev').disabled=state.cardIndex===0;$('learning-card-next').textContent=state.cardIndex===state.cards.length-1?'Start again':'Next card';
}
async function flipFlashcard(){
 state.showingBack=!state.showingBack;renderFlashcard();
 if(state.showingBack){
  const c=state.cards[state.cardIndex],now=new Date().toISOString();
  const nextCount=(c.review_count||0)+1;
  const {error}=await state.client.from('learning_card_progress').upsert(
   {user_id:state.user.id,card_id:c.id,review_count:nextCount,last_reviewed_at:now},
   {onConflict:'user_id,card_id'}
  );
  if(error){console.warn('Flashcard progress could not be saved:',error);$('learning-flashcard-status').textContent='Card shown, but review progress could not be saved.';}
  else{c.review_count=nextCount;}
 }
}
function shuffleCards(){for(let i=state.cards.length-1;i>0;i--){const j=Math.floor(Math.random()*(i+1));[state.cards[i],state.cards[j]]=[state.cards[j],state.cards[i]];}state.cardIndex=0;state.showingBack=false;renderFlashcard();}

function bindEvents(){
 document.querySelectorAll('.learning-tab').forEach(b=>b.addEventListener('click',()=>switchPanel(b.dataset.panel)));
 $('learning-open-global-ai')?.addEventListener('click',()=>document.getElementById('clariva-ai-toggle')?.click());
 $('learning-duration-wrap').hidden=true;$('learning-course').disabled=true;$('learning-topic').disabled=true;$('learning-count').disabled=true;
 refreshQuestionCounts();
 $('learning-level').addEventListener('change',async()=>{const level=Number($('learning-level').value);$('learning-course').value='';$('learning-topic').value='';$('learning-count').value='';state.availableQuestions=[];refreshTopics();if(Number.isInteger(level)&&level<=state.maxLevel&&level>=100)await loadAvailableCourses(level);else{$('learning-course').disabled=true;$('learning-topic').disabled=true;}});
 $('learning-course').addEventListener('change',()=>{$('learning-topic').value='';$('learning-count').value='';refreshTopics();});
 $('learning-topic').addEventListener('change',()=>{$('learning-count').value='';refreshQuestionCounts();});
 $('learning-mode').addEventListener('change',()=>{
  const mode=$('learning-mode').value;
  refreshQuestionCounts();
  $('learning-mode-hint').textContent=mode==='cbt'?'Timed exam simulation. Questions appear one at a time; results are shown after submission.':mode==='quiz'?'Untimed revision. All selected questions appear together; submit to see your score and explanations.':'Choose CBT for an exam-style test or Quick Quiz for untimed revision.';
 });
 $('learning-session-form').addEventListener('submit',startSession);
 $('learning-ai-form')?.addEventListener('submit',event=>{event.preventDefault();event.stopPropagation();},true);

 $('learning-count').addEventListener('change',refreshCbtTiming);
 $('learning-return-setup').addEventListener('click',()=>{
  $('learning-workspace').hidden=true;$('learning-session-form').hidden=false;$('learning-session-actions').hidden=false;
  $('learning-hero').hidden=false;document.querySelector('.learning-tabs').hidden=false;
  $('panel-cbt').hidden=false;document.querySelectorAll('.learning-panel').forEach(p=>{if(p.id!=='panel-cbt')p.hidden=true;});
  $('learning-results').hidden=true;state.questions=[];state.answers={};state.mode='';
  $('learning-session-form').reset();state.availableQuestions=[];$('learning-course').replaceChildren(new Option('Select academic level first','',{selected:true,disabled:true}));$('learning-course').disabled=true;$('learning-topic').replaceChildren(new Option('Select a course first',''));$('learning-topic').disabled=true;$('learning-count').replaceChildren(new Option('Select a course first','',{selected:true,disabled:true}));$('learning-count').disabled=true;refreshQuestionCounts();$('learning-mode-hint').textContent='Choose CBT for an exam-style test or Quick Quiz for untimed revision.';
 });
 $('learning-previous').addEventListener('click',()=>moveQuestion(-1));$('learning-next').addEventListener('click',()=>moveQuestion(1));$('learning-submit').addEventListener('click',()=>submitSession(false));
 $('learning-review-deck').addEventListener('change',e=>loadReviewDeck(e.target.value));
 $('learning-card-flip').addEventListener('click',flipFlashcard);$('learning-card-prev').addEventListener('click',()=>{if(state.cardIndex>0){state.cardIndex--;state.showingBack=false;renderFlashcard();}});
 $('learning-card-next').addEventListener('click',()=>{state.cardIndex=state.cardIndex===state.cards.length-1?0:state.cardIndex+1;state.showingBack=false;renderFlashcard();});
 $('learning-shuffle').addEventListener('click',shuffleCards);$('learning-sign-out').addEventListener('click',async()=>{await state.client.auth.signOut();window.location.replace('index.html#step-1');});
 window.addEventListener('beforeunload',e=>{if(state.attemptId){e.preventDefault();e.returnValue='';}});
}
document.addEventListener('DOMContentLoaded',()=>{bindEvents();initialise().catch(error=>{console.error('Learning Hub initialisation failed:',error);status('The Learning Hub could not be initialised. Refresh and try again.',true);});});
})();