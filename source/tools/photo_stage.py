# first round of a stage at several screen sizes: stage char out
from playwright.sync_api import sync_playwright as P
import sys
s,ch,out=sys.argv[1],int(sys.argv[2]),sys.argv[3]; SZ=[(390,844),(375,667),(1280,720),(844,390)]
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    for i,(w,h) in enumerate(SZ):
        g=b.new_page(viewport={'width':w,'height':h}); g.on('pageerror',lambda e:print('ERR',str(e)[:300])); X=lambda c:g.evaluate("c=>__x(c)",c)
        g.add_init_script("window.SB_K8=1;localStorage.setItem('sbroyale',JSON.stringify({char:%d,name:'Sunny',seen:true,log:99,st:{'':Array(15).fill(2)}}))"%ch); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(900)
        for a in sys.argv[4:]: X(a)
        X("startStage(%s)"%s); g.wait_for_function("__sb.phase==='pick'",timeout=90000); g.wait_for_timeout(1500); g.screenshot(path=f'{out}{i}.png'); g.close()
