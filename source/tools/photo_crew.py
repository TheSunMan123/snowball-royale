from playwright.sync_api import sync_playwright as P
import sys
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); g=b.new_page(viewport={'width':1200,'height':640}); g.on('pageerror',lambda e:print('ERR',(e.stack or str(e))[:400])); X=lambda c:g.evaluate("c=>__x(c)",c)
    g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(2500); g.add_style_tag(content="body>*:not(canvas):not(#c){visibility:hidden!important}")
    X("W.dbgr('crew')"); X("W.dbgcam([%s],[%s])"%(sys.argv[1],sys.argv[2])); g.wait_for_timeout(1500); g.screenshot(path='film/crew.png')
