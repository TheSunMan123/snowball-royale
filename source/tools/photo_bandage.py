# the Bandage button at three screen sizes, with a present and an item on the dock too
from playwright.sync_api import sync_playwright as P
A=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']
with P() as p:
    for w,h,k in[(390,780,'n'),(375,600,'s'),(844,390,'l')]:
        b=p.chromium.launch(args=A); g=b.new_page(viewport={'width':w,'height':h}); g.on('pageerror',lambda e:print('ERR',str(e)[:300])); X=lambda c:g.evaluate("c=>__x(c)",c)
        g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:3,name:'Sunny',seen:true,log:99}))"); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(900); g.click('#bsolo'); g.click('#go'); g.wait_for_timeout(300); g.click('#go'); g.wait_for_function("__sb.phase==='pick'",timeout=60000)
        for i,(hp,gift) in enumerate(((1,0),(2,1))):
            X("(()=>{clearTimeout(timer);M.round=5;const p=M.players[0];p.hp=%d;p.ammo=3;p.pow=1;p.bleed=M.players[2].id;p.item=%s;M.gift=!!%d;V=clone(M);disp[p.id].hp=p.hp;tag(p.id);prompt();cards()})();0"%(hp,"'mirror'" if gift else 'null',gift)); g.wait_for_timeout(500); g.screenshot(path=f'film/bn{k}{i}.png')
            if i: g.click('.mv.bandage'); g.wait_for_timeout(200); print(k,g.inner_text('#hint') if g.query_selector('#hint') else '')
        b.close()
