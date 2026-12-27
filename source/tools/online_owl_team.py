# Hoot in a team battle: his teammate sees the picks too and may change theirs
from playwright.sync_api import sync_playwright as P
import subprocess,time
b1=subprocess.Popen(['node','tools/broker.js','9109']); time.sleep(1)
X=lambda g,c:g.evaluate("c=>__x(c)",c)
try:
 with P() as p:
  br=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
  def pg(ch,name):
    g=br.new_context(viewport={'width':390,'height':780}).new_page(); g.on('pageerror',lambda e:print(name,'ERR',str(e)[:300])); g.add_init_script("window.SB_K8=1;window.SB_PEER={host:'127.0.0.1',port:1,path:'/x'};window.SB_RELAY=['ws://127.0.0.1:9109'];window.VO=[];localStorage.setItem('sbroyale',JSON.stringify({char:%d,name:'%s',seen:true,log:99,fill:4}));for(const f of['drawElements','drawElementsInstanced','drawArrays'])WebGL2RenderingContext.prototype[f]=function(){};"%(ch,name)); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1000); return g
  h=pg(13,'Seal'); f=pg(11,'Friend'); h.click('#bnet'); h.click('#mk'); h.wait_for_selector('#rc'); c=h.inner_text('#rc').strip(); f.click('#bnet'); f.fill('#jc',c); f.click('#jf .big'); f.wait_for_selector('#mych',timeout=30000); h.wait_for_timeout(1500); print('friend can be Nick too:',X(h,"seats.map(s=>s.name+':'+W.CH[s.char].n).join(' ')")); X(h,"P.teams=true;P.nt=2;pushLobby()"); h.wait_for_timeout(600); X(h,"seats.forEach(s=>s.team=s.bot?1:0);pushLobby()"); h.wait_for_timeout(600); h.screenshot(path='film/lob.png'); X(h,"$('go').click()")
  ok=lambda:[x.wait_for_function("__sb.V&&(__sb.V.over||__x('phaseV')==='pick')",timeout=150000) for x in(h,f)]
  ok(); print(X(h,"JSON.stringify(V.players.map(p=>[p.name,W.CH[p.char].n,p.team]))")); X(h,"(()=>{clearTimeout(timer);M.round=4;M.gift=false;M.players.forEach(p=>{p.ammo=2;p.pow=1});V=clone(M);Net.all({t:'round',m:V,ev:[],secs:60});pickPhase([],60);acts={}})();0"); f.wait_for_timeout(1500)
  X(h,"M.players.filter(p=>p.bot).forEach(p=>acts[p.id]={t:'throw',to:me})"); X(f,"choose({t:'power'})"); h.wait_for_timeout(500); X(h,"choose({t:'load'})"); h.wait_for_function("__x('phase')==='peek'",timeout=20000); f.wait_for_timeout(1800)
  for g,n in((h,'mate'),(f,'hoot')): print(n,'sees picks',X(g,"!!seen"),X(g,"[...document.querySelectorAll('.act.seen')].length"),X(g,"$('hint').textContent")); g.screenshot(path=f'film/ht_{n}.png')
  X(h,"choose({t:'block'})"); X(f,"choose({t:'throw',to:V.players.find(p=>p.bot).id})"); [x.wait_for_function("__x('phaseV')!=='pick'",timeout=30000) for x in(h,f)]; ok(); a,b=[X(g,"JSON.stringify(V.players.map(p=>[p.name,p.hp,p.ammo]))") for g in(h,f)]; print('same' if a==b else 'DIFF',a)
finally: b1.kill()
