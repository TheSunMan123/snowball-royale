# the Shogun's menus, shards and ownership online
from playwright.sync_api import sync_playwright as P
import http.server,threading,subprocess,time,urllib.request as U,urllib.parse as Q
b1=subprocess.Popen(['node','tools/broker.js','9101']); b2=subprocess.Popen(['node','db/local_server.mjs','9201'])
H=type('H',(http.server.SimpleHTTPRequestHandler,),{'log_message':lambda *a:None}); srv=http.server.ThreadingHTTPServer(('127.0.0.1',8156),H); threading.Thread(target=srv.serve_forever,daemon=True).start(); time.sleep(5)
sql=lambda q:U.urlopen('http://127.0.0.1:9201/sql?'+Q.quote(q)).read().decode()
try:
  with P() as p:
    br=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    X=lambda g,c:g.evaluate("c=>__x(c)",c)
    def pg(name=None,shards=0,shot=False,vp=(390,780)):
        g=br.new_context(viewport={'width':vp[0],'height':vp[1]}).new_page(); g.add_init_script("window.SB_GATE=1;window.SB_DB='http://127.0.0.1:9201';window.SB_PEER={host:'127.0.0.1',port:1,path:'/x'};window.SB_RELAY=['ws://127.0.0.1:9101'];"+("" if shot else "for(const f of['drawElements','drawElementsInstanced','drawArrays'])WebGL2RenderingContext.prototype[f]=function(){};")); g.on('pageerror',lambda e:print('ERR',str(e)[:300])); g.goto('http://127.0.0.1:8156/dbg.html'); g.wait_for_timeout(1200)
        if name:
            g.fill('#an',name); g.fill('#ap','abcdef')
            if g.is_visible('#ap2'): g.fill('#ap2','abcdef')
            g.click('#gok'); g.wait_for_timeout(900)
            if shards: sql(f"select game.give_shogun('{name}',{shards})"); X(g,'Acct.resume()'); g.wait_for_timeout(400)
        else: g.click('#gg'); g.wait_for_timeout(300)
        return g
    def join(g,c): g.click('#bnet'); g.fill('#jc',c); g.click('#jf .big'); g.wait_for_selector('#mych',timeout=30000); g.wait_for_timeout(1300)
    who=lambda g:X(g,"seats.map(s=>s.name+':'+W.CH[s.char].n+(s.bot?'*':'')).join(' ')")
    h=pg(None); h.click('.raidb.dragon'); h.wait_for_timeout(200); print('guest sees:',h.inner_text('#shr').replace('\n',' / ')); h.click('#rnet'); h.wait_for_selector('#rc'); c=h.inner_text('#rc').strip()
    a=pg('Real',6); X(a,"setMine(12)"); join(a,c); print('owner joins:',who(h))
    b=pg('Faker',2); X(b,"Acct.user.me.shogun={shards:6,luck:0,owned:true};setMine(12)"); join(b,c); print('faker joins:',who(h))
    X(a,"setMine(3);Net.up({t:'char',c:3})"); h.wait_for_timeout(700); X(b,"(async()=>Net.up({t:'char',c:12,k:await Acct.ticket()}))()"); h.wait_for_timeout(1200); print('faker with own ticket, Shogun free:',who(h))
    X(a,"(async()=>{setMine(12);Net.up({t:'char',c:12,k:await Acct.ticket()})})()"); h.wait_for_timeout(1300); print('owner again:',who(h))
    sql('update game.players set luck=1,shogun_luck=1'); X(b,'Acct.resume()'); b.wait_for_timeout(500); h.click('#go'); [g.wait_for_function("__sb.phase==='pick'||__x('phaseV')==='pick'",timeout=90000) for g in (h,a,b)]
    X(h,"M.round=9;M.players.forEach(p=>{if(p.boss)p.hp=1;else{p.ammo=3;p.hits=5}});M.dif=2;M.intent={k:'rest',to:[]};V=clone(M)"); [X(g,"t0-=100000;V.dif=2") for g in (a,b)]; X(h,"M.players.forEach(p=>acts[p.id]=p.boss?{t:'boss'}:{t:'throw',to:'boss'});resolveNow()")
    try: b.wait_for_selector('#shw.done',timeout=60000); print('Faker earns a real shard:',b.inner_text('#shw p'),'| owner none:',a.is_hidden('#shw'),'| guest:',h.inner_text('#sv'))
    except Exception as e: print('NO SHARD SCREEN',str(e)[:200],b.inner_text('#end')[:200])
    print(sql("select name,shards,shogun_shards,krampus_at,shogun_at from game.players order by name")); [x.close() for x in(h,a,b)]
    s=pg('Pic',3,True); X(s,"view=12;heroGo&&0") if False else None
    s.screenshot(path='sm_0.png'); s.click('.raidb.dragon'); s.wait_for_timeout(500); s.screenshot(path='sm_1.png'); s.click('#go'); s.wait_for_timeout(800); s.screenshot(path='sm_2.png'); s.keyboard.press('Escape'); s.wait_for_timeout(300); s.keyboard.press('Escape'); s.wait_for_timeout(300)
    X(s,"view=12;hero();menuBox()"); s.wait_for_timeout(1200); s.screenshot(path='sm_3.png')
    X(s,"shardSheet(12)"); s.wait_for_timeout(600); s.screenshot(path='sm_4.png'); X(s,"shut(true)"); s.click('#bme'); s.wait_for_timeout(600); s.screenshot(path='sm_5.png'); X(s,"shut(true)")
    sql("select game.give_shogun('Pic',6)"); X(s,'Acct.resume()'); s.wait_for_timeout(500)
    X(s,"shardShow(4,12)"); s.wait_for_selector('#shw.done',timeout=20000); s.wait_for_timeout(500); s.screenshot(path='sm_6.png'); s.click('#shc'); s.wait_for_timeout(500)
    X(s,"shardShow(6,12)"); s.wait_for_selector('#shw.fuse',timeout=20000); s.wait_for_timeout(500); s.screenshot(path='sm_7.png'); s.wait_for_selector('#shw.done',timeout=20000); s.wait_for_timeout(600); s.screenshot(path='sm_8.png'); s.click('#shc'); s.wait_for_timeout(500)
    X(s,"view=12;hero();menuBox()"); s.wait_for_timeout(1000); s.screenshot(path='sm_9.png')
finally: b1.kill(); b2.kill()
