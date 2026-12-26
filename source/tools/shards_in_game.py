from playwright.sync_api import sync_playwright as P
import http.server,threading,subprocess,time,urllib.request as U,urllib.parse as Q
b2=subprocess.Popen(['node','db/local_server.mjs','9201'])
H=type('H',(http.server.SimpleHTTPRequestHandler,),{'log_message':lambda *a:None}); srv=http.server.ThreadingHTTPServer(('127.0.0.1',8155),H); threading.Thread(target=srv.serve_forever,daemon=True).start(); time.sleep(5)
sql=lambda q:U.urlopen('http://127.0.0.1:9201/sql?'+Q.quote(q)).read().decode()
try:
  with P() as p:
    br=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    g=br.new_context(viewport={'width':390,'height':780}).new_page(); g.add_init_script("window.SB_GATE=1;window.VO=[];window.SB_DB='http://127.0.0.1:9201'"); g.on('pageerror',lambda e:print('ERR',str(e)[:400])); g.goto('http://127.0.0.1:8155/dbg.html'); g.wait_for_timeout(1500)
    X=lambda c:g.evaluate("c=>__x(c)",c)
    g.fill('#an','Sunny'); g.fill('#ap','snowman1'); g.fill('#ap2','snowman1'); g.click('#gok'); g.wait_for_timeout(1200)
    sql("select game.give_shards('sunny',2)"); sql("update game.players set luck=1"); X("Acct.resume()"); g.wait_for_timeout(500); X("view=8;hero()"); g.wait_for_timeout(1500); g.screenshot(path='sh_0.png'); g.click('#unlock'); g.wait_for_timeout(700); g.screenshot(path='sh_1.png'); g.click('#sx')
    X("P.dif=2;P.char=5"); g.click('.raidb.krampus'); g.wait_for_timeout(500); g.screenshot(path='sh_2.png')
    X("window.S0=$('shw');S0.innerHTML='<i class=rays></i><div class=stage>'+medal(3,{fresh:2})+'</div><h2>Krampus shard</h2><p>3 of 6</p>';S0.hidden=false"); g.wait_for_timeout(200); X("S0.className='on'"); g.wait_for_timeout(1500); g.screenshot(path='sd_a.png'); X("S0.className='on fly'"); g.wait_for_timeout(250); g.screenshot(path='sd_b.png'); X("S0.hidden=true;S0.innerHTML='';S0.className=''")
    def raid():
        g.click('#go'); g.wait_for_timeout(400)
    raid(); g.screenshot(path='sh_3.png'); g.click('#go')
    def win(): 
        g.wait_for_function("__sb.V&&!__sb.V.over&&__sb.phase==='pick'",timeout=90000); X("t0-=100000;M.round=6;M.players.forEach(p=>{if(p.boss)p.hp=1;else p.ammo=3});M.intent={k:'rest',to:[]};V=clone(M);M.players.forEach(p=>acts[p.id]=p.boss?{t:'boss'}:{t:'throw',to:'boss'});resolveNow()"); g.wait_for_selector('#shw.on',timeout=60000)
    win(); 
    for i,ms in enumerate([700,900,500,700,900]): g.wait_for_timeout(ms); g.screenshot(path=f'sd_{i}.png')
    g.wait_for_selector('#shw.done',timeout=9000); print('drop shown',g.inner_text('#shw h2'),g.inner_text('#shw p')); g.click('#shc'); g.wait_for_timeout(500); print('end note',g.inner_text('#sv'))
    sql("select game.give_shards('sunny',2)"); sql("update game.players set luck=1"); g.click('#re'); win()
    g.wait_for_selector('#shw.fuse',timeout=15000); g.wait_for_timeout(700); g.screenshot(path='sf_0.png'); g.wait_for_selector('#shw.boom',timeout=15000); g.wait_for_timeout(250); g.screenshot(path='sf_1.png'); g.wait_for_selector('#shw.done',timeout=9000); g.wait_for_timeout(500); g.screenshot(path='sf_2.png'); g.click('#shc'); g.wait_for_timeout(1600); g.screenshot(path='sf_3.png'); print('menu',g.inner_text('#cname'),'open',X('open8()'),'locked button hidden',not g.is_visible('#unlock'))
    vo=g.evaluate("VO"); print('announcer',[v['n'] for v in vo],'overlaps',[a['n']+'/'+b['n'] for a,b in zip(vo,vo[1:]) if b['t']<a['t']+a['d']-.05])
    # normal: a miss shows how long until a sure one
    sql("update game.players set shards=1,krampus_at=null,luck=0.7"); X("Acct.resume()"); g.wait_for_timeout(500); print('lost him -> picks',X("P.char!==8")); X("P.dif=0"); g.click('.raidb.krampus'); raid(); g.click('#go'); g.wait_for_function("__sb.phase==='pick'",timeout=90000); X("Math.random=()=>.99;t0-=100000;M.round=6;M.players.forEach(p=>{if(p.boss)p.hp=1;else p.ammo=3});M.intent={k:'rest',to:[]};V=clone(M);M.players.forEach(p=>acts[p.id]=p.boss?{t:'boss'}:{t:'throw',to:'boss'});resolveNow()"); g.wait_for_selector('#end:not([hidden])',timeout=60000); g.wait_for_timeout(1500); print('easy win:',g.inner_text('#sv') or 'dropped')
finally: b2.kill()
