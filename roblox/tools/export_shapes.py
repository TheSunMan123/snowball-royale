from playwright.sync_api import sync_playwright as P
import json,collections
JS="""(()=>{const h=W.hero,g=h.g;g.position.set(0,0,0);g.rotation.set(0,0,0);g.scale.setScalar(1);h.b.position.set(0,0,0);h.b.rotation.set(0,0,0);h.b.scale.setScalar(1);h.h.rotation.set(0,0,0);h.R.rotation.set(0,0,0);h.L.rotation.set(0,0,0);h.f.position.set(0,0,0);h.f.rotation.set(0,0,0);g.updateMatrixWorld(true);
const T=W.hero.g.matrixWorld.constructor,V=h.g.position.constructor,Q=h.g.quaternion.constructor,out=[];const skip=new Set([h.w,h.am,h.ring,h.aim,h.mound,h.ice,h.warn,h.splat,h.shut].filter(Boolean));
const part=m=>{for(let p=m;p;p=p.parent){if(skip.has(p))return'';if(p===h.h)return'head';if(p===h.R)return'armR';if(p===h.L)return'armL';if(p===h.f)return'feet';if(p===h.b)return'body';if(p===g)return''}return''};
g.traverse(m=>{if(!m.isMesh||m.material.side===1)return;const pt=part(m);if(!pt)return;const G=m.geometry;G.computeBoundingBox();const p=new V,q=new Q,s=new V;m.matrixWorld.decompose(p,q,s);const b=G.boundingBox,c=b.getCenter(new V),z=b.getSize(new V);c.multiply(s).applyQuaternion(q).add(p);out.push({part:pt,t:G.type.replace('Geometry',''),pr:G.parameters?Object.values(G.parameters).filter(x=>typeof x!=='object').slice(0,9):[],p:c.toArray(),q:q.toArray(),s:[z.x*Math.abs(s.x),z.y*Math.abs(s.y),z.z*Math.abs(s.z)],c:'#'+m.material.color.getHexString(),e:m.material.emissiveIntensity>1&&m.material.emissive&&m.material.emissive.getHex()?1:0,eye:(()=>{for(let x=m;x;x=x.parent)if(x===h.eyes)return 1;return 0})()})});
const piv={};for(const k of['h','R','L'])piv[k]=h[k].getWorldPosition(new V).toArray();return JSON.stringify({piv,out})})()"""
O={}
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    g=b.new_page(viewport={'width':300,'height':300}); g.on('pageerror',lambda e:print('ERR',str(e)[:300]))
    g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:0,name:'S',seen:true,log:99}))"); g.goto('file:///home/claude/sb/dbgw.html'); g.wait_for_timeout(1000); g.evaluate("window.NOW=1"); X=lambda c:g.evaluate("c=>__x(c)",c)
    for c in (0,1,2,5):
        X(f"W.setHero({c},0)"); g.wait_for_timeout(1600); r=json.loads(X(JS)); O[c]=r; print(c,len(r['out']),collections.Counter(x['t'] for x in r['out']),collections.Counter(x['part'] for x in r['out']),r['piv'])
json.dump(O,open('/home/claude/rbx/shapes.json','w'))
