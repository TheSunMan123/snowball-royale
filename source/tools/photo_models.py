# photographs any characters side by side: slot numbers, optional yaw list. python3 mod.py 29,30 out.png [yaw] [setup js on a]
from playwright.sync_api import sync_playwright as P
import sys,json
ERR=[]
L=[int(x) for x in sys.argv[1].split(',')]; yaw=float(sys.argv[3]) if len(sys.argv)>3 else .3; js=sys.argv[4] if len(sys.argv)>4 else ''
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    g=b.new_page(viewport={'width':min(1800,480*len(L)),'height':760}); g.on('pageerror',lambda e:ERR.append((e.stack or str(e))[:600]))
    g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:3,name:'Sunny',seen:true,log:99}))"); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1200)
    print(g.evaluate("([L,y,js])=>__x('W').dbgline(L,y,js)",[L,yaw,js])); g.add_style_tag(content='body>*:not(canvas){display:none!important}'); g.wait_for_timeout(1500); g.screenshot(path=sys.argv[2])
    print('errors',len(ERR),ERR[:1])
