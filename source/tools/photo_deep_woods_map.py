# the map, a stage sheet, the story lines and the clear screen for the deep woods
from playwright.sync_api import sync_playwright as P
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    for k,w,h in(('a',390,780),('b',375,600),('c',844,390)):
        g=b.new_page(viewport={'width':w,'height':h}); g.on('pageerror',lambda e:print('ERR',(e.stack or str(e))[:500])); X=lambda c:g.evaluate("c=>__x(c)",c)
        g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:0,name:'Sunny',seen:true,log:99,st:{'':[3,3,2,3,2,1,2,3,1]}}));"); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1200)
        X("openMap()"); g.wait_for_timeout(700); g.screenshot(path=f'film/m{k}1.png'); X("stageSheet(9)"); g.wait_for_timeout(500); g.screenshot(path=f'film/m{k}2.png'); X("stageSheet(5)"); g.wait_for_timeout(500); g.screenshot(path=f'film/m{k}3.png')
        if k!='c':
            X("shut();talk(TALK[9]);0"); g.wait_for_timeout(300); X("$('tkb').onclick();$('tkb').onclick();$('tkb').onclick();0"); g.wait_for_timeout(500); g.screenshot(path=f'film/m{k}4.png')
        g.close()
