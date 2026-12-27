# display names and team control, two devices in one room, against the local database
from playwright.sync_api import sync_playwright as P
import subprocess,time
s=subprocess.Popen(['node','db/local_server.mjs','9121']); b1=subprocess.Popen(['node','tools/broker.js','9110']); time.sleep(9)
X=lambda g,c:g.evaluate("c=>__x(c)",c)
try:
 with P() as p:
  br=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
  def pg(n):
    g=br.new_context(viewport={'width':390,'height':780}).new_page(); g.on('pageerror',lambda e:print(n,'ERR',(e.stack or str(e))[:300])); g.add_init_script("window.SB_DB='http://127.0.0.1:9121';window.SB_GATE=1;window.SB_PEER={host:'127.0.0.1',port:1,path:'/x'};window.SB_RELAY=['ws://127.0.0.1:9110'];if(!localStorage.getItem('sbroyale'))localStorage.setItem('sbroyale',JSON.stringify({char:3,name:'x',seen:true,log:99,fill:4,teams:true,nt:2}))"); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(900); X(g,f"Acct.enter('sb_signup','{n}','secret12')"); X(g,"openGame()"); g.wait_for_timeout(400); return g
  h=pg('Walker'); h.click('#bme'); h.wait_for_timeout(500); h.click('#cdn'); h.fill('#dn','Snow King'); h.screenshot(path='film/n1.png'); h.click('#go'); h.wait_for_timeout(1200); h.screenshot(path='film/n2.png'); h.click('#sx'); print('menu says',h.inner_text('#bme')); h.reload(); h.wait_for_timeout(2500); print('after reopening',h.inner_text('#bme'))
  f=pg('Birch'); f.click('#bme'); f.click('#cdn'); f.fill('#dn','snow king'); f.click('#go'); f.wait_for_timeout(700); print('copycat:',f.inner_text('#dne')); f.click('#sx'); f.wait_for_timeout(200); X(f,"shut()")
  h.click('#bnet'); h.click('#mk'); h.wait_for_selector('#rc'); c=h.inner_text('#rc').strip(); f.click('#bnet'); f.fill('#jc',c); f.click('#jf .big'); f.wait_for_selector('.tmb',timeout=30000); h.wait_for_timeout(1200)
  T=lambda g:X(g,"JSON.stringify(seats.map(s=>[s.name,s.team]))"); print('start',T(h)); h.click('.lob li:has(b:text("Birch")) [data-to="0"]') ; h.wait_for_timeout(500); bot=X(h,"seats.find(s=>s.bot).name"); h.click(f'.lob li:has(b:text("{bot}")) [data-to="1"]'); h.wait_for_timeout(600); print('host moved',T(h),'same on guest',T(h)==T(f)); f.click('.sw [data-to="1"]'); f.wait_for_timeout(900); print('guest moved self',T(h))
  h.evaluate("document.getElementById('card').scrollTop=9999"); h.wait_for_timeout(300); h.screenshot(path='film/n3.png'); f.screenshot(path='film/n4.png'); X(h,"P.nt=4;seats.forEach(s=>s.team=undefined);pushLobby()"); h.wait_for_timeout(400); h.click('#shuf'); h.wait_for_timeout(500); h.evaluate("document.getElementById('card').scrollTop=9999"); h.wait_for_timeout(200); h.screenshot(path='film/n5.png'); X(h,"P.nt=2;seats.forEach((s,i)=>s.team=i<3?0:1);pushLobby()"); h.wait_for_timeout(500); h.click('#go'); h.wait_for_function("__sb.phase==='pick'",timeout=90000); print('match',X(h,"JSON.stringify(V.players.map(p=>[p.name,p.team]))"))
finally: s.kill(); b1.kill()
