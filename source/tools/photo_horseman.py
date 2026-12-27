# the Horseman's menus at three sizes, his entrance as a surprise bot, a win screen and an online match with him in it
from playwright.sync_api import sync_playwright as P
A=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']
with P() as p:
    for w,h,k in[(390,780,'n'),(375,600,'s'),(844,390,'l')]:
        b=p.chromium.launch(args=A); g=b.new_page(viewport={'width':w,'height':h}); g.on('pageerror',lambda e:print('ERR',(e.stack or str(e))[:400])); X=lambda c:g.evaluate("c=>__x(c)",c)
        g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:3,name:'Sunny',seen:true,log:99}))"); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(900); X("view=19;hero()"); g.wait_for_timeout(2300); g.screenshot(path=f'film/{k}1.png'); print(k,'can play him',X("P.char")); g.click('#unlock'); g.wait_for_timeout(500); g.screenshot(path=f'film/{k}2.png'); X("shut();$('kit').onclick()"); g.wait_for_timeout(400); g.screenshot(path=f'film/{k}3.png'); X("shut();P.boss=false;picker({sel:3,ok:'Start',done(){}})"); g.wait_for_timeout(1500); g.screenshot(path=f'film/{k}4.png')
        if k=='n':
            X("shut();lurker=()=>{seats[2].char=19}"); g.click('#bsolo'); g.click('#go'); g.wait_for_timeout(300); g.click('#go'); g.wait_for_timeout(1500); g.screenshot(path='film/n5.png'); g.wait_for_function("__sb.phase==='pick'",timeout=60000); X("(()=>{M.players.forEach((q,i)=>{if(i!==2){q.alive=false;q.hp=0}});M.over=true;M.winners=[M.players[2].id];V=clone(M);finish()})();0"); g.wait_for_timeout(3500); g.screenshot(path='film/n6.png')
        b.close()
