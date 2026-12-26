from playwright.sync_api import sync_playwright as P
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    g=b.new_page(viewport={'width':390,'height':780}); g.on('pageerror',lambda e:print('ERR',str(e)[:500]))
    g.add_init_script("window.SB_K8=1;localStorage.setItem('sbroyale',JSON.stringify({char:0,rivals:1,name:'Sunny',seen:true,log:99}));let q=[],t=0,man=false;const real=window.requestAnimationFrame.bind(window);window.requestAnimationFrame=f=>{q.push(f);return 1};window.__adv=n=>{for(let i=0;i<n;i++){t+=16.7;const k=q;q=[];k.forEach(f=>f(t))}};window.__man=v=>man=v;(function pump(){if(!man)__adv(3);real(pump)})();")
    g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(600); X=lambda c:g.evaluate("c=>__x(c)",c)
    X("lurker=()=>{seats[1].char=12}"); g.click('#bsolo'); g.click('#go'); g.click('#go'); n=0
    for mv,mine in [("{t:'throw',to:id[0]}","{t:'load'}"),("{t:'block'}","{t:'throw',to:id[1]}"),("{t:'power',to:id[0]}","{t:'load'}"),("{t:'throw',to:id[0]}","{t:'load'}")]:
        g.wait_for_function("__sb.phase==='pick'",timeout=120000); g.wait_for_timeout(1200)
        X("(()=>{clearTimeout(timer);M.round=4;const id=M.players.map(p=>p.id);M.players.forEach(p=>{p.ammo=2;p.pow=1;p.fort=2});if(%d===9)M.players[0].hp=1;V=clone(M);acts={};acts[id[1]]=%s;acts[id[0]]=%s;resolveNow()})()"%(9 if n>=36 else 0,mv,mine)); g.evaluate('__man(true)')
        for i in range(12): g.evaluate('__adv(%d)'%(14 if n>=24 and n<36 else 7)); g.wait_for_timeout(30); g.screenshot(path=f'sx_{n:02d}.png'); n+=1
        g.evaluate('__man(false)')
    g.wait_for_selector('#end:not([hidden])',timeout=60000); g.wait_for_timeout(2500); g.screenshot(path=f'sx_{n:02d}.png')
