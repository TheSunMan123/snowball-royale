# the end of stage 10: the last hit, the win screen, the closing lines and the map after it
from playwright.sync_api import sync_playwright as P
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); g=b.new_page(viewport={'width':390,'height':780}); g.on('pageerror',lambda e:print('ERR',(e.stack or str(e))[:500])); X=lambda c:g.evaluate("c=>__x(c)",c)
    g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:2,name:'Sunny',seen:true,log:99,st:{'':[3,3,2,3,2,1,2,3,1]}}));"); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1200)
    X("WORLDS[0].stages[9].w=[['hollow']];startStage(9);0"); g.wait_for_timeout(4500); g.screenshot(path='film/n1.png'); X("$('tkx').onclick({stopPropagation(){}});0")
    g.wait_for_function("__x('phaseV===\"pick\"')",timeout=60000); X("(()=>{M.players[1].hp=1;M.players[0].ammo=V.players[0].ammo=3;choose({t:'throw',to:M.players[1].id})})()")
    g.wait_for_selector('#send:not([hidden])',timeout=60000); g.wait_for_timeout(1500); g.screenshot(path='film/n2.png'); g.wait_for_timeout(4500); g.screenshot(path='film/n3.png'); X("hushTalk();$('smap').onclick();0"); g.wait_for_timeout(900); g.screenshot(path='film/n4.png'); print(X("JSON.stringify([P.st,reached()])"))
