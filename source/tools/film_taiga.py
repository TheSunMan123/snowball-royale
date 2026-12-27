import json
# steps the game's clock by hand and saves smooth video: python3 film.py scene out.mp4 [w h]
from playwright.sync_api import sync_playwright as P
import subprocess,sys,time
# RAID=dragon films a raid. RV=24 puts Greg across from you. Mjolnir over several rounds: python3 mjf.py "power,load,block" out.mp4 w h rivals. The rivals throw at him on "block"
mv,out,w,h,riv=sys.argv[1].split(","),sys.argv[2],int(sys.argv[3]),int(sys.argv[4]),int(sys.argv[5])
VC="""window.SB_K8=1;(()=>{let t=0,id=1,q=[],T=[];const RD=Date.now(),st=window.setTimeout.bind(window),rr=window.requestAnimationFrame.bind(window);let man=false;
window.requestAnimationFrame=f=>{q.push(f);return 1};performance.now=()=>t;Date.now=()=>RD+t;
window.setTimeout=(f,ms=0,...a)=>{const i=++id;T.push([t+ms,i,()=>f(...a)]);return i};window.clearTimeout=i=>{T=T.filter(x=>x[1]!==i)};window.setInterval=(f,ms)=>{const i=++id;const go=()=>{T.push([t+ms,i,()=>{f();go()}])};go();return i};window.clearInterval=window.clearTimeout;
window.__step=async ms=>{t+=ms;const d=T.filter(x=>x[0]<=t).sort((a,b)=>a[0]-b[0]);T=T.filter(x=>x[0]>t);d.forEach(x=>x[2]());const k=q;q=[];k.forEach(f=>f(t));if(man)document.getAnimations().forEach(a=>{if(a.__t===undefined){a.__t=0;a.pause()}else a.__t+=ms;const e=a.effect&&a.effect.getComputedTiming();if(e&&e.endTime!==Infinity&&a.__t>=e.endTime){try{a.finish()}catch(_){a.currentTime=a.__t}}else a.currentTime=a.__t});await 0};
window.__man=v=>man=v;(function pump(){if(!man)window.__step(40);st(()=>rr(pump),0)})()})();"""
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    g=b.new_page(viewport={'width':w,'height':h}); g.on('pageerror',lambda e:print('ERR',(e.stack or str(e))[:500])); X=lambda c:g.evaluate("c=>__x(c)",c)
    g.add_init_script(VC+"localStorage.setItem('sbroyale',JSON.stringify({char:"+__import__('os').environ.get('CH','23')+",rivals:%d,name:'Sunny',seen:true,log:99}));"%riv); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1500)
    RV=__import__('os').environ.get('RV'); X("(()=>{const r=Math.random;if(%d)Math.random=()=>r()*.49;})();0"%int(__import__("os").environ.get("BLEED","0"))); X("lurker=()=>{%s}"%(f"seats[2].char={RV}" if RV else "")); RD=__import__('os').environ.get('RAID'); g.click('.raidb.'+RD if RD else '#bsolo'); g.click('#go'); g.click('#go'); g.wait_for_function("__sb.phase==='pick'",timeout=120000); g.wait_for_timeout(1500); g.evaluate("__man(true)")
    ff=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','image2pipe','-c:v','mjpeg','-r','30','-i','-','-vf','scale=trunc(iw/2)*2:trunc(ih/2)*2','-c:v','libx264','-pix_fmt','yuv420p','-crf','20',out],stdin=subprocess.PIPE); n=0
    def step():
        global n; g.evaluate("(async()=>{window.__skip=true;await __step(16.67);window.__skip=false;await __step(16.67)})()"); ff.stdin.write(g.screenshot(type='jpeg',quality=85)); n+=1
    for k,m in enumerate(mv):
        print(m,'at',n)
        X("""(()=>{clearTimeout(timer);const id=M.players.map(p=>p.id),bo=M.players.find(p=>p.boss),t=bo?bo.id:id[id.length>2?2:1],mv='%s';if(%d===0){M.round=4;M.players.forEach((p,i)=>{p.ammo=3;p.pow=p.char===23?2:1;p.fort=2;if(!p.boss)p.hp=(mv==='hurt'||i)?3:2})}M.gift=false;M.giftWait=99;V=clone(M);acts={};id.forEach(i=>{if(!bo||i!==bo.id)acts[i]={t:'load'}});acts[id[0]]=mv==='power'||mv==='throw'?{t:mv,to:t}:{t:mv};if(mv==='block')acts[id[1]]={t:'throw',to:id[0]};if(mv==='duel'||mv==='gduel'){acts[id[0]]={t:'power',to:t};acts[t]={t:mv==='duel'?'throw':'giant',to:id[0]}}if(mv==='hitme'){acts[id[0]]={t:'power'};id.slice(1).forEach(i=>acts[i]={t:'throw',to:id[0]})}if(mv==='bandage')M.players[0].bleed=M.players[0].bleed||t,acts[id[0]]={t:'bandage'};if(mv==='cut')acts[t]={t:'power',to:id[0]};if(mv==='rfort'){acts[id[0]]={t:'throw',to:t};acts[t]={t:'block'}}if(mv==='hurt')acts[t]={t:'throw',to:id[0]};if(mv==='busy'){acts[id[0]]={t:'power',to:t};acts[t]={t:'throw',to:id[1]}}if(mv==='fort'){acts[id[0]]={t:'power',to:t};acts[t]={t:'block'}}resolveNow()})();0"""%(m,k))
        seen=False
        for i in range(620):
            step(); pk=g.evaluate("__x('phaseV')==='pick'")
            if not pk: seen=True
            if seen and pk or i>150 and not seen or len(sys.argv)>6 and n>int(sys.argv[6]): break
    for i in range(6): step()
    ff.stdin.close(); ff.wait()
