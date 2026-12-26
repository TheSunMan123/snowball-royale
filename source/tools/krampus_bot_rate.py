from playwright.sync_api import sync_playwright as P
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); g=b.new_page(viewport={'width':390,'height':780}); g.on('pageerror',lambda e:print('ERR',str(e)[:300]))
    g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:0,rivals:4,name:'Sunny',seen:true,log:14}))"); g.goto('file://'+__import__('os').getcwd()+'/dbg.html'); g.wait_for_timeout(1000)
    print(g.evaluate("c=>__x(c)","""(()=>{const mk=(n,ch,boss)=>{P.boss=boss;seats=[{id:'me',char:ch}];const u=[ch];for(let i=1;i<n;i++)seats.push(botSeat(i,u))};const rate=(n,ch,boss)=>{let c=0,mx=0;mk(n,ch,boss);for(let i=0;i<20000;i++){lurker();const k=seats.filter(s=>s.bot&&s.char===8).length;c+=k>0;mx=Math.max(mx,k)}return (c/200).toFixed(1)+'% max '+mx};const o={'5 players':rate(5,0,false),'3 players':rate(3,0,false),'1v1':rate(2,0,false),'you are Krampus':rate(5,8,false),'raid':rate(5,0,true)};P.boss=false;seats=[];return JSON.stringify(o)})()"""))
    g.click('#bsolo'); g.evaluate("window.R0=Math.random;let n=0;Math.random=()=>R0()"); 
    # force one: keep starting until he shows
    g.evaluate("c=>__x(c)","(()=>{const o=lurker;window.__f=1})()"); g.click('#go')
    for i in range(80):
        if g.evaluate("__sb.V&&__sb.V.players.some(p=>p.bot&&p.char===8)"): break
        g.evaluate("c=>__x(c)","begin()"); g.wait_for_timeout(60)
    print('tries',i); g.wait_for_timeout(1500); g.screenshot(path='lk0.png'); g.wait_for_function("__sb.phase==='pick'",timeout=60000); g.wait_for_timeout(1200); g.screenshot(path='lk1.png')
