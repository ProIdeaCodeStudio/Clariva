(() => {
 'use strict';
 if (window.__clarivaAIWidgetLoaded) return;
 window.__clarivaAIWidgetLoaded = true;
 let client=null,user=null,messages=[],busy=false,root=null;
 const $=id=>document.getElementById(id);
 function getClient(){try{if(typeof supabaseClient!=='undefined'&&supabaseClient)return supabaseClient;}catch(_){}if(window.__clarivaAIStandaloneClient)return window.__clarivaAIStandaloneClient;if(window.supabase?.createClient){window.__clarivaAIStandaloneClient=window.supabase.createClient('https://euadmjyyjtbbdyjgnoqg.supabase.co','sb_publishable_a3dhZzlwWPmFD9ixA6VuRg_MZC1X2Nj',{auth:{persistSession:true,autoRefreshToken:true,detectSessionInUrl:true}});return window.__clarivaAIStandaloneClient;}return null;}
 function appendInline(parent,text){
  const pattern=/(\*\*[^*]+\*\*|__[^_]+__|~~[^~]+~~|\*[^*\n]+\*|_[^_\n]+_|\x60[^\x60\n]+\x60)/g;
  let cursor=0,match;
  while((match=pattern.exec(text))){
   if(match.index>cursor)parent.append(document.createTextNode(text.slice(cursor,match.index)));
   const token=match[0];
   const delimiter=token.startsWith('**')||token.startsWith('__')||token.startsWith('~~')?2:1;
   const node=document.createElement(token.startsWith('**')||token.startsWith('__')?'strong':token.startsWith('~~')?'del':token.startsWith('\x60')?'code':'em');
   node.textContent=token.slice(delimiter,-delimiter);
   parent.append(node);cursor=pattern.lastIndex;
  }
  if(cursor<text.length)parent.append(document.createTextNode(text.slice(cursor)));
 }
 let mathJaxPromise=null;
 function typesetMath(container){
  const sourceText=container.textContent||'';const hasDelimitedMath=sourceText.includes('\\(')||sourceText.includes('\\[')||sourceText.includes('$');if(!hasDelimitedMath)return;
  const apply=()=>{if(window.MathJax?.typesetPromise)window.MathJax.typesetPromise([container]).catch(error=>console.warn('Clariva equation rendering failed:',error));};
  if(window.MathJax?.typesetPromise){apply();return;}
  if(!mathJaxPromise){
   window.MathJax={tex:{inlineMath:[['\\(','\\)'],['$','$']],displayMath:[['\\[','\\]'],['$$','$$']]},startup:{typeset:false},options:{skipHtmlTags:['script','noscript','style','textarea','pre','code']}};
   mathJaxPromise=new Promise(resolve=>{
    const script=document.createElement('script');
    script.src='https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-chtml.js';
    script.async=true;script.onload=()=>resolve(true);script.onerror=()=>resolve(false);document.head.append(script);
   });
  }
  mathJaxPromise.then(loaded=>{if(loaded)apply();else mathJaxPromise=null;});
 }
 function renderMarkdown(container,source){
  container.replaceChildren();const lines=String(source||'').replace(/\r\n?/g,'\n').split('\n');let i=0;const fence=String.fromCharCode(96).repeat(3);
  while(i<lines.length){
   const line=lines[i],trimmed=line.trim();if(!trimmed){i++;continue;}
   const mathEnd=trimmed.startsWith('\\[')?'\\]':trimmed.startsWith('$$')?'$$':null;
   if(mathEnd){
    const math=[trimmed];i++;
    if(!trimmed.endsWith(mathEnd)||trimmed.length<=mathEnd.length*2){while(i<lines.length&&!lines[i].trim().includes(mathEnd))math.push(lines[i++]);if(i<lines.length)math.push(lines[i++].trim());}
    const block=document.createElement('div');block.className='clariva-ai-math-block';block.textContent=math.join('\n');container.append(block);continue;
   }
   if(trimmed.startsWith(fence)){const code=[];i++;while(i<lines.length&&!lines[i].trim().startsWith(fence))code.push(lines[i++]);if(i<lines.length)i++;const pre=document.createElement('pre'),block=document.createElement('code');block.textContent=code.join('\n');pre.append(block);container.append(pre);continue;}
   const heading=line.match(/^(#{1,4})\s+(.+)$/);if(heading){const h=document.createElement('h'+Math.min(heading[1].length+1,6));appendInline(h,heading[2]);container.append(h);i++;continue;}
   const listItem=line.match(/^\s*([-*+]|\d+[.)])\s+(.+)$/);if(listItem){const ordered=/^\d/.test(listItem[1]),list=document.createElement(ordered?'ol':'ul');while(i<lines.length){const item=lines[i].match(/^\s*([-*+]|\d+[.)])\s+(.+)$/);if(!item||/^\d/.test(item[1])!==ordered)break;const li=document.createElement('li');appendInline(li,item[2]);list.append(li);i++;}container.append(list);continue;}
   const paragraph=[];while(i<lines.length&&lines[i].trim()&&!/^(#{1,4})\s+/.test(lines[i])&&!lines[i].trim().startsWith(fence)&&!lines[i].trim().startsWith('\\[')&&!lines[i].trim().startsWith('$$')&&!/^\s*([-*+]|\d+[.)])\s+/.test(lines[i]))paragraph.push(lines[i++]);
   const p=document.createElement('p');paragraph.forEach((part,index)=>{if(index)p.append(document.createElement('br'));appendInline(p,part);});container.append(p);
  }
 }
 function addMessage(role,content){const item=document.createElement('article');item.className='clariva-ai-message'+(role==='user'?' is-user':'');if(role==='assistant'){item.classList.add('is-assistant');renderMarkdown(item,content);}else item.textContent=content;$('clariva-ai-thread').append(item);if(role==='assistant')typesetMath(item);$('clariva-ai-thread').scrollTop=$('clariva-ai-thread').scrollHeight;}
 function setStatus(text){const n=$('clariva-ai-status');if(n)n.textContent=text||'';}
 function quotaStatusText(quota){
  if(!quota||!Number.isInteger(quota.user_remaining))return '';
  if(quota.user_remaining===0)return '0 AI requests remaining today. Your usage limit will reset tomorrow.';
  if(quota.global_remaining===0)return "Clariva's daily AI usage limit has been reached. AI assistance will be available again tomorrow.";
  return quota.user_remaining+' AI requests remaining today.';
 }
 function quotaLimitMessage(quota){
  if(quota?.user_remaining===0)return "You've reached your daily AI usage limit. Your usage limit will reset tomorrow.";
  if(quota?.global_remaining===0)return "Clariva's daily AI usage limit has been reached. AI assistance will be available again tomorrow.";
  return '';
 }
 async function refreshQuotaStatus(){if(!client||!user)return;try{const {data,error}=await client.rpc('get_clariva_ai_quota_status');if(error)throw error;const quota=Array.isArray(data)?data[0]:data;const status=quotaStatusText(quota);if(status)setStatus(status);}catch(error){console.warn('Clariva AI quota status unavailable:',error);}}
 function closePanel(){root?.classList.remove('is-open');$('clariva-ai-toggle')?.setAttribute('aria-expanded','false');}
 function openPanel(){if(!root){window.__clarivaAIOpenRequested=true;return;}root.classList.add('is-open');$('clariva-ai-toggle')?.setAttribute('aria-expanded','true');$('clariva-ai-prompt')?.focus();refreshQuotaStatus();}
 window.openClarivaAI=()=>openPanel();
 function removeWidget(){root?.remove();root=null;messages=[];user=null;}
 function render(){
  if(root)return;
  root=document.createElement('aside');root.className='clariva-ai-widget';root.innerHTML = `
   <section class="clariva-ai-panel" id="clariva-ai-panel" role="dialog" aria-label="Clariva AI Study Assistant" aria-modal="false">
    <header class="clariva-ai-head"><div class="clariva-ai-brand"><span class="clariva-ai-brand-mark"><svg viewBox="0 0 48 48" aria-hidden="true"><path d="M24 4 28.5 19.5 44 24 28.5 28.5 24 44 19.5 28.5 4 24 19.5 19.5Z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><path d="M37 4 38.5 9.5 44 11 38.5 12.5 37 18 35.5 12.5 30 11 35.5 9.5Z" fill="currentColor"/></svg></span><span><strong>Clariva AI</strong><small>Your study companion</small></span></div><button type="button" class="clariva-ai-close" id="clariva-ai-close" aria-label="Close assistant">×</button></header>
    <div class="clariva-ai-thread" id="clariva-ai-thread" aria-live="polite"><div class="clariva-ai-welcome">Hello! Ask me to explain a concept, work through a formula or help you understand a technical problem. I can make mistakes, so verify important details with your course materials.</div></div>
    <form class="clariva-ai-compose" id="clariva-ai-form"><textarea id="clariva-ai-prompt" maxlength="4000" rows="3" placeholder="Ask Clariva AI…" aria-label="Your question" required></textarea><div class="clariva-ai-compose-row"><small>Up to 4,000 characters</small><button type="submit" class="clariva-ai-send" id="clariva-ai-send">Send</button></div></form>
    <p class="clariva-ai-status" id="clariva-ai-status" role="status" aria-live="polite"></p>
   </section>
   <button type="button" class="clariva-ai-toggle" id="clariva-ai-toggle" aria-label="Open Clariva AI Study Assistant" aria-controls="clariva-ai-panel" aria-expanded="false"><svg viewBox="0 0 48 48" aria-hidden="true"><path d="M24 4 28.5 19.5 44 24 28.5 28.5 24 44 19.5 28.5 4 24 19.5 19.5Z" fill="none" stroke="#E8941A" stroke-width="2" stroke-linejoin="round"/><path d="M37 4 38.5 9.5 44 11 38.5 12.5 37 18 35.5 12.5 30 11 35.5 9.5Z" fill="#F5EDD8"/></svg></button>`;
  document.body.append(root);
  $('clariva-ai-toggle').addEventListener('click',()=>root.classList.contains('is-open')?closePanel():openPanel());
  $('clariva-ai-close').addEventListener('click',closePanel);
  $('clariva-ai-form').addEventListener('submit',send,true);
  document.addEventListener('keydown',e=>{if(e.key==='Escape')closePanel();});
  if(window.__clarivaAIOpenRequested){window.__clarivaAIOpenRequested=false;openPanel();}
 }
 async function send(event){
  event.preventDefault();event.stopPropagation();if(busy)return;
  const input=$('clariva-ai-prompt'),button=$('clariva-ai-send'),message=String(input.value||'').trim();
  if(!message){setStatus('Enter a question before sending.');return;}
  if(message.length>4000){setStatus('Keep your question within 4,000 characters.');return;}
  if(!client||!user){setStatus('Your sign-in session is unavailable. Please sign in again.');return;}
  busy=true;button.disabled=true;button.textContent='Thinking…';input.disabled=true;setStatus('Preparing an explanation…');
  try{
   const {data,error}=await client.functions.invoke('clariva-ai',{body:{message,history:messages.slice(-4)}});
   if(error){let payload=null;try{if(error.context&&typeof error.context.json==='function')payload=await error.context.json();}catch(_){}const wrapped=new Error(payload?.error||error.message||'The assistant could not complete your request.');wrapped.quota=payload;throw wrapped;}
   if(!data||typeof data.answer!=='string'||!data.answer.trim())throw new Error(data?.error||'The assistant returned an empty response.');
   messages.push({role:'user',content:message},{role:'assistant',content:data.answer});addMessage('user',message);addMessage('assistant',data.answer);input.value='';
   setStatus(quotaStatusText(data)||'Response received.');
  }catch(error){
   const quota=error?.quota;
   const limitMessage=quotaLimitMessage(quota);
   setStatus(limitMessage||'The AI assistant is temporarily unavailable. Please try again shortly.');
   console.warn('Clariva AI widget request failed:',error);
  }finally{busy=false;button.disabled=false;button.textContent='Send';input.disabled=false;input.focus();}
 }
 async function verifyAndShow(candidate){
  if(!candidate){removeWidget();return;}client=getClient();if(!client)return;
  try{const {data,error}=await client.from('students').select('Verified,password_reset_required').eq('user_id',candidate.id).maybeSingle();if(error||!data||data.Verified!==true||data.password_reset_required===true){removeWidget();return;}user=candidate;render();await refreshQuotaStatus();}
  catch(_){removeWidget();}
 }
 async function initialise(){
  client=getClient();if(!client)return;
  try{const {data,error}=await client.auth.getUser();if(!error&&data?.user)await verifyAndShow(data.user);client.auth.onAuthStateChange((_event,session)=>{if(session?.user)verifyAndShow(session.user);else removeWidget();});}
  catch(error){console.warn('Clariva AI widget could not initialise:',error);}
 }
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',initialise,{once:true});else initialise();
})();