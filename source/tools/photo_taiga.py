from playwright.sync_api import sync_playwright as P
import sys
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); g=b.new_page(viewport={'width':560,'height':620}); g.on('pageerror',lambda e:print('ERR',(e.stack or str(e))[:400])); X=lambda c:g.evaluate("c=>__x(c)",c)
    g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:3,name:'Sunny',seen:true,log:99}));window.SB_K8=1"); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1500); g.add_style_tag(content="body>*:not(canvas):not(#c){visibility:hidden!important}")
    for c in map(int,sys.argv[1].split(',')):
        X(f"W.setHero({c},0)"); g.wait_for_timeout(1700)
        for n,cm,l in(('a','[0,1.8,5]','[0,1.32,0]'),('b','[3.2,1.9,3.2]','[0,1.3,0]'),('c','[-3.0,1.9,-3.2]','[0,1.3,0]')): X("W.dbgcam(%s,%s)"%(cm,l)); g.wait_for_timeout(350); g.screenshot(path=f'film/tg{c}{n}.png')
