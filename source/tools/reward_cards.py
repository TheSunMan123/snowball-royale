# every reward card on the end screen, real saves for the ones the database decides
from playwright.sync_api import sync_playwright as P
import http.server,threading,subprocess,time,sys,urllib.request as U,urllib.parse as Q
b2=subprocess.Popen(['node','db/local_server.mjs','9201'])
H=type('H',(http.server.SimpleHTTPRequestHandler,),{'log_message':lambda *a:None}); srv=http.server.ThreadingHTTPServer(('127.0.0.1',8155),H); threading.Thread(target=srv.serve_forever,daemon=True).start(); time.sleep(5)
sql=lambda q:U.urlopen('http://127.0.0.1:9201/sql?'+Q.quote(q)).read().decode()
try:
  with P() as p:
    br=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    g=br.new_context(viewport={'width':390,'height':780}).new_page(); g.add_init_script("window.SB_GATE=1;window.SB_DB='http://127.0.0.1:9201'"); g.on('pageerror',lambda e:print('ERR',str(e)[:400])); g.goto('http://127.0.0.1:8155/dbg.html'); g.wait_for_timeout(1500); X=lambda c:g.evaluate("c=>__x(c)",c)
    def raid(k,hits,win,name,dif=2):
        X("toMenu()"); g.wait_for_timeout(300); X(f"P.boss=true;P.raid='{k}';P.teams=false;P.dif={dif};P.char=5;solo()"); g.wait_for_function("__sb.phase==='pick'",timeout=90000)
        X("clearTimeout(timer);t0-=100000;M.round=9;M.players.forEach(p=>{if(p.boss)p.hp=%d;else{p.ammo=3;p.hits=%d;p.hp=%d;p.fort=0}});M.intent={k:'%s',to:M.players.filter(p=>!p.boss).map(p=>p.id)};V=clone(M);M.players.forEach(p=>acts[p.id]=p.boss?{t:'boss'}:p.id===me&&%d?{t:'load'}:{t:'%s',to:'boss'});resolveNow()"%(1 if win else 30,hits,3 if win else 1,'rest' if win else ('slam' if k=='krampus' else 'tail'),1 if hits==1 else 0,'throw' if win else 'load'))
        g.wait_for_selector('#end:not([hidden])',timeout=60000)
        g.wait_for_timeout(2200)
        if g.is_visible('#shw'): g.wait_for_selector('#shw.done',timeout=20000); g.click('#shc'); g.wait_for_timeout(700)
        print(name,'|',g.inner_text('#sv').replace('\n',' / ')); g.screenshot(path=f'rw_{name}.png')
    g.click('#gg'); g.wait_for_timeout(300); raid('dragon',4,True,'guest')
    X("toMenu()"); X("gate('new')") ; g.wait_for_timeout(500)
    g.fill('#an','Sunny'); g.fill('#ap','snowman1'); 
    if g.is_visible('#ap2'): g.fill('#ap2','snowman1')
    g.click('#gok'); g.wait_for_timeout(1200)
    sql("update game.players set shards=3,shogun_shards=2,luck=0.75,shogun_luck=1"); X("Acct.resume()"); g.wait_for_timeout(500)
    raid('dragon',4,True,'hit'); raid('krampus',1,True,'lazy'); raid('krampus',2,False,'lost')
    sql("create or replace function game.odds(d int) returns numeric language sql immutable as $$ select 0.0001 $$") if False else None
    for i in range(8):
        sql("update game.players set shards=3,luck=0.15"); X("Acct.resume()"); g.wait_for_timeout(400); raid('krampus',4,True,'miss',0)
        if 'found' not in g.inner_text('#sv'): break
    g.route('**/rpc/**',lambda r:r.abort()); raid('dragon',4,True,'wait'); g.wait_for_timeout(5500); print('later',g.inner_text('#sv').replace('\n',' / ')); g.unroute('**/rpc/**')
    X("Acct.flush()"); g.wait_for_timeout(1500); sql("select game.give_shogun('Sunny',6)"); X("Acct.resume()"); g.wait_for_timeout(500); raid('dragon',4,True,'own')
    for n,(w,h) in enumerate([(375,600),(844,390)]): g.set_viewport_size({'width':w,'height':h}); g.wait_for_timeout(700); g.screenshot(path=f'rw_s{n}.png')
finally: b2.kill()
