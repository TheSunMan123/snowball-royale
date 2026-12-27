from playwright.sync_api import sync_playwright as P
E=[]
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    for i,(w,h) in enumerate(((390,844),(375,667),(1280,720))):
        g=b.new_page(viewport={'width':w,'height':h}); g.on('pageerror',lambda e:E.append((e.stack or str(e))[:500])); X=lambda c:g.evaluate("c=>__x(c)",c)
        g.add_init_script("window.SB_K8=%d;localStorage.setItem('sbroyale',JSON.stringify({char:37,name:'Sunny',seen:true,log:99,st:{'':Array(15).fill(2),'#2':[3,2,1,3]}}))"%(i!=1)); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1200); X("view=37;hero()"); g.wait_for_timeout(1500); g.screenshot(path=f'mk{i}a.png')
        if i==1: g.click('#unlock')
        else: g.click('#kit')
        g.wait_for_timeout(600); g.screenshot(path=f'mk{i}b.png'); X("shut()"); X("toWorld(1);openMap()"); g.wait_for_timeout(900); g.screenshot(path=f'mk{i}c.png'); X("$('mscroll').scrollTop=0"); g.wait_for_timeout(300); g.screenshot(path=f'mk{i}d.png'); X("stageSheet(8)"); g.wait_for_timeout(500); g.screenshot(path=f'mk{i}e.png'); g.close()
print(len(E),E[:2])
