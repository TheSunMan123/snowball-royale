# Horseman shards end to end against the local database: sign up, first win, a miss, the road, the sixth shard, his unlock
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
    g.fill('#an','Rider'); g.fill('#ap','snowman1'); g.fill('#ap2','snowman1'); g.click('#gok'); g.wait_for_timeout(1500)
    X("Acct.user&&call0") if False else None
    print('locked road',X("openMap(14),document.querySelector('.nd.road').className")); 
    def win(s):
        X("shut();void startStage(%s)"%s); g.wait_for_timeout(500)
        for i in range(200):
            if g.is_visible('#talk'): g.evaluate("document.querySelector('#tkx').click()")
            if g.evaluate("__sb.phase==='pick'"): break
            g.wait_for_timeout(300)
        X("(()=>{t0s-=100000;M.round=6;M.wave=M.waves?M.waves.length-1:9;M.left=[];const r=M.players.filter(p=>p.foe);r.slice(1).forEach(p=>{p.hp=0;p.alive=false});const q=r[0];q.pk=0;q.hp=1;q.wall=0;q.act={t:'rest'};M.players[0].ammo=3;choose({t:'throw',to:q.id})})()")
        
        for i in range(200):
            if g.is_visible('#talk'): g.evaluate("document.querySelector('#tkx').click()")
            if g.is_visible('#send') and i>8: break
            g.wait_for_timeout(300)
    print(X("Object.keys(M||{}).join()"), X("newStory&&Object.keys(newStory({id:'a',name:'x',char:3},0,14,Math.random)).join()"))
    X("WORLDS[0].stages[14].w=[['rider']]"); X("P.st={...P.st,rider:Array(15).fill(1)}"); X("Acct.user&&setStars") if False else None
    win(14)
    for i in range(30):
        if g.is_visible('#talk'): g.evaluate("document.querySelector('#tkx').click()")
        g.wait_for_timeout(300)
    g.screenshot(path='q1.png'); print('state',X("JSON.stringify([shNote,lastRoll,Acct.waiting,showQ,showing,V&&V.over,!$('send').hidden,$('talk').hidden,Acct.user&&Acct.user.me.horseman])"),sql('select kind,won,shard,rounds,secs,players from game.matches'));
    g.wait_for_selector('#shw.done',timeout=9000); print('1st',g.inner_text('#shw p')); g.click('#shc'); g.wait_for_timeout(700); print('card',g.inner_text('#ssh')); g.screenshot(path='q2.png')
    sql("update game.players set horseman_luck=0"); g.click('#smap'); g.wait_for_timeout(700); print('road now',X("document.querySelector('.nd.road').className")); g.screenshot(path='q3.png')
    print('saved',sql("select kind,won,shard,players,rounds,secs from game.matches"))
    X("WORLDS[0].road.pool.length"); 
    X("roadSheet()"); g.wait_for_timeout(400); g.click('#go'); g.wait_for_function("__sb.phase==='pick'",timeout=60000); print('road waves',X("JSON.stringify([M.wave,M.waves||M.story])")); g.screenshot(path='q4.png')
    X("(()=>{t0s-=100000;M.round=9;const st=M.story||M;st.wave=st.w?st.w.length-1:st.wave;M.wave=2;M.players.filter(p=>p.foe).forEach((p,i)=>{if(i){p.hp=0;p.alive=false}else{p.hp=1;p.wall=0;p.act={t:'rest'}}});M.players[0].ammo=3;choose({t:'throw',to:M.players.find(p=>p.foe&&p.alive).id})})()"); g.wait_for_timeout(9000); print('after',X("JSON.stringify([M&&M.over,M&&M.wave,M&&M.clear])"),g.is_visible('#send'),g.inner_text('#ssh') if g.is_visible('#send') else '')
    g.screenshot(path='q5.png')
    sql("select game.give_horseman('Rider',5)"); sql("update game.players set horseman_luck=1.4"); X("Acct.resume()"); g.wait_for_timeout(800); win(14); g.wait_for_selector('#shw.done',timeout=25000); print('last',g.inner_text('#shw h2')); g.screenshot(path='q6.png'); g.click('#shc'); g.wait_for_timeout(1800); g.screenshot(path='q7.png'); print('open',X('open19()'),X('mode'),X('P.char'))
    vo=g.evaluate("VO"); print('announcer',[v['n'] for v in vo],'overlaps',[a['n']+'/'+b['n'] for a,b in zip(vo,vo[1:]) if b['t']<a['t']+a['d']-.05])
finally: b2.kill()
