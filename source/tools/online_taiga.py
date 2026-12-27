# the Taiga crew online: both phones must agree after every power, the rivalry, a pierced throw and a catch
from playwright.sync_api import sync_playwright as P
import subprocess,time
b1=subprocess.Popen(['node','tools/broker.js','9113']); time.sleep(1)
X=lambda g,c:g.evaluate("c=>__x(c)",c)
try:
 with P() as p:
  br=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
  def pg(ch,name):
    g=br.new_context(viewport={'width':390,'height':780}).new_page(); g.on('pageerror',lambda e:print(name,'ERR',str(e)[:300])); g.add_init_script("window.SB_K8=1;window.SB_PEER={host:'127.0.0.1',port:1,path:'/x'};window.SB_RELAY=['ws://127.0.0.1:9113'];window.VO=[];localStorage.setItem('sbroyale',JSON.stringify({char:%d,name:'%s',seen:true,log:99,fill:4}));for(const f of['drawElements','drawElementsInstanced','drawArrays'])WebGL2RenderingContext.prototype[f]=function(){};"%(ch,name)); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1000); return g
  h=pg(23,'Hunt'); f=pg(24,'Bear'); h.click('#bnet'); h.click('#mk'); h.wait_for_selector('#rc'); c=h.inner_text('#rc').strip(); f.click('#bnet'); f.fill('#jc',c); f.click('#jf .big'); f.wait_for_selector('#mych',timeout=30000); h.wait_for_timeout(1500); X(h,"lurker=()=>{const b=seats.filter(s=>s.bot);b[0].char=25;b[1].char=26}"); print(X(h,"seats.map(s=>s.name+':'+W.CH[s.char].n).join(' ')")); h.click('#go')
  ok=lambda:[x.wait_for_function("__sb.V&&(__sb.V.over||__x('phaseV')==='pick')",timeout=150000) for x in(h,f)]
  for k,plan in enumerate(["shoot","payback","rage","giant","gunback","pounce","catch","pierce","bandage"]):
    ok(); X(h,"""(()=>{clearTimeout(timer);const K='%s';M.round=4;M.gift=false;M.players.forEach(p=>{p.pow=1;p.ammo=3;p.hp=3;p.fort=2;p.alive=true;p.saved=false;p.frozen=false;p.cool=0});M.over=false;V=clone(M);Net.all({t:'round',m:V,ev:[],secs:60});pickPhase([],60);acts={};const by=c=>M.players.find(p=>p.char===c),H=by(23),G=by(24),L=by(25),U=by(26);M.players.forEach(p=>acts[p.id]={t:'load'});if(K==='shoot'||K==='gunback')acts[H.id]={t:'power',to:G.id};if(K==='rage')acts[G.id]={t:'power'};if(K==='giant'||K==='payback')acts[G.id]={t:'throw',to:H.id};if(K==='bandage'){L.bleed=H.id;G.bleed=H.id;V=clone(M);acts[L.id]={t:'bandage'}}if(K==='pounce')acts[L.id]={t:'power',to:H.id};if(K==='catch'){acts[U.id]={t:'power'};acts[H.id]={t:'throw',to:U.id};acts[L.id]={t:'throw',to:U.id}}if(K==='pierce'){acts[H.id]={t:'power',to:L.id};acts[L.id]={t:'throw',to:H.id}}resolveNow()})();0"""%plan)
    [x.wait_for_function("__x('phaseV')!=='pick'",timeout=30000) for x in(h,f)]; ok(); a,b=[X(g,"JSON.stringify(V.players.map(p=>[W.CH[p.char].n,p.hp,p.ammo,p.pow,p.fd,p.bleed||0]))") for g in(h,f)]; print(plan,'same' if a==b else 'DIFF',a)
  print(X(h,"JSON.stringify([W.info(),document.body.className,$('cine').className])"))
  for g,n in((h,'host'),(f,'friend')):
    vo=g.evaluate('VO'); print(n,[v['n'] for v in vo],'overlaps',[a['n']+'/'+b['n'] for a,b in zip(vo,vo[1:]) if b['t']<a['t']+a['d']-.05])
finally: b1.kill()
