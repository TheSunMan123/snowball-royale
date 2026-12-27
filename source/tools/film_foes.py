# films story rounds (ST=stage number from 0, HP=boss hits left on the pumpkin): python3 film_story.py '[["ghost","twig"]]' 'load,block,throw' out.mp4 w h char
import json
# steps the game's clock by hand and saves smooth video: python3 film.py scene out.mp4 [w h]
from playwright.sync_api import sync_playwright as P
import subprocess,sys,time,os
WD=int(os.environ.get('WD',1))
ST=int(os.environ.get('ST',5))
wv,mv,out,w,h,ch=sys.argv[1],sys.argv[2].split(","),sys.argv[3],int(sys.argv[4]),int(sys.argv[5]),int(sys.argv[6])
VC="""window.SB_K8=1;(()=>{let t=0,id=1,q=[],T=[];const RD=Date.now(),st=window.setTimeout.bind(window),rr=window.requestAnimationFrame.bind(window);let man=false;
window.requestAnimationFrame=f=>{q.push(f);return 1};performance.now=()=>t;Date.now=()=>RD+t;
window.setTimeout=(f,ms=0,...a)=>{const i=++id;T.push([t+ms,i,()=>f(...a)]);return i};window.clearTimeout=i=>{T=T.filter(x=>x[1]!==i)};window.setInterval=(f,ms)=>{const i=++id;const go=()=>{T.push([t+ms,i,()=>{f();go()}])};go();return i};window.clearInterval=window.clearTimeout;
window.__step=async ms=>{t+=ms;const d=T.filter(x=>x[0]<=t).sort((a,b)=>a[0]-b[0]);T=T.filter(x=>x[0]>t);d.forEach(x=>x[2]());const k=q;q=[];k.forEach(f=>f(t));if(man)document.getAnimations().forEach(a=>{if(a.__t===undefined){a.__t=0;a.pause()}else a.__t+=ms;const e=a.effect&&a.effect.getComputedTiming();if(e&&e.endTime!==Infinity&&a.__t>=e.endTime){try{a.finish()}catch(_){a.currentTime=a.__t}}else a.currentTime=a.__t});await 0};
window.__man=v=>man=v;(function pump(){if(!man)window.__step(40);st(()=>rr(pump),0)})()})();"""
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    g=b.new_page(viewport={'width':w,'height':h}); g.on('pageerror',lambda e:print('ERR',(e.stack or str(e))[:500])); X=lambda c:g.evaluate("c=>__x(c)",c)
    g.add_init_script(VC+"localStorage.setItem('sbroyale',JSON.stringify({char:%d,name:'Sunny',seen:true,log:99,st:{'':Array(15).fill(1),'#2':Array(15).fill(1)}}));"%ch); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1500)
    X("WORLDS[%d].stages[%d].w=%s"%(WD,ST,wv)); X("wd=%d;startStage(%d)"%(WD,ST)); g.wait_for_function("__sb.phase==='pick'",timeout=120000); g.evaluate("__man(true)")
    ff=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','image2pipe','-c:v','mjpeg','-r','15','-i','-','-vf','scale=trunc(iw/2)*2:trunc(ih/2)*2','-c:v','libx264','-pix_fmt','yuv420p','-crf','20',out],stdin=subprocess.PIPE); n=0
    def step(): 
        global n; g.evaluate("(async()=>{for(let i=0;i<4;i++){window.__skip=i<3;await __step(16.67)}})()"); ff.stdin.write(g.screenshot(type='jpeg',quality=85)); n+=1
    for m in mv:
        for i in range(6): step()
        print(m,'at',n,X("JSON.stringify(M.players.map(p=>p.name+' '+p.hp+' '+(p.act?p.act.t:'')))"))
        k=m.split(':'); X("(()=>{M.players[0].ammo=4;M.players[0].hp=3;V.players[0].ammo=4;const f=M.players.filter(p=>p.foe&&p.alive);choose({t:'%s',to:f[%s%%f.length]&&f[%s%%f.length].id})})()"%(k[0],k[1] if len(k)>1 else 0,k[1] if len(k)>1 else 0)); 
        for i in range(260):
            step()
            if g.evaluate("__sb.phase!=='pick'"): break
        for i in range(260):
            step()
            if g.evaluate("__sb.phase==='pick'") or X("!!M.clear||M.over"): break
    for i in range(10): step()
    ff.stdin.close(); ff.wait()
