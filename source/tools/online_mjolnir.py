# Mjolnir as a surprise bot online: both phones must agree after the throw, the return, a blocked throw, a charge and the charged throw
from playwright.sync_api import sync_playwright as P
import subprocess,time
b1=subprocess.Popen(['node','tools/broker.js','9112']); time.sleep(1)
X=lambda g,c:g.evaluate("c=>__x(c)",c)
try:
 with P() as p:
  br=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
  def pg(ch,name):
    g=br.new_context(viewport={'width':390,'height':780}).new_page(); g.on('pageerror',lambda e:print(name,'ERR',str(e)[:300])); g.add_init_script("window.SB_K8=1;window.SB_PEER={host:'127.0.0.1',port:1,path:'/x'};window.SB_RELAY=['ws://127.0.0.1:9112'];window.VO=[];localStorage.setItem('sbroyale',JSON.stringify({char:%d,name:'%s',seen:true,log:99,fill:4}));for(const f of['drawElements','drawElementsInstanced','drawArrays'])WebGL2RenderingContext.prototype[f]=function(){};"%(ch,name)); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1000); return g
  h=pg(13,'Seal'); f=pg(13,'Friend'); h.click('#bnet'); h.click('#mk'); h.wait_for_selector('#rc'); c=h.inner_text('#rc').strip(); f.click('#bnet'); f.fill('#jc',c); f.click('#jf .big'); f.wait_for_selector('#mych',timeout=30000); h.wait_for_timeout(1500); print('friend can be Nick too:',X(h,"seats.map(s=>s.name+':'+W.CH[s.char].n).join(' ')")); X(h,"lurker=()=>{seats.find(s=>s.bot).char=22}"); h.click('#go')
  ok=lambda:[x.wait_for_function("__sb.V&&(__sb.V.over||__x('phaseV')==='pick')",timeout=150000) for x in(h,f)]
  for k,plan in enumerate(["thunder","back","fort","back","charge","charged"]):
    ok(); X(h,"""(()=>{clearTimeout(timer);M.round=4;M.gift=false;M.players.forEach(p=>{if('%s'==='thunder'||'%s'==='fort')p.pow=1;p.ammo=3;p.hp=p.hp<2?3:p.hp;p.fort=2;p.alive=true;p.saved=false;p.frozen=false});M.over=false;V=clone(M);Net.all({t:'round',m:V,ev:[],secs:60});pickPhase([],60);acts={};const H=M.players.find(p=>p.char===22),me0=M.players[0],K='%s';M.players.forEach(p=>acts[p.id]={t:'load'});if(K==='thunder'||K==='fort')acts[H.id]={t:'power',to:me0.id};if(K==='fort')acts[me0.id]={t:'block'};if(K==='charge'){acts[H.id]={t:'block'};acts[me0.id]={t:'throw',to:H.id}}if(K==='charged')acts[H.id]={t:'throw',to:me0.id};resolveNow()})();0"""%(plan,plan,plan))
    [x.wait_for_function("__x('phaseV')!=='pick'",timeout=30000) for x in(h,f)]; ok(); a,b=[X(g,"JSON.stringify(V.players.map(p=>[p.hp,p.ammo,p.axe,!!p.charged]))") for g in(h,f)]; print(plan,'same' if a==b else 'DIFF',a,X(h,"JSON.stringify([W.info(),document.body.className,$('cine').className])"))
  for g,n in((h,'host'),(f,'friend')):
    vo=g.evaluate('VO'); print(n,[v['n'] for v in vo],'overlaps',[a['n']+'/'+b['n'] for a,b in zip(vo,vo[1:]) if b['t']<a['t']+a['d']-.05])
finally: b1.kill()
