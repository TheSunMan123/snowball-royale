from playwright.sync_api import sync_playwright as P
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); g=b.new_page(viewport={'width':390,'height':780}); g.on('pageerror',lambda e:print('ERR',str(e)[:400])); X=lambda c:g.evaluate("c=>__x(c)",c)
    g.add_init_script("for(const f of['drawElements','drawElementsInstanced','drawArrays'])WebGL2RenderingContext.prototype[f]=function(){};localStorage.setItem('sbroyale',JSON.stringify({char:11,name:'S',seen:true,log:99,dif:2,crew:[['Ana',11,0],['Ben',0,1]]}))"); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1000)
    g.click('.raidb.krampus'); g.click('#rpass') if g.is_visible('#rpass') else g.click('text=One phone >> nth=-1'); g.wait_for_timeout(600); g.click('#card .big'); g.wait_for_function("__sb.phase==='pick'",timeout=120000); g.wait_for_timeout(1500)
    X("M.round=4;V=clone(M);acts={};M.players.forEach(p=>{if(p.boss)acts[p.id]={t:'boss'};else if(p.bot)acts[p.id]={t:'load'}});passQ=M.players.filter(p=>!p.bot&&!p.boss).map(p=>p.id);nextPass()")
    for i,m in enumerate(['power','load','throw','block']):
        g.wait_for_timeout(700)
        if g.is_visible('#go'): print(g.inner_text('#card').replace('\n',' ')); g.click('#go')
        g.wait_for_timeout(200); print(X("JSON.stringify([phase,who,choice,$('done').hidden,$('done').textContent,$('hint').textContent])"))
        g.click(f'[data-m={m}]'); 
        g.wait_for_timeout(100); g.click('#done')
    g.wait_for_timeout(200); print(X("phase+JSON.stringify(acts)")); g.wait_for_function("__sb.phase==='show'",timeout=5000); g.wait_for_function("__sb.phase==='pick'",timeout=60000); print('next round fine')
