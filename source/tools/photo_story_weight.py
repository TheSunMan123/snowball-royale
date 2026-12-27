from playwright.sync_api import sync_playwright as P
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); g=b.new_page(viewport={'width':390,'height':780}); g.on('pageerror',lambda e:print('ERR',(e.stack or str(e))[:700])); X=lambda c:g.evaluate("c=>__x(c)",c)
    g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:0,name:'Sunny',seen:true,log:99,st:{'':[1,1,1,1,1,1,1,1,1]}}));"); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1200)
    for w,s in(('[["straw"]]',4),('[["stump","twig"]]',5),('[["hollow"]]',9),('[["ghost","pump"]]',8)):
        X("WORLDS[0].stages[%d].w=%s;P.st['']=Array(10).fill(1);startStage(%d);0"%(s,w,s)); g.wait_for_function("__x('phaseV===\"pick\"')",timeout=90000); g.wait_for_timeout(1200); print(s+1,w,X("JSON.stringify(W.info())")); g.screenshot(path=f'film/t{s}.png'); X("leaveStage()"); g.wait_for_timeout(300)
