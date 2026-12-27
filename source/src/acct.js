// Player accounts and saved matches, kept in Supabase. The key below is the public one: it only lets the page call the
// sb_ functions in db/schema.sql, and each of those checks the login itself. The password never leaves the device unscrambled.
const Acct=(()=>{
const URL0='https://cozcqoiwwcqwpiudohkf.supabase.co',PUB='sb_publishable_X8nKPyPTEZk_vurNqbARfQ_hrF9vszs',base=()=>window.SB_DB||URL0;
const get=(k,d)=>{try{return JSON.parse(localStorage.getItem(k))||d}catch(e){return d}},put=(k,v)=>{try{v?localStorage.setItem(k,JSON.stringify(v)):localStorage.removeItem(k)}catch(e){}};
let saved=()=>{},logged=()=>{};let user=get('sbroyale_acct',null),wait=get('sbroyale_wait',[]),busy=false,on=()=>{},timer=0;if(!user||!user.token||!user.name)user=null;if(!Array.isArray(wait))wait=[];
async function call(f,b){const c=new AbortController(),t=setTimeout(()=>c.abort(),12000);try{const r=await fetch(`${base()}/rest/v1/rpc/${f}`,{method:'POST',headers:{'content-type':'application/json',apikey:PUB},body:JSON.stringify(b),signal:c.signal});if(!r.ok)return{error:'net'};return await r.json()||{error:'net'}}catch(e){return{error:'net'}}finally{clearTimeout(t)}}
const hash=async p=>[...new Uint8Array(await crypto.subtle.digest('SHA-256',new TextEncoder().encode('sbroyale-pw|'+p)))].map(b=>b.toString(16).padStart(2,'0')).join('');
const set=u=>{user=u;put('sbroyale_acct',u);if(u)put('sbroyale_had',1);on()};
async function enter(f,name,pass){let h;try{h=await hash(pass)}catch(e){return'secure'}const r=await call(f,{p_name:name,p_pass:h});if(r.error||!r.token)return r.error||'net';set({name:r.me.name,token:r.token,me:r.me});flush();logged();return''}
// a saved login is trusted right away, then checked. No connection keeps you logged in
async function resume(){if(!user)return;const u=user,r=await call('sb_me',{p_token:u.token,p_visit:true});if(user!==u)return;if(r.error==='login'){set(null);return'out'}if(r.me){user.me=r.me;user.name=r.me.name;set(user)}flush();logged()}
// matches wait in line on the device until they're saved, so a bad connection loses nothing
function record(m){if(!user)return;wait.push({who:user.name,m});wait=wait.slice(-100);put('sbroyale_wait',wait);return flush()}
async function flush(){clearTimeout(timer);if(busy||!user)return;busy=true;try{for(;;){const u=user,i=u?wait.findIndex(w=>w.who===u.name):-1;if(i<0)break;const w=wait[i],r=await call('sb_save',{p_token:u.token,p_match:w.m});if(user!==u&&(!user||user.name!==u.name))break;
  if(r.error==='login'){set(null);break}if(r.error==='net'||r.error==='slow'){timer=setTimeout(flush,r.error==='net'?20000:300000);break}
  wait=wait.filter(x=>x!==w);put('sbroyale_wait',wait);if(r.me){const was=user.me;user.me=r.me;set(user);saved(w.m,r,was)}}}finally{busy=false;on()}}
addEventListener('online',()=>flush());
return{enter,resume,record,flush,get user(){return user},get waiting(){return user?wait.filter(w=>w.who===user.name).length:0},get had(){return!!get('sbroyale_had',0)},onchange:f=>on=f,async display(n){const u=user;if(!u)return'login';const r=await call('sb_display',{p_token:u.token,p_name:n});if(user!==u||!r.me)return r.error||'net';u.me=r.me;set(u);return''},onsaved:f=>saved=f,onlogin:f=>logged=f,
 // story progress. The database keeps the best stars for each stage
 async story(s){const u=user;if(!u)return false;const r=await call('sb_story',{p_token:u.token,p_story:s});if(user!==u||!r.me)return false;u.me=r.me;set(u);return true},
 // online proof of owning Krampus: the player gets a ticket, the host checks it with the database
 async ticket(){if(!user)return'';const r=await call('sb_ticket',{p_token:user.token});return r.ticket||''},async owns(t){if(typeof t!=='string'||!t)return{};const r=await call('sb_owns',{p_ticket:t.slice(0,60)});return{8:r.krampus===true,12:r.shogun===true,19:r.horseman===true,22:r.mjolnir===true,37:r.king===true}},
 out(){const u=user;set(null);if(u)call('sb_logout',{p_token:u.token})},
 async password(o,n){if(!user)return'login';try{const r=await call('sb_password',{p_token:user.token,p_old:await hash(o),p_new:await hash(n)});return r.ok?'':r.error||'net'}catch(e){return'secure'}}}})();
