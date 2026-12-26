from playwright.sync_api import sync_playwright as P
import sys,glob,os
# each scene: intent, need, moves for me + 3 bots, preset
SC={'icicle':("icicle",0,"[{t:'block'},{t:'throw',to:'boss'},{t:'load'},{t:'throw',to:'boss'}]","to:[id[0],id[1]]"),
'beamok':("beam",2,"[{t:'block'},{t:'block'},{t:'load'},{t:'throw',to:'boss'}]","to:[]"),
'beamno':("beam",2,"[{t:'block'},{t:'load'},{t:'load'},{t:'throw',to:'boss'}]","to:[]"),
'tail':("tail",0,"[{t:'throw',to:'boss'},{t:'load'},{t:'block'},{t:'throw',to:'boss'}]","to:[]"),
'fly':("fly",0,"[{t:'giant',to:'boss'},{t:'throw',to:'boss'},{t:'load'},{t:'load'}]","to:[]"),
'dive':("dive",0,"[{t:'block'},{t:'load'},{t:'throw',to:'boss'},{t:'load'}]","to:[id[0],id[1]]"),
'armorok':("armor",2,"[{t:'throw',to:'boss'},{t:'throw',to:'boss'},{t:'load'},{t:'load'}]","to:[]"),
'armorno':("armor",3,"[{t:'throw',to:'boss'},{t:'block'},{t:'load'},{t:'load'}]","to:[]")}
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    for n in sys.argv[1].split(','):
        k,need,mv,to=SC[n]; g=b.new_page(viewport={'width':390,'height':780}); g.on('pageerror',lambda e:print(n,'ERR',str(e)[:500]))
        g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:0,dif:0,help:3,raid:'dragon',name:'Sunny',seen:true}));let q=[],t=0,man=false;const real=window.requestAnimationFrame.bind(window);window.requestAnimationFrame=f=>{q.push(f);return 1};window.__adv=n=>{for(let i=0;i<n;i++){t+=16.7;const k=q;q=[];k.forEach(f=>f(t))}};window.__man=v=>man=v;(function pump(){if(!man)__adv(3);real(pump)})();")
        g.goto('file://'+__import__('os').getcwd()+'/dbg.html'); g.click('.raidb.dragon'); g.click('#go'); g.wait_for_function("__sb.phase==='pick'",timeout=120000)
        g.evaluate("c=>__x(c)","(()=>{const id=M.players.map(p=>p.id);M.players.forEach(p=>{if(!p.boss)p.ammo=3});M.shell=0;M.intent={k:'%s',need:%d,%s};V.intent=M.intent;W.intent(V.intent,0);bossBar()})()"%(k,need,to)); g.wait_for_timeout(1800)
        g.evaluate("c=>__x(c)","(()=>{__man(true);window.LOG=[];window.cur=0;const o=W.play;W.play=(r,a,c)=>{const on=c.on;return o(r,a,{on(k,d){if(!['sfx','done','reveal'].includes(k))LOG.push(cur+' '+k+' '+JSON.stringify(d&&(d.id||d.to||d.ids||d.by)||'')+(d&&d.n||''));on(k,d)}})};const s=Snd.say;Snd.say=(...a)=>{LOG.push(cur+' VOICE '+a[0]);return s(...a)};const id=M.players.map(p=>p.id),A=%s;Object.keys(acts).forEach(k=>delete acts[k]);A.forEach((a,i)=>acts[id[i]]=a);acts.boss={t:'boss'};resolveNow()})()"%mv)
        for f in glob.glob(f'df_{n}_*.png'): os.remove(f)
        g.evaluate('__adv(30)')
        for i in range(40):
            g.evaluate("i=>{cur=i;__adv(7)}",i); g.wait_for_timeout(5); g.screenshot(path=f'df_{n}_{i:02d}.png')
            if g.evaluate("__sb.phase==='pick'"): break
        print(n,i,' | '.join(g.evaluate("LOG")),'-> next',g.evaluate("[__sb.V.intent.k,__sb.V.players.find(p=>p.boss).hp]")); g.close()
