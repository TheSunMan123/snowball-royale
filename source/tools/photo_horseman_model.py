from playwright.sync_api import sync_playwright as P
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); g=b.new_page(viewport={'width':700,'height':700}); g.on('pageerror',lambda e:print('ERR',str(e)[:300])); X=lambda c:g.evaluate("c=>__x(c)",c)
    g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:19,name:'Sunny',seen:true,log:99}));window.SB_K8=1"); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1500); X("setMine(19)"); g.add_style_tag(content="body>*:not(canvas):not(#c){visibility:hidden!important}")
    def s(n,c,l): X("W.dbgcam(%s,%s)"%(c,l)); g.wait_for_timeout(500); g.screenshot(path='film/%s.png'%n)
    s('m1','[0,1.7,5]','[0,1.35,0]'); s('m2','[3.4,1.9,-3.4]','[0,1.3,0]'); X("W.dbgr('horse')"); s('m3','[1.4,1.7,3.6]','[-1.8,1.25,0]'); X("W.dbgr('rear')"); s('m4','[2.4,1.3,4.0]','[-1.7,1.6,0]')
