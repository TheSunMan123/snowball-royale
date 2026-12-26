# Santa online: a host as Nick, a friend as Krampus, everyone sees the same thing. Then leaks after many sleighs
from playwright.sync_api import sync_playwright as P
import subprocess,time
b1=subprocess.Popen(['node','tools/broker.js','9101']); time.sleep(1)
X=lambda g,c:g.evaluate("c=>__x(c)",c)
try:
 with P() as p:
  br=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
  def pg(ch,name):
    g=br.new_context(viewport={'width':390,'height':780}).new_page(); g.on('pageerror',lambda e:print(name,'ERR',str(e)[:300])); g.add_init_script("window.SB_K8=1;window.SB_PEER={host:'127.0.0.1',port:1,path:'/x'};window.SB_RELAY=['ws://127.0.0.1:9101'];window.VO=[];localStorage.setItem('sbroyale',JSON.stringify({char:%d,name:'%s',seen:true,log:99,fill:4}));for(const f of['drawElements','drawElementsInstanced','drawArrays'])WebGL2RenderingContext.prototype[f]=function(){};"%(ch,name)); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1000); return g
  h=pg(4,'Santa'); f=pg(4,'Friend'); h.click('#bnet'); h.click('#mk'); h.wait_for_selector('#rc'); c=h.inner_text('#rc').strip(); f.click('#bnet'); f.fill('#jc',c); f.click('#jf .big'); f.wait_for_selector('#mych',timeout=30000); h.wait_for_timeout(1500); print('friend can be Nick too:',X(h,"seats.map(s=>s.name+':'+W.CH[s.char].n).join(' ')")); h.click('#go')
  ok=lambda:[x.wait_for_function("__sb.V&&(__sb.V.over||__x('phaseV')==='pick')",timeout=150000) for x in(h,f)]
  for k in range(6):
    ok(); X(h,"(()=>{clearTimeout(timer);M.round=4;M.gift=false;M.players.forEach(p=>{p.pow=1;p.ammo=2;p.hp=3;p.fort=2;p.alive=true;p.saved=false;p.frozen=false});M.over=false;V=clone(M);Net.all({t:'round',m:V,ev:[],secs:60});pickPhase([],60);acts={};const i=M.players.map(p=>p.id);if(%d===5)M.players[1].hp=1;M.players.forEach((p,n)=>acts[p.id]=n===0?{t:'power',to:i[1]}:n===1&&%d===2?{t:'power',to:i[0]}:n===2?{t:'throw',to:i[0]}:{t:'load'});resolveNow()})()"%(k,k)); [x.wait_for_function("__x('phaseV')!=='pick'",timeout=30000) for x in(h,f)]; ok(); a,b=X(h,"JSON.stringify(V.players.map(p=>[p.hp,p.ammo,p.alive]))"),X(f,"JSON.stringify(V.players.map(p=>[p.hp,p.ammo,p.alive]))"); print(k,'same' if a==b else 'DIFF',a,X(h,"JSON.stringify([W.info(),document.body.className,$('cine').className])"))
  for g,n in((h,'host'),(f,'friend')):
    vo=g.evaluate('VO'); print(n,[v['n'] for v in vo],'overlaps',[a['n']+'/'+b['n'] for a,b in zip(vo,vo[1:]) if b['t']<a['t']+a['d']-.05])
finally: b1.kill()
