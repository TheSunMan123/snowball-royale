# Krampus winding up his boulder in the raid
from playwright.sync_api import sync_playwright as P
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); g=b.new_page(viewport={'width':390,'height':780}); g.on('pageerror',lambda e:print('ERR',str(e)[:300])); X=lambda c:g.evaluate("c=>__x(c)",c)
    g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:0,name:'Sunny',seen:true,log:99}))"); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1200); g.click('.raidb.krampus'); g.click('#go'); g.click('#go'); g.wait_for_function("__sb.phase==='pick'",timeout=90000); X("W.intent({k:'boulder',to:[]},1)"); g.wait_for_timeout(5000); g.screenshot(path='film/bl.png')
