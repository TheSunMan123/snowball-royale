from playwright.sync_api import sync_playwright as P
import http.server,threading,subprocess,time
b1=subprocess.Popen(['node','tools/broker.js','9101'])
H=type('H',(http.server.SimpleHTTPRequestHandler,),{'log_message':lambda *a:None}); srv=http.server.ThreadingHTTPServer(('127.0.0.1',8151),H); threading.Thread(target=srv.serve_forever,daemon=True).start(); time.sleep(2)
try:
  with P() as p:
    br=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    def pg(crew='[]',w=375,h=667):
        g=br.new_context(viewport={'width':w,'height':h}).new_page(); g.add_init_script("localStorage.getItem('sbroyale')||localStorage.setItem('sbroyale',JSON.stringify({name:'Sunny',seen:true,log:17,help:7,fill:8,crew:%s}));window.SB_PEER={host:'127.0.0.1',port:1,path:'/x'};window.SB_RELAY=['ws://127.0.0.1:9101'];for(const f of['drawElements','drawElementsInstanced','drawArrays'])WebGL2RenderingContext.prototype[f]=function(){};"%crew); g.on('pageerror',lambda e:print('ERR',str(e)[:300])); g.goto('http://127.0.0.1:8151/dbg.html'); return g
    st=lambda g:g.evaluate("[__sb.V.players.filter(p=>!p.boss).length,__sb.V.players.filter(p=>p.bot).length,__sb.V.players.find(p=>p.boss).max]")
    g=pg(); g.click('.raidb.krampus'); g.wait_for_timeout(300); g.screenshot(path='pt0.png'); g.click('#go'); g.click('#go'); g.wait_for_function("__sb.V&&__sb.phase==='pick'",timeout=60000); print('solo raid: team, bots, health',st(g))
    g=pg('[["A",0],["B",1],["C",2],["D",3],["E",4],["F",5],["G",6]]'); g.click('.raidb.dragon'); g.click('#rone'); g.wait_for_timeout(300); print('one phone rows',g.evaluate("document.querySelectorAll('.crew').length"),'add button',g.evaluate("!!document.querySelector('#add')")); g.screenshot(path='pt1.png'); g.click('#go'); g.wait_for_function("__sb.V&&__sb.V.round===1",timeout=60000); print(' ',st(g))
    g=pg('[["A",0],["B",1]]'); g.click('.raidb.dragon'); g.click('#rone'); g.click('#go'); g.wait_for_function("__sb.V&&__sb.V.round===1",timeout=60000); print('one phone, 2 people',st(g))
    h=pg(); h.click('.raidb.krampus'); h.click('#rnet'); h.wait_for_selector('#rc',timeout=30000); c=h.inner_text('#rc').strip(); print('host alone:',h.evaluate("seatsN=document.querySelectorAll('#lob li').length"),h.inner_text('#go')); h.screenshot(path='pt2.png')
    J=[]
    def join(n):
        j=pg(); j.fill('#pname',n); j.click('#bnet'); j.fill('#jc',c); j.click('#jf .big'); J.append(j); j.wait_for_timeout(1800); return j
    for n in 'BCDE': join(n)
    print('5 people:',h.evaluate("document.querySelectorAll('#lob li').length"),'bots',h.inner_text('#lob').count('bot'),h.inner_text('#go'))
    x=join('F'); print('6th person sees:',x.inner_text('#toast'))
    h.click('#md [data-v="0"]'); h.wait_for_timeout(800); y=join('G'); print('switched to match, 6 people:',h.evaluate("document.querySelectorAll('#lob li').length")); h.click('#md [data-v="2"]'); h.wait_for_timeout(700); print('back to raid with 6:',h.inner_text('#go'),'| disabled',h.evaluate("document.querySelector('#go').disabled")); h.screenshot(path='pt3.png')
    h.locator('#lob .rm').last.click(); h.wait_for_timeout(1200); print('removed one:',h.inner_text('#go')); h.click('#go'); h.wait_for_function("__sb.phase==='pick'",timeout=60000); print('online raid',st(h),st(J[0]))
finally: b1.kill()
