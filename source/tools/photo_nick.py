from playwright.sync_api import sync_playwright as P
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    INIT="window.SB_K8=1;localStorage.setItem('sbroyale',JSON.stringify({char:4,rivals:3,name:'Sunny',seen:true,log:99}));"
    for n,(w,h) in enumerate([(390,780),(375,600),(844,390)]):
        g=b.new_page(viewport={'width':w,'height':h}); g.on('pageerror',lambda e:print('ERR',str(e)[:300])); g.add_init_script(INIT); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(2000); g.screenshot(path=f'nm_{n}.png')
        if n==0:
            X=lambda c:g.evaluate("c=>__x(c)",c); g.click('#kit'); g.wait_for_timeout(700); g.screenshot(path='nm_3.png'); X('shut(true)'); g.click('.raidb.krampus'); g.click('#go'); g.wait_for_timeout(900); g.screenshot(path='nm_4.png')
        g.close()
    g=b.new_page(viewport={'width':390,'height':780}); g.on('pageerror',lambda e:print('ERR',str(e)[:500])); X=lambda c:g.evaluate("c=>__x(c)",c)
    g.add_init_script(INIT+"let q=[],t=0,man=false;const real=window.requestAnimationFrame.bind(window);window.requestAnimationFrame=f=>{q.push(f);return 1};window.__adv=n=>{for(let i=0;i<n;i++){t+=16.7;const k=q;q=[];k.forEach(f=>f(t))}};window.__man=v=>man=v;(function pump(){if(!man)__adv(3);real(pump)})();")
    g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(600); X("lurker=()=>{seats[2].char=8}"); g.click('#bsolo'); g.click('#go'); g.click('#go'); g.wait_for_timeout(50)
    g.wait_for_function("__sb.phase==='pick'",timeout=120000); g.wait_for_timeout(800)
    def film(js,nm,skip,cnt,st):
        X("(()=>{clearTimeout(timer);M.round=4;const id=M.players.map(p=>p.id);M.players.forEach(p=>{p.ammo=2;p.pow=1;p.fort=2});%s;resolveNow()})()"%js); g.evaluate('__man(true)')
        for _ in range(skip): g.evaluate('__adv(1)'); g.wait_for_timeout(8)
        for i in range(cnt): g.evaluate('__adv(%d)'%st); g.wait_for_timeout(20); g.screenshot(path=f'{nm}_{i:02d}.png')
        g.evaluate('__man(false)')
    film("M.players[0].hp=1;V=clone(M);acts={};acts[id[0]]={t:'load'};acts[id[1]]={t:'throw',to:id[0]};acts[id[2]]={t:'load'};acts[id[3]]={t:'load'}",'mi',110,24,8)
    g.wait_for_function("__sb.phase==='pick'",timeout=60000); g.wait_for_timeout(600)
    film("M.players[0].hp=3;V=clone(M);acts={};acts[id[0]]={t:'load'};acts[id[1]]={t:'load'};acts[id[2]]={t:'power'};acts[id[3]]={t:'load'}",'nc',300,14,9)
