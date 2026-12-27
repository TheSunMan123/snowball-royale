# steps the game's clock by hand and saves smooth video: python3 film.py scene out.mp4 [w h]
from playwright.sync_api import sync_playwright as P
import subprocess,sys,time
scene,out=sys.argv[1],sys.argv[2]; w,h=(int(sys.argv[3]),int(sys.argv[4])) if len(sys.argv)>4 else (390,780)
VC="""window.SB_K8=1;(()=>{let t=0,id=1,q=[],T=[];const RD=Date.now(),st=window.setTimeout.bind(window),rr=window.requestAnimationFrame.bind(window);let man=false;
window.requestAnimationFrame=f=>{q.push(f);return 1};performance.now=()=>t;Date.now=()=>RD+t;
window.setTimeout=(f,ms=0,...a)=>{const i=++id;T.push([t+ms,i,()=>f(...a)]);return i};window.clearTimeout=i=>{T=T.filter(x=>x[1]!==i)};window.setInterval=(f,ms)=>{const i=++id;const go=()=>{T.push([t+ms,i,()=>{f();go()}])};go();return i};window.clearInterval=window.clearTimeout;
window.__step=async ms=>{t+=ms;const d=T.filter(x=>x[0]<=t).sort((a,b)=>a[0]-b[0]);T=T.filter(x=>x[0]>t);d.forEach(x=>x[2]());const k=q;q=[];k.forEach(f=>f(t));if(man)document.getAnimations().forEach(a=>{if(a.__t===undefined){a.__t=0;a.pause()}else a.__t+=ms;const e=a.effect&&a.effect.getComputedTiming();if(e&&e.endTime!==Infinity&&a.__t>=e.endTime){try{a.finish()}catch(_){a.currentTime=a.__t}}else a.currentTime=a.__t});await 0};
window.__man=v=>man=v;(function pump(){if(!man)window.__step(40);st(()=>rr(pump),0)})()})();"""
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    g=b.new_page(viewport={'width':w,'height':h}); g.on('pageerror',lambda e:print('ERR',str(e)[:400])); X=lambda c:g.evaluate("c=>__x(c)",c)
    g.add_init_script(VC+"localStorage.setItem('sbroyale',JSON.stringify({char:%d,rivals:3,name:'Sunny',seen:true,log:99}));"%(8 if scene=='many' else 12 if scene=='bleed' else 8 if scene=='wrath' else 19 if scene.startswith('r') and scene!='raid' else 13 if scene.startswith('sammy') else 4)); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1500)
    X("lurker=()=>{seats[2].char=%d}"%(4 if scene=='many' else 19 if scene=='rfar' else 4 if scene=='wrath' else 1 if scene.startswith('sammy') or scene.startswith('r') and scene!='raid' else 8)); g.click('.raidb.krampus' if scene=='raid' else '.raidb.dragon' if scene in('sammyd','rided') else '#bsolo'); g.click('#go'); g.wait_for_timeout(300)
    if scene in('intro','raid'): g.evaluate("__man(true)"); X("$('go').click()"); n=int(sys.argv[5]) if len(sys.argv)>5 else 110
    else:
        g.click('#go'); g.wait_for_function("__sb.phase==='pick'",timeout=120000); g.wait_for_timeout(1500); g.evaluate("__man(true)")
        X("(()=>{clearTimeout(timer);M.round=4;const id=M.players.map(p=>p.id);M.players.forEach((p,i)=>{p.ammo=i?4:1;p.pow=1;p.fort=2});if(M.players[0].char===12)M.players[0].hp=1;V=clone(M);acts={};id.forEach(i=>acts[i]=i==='boss'?{t:'boss'}:{t:'load'});%sresolveNow()})()"%('M.players[2].hp=1;M.players[2].saved=false;acts[id[0]]={t:"throw",to:id[2]};acts[id[1]]={t:"throw",to:id[0]};' if scene=='many' else 'acts[id[0]]={t:"load"};M.players[2].ammo=3;acts[id[2]]={t:"giant",to:id[0]};' if scene=='rlose19' else 'acts[id[0]]={t:"load"};acts[id[2]]={t:"power",to:id[0]};' if scene=='rfar' else "acts[id[0]]={t:'power'%s};"%('' if scene=='wrath' else (',to:"boss"' if scene in('sammyd','rided') else ',to:id[1]' if scene=='ride1' else ',to:id[2]')))); n=int(sys.argv[5]) if len(sys.argv)>5 else 250
    ff=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','image2pipe','-c:v','mjpeg','-r','30','-i','-','-vf','scale=trunc(iw/2)*2:trunc(ih/2)*2','-c:v','libx264','-pix_fmt','yuv420p','-crf','20',out],stdin=subprocess.PIPE)
    for i in range(n): g.evaluate("(async()=>{window.__skip=true;await __step(16.67);window.__skip=false;await __step(16.67)})()"); ff.stdin.write(g.screenshot(type='jpeg',quality=90))
    ff.stdin.close(); ff.wait()
