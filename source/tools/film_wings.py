from playwright.sync_api import sync_playwright as P
import sys
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); g=b.new_page(viewport={'width':440,'height':380}); g.on('pageerror',lambda e:print('ERR',str(e)[:500]))
    g.add_init_script("let q=[],t=0,man=false;const real=window.requestAnimationFrame.bind(window);window.requestAnimationFrame=f=>{q.push(f);return 1};window.__adv=n=>{for(let i=0;i<n;i++){t+=16.7;const k=q;q=[];k.forEach(f=>f(t))}};window.__man=v=>man=v;(function pump(){if(!man)__adv(2);real(pump)})();")
    g.goto('file://'+__import__('os').getcwd()+'/dbg.html'); g.wait_for_timeout(1500); g.evaluate("document.querySelectorAll('#menu,#hud').forEach(e=>e.style.display='none');W.setHero(10,0);__man(true);__adv(60)")
    n=0
    def shot(ds,yaw,cam,steps,pre,cnt):
        global n
        g.evaluate("([k,y,c])=>{const h=W.hero;h.ds=k;h.dq=9;h.yaw=y;h.am.visible=false;W.dbgcam(c,[0,1.35,0])}",[ds,yaw,cam]); g.evaluate("n=>{for(let i=0;i<n;i++)__adv(1)}",pre)
        for i in range(cnt): g.evaluate("n=>__adv(n)",steps); g.screenshot(path=f'wv{n:02d}.png'); n+=1
    if sys.argv[1]=='flap': shot('fly',0,[0,4.6,8.6],8,90,8); shot('fly',.9,[0,2.2,9],8,60,8)
    else:
        for d in['idle','icicle','beam','tail','armor','tired','roar','stoop']: shot(d if d!='idle' else None,.25,[0,3.4,8.6],1,110,1)
        for d in['idle','roar','flare','fall']: shot(d if d!='idle' else None,-1.1,[0,2.6,8.6],1,110,1)
