import {readdirSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {join} from 'node:path';
import {uiText} from '../src/i18n/uiText.js';
import {test} from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {runInNewContext} from 'node:vm';
import {skeletonForPath} from '../src/components/routeSkeleton.js';
const source=readFileSync(new URL('../public/paypal-checkout.js',import.meta.url),'utf8');
function setup(blocked=false){
 const listeners={};let dispatched=0;
 const popup={closed:false,location:{href:''},focus(){},close(){this.closed=true;}};
 const window={open:()=>blocked?null:popup,addEventListener:(name,fn)=>{listeners[name]=fn;},dispatchEvent:()=>{dispatched++;}};
 class CustomEvent{constructor(type,options){this.type=type;this.detail=options.detail;}}
 runInNewContext(source,{window,location:{origin:'https://aprueba.example'},screen:{availHeight:900},screenX:0,screenY:0,outerWidth:1280,outerHeight:900,URL,CustomEvent});
 return {window,popup,callback:listeners.message,storage:listeners.storage,get dispatched(){return dispatched;}};
}
test('checkout popup preserves the parent and only navigates to PayPal Sandbox',()=>{
 const env=setup();assert.equal(env.window.apruebaCheckout.prepare(),true);
 assert.equal(env.window.apruebaCheckout.navigate('https://www.sandbox.paypal.com/checkout'),true);
 assert.equal(env.popup.location.href,'https://www.sandbox.paypal.com/checkout');
 for(const url of ['https://www.paypal.com/','https://evil.example/','javascript:alert(1)'])assert.equal(env.window.apruebaCheckout.navigate(url),false);
});
test('blocked popups return a recoverable result',()=>{const env=setup(true);assert.equal(env.window.apruebaCheckout.open('https://www.sandbox.paypal.com/checkout'),false);});
test('return notifications require the exact parent origin and popup source',()=>{
 const env=setup();env.window.apruebaCheckout.prepare();
 env.callback({origin:'https://evil.example',source:env.popup,data:{type:'aprueba:paypal-return'}});assert.equal(env.dispatched,0);
 env.callback({origin:'https://aprueba.example',source:{},data:{type:'aprueba:paypal-return'}});assert.equal(env.dispatched,0);
 env.callback({origin:'https://aprueba.example',source:env.popup,data:{type:'aprueba:paypal-return'}});assert.equal(env.dispatched,1);
});
test('route skeletons match the destination instead of always showing home',()=>{
 for(const [path,kind] of [['/arena','arena'],['/plan','plans'],['/comunidad','feed'],['/tutores','tutors'],['/plan-estudio','study-plan'],['/ajustes','form'],['/notificaciones','notifications']])assert.equal(skeletonForPath(path),kind);
});

test('literal API validation errors have English interface translations',()=>{
 function files(directory){return readdirSync(directory,{withFileTypes:true}).flatMap(entry=>entry.isDirectory()?files(join(directory,entry.name)):[join(directory,entry.name)]);}
 const messages=new Set();
 for(const file of files(fileURLToPath(new URL('../../aprueba_api/src/',import.meta.url))).filter(file=>file.endsWith('.js'))){
   const source=readFileSync(file,'utf8');
   for(const match of source.matchAll(/(?:\.fail|problem)\(\s*'([^'\n]+)'/g))messages.add(match[1]);
 }
 assert.ok(messages.size>90);
 for(const message of messages)assert.notEqual(uiText('en',message),message,'Missing translation: '+message);
});

test('storage fallback accepts the matching fresh checkout session without trusting payment status',()=>{
  const env=setup();let opening;
  env.window.open=url=>{opening=url;return env.popup;};
  env.window.apruebaCheckout.prepare();
  const session=new URL(opening,'https://aprueba.example').searchParams.get('session');
  const send=data=>env.storage({key:'aprueba:checkout-return',newValue:JSON.stringify(data)});
  send({session:'other-session',at:Date.now()});assert.equal(env.dispatched,0);
  send({session,at:Date.now()-120000});assert.equal(env.dispatched,0);
  send({session,at:Date.now()});assert.equal(env.dispatched,1);
  env.window.apruebaCheckout.close();
  send({session,at:Date.now()});assert.equal(env.dispatched,1);
});

test('PayPal return without opener signals the parent and closes instead of navigating inside the popup',()=>{
  const elements=Object.fromEntries(['return-title','return-message','return-link','return-help'].map(id=>[id,{textContent:'',addEventListener(name,fn){this[name]=fn;}}]));
  let signal,closed=0,closeLater;
  const returnSource=readFileSync(new URL('../public/paypal-return.js',import.meta.url),'utf8');
  runInNewContext(returnSource,{
    window:{opener:null,name:'',close(){closed++;}},
    document:{documentElement:{},getElementById:id=>elements[id]},
    location:{search:'?result=return',origin:'https://aprueba.example'},
    navigator:{language:'es'},URLSearchParams,
    localStorage:{getItem:()=>null,setItem:(key,value)=>{signal=JSON.parse(value);}},
    sessionStorage:{getItem:()=> 'fixture-checkout'},
    setTimeout:callback=>{closeLater=callback;},Date,
  });
  assert.equal(signal.session,'fixture-checkout');
  assert.equal(elements['return-link'].href,'#');
  assert.doesNotMatch(elements['return-title'].textContent,/no completado/);
  closeLater();assert.equal(closed,1);
  elements['return-link'].click({preventDefault(){}});assert.equal(closed,2);
});

test('checkout keeps its correlation when the PayPal window must be reopened', () => {
 const env=setup();env.window.apruebaCheckout.prepare();const session=env.window.apruebaCheckout.sessionId();
 env.popup.closed=true;env.window.apruebaCheckout.prepare();assert.equal(env.window.apruebaCheckout.sessionId(),session);
 env.window.apruebaCheckout.close();assert.equal(env.window.apruebaCheckout.sessionId(),null);
});
function returnPage(search, cachedSession=null) {
 const elements=Object.fromEntries(['return-title','return-message','return-link','return-help'].map(id=>[id,{textContent:'',addEventListener(name,fn){this[name]=fn;}}]));
 let signal,closed=0,later;
 const location={search,origin:'https://aprueba.example'};
 runInNewContext(readFileSync(new URL('../public/paypal-return.js',import.meta.url),'utf8'),{
  window:{opener:null,name:'',close(){closed++;}},document:{documentElement:{},getElementById:id=>elements[id]},
  location,navigator:{language:'es'},URLSearchParams,Date,
  localStorage:{getItem:()=>null,setItem:(key,value)=>{signal=JSON.parse(value);}},
  sessionStorage:{getItem:()=>cachedSession},setTimeout:fn=>{later=fn;},
 });
 return {elements,location,get signal(){return signal;},get closed(){return closed;},runTimer:()=>later?.()};
}
test('return in a new tab notifies the original checkout after PayPal loses opener and storage', () => {
 const page=returnPage('?result=return&target=web&session=fixture-checkout-session');
 assert.equal(page.signal.session,'fixture-checkout-session');assert.equal(page.elements['return-link'].href,'#');
 page.runTimer();assert.equal(page.closed,1);
});
test('Android return opens the installed app without forwarding tokens or claiming payment', () => {
 const page=returnPage('?result=return&target=android&subscription_id=UNTRUSTED&token=FAKE');
 assert.equal(page.elements['return-link'].href,'intent://app/plans?payment=return#Intent;scheme=aprueba;package=com.example.aprueba_app;end');
 assert.equal(page.signal,undefined);assert.doesNotMatch(page.elements['return-title'].textContent,/confirmado/);
 page.runTimer();assert.equal(page.location.href,page.elements['return-link'].href);
});
test('unmatched legacy return does not navigate to a protected login in a new tab', () => {
 const page=returnPage('?result=cancel');assert.equal(page.elements['return-link'].href,'#');
 page.elements['return-link'].click({preventDefault(){}});assert.equal(page.closed,1);
 assert.match(page.elements['return-help'].textContent,/pestaña original/);
});
