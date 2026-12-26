from playwright.sync_api import sync_playwright as P
import http.server,threading,subprocess,time,urllib.request as U
b1=subprocess.Popen(['node','tools/broker.js','9101']); b2=subprocess.Popen(['node','db/local_server.mjs','9201'])
H=type('H',(http.server.SimpleHTTPRequestHandler,),{'log_message':lambda *a:None}); srv=http.server.ThreadingHTTPServer(('127.0.0.1',8154),H); threading.Thread(target=srv.serve_forever,daemon=True).start(); time.sleep(5)
try:
  with P() as p:
    br=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    def ctx(w=390,h=780): return br.new_context(viewport={'width':w,'height':h})
    def pg(c,hash='',draw=True):
        g=c.new_page(); g.add_init_script("window.SB_GATE=1;window.SB_DB='http://127.0.0.1:9201';window.SB_PEER={host:'127.0.0.1',port:1,path:'/x'};window.SB_RELAY=['ws://127.0.0.1:9101'];"+('' if draw else "for(const f of['drawElements','drawElementsInstanced','drawArrays'])WebGL2RenderingContext.prototype[f]=function(){};")); g.on('pageerror',lambda e:print('ERR',str(e)[:300])); g.goto('http://127.0.0.1:8154/dbg.html'+hash); g.wait_for_timeout(1800); return g
    X=lambda g,c:g.evaluate("c=>__x(c)",c)
    A=ctx(); g=pg(A); print('first visit: gate',g.is_visible('#gate'),'menu',g.is_visible('#menu')); g.screenshot(path='ac_0.png')
    def form(g,n,pw): g.fill('#an',n); g.fill('#ap',pw); g.is_visible('#ap2') and g.fill('#ap2',pw); g.click('#gok'); g.wait_for_timeout(900); return g.inner_text('#ge') if g.is_visible('#gate') else 'in'
    g.fill('#an','Sunny'); g.fill('#ap','snowman1'); g.fill('#ap2','snowmam1'); g.click('#gok'); g.wait_for_timeout(300); print('typo:',g.inner_text('#ge')); g.screenshot(path='ac_t.png')
    print(form(g,'S','abcdef'),'|',form(g,'Sunny','abc'),'|',form(g,'Sunny','snowman1'),'|',g.inner_text('#bme')); g.screenshot(path='ac_1.png')
    print('no plain password stored',"snowman1" not in g.evaluate("JSON.stringify(localStorage)"))
    g.reload(); g.wait_for_timeout(1500); print('reload stays in',g.is_visible('#menu'),g.inner_text('#bme'))
    # win a match against bots
    def win(g,lose=False):
        X(g,"Object.keys(acts).forEach(k=>delete acts[k])"); X(g,("M.players.forEach(p=>{if(p.id===me)p.hp=%s;else{p.hp=1;p.ammo=0}p.fort=2});M.round=6;V=clone(M);M.players.forEach((p,i)=>{acts[p.id]=p.id===me?{t:'blizzard'}:{t:'load'}});M.players.find(p=>p.id===me).item='blizzard'"%3) if not lose else "M.players.forEach(p=>{if(p.id===me){p.hp=1}else p.ammo=3});M.round=6;V=clone(M);M.players.forEach((p,i)=>{acts[p.id]=p.id===me?{t:'load'}:{t:'throw',to:me}})")
        X(g,"resolveNow()")
    g.click('#bsolo'); g.click('#go'); g.click('#go'); g.wait_for_function("__sb.phase==='pick'",timeout=90000); win(g); g.wait_for_selector('#end:not([hidden])',timeout=60000); g.wait_for_timeout(900); print('end note:',g.inner_text('#sv'),'|',g.inner_text('#ttl')); g.screenshot(path='ac_2.png')
    # no connection: keeps it, then saves
    U.urlopen('http://127.0.0.1:9201/down').read(); g.click('#re'); g.wait_for_function("__sb.V&&!__sb.V.over&&__sb.phase==='pick'",timeout=90000); win(g); g.wait_for_selector('#end:not([hidden])',timeout=60000); g.wait_for_timeout(700); print('offline:',g.inner_text('#sv'),'waiting',X(g,'Acct.waiting')); g.reload(); g.wait_for_timeout(1200); print('offline reload still in',g.inner_text('#bme')); U.urlopen('http://127.0.0.1:9201/up').read(); X(g,'Acct.flush()'); g.wait_for_timeout(1500); print('back online: waiting',X(g,'Acct.waiting'),'games',X(g,'Acct.user.me.games'))
    # raid, then leave a match
    X(g,"P.dif=2"); g.click('.raidb.krampus'); g.click('#go'); g.click('#pkg [data-c="11"]'); g.click('#go'); g.wait_for_function("__sb.phase==='pick'",timeout=90000); X(g,"M.round=5;M.players.forEach(p=>{if(p.boss)p.hp=1;else p.ammo=3});M.intent={k:'rest',to:[]};V=clone(M);M.players.forEach(p=>acts[p.id]=p.boss?{t:'boss'}:{t:'throw',to:'boss'});resolveNow()"); g.wait_for_selector('#end:not([hidden])',timeout=60000); g.click('#lv')
    g.click('#bsolo'); g.click('#go'); g.click('#go'); g.wait_for_function("__sb.phase==='pick'",timeout=90000); X(g,"M.round=4;V=clone(M)"); g.click('#bmenu'); print('leave note:',g.locator('#card .note').last.inner_text()); g.click('#qt'); g.wait_for_timeout(900); print('stats',X(g,"JSON.stringify(Acct.user.me)")[:330]); g.click('#bme'); g.wait_for_timeout(800); g.screenshot(path='ac_3.png')
    g.click('#cpw'); g.fill('#po','nope99'); g.fill('#pn','newpass1'); g.fill('#pn2','newpass1'); g.click('#cpf #go'); g.wait_for_timeout(600); print('change pw:',g.inner_text('#pe')); g.fill('#po','snowman1'); g.click('#cpf #go'); g.wait_for_timeout(700); print(' ',g.inner_text('#toast'))
    # another device, guest, invite link
    B=ctx(375,600); h=pg(B,draw=True); h.click('#gt [data-v=in]') ; print('other device:',form(h,'sunny','snowman1'),'|',form(h,'sunny','newpass1'),h.inner_text('#bme')); h.click('#bme'); h.click('#lo'); h.wait_for_timeout(300); print('log out -> gate',h.is_visible('#gate')); h.screenshot(path='ac_4.png'); h.click('#gg'); h.wait_for_timeout(500); print('guest: ',h.inner_text('#bme'),h.is_visible('#pname'),'| gate after guest reload:',end=' '); h.screenshot(path='ac_5.png'); h.reload(); h.wait_for_timeout(1000); print(h.is_visible('#gate'))
    g.click('#sx'); g.click('#bnet'); g.click('#mk'); g.wait_for_selector('#rc'); code=g.inner_text('#rc').strip(); C=ctx(844,390); k=pg(C,'#'+code); k.screenshot(path='ac_6.png'); k.click('#gt [data-v=new]'); print('invite link:',form(k,'Wen','abcdef'),'code filled',k.input_value('#jc')); k.click('#jf .big'); k.wait_for_selector('#mych',timeout=20000); g.wait_for_timeout(800); print('room',X(g,"seats.map(s=>s.name).join()")); g.click('#go')
    for z in (g,k): z.wait_for_function("__sb.phase==='pick'",timeout=90000)
    X(g,"M.round=5;M.players.forEach(p=>{p.hp=p.id===me?3:1;p.ammo=0});M.players.find(p=>p.id===me).item='blizzard';V=clone(M);M.players.forEach(p=>acts[p.id]=p.id===me?{t:'blizzard'}:{t:'load'});resolveNow()")
    for z in (g,k): z.wait_for_selector('#end:not([hidden])',timeout=60000)
    g.wait_for_timeout(1200); print('online saved:',g.inner_text('#sv'),X(g,'Acct.user.me.wins'),'|',k.inner_text('#sv'),X(k,"Acct.user.me.games+' '+Acct.user.me.wins"))
finally: b1.kill(); b2.kill()
