# adventure screens at odd sizes: map top and bottom, sheet, talk, boons, win and lose screens
from playwright.sync_api import sync_playwright as P
with P() as p:
    for w,h,k in[(844,390,'l'),(360,640,'s'),(390,780,'n')]:
        b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); g=b.new_page(viewport={'width':w,'height':h}); g.on('pageerror',lambda e:print('ERR',(e.stack or str(e))[:400])); X=lambda c:g.evaluate("c=>__x(c)",c)
        g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:7,name:'Sunny',seen:true,log:99,st:{'':[3,2,3,1]}}));"); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(900); n=0
        def s():
            global n; n+=1; g.screenshot(path=f'film/{k}{n}.png')
        X("openMap()"); g.wait_for_timeout(700); s(); X("$('mscroll').scrollTop=0"); g.wait_for_timeout(300); s(); X("stageSheet(3)"); g.wait_for_timeout(500); s(); X("shut();startStage(4);0"); g.wait_for_timeout(2600); X("$('tkb').click();$('tkb').click()"); g.wait_for_timeout(1800); s(); X("hushTalk()")
        X("run++;M.wave=0;M.clear=true;M.players=[M.players[0]];M.players[0].hp=2;M.players[0].pow=0;V=clone(M);phaseV='';waveDone();0"); g.wait_for_timeout(2300); s(); X("shut();run++;M.wave=1;M.over=true;M.winners=['me'];V=clone(M);storyEnd();0"); g.wait_for_timeout(3600); s(); b.close()
