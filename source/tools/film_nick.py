from playwright.sync_api import sync_playwright as P
import sys
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    for n in sys.argv[1].split(','):
        g=b.new_page(viewport={'width':390,'height':780}); g.on('pageerror',lambda e:print(n,'ERR',str(e)[:500]))
        g.add_init_script("window.SB_K8=1;localStorage.setItem('sbroyale',JSON.stringify({char:4,dif:0,rivals:3,name:'Sunny',seen:true,log:26}));let q=[],t=0,man=false;const real=window.requestAnimationFrame.bind(window);window.requestAnimationFrame=f=>{q.push(f);return 1};window.__adv=n=>{for(let i=0;i<n;i++){t+=16.7;const k=q;q=[];k.forEach(f=>f(t))}};window.__man=v=>man=v;(function pump(){if(!man)__adv(3);real(pump)})();")
        g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(600)
        if n=='dragon': g.click('.raidb.dragon')
        elif n=='krampus': g.click('.raidb.krampus')
        else: g.click('#bsolo')
        g.click('#go'); g.click('#go'); g.wait_for_function("__sb.phase==='pick'",timeout=120000); g.wait_for_timeout(2500)
        boss=n in('dragon','krampus'); tgt="'boss'" if boss else "id[2]"; oth="{t:'load'}" if n!='fort' else "{t:'block'}"
        X=lambda c:g.evaluate("c=>__x(c)",c)
        X("(()=>{window.LOG=[];window.cur=0;const o=W.play;W.play=(r,a,c)=>{const on=c.on;return o(r,a,{on(k,d){if(!['done','reveal'].includes(k))LOG.push(cur+' '+(k==='sfx'?'~'+d:k)+' '+(d&&d.s||d&&d.n||''));on(k,d)}})};M.round=4;const id=M.players.map(p=>p.id);M.players.forEach(p=>{if(!p.boss){p.ammo=2;p.pow=1}});%s;V=clone(M);Object.keys(acts).forEach(k=>delete acts[k]);id.forEach(i=>acts[i]=i==='boss'?{t:'boss'}:{t:'load'});acts[id[0]]={t:'power',to:%s};%s;resolveNow()})()"%("M.intent=V.intent={k:'%s',to:[]};W.intent(M.intent,0)"%('fly' if n=='dragon' else 'rest') if boss else '',tgt,'' if boss else "acts[id[2]]=%s"%oth))
        g.evaluate('__man(true)')
        for _ in range(40): g.evaluate('__adv(1)'); g.wait_for_timeout(25)
        for i in range(124): g.evaluate("i=>{cur=i;for(let j=0;j<4;j++)__adv(1)}",i); g.wait_for_timeout(20); g.screenshot(path=f'nf_{n}_{i:02d}.png')
        print(n,' | '.join(g.evaluate("LOG"))); g.close()
