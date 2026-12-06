// Isolated Firebase emulators, free ports 4000/5179, Chrome and PLAYWRIGHT_MODULE are required.
import fs from 'node:fs';
import {pathToFileURL,fileURLToPath} from 'node:url';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {createRequire} from 'node:module';
import {randomUUID,createHash} from 'node:crypto';
import assert from 'node:assert/strict';
const root=fileURLToPath(new URL('../../',import.meta.url));
const out=process.env.APRUEBA_REVIEW_OUTPUT_DIR || fs.mkdtempSync(join(tmpdir(),'aprueba-checkout-groups-'));
const project=process.env.FIREBASE_PROJECT_ID;
if(!project?.startsWith('demo-'))throw Error('Use an isolated Firebase demo project');
Object.assign(process.env,{NODE_ENV:'test',VITE_API_BASE_URL:'/api/v1',FIREBASE_PROJECT_ID:project,FIRESTORE_EMULATOR_HOST:'127.0.0.1:8080',FIREBASE_AUTH_EMULATOR_HOST:'127.0.0.1:9099',PAYMENTS_MODE:'paypal-sandbox',PAYPAL_CLIENT_ID:'fixture',PAYPAL_CLIENT_SECRET:'fixture',PAYPAL_PLAN_UNI:'P-UNI',PAYPAL_PLAN_ALL:'P-ALL',PAYPAL_RETURN_ORIGIN:'http://localhost:5179',JWT_SECRET:'isolated-paypal-access-secret',JWT_REFRESH_SECRET:'isolated-paypal-refresh-secret'});
const {db,auth}=await import(pathToFileURL(root+'/aprueba_api/src/config/firebase.js'));
const {createApp}=await import(pathToFileURL(root+'/aprueba_api/src/app.js'));
const {practiceDate}=await import(pathToFileURL(root+'/aprueba_api/src/services/practice.js'));
const uid='checkout-ui-'+randomUUID(),email=uid+'@example.test',password='Isolated-ui-password-123',members=[uid,'member-'+randomUUID(),'member-'+randomUUID()],groupId=createHash('sha256').update(randomUUID()).digest('hex');
await auth.createUser({uid,email,password,emailVerified:true});
for(let i=0;i<members.length;i++)await db.collection('users').doc(members[i]).set({name:['Cuenta de prueba','Integrante de ejemplo','Estudiante con nombre completo de prueba'][i],email:i?members[i]+'@example.test':email,onboardingCompleted:true,plan:'free',planStatus:'none',selectedTests:['hist'],locale:'es',theme:'light',lastLoginDate:practiceDate(),medals:{bronze:2},createdAt:new Date()});
await db.collection('groups').doc(groupId).set({name:'Equipo de Historia',description:'Comparte estrategias y prepara la PAES con tu equipo.',visibility:'public',subjectTestId:'hist',ownerId:uid,memberIds:members,createdAt:new Date(),lastActivityAt:new Date()});
for(const member of members)await db.collection('groups').doc(groupId).collection('members').doc(member).set({role:member===uid?'owner':'member',joinedAt:new Date()});
const originalFetch=globalThis.fetch;let remote,paid=false;
globalThis.fetch=async(url,options={})=>{const u=new URL(url);if(u.hostname!=='api-m.sandbox.paypal.com')return originalFetch(url,options);const json=options.body?.startsWith('{')?JSON.parse(options.body):{};const result=value=>new Response(JSON.stringify(value),{status:200});
 if(u.pathname.endsWith('/oauth2/token'))return result({access_token:'fixture',expires_in:3600});
 if(u.pathname==='/v1/billing/subscriptions'&&options.method==='POST'){remote={id:'I-BROWSERFIXTURE',plan_id:json.plan_id,custom_id:json.custom_id,status:'APPROVAL_PENDING',returnUrl:json.application_context.return_url,cancelUrl:json.application_context.cancel_url};return result({...remote,links:[{rel:'approve',href:'https://www.sandbox.paypal.com/webapps/billing/subscriptions?ba_token=I-BROWSERFIXTURE'}]});}
 if(u.pathname.endsWith('/transactions'))return result({transactions:paid?[{id:'BROWSER-FIXTURE-SALE',status:'COMPLETED',time:new Date(Date.now()-10000).toISOString(),amount_with_breakdown:{gross_amount:{currency_code:'USD',value:'4.99'}}}]:[]});
 return result(remote);
};
const api=createApp().listen(4000,'127.0.0.1');await new Promise(r=>api.once('listening',r));
const {createServer}=await import(pathToFileURL(root+'/aprueba_student_web/node_modules/vite/dist/node/index.js'));const vite=await createServer({root:root+'/aprueba_student_web',server:{port:5179,strictPort:true}});await vite.listen();
const require=createRequire(import.meta.url),{chromium}=require(process.env.PLAYWRIGHT_MODULE);
const browser=await chromium.launch({headless:true,executablePath:'C:/Program Files/Google/Chrome/Application/chrome.exe'}),report={checks:[],screens:[],errors:[]};let page;
async function contrast(page){return page.locator('main').evaluate(root=>{
 const rgb=value=>{const v=value.match(/[\d.]+/g)?.map(Number);return value.startsWith('color(srgb ') ? v?.map((n,i)=>i<3?n*255:n) : v;}, luminance=arr=>arr.slice(0,3).map(v=>{v/=255;return v<=.04045?v/12.92:((v+.055)/1.055)**2.4;}).reduce((a,v,i)=>a+v*[.2126,.7152,.0722][i],0);
 const findings=[];
 for(const el of root.querySelectorAll('*')){
  if(![...el.childNodes].some(n=>n.nodeType===3&&n.textContent.trim())||el.closest('[aria-hidden=true],button:disabled,details:not([open])>p'))continue;
  const rect=el.getBoundingClientRect(),style=getComputedStyle(el);if(!rect.width||!rect.height||Number(style.opacity)<1)continue;
  let bg=null,gradient=false;for(let parent=el;parent;parent=parent.parentElement){const ps=getComputedStyle(parent);if(ps.backgroundImage!=='none'){gradient=true;break;}const color=rgb(ps.backgroundColor);if(color&&color.length===3){bg=color;break;}if(color&&color[3]===1){bg=color;break;}if(color&&color[3]>0){gradient=true;break;}}
  const fg=rgb(style.color);if(!bg||gradient||!fg||fg[3]===0)continue;
  const a=luminance(fg),b=luminance(bg),ratio=(Math.max(a,b)+.05)/(Math.min(a,b)+.05),size=parseFloat(style.fontSize),large=size>=24||(size>=18.66&&Number(style.fontWeight)>=700),minimum=large?3:4.5;
  if(ratio+.02<minimum)findings.push({text:el.textContent.trim().slice(0,70),ratio:Math.round(ratio*100)/100,fg:style.color,bg:bg.slice(0,3),size});
 }
 return findings;
});}
try{
 const context=await browser.newContext({viewport:{width:1440,height:1000},permissions:['clipboard-read','clipboard-write'],reducedMotion:'reduce'});await context.route('https://www.sandbox.paypal.com/**',route=>route.fulfill({contentType:'text/html',body:'<h1>Proveedor de pago simulado</h1>'}));page=await context.newPage();page.on('pageerror',e=>report.errors.push(e.message));
 await page.goto('http://localhost:5179/login');await page.locator('#login-email').fill(email);await page.locator('#login-password').fill(password);await page.locator('button[type=submit]').click();await page.waitForURL('http://localhost:5179/');
 await page.goto('http://localhost:5179/plan');const popupPromise=context.waitForEvent('page');await page.getByRole('button',{name:'Suscribirme con PayPal',exact:true}).last().click();const popup=await popupPromise;await popup.waitForURL('https://www.sandbox.paypal.com/**');
 assert.equal((await db.collection('users').doc(uid).get()).data().plan,'free');assert.equal(new URL(remote.returnUrl).searchParams.get('target'),'web');assert.ok(new URL(remote.returnUrl).searchParams.get('session'));report.checks.push('Checkout carries web target and session; opening PayPal does not activate plan');
 const returned=await context.newPage();await returned.goto(remote.returnUrl).catch(e=>{if(!returned.isClosed())throw e;});await page.getByText('Pago confirmado. Ya puedes disfrutar de los beneficios de tu suscripción.').isVisible().then(visible=>assert(!visible));report.checks.push('Browser return alone does not grant paid access');
 remote.status='ACTIVE';paid=true;await page.getByText('Pago confirmado. Ya puedes disfrutar de los beneficios de tu suscripción.').waitFor({timeout:20000});assert.equal(new URL(page.url()).pathname,'/plan');assert.equal((await db.collection('users').doc(uid).get()).data().plan,'all');report.checks.push('Return in a new tab without opener updates the original signed-in window after server payment verification');await page.screenshot({path:out+'/paypal-confirmed-original-tab.png'});await page.getByRole('button',{name:'Continuar estudiando',exact:true}).click();
 let detailRequests=0;page.on('request',r=>{if(new URL(r.url()).pathname==='/api/v1/groups/'+groupId)detailRequests++;});
 for(const [lang,theme,width] of [['es','light',1440],['es','dark',1440],['en','dark',1440],['en','light',1440],['es','light',390],['es','dark',390],['en','dark',390],['en','light',390]]){
  await page.setViewportSize({width,height:1000});await page.goto('http://localhost:5179/grupos?groupId='+groupId);await page.locator('.group-metrics').waitFor();await page.getByRole('combobox',{name:/Idioma de la interfaz|Interface language/}).selectOption(lang);await page.waitForFunction(lang=>document.documentElement.lang===lang,lang);if(await page.evaluate(()=>document.body.classList.contains('dark'))!==(theme==='dark'))await page.getByRole('button',{name:/Cambiar tema|Change theme/}).click();await page.waitForFunction(dark=>document.body.classList.contains('dark')===dark,theme==='dark');await page.waitForFunction(()=>!document.documentElement.classList.contains('theme-reveal'));assert.equal(await page.locator('.group-members-table tbody tr').count(),3);const overflow=await page.evaluate(()=>document.documentElement.scrollWidth>innerWidth+1);assert.equal(overflow,false);assert.equal(await page.locator('.group-invite-code code').isVisible(),false);const contrastIssues=await contrast(page);assert.deepEqual(contrastIssues,[]);report.screens.push({lang,theme,width,overflow,contrastIssues,observedLocale:await page.evaluate(()=>document.documentElement.lang),observedDark:await page.evaluate(()=>document.body.classList.contains('dark'))});await page.screenshot({path:out+'/groups-'+lang+'-'+theme+'-'+width+'.png',fullPage:true});
 }
 await db.collection('users').doc(uid).update({locale:'es',theme:'light'});await page.setViewportSize({width:1440,height:1000});await page.reload();await page.locator('.group-metrics').waitFor();await page.getByRole('combobox',{name:/Idioma de la interfaz|Interface language/}).selectOption('es');await page.waitForFunction(()=>document.documentElement.lang==='es');
 await page.getByRole('button',{name:'Copiar enlace de invitación',exact:true}).click();assert((await page.evaluate(()=>navigator.clipboard.readText())).endsWith(groupId));await page.getByRole('button',{name:'Copiar código completo',exact:true}).click();assert.equal(await page.evaluate(()=>navigator.clipboard.readText()),groupId);report.checks.push('Invitation copy actions preserve the full code and link');
 const count=detailRequests;await page.getByRole('button',{name:'Actualizar estadísticas del grupo',exact:true}).click();await page.waitForTimeout(400);assert(detailRequests>count);
 await page.getByRole('button',{name:'Salir del grupo',exact:true}).click();await page.getByRole('button',{name:'Cancelar salida',exact:true}).click();assert((await db.collection('groups').doc(groupId).get()).data().memberIds.includes(uid));report.checks.push('Refreshing statistics reloads data; cancelling leave preserves membership');
 assert.deepEqual(report.errors,[]);
 console.log(JSON.stringify({checks:report.checks,screens:report.screens.length,errors:report.errors}));
}catch(error){report.failure=error.message;await page?.screenshot({path:out+'/browser-failure.png',fullPage:true}).catch(()=>{});throw error;}
finally{fs.writeFileSync(out+'/browser-result.json',JSON.stringify(report,null,2));await browser.close();await vite.close();await new Promise(r=>api.close(r));globalThis.fetch=originalFetch;await db.recursiveDelete(db.collection('groups').doc(groupId));for(const member of members)await db.recursiveDelete(db.collection('users').doc(member));await auth.deleteUser(uid);await db.collection('paypalSandboxSubscriptions').doc('I-BROWSERFIXTURE').delete();}
