s=open('dist.html').read();k="window.__sb={get V(){return V},";assert s.count(k)==1
s=s.replace('portrait,gaze:(id,f)=>gaze(by(id),f),SEAT,CH,setHero,','tw:()=>[tws.length,scale,freeze,+now.toFixed(2),tws.slice(0,4).map(w=>[w.t,w.d])],dbgr(k){if(k==="xr"){const a=hero;a.h.visible=false;a.xr.visible=true}if(k==="bare")bare(hero,true);if(k==="horse"){const h=steed();h.g.position.set(-2,0,0);h.g.rotation.y=.9;sc.add(h.g);window.__h=h;h.run(1.2,1)}if(k==="rear"){__h.rear=1;__h.run(1.2,0);__h.g.rotation.x=-.6;__h.g.position.y=.4}},dbgcam(p,l){mode="x";goal.p.set(...p);goal.l.set(...l);goal.off=0;view.p.copy(goal.p);view.l.copy(goal.l);view.off=0},portrait,gaze:(id,f)=>gaze(by(id),f),SEAT,CH,setHero,',1)
s=s.replace('vsrc.start();return','window.VO&&VO.push({n:k,t:performance.now()/1000,d:b.duration,r:window.__sb&&__sb.V?__sb.V.round:0});vsrc.start();return',1)
s=s.replace('s.connect(g).connect(sg);s.start();return{s,g','s.connect(g).connect(sg);s.start();window.SX&&SX.push([k,+(performance.now()/1000).toFixed(2)]);return{s,g',1)
assert s.count('step(dt);R.render(sc,cam);onframe();')==1;s=s.replace('step(dt);R.render(sc,cam);onframe();','step(dt);window.__skip||R.render(sc,cam);onframe();')
assert 'VO.push' in s and 'SX.push' in s
s=s.replace('<head>','<head><script>if(!window.SB_GATE)window.SB_GUEST=1</script>',1);assert 'SB_GUEST=1' in s
s=s.replace('const open8=()=>','const open8=()=>!!window.SB_K8||',1).replace('open12=()=>','open12=()=>!!window.SB_K8||',1).replace('open22=()=>','open22=()=>!!window.SB_K8||',1).replace('open19=()=>','open19=()=>!!window.SB_K8||',1)
open('dbg.html','w').write(s.replace(k,"window.__x=c=>eval(c);"+k))
