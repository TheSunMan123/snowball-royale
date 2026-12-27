# stills of a story round: python3 still.py '[["pump","crow"]]' rounds w h out char
from playwright.sync_api import sync_playwright as P
import sys
wv,n,w,h,out,ch=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4]),sys.argv[5],int(sys.argv[6])
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); g=b.new_page(viewport={'width':w,'height':h}); g.on('pageerror',lambda e:print('ERR',(e.stack or str(e))[:500])); X=lambda c:g.evaluate("c=>__x(c)",c)
    g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:%d,name:'Sunny',seen:true,log:99,st:{'':[1,1,1,1,1]}}));"%ch); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1200)
    X("WORLDS[0].stages[0].w=%s;startStage(0)"%wv)
    for r in range(1,n+1):
        g.wait_for_function("__x('phaseV===\"pick\"&&M.round===%d')"%r,timeout=90000); g.wait_for_timeout(1300); g.screenshot(path=f'{out}{r}.png'); X("(()=>{M.players[0].hp=3;M.players[0].ammo=V.players[0].ammo=3;choose({t:'load'})})()")
