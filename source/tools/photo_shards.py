from playwright.sync_api import sync_playwright as P
import http.server,threading,subprocess,time,urllib.request as U,urllib.parse as Q
b2=subprocess.Popen(['node','db/local_server.mjs','9201']);H=type('H',(http.server.SimpleHTTPRequestHandler,),{'log_message':lambda *a:None}); srv=http.server.ThreadingHTTPServer(('127.0.0.1',8155),H); threading.Thread(target=srv.serve_forever,daemon=True).start(); time.sleep(4)
sql=lambda q:U.urlopen('http://127.0.0.1:9201/sql?'+Q.quote(q)).read().decode()
try:
 with P() as p:
  g=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']).new_page(viewport={'width':390,'height':780}); g.on('pageerror',lambda e:print('ERR',str(e)[:300])); g.add_init_script("window.SB_GATE=1;window.SB_DB='http://127.0.0.1:9201'"); g.goto('http://127.0.0.1:8155/dbg.html'); g.wait_for_timeout(1000); X=lambda c:g.evaluate("c=>__x(c)",c)
  g.fill('#an','Pic'); g.fill('#ap','abcdef'); g.fill('#ap2','abcdef'); g.click('#gok'); g.wait_for_timeout(900)
  sql("select game.give_shards('Pic',5)"); sql("select game.give_shogun('Pic',4)"); X('Acct.resume()'); g.wait_for_timeout(400)
  X("shardSheet(8)"); g.wait_for_timeout(500); g.screenshot(path='s7_0.png'); X("shut(true)"); g.click('#bme'); g.wait_for_timeout(500); g.screenshot(path='s7_1.png'); X("shut(true)")
  X("shardShow(5,8)"); g.wait_for_selector('#shw.done',timeout=20000); g.wait_for_timeout(300); g.screenshot(path='s7_2.png'); g.click('#shc'); g.wait_for_timeout(300)
  sql("select game.give_shards('Pic',2)"); X('Acct.resume()'); g.wait_for_timeout(400); X("shardShow(7,8)"); g.wait_for_selector('#shw.fuse',timeout=20000); g.wait_for_timeout(100); g.screenshot(path='s7_3.png'); g.wait_for_selector('#shw.done',timeout=20000); print(g.inner_text('#shw'))
finally: b2.kill()
