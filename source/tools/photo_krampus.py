from playwright.sync_api import sync_playwright as P
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); g=b.new_page(viewport={'width':520,'height':560}); g.on('pageerror',lambda e:print('ERR',str(e)[:500]))
    g.goto('file://'+__import__('os').getcwd()+'/dbg.html'); g.wait_for_timeout(1500); g.evaluate("document.querySelectorAll('#menu,#hud').forEach(e=>e.style.display='none');W.setHero(8,0)"); g.wait_for_timeout(1500)
    for i,(y,c,l) in enumerate([(0,[0,1.7,5.4],[0,1.25,0]),(.55,[0,1.6,3.1],[0,1.5,0]),(3.4,[0,2.2,5.6],[0,1.25,0])]):
        g.evaluate("([y,c,l])=>{const h=W.hero;h.yaw=y;h.am.visible=false;W.dbgcam(c,l)}",[y,c,l]); g.wait_for_timeout(900); g.screenshot(path=f'kv{i}.png')
