# the Taiga crew's menus at three sizes, the change log and the rivals banner
from playwright.sync_api import sync_playwright as P
A=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']
with P() as p:
    for w,h,k in[(390,780,'n'),(375,600,'s'),(844,390,'l')]:
        b=p.chromium.launch(args=A); g=b.new_page(viewport={'width':w,'height':h}); g.on('pageerror',lambda e:print('ERR',(e.stack or str(e))[:400])); X=lambda c:g.evaluate("c=>__x(c)",c)
        g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:3,name:'Sunny',seen:true,log:99}))"); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(900)
        for i,c in enumerate((23,24,25,26)):
            X(f"view={c};hero()"); g.wait_for_timeout(1500); g.screenshot(path=f'film/{k}{i}.png')
            if k=='n' or c==23: X("$('kit').onclick()"); g.wait_for_timeout(400); g.screenshot(path=f'film/{k}k{i}.png'); X("shut()")
        X("changes()"); g.wait_for_timeout(500); g.screenshot(path=f'film/{k}log.png'); X("shut();P.boss=false;picker({sel:23,ok:'Start',done(){}})"); g.wait_for_timeout(1200); g.screenshot(path=f'film/{k}pick.png'); X("shut()")
        if k!='s':
            X("P.char=23;lurker=()=>{seats.forEach((s,i)=>{if(i)s.char=[0,24,25,26][i]||i})}"); g.click('#bsolo'); g.click('#go'); g.wait_for_timeout(300); g.click('#go')
            for j in range(40):
                g.wait_for_timeout(250)
                if g.evaluate("document.getElementById('ban').className").find('riv')>=0 : g.wait_for_timeout(400); g.screenshot(path=f'film/{k}ban.png'); print(k,'banner'); break
        b.close()
