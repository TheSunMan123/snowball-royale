from playwright.sync_api import sync_playwright as P
import http.server,threading,subprocess,time
b1=subprocess.Popen(['node','tools/broker.js','9101'])
H=type('H',(http.server.SimpleHTTPRequestHandler,),{'log_message':lambda *a:None}); srv=http.server.ThreadingHTTPServer(('127.0.0.1',8152),H); threading.Thread(target=srv.serve_forever,daemon=True).start(); time.sleep(2)
try:
  with P() as p:
    br=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    def pg(char,crew='[]',w=390,h=700):
        g=br.new_context(viewport={'width':w,'height':h}).new_page(); g.add_init_script("localStorage.getItem('sbroyale')||localStorage.setItem('sbroyale',JSON.stringify({name:'Sunny',seen:true,log:19,char:%d,fill:4,crew:%s}));window.VO=[];window.SB_PEER={host:'127.0.0.1',port:1,path:'/x'};window.SB_RELAY=['ws://127.0.0.1:9101'];for(const f of['drawElements','drawElementsInstanced','drawArrays'])WebGL2RenderingContext.prototype[f]=function(){};"%(char,crew)); g.on('pageerror',lambda e:print('ERR',str(e)[:300])); g.goto('http://127.0.0.1:8152/dbg.html'); return g
    X=lambda g,c:g.evaluate("c=>__x(c)",c)
    night=lambda g:g.evaluate("document.body.classList.contains('night')")
    info=lambda g:[X(g,'phaseV'),night(g),g.inner_text('#hint'),g.evaluate("document.querySelectorAll('.act.seen').length"),g.inner_text('#secs')]
    def join(n,char,c):
        j=pg(char); j.fill('#pname',n); j.click('#bnet'); j.fill('#jc',c); j.click('#jf .big'); j.wait_for_timeout(1800); return j
    h=pg(0); h.click('#bnet'); h.click('#mk'); h.wait_for_selector('#rc',timeout=30000); c=h.inner_text('#rc').strip(); o=join('Owl',11,c); w=join('Wen',1,c); h.click('#go')
    def pick():
        for g in (h,o,w): g.wait_for_function("__sb.phase==='pick'",timeout=60000)
    pick(); X(h,"M.round=4;M.players.forEach(p=>{p.ammo=3;p.pow=1});V=clone(M);Net.all({t:'sync',m:M,phase:'pick',left:14000,done:[]})"); h.wait_for_timeout(600)
    ids=X(h,"M.players.map(p=>p.id)"); oi=X(o,'me')
    def start():
        o.click('.mv.power'); X(h,"choose({t:'throw',to:'%s'})"%oi); w.click('.mv.block'); [g.wait_for_function("document.body.classList.contains('night')",timeout=15000) for g in (h,o,w)]
    start(); h.wait_for_timeout(500); print('host',info(h)); print('owl ',info(o)); print('wen ',info(w)); w.screenshot(path='oo_w.png')
    o.click('.mv.throw'); o.locator('.tag[data-id="host"]').click(force=True) if X(o,'choice')is None else 0; h.wait_for_function("__sb.phase==='show'",timeout=12000); h.wait_for_timeout(300); print('owl plays',X(h,"JSON.stringify([acts['%s'],pl('%s').pow])"%(oi,oi)),'night off',night(h),night(o))
    pick(); print('same state',len({X(g,"JSON.stringify(V.players.map(p=>[p.id,p.hp,p.ammo,p.pow,p.fort]))") for g in (h,o,w)})==1, X(o,"pl(me).pow"))
    # again, then the owl drops while looking
    def again(): X(h,"M.players.forEach(p=>{p.ammo=3;p.pow=1;p.hp=3;p.fort=2});M.round=5;V=clone(M);Net.all({t:'sync',m:M,phase:'pick',left:14000,done:[]})"); h.wait_for_timeout(500)
    again(); start(); url=o.url; o.reload(); o.wait_for_timeout(600); o.click('#bnet'); o.fill('#jc',c); o.click('#jf .big'); o.wait_for_timeout(1500); print('owl reloaded mid look:',info(o)); h.wait_for_function("__sb.phase==='show'",timeout=14000); print('resolved',X(h,"JSON.stringify(acts['%s'])"%oi))
    pick(); print('same state',len({X(g,"JSON.stringify(V.players.map(p=>[p.id,p.hp,p.ammo,p.pow]))") for g in (h,o,w)})==1)
    again(); start(); t=time.time(); h.wait_for_function("__sb.phase==='show'",timeout=14000); print('clock ran out after',round(time.time()-t,1),'s, played',X(h,"JSON.stringify(acts['%s'])"%oi),X(h,"pl('%s').pow"%oi)); pick()
    again(); start(); X(o,"Net.close()"); t=time.time(); h.wait_for_function("__sb.phase==='show'",timeout=30000); print('owl left, bot finished after',round(time.time()-t,1)); h.wait_for_function("__sb.phase==='pick'",timeout=60000)
    vo=h.evaluate("VO"); print('announcer',[v['n'] for v in vo],'overlaps',[a['n']+'/'+b['n'] for a,b in zip(vo,vo[1:]) if b['t']<a['t']+a['d']-.05])
    # one phone with two owls
    g=pg(0,'[["Ann",11],["Bob",0],["Cy",11]]'); g.click('#bpass'); g.click('#go'); g.wait_for_function("__sb.V&&__sb.V.round===1&&__sb.phase==='pick'",timeout=60000); g.wait_for_timeout(500); X(g,"M.round=4;M.players.forEach(p=>{p.ammo=3});V=clone(M);pickPhase([],0)"); g.wait_for_timeout(300)
    for m in ('power','block','power'): print(' ',g.inner_text('.hand h2')); g.click('.hand #go'); g.click('.mv.'+m); g.click('#done'); g.wait_for_timeout(300)
    g.wait_for_function("document.body.classList.contains('night')",timeout=9000)
    for i in range(2): g.wait_for_timeout(300); print('  look:',g.inner_text('.hand').replace('\n',' ')); print('  hidden before tap',g.evaluate("document.querySelectorAll('.act.seen').length")); g.click('.hand #go'); print('  sees',g.evaluate("[...document.querySelectorAll('.act.seen')].length"),g.inner_text('#hint')); g.click('.mv.load'); g.click('#done')
    g.wait_for_function("__sb.phase==='show'",timeout=9000); print('one phone done',X(g,"JSON.stringify([acts,V.players.map(p=>p.pow)])"),night(g))
finally: b1.kill()
