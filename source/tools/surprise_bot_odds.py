# how often a surprise Legendary or Epic bot shows up, over 6000 matches
from playwright.sync_api import sync_playwright as P
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); g=b.new_page(); g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:0,name:'Sunny',seen:true,log:99}))"); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1000)
    print(g.evaluate("c=>__x(c)","(()=>{P.boss=null;seats=[{char:0},{char:1,bot:true},{char:2,bot:true},{char:3,bot:true}];let l=0,e=0,N=6000;for(let i=0;i<N;i++){lurker();if(seats.some(s=>s.bot&&[8,4].includes(s.char)))l++;if(seats.some(s=>s.bot&&[12,19].includes(s.char)))e++}return'Legendary 1 in '+(N/l).toFixed(2)+', Epic 1 in '+(N/e).toFixed(2)})()"))
