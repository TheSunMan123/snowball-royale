# adventure progress and accounts: guest stars move to the account, other devices see them, offline ones wait
from playwright.sync_api import sync_playwright as P
import subprocess,time,json
s=subprocess.Popen(['node','db/local_server.mjs','9120']); time.sleep(9)
try:
 with P() as p:
  b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
  def pg(st):
    g=b.new_context(viewport={'width':390,'height':780}).new_page(); g.on('pageerror',lambda e:print('ERR',(e.stack or str(e))[:300])); g.add_init_script("window.SB_DB='http://127.0.0.1:9120';window.SB_GATE=1;if(!localStorage.getItem('sbroyale'))localStorage.setItem('sbroyale',JSON.stringify({char:0,name:'x',seen:true,log:99,st:%s}))"%json.dumps(st)); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1000); return g
  X=lambda g,c:g.evaluate("c=>__x(c)",c); g=pg({'':[2,1]}); print('sign up',repr(X(g,"Acct.enter('sb_signup','Walker','secret12')"))); g.wait_for_timeout(1500); X(g,"openGame()"); g.wait_for_timeout(500); print('account has',X(g,"JSON.stringify([Acct.user.me.story,P.st,prog()])"))
  X(g,"scoreStage(2,3);0"); g.wait_for_timeout(1200); h=pg({}); X(h,"Acct.enter('sb_login','Walker','secret12')"); h.wait_for_timeout(1200); print('other phone',X(h,"JSON.stringify(prog())"))
  g.request.get('http://127.0.0.1:9120/down'); X(g,"scoreStage(3,2);0"); g.wait_for_timeout(600); print('offline keeps',X(g,"JSON.stringify([prog(),Acct.user.me.story])")); g.request.get('http://127.0.0.1:9120/up'); g.reload(); g.wait_for_timeout(3500); print('sent after reopening',X(g,"JSON.stringify(Acct.user.me.story)")); X(g,"Acct.out();0"); print('logged out',X(g,"JSON.stringify(prog())"))
finally: s.kill()
