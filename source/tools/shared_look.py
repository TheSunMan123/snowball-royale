# Night eyes in raids: pictures with a bot Hoot, then two people online, then one phone
from playwright.sync_api import sync_playwright as P
import subprocess,time
b1=subprocess.Popen(['node','tools/broker.js','9101']); time.sleep(1)
A=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']
X=lambda g,c:g.evaluate("c=>__x(c)",c)
S="JSON.stringify([phase,phaseV,V.round,V.players.map(p=>p.char),lookers,team,choice,kept,$('hint').textContent,$('bint').innerText,$('done').hidden])"
try:
 with P() as p:
  br=p.chromium.launch(args=A)
  def pg(char,shot,name,rel=False):
    g=br.new_context(viewport={'width':390,'height':780}).new_page(); g.on('pageerror',lambda e:print(name,'ERR',str(e)[:300]))
    g.add_init_script("window.SB_K8=1;window.SB_PEER={host:'127.0.0.1',port:1,path:'/x'};window.SB_RELAY=['ws://127.0.0.1:9101'];localStorage.setItem('sbroyale',JSON.stringify({char:%d,dif:2,name:'%s',seen:true,log:99}));"%(char,name)+("" if shot else "for(const f of['drawElements','drawElementsInstanced','drawArrays'])WebGL2RenderingContext.prototype[f]=function(){};"))
    g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1000); return g
  # 1. bot Hoot, me as a snowman
  g=pg(0,True,'Sunny'); g.click('.raidb.krampus'); g.click('#go'); g.click('#go'); g.wait_for_function("__sb.phase==='pick'",timeout=120000); g.wait_for_timeout(1500)
  X(g,"(()=>{const h=M.players.find(p=>p.char===11)||M.players[2];h.char=11;h.pow=1;M.round=4;M.intent={k:'swipe',to:['p0',M.players[0].id].filter((x,i,a)=>M.players.some(p=>p.id===x))};V=clone(M);M.players.forEach(p=>{if(p.boss)acts[p.id]={t:'boss'};else if(p.id!==me)acts[p.id]=p===h?{t:'power'}:{t:'load'}});M.players[0].ammo=2;V=clone(M);acts[me]={t:'throw',to:'boss'};choice=acts[me];resolveNow()})()")
  g.wait_for_timeout(2500); print('bot owl',X(g,S)); g.screenshot(path='ht_0.png'); g.click('[data-m=block]'); g.wait_for_timeout(200); print('changed',X(g,"JSON.stringify([acts[me],kept,pend.size])")); g.wait_for_function("__sb.phase==='show'",timeout=5000); print('resolved early'); g.close()
  # 2. online: Hoot hosts, a friend keeps then changes
  h=pg(11,False,'Owl'); f=pg(0,False,'Friend'); h.click('.raidb.dragon'); h.click('#rnet'); h.wait_for_selector('#rc'); c=h.inner_text('#rc').strip(); f.click('#bnet'); f.fill('#jc',c); f.click('#jf .big'); f.wait_for_selector('#mych',timeout=30000); h.wait_for_timeout(800); h.click('#go')
  [x.wait_for_function("__sb.V&&__x('phaseV')==='pick'",timeout=120000) for x in(h,f)]
  def night(k):
    X(h,"(()=>{clearTimeout(timer);M.round=4+%d;M.players.forEach(p=>{p.pow=1;p.ammo=2;p.hp=3;p.fort=2});M.intent={k:'icicle',to:[M.players[1].id]};V=clone(M);Net.all({t:'round',m:V,ev:[],secs:60});pickPhase([],60)})()"%k); h.wait_for_timeout(900)
    X(f,"choose({t:'load'})"); h.wait_for_timeout(500); X(h,"choose({t:'power'})"); X(h,"(M.players.forEach(p=>{if(p.bot&&!p.boss&&!acts[p.id])acts[p.id]={t:'load'}}),ready(me))"); h.wait_for_timeout(1500); print(' host',X(h,S)); print(' friend',X(f,S))
  night(0); f.click('#done'); h.wait_for_timeout(300); print('friend kept, still waiting for owl:',X(h,"phase+' '+pend.size")); X(h,"choose({t:'throw',to:'boss'})"); h.wait_for_timeout(200); aa=X(h,"JSON.stringify(acts)"); print(aa); h.wait_for_function("__sb.phase==='show'",timeout=4000)
  [x.wait_for_function("__sb.V&&__x('phaseV')==='pick'",timeout=120000) for x in(h,f)]
  night(1); X(h,"choose({t:'throw',to:'boss'})"); h.wait_for_timeout(900); print('owl done, waits for friend:',X(h,"phase+' '+pend.size")); X(f,"choose({t:'block'})"); h.wait_for_timeout(300); print(X(h,"JSON.stringify(acts)")); h.wait_for_function("__sb.phase==='show'",timeout=4000)
  [x.wait_for_function("__sb.V&&__x('phaseV')==='pick'",timeout=120000) for x in(h,f)]
  night(2); X(h,"choose({t:'throw',to:'boss'})"); t=time.time(); f.close(); h.wait_for_function("__sb.phase==='show'",timeout=12000); print('friend left, resolved after %.1fs'%(time.time()-t))
finally: b1.kill()
