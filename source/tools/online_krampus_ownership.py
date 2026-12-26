from playwright.sync_api import sync_playwright as P
import http.server,threading,subprocess,time,urllib.request as U,urllib.parse as Q
b1=subprocess.Popen(['node','tools/broker.js','9101']); b2=subprocess.Popen(['node','db/local_server.mjs','9201'])
H=type('H',(http.server.SimpleHTTPRequestHandler,),{'log_message':lambda *a:None}); srv=http.server.ThreadingHTTPServer(('127.0.0.1',8156),H); threading.Thread(target=srv.serve_forever,daemon=True).start(); time.sleep(5)
sql=lambda q:U.urlopen('http://127.0.0.1:9201/sql?'+Q.quote(q)).read().decode()
try:
  with P() as p:
    br=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    X=lambda g,c:g.evaluate("c=>__x(c)",c)
    def pg(name=None,shards=0,shot=False):
        g=br.new_context(viewport={'width':390,'height':780}).new_page(); g.add_init_script("window.SB_GATE=1;window.SB_DB='http://127.0.0.1:9201';window.SB_PEER={host:'127.0.0.1',port:1,path:'/x'};window.SB_RELAY=['ws://127.0.0.1:9101'];"+("" if shot else "for(const f of['drawElements','drawElementsInstanced','drawArrays'])WebGL2RenderingContext.prototype[f]=function(){};")); g.on('pageerror',lambda e:print('ERR',str(e)[:300])); g.goto('http://127.0.0.1:8156/dbg.html'); g.wait_for_timeout(1200)
        if name:
            g.fill('#an',name); g.fill('#ap','abcdef'); g.fill('#ap2','abcdef'); g.click('#gok'); g.wait_for_timeout(900)
            if shards: sql(f"select game.give_shards('{name}',{shards})"); X(g,'Acct.resume()'); g.wait_for_timeout(400)
        else: g.click('#gg'); g.wait_for_timeout(300)
        return g
    def join(g,c): g.click('#bnet'); g.fill('#jc',c); g.click('#jf .big'); g.wait_for_selector('#mych',timeout=30000); g.wait_for_timeout(1300)
    who=lambda g:X(g,"seats.map(s=>s.name+':'+W.CH[s.char].n+(s.bot?'*':'')).join(' ')")
    h=pg(None); h.click('.raidb.krampus'); h.wait_for_timeout(200); print('guest sees:',h.inner_text('#shr').replace('\n',' / ')); h.click('#rnet'); h.wait_for_selector('#rc'); c=h.inner_text('#rc').strip()
    a=pg('Real',6); X(a,"setMine(8)"); join(a,c); print('owner joins:',who(h))
    b=pg('Faker',2); X(b,"Acct.user.me.krampus=true;setMine(8)"); join(b,c); print('faker joins:',who(h)); X(b,"Net.up({t:'char',c:8,k:'zzz'})"); h.wait_for_timeout(900); print('faker again:',who(h))
    X(a,"setMine(3);Net.up({t:'char',c:3})"); h.wait_for_timeout(700); X(b,"(async()=>Net.up({t:'char',c:8,k:await Acct.ticket()}))()"); h.wait_for_timeout(1200); print('faker with his own ticket, Krampus free:',who(h))
    a.click('#mych'); a.click('#pkg [data-c="8"]'); h.wait_for_timeout(1300); print('owner picks him again:',who(h)); a.click('#go'); b.click('#mych'); b.wait_for_timeout(300)
    sql('update game.players set luck=1'); h.click('#go'); [g.wait_for_function("__sb.phase==='pick'",timeout=90000) for g in (h,a,b)]; print('raid: Krampus played by',X(h,"V.players.filter(p=>p.char===8&&!p.boss).map(p=>p.name).join()"))
    X(h,"M.id=M.id;M.round=9;M.players.forEach(p=>{if(p.boss)p.hp=1;else p.ammo=3});M.dif=2;M.intent={k:'rest',to:[]};V=clone(M)"); [X(g,"t0-=100000;V.dif=2") for g in (a,b)]; X(h,"M.players.forEach(p=>acts[p.id]=p.boss?{t:'boss'}:{t:'throw',to:'boss'});resolveNow()"); b.wait_for_selector('#shw.done',timeout=60000); print('Faker earns a real shard:',b.inner_text('#shw p'),'| owner gets none:',a.is_hidden('#shw'),'| guest:',h.inner_text('#sv')); b.click('#shc'); b.wait_for_timeout(500); print('back at end screen',b.is_visible('#end'))
    print(sql("select name,shards from game.players order by name"))
    s=pg('Pic',6,True); X(s,"showQ.push(6)"); s.wait_for_selector('#shw.fuse',timeout=20000); s.wait_for_timeout(500); s.screenshot(path='sg_0.png'); s.wait_for_selector('#shw.done',timeout=20000); s.wait_for_timeout(400); s.screenshot(path='sg_1.png'); s.click('#shc'); s.wait_for_timeout(700); s.click('#bme'); s.wait_for_timeout(500); s.screenshot(path='sg_2.png')
finally: b1.kill(); b2.kill()
