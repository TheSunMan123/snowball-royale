# the Hunter's aiming pose from four sides, at rest and mid-recoil
from playwright.sync_api import sync_playwright as P
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); g=b.new_page(viewport={'width':560,'height':560}); g.on('pageerror',lambda e:print('ERR',(e.stack or str(e))[:400])); X=lambda c:g.evaluate("c=>__x(c)",c)
    g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:3,name:'Sunny',seen:true,log:99}));window.SB_K8=1"); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1200); g.add_style_tag(content="body>*:not(canvas):not(#c){visibility:hidden!important}"); X("W.setHero(23,0)"); g.wait_for_timeout(1500); i=0
    for k,rec in((1,0),(1,1),(.5,0),(0,0)):
        X(f"W.dbgaim({k},{rec})")
        for cm in(['[0,1.9,4.4]','[-3.2,1.9,3]','[4.2,1.7,.6]','[1.2,2.7,-4.2]'] if i<4 else ['[0,1.9,4.4]','[-3.2,1.9,3]']): X("W.dbgcam(%s,[0,1.25,.3])"%cm); g.wait_for_timeout(300); g.screenshot(path=f'film/ai{i:02d}.png'); i+=1
