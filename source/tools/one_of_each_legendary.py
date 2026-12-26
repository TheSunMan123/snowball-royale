# one of each Legendary online, on one phone, and the surprise bot odds
from playwright.sync_api import sync_playwright as P
import subprocess,time
b1=subprocess.Popen(['node','tools/broker.js','9101']); time.sleep(1)
X=lambda g,c:g.evaluate("c=>__x(c)",c)
try:
 with P() as p:
  br=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
  def pg(ch,name):
    g=br.new_context(viewport={'width':390,'height':780}).new_page(); g.on('pageerror',lambda e:print(name,'ERR',str(e)[:300])); g.add_init_script("window.SB_K8=1;window.SB_PEER={host:'127.0.0.1',port:1,path:'/x'};window.SB_RELAY=['ws://127.0.0.1:9101'];localStorage.setItem('sbroyale',JSON.stringify({char:%d,name:'%s',seen:true,log:99,fill:4}));for(const f of['drawElements','drawElementsInstanced','drawArrays'])WebGL2RenderingContext.prototype[f]=function(){};"%(ch,name)); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(700); return g
  who=lambda g:X(g,"seats.map(s=>s.name+':'+W.CH[s.char].n+(s.bot?'*':'')).join(' ')")
  h=pg(4,'Host'); f=pg(4,'Late'); h.click('#bnet'); h.click('#mk'); h.wait_for_selector('#rc'); c=h.inner_text('#rc').strip(); f.click('#bnet'); f.fill('#jc',c); f.click('#jf .big'); f.wait_for_selector('#mych',timeout=30000); h.wait_for_timeout(1200); print('second Nick is moved:',who(h),'|',f.inner_text('#toast') if f.query_selector('#toast') else '')
  f.click('#mych'); f.wait_for_timeout(400); print('taken shown:',X(f,"[...document.querySelectorAll('#pkg button:disabled')].map(b=>b.innerText.replace('\\n',' by ')).join()"),'|',f.inner_text('.pkn')); X(f,"Net.up({t:'char',c:4})"); h.wait_for_timeout(700); print('asks anyway:',who(h)); X(f,"Net.up({t:'char',c:5})"); h.wait_for_timeout(500); X(h,"setSeat(mySeat(),5);pushLobby()"); h.wait_for_timeout(500); print('two Bjorns are fine:',who(h)); X(f,"Net.up({t:'char',c:4})"); h.wait_for_timeout(600); print('Nick freed up:',who(h)); h.close(); f.close()
  g=pg(4,'One'); X(g,"P.crew=[['A',4,0],['B',4,1],['C',8,0]]"); g.click('#bpass'); g.wait_for_timeout(500); print('one phone:',X(g,"[...document.querySelectorAll('.crew .face span')].map(e=>e.textContent).join()")); X(g,"shut(true)")
  print('odds over 20000 matches:',X(g,"(()=>{const n={l:0,e:0,two:0,dup:0};mode='solo';P.boss=false;for(let i=0;i<20000;i++){seats=[{id:'me',char:0},{id:'a',bot:true,char:1},{id:'b',bot:true,char:2},{id:'c',bot:true,char:3}];lurker();const c=seats.map(s=>s.char),L=c.filter(x=>x===4||x===8).length,E=c.filter(x=>x===12).length;n.l+=L;n.e+=E;if(L&&E)n.two++;if(L>1||E>1)n.dup++}return JSON.stringify(n)})()"))
finally: b1.kill()
