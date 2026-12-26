// 3D world: arena, characters, effects. Exposes W.
const W=(()=>{
const T=THREE;if('legacyMode'in T.ColorManagement)T.ColorManagement.legacyMode=false;T.ColorManagement.enabled=true;
const SEAT=['#e5344b','#1d9bf0','#ffb400','#22b573','#a94fe0','#ff7a1a','#14b8b0','#ec5aa8','#5c1f3a'];
const cv=document.getElementById('gl');
let R;try{R=new T.WebGLRenderer({canvas:cv,antialias:true,powerPreference:'high-performance'})}catch(e){document.body.innerHTML='<p style="padding:40px 24px;font-size:20px;text-align:center">This game needs 3D graphics, and they are turned off or not supported in this browser. Try the latest Chrome or Safari.</p>';throw e}
R.outputEncoding=T.sRGBEncoding;R.toneMapping=T.ACESFilmicToneMapping;R.toneMappingExposure=.92;R.shadowMap.enabled=true;R.shadowMap.type=T.PCFSoftShadowMap;
const sc=new T.Scene();sc.fog=new T.Fog('#dfa9bb',30,120);
const cam=new T.PerspectiveCamera(34,1,.1,300);
let seed=7;const rn=()=>(seed=(seed*16807)%2147483647)/2147483647;
const rr=(a,b)=>a+Math.random()*(b-a),lerp=(a,b,t)=>a+(b-a)*t,cl=(x,a=0,b=1)=>Math.min(b,Math.max(a,x));
const ez={out:t=>1-(1-t)**3,in:t=>t*t*t,io:t=>t<.5?4*t*t*t:1-(-2*t+2)**3/2,back:t=>1+2.7*(t-1)**3+1.7*(t-1)**2,lin:t=>t};
// ---- light
const hemi=new T.HemisphereLight('#a8c2ff','#c9a6d6',.6);sc.add(hemi);
const sun=new T.DirectionalLight('#ffd6a8',2.35);sun.position.set(-9,12,8);sun.castShadow=true;
sun.shadow.mapSize.set(2048,2048);Object.assign(sun.shadow.camera,{left:-11,right:11,top:11,bottom:-11,near:1,far:40});sun.shadow.bias=-.0006;sun.shadow.normalBias=.03;sun.shadow.radius=2.2;sc.add(sun);
const rim=new T.DirectionalLight('#8fb4ff',.9);rim.position.set(6,6,-10);sc.add(rim);
// ---- materials with a soft rim light
const mats={};
function mat(c,o={}){const k=c+JSON.stringify(o);if(mats[k])return mats[k];
 const{rimless,...oo}=o,m=new T.MeshStandardMaterial({color:c,roughness:.72,metalness:0,...oo}),rimc=rimless?0:.3;m.customProgramCacheKey=()=>'rim'+rimc;
 m.onBeforeCompile=s=>{s.fragmentShader=s.fragmentShader.replace('#include <output_fragment>',`float rf=pow(1.-clamp(dot(normalize(vViewPosition),normal),0.,1.),3.);outgoingLight+=vec3(1.,.86,.8)*rf*${rimc.toFixed(2)};\n#include <output_fragment>`)};
 return mats[k]=m}
const mesh=(g,m,p=[0,0,0],s=[1,1,1],r=[0,0,0],sh=true)=>{const o=new T.Mesh(g,m);o.position.set(...p);o.scale.set(...s);o.rotation.set(...r);o.castShadow=sh;o.receiveShadow=sh;return o};
const G={s:new T.SphereGeometry(1,22,16),c:new T.ConeGeometry(1,1,24),y:new T.CylinderGeometry(1,1,1,24),cap:new T.CapsuleGeometry(.5,1,6,16),t:new T.TorusGeometry(1,.3,12,28),b:new T.BoxGeometry(1,1,1),ico:new T.IcosahedronGeometry(1,1),k:new T.ConeGeometry(1,1,7),l:new T.TorusGeometry(1,.3,6,16),f:new T.SphereGeometry(1,11,8)};
const inkM=new T.MeshBasicMaterial({color:'#1c2547',side:T.BackSide});inkM.onBeforeCompile=s=>{s.vertexShader=s.vertexShader.replace('#include <project_vertex>','vec4 mvPosition=modelViewMatrix*vec4(transformed,1.);vec3 nn=normalize(normalMatrix*normal);mvPosition.xyz+=nn*clamp(-mvPosition.z*.0021,.012,.05);gl_Position=projectionMatrix*mvPosition;')};
const ink=g=>{const o=new T.Mesh(g,inkM);o.onBeforeRender=()=>{};return o};
const vcM={};function vc(flat){return vcM[flat]||(vcM[flat]=(()=>{const m=mat('#ffffff',{vertexColors:true,flatShading:!!flat,roughness:flat?.8:.62});return m})())}
// joins the plain-coloured parts of a group into one mesh, so a character costs a handful of draws instead of fifty
function weld(root,outline=true,stop=[]){root.updateMatrixWorld(true);const inv=root.matrixWorld.clone().invert(),bk={};
 const walk=o=>{if(stop.includes(o))return;if(o.isMesh&&o.material.isMeshStandardMaterial&&!o.material.transparent&&!o.material.isMeshPhysicalMaterial&&o.material.emissive.getHex()===0)(bk[o.material.flatShading?1:0]=bk[o.material.flatShading?1:0]||[]).push(o);o.children.forEach(walk)};root.children.forEach(walk);
 for(const k in bk){let nv=0,ni=0;for(const o of bk[k]){nv+=o.geometry.attributes.position.count;ni+=o.geometry.index?o.geometry.index.count:o.geometry.attributes.position.count}
  const P=new Float32Array(nv*3),N=new Float32Array(nv*3),C=new Float32Array(nv*3),X=new Uint32Array(ni),v=new T.Vector3(),nm=new T.Matrix3(),mm=new T.Matrix4();let a=0,b=0;
  for(const o of bk[k]){mm.multiplyMatrices(inv,o.matrixWorld);nm.getNormalMatrix(mm);const g=o.geometry,p=g.attributes.position,n=g.attributes.normal,c=o.material.color,flip=mm.determinant()<0;
   for(let i=0;i<p.count;i++){v.fromBufferAttribute(p,i).applyMatrix4(mm).toArray(P,(a+i)*3);v.fromBufferAttribute(n,i).applyMatrix3(nm).normalize().toArray(N,(a+i)*3);c.toArray(C,(a+i)*3)}
   const q=g.index,cnt=q?q.count:p.count;for(let i=0;i<cnt;i+=3){const z=[0,1,2].map(j=>a+(q?q.getX(i+j):i+j));if(flip)z.reverse();X.set(z,b+i)}a+=p.count;b+=cnt;o.parent.remove(o)}
  const g=new T.BufferGeometry();g.setAttribute('position',new T.BufferAttribute(P,3));g.setAttribute('normal',new T.BufferAttribute(N,3));g.setAttribute('color',new T.BufferAttribute(C,3));g.setIndex(new T.BufferAttribute(X,1));
  const m=new T.Mesh(g,vc(+k));m.castShadow=m.receiveShadow=true;m.userData.own=1;root.add(m);if(outline)root.add(ink(g))}
 return root}
const keepG=new Set(Object.values(G)),keepM=()=>new Set([...Object.values(mats),inkM,legO,white,iceBox,swirl,eyeM,wingSkin,emberM,amberM,violM]);
const scrap=g=>{sc.remove(g);const k=keepM();g.traverse(o=>{if(!o.isMesh)return;if(!keepG.has(o.geometry))o.geometry.dispose();if(!k.has(o.material))o.material.dispose()})};
const tmp=new T.Group();sc.add(tmp);
const S=(m,p,s,r)=>mesh(G.s,m,p,typeof s==='number'?[s,s,s]:s,r);
// ---- sky
const skyU={a:{value:new T.Color('#ffc9a3')},b:{value:new T.Color('#e79ab0')},c:{value:new T.Color('#6f8fd6')},g:{value:1},n:{value:0}};
const sky=new T.Mesh(new T.SphereGeometry(150,32,20),new T.ShaderMaterial({side:T.BackSide,depthWrite:false,fog:false,uniforms:skyU,
 vertexShader:'varying vec3 d;void main(){d=normalize(position);gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
 fragmentShader:'varying vec3 d;uniform vec3 a,b,c;uniform float g,n;void main(){float h=d.y;vec3 k=mix(a,b,smoothstep(.0,.2,h));k=mix(k,c,smoothstep(.14,.62,h));float s=max(dot(d,normalize(vec3(.35,.12,-1.))),0.);k+=g*vec3(1.,.6,.3)*(pow(s,260.)*1.2+pow(s,10.)*.3);float w=sin(d.x*9.+h*26.)*sin(d.x*4.-h*11.+1.7);k+=g*vec3(.2,.1,.08)*smoothstep(.35,1.,w)*smoothstep(.05,.2,h)*smoothstep(.55,.25,h);if(n>0.){float v=d.x*3.2+sin(d.x*5.+1.)*.5;float b1=.2+.05*sin(v*1.7)+.03*sin(v*4.1),b2=.33+.05*sin(v*1.3+2.);float q1=smoothstep(0.,.02,h-b1)*exp(-max(h-b1,0.)*11.),q2=smoothstep(0.,.02,h-b2)*exp(-max(h-b2,0.)*9.);float st=.65+.35*sin(d.x*46.+sin(h*20.));k+=n*(vec3(.05,.75,.5)*q1*st+vec3(.25,.3,.85)*q2*.7*st)*step(d.z,.3);}gl_FragColor=vec4(k,1.);\n#include <encodings_fragment>\n}'}));sc.add(sky);
// ---- mountains
for(const [rad,hgt,base,top,sd] of [[88,17,'#b99ac4','#ffd9c9',3],[66,9.5,'#8d8cc0','#f7d3d6',11]]){
 const N=150,pos=[],col=[],idx=[],ca=new T.Color(base),cb=new T.Color(top);
 const hg=i=>{const t=i/N*Math.PI*2;return hgt*(.42+.24*Math.abs(Math.sin(t*5+sd))+.2*Math.abs(Math.sin(t*11.3+sd*2))+.14*Math.abs(Math.sin(t*23+sd)))};
 for(let i=0;i<=N;i++){const t=i/N*Math.PI*2,h=hg(i%N);for(const [f,k] of [[-.15,0],[.45,.2],[.7,.75],[1,1]]){const j=f>0&&f<1?Math.sin(i*7.1+f*9)*.09:0,q=rad-f*2*Math.sin(i*2.3);pos.push(Math.cos(t)*q,h*(f+j),Math.sin(t)*q);const c=ca.clone().lerp(cb,cl(k+(Math.sin(i*3.7)*.25*(f>.3?1:0))));col.push(c.r,c.g,c.b)}}
 for(let i=0;i<N;i++)for(let k=0;k<3;k++){const a=i*4+k,b=a+4;idx.push(a,a+1,b,b,a+1,b+1)}
 const g=new T.BufferGeometry();g.setAttribute('position',new T.Float32BufferAttribute(pos,3));g.setAttribute('color',new T.Float32BufferAttribute(col,3));g.setIndex(idx);
 const m=new T.Mesh(g,new T.MeshBasicMaterial({vertexColors:true,side:T.DoubleSide,fog:false}));m.position.y=-1;m.name='mt';sc.add(m)}
// ---- snow ground
const hill=(x,z)=>{const d=Math.hypot(x*.85,z);return cl((d-8.5)/14)**1.4*(1.7+1.5*Math.sin(x*.22+1)*Math.cos(z*.19)+.6*Math.sin(x*.5+z*.4))+(Math.sin(x*1.3)*Math.cos(z*1.1)+Math.sin(x*2.7+z*2.1)*.5)*.028};
{const g=new T.PlaneGeometry(130,130,150,150);g.rotateX(-Math.PI/2);const p=g.attributes.position;for(let i=0;i<p.count;i++)p.setY(i,hill(p.getX(i),p.getZ(i)));g.computeVertexNormals();
 const m=new T.MeshStandardMaterial({color:'#d9e4ff',roughness:.86});
 m.onBeforeCompile=s=>{s.vertexShader='varying vec3 wp;\n'+s.vertexShader.replace('#include <begin_vertex>','#include <begin_vertex>\nwp=position;');
  s.fragmentShader='varying vec3 wp;float hh(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}\n'+s.fragmentShader.replace('#include <output_fragment>','float dd=length(wp.xz*vec2(1.,.85));float nn=sin(wp.x*2.1+sin(wp.z*1.7)*1.3)*sin(wp.z*2.4+sin(wp.x*1.3));outgoingLight*=mix(vec3(1.),vec3(.66,.8,1.03),(1.-smoothstep(5.2,6.4,dd+nn*.35))*(.8+.2*nn));outgoingLight*=mix(vec3(1.),vec3(.86,.9,1.05),smoothstep(.2,.9,nn)*.6);vec2 q=floor(wp.xz*26.);float k=hh(q);float tw=step(.988,k)*pow(max(0.,sin(k*900.+dot(normalize(vViewPosition),vec3(31.,47.,23.)))),12.);outgoingLight+=vec3(1.,.95,.88)*tw*.9;\n#include <output_fragment>')};
 const o=new T.Mesh(g,m);o.receiveShadow=true;sc.add(o)}
const snowM=mat('#fbfbff',{roughness:.85}),iceM=new T.MeshPhysicalMaterial({color:'#a9dcf2',roughness:.12,metalness:.05,clearcoat:1,clearcoatRoughness:.08});
const pond=mesh(new T.CircleGeometry(1.75,48),iceM,[0,.045,0],[1,1,1],[-Math.PI/2,0,0]);pond.castShadow=false;sc.add(pond);
{const lines=[];for(let i=0;i<9;i++){let a=rn()*6.3,r=rn()*.5,x=Math.cos(a)*r,z=Math.sin(a)*r;for(let k=0;k<4;k++){const b=a+(rn()-.5)*1.2,l=.25+rn()*.3,x2=x+Math.cos(b)*l,z2=z+Math.sin(b)*l;if(Math.hypot(x2,z2)>1.65)break;lines.push(x,.052,z,x2,.052,z2);x=x2;z=z2}}
 const g=new T.BufferGeometry();g.setAttribute('position',new T.Float32BufferAttribute(lines,3));sc.add(new T.LineSegments(g,new T.LineBasicMaterial({color:'#e9faff',transparent:true,opacity:.8})));
 for(let i=0;i<26;i++){const a=i/26*6.283,s=.2+rn()*.13;sc.add(mesh(G.ico,snowM,[Math.cos(a)*1.86,.03,Math.sin(a)*1.86],[s*1.4,s*.75,s*1.2],[0,a,0]))}}
// ---- trees
const dum=new T.Object3D();
function inst(g,m,list,sh=true){const o=new T.InstancedMesh(g,m,list.length);list.forEach((l,i)=>{dum.position.set(...l[0]);dum.scale.set(...l[1]);dum.rotation.set(...(l[2]||[0,0,0]));dum.updateMatrix();o.setMatrixAt(i,dum.matrix);if(l[3])o.setColorAt(i,new T.Color(l[3]))});o.castShadow=sh;o.receiveShadow=sh;o.frustumCulled=false;sc.add(o);return o}
{const pines=[],caps=[],tr=[];let n=0;while(n<95){const a=rn()*6.283,d=9.5+rn()*rn()*34,x=Math.cos(a)*d*1.05,z=Math.sin(a)*d;
  if(z>1&&Math.abs(x)<z+9)continue;if(z<0&&Math.abs(x)<11&&d<17.5&&!(Math.abs(x)>4.6&&Math.abs(x)<5.4))continue;if(Math.hypot(x+8.6,z+8.8)<4.2||Math.hypot(x-6.8,z+8.4)<3.2)continue;n++;
  const s=.8+rn()*1.05,y=hill(x,z)-.1,c=['#2f6b5a','#28604f','#3a7a62'][n%3];tr.push([[x,y+.3*s,z],[.16*s,.8*s,.16*s]]);
  for(let k=0;k<4;k++){const w=(1.15-k*.25)*s,h=1.15*s,yy=y+(.95+k*.66)*s,t=rn()*6;pines.push([[x,yy,z],[w,h,w],[0,t,0],c]);caps.push([[x,yy+.17*s,z],[w*.8,h*.76,w*.8],[0,t,0]])}}
 const cone=new T.ConeGeometry(1,1,9);inst(cone,mat('#ffffff',{roughness:.9,flatShading:true}),pines);inst(cone,mat('#fdfcff',{roughness:.9}),caps);inst(G.y,mat('#6d4a3a'),tr)}
// ---- glow sprites
const glowT=(()=>{const c=document.createElement('canvas');c.width=c.height=64;const x=c.getContext('2d'),g=x.createRadialGradient(32,32,0,32,32,32);g.addColorStop(0,'rgba(255,255,255,1)');g.addColorStop(.25,'rgba(255,255,255,.45)');g.addColorStop(1,'rgba(255,255,255,0)');x.fillStyle=g;x.fillRect(0,0,64,64);return new T.CanvasTexture(c)})();
const glow=(c,s,p,o=.8)=>{const q=new T.Sprite(new T.SpriteMaterial({map:glowT,color:c,transparent:true,opacity:o,blending:T.AdditiveBlending,depthWrite:false}));q.scale.set(s,s,1);q.position.set(...p);return q};
const lit=(c,i=1.6)=>mat(c,{emissive:c,emissiveIntensity:i,rimless:1});
// ---- cabin
{const c=new T.Group();c.position.set(-8.6,hill(-8.6,-8.8)-.1,-8.8);c.rotation.y=.62;const wood=mat('#a8653f'),dk=mat('#7b452b');
 for(let i=0;i<7;i++)c.add(mesh(G.cap,i%2?wood:dk,[0,.3+i*.36,1.7],[.38,2.1,.38],[0,0,Math.PI/2]),mesh(G.cap,i%2?dk:wood,[2.05,.3+i*.36,0],[.38,1.6,.38],[Math.PI/2,0,0]),mesh(G.cap,i%2?dk:wood,[-2.05,.3+i*.36,0],[.38,1.6,.38],[Math.PI/2,0,0]));
 c.add(mesh(G.b,wood,[0,1.3,0],[4,2.6,3.3]));
 const tri=new T.Shape();tri.moveTo(-2.2,0);tri.lineTo(2.2,0);tri.lineTo(0,1.7);c.add(mesh(new T.ExtrudeGeometry(tri,{depth:3.4,bevelEnabled:false}),dk,[0,2.6,-1.7]));
 for(const s of[-1,1]){c.add(mesh(G.b,dk,[s*1.3,3.45,0],[3.25,.14,4.5],[0,0,-s*.66]),mesh(new T.CapsuleGeometry(.5,1,6,14),snowM,[s*1.28,3.62,0],[3.1,.36,4.6],[0,0,-s*.66]))}
 c.add(mesh(G.b,mat('#8f8a99'),[1.2,4.3,-.6],[.6,1.7,.6]),mesh(G.b,snowM,[1.2,5.2,-.6],[.78,.18,.78]));
 c.add(mesh(G.b,mat('#c3303f'),[0,1.05,1.86],[.95,1.95,.16]),S(lit('#ffd36b'),[.32,1.05,1.98],.06));
 c.add(mesh(G.t,mat('#2f7a55'),[0,1.5,1.98],[.24,.24,.24]),S(mat('#e5344b'),[0,1.26,2.05],[.1,.08,.05]));
 for(const x of[-1.35,1.35]){c.add(mesh(G.b,snowM,[x,1.6,1.88],[.98,.98,.1]),mesh(G.b,lit('#ffc25a',1.9),[x,1.6,1.92],[.8,.8,.1]),mesh(G.b,snowM,[x,1.6,1.98],[.06,.8,.05]),mesh(G.b,snowM,[x,1.6,1.98],[.8,.06,.05]),mesh(G.cap,snowM,[x,1.14,2],[.18,.6,.25],[0,0,1.57]),glow('#ffb04a',3.4,[x,1.6,2.3],.5))}
 weld(c);sc.add(c)}
const smoke=[];for(let i=0;i<7;i++){const s=glow('#ffffff',1,[0,0,0],.3);s.material.blending=T.NormalBlending;smoke.push(s);sc.add(s)}
// ---- the big tree
const bulbs=[];const xt=new T.Group();{xt.position.set(6.8,hill(6.8,-8.4)-.1,-8.4);const g=mat('#1f6d50',{flatShading:true}),cone=new T.ConeGeometry(1,1,14);
 xt.add(mesh(G.y,mat('#6d4a3a'),[0,.4,0],[.35,1,.35]));for(let k=0;k<6;k++){const w=2.35-k*.37;xt.add(mesh(cone,g,[0,1.55+k*.92,0],[w,1.7,w],[0,k,0]),mesh(cone,snowM,[0,1.86+k*.92,0],[w*.66,1.12,w*.66],[0,k,0]))}
 const cs=['#ff4d5e','#ffd24a','#4db8ff','#ff8ad0','#7dffb0'];for(let k=0;k<6;k++)for(let i=0;i<13-k*1.8;i++){const w=2.32-k*.37,a=i/(13-k*1.8)*6.283+k,c=cs[(i+k)%5],y=.92+k*.92;const b=S(lit(c,1.5),[Math.cos(a)*w*.97,y,Math.sin(a)*w*.97],.11),gl=glow(c,.75,b.position.toArray(),.75);b.castShadow=false;xt.add(b,gl);bulbs.push([gl,rn()*6])}
 const st=new T.Shape();for(let i=0;i<10;i++){const a=i*Math.PI/5+Math.PI/2,r=i%2?.24:.55;st[i?'lineTo':'moveTo'](Math.cos(a)*r,Math.sin(a)*r)}
 xt.add(mesh(new T.ExtrudeGeometry(st,{depth:.14,bevelSize:.04,bevelThickness:.04}),lit('#ffd24a',1.3),[0,7.5,-.07]),glow('#ffcf5a',4,[0,7.5,.2],.7));
 [['#e5344b','#fff'],['#1d9bf0','#ffd24a'],['#22b573','#fff'],['#ffb400','#e5344b']].forEach(([a,b],i)=>{const g=gift(a,b);g.position.set(-1.8+i*1.15,.1,2+(i%2)*.5);g.rotation.y=i;g.scale.setScalar(.75+i%3*.2);xt.add(g)});weld(xt);sc.add(xt)}
function gift(a,b){const g=new T.Group(),m=mat(a,{roughness:.45}),r=mat(b,{roughness:.35});g.add(mesh(G.b,m,[0,.33,0],[.72,.62,.72]),mesh(G.b,m,[0,.68,0],[.8,.16,.8]),mesh(G.b,r,[0,.4,0],[.16,.8,.83]),mesh(G.b,r,[0,.4,0],[.83,.8,.16]));for(const s of[-1,1])g.add(mesh(G.t,r,[s*.17,.86,0],[.16,.11,.16],[0,0,s*.5]));g.add(S(r,[0,.82,0],.09));return g}
const gift2=(a,b)=>weld(gift(a,b));
// ---- string lights
{const pol=[[-6.4,-5.2],[-2.3,-7],[2.3,-7],[6.2,-4.6]],bl=[],cs=['#ffd98a','#ff6b78','#7fd0ff','#ffd98a','#8dffbb'],pts=[];
 pol.forEach(([x,z])=>{const y=hill(x,z);sc.add(mesh(G.y,mat('#7b452b'),[x,y+1.6,z],[.09,3.4,.09]),S(snowM,[x,y+3.35,z],[.17,.12,.17]))});
 for(let i=0;i<3;i++){const[a,b]=pol[i],[c,d]=pol[i+1];let l;for(let k=0;k<=14;k++){const t=k/14,x=lerp(a,c,t),z=lerp(b,d,t),y=lerp(hill(a,b),hill(c,d),t)+3.2-Math.sin(t*Math.PI)*.75;if(l)pts.push(...l,x,y,z);l=[x,y,z];if(k%2){const cc=cs[(k>>1)%5];sc.add(S(lit(cc,1.7),[x,y-.1,z],.085));const g=glow(cc,.8,[x,y-.1,z],.8);sc.add(g);bulbs.push([g,k+i])}}}
 const g=new T.BufferGeometry();g.setAttribute('position',new T.Float32BufferAttribute(pts,3));sc.add(new T.LineSegments(g,new T.LineBasicMaterial({color:'#4a3340'})))}
// ---- ice that bursts out of the ground around the dragon's lair
const icy=new T.Group();{const im=mat('#a5e2fb',{emissive:'#2a94d0',emissiveIntensity:.4,roughness:.1,flatShading:true});for(let i=0;i<30;i++){const s=i%2?1:-1,q=Math.floor(i/2)/14,x=s*(2.6+q*5.4+rn()*.6),z=-7.6-rn()*1.6+q*2.2,l=1.1+rn()*2.1*(1-q*.4),g=new T.ConeGeometry(.2+l*.13,l,5,1);g.translate(0,l/2-.15,0);const m=mesh(g,im,[x,hill(x,z),z],[1,1,1],[(rn()-.5)*.5,rn()*6,-s*rn()*.5]);icy.add(m)}icy.visible=false;sc.add(icy)}
// ---- falling snow
const flakeN=520,flP=new Float32Array(flakeN*3);for(let i=0;i<flakeN;i++)flP.set([rr(-14,14),rr(0,14),rr(-14,12)],i*3);
const flG=new T.BufferGeometry();flG.setAttribute('position',new T.BufferAttribute(flP,3));const flakes=new T.Points(flG,new T.PointsMaterial({map:glowT,color:'#fff',size:.17,transparent:true,opacity:.95,depthWrite:false}));flakes.frustumCulled=false;sc.add(flakes);
// ---- particles
const PN=420,pm=new T.InstancedMesh(G.ico,new T.MeshStandardMaterial({color:'#fff',roughness:.8}),PN),ps=Array.from({length:PN},()=>({l:0}));pm.frustumCulled=false;for(let i=0;i<PN;i++)pm.setColorAt(i,new T.Color('#fff'));sc.add(pm);let pi=0;
function burst(p,n,sp,sz,cols,up=1,grav=9){for(let i=0;i<n;i++){const q=ps[pi],a=Math.random()*6.283,u=Math.random();Object.assign(q,{x:p.x,y:p.y,z:p.z,vx:Math.cos(a)*sp*u,vz:Math.sin(a)*sp*u,vy:rr(.2,1.1)*sp*up,s:sz*rr(.5,1.3),l:rr(.5,1.1),t:0,g:grav,r:Math.random()*6,f:cols?1:0});pm.setColorAt(pi,new T.Color(cols?cols[i%cols.length]:'#ffffff'));pi=(pi+1)%PN}pm.instanceColor.needsUpdate=true}
const rings=[];for(let i=0;i<10;i++){const m=new T.Mesh(new T.RingGeometry(.82,1,40),new T.MeshBasicMaterial({color:'#fff',transparent:true,opacity:0,side:T.DoubleSide,depthWrite:false}));m.visible=false;sc.add(m);rings.push(m)}let ri=0;
function shock(p,s,c='#fff',flat){const m=rings[ri=(ri+1)%10];m.visible=true;m.position.copy(p);m.material.color.set(c);if(flat)m.rotation.set(-1.57,0,0);else m.quaternion.copy(cam.quaternion);tw(.45,t=>{m.scale.setScalar(.1+s*t);m.material.opacity=(1-t)*.9;if(t===1)m.visible=false},ez.out)}
const starG=(()=>{const f=(k,o)=>{const s=new T.Shape();for(let i=0;i<20;i++){const a=i*Math.PI/10,q=(i%2?.52:(i%4?.86:1.12))*k+o;s[i?'lineTo':'moveTo'](Math.cos(a)*q,Math.sin(a)*q)}return new T.ShapeGeometry(s)};return[f(1,.09),f(1,0),f(.6,0)]})(),stars=[];
for(let i=0;i<8;i++){const g=new T.Group();[['#1c2547',0],['#ffffff',.01],['#ffd24a',.02]].forEach(([c,z],k)=>{const m=new T.Mesh(starG[k],new T.MeshBasicMaterial({color:c,transparent:true,depthTest:false,depthWrite:false,fog:false,toneMapped:false}));m.position.z=z;m.renderOrder=20+k;g.add(m)});g.visible=false;sc.add(g);stars.push(g)}let sti=0;
function star(p,s,c='#ffd24a'){const g=stars[sti=(sti+1)%8],r0=Math.random()*3;g.visible=true;g.position.copy(p);g.children[2].material.color.set(c);tw(.26,t=>{g.quaternion.copy(cam.quaternion);g.rotateZ(r0+t*.5);g.scale.setScalar(s*(t<.35?ez.out(t/.35):1-(t-.35)/.65*.9));if(t===1)g.visible=false},ez.lin)}
let freeze=0,punch=0;const foc={p:new T.Vector3(),k:0};const stop=ms=>{if(!reduce)freeze=Math.max(freeze,ms/1000)};
function focus(p,k,d){if(reduce)return;foc.p.copy(p);const a=foc.k;tw(.22,t=>foc.k=lerp(a,k,t),ez.out).then(()=>wait(d)).then(()=>{const b=foc.k;return tw(.55,t=>foc.k=lerp(b,0,t))})}
// ---- characters. Each is built facing +z
const violM=new T.MeshBasicMaterial({color:'#d9a6ff',toneMapped:false});
const amberM=new T.MeshBasicMaterial({color:'#ffb21c',toneMapped:false});
const emberM=new T.MeshBasicMaterial({color:'#ff6a1e',toneMapped:false});
// Krampus' extras: a shaggy mane, a torn red cloak, a pale scruff on his chest and lower fangs
function krampusCloth(a,fur,dk){const lt=mat('#6b4a59'),md=mat('#574050'),rd=mat('#8c1226'),rk=mat('#5e0b1b'),sc2=mat('#7d5c66'),w=mat('#fff4dc'),R=(i,k)=>((i*37+k*17)%11)/11;
 for(let k=0;k<3;k++)for(let i=0,n=17-k*2;i<n;i++){const t=(i+k*.5)/n*6.283,r=.38+k*.07,l=.27+R(i,k)*.12;if(Math.sin(t)<-.55&&k)continue;a.t.add(mesh(G.k,[lt,fur,md][(i+k)%3],[Math.cos(t)*r,1.1-k*.075,Math.sin(t)*r*.92],[.085,l,.06],[Math.sin(t)*1.95,0,-Math.cos(t)*1.95]))}
 // cloak: one draped cloth with folds and a torn hem, outer face and lining
 const cloth=(o,flip,m)=>{const C=39,R2=9,p=[],ix=[];for(let c=0;c<=C;c++){const t=Math.PI*.93+c/C*Math.PI*1.14,tear=[0,.13,.03,.2,.06,.15][c%6]+.06*Math.sin(c*2.3),f=Math.sin(c*1.55);for(let r=0;r<=R2;r++){const v=r/R2,y=1.17-v*(1.03-tear)-Math.sin(v*1.6)*.02,q=(.36+.3*Math.min(1,v*2.6)**.6+v*.13)+f*.035*v+o;p.push(Math.cos(t)*q*1.02,y,Math.sin(t)*q*.95-.02)}}
  for(let c=0;c<C;c++)for(let r=0;r<R2;r++){const a0=c*(R2+1)+r,b=a0+R2+1;flip?ix.push(a0,b,a0+1,b,b+1,a0+1):ix.push(a0,a0+1,b,b,a0+1,b+1)}
  const g=new T.BufferGeometry();g.setAttribute('position',new T.Float32BufferAttribute(p,3));g.setIndex(ix);g.computeVertexNormals();a.t.add(mesh(g,m))};
 cloth(0,true,rd);cloth(-.022,false,rk);
 for(const s of[-1,1])a.t.add(mesh(G.t,mat('#ffc23a',{roughness:.25}),[s*.33,1.02,.33],[.08,.08,.06],[.2,s*.6,0]),S(rd,[s*.33,1.02,.32],[.055,.055,.03]));
 for(let r=0;r<3;r++)for(let i=-2+r*.5;i<=2-r*.5;i++)a.t.add(mesh(G.k,r%2?sc2:lt,[i*.095,.87-r*.11,.475-Math.abs(i)*.03],[.055,.19,.035],[Math.PI-.22,0,i*.12]));
 for(const s of[-1,1]){a.h.add(mesh(G.k,w,[s*.15,-.2,.5],[.028,.12,.028],[-.15,0,s*.12]));for(let i=0;i<3;i++)a.h.add(mesh(G.k,[fur,md,dk][i],[s*(.4-i*.03),-.12-i*.1,.14+i*.06],[.08,.26,.07],[0,0,s*(-2.05-i*.25)]))}}
// Santa: a long beard made of separate locks, a gold-trimmed coat with fur, a belt of sleigh bells and a glowing sack
const goldM=()=>mat('#ffc136',{roughness:.28,metalness:.25});
function lock(m,x,y,z,l,w,tilt,out,curl=0){const p=[],n=7,k=6,ix=[];for(let i=0;i<=n;i++){const v=i/n,r=w*(i?Math.sin(Math.min(1,v*1.25+.22)*Math.PI*.5)*(1-v**2.6)+.004:.12),cx=Math.sin(v*2.4)*curl+tilt*v*l,cy=-v*l,cz=out*Math.sin(v*1.7);for(let q=0;q<k;q++){const t=q/k*6.283;p.push(cx+Math.cos(t)*r,cy,cz+Math.sin(t)*r*.8)}}
 for(let i=0;i<n;i++)for(let q=0;q<k;q++){const A=i*k+q,B=i*k+(q+1)%k,C2=A+k,D=B+k;ix.push(A,B,C2,B,D,C2)}const g=new T.BufferGeometry();g.setAttribute('position',new T.Float32BufferAttribute(p,3));g.setIndex(ix);g.computeVertexNormals();return mesh(g,m,[x,y,z])}
function sackOf(k=1){const g=new T.Group(),m=mat('#8a4a1e',{roughness:.95}),d=mat('#6d3813',{roughness:.95}),rp=goldM();g.add(S(m,[0,.36,0],[.42,.42,.36]),S(m,[-.2,.26,.05],[.26,.27,.27]),S(m,[.2,.24,.02],[.27,.25,.28]),mesh(G.c,m,[0,.78,0],[.24,.34,.22]),mesh(G.t,rp,[0,.84,0],[.125,.125,.14],[1.57,0,0]),mesh(G.c,d,[0,.96,0],[.2,.26,.19],[Math.PI,0,0]),S(d,[.12,.4,.33],[.13,.12,.05],[0,.3,.2]));g.scale.setScalar(k);return g}
function santa(a){const F=(m,p,q,r)=>mesh(G.f,m,p,typeof q==='number'?[q,q,q]:q,r);const r=mat('#b8182f',{roughness:.62}),rd=mat('#8d0f23',{roughness:.62}),w=mat('#ffffff',{roughness:.95}),w2=mat('#e9eefb',{roughness:.95}),w3=mat('#d3dcf3',{roughness:.95}),au=goldM(),bk=mat('#241a26'),sk=mat('#ffcfa8'),nz=mat('#ff9d88'),ring=(rx,rz,tb,y,dst,z=0,m=au)=>dst.add(mesh(new T.TorusGeometry(1,tb,8,44),m,[0,y,z],[rx,rz,1.4*rx],[1.57,0,0])),fur=(n,rx,y,rz,sz,dst,m=w)=>{for(let i=0;i<n;i++){const t=i/n*6.283;dst.add(F(i%2?m:w2,[Math.sin(t)*rx,y+(i%3-1)*.012,Math.cos(t)*rz],sz*(i%2?1:.88)))}};
 // coat: flared skirt with fur hem, gold piping, a fur band down the front
 const sk2=(q,y,m)=>{const g=new T.CylinderGeometry(1,1.2,1,26,1,true);return mesh(g,m,[0,y,0],[q,.34,q*.92])};a.t.add(sk2(.535,.32,r));fur(30,.625,.17,.575,.082,a.t);ring(.61,.56,.035,.25,a.t);
 for(const q of[-1,1])a.t.add(mesh(G.b,au,[q*.1,.36,.555],[.03,.2,.03],[-.2,0,0]));for(const[t,k]of[[-.75,1],[.75,1],[-1.5,.8],[1.5,.8]])for(let i=0;i<3;i++)a.t.add(mesh(G.b,au,[Math.sin(t)*.6,.365,Math.cos(t)*.555],[.13*k,.02,.02],[0,t,i*1.047]));
 a.t.add(mesh(G.y,bk,[0,.49,0],[.565,.125,.52]),mesh(G.b,au,[0,.49,.525],[.25,.2,.05]),mesh(G.b,bk,[0,.49,.545],[.15,.105,.04]));for(const q of[0,.785,1.571,2.356])a.t.add(mesh(G.b,au,[0,.49,.572],[.13,.02,.02],[0,0,q]));
 // the sleigh-bell strap across his chest
 for(let i=0;i<7;i++){const q=i/6,x=-.42+q*.84,y=.98-q*.42,z=Math.sqrt(Math.max(.02,1-(x/.56)**2-((y-.6)/.6)**2))*.52+.02;a.t.add(F(au,[x,y,z],.062),F(bk,[x,y-.03,z+.05],[.03,.012,.016]))}
 // a short mantle over the shoulders, edged with gold and fur
 {const g=new T.CylinderGeometry(.36,.66,.3,30,4,true,.62,5.043),p=g.attributes.position;for(let i=0;i<p.count;i++){const v=.5-p.getY(i)/.3,k=1+Math.sin(v*3.14)*.13;p.setX(i,p.getX(i)*k);p.setZ(i,p.getZ(i)*k*.9)}g.computeVertexNormals();a.t.add(mesh(g,r,[0,.99,0]));for(let i=0;i<=28;i++){const t=.6+i/28*5.083;a.t.add(F(i%2?w:w2,[Math.sin(t)*.67,.825,Math.cos(t)*.6],.078))}{const g=new T.TorusGeometry(1,.028,8,50,5.083);g.rotateZ(2.17);a.t.add(mesh(g,au,[0,.885,0],[.665,.6,.9],[1.57,0,0]))}for(const q of[-1,1])for(let i=0;i<4;i++){const v=i/4;a.t.add(F(i%2?w:w2,[q*(.385-v*.17),.85+v*.24,.5-v*.17],.072))}fur(18,.38,1.1,.34,.11,a.t)}
 for(const[m,q]of[[a.L,-1],[a.R,1]]){m.add(mesh(G.cap,r,[0,-.16,0],[.3,.2,.3]),mesh(new T.TorusGeometry(.145,.02,8,24),au,[0,-.27,0],[1,1,1.3],[1.57,0,0]));for(let i=0;i<11;i++){const t=i/11*6.283;m.add(F(i%2?w:w2,[Math.sin(t)*.135,-.335,Math.cos(t)*.135],.062))}m.add(S(bk,[0,-.47,.01],[.155,.16,.155]));}
 // face: rosy, with big brows
 a.h.add(S(nz,[0,-.03,.49],[.1,.09,.085]));for(const q of[-1,1]){a.h.add(S(mat('#ff9f92'),[q*.29,-.05,.35],[.1,.075,.05]),mesh(G.cap,w,[q*.18,.205,.45],[.085,.16,.08],[0,0,1.57+q*.24]),S(w,[q*.285,.185,.4],[.075,.045,.045],[0,0,-q*.6]))}
 // moustache and beard, lock by lock
 for(const q of[-1,1]){for(let i=0;i<3;i++)a.h.add(mesh(G.cap,[w,w2,w][i],[q*(.1+i*.085),-.12-i*.012+(i===2?.035:0),.485-i*.045],[.115-i*.018,.14,.1-i*.012],[0,0,q*(1.2+i*.32)]));a.h.add(S(w,[q*.34,-.055,.375],[.05,.05,.045]))}
 for(let row=0;row<3;row++){const n=[11,9,7][row];for(let i=0;i<n;i++){const u=(i-(n-1)/2)/((n-1)/2),t=u*[1.5,1.15,.8][row],R3=.39+row*.055;a.h.add(lock([w,w2,w3][(i+row)%3===2?1+((i*7+row)%2):(i+row)%3?0:1],Math.sin(t)*(R3+.03),-.1-.075*(2-row)+Math.abs(u)*.1,Math.cos(t)*R3*.92+.02,([.4,.56,.68][row])*(1-Math.abs(u)*.42),[.125,.135,.14][row],-u*.3,.1+row*.05,(i%2?1:-1)*.03))}}
 a.h.add(lock(w2,0,-.12,.26,.66,.33,0,.12));
 // hat: a tall soft cone that folds over, a wide fur band and a gold star
 const hat=new T.Group();hat.position.set(0,.26,-.04);hat.rotation.x=-.12;const pt=[[0,0,0,.475],[0,.2,-.01,.42],[.01,.39,-.03,.335],[.05,.56,-.06,.25],[.14,.69,-.1,.18],[.27,.73,-.13,.125],[.38,.66,-.14,.085],[.44,.54,-.13,.055]],P=[],I2=[],K=20,N7=26,cv2=new T.CatmullRomCurve3(pt.map(p=>new T.Vector3(p[0],p[1],p[2]))),rq=new T.CatmullRomCurve3(pt.map((p,i)=>new T.Vector3(i,p[3],0))),pf=Array.from({length:N7+1},(_,i)=>{const v=cv2.getPoint(i/N7);return[v.x,v.y,v.z,rq.getPoint(i/N7).y]});pf.forEach(([x,y,z,q],i)=>{const b=pf[Math.min(i+1,N7)],c=pf[Math.max(i-1,0)],an=Math.atan2(b[0]-c[0],b[1]-c[1]);for(let j2=0;j2<K;j2++){const t=j2/K*6.283,ux=Math.cos(t)*q*(1+.02*Math.sin(t*4+i*.3));P.push(x+ux*Math.cos(an),y-ux*Math.sin(an),z+Math.sin(t)*q)}});for(let i=0;i<N7;i++)for(let q=0;q<K;q++){const A=i*K+q,B=i*K+(q+1)%K;I2.push(A,A+K,B,B,A+K,B+K)}
 const hg=new T.BufferGeometry();hg.setAttribute('position',new T.Float32BufferAttribute(P,3));hg.setIndex(I2);hg.computeVertexNormals();hat.add(mesh(hg,r),S(w,[.45,.46,-.13],.125),S(w2,[.5,.42,-.09],.08));fur(24,.45,.02,.43,.11,hat);ring(.445,.425,.032,.125,hat,-.01);
 const sh=new T.Shape();for(let i=0;i<10;i++){const t=i*Math.PI/5,q=i%2?.055:.13;i?sh.lineTo(Math.sin(t)*q,Math.cos(t)*q):sh.moveTo(0,q)}const sg=new T.ExtrudeGeometry(sh,{depth:.05,bevelEnabled:false});hat.add(mesh(sg,au,[0,.05,.52]));a.h.add(hat);
 // the sack rides on his back, light spilling out of it
 const bg=sackOf(.98);bg.position.set(-.12,.36,-.62);bg.rotation.set(-.12,0,.16);a.t.add(bg);a.sack=bg;const gl=glow('#ffc23a',1,[-.2,1.34,-.66],.6);a.t.add(gl);a.sgl=gl;a.t.add(mesh(G.cap,bk,[-.3,.98,-.28],[.07,.42,.05],[1.1,0,.3]));
 for(const[x,y,z,c]of[[-.05,1.33,-.6,'#22b573'],[-.33,1.36,-.62,'#3aa0ff']])a.t.add(mesh(G.b,mat(c),[x,y,z],[.17,.17,.17],[.3,.5,.2]),mesh(G.b,au,[x,y,z],[.176,.05,.176],[.3,.5,.2]));
 foot(a,'#241a26',1.25);for(const q of[-1,1]){for(let i=0;i<7;i++){const t=i/7*6.283;a.f.add(F(i%2?w:w2,[q*.24+Math.sin(t)*.13,.21,.05+Math.cos(t)*.13],.06))}}}
const DCB='#1c3a6e',CH=[
{n:'Pip',d:'Penguin',b:'#2c3f63',w:'#ffffff',f(a){const o=mat('#ffa31a');a.t.add(S(mat('#fff'),[0,.6,.13],[.43,.52,.42]));a.h.add(S(mat('#fff'),[-.17,-.04,.14],[.24,.3,.34]),S(mat('#fff'),[.17,-.04,.14],[.24,.3,.34]),mesh(G.c,o,[0,-.08,.54],[.13,.26,.09],[1.57,0,0]));foot(a,'#ffa31a',1.2);a.h.add(S(mat('#2c3f63'),[0,.5,-.02],[.06,.14,.06],[-.4,0,0]))}},
{n:'Frosty',d:'Snowman',b:'#f8f9ff',f(a){const k=mat('#2b2838'),st=mat('#7b4a30');for(let i=0;i<3;i++)a.t.add(S(k,[0,.42+i*.2,.53-Math.abs(i-1)*.03],.05));a.h.add(mesh(G.c,mat('#ff8a2b'),[0,-.05,.62],[.08,.4,.08],[1.57,0,0]),mesh(G.y,k,[0,.4,0],[.5,.06,.5]),mesh(G.y,k,[0,.65,0],[.33,.5,.33]),mesh(G.y,mat('#e5344b'),[0,.48,0],[.345,.12,.345]));for(let i=-2;i<=2;i++)a.h.add(S(k,[i*.08,-.24+Math.abs(i)*.025,.41-Math.abs(i)*.015],.028));foot(a,'#e8ebfa',1)}},
{n:'Rudy',d:'Reindeer',b:'#a9693f',f(a){const c=mat('#d9a878'),an=mat('#6b4230');a.t.add(S(c,[0,.58,.16],[.36,.43,.38]));a.h.add(S(c,[0,-.13,.34],[.27,.21,.22]),S(lit('#ff2f3f',.7),[0,-.02,.56],.11));for(const s of[-1,1]){a.h.add(S(mat('#a9693f'),[s*.5,.12,-.02],[.2,.1,.07],[0,0,s*.35]),mesh(G.cap,an,[s*.26,.62,-.04],[.09,.26,.09],[0,0,-s*.42]),mesh(G.cap,an,[s*.41,.76,-.04],[.08,.16,.08],[0,0,-s*1.15]),mesh(G.cap,an,[s*.3,.86,-.04],[.08,.15,.08],[0,0,s*.15]))}foot(a,'#5a3728',1)}},
{n:'Jingle',d:'Elf',b:'#2a9d5c',hd:'#ffd2ae',f(a){const g=mat('#2a9d5c'),r=mat('#e5344b'),y=lit('#ffd24a',.4);a.t.add(mesh(G.y,mat('#3b2a35'),[0,.5,0],[.545,.12,.5]),mesh(G.b,y,[0,.5,.5],[.18,.16,.06]));a.h.add(mesh(G.t,r,[0,.2,-.02],[.42,.4,.42],[1.57,0,0]),mesh(G.c,g,[0,.58,-.03],[.45,.78,.45]),mesh(G.c,g,[.2,.96,-.04],[.15,.5,.15],[0,0,-1]),S(y,[.42,1.06,-.04],.1));for(const s of[-1,1])a.h.add(mesh(G.c,mat('#ffd2ae'),[s*.54,.02,0],[.13,.36,.08],[0,0,-s*1.35]),S(mat('#ff9d92'),[s*.27,-.1,.36],[.08,.05,.03]));a.h.add(S(mat('#ffb890'),[0,-.06,.48],.06));foot(a,'#e5344b',1.15)}},
{n:'Nick',d:'Santa',b:'#b8182f',hd:'#ffcfa8',f(a){santa(a)}},
{n:'Bjorn',d:'Polar bear',b:'#f3f1ee',f(a){const w=mat('#f3f1ee'),bl=mat('#2b7de0');a.h.add(S(mat('#fff'),[0,-.13,.36],[.22,.17,.2]),S(mat('#2b2838'),[0,-.05,.54],[.09,.065,.05]));for(const s of[-1,1])a.h.add(S(w,[s*.38,.35,-.02],.15),S(mat('#e8b9b4'),[s*.38,.35,.07],.085));a.h.add(S(bl,[0,.24,-.04],[.45,.34,.45]),mesh(G.t,mat('#fff'),[0,.23,-.03],[.4,.38,.36],[1.5,0,0]),S(mat('#fff'),[0,.62,-.04],.14));foot(a,'#e4e0da',1.15)}},
{n:'Ginger',d:'Gingerbread',b:'#b86f3a',f(a){const w=mat('#fff6e8',{roughness:.5});a.t.add(S(mat('#e5344b',{roughness:.35}),[0,.76,.47],.07),S(mat('#22b573',{roughness:.35}),[0,.56,.52],.07),S(mat('#1d9bf0',{roughness:.35}),[0,.36,.49],.07));a.h.add(mesh(new T.TorusGeometry(.2,.03,8,20,2.6),w,[0,-.06,.42],[1,1,1],[.15,0,3.42]),mesh(new T.TorusGeometry(.455,.035,8,40),w,[0,.02,.08],[1,1,1]));for(const s of[-1,1])a.h.add(S(mat('#ff9d92'),[s*.28,-.07,.37],[.08,.05,.03]));for(const m of[a.L,a.R])m.add(mesh(G.t,w,[0,-.36,0],[.115,.115,.09],[1.57,0,0]));a.h.add(mesh(G.t,mat('#e5344b'),[.17,.46,.08],[.09,.12,.09],[0,0,.6]),mesh(G.t,mat('#e5344b'),[-.05,.5,.08],[.09,.12,.09],[0,0,-.6]),S(mat('#e5344b'),[.06,.48,.1],.06));foot(a,'#a55f2f',1)}},
{n:'Yuki',d:'Yeti',b:'#58bfd0',f(a){const c=mat('#58bfd0'),fc=mat('#d5f1f2'),hn=mat('#fff1d6');a.h.add(S(fc,[0,-.03,.17],[.37,.34,.34]));a.t.add(S(fc,[0,.6,.17],[.33,.38,.37]));for(const s of[-1,1]){a.h.add(mesh(G.c,hn,[s*.34,.46,0],[.1,.34,.1],[0,0,-s*.5]),mesh(G.c,mat('#fff'),[s*.11,-.16,.5],[.035,.11,.035]));for(let i=0;i<3;i++)a.t.add(mesh(G.c,c,[s*(.5-i*.02),.4+i*.22,-.02],[.13,.28,.2],[0,0,-s*2.2]))}for(let i=-1;i<2;i++)a.h.add(mesh(G.c,c,[i*.13,.48,.05],[.11,.3,.12],[.2,0,-i*.45]));foot(a,'#3d9fb2',1.35)}},
{n:'Krampus',d:'Krampus',b:'#4a3340',hd:'#55394a',f(a){const fur=mat('#4a3340'),dk=mat('#32222e'),hn=mat('#d9c3a0'),hd=mat('#a98a66'),fc=mat('#8f5a5c'),w=mat('#fff4dc'),mt=mat('#9aa3b8',{roughness:.35});
 a.h.add(S(fc,[0,-.06,.16],[.36,.33,.33]),S(fc,[0,-.16,.4],[.21,.15,.17]),S(dk,[0,-.08,.56],[.08,.055,.05]));
 for(const s of[-1,1]){let x=s*.27,y=.36,z=.02,an=s*.75;for(let i=0;i<9;i++){const q=.135-i*.0125;a.h.add(mesh(G.cap,i%2?hd:hn,[x,y,z],[q*2,.15,q*2],[0,0,-an]));x+=Math.sin(an)*.105;y+=Math.cos(an)*.105;z-=.012;an+=s*(i<4?.12:.42)}
  a.eyes.add(S(legO,[s*.18,.065,.425],[.115,.085,.05],[0,s*.2,s*.42]),S(emberM,[s*.18,.06,.45],[.09,.047,.04],[0,s*.2,s*.42]),mesh(G.cap,legO,[s*.176,.06,.487],[.016,.05,.014],[0,0,s*.2],false),glow('#ff4a12',.4,[s*.18,.06,.5],.55));a.h.add(mesh(G.cap,dk,[s*.19,.165,.45],[.11,.2,.12],[0,0,1.57+s*.5]),mesh(G.c,dk,[s*.33,.25,.4],[.055,.17,.05],[.3,0,-s*.95]),mesh(G.c,w,[s*.1,-.31,.47],[.035,.13,.035],[Math.PI,0,0]),mesh(G.c,fur,[s*.5,.12,-.02],[.09,.34,.08],[0,0,-s*1.35]));
  for(let i=0;i<4;i++)a.t.add(mesh(G.c,i%2?dk:fur,[s*(.5-i*.015),.32+i*.19,-.04],[.15,.32,.2],[0,0,-s*2.15]));
  for(let i=-1;i<2;i++)(s<0?a.L:a.R).add(mesh(G.c,w,[i*.075,-.6,.07],[.035,.14,.035],[Math.PI-.3,0,0]))}
 a.h.add(mesh(G.cap,mat('#e0485a'),[.05,-.33,.5],[.09,.2,.05],[.5,0,.15]));for(let i=-2;i<=2;i++)a.t.add(mesh(G.c,dk,[i*.13,.93-Math.abs(i)*.02,.4],[.1,.24,.08],[Math.PI-.2,0,0]));
 for(let i=0;i<20;i++){const t=i/20*Math.PI*2;const L=mesh(G.l,mt,[Math.cos(t)*.57,.5+Math.sin(t)*.1,Math.sin(t)*.53],[.115,.075,.09],[i%2?1.57:0,1.571-t,0]);L.rotation.order='YXZ';L.rotation.set(i%2?1.45:.1,1.571-t,0);a.t.add(L)}
 krampusCloth(a,fur,dk)
 for(const x of[-.2,.12])a.t.add(S(mat('#ffc23a',{roughness:.3}),[x,.34,.55],.09));
 a.t.add(mesh(G.y,mat('#7a5230'),[0,.78,-.56],[.36,.7,.3]),mesh(G.t,mat('#5c3a22'),[0,1.13,-.56],[.36,.3,.3],[1.57,0,0]),S(mat('#e5344b'),[-.12,1.18,-.56],.14),S(mat('#ffd24a'),[.13,1.2,-.52],.12));foot(a,'#241922',1.35);
 for(let i=0;i<9;i++){const q=i/8;a.h.add(mesh(G.c,i%2?dk:fur,[Math.sin(i*2.1)*.16*(1-q*.4),.44-q*.62,-.2-Math.sin(q*2.4)*.27],[.12,.32,.12],[-.7-q*1.5,0,Math.sin(i*2.1)*.5]))}
 for(let i=-1;i<2;i++)a.h.add(mesh(G.c,dk,[i*.09,-.42,.33],[.06,.3-Math.abs(i)*.09,.05],[Math.PI-.25,0,-i*.3]));
 a.h.add(mesh(G.t,mat('#ffc23a',{roughness:.25}),[0,-.15,.6],[.055,.055,.045]),mesh(G.cap,mat('#c98a86'),[-.2,.0,.455],[.025,.2,.02],[0,0,.55]));
 for(const s of[-1,1]){const m=s<0?a.L:a.R;m.add(mesh(G.t,mt,[0,-.32,0],[.145,.145,.17],[1.57,0,0]));for(let i=0;i<3;i++)m.add(mesh(G.t,mt,[s*.15,-.36-i*.1,0],[.04,.055,.04],[0,i%2?1.57:0,0]));for(const h of[.13,.3])a.h.add(mesh(G.t,mat('#ffc23a',{roughness:.25}),[s*(.3+h*.72),.36+h*.62,.01],[.13-h*.1,.13-h*.1,.12],[1.35,0,-s*(.75+h)]))}
 {let x=0,y=.34,z=-.55;for(let i=0;i<9;i++){a.t.add(S(i>7?dk:fur,[x,y,z],.085-i*.005));x+=.075+i*.004;y+=i<4?-.03:.075;z-=.055}a.t.add(mesh(G.c,dk,[x,y+.05,z],[.11,.26,.07],[0,0,-.5]))}
 for(let i=0;i<4;i++)a.t.add(mesh(G.y,mat('#c9a25e'),[-.1+i*.07,1.32,-.62+(i%2)*.06],[.014,.75,.014],[.1,0,(i-1.5)*.13]));a.t.add(mesh(G.y,mat('#e5344b'),[0,1.2,-.6],[.1,.07,.07]))}},
{n:'Mochi',d:'Snow bunny',b:'#f6bfd3',f(a){const fur=mat('#f6bfd3'),w=mat('#fff'),pk=mat('#ff8fb0'),mint=mat('#4fd1b5');a.t.add(S(w,[0,.57,.15],[.4,.46,.4]),S(w,[0,.42,-.53],.19));
 for(const s of[-1,1]){a.h.add(S(w,[s*.13,-.15,.37],[.17,.13,.14]),S(mat('#ff9dba'),[s*.31,-.08,.35],[.08,.05,.03]),S(mint,[s*.5,.03,0],[.1,.2,.2]),S(w,[s*.44,.03,0],[.1,.23,.23]));for(let i=-1;i<2;i+=2)a.h.add(mesh(G.cap,mat('#c98aa2'),[s*.4,-.14+i*.035,.41],[.014,.13,.014],[0,s*-.5,1.57+s*i*.16]))}
 a.h.add(S(pk,[0,-.06,.5],[.065,.05,.045]),mesh(G.b,w,[-.036,-.27,.45],[.062,.11,.035]),mesh(G.b,w,[.036,-.27,.45],[.062,.11,.035]),mesh(new T.TorusGeometry(.5,.045,8,24,Math.PI),mint,[0,.03,0]));
 a.h.add(S(fur,[-.2,.72,-.03],[.125,.4,.085],[0,0,.13]),S(pk,[-.195,.71,.035],[.07,.3,.045],[0,0,.13]),S(fur,[.2,.6,-.03],[.125,.27,.085],[0,0,-.16]),S(pk,[.195,.6,.035],[.07,.19,.045],[0,0,-.16]),S(fur,[.35,.8,.06],[.11,.24,.085],[.35,0,-1.05]),S(pk,[.36,.8,.125],[.06,.16,.04],[.35,0,-1.05]));
 for(const x of[-.09,.05])a.h.add(S(w,[x,.46,.12],[.09,.1,.08]));foot(a,'#fff',1.3)}},
{n:'Frostfang',d:'Ice dragon',b:DCB,f(){}},
{n:'Hoot',d:'Snow owl',b:'#f1f0f4',f(a){const w=mat('#ffffff'),g=mat('#aeb3c8'),d=mat('#666b88'),k=mat('#30334a'),bk=mat('#2b2838',{roughness:.35});
 // barred chest, like a great horned owl's, wrapped round the body
 for(let r=0;r<5;r++)for(let i=-3+(r%2)*.5;i<=3-(r%2)*.5;i++){const x=i*.15,y=.84-r*.125,q=1-(x/.56)**2-((y-.6)/.59)**2;if(q<.12)continue;a.t.add(S(r%2?g:d,[x,y,.5*Math.sqrt(q)+.002],[.066,.03,.016],[(y-.6)*-.9,x*1.7,0]))}
 // overlapping back feathers and a fanned tail
 for(let r=0;r<4;r++)for(let i=-3+(r%2)*.5;i<=3-(r%2)*.5;i++){const x=i*.155,y=.9-r*.15,q=1-(x/.56)**2-((y-.6)/.59)**2;if(q<.1)continue;a.t.add(S([g,d][(r+Math.round(i+4))%2],[x,y,-.5*Math.sqrt(q)-.004],[.09,.105,.03],[.12-(.6-y)*.7,-x*1.6,0]))}
 for(let i=-2;i<=2;i++)a.t.add(S(i%2?d:g,[i*.1,.2,-.52-(2-Math.abs(i))*.03],[.075,.26,.035],[.75,0,-i*.2]));
 // head: two pale face discs with dark rims, a V of a brow, feather horns
 for(const s of[-1,1]){a.h.add(S(d,[s*.205,.03,.265],[.265,.285,.18],[0,s*.42,0]),S(w,[s*.195,.03,.3],[.225,.245,.17],[0,s*.38,0]),S(g,[s*.19,.045,.335],[.185,.195,.15],[0,s*.36,0]));
  a.h.add(mesh(G.cap,w,[s*.175,.245,.42],[.115,.2,.1],[-.12,0,-s*1.08]),mesh(G.cap,k,[s*.195,.305,.385],[.1,.23,.1],[-.12,0,-s*.98]));
  for(const[x,y,z,l,wd,rz,m]of[[.315,.5,.0,.72,.19,.42,d],[.29,.47,.075,.54,.125,.4,w],[.36,.44,-.03,.52,.17,.6,k],[.25,.45,.0,.4,.14,.2,g]])a.h.add(mesh(G.c,m,[s*(x+Math.sin(rz)*.04),y+.06,z],[wd,l,wd*.6],[-.06,0,-s*rz]));
  for(const[x,y]of[[.1,-.27],[.2,-.3],[.3,-.24]])a.h.add(mesh(G.k,w,[s*x,y,.36-x*.3],[.075,.2,.05],[Math.PI-.35,0,s*.25]))}
 a.h.add(mesh(G.k,w,[0,-.3,.4],[.09,.2,.06],[Math.PI-.3,0,0]),S(bk,[0,.01,.475],[.062,.075,.07]),mesh(G.c,bk,[0,-.09,.52],[.062,.2,.07],[Math.PI-.25,0,0]));
 for(let r=0;r<3;r++)for(let i=-2+(r%2)*.5;i<=2-(r%2)*.5;i++){const x=i*.15,y=.22-r*.15,q=1-(x/.5)**2-(y/.47)**2;if(q>.1)a.h.add(S((r+Math.round(i+4))%2?g:d,[x,y,-.46*Math.sqrt(q)-.002],[.075,.08,.026],[y*1.2,-x*1.8,0]))}
 // wings are the arms: a shoulder of feathers and long barred tips
 for(const[m,s]of[[a.L,-1],[a.R,1]]){m.add(S(g,[s*.07,-.16,-.03],[.105,.27,.23]),S(d,[s*.105,-.08,-.03],[.085,.16,.18]));for(let i=0;i<4;i++)m.add(S(i%2?d:w,[s*.1,-.36-(i===1||i===2?.04:0),.1-i*.085],[.035,.17,.058],[.2*(i-1),0,0]))}
 foot(a,'#f7f6fa',1.25);for(const s of[-1,1])for(let i=-1;i<2;i++)a.f.add(mesh(G.c,k,[s*.24+i*.085,.07,.41],[.034,.13,.034],[1.95,0,0]));
 // big amber eyes under the brow
 for(const s of[-1,1])a.eyes.add(S(legO,[s*.19,.055,.455],[.136,.142,.055],[0,s*.32,0]),S(amberM,[s*.192,.055,.474],[.112,.118,.052],[0,s*.32,0]),S(legO,[s*.182,.052,.515],[.058,.064,.024],[0,s*.3,0]),S(white,[s*.182+.03,.092,.532],[.022,.024,.014]));
 a.glo=new T.Group();for(const s of[-1,1])a.glo.add(glow('#ffb01e',.62,[s*.2,.06,.62],.9));a.glo.visible=false;a.h.add(a.glo)}}];
// slot 11 is above. The Wandering Shogun: lacquered plates laced in purple, a straw hat heavy with snow, an ice mask and a torn cape
CH.push({n:'Shogun',d:'Wandering Shogun',b:'#2a2b55',hd:'#232145',f(a){const pl=mat('#3d3a86',{roughness:.38}),pd=mat('#2b2866',{roughness:.38}),lc=mat('#b46bff'),st=mat('#d6b274'),sd=mat('#a47b43'),ice=mat('#e4e0ff',{roughness:.25}),id=mat('#a99be8',{roughness:.3}),bk=mat('#17152e'),rope=mat('#efe6ff'),vio=lit('#b45cff',1.5),sil=mat('#cfd3ea',{roughness:.25,metalness:.2});
 // chest: four curved plates, laced together, with a crest
 for(let r=0;r<4;r++)a.t.add(mesh(G.y,r%2?pd:pl,[0,.4+r*.135,.015],[[.565,.585,.575,.52][r],.128,[.52,.54,.535,.48][r]]));
 for(let r=0;r<3;r++)for(let i=-3;i<=3;i++){const t=i*.36;a.t.add(mesh(G.cap,lc,[Math.sin(t)*.59,.468+r*.135,.015+Math.cos(t)*.545],[.034,.045,.03],[0,t,0]))}
 a.t.add(mesh(G.y,sil,[0,.68,.555],[.1,.03,.1],[1.57,0,0]),mesh(G.k,vio,[0,.69,.59],[.045,.11,.03],[0,0,0]),mesh(G.k,vio,[0,.665,.59],[.045,.11,.03],[Math.PI,0,0]));
 // skirt plates and a rope belt
 for(let i=0;i<9;i++){const t=i/9*6.283;for(let k=0;k<2;k++)a.t.add(mesh(G.b,k?pd:pl,[Math.sin(t)*(.555+k*.045),.27-k*.115,Math.cos(t)*(.51+k*.045)],[.4,.15,.05],[.24,t,0]))}
 for(let i=0;i<9;i++){const t=i/9*6.283;a.t.add(mesh(G.b,lc,[Math.sin(t)*.615,.215,Math.cos(t)*.57],[.34,.026,.05],[.24,t,0]))}
 for(const y of[.345,.385])a.t.add(mesh(new T.TorusGeometry(1,.052,8,40),rope,[0,y,.01],[.6,.56,.75],[1.57,0,0]));a.t.add(S(rope,[0,.36,.585],[.085,.07,.05]));for(const s of[-1,1])a.t.add(mesh(G.cap,rope,[s*.05,.24,.6],[.05,.13,.05],[-.1,0,s*.22]));
 // layered shoulder guards ride on the arms
 for(const[m,s]of[[a.L,-1],[a.R,1]]){for(let k=0;k<3;k++){m.add(mesh(G.b,k%2?pd:pl,[s*(.1+k*.045),.045-k*.105,0],[.09,.125,.44-k*.03],[0,0,s*.32]),mesh(G.b,lc,[s*(.135+k*.045),.0-k*.105,0],[.05,.025,.42-k*.03],[0,0,s*.32]))}m.add(mesh(G.y,pd,[0,-.29,0],[.145,.15,.145]),mesh(G.t,lc,[0,-.25,0],[.145,.145,.09],[1.57,0,0]))}
 // the mask: pale ice with a fierce mouth, whiskers and glowing cracks
 a.h.add(S(bk,[0,.05,.1],[.465,.4,.42]),S(ice,[0,-.13,.17],[.37,.275,.345]),mesh(G.c,ice,[0,-.045,.51],[.075,.17,.09],[.55,0,0]),S(id,[-.17,-.14,.43],[.095,.07,.05]),S(id,[.17,-.14,.43],[.095,.07,.05]));
 a.h.add(mesh(G.cap,bk,[0,-.225,.475],[.1,.17,.06],[0,0,1.57]));for(let i=-2;i<=2;i++)a.h.add(mesh(G.k,ice,[i*.062,-.2+(i%2?-.045:0),.505],[.026,.06,.02],[i%2?0:Math.PI,0,0]));
 for(const s of[-1,1]){a.h.add(mesh(G.cap,mat('#ffffff'),[s*.13,-.135,.515],[.045,.13,.04],[0,0,s*1.15]),mesh(G.k,mat('#ffffff'),[s*.235,-.18,.475],[.03,.13,.03],[0,0,s*2.2]),mesh(G.cap,pl,[s*.17,.165,.435],[.095,.18,.09],[-.15,0,1.57+s*.42]));
  a.h.add(mesh(G.t,rope,[s*.33,-.18,.2],[.02,.2,.06],[0,s*.9,s*.35]))}
 for(const[x,y,l,r]of[[-.2,-.03,.09,.5],[-.235,-.085,.07,-.7],[.22,-.2,.085,.9],[.255,-.135,.06,-.3]])a.h.add(mesh(G.cap,vio,[x,y,.445-Math.abs(x)*.2],[.018,l*.6,.018],[0,x*.8,r],false));
 a.h.add(mesh(G.k,rope,[0,-.4,.36],[.1,.28,.06],[Math.PI-.15,0,0]));
 for(const s of[-1,1])a.eyes.add(S(legO,[s*.165,.05,.452],[.115,.072,.04],[0,s*.2,s*.3]),S(violM,[s*.165,.047,.474],[.085,.04,.034],[0,s*.2,s*.3]),S(white,[s*.15,.052,.503],[.024,.02,.01]),glow('#b45cff',.34,[s*.17,.05,.52],.55));
 // the hat sits back on his head, so his eyes show from above
 const hat=new T.Group();hat.position.set(0,.33,-.1);hat.rotation.x=-.3;const cn=(r,h,y,m)=>{const g=new T.ConeGeometry(r,h,30,1);return mesh(g,m,[0,y,0])};hat.add(cn(.75,.42,.12,st),mesh(G.y,bk,[0,-.095,0],[.72,.02,.72]));
 for(let i=0;i<4;i++){const q=i/4;hat.add(mesh(new T.TorusGeometry(.725-q*.65*.88,.018,6,34),sd,[0,-.075+q*.37,0],[1,1,1],[1.57,0,0]))}for(let i=0;i<14;i++){const t=i/14*6.283;hat.add(mesh(G.b,sd,[Math.cos(t)*.38,.13,Math.sin(t)*.38],[.7,.012,.014],[0,-t,-.51]))}
 hat.add(cn(.43,.25,.28,snowM));for(const[x,z,s,y]of[[.3,.22,.13,.16],[-.33,.12,.15,.15],[.05,.4,.12,.14],[-.1,-.36,.17,.15],[.34,-.18,.14,.14],[-.25,.33,.1,.12],[0,0,.13,.35]])hat.add(S(snowM,[x,y,z],[s,s*.55,s]));a.h.add(hat);
 // torn cape with a pale lining
 const cloth=(o,flip,m)=>{const C=35,R2=9,p=[],ix=[];for(let c=0;c<=C;c++){const t=Math.PI*1.0+c/C*Math.PI,tear=[0,.15,.04,.22,.07,.12][c%6]+.05*Math.sin(c*2.7),f=Math.sin(c*1.4);for(let r=0;r<=R2;r++){const v=r/R2,y=1.12-v*(1.02-tear),q=.4+.26*Math.min(1,v*2.6)**.6+v*.16+f*.035*v+o;p.push(Math.cos(t)*q,y,Math.sin(t)*q*.95-.03)}}
  for(let c=0;c<C;c++)for(let r=0;r<R2;r++){const a0=c*(R2+1)+r,b=a0+R2+1;flip?ix.push(a0,b,a0+1,b,b+1,a0+1):ix.push(a0,a0+1,b,b,a0+1,b+1)}const g=new T.BufferGeometry();g.setAttribute('position',new T.Float32BufferAttribute(p,3));g.setIndex(ix);g.computeVertexNormals();a.t.add(mesh(g,m))};cloth(0,true,mat('#6a2fc0'));cloth(-.022,false,mat('#3c1a78'));
 // empty scabbard on his hip, the katana in his hand
 a.t.add(mesh(G.cap,bk,[-.6,.34,-.16],[.1,.5,.075],[1.1,0,.12]),mesh(G.t,lc,[-.6,.42,.02],[.06,.06,.05],[.3,0,0]),mesh(G.t,lc,[-.6,.3,-.24],[.06,.06,.05],[.3,0,0]));
 a.kat=katana();a.kat.position.set(0,-.47,.05);a.kat.rotation.x=-.62;a.R.add(a.kat);foot(a,'#efe6ff',1.15);for(const s of[-1,1])a.f.add(mesh(G.b,sd,[s*.24,.035,.1],[.36,.05,.5]),mesh(G.t,lc,[s*.24,.13,.2],[.12,.06,.05],[.5,0,0]))}});
// Sammy the leopard seal: a sleek spotted body, a long flat snout, a grin with too many teeth, and a jaw that opens
CH.push({n:'Sammy',d:'Leopard seal',b:'#5f6b80',hd:'#5f6b80',f(a){const g=mat('#5f6b80',{roughness:.42}),dk=mat('#39435a',{roughness:.42}),bl=mat('#dfe5ee',{roughness:.5}),sp=mat('#2a3246',{roughness:.5}),gum=mat('#a8344a',{roughness:.5}),mouth=mat('#4a1022'),w=mat('#fffdf2',{roughness:.3}),nz=mat('#171b27',{roughness:.3}),F=(m,p,q,r)=>mesh(G.f,m,p,typeof q==='number'?[q,q,q]:q,r);
 // body: pale belly, spots down the flanks and back
 a.t.add(S(bl,[0,.55,.14],[.43,.5,.405]),S(dk,[0,.72,-.16],[.44,.5,.38]));
 const spot=(host,x,y,rx,ry,rz,cy,q,sg=1,m=sp)=>{const k=1-(x/rx)**2-((y-cy)/ry)**2;if(k<.04)return;const z=sg*rz*Math.sqrt(k)*.985;host.add(F(m,[x,y,z],[q,q*.8,.016],[-(y-cy)*1.1*sg,Math.atan2(x/rx/rx,z/rz/rz),0]))};
 for(const[x,y,q]of[[-.4,.78,.05],[-.46,.6,.06],[-.42,.42,.045],[.41,.76,.055],[.47,.55,.05],[.41,.38,.055],[-.34,.92,.04],[.33,.93,.045]])spot(a.t,x,y,.56,.59,.51,.6,q);
 for(const[x,y,q]of[[-.2,.68,.035],[.22,.62,.03],[-.12,.42,.032],[.14,.36,.035],[-.27,.5,.03],[.05,.75,.026],[.27,.45,.028]])spot(a.t,x,y,.435,.505,.415,.55,q,1,mat('#7d879b',{roughness:.5}));
 for(const[x,y,q]of[[-.25,.88,.07],[.2,.8,.08],[-.05,.62,.07],[-.33,.62,.06],[.34,.58,.065],[.1,.4,.07],[-.2,.38,.06],[.02,.96,.05]])spot(a.t,x,y,.56,.6,.56,.62,q,-1);
 // tail: two flukes swept back
 a.t.add(S(dk,[0,.2,-.5],[.2,.15,.28],[-.35,0,0]));for(const q of[-1,1])a.t.add(S(dk,[q*.17,.12,-.82],[.13,.045,.27],[-.1,q*.5,q*.12]));
 // flippers instead of mittens: long, with dark claws
 for(const[m,q]of[[a.L,-1],[a.R,1]]){m.add(S(g,[q*.03,-.2,0],[.13,.27,.15],[0,0,q*.12]),S(dk,[q*.07,-.5,.02],[.15,.27,.075],[0,q*.25,q*.16]));for(let i=-1;i<=1;i++)m.add(mesh(G.k,nz,[q*.1+i*.075,-.72+Math.abs(i)*.03,.045],[.02,.075,.02],[Math.PI,0,i*-.2]))}
 // head: low and long, the snout pushed forward, heavy brow ridges
 a.h.add(S(dk,[0,.12,-.08],[.47,.4,.44]),S(g,[0,-.02,.36],[.335,.215,.36]),S(g,[0,-.035,.6],[.25,.15,.18]),S(nz,[0,.055,.735],[.095,.062,.06]));for(const q of[-1,1])a.h.add(S(g,[q*.13,-.07,.62],[.135,.105,.15]),S(nz,[q*.036,.045,.785],[.02,.026,.02]));
 for(const[x,y,q]of[[-.3,.25,.05],[.28,.3,.055],[-.1,.42,.05],[.1,.38,.04],[.38,.12,.045],[-.39,.1,.05]])spot(a.h,x,y,.475,.41,.4,.1,q);for(const[x,y,q]of[[-.2,.25,.07],[.2,.1,.07],[0,.35,.06],[-.25,.0,.06],[.3,.28,.05]])spot(a.h,x,y,.48,.42,.53,.1,q,-1);
 for(const[x,z,q]of[[-.2,.42,.026],[.21,.38,.028],[-.09,.32,.022],[.11,.5,.02]])a.h.add(F(sp,[x,-.02+.215*Math.sqrt(Math.max(.05,1-(x/.335)**2-((z-.36)/.36)**2)),z],[q,.012,q]));
 // whiskers, and a line of teeth that never quite closes
 for(const q of[-1,1])for(let i=0;i<3;i++)a.h.add(mesh(G.cap,bl,[q*(.31+i*.012),-.085-i*.035,.6-i*.03],[.012,.17,.012],[0,q*.35,q*(1.35+i*.2)]));
 const row=(host,n,y,z,rx,rz,up,big)=>{for(let i=0;i<n;i++){const t=(i/(n-1)-.5)*2.7,c=Math.abs(Math.abs(t)-.62)<.2,h=c?big:big*.55;host.add(mesh(G.k,w,[Math.sin(t)*rx,y+(up?h*.32:-h*.32),z+Math.cos(t)*rz],[c?.034:.026,h,c?.034:.026],[up?0:Math.PI,0,0]))}};row(a.h,13,-.155,.44,.235,.3,false,.13);a.h.add(S(gum,[0,-.13,.43],[.245,.05,.32]));
 // the lower jaw swings on its own
 const j=a.jaw=new T.Group();j.position.set(0,-.17,.08);j.add(S(bl,[0,-.085,.33],[.27,.1,.38]),S(g,[0,-.11,.22],[.3,.11,.33]),S(mouth,[0,-.03,.34],[.235,.045,.33]),S(gum,[0,-.015,.4],[.13,.035,.23]));row(j,11,.0,.36,.215,.31,true,.12);a.h.add(j);j.rotation.x=.1;
 // narrow amber eyes under a hard brow
 for(const q of[-1,1])a.eyes.add(S(nz,[q*.225,.165,.315],[.105,.085,.07],[0,q*.45,q*.2]),S(amberM,[q*.232,.162,.36],[.07,.058,.04],[0,q*.45,q*.2]),S(nz,[q*.236,.16,.392],[.017,.048,.02],[0,q*.45,0]),S(white,[q*.215,.19,.396],[.016,.016,.01]));
 for(const q of[-1,1])a.h.add(mesh(G.cap,dk,[q*.22,.255,.345],[.095,.21,.12],[.25,0,1.57+q*.5]));foot(a,'#39435a',1.15);for(const q of[-1,1])for(let i=-1;i<=1;i++)a.f.add(mesh(G.k,nz,[q*.24+i*.07,.05,.36],[.022,.09,.022],[1.57,0,0]))}});
// a curved ice blade, pointing along +z from the grip
function katana(){const g=new T.Group(),wr=mat('#4b2a96'),lc=mat('#e7dcff'),sil=mat('#d9c8ff',{roughness:.22,metalness:.3}),sh=(w,o)=>{const s=new T.Shape();s.moveTo(.1,-w);s.quadraticCurveTo(.75,-w+.02,1.38,.17);s.lineTo(1.3,.2+o);s.quadraticCurveTo(.72,w+.03+o,.1,w+o);s.closePath();return s},ex=(s,d)=>{const e=new T.ExtrudeGeometry(s,{depth:d,bevelEnabled:false,curveSegments:14});e.translate(0,0,-d/2);e.rotateY(-Math.PI/2);return e};
 g.add(mesh(G.cap,wr,[0,0,-.1],[.085,.24,.085],[1.57,0,0]));for(let i=0;i<4;i++)g.add(mesh(G.b,lc,[0,0,-.24+i*.085],[.092,.092,.026],[0,0,.785]));g.add(mesh(G.y,sil,[0,0,.08],[.115,.03,.115],[1.57,0,0]));
 const e=ex(sh(.052,0),.04);g.add(mesh(e,mat('#dff4ff',{roughness:.12,metalness:.25})));const ed=ex((()=>{const s=new T.Shape();s.moveTo(.12,-.066);s.quadraticCurveTo(.76,-.05,1.4,.16);s.quadraticCurveTo(.75,-.015,.12,-.036);return s})(),.052);g.add(mesh(ed,lit('#a86bff',1.7)));const q=glow('#a56bff',1,[0,.06,.75],.35);g.add(q);return g}
// ---- Frostfang, the ice dragon. Same skeleton as everyone else (torso, head, arms, feet), plus a jaw, two jointed wings and a tail
const DC={sc:'#1c3a6e',dk:'#0f2148',pl:'#9fc9ea',ic:'#cdf3ff',cl:'#eaf6ff',hn:'#d8e9f7'};
const crys=mat('#a8ecff',{emissive:'#2bb4ea',emissiveIntensity:.75,roughness:.1,flatShading:true,rimless:1});
const eyeM=new T.MeshBasicMaterial({color:'#35e4ff',toneMapped:false});
const shard=(l,w)=>{const g=new T.ConeGeometry(w,l,5,1);g.translate(0,l/2,0);return g};
// A bat-style wing: upper arm, forearm and four long fingers, with one skin stretched between them. Every frame the bones are posed,
// each part trailing a little behind the one before it, and the skin is rebuilt so it bends, folds and fills with air
const WN=8,WM=6,wingSkin=(()=>{const m=new T.MeshStandardMaterial({color:'#ffffff',vertexColors:true,side:T.DoubleSide,roughness:.5,emissive:'#0d3c78',emissiveIntensity:.42});return m})(),wingBone=(()=>{const m=mat('#ffffff',{vertexColors:true,roughness:.6});return m})();
function wing(s){const g=new T.Group();g.scale.setScalar(1.16);const panels=4,nv=panels*(WN+1)*(WM+1),pos=new Float32Array(nv*3),col=new Float32Array(nv*3),ix=[],a0=new T.Color('#1d57a6'),a1=new T.Color('#4f9fe4'),a2=new T.Color('#0a1a3c'),ac=new T.Color('#9fe6ff'),c=new T.Color();
 for(let p=0;p<panels;p++)for(let i=0;i<=WN;i++)for(let j=0;j<=WM;j++){const o=p*(WN+1)*(WM+1)+i*(WM+1)+j,u=i/WN,v=j/WM,mid=Math.sin(u*Math.PI)*Math.sin(Math.min(1,v*1.1)*Math.PI*.8);c.copy(a0).lerp(a1,mid*.75);if(v>.8&&j<WM)c.lerp(ac,.45);if(j===WM)c.copy(a2);c.toArray(col,o*3);if(i<WN&&j<WM){const q=o+WM+1;ix.push(o,o+1,q,q,o+1,q+1)}}
 const sg=new T.BufferGeometry();sg.setAttribute('position',new T.BufferAttribute(pos,3));sg.setAttribute('color',new T.BufferAttribute(col,3));sg.setIndex(ix);const skin=new T.Mesh(sg,wingSkin);skin.castShadow=true;skin.frustumCulled=false;g.add(skin);
 // bones as tapering tubes: arm, four fingers, thumb claw
 const RB=[[0,1,2],[2,3,4,5],[2,6,7,8],[2,9,10,11],[2,12,13,14],[2,15,16]],RR=[[.1,.085,.075],[.062,.05,.036,.004],[.055,.042,.03,.004],[.052,.038,.028,.004],[.05,.036,.026,.004],[.06,.045,.003]],K=7,bn=RB.reduce((n,r)=>n+(r.length+1)*K,0),bp=new Float32Array(bn*3),bc=new Float32Array(bn*3),bi=[],cb=new T.Color(DC.sc),ci=new T.Color('#d9f6ff');let o=0;
 RB.forEach((r,ri)=>{for(let k=0;k<=r.length;k++)for(let q=0;q<K;q++){(ri>0&&k>=r.length-1?ci:cb).toArray(bc,(o+k*K+q)*3);if(k<r.length){const a=o+k*K+q,b=o+k*K+(q+1)%K;bi.push(a,b,a+K,b,b+K,a+K)}}o+=(r.length+1)*K});
 const bg=new T.BufferGeometry();bg.setAttribute('position',new T.BufferAttribute(bp,3));bg.setAttribute('color',new T.BufferAttribute(bc,3));bg.setIndex(bi);const bm=new T.Mesh(bg,wingBone);bm.castShadow=true;const bk=ink(bg);bm.frustumCulled=bk.frustumCulled=false;g.add(bm,bk);
 const J=Array.from({length:17},()=>new T.Vector3()),U=[0,1,2].map(()=>new T.Vector3()),C=[0,1,2].map(()=>new T.Vector3()),N=[0,1,2].map(()=>new T.Vector3()),R=new T.Vector3(),A=new T.Vector3(),B=new T.Vector3(),D=new T.Vector3(),X=new T.Vector3(),Y=new T.Vector3(),Z=new T.Vector3(),rib=[1,2,3,4];
 // el: how high each part points (shoulder, forearm, hand), sw: swept back, ti: tilt of the skin, op: open 0 to 1, bil: air in the skin
 g.pose=(el,sw,ti,op,bil,droop)=>{const e=ez.io(cl(op)),mix=(a,b)=>lerp(a,b,e);
  for(let k=0;k<3;k++){const w=sw*[1,.92,.8][k];U[k].set(Math.cos(el[k])*Math.cos(w)*s,Math.sin(el[k]),-Math.cos(el[k])*Math.sin(w));C[k].set(0,-Math.cos(ti[k]),-Math.sin(ti[k]));C[k].addScaledVector(U[k],-C[k].dot(U[k])).normalize();N[k].crossVectors(U[k],C[k]).multiplyScalar(s).normalize()}
  const go=(o,from,k,ang,len)=>o.copy(from).addScaledVector(U[k],Math.cos(ang)*len).addScaledVector(C[k],-Math.sin(ang)*len);
  J[0].set(0,0,0);go(J[1],J[0],0,mix(.15,.72),.6);go(J[2],J[1],1,mix(1.42,.2),mix(.72,.86));
  // fingers fan out when open and bundle together when folded
  const an=[[-1.2,.04],[-1.36,-.42],[-1.5,-.86],[-1.68,-1.36]],ln=[1.5,1.58,1.34,1.06];
  for(let f=0;f<4;f++){const a=mix(an[f][0],an[f][1]),l=ln[f]*mix(.86,1),b=3+f*3;let ang=a+mix(.05,.16);go(J[b],J[2],2,ang,l*.4);ang=a-mix(0,.06);go(J[b+1],J[b],2,ang,l*.36);ang=a-mix(.04,.34);go(J[b+2],J[b+1],2,ang,l*.24);const fl=(1-f*.12)*droop;J[b+1].addScaledVector(N[2],fl*.09);J[b+2].addScaledVector(N[2],fl*.24)}
  go(J[15],J[2],2,1.05,.16);go(J[16],J[15],2,.75,.2);
  R.set(.04*s,-.72,-.12);
  // skin: body to last finger, then finger to finger
  let v=0;const at=(r,t,o)=>{const n=r.length-1,q=Math.min(n-1e-4,t*n),i=Math.floor(q);return o.lerpVectors(J[r[i]],J[r[i+1]],q-i)},ribs=[RB[4],RB[3],RB[2],RB[1]];
  for(let p=0;p<panels;p++)for(let i=0;i<=WN;i++){const u=i/WN,sag=Math.sin(u*Math.PI);if(!p){A.copy(u<.5?X.lerpVectors(J[0],J[1],u*2):X.lerpVectors(J[1],J[2],u*2-1));B.lerpVectors(R,J[14],u);B.lerp(A,sag*.24)}
   for(let j=0;j<=WM;j++){const t=j/WM;if(!p){D.lerpVectors(A,B,t);if(u>.55)D.lerp(at(ribs[0],t,Y),(u-.55)/.45*(u-.55)/.45*1)}
    else{const t2=t*(1-sag*.17);at(ribs[p-1],t2,X);at(ribs[p],t2,Y);D.lerpVectors(X,Y,u)}
    D.addScaledVector(N[p?2:1],sag*Math.sin(t*2.2)*bil*(p?1:1.25));D.toArray(pos,v*3);v++}}
  sg.attributes.position.needsUpdate=true;sg.computeVertexNormals();
  let w=0;RB.forEach((r,ri)=>{const L=r.length;for(let k=0;k<=L;k++){const c0=J[r[Math.min(k,L-1)]],a=J[r[Math.max(0,Math.min(k,L-1)-1)]],b=J[r[Math.min(L-1,k+1)]];Z.subVectors(b,a).normalize();X.crossVectors(Z,N[ri?2:1]).normalize();Y.crossVectors(Z,X);const rad=k===L?0:RR[ri][k];for(let q=0;q<K;q++){const t=q/K*6.2832;D.copy(c0).addScaledVector(X,Math.cos(t)*rad).addScaledVector(Y,Math.sin(t)*rad).toArray(bp,w*3);w++}}});
  bg.attributes.position.needsUpdate=true;bg.computeVertexNormals()};
 g.pose([.3,.3,.3],.8,[.5,.5,.5],.1,0,0);return g}
function dragon(a){const sk=mat(DC.sc),dk=mat(DC.dk),pl=mat(DC.pl),hn=mat(DC.hn),cw=mat(DC.cl),red=mat('#7a1f3c');a.dr=1;
 // body: heavy haunches, deep chest, pale belly plates
 a.t.add(S(sk,[0,.52,-.16],[.64,.56,.68]),S(sk,[0,.92,.08],[.54,.5,.5]),S(sk,[0,1.2,.12],[.36,.36,.34]),S(sk,[0,1.42,.2],[.27,.3,.28]),S(sk,[0,1.6,.3],[.24,.24,.26]));
 for(let i=0;i<8;i++){const y=.2+i*.185;a.t.add(S(i%2?pl:mat('#86b4dc'),[0,y,[.33,.4,.45,.47,.45,.42,.42,.44][i]],[[.3,.37,.4,.38,.32,.24,.19,.17][i],.135,.17],[-.3,0,0]))}
 // plates on the shoulders and thighs, and glowing cracks across the hide
 for(const s of[-1,1]){for(let i=0;i<7;i++){const q=i%4,r=i>3?1:0;a.t.add(mesh(G.ico,mat(i%2?'#2c5596':'#24498a',{flatShading:true}),[s*(.6-q*.035),.5+q*.13-r*.06,.2-q*.09+r*.16],[.05,.1,.12],[0,s*-.3,0]))}
  const ck=lit('#4fe0ff',1.5);for(const[x,y,z,l,rz,ry]of[[.4,1.03,.4,.2,.7,.5],[.47,.93,.37,.15,-.5,.6],[.38,.86,.43,.12,1.2,.5],[.6,.42,.33,.2,.5,.9],[.64,.3,.26,.13,-.7,1],[.24,1.4,.32,.15,.4,.4]])a.t.add(mesh(G.cap,ck,[s*x,y,z],[.022,l*.55,.022],[0,s*ry,s*rz],false))}
 for(const s of[-1,1]){a.t.add(S(sk,[s*.52,.36,-.02],[.27,.38,.46]),S(dk,[s*.5,.98,.06],[.2,.24,.26]));for(const[x,y,z,l,r]of[[.5,1.12,.06,.44,-.65],[.6,1.0,-.06,.32,-1.05],[.44,1.12,-.14,.32,-.4]])a.t.add(mesh(shard(l,.085),crys,[s*x,y,z],[1,1,1],[-.35,0,s*r]))}
 // a ridge of ice down the neck and back
 for(let i=0;i<8;i++){const q=i/7,y=1.72-q*1.15,z=.1-Math.sin(q*1.6)*.86;a.t.add(mesh(shard(.42-Math.abs(q-.35)*.3,.09),crys,[0,y,z],[.7,1,1],[-.75-q*.75,0,0]))}
 a.core=S(lit('#6fe9ff',1.6),[0,.92,.47],[.12,.16,.09]);a.t.add(a.core);
 // front legs with claws
 for(const[m,s]of[[a.L,-1],[a.R,1]]){m.position.set(s*.5,.96,.22);m.add(mesh(G.cap,sk,[0,-.2,0],[.3,.3,.3]),mesh(G.cap,sk,[0,-.5,.06],[.22,.26,.22],[-.2,0,0]),S(dk,[0,-.74,.14],[.17,.11,.2]),mesh(shard(.22,.05),crys,[s*.08,-.42,-.1],[1,1,1],[-2.2,0,0]));for(let i=-1;i<2;i++)m.add(mesh(G.c,cw,[i*.1,-.76,.36],[.04,.2,.04],[1.95,0,0]));a.t.add(m)}
 for(const x of[-1,1]){a.f.add(S(sk,[x*.56,.13,.16],[.24,.15,.34]));for(let i=-1;i<2;i++)a.f.add(mesh(G.c,cw,[x*.56+i*.13,.09,.53],[.05,.22,.05],[1.75,0,0]))}
 // head: long snout, heavy brow, burning eyes, a crown of horns
 const h=a.h;h.position.set(0,1.72,.42);h.add(S(sk,[0,.05,0],[.34,.29,.38]),S(sk,[0,.0,.36],[.24,.17,.36]),S(sk,[0,.02,.62],[.19,.13,.17]),S(dk,[0,.13,.36],[.1,.07,.36]));
 for(const s of[-1,1]){h.add(S(dk,[s*.09,.1,.72],[.05,.04,.06]),mesh(G.cap,dk,[s*.19,.185,.31],[.13,.2,.13],[1.45,s*.45,s*.62]),mesh(shard(.24,.06),crys,[s*.27,.24,.2],[1,1,1],[-1.15,0,-s*.55]),mesh(shard(.2,.05),crys,[s*.24,.26,.12],[1,1,1],[-1,0,-s*.5]));
  // crown: one great curved horn each side, a second below it, and cheek spikes
  let x=s*.2,y=.24,z=-.1,an=.55;for(let i=0;i<9;i++){const q=.12-i*.0115;h.add(mesh(G.cap,i%2?mat('#b7cfe4'):hn,[x,y,z],[q*2,.14,q*2],[-an,0,-s*.36]));x+=s*.036;y+=Math.cos(an)*.115;z-=Math.sin(an)*.115;an+=i<5?.13:-.24}h.add(mesh(G.c,crys,[x,y+.02,z],[.045,.22,.045],[-an,0,-s*.36]));
  h.add(mesh(shard(.46,.07),hn,[s*.27,.12,-.14],[1,1,1],[-1.35,0,-s*.55]),mesh(shard(.3,.055),crys,[s*.3,-.04,-.08],[1,1,1],[-1.5,0,-s*.95]),mesh(shard(.2,.045),crys,[s*.28,-.13,.04],[1,1,1],[-1.6,0,-s*1.2]));
  for(let i=0;i<4;i++)h.add(mesh(G.c,cw,[s*(.17-i*.018),-.14-(i===2?.02:0),.3+i*.13],[.03,i===2?.19:.1,.03],[Math.PI,0,0]))}
 a.eyes=new T.Group();a.shut=new T.Group();a.shut.visible=false;for(const s of[-1,1]){const sk2=S(legO,[s*.2,.095,.29],[.1,.07,.12],[0,s*.4,s*.5]),e=S(eyeM,[s*.215,.095,.305],[.085,.042,.11],[0,s*.4,s*.5]);const sl=mesh(G.cap,legO,[s*.268,.1,.375],[.016,.05,.016],[0,0,s*.3],false);a.eyes.add(sk2,e,sl,glow('#19c8ff',.5,[s*.27,.1,.38],.5));a.shut.add(mesh(G.cap,legO,[s*.25,.1,.32],[.035,.09,.035],[1.3,0,s*.5],false))}h.add(a.eyes,a.shut);
 const j=a.jaw=new T.Group();j.position.set(0,-.1,.04);j.add(S(sk,[0,-.07,.32],[.2,.085,.37]),S(dk,[0,-.0,.3],[.15,.04,.3]),S(red,[0,.02,.34],[.08,.03,.24]));for(const s of[-1,1])for(let i=0;i<3;i++)j.add(mesh(G.c,cw,[s*(.15-i*.022),.05,.3+i*.15],[.025,i===2?.15:.085,.025]));
 for(let i=0;i<4;i++)j.add(mesh(shard(.3-i*.05,.05),crys,[0,-.11,.5-i*.13],[1,1,1],[2.7+i*.12,0,0]));for(const s of[-1,1])j.add(mesh(shard(.2,.04),crys,[s*.12,-.1,.3],[1,1,1],[2.8,0,-s*.4]));h.add(j);
 a.mg=glow('#7feaff',.1,[0,-.06,.62],0);h.add(a.mg);
 // wings and tail
 a.wR=wing(1);a.wL=wing(-1);a.wR.position.set(.24,1.16,-.26);a.wL.position.set(-.24,1.16,-.26);a.t.add(a.wR,a.wL);
 a.tl=[];let p=a.t;for(let i=0;i<9;i++){const g=new T.Group(),r=.31-i*.026;if(i)g.position.set(0,0,-.25);else g.position.set(0,.36,-.62);g.add(S(sk,[0,0,-.1],[r,r*.92,.22]),S(pl,[0,-r*.42,-.1],[r*.62,r*.6,.2]),mesh(shard(.3-i*.015,.06),crys,[0,r*.72,-.1],[.7,1,1],[-.6,0,0]));if(i===8)for(const[x,y,z,l,rx,rz]of[[0,0,-.2,.55,-1.57,0],[.08,0,-.12,.42,-1.1,-.9],[-.08,0,-.12,.42,-1.1,.9],[0,.08,-.1,.4,-.6,0],[0,-.08,-.1,.34,-2.5,0]])g.add(mesh(shard(l,.1),crys,[x,y,z],[1,1,1],[rx,0,rz]));p.add(g);p=g;a.tl.push(g)}
 for(let i=8;i>=0;i--)weld(a.tl[i],true,[a.tl[i+1]]);
 a.d={open:.16,up:.2,flap:0,jaw:.06,nx:0,tz:0,ty:0,amp:.16,gl:0,ar:0,back:.95};a.wp=0;
 return[j,a.wL,a.wR,a.tl[0],a.eyes,a.shut]}
// what the dragon's body does in each stance. open: wings unfolded, up: wings raised, fold: wingtips tucked, nx: head down, tz: tail lifted, gl: cold light in the throat
const DS={idle:{},
 icicle:{open:.95,up:.62,back:.22,tilt:.3,jaw:.55,nx:-.75,tz:.2,gl:.35,lean:-.16},
 beam:{open:.72,up:.36,back:.3,tilt:.35,jaw:.2,nx:.28,tz:.1,gl:1,lean:-.34,ar:-.25},
 tail:{open:.12,up:.2,back:1.05,jaw:.12,nx:.3,tz:1,amp:.75,lean:.34,turn:.55},
 fly:{open:1,up:.1,back:.08,tilt:.62,flap:.78,jaw:.15,nx:.35,tz:-.35,ar:-.7},
 dive:{open:1,up:.24,back:.12,tilt:.55,flap:.62,rate:1.22,jaw:.4,nx:.45,tz:-.1,ar:-1.25,lean:.3},
 stoop:{open:.42,up:.42,back:1.12,tilt:.9,jaw:.35,nx:.5,tz:-.5,amp:.05,ar:-1.3,lean:.35},
 flare:{open:1,up:.55,back:-.28,tilt:-.1,bil:.2,jaw:.3,nx:.1,tz:-.5,ar:-1.2,lean:-.3},
 armor:{open:.62,up:-.12,back:-1.0,tilt:-.1,jaw:.03,nx:.75,tz:-.05,lean:.2,ar:-.35},
 tired:{open:.66,up:-.42,back:.42,tilt:.25,sag:.5,jaw:.42,nx:.62,tz:-.15,amp:.05,lean:.3},
 roar:{open:1,up:.5,back:.02,tilt:.12,quiv:1,jaw:.85,nx:-.38,tz:.4,lean:-.2,ar:-.6},
 gape:{open:.9,up:.42,back:.2,tilt:.3,quiv:.6,jaw:.8,nx:.12,gl:1.2,lean:.3,ar:-.3},
 spin:{open:.06,up:.2,back:1.15,jaw:.3,nx:.2,tz:.25,amp:0,lean:.25},
 fall:{open:.85,up:.85,back:.1,tilt:-.2,flap:.4,rate:2.1,bil:.25,jaw:.8,nx:-.5,tz:.6,ar:-2}};
// one wingbeat. The push down is long, wide open and strong. On the way up the wing folds in and slips through the air
const beat=p=>{p-=Math.floor(p);const d=.56;return p<d?Math.cos(p/d*Math.PI):-Math.cos((p-d)/(1-d)*Math.PI)},upst=p=>{p-=Math.floor(p);const d=.56;return p<d?0:Math.sin((p-d)/(1-d)*Math.PI)};
function drag(a,dt){const n=a.dead?'tired':a.party?'roar':a.ds||(a.tired?'tired':a.pose||'idle'),t=DS[n]||{},d=a.d,b={open:.16,up:.2,flap:0,rate:1,tilt:.45,sag:0,bil:0,quiv:0,jaw:.05,nx:0,tz:0,ty:0,amp:.16,gl:0,ar:0,back:.95,lean:0,turn:0},k=1-Math.exp(-dt*(a.ds?a.dq||11:5));
 for(const q in b)d[q]=lerp(d[q]===undefined?b[q]:d[q],t[q]===undefined?b[q]:t[q],k);
 const br=Math.sin(now*2+a.ph);
 // wings: a slow, heavy beat (just under one a second), with the forearm and the hand trailing behind the shoulder
 const p0=a.wp;a.wp+=dt*.92*d.rate;const amp=d.flap,H=(lag)=>beat(a.wp-lag)*amp;if(amp>.35&&Math.floor(p0-.06)!==Math.floor(a.wp-.06)){flapCb&&flapCb();const y=a.drop||0;if(y<4&&!a.dead)for(let i=0;i<14;i++){vA.set(a.g.position.x+rr(-2.4,2.4),.1,a.g.position.z+rr(-1.2,1.6));burst(vA,1,2.6,.14,null,.45,3)}}
 const fold=upst(a.wp-.05)*cl(amp*1.3),vel=amp>.02?(beat(a.wp-.1)-beat(a.wp-.06))*amp*9:0,qv=d.quiv*Math.sin(now*31)*.035,sway=(1-cl(amp*2))*br;
 for(const[w,s]of[[a.wR,1],[a.wL,-1]]){const e=d.up+qv*s+sway*.025,l=(k,f)=>e*f+H(k);w.pose([l(0,1),l(.085,1)+sway*.02-d.sag*.25,l(.17,.9)-d.sag*.6+qv],d.back+fold*.38+sway*.02,[d.tilt+fold*.3,d.tilt+fold*.4-vel*.1,d.tilt+fold*.45-vel*.2],d.open*(1-fold*.36),.13+d.bil-vel*.24-d.sag*.12+(d.open>.8?Math.sin(now*3.1+s)*.012:0),-vel*1.1+d.bil*.8-d.sag*.6)}
 a.jaw.rotation.x=d.jaw+(d.gl>.3?Math.sin(now*30)*.02:0)+br*.015;a.mg.material.opacity=cl(d.gl);a.mg.scale.setScalar(.2+d.gl*1.15+Math.sin(now*24)*.06*d.gl);a.core.scale.set(.12+d.gl*.05,.16+d.gl*.07,.09+d.gl*.05);
 a.tl.forEach((g,i)=>{const u=i/8;g.rotation.x=(i<3?-.16:.05)+d.tz*(i<5?.3:.16)+Math.sin(now*1.7-i*.5)*.03;g.rotation.y=Math.sin(now*(d.amp>.5?6:1.6)-i*.55+a.ph)*d.amp*(.5+u)+(d.tw||0)+(a.dead?.1:.16)*(1-Math.min(1,d.tz))});
 a.t.rotation.x=d.lean*.55;a.h.rotation.x+=d.nx-d.lean*.4+br*.03;a.h.position.y=1.72;a.g.rotation.y+=d.turn;
 // he hangs in the air while airborne, and drops when he isn't
 if(!a.fx){const h=a.up&&!a.dead?(a.pose==='dive'?1.75:1.25)-beat(a.wp-.2)*.2:0;a.drop=lerp(a.drop||0,h,1-Math.exp(-dt*(a.up?2.6:7)));if(!a.up&&a.drop<.02)a.drop=0}a.g.position.y=a.drop||0;
 if(a.up&&!a.dead&&Math.random()<dt*4){vA.set(a.home.x+rr(-1.6,1.6),.1,a.home.z+rr(-1,1));burst(vA,1,2.2,.13,null,.5,3)}
 if(d.gl>.5&&Math.random()<dt*26){a.mg.getWorldPosition(vA);vA.x+=rr(-.5,.5);vA.y+=rr(-.3,.5);vA.z+=rr(.2,.7);burst(vA,1,.5,.1,['#9ff0ff','#fff','#4fd2ff'],.4,-1)}
 if(!a.dead&&!a.party&&Math.random()<dt*3){a.mg.getWorldPosition(vA);burst(vA,1,.35,.13,['#dff8ff'],.4,-.6)}
 if(a.shell){const v=a.shell;v.rotation.y=Math.sin(now*.7)*.05;v.k=lerp(v.k,v.on?1:0,1-Math.exp(-dt*6));v.visible=v.k>.03;v.scale.setScalar(Math.max(.01,v.k)*(1+(v.hot||0)*Math.sin(now*32)*.03))}}
// the ice he grows around himself
function shellOf(a){const g=new T.Group(),m=new T.MeshPhysicalMaterial({color:'#8fe2ff',transparent:true,opacity:.42,roughness:.08,clearcoat:1,emissive:'#2aa7e6',emissiveIntensity:.35,depthWrite:false,flatShading:true}),d=mesh(new T.IcosahedronGeometry(1.32,1),m,[0,1.02,0],[1.05,1.12,1.05],[0,0,0],false);d.name='dome';g.add(d);for(let i=0;i<14;i++){const t=i/14*6.283,r=1.22+(i%2)*.12,l=.75+((i*7)%5)*.17;g.add(mesh(shard(l,.17),crys,[Math.cos(t)*r,-.05,Math.sin(t)*r],[1,1,1],[Math.sin(t)*.35,t,-Math.cos(t)*.35]))}g.k=0;g.visible=false;a.g.add(g);a.shell=g;return g}
// Yuki's hammer: a glacier on a stick. Grip at the origin, handle along +y, striking faces along z
const hamIce=mat('#3fa9e0',{emissive:'#0f62a8',emissiveIntensity:.5,roughness:.12,flatShading:true});
function hammer(){const g=new T.Group(),wd=mat('#8a5a3a'),lt=mat('#d9b98a'),dk=mat('#1d5f9a',{flatShading:true}),ot=(geo,m,p,r=[0,0,0],s=[1,1,1])=>{const x=mesh(geo,m,p,s,r);x.add(ink(geo));g.add(x);return x};
 ot(new T.CylinderGeometry(.095,.115,1.75,10),wd,[0,.65,0]);for(let i=0;i<4;i++)g.add(mesh(G.t,lt,[0,-.02+i*.12,0],[.125,.125,.12],[1.57,0,0]));g.add(S(dk,[0,-.26,0],.16));
 // the head: an eight-sided block with a thick rim at each end, a snow cap and shards of ice
 const o=(r,l)=>{const q=new T.CylinderGeometry(r,r,l,8);q.rotateX(Math.PI/2);q.rotateZ(Math.PI/8);return q};ot(o(.56,1.02),hamIce,[0,1.75,0]);for(const z of[-1,1]){ot(o(.68,.26),hamIce,[0,1.75,z*.56]);g.add(mesh(o(.46,.05),mat('#9fe4ff',{emissive:'#2fb4f0',emissiveIntensity:.6}),[0,1.75,z*.7]))}
 g.add(mesh(o(.6,.16),dk,[0,1.75,0]));for(const[x,z,h]of[[0,0,.42],[.2,.24,.3],[-.2,-.22,.32],[-.18,.3,.24],[.2,-.3,.24]])g.add(mesh(shard(h,.09),crys,[x,2.24,z],[1,1,1],[z*.6,0,-x*1.4]));
 for(const[x,z,s]of[[0,.1,.34],[.18,-.25,.24],[-.2,.36,.22],[-.12,-.42,.2]])g.add(S(snowM,[x,2.22,z],[s,s*.36,s]));for(const[x,z,h]of[[.42,.3,.34],[-.42,-.2,.4],[.4,-.36,.28],[-.4,.38,.26]])g.add(mesh(shard(h,.06),crys,[x,1.4,z],[1,1,1],[Math.PI,0,0]));
 g.add(glow('#5fd8ff',2.6,[0,1.75,0],.45));g.traverse(m=>{if(m.isMesh)m.castShadow=true});return g}
// a burst of frozen ground left where it lands
function frost(p){const g=new T.Group();for(let i=0;i<13;i++){const t=i/13*6.283+rr(-.15,.15),r=rr(.75,1.45),h=rr(.4,.95);g.add(mesh(shard(h,.12),crys,[Math.cos(t)*r,-.05,Math.sin(t)*r],[1,1,1],[Math.sin(t)*.55,0,-Math.cos(t)*.55]))}const d=new T.Mesh(new T.CircleGeometry(1.7,9),new T.MeshBasicMaterial({color:'#a9e6fb',transparent:true,opacity:.6,depthWrite:false}));d.rotation.x=-1.57;d.position.y=-.06;g.add(d);g.position.set(p.x,.1,p.z);tmp.add(g);tw(.16,t=>g.scale.set(.5+.5*t,Math.max(.01,t),.5+.5*t),ez.out);wait(1.5).then(()=>tw(.4,t=>{g.scale.y=Math.max(.01,1-t);d.material.opacity=.6*(1-t);if(t===1){tmp.remove(g);d.geometry.dispose();d.material.dispose()}}))}
// the snow bunny's stand-in: a wonky snow rabbit with stick arms and button eyes
function decoy(s){const g=new T.Group(),k=mat('#2b2838'),st=mat('#7b4a30');g.add(S(snowM,[0,.42,0],[.52,.46,.48]),S(snowM,[0,1.08,.02],[.4,.38,.38]));for(const q of[-1,1])g.add(S(snowM,[q*.17,1.6,0],[.1,.32,.08],[0,0,-q*.16]),S(k,[q*.14,1.13,.38],q<0?.06:.045),mesh(G.y,st,[q*.62,.66,.05],[.03,.5,.03],[0,0,-q*1.1]),mesh(G.y,st,[q*.8,.82,.05],[.022,.2,.022],[0,0,q*.3]));
 g.add(mesh(G.c,mat('#ff8a2b'),[.02,1.02,.48],[.05,.24,.05],[1.57,0,.12]));for(let i=-2;i<=2;i++)g.add(S(k,[i*.065,.9+Math.abs(i)*.022,.36-Math.abs(i)*.012],.022));weld(g);g.scale.setScalar(s);return g}
// glossy black with a smooth glowing spiral, drawn in the shader so it stays sharp in close-ups
const swirl=new T.MeshStandardMaterial({color:'#0b090f',roughness:.18,metalness:.35});swirl.onBeforeCompile=s=>{s.vertexShader='varying vec2 vS;\n'+s.vertexShader.replace('#include <begin_vertex>','#include <begin_vertex>\nvS=uv;');s.fragmentShader='varying vec2 vS;\n'+s.fragmentShader.replace('#include <emissivemap_fragment>','#include <emissivemap_fragment>\nfloat w=vS.x*17.+vS.y,f=abs(fract(w)-.5),a=fwidth(w)+.002;float k=(1.-smoothstep(.15-a,.15+a,f));diffuseColor.rgb=mix(diffuseColor.rgb,vec3(.9,.02,.06),k);totalEmissiveRadiance+=vec3(1.5,.03,.1)*k;')};
// Krampus' weapon: a jet-black candy cane with a glowing red swirl, ending in an obsidian scythe blade. Hand at the origin, blade toward +z
function scythe(){const g=new T.Group(),V=(z,y)=>new T.Vector3(0,y,z),pts=[V(0,-1.15)];for(let i=1;i<=6;i++)pts.push(V(0,-1.15+i*.4483));for(let i=1;i<=9;i++){const t=i/9*2.5;pts.push(V(.3-Math.cos(t)*.3,1.54+Math.sin(t)*.32))}
 const tb=new T.TubeGeometry(new T.CatmullRomCurve3(pts),72,.068,12,false);
 const blk=mat('#0b090f',{roughness:.18,metalness:.35}),red=mat('#ff1f38',{emissive:'#ff1230',emissiveIntensity:1.5,rimless:1}),add=(geo,m,out)=>{const x=new T.Mesh(geo,m);x.castShadow=true;g.add(x);if(out)g.add(ink(geo));return x};
 add(tb,swirl,true);g.add(S(blk,[0,-1.15,0],.09),S(blk,[0,0,0],[.09,.05,.09]));
 const e=pts[pts.length-1],bl=(d,inset)=>{const s=new T.Shape(),i=inset;s.moveTo(-.12+i,.13-i);s.quadraticCurveTo(.62,.3-i*1.3,1.2-i*2,-.62+i*1.4);s.quadraticCurveTo(.62,-.12+i*.2,-.1+i,-.15+i);s.closePath();return new T.ExtrudeGeometry(s,{depth:d,bevelEnabled:!inset,bevelSize:.018,bevelThickness:.018,bevelSegments:1,curveSegments:14})},put=m=>{m.rotation.y=-Math.PI/2;return m};
 const hold=new T.Group();hold.position.copy(e);hold.rotation.x=.12;const b0=bl(.05,0);b0.translate(0,0,-.025);const m0=put(new T.Mesh(b0,blk));m0.castShadow=true;hold.add(m0,put(ink(b0)));
 const es=new T.Shape();es.moveTo(-.1,-.15);es.quadraticCurveTo(.62,-.12,1.2,-.62);es.quadraticCurveTo(.6,-.045,-.1,-.085);const b1=new T.ExtrudeGeometry(es,{depth:.1,bevelEnabled:false,curveSegments:14});b1.translate(0,0,-.05);hold.add(put(new T.Mesh(b1,red)));g.add(hold);
 const gl=glow('#ff2a3a',.9,[0,e.y-.1,e.z+.45],.45);g.add(gl);g.add(S(mat('#ffc23a',{roughness:.25}),[0,1.32,.1],.075),mesh(G.t,mat('#ffc23a',{roughness:.25}),[0,1.38,0],[.085,.085,.09],[1.57,0,0]));g.scale.setScalar(.84);return g}
// how he holds it. p: where the right hand grips, y: which way the shaft points, z: which way the blade faces,
// R and L: how firmly each hand is on it, l: how far down the shaft the left hand sits. All relative to his body
const ST=(()=>{const V=(a)=>new T.Vector3(...a),o={
 ready:{p:[.44,.84,.56],y:[.93,.35,.1],z:[.05,-.25,1],R:1,L:1,l:-.9},
 plant:{p:[.7,.96,.44],y:[.1,1,.03],z:[.95,0,.45],R:1,L:0,l:-.4},
 stare:{p:[.72,1.1,.05],y:[.1,.99,-.08],z:[.12,0,-1],R:1,L:0,l:-.4},
 lift:{p:[.68,1.16,.44],y:[.16,1,-.12],z:[.95,0,.45],R:1,L:0,l:-.4},
 lean:{p:[.5,.86,.62],y:[.1,.96,.3],z:[.8,-.2,.5],R:1,L:1,l:-.18},
 raise:{p:[.74,1.3,.12],y:[.22,.96,-.15],z:[.3,.1,.95],R:1,L:0,l:-.4},
 back:{p:[.66,1.18,.02],y:[.18,.62,-.76],z:[.1,.8,.6],R:1,L:0,l:-.4},
 swing:{p:[.22,.78,.62],y:[-.5,.08,.86],z:[-.8,-.45,-.35],R:1,L:1,l:-.1},
 smash:{p:[.14,.76,.54],y:[.04,-.26,.96],z:[0,-1,-.25],R:1,L:1,l:-.12},
 guard:{p:[.5,.96,.56],y:[1,.04,.03],z:[.02,.85,.5],R:1,L:1,l:-.98},
 sling:{p:[.05,.98,-.62],y:[.55,.83,-.05],z:[-.8,.5,-.2],R:0,L:0,l:-.4}};for(const k in o)for(const q of'pyz')o[k][q]=V(o[k][q]);return o})(),
 BST={swipe:'raise',boulder:'sling',slam:'ready',frost:'plant',guard:'guard',feast:'plant'},DN=new T.Vector3(0,-1,0),FZ=new T.Vector3(0,0,1),qA=new T.Quaternion(),qB=new T.Quaternion(),m4=new T.Matrix4(),v1=new T.Vector3(),v2=new T.Vector3(),v5=new T.Vector3();
const sty=(a,n,sp=10)=>{if(a.scy){a.st=n;a.ss=sp}};
function grip(a,dt){const n=a.st||(a===hero?'plant':a.party?'raise':a.dead?'plant':a===boss?(a.tired?'lean':BST[a.pose]||'ready'):'ready'),t=ST[n],k=1-Math.exp(-dt*(a.st?a.ss:7));
 if(!a.sN)a.sN={p:t.p.clone(),y:t.y.clone(),z:t.z.clone(),R:t.R,L:t.L,l:t.l};const c=a.sN;c.p.lerp(t.p,k);c.y.lerp(t.y,k);c.z.lerp(t.z,k);for(const q of'RLl')c[q]=lerp(c[q],t[q],k);
 const Y=v1.copy(c.y).normalize(),Z=v2.copy(c.z).addScaledVector(Y,-c.z.dot(Y)).normalize(),X=v5.crossVectors(Y,Z);a.scy.quaternion.setFromRotationMatrix(m4.makeBasis(X,Y,Z));a.scy.position.copy(c.p);
 const calm=!a.st&&!a.dead;if(calm&&n==='ready'){a.scy.position.y+=Math.sin(now*2.4+a.ph)*.025;a.scy.quaternion.premultiply(qA.setFromAxisAngle(FZ,Math.sin(now*1.6+a.ph)*.045));}
 if(calm&&a.party){a.scy.position.y+=Math.sin(now*12)*.12}
 // on the character screen he now and then spins it round his hand and plants it again
 if(a===hero&&calm){a.fl=(a.fl===undefined?-1.2:a.fl)+dt;if(a.fl>5.5)a.fl=0;const u=a.fl/1.05;if(u>0&&u<1){const e=ez.io(u);a.scy.quaternion.premultiply(qA.setFromAxisAngle(FZ,-e*Math.PI*2));a.scy.position.y+=Math.sin(u*Math.PI)*.42;a.scy.position.z+=Math.sin(u*Math.PI)*.22;a.fd=1}else if(a.fd&&u>=1){a.fd=0;burst(new T.Vector3(.72,.08,.5),16,2.4,.09);shock(new T.Vector3(.72,.08,.5),1,'#ff3a4a',true);kick(.07);to(a.p,{sq:.1},.06).then(()=>to(a.p,{sq:0},.3,ez.back))}}
 // hands follow the shaft
 for(const[m,w,off]of[[a.R,c.R,0],[a.L,c.L,c.l]]){if(w<.02){m.scale.y=1;continue}v1.set(0,off,0).applyQuaternion(a.scy.quaternion).add(a.scy.position).sub(m.position);const L=v1.length();qB.setFromUnitVectors(DN,v1.divideScalar(L));m.quaternion.slerp(qB,Math.min(1,w));m.scale.y=lerp(1,cl(L/.45,.85,1.65),w)}}
function foot(a,c,s){for(const x of[-1,1]){const f=S(mat(c),[x*.24,.1,.09],[.18*s,.12,.25*s]);a.f.add(f)}}
const iceBox=new T.MeshPhysicalMaterial({color:'#9fe4ff',transparent:true,opacity:.5,roughness:.06,clearcoat:1,emissive:'#3fb4e8',emissiveIntensity:.3,depthWrite:false});
const legO=new T.MeshBasicMaterial({color:'#201c30'}),white=new T.MeshBasicMaterial({color:'#fff'});
function avatar(ci,seat){
 const c=CH[ci],a={ci,seat,f:new T.Group(),g:new T.Group(),b:new T.Group(),t:new T.Group(),h:new T.Group(),L:new T.Group(),R:new T.Group(),p:{aR:0,aL:0,lean:0,sq:0,hop:0,turn:0,sink:0,sway:0,spin:0},ph:Math.random()*9,home:new T.Vector3(),yaw:0,fort:.16,ammo:-1};
 const bm=mat(c.b),hm=mat(c.hd||c.b),sm=mat(SEAT[seat]);let stops=[];if(ci===10){stops=dragon(a);for(const q of[a.L,a.R])stops.push(q)}else{
 a.t.add(S(bm,[0,.6,0],[.55,.58,.5]));a.h.position.y=1.32;a.h.add(S(hm,[0,0,0],[.5,.47,.46]));
 for(const[m,s]of[[a.L,-1],[a.R,1]]){m.position.set(s*.5,.86,0);m.add(mesh(G.cap,bm,[0,-.2,0],[.24,.24,.24]),S(sm,[0,-.44,0],[.16,.17,.16]));a.t.add(m)}
 a.eyes=new T.Group();a.shut=new T.Group();a.shut.visible=false;
 for(const s of[-1,1]){const x=s*.175;a.eyes.add(S(legO,[x,.07,.445],[.068,.092,.04]),S(white,[x+.024,.105,.482],.024));for(const r of[-.75,.75])a.shut.add(mesh(G.cap,legO,[x,.07,.47],[.04,.1,.04],[0,0,r]));a.eyes.add(mesh(G.cap,mat(ci===1||ci===5||ci===9?'#4a4560':'#3a2430'),[x,.23,.425],[.035,.06,.035],[0,0,1.57+s*.24]))}
 if(ci===8||ci===11||ci===12||ci===13)a.eyes.clear();if(ci===13)a.shut.position.set(0,.09,-.09);if(ci===12)a.shut.position.set(0,-.02,.05);if(ci===11){a.shut.position.set(0,-.03,.085);a.shut.scale.set(1.1,1.25,1)}a.eyes.traverse(o=>o.castShadow=false);a.h.add(a.eyes,a.shut);c.f(a);
 if(ci!==8)a.t.add(mesh(G.t,sm,[0,1,0],[.36,.36,.5],[1.57,0,0]),mesh(G.cap,sm,[.2,.76,.46],[.17,.22,.1],[-.25,0,.12]),mesh(G.cap,sm,[.02,.8,.48],[.15,.16,.1],[-.2,0,-.25]))}
 a.splat=new T.Group();for(const[x,y,s]of[[0,0,.2],[.17,.1,.12],[-.16,.08,.13],[.05,-.17,.12],[-.1,-.12,.09]])a.splat.add(S(snowM,[x,y,.42],[s,s,.1]));a.splat.visible=false;a.h.add(a.splat);
 a.b.add(a.t,a.h);a.g.add(a.b,a.f);sc.add(a.g);a.b.traverse(o=>{if(o.isMesh)o.userData.m=1});
 // fort, ammo, ground ring, burial mound
 a.w=new T.Group();for(let r=0;r<3;r++)for(let i=0;i<(r%2?4:5);i++){const n=r%2?4:5,t=(i-(n-1)/2)*.36;a.w.add(mesh(new T.CapsuleGeometry(.5,1,4,10),snowM,[Math.sin(t)*1.05,.2+r*.36,Math.cos(t)*1.05],[.36,.21,.42],[0,t,1.57]))}
 a.am=new T.Group();for(const[x,y,z]of[[0,0,0],[.27,0,.05],[.13,0,.27],[.13,.21,.1],[.4,0,.27],[.29,.21,.2]])a.am.add(S(snowM,[x,y+.13,z],.145));a.am.position.set(.72,0,.1);
 a.ring=mesh(new T.RingGeometry(.72,.86,48),new T.MeshBasicMaterial({color:SEAT[seat],transparent:true,opacity:.85,depthWrite:false}),[0,.04,0],[1,1,1],[-1.57,0,0],false);
 a.aim=new T.Group();for(let i=0;i<4;i++){const m=mesh(new T.RingGeometry(.98,1.16,12,1,i*1.571+.25,1.07),new T.MeshBasicMaterial({color:'#ff2442',transparent:true,depthWrite:false,side:T.DoubleSide}),[0,0,0],[1,1,1],[0,0,0],false);a.aim.add(m)}a.aim.rotation.x=-1.57;a.aim.position.y=.07;a.aim.visible=false;
 a.mound=new T.Group();for(const[x,z,s,h]of[[0,0,.8,.62],[.5,.28,.45,.4],[-.52,.22,.45,.38],[.1,.55,.45,.36],[-.2,-.45,.5,.4],[.45,-.35,.4,.36]])a.mound.add(S(snowM,[x,0,z],[s,h,s]));a.mound.scale.setScalar(.001);a.mound.visible=false;
 a.sh=mesh(new T.CylinderGeometry(.85,.85,.09,6),new T.MeshPhysicalMaterial({color:'#aee9ff',transparent:true,opacity:.6,roughness:.05,clearcoat:1,emissive:'#4fc3f0',emissiveIntensity:.35}),[0,.95,1],[1,1,1],[1.57,0,0],false);a.sh.visible=false;
 a.ice=mesh(G.b,iceBox,[0,.98,.02],[1.5,2,1.35],[0,.12,0],false);a.ice.add(mesh(G.b,snowM,[0,.51,0],[1.04,.07,1.04],[0,0,0],false));a.ice.visible=false;
 a.warn=new T.Group();a.warn.add(mesh(new T.CircleGeometry(1.05,40),new T.MeshBasicMaterial({color:'#ff1f3a',transparent:true,opacity:.35,depthWrite:false}),[0,0,0],[1,1,1],[0,0,0],false),mesh(new T.RingGeometry(1,1.13,40),new T.MeshBasicMaterial({color:'#ff1f3a',transparent:true,opacity:.95,depthWrite:false}),[0,0,.005],[1,1,1],[0,0,0],false));a.warn.rotation.x=-1.57;a.warn.position.y=.055;a.warn.visible=false;
 a.g.add(a.w,a.am,a.ring,a.aim,a.mound,a.sh,a.ice,a.warn);
 weld(a.L);weld(a.R,true,a.kat?[a.kat]:[]);if(a.kat)weld(a.kat);weld(a.t,true,[a.L,a.R,...stops]);weld(a.h,true,[a.splat,...(a.jaw?[a.jaw]:[]),...stops]);if(a.jaw&&!a.dr)weld(a.jaw);if(a.dr){a.splat.scale.setScalar(.001);shellOf(a)}weld(a.f);weld(a.w);a.mound.scale.setScalar(1);weld(a.mound);a.mound.scale.setScalar(.001);a.am.children.forEach(c=>c.add(ink(c.geometry)));
 if(ci===8){a.scy=scythe();a.t.add(a.scy)}
 a.sp={x:0,vx:0,z:0,vz:0,y:0,vy:0};a.look=0;return a}
// ---- tweens on the game clock
let now=0,tws=[],scale=1;
function tw(d,f,e=ez.io){return new Promise(r=>{tws.push({t:0,d,f,e,r});f(0)})}
const wait=d=>tw(d,()=>{});
const to=(a,o,d,e=ez.io)=>{const s={};for(const k in o)s[k]=a[k];return tw(d,t=>{for(const k in o)a[k]=lerp(s[k],o[k],t)},e)};
// ---- camera
const view={p:new T.Vector3(0,3,10),l:new T.Vector3(0,1,0),off:0},goal={p:new T.Vector3(0,3,10),l:new T.Vector3(0,1,0),off:0};let shake=0,orbit=null,box={top:0,bottom:0},mode='menu',Wd=1,Hd=1,mb={t:200,b:460},wb={t:150,b:400};
function fit(){
 const a=Wd/Hd,pit=a<.8?.72:a<1.4?.6:.5,pts=[];const list=avs.length?avs:[];
 for(const v of list)for(const x of[-.95,.95])for(const y of[0,2.65])pts.push(new T.Vector3(v.home.x+x*v.s,y*v.s,v.home.z));
 const c=cam.clone();c.clearViewOffset();c.aspect=a;c.updateProjectionMatrix();const H=Hd-box.top-box.bottom,q=new T.Vector3();let d=9,mid=0;
 for(;d<48;d+=.25){c.position.set(0,Math.sin(pit)*d+.7,Math.cos(pit)*d);c.lookAt(0,.7,0);c.updateMatrixWorld();let x0=1e9,x1=-1e9,y0=1e9,y1=-1e9;
  for(const p of pts){q.copy(p).project(c);const x=(q.x+1)/2*Wd,y=(1-q.y)/2*Hd;x0=Math.min(x0,x);x1=Math.max(x1,x);y0=Math.min(y0,y);y1=Math.max(y1,y)}
  mid=(y0+y1)/2;if(x0>=4&&x1<=Wd-4&&y1-y0<=H*(boss&&Hd<480?1.3:1))break}
 goal.p.copy(c.position);goal.l.set(0,.7,0);goal.off=mid-(box.top+H/2)}
function shot(n){mode=n;orbit=null;if(n==='menu'){const w=Wd>Hd,H=w?Hd*.62:Math.max(150,mb.b-mb.t),d=(hero&&(hero.ci===8||hero.ci===12||hero.ci===4)?2.95:hero&&hero.ci===11?2.8:2.62)*Hd/(2*Math.tan(cam.fov*Math.PI/360)*H);goal.p.set(w?-1.25*d/6.5:0,1.9,d);goal.l.set(w?-1.25*d/6.5:0,1.12,0);goal.off=Hd/2-(w?Hd*.56:(mb.t+mb.b)/2)}else if(n==='arena')fit()}
function size(){Wd=innerWidth;Hd=innerHeight;R.setPixelRatio(Math.min(devicePixelRatio||1,2)*q);R.setSize(Wd,Hd,false);cam.aspect=Wd/Hd;if(mode!=='win')shot(mode)}
let q=1;addEventListener('resize',size);
// ---- players
let avs=[],hero=null,mine='';const by=id=>avs.find(a=>a.id===id);
// also drops every running animation, so leaving mid-round can't leak into the next match
function clear(){auraFor(-1);cineK=0;fire.intensity=0;hemi.intensity=.6;tws=[];scale=1;freeze=0;gust=0;foc.k=0;for(const g of[...stars,...rings,...claws])g.visible=false;tmp.children.slice().forEach(o=>{tmp.remove(o);if(o.isSprite)o.material.dispose()});avs.forEach(a=>{if(a.ride){sc.remove(a.ride.g);scrap(a.ride.n.g);rid(a.ride.g);a.ride=null}scrap(a.g)});avs=[]}
const auras={4:['#ffd76a','#ff4a4a','#ffe08a',1,.86,.45,1,.3,.3],8:['#ffb52e','#ffb01a','#ffc62e',1,.62,.05,1,.72,.12],12:['#a560ff','#9a4dff','#c08bff',.62,.24,1,.72,.42,1]},auraOf={};for(const k in auras){const aura=auraOf[k]=new T.Group(),K=auras[k],g=(n,r,w)=>{const p=[],c=[];for(let i=0;i<n;i++){const a=i/n*6.283,b=a+w,q=r*(i%2?.72:1);p.push(0,0,0,Math.cos(a)*q,Math.sin(a)*q,0,Math.cos(b)*q,Math.sin(b)*q,0);c.push(K[3],K[4],K[5],.95,K[6],K[7],K[8],0,K[6],K[7],K[8],0)}const o=new T.BufferGeometry();o.setAttribute('position',new T.Float32BufferAttribute(p,3));o.setAttribute('color',new T.Float32BufferAttribute(c,4));return new T.Mesh(o,new T.MeshBasicMaterial({vertexColors:true,transparent:true,opacity:.9,depthWrite:false,side:T.DoubleSide,fog:false,toneMapped:false}))};
 aura.r1=g(14,3.4,.2);aura.r2=g(10,2.7,.26);aura.r1.position.set(0,1.25,-1.3);aura.r2.position.set(0,1.25,-1.2);aura.gl=glow(K[0],5.2,[0,1.25,-1],.75);aura.gl.material.blending=T.NormalBlending;aura.gl.material.toneMapped=false;aura.gl.material.color.set(K[1]);aura.ft=glow(K[0],3.6,[0,.1,-.4],.55);aura.ft.material.blending=T.NormalBlending;aura.ring=mesh(new T.RingGeometry(.98,1.12,56),new T.MeshBasicMaterial({color:K[2],transparent:true,opacity:.95,depthWrite:false,toneMapped:false}),[0,.075,0],[1,1,1],[-1.57,0,0],false);aura.ring2=mesh(new T.RingGeometry(1.2,1.25,56),aura.ring.material,[0,.075,0],[1,1,1],[-1.57,0,0],false);aura.add(aura.r1,aura.r2,aura.gl,aura.ft,aura.ring,aura.ring2);aura.visible=false;sc.add(aura)}
const auraFor=ci=>{for(const k in auraOf)auraOf[k].visible=+k===ci};
const fire=new T.PointLight('#ff4a1a',0,11,1.6);sc.add(fire);let cineK=0;
function heroPop(){if(!hero)return;const pu=hero.ci===12;burst(new T.Vector3(0,1.2,.3),90,6,.13,pu?['#b46bff','#fff','#9fe4ff']:['#ffc62e','#fff3c4','#ff9a1a']);for(let i=0;i<3;i++)wait(i*.12).then(()=>shock(new T.Vector3(0,.1,0),3+i*1.5,pu?'#b46bff':'#ffc62e',true));kick(.35);to(hero.p,{hop:.7,aR:-2.9,aL:-2.9},.22,ez.out).then(()=>to(hero.p,{hop:0},.2,ez.in)).then(()=>wait(.8)).then(()=>hero&&to(hero.p,{aR:0,aL:0},.4))}
function setHero(ci,seat=0){auraFor(ci);if(hero)scrap(hero.g);hero=avatar(ci,seat);hero.w.visible=hero.ring.visible=false;setAmmo(hero,3,true);hero.p.hop=0;tw(.5,t=>hero.g.scale.setScalar(.6+.4*t),ez.back);to(hero.p,{aR:-2.7},.25).then(()=>wait(.5)).then(()=>hero&&to(hero.p,{aR:0},.4))}
// a small picture of each character for the select screen, taken once in an empty spot far behind the scenery
const pics={};function portrait(ci){if(pics[ci])return pics[ci];const a=avatar(ci,ci===8?8:0),k=ci===8,ow=ci===11,sg=ci===12,nk=ci===4,pr=R.getPixelRatio(),s=Math.min(256/pr,Wd,Hd),c=new T.PerspectiveCamera(26,1,.1,60),au=R.shadowMap.autoUpdate,o=document.createElement('canvas');
 a.g.position.set(0,0,-400);a.g.rotation.y=.28;a.w.visible=a.ring.visible=a.am.visible=false;if(a.scy)a.scy.visible=false;if(a.kat)a.kat.visible=false;a.p.aR=0;a.R.rotation.z=.24;a.L.rotation.z=-.24;a.h.rotation.y=-.12;const y=nk?1.34:sg?1.32:k?1.42:ow?1.36:ci===9?1.44:1.3,d=nk?4.5:sg?4.5:k?4.7:ow?4.3:ci===9?4.5:3.9;c.position.set(0,y+.12,-400+d);c.lookAt(0,y,-400);c.updateMatrixWorld();
 R.shadowMap.autoUpdate=false;R.setClearColor(nk?'#d8a63a':k?'#9a5f24':sg?'#7d52d6':'#a9c6f7',1);R.setViewport(0,0,s,s);R.setScissor(0,0,s,s);R.setScissorTest(true);R.render(sc,c);o.width=o.height=256;o.getContext('2d').drawImage(cv,0,cv.height-Math.floor(s*pr),Math.floor(s*pr),Math.floor(s*pr),0,0,256,256);
 R.setScissorTest(false);R.setViewport(0,0,Wd,Hd);R.setClearColor('#000',1);R.shadowMap.autoUpdate=au;scrap(a.g);return pics[ci]=o.toDataURL('image/jpeg',.9)}
let boss=null;
function setup(all,me,teams,isBoss){const players=all.filter(p=>!p.boss),bp=all.find(p=>p.boss);boss=null;if(hero){scrap(hero.g);hero=null}clear();giftOff();melt=false;CT=bp&&bp.char===10?C2:C1;storm(!!isBoss,true);mine=me;const n=players.length,mi=Math.max(0,players.findIndex(p=>p.id===me)),wide=innerWidth/innerHeight>1,k=(n-2)*.17,rx=((wide?4.1:2.2)+k*(wide?1.5:1))*(isBoss?1.1:1),rz=(wide?2.9:3.5)+k*(wide?1:1.7);
 // in teams, the viewer's side takes the near half of the ring
 const slot=players.map((_,i)=>(i-mi+n)%n);if(isBoss)[...players.keys()].sort((a,b)=>(a!==mi)-(b!==mi)||a-b).forEach((v,i)=>slot[v]=(i%2?1:-1)*Math.ceil(i/2));else if(teams){const mt=players[mi].team,al=[mi,...players.keys()].filter((v,i,a)=>a.indexOf(v)===i&&players[v].team===mt),near=al.map((_,i)=>i%2?(i+1)/2:(n-i/2)%n),rest=[...Array(n).keys()].filter(k=>!near.includes(k));al.forEach((v,i)=>slot[v]=near[i]);[...players.keys()].filter(v=>players[v].team!==mt).sort((a,b)=>players[a].team-players[b].team).forEach((v,i)=>slot[v]=rest[i])}
 players.forEach((p,i)=>{const near=i===mi,a=avatar(p.char,teams&&!isBoss?p.team:i);a.id=p.id;a.s=((wide?1.12:1.3)-Math.max(0,n-5)*.05)*(p.char===8?1.12:p.char===4?1.09:p.char===12?1.06:1);const t=Math.PI/2+(isBoss?slot[i]*Math.min(.9,1.95/Math.max(1,Math.ceil((n-1)/2))):slot[i]/n*Math.PI*2);a.home.set(Math.cos(t)*rx,0,Math.sin(t)*rz);if(isBoss)a.home.z+=.5;else if(n===2&&!wide)a.home.x=(i===mi?-.9:.9);a.g.position.copy(a.home);a.yaw=Math.atan2(-a.home.x,-a.home.z);a.g.rotation.y=a.yaw;
  // rivals near the far side turn a little toward the camera so faces read
  if(!near)a.yaw=lerpA(a.yaw,0,.35);else a.yaw=lerpA(a.yaw,.9,.3);avs.push(a);setAmmo(a,p.ammo??1,true);a.g.scale.setScalar(.01);wait(.12*i).then(()=>tw(.5,t=>a.g.scale.setScalar(Math.max(.01,t*a.s)),ez.back));if(p.alive===false)bury(a,true);if(p.frozen)a.ice.visible=true});
 if(bp){const a=boss=avatar(bp.char===10?10:8,8);a.id=bp.id;a.s=wide?2:2.15;a.home.set(0,0,-rz-(wide?1:1.3));a.g.position.copy(a.home);a.yaw=0;a.w.visible=false;a.noFort=true;a.ring.visible=false;avs.push(a);setAmmo(a,0,true);if(bp.alive===false)bury(a,true);a.g.scale.setScalar(a.s);a.g.position.y=0;a.drop=14;if(a.dr){a.home.z-=wide?.2:.5;a.g.position.copy(a.home);if(!a.dead)arrive(a);else{a.drop=0;a.fx=1}}else wait(.7).then(()=>tw(.55,t=>a.drop=14*(1-t),ez.in)).then(()=>{a.drop=0;kick(.6);for(let i=0;i<3;i++)shock(new T.Vector3(a.home.x,.1,a.home.z),4+i*2.5,i?'#fff':'#ff8a5a',true);burst(new T.Vector3(a.home.x,.3,a.home.z),90,8,.24);to(a.p,{sq:.35},.08).then(()=>to(a.p,{sq:0,aR:-2.7,aL:-2.7},.3,ez.back)).then(()=>wait(.7)).then(()=>to(a.p,{aR:0,aL:0},.4))})}shot('arena')}
const lerpA=(a,b,t)=>{let d=(b-a)%(Math.PI*2);if(d>Math.PI)d-=Math.PI*2;if(d<-Math.PI)d+=Math.PI*2;return a+d*t};
function setAmmo(a,n,now){if(a.ammo===n)return;a.am.children.forEach((c,i)=>{const on=i<n;if(on&&!(i<a.ammo)&&!now){c.visible=true;tw(.3,t=>c.scale.setScalar(.145*Math.max(.01,t)),ez.back)}else{c.visible=on;c.scale.setScalar(.145)}});a.ammo=n}
function unbury(a){a.dead=false;a.fort=melt?-.5:.16;a.shut.visible=false;a.eyes.visible=true;a.am.visible=a.ring.visible=true;const s=a.p.sink;tw(.45,t=>{a.p.sink=s*(1-t);a.mound.scale.setScalar(Math.max(.01,1-t));if(t>=1)a.mound.visible=false},ez.back);to(a.p,{aR:-2.8,aL:-2.8},.2).then(()=>wait(.5)).then(()=>to(a.p,{aR:0,aL:0},.3))}
function bury(a,now){a.dead=true;a.shut.visible=true;a.eyes.visible=false;a.mound.visible=true;a.am.visible=false;a.aim.visible=false;a.ring.visible=false;a.fort=-.5;if(a.dr){a.up=false;a.fx=1;a.ds=null;a.shell.on=false;const d0=a.drop||0;tw(.35,t=>a.drop=d0*(1-t),ez.in)}const s=t=>{a.p.sink=(a.dr?-1.02:-.98)*t;a.mound.scale.setScalar(Math.max(.01,t*(a.dr?1.55:1)))};if(now)s(1);else tw(.5,s,ez.back)}
const head=a=>new T.Vector3(a.g.position.x,(1.25+a.p.sink)*(a.s||1)+(a.dr?a.drop||0:0),a.g.position.z),yawTo=(a,b)=>Math.atan2(b.x-a.x,b.z-a.z);
// ---- gift in the middle
let gf=null,beam=null;
function giftOff(){if(gf){scrap(gf);gf=null}if(beam){sc.remove(beam);beam.material.dispose();beam=null}}
function dropGift(){giftOff();gf=gift2('#e5344b','#ffd24a');beam=glow('#ffd98a',4.2,[0,1,0],0);sc.add(gf,beam);const g=gf;return tw(.75,t=>{g.position.y=9*(1-t);g.rotation.y=t*5;beam&&(beam.material.opacity=.28*t)},ez.in).then(()=>{burst(new T.Vector3(0,.2,0),26,3.2,.13);shock(new T.Vector3(0,.1,0),2.4,'#ffe9b8',true);kick(.12);return tw(.35,t=>g.scale.set(1+.25*Math.sin(t*9.4)*(1-t),1-.3*Math.sin(t*9.4)*(1-t),1+.25*Math.sin(t*9.4)*(1-t)),ez.lin)})}
const kick=n=>{shake=Math.max(shake,reduce?n*.2:n)},reduce=matchMedia('(prefers-reduced-motion:reduce)').matches;
// ---- storm look for sudden death
let stm=0,melt=false;const C0={a:'#ffc9a3',b:'#e79ab0',c:'#6f8fd6',f:'#dfa9bb',s:'#ffd6a8'},C1={a:'#9fb3d9',b:'#6d83b8',c:'#3b4a80',f:'#93a6cf',s:'#cfe0ff'},C2={a:'#79c8dc',b:'#345f9e',c:'#0f1a47',f:'#6d9ccb',s:'#cfeaff'};let CT=C1;
function storm(on,now){const s=stm,e=on?1:0;const f=t=>{stm=lerp(s,e,t);const m=(k,o)=>o.set(C0[k]).lerp(new T.Color(CT[k]),stm);m('a',skyU.a.value);m('b',skyU.b.value);m('c',skyU.c.value);m('f',sc.fog.color);m('s',sun.color);skyU.g.value=1-stm*.8;skyU.n.value=CT===C2?stm:0;icy.visible=CT===C2&&stm>.1;sun.intensity=2.35-stm*.9;sc.children.forEach(o=>{if(o.name==='mt')o.material.color.set('#fff').lerp(new T.Color('#7f8fc4'),stm)})};now?f(1):tw(1.6,f)}
// ---- one snowball flight
const ballM=mat('#ffffff',{roughness:.7}),vA=new T.Vector3(),streaks=[];
function fly(from,toP,g,d){const rad=g?.55:.2,b=new T.Group(),m=S(ballM,[0,0,0],1);m.add(ink(m.geometry));b.add(m);tmp.add(b);const h=(g?1.3:.85)+from.distanceTo(toP)*.12,tr=[];for(let i=0;i<7;i++){const q=glow('#ffffff',.1,[from.x,from.y,from.z],0);q.material.blending=T.NormalBlending;tmp.add(q);tr.push(q)}
 const at=(t,o)=>{o.lerpVectors(from,toP,t);o.y+=Math.sin(t*Math.PI)*h;return o};let last=0;
 return tw(d,t=>{at(t,b.position);b.lookAt(at(Math.min(1.02,t+.03),vA));const st=g?1.08:1.3;m.scale.set(rad/Math.sqrt(st),rad/Math.sqrt(st),rad*st);
  tr.forEach((q,i)=>{const u=Math.max(0,t-(i+1)*.028);at(u,q.position);q.scale.setScalar(rad*2.5*(1-i/8));q.material.opacity=t>.03?.5*(1-i/7):0});if(t-last>.13){last=t;burst(b.position,g?3:1,.5,g?.1:.05,null,.3,3)}},ez.lin).then(()=>{tmp.remove(b);tr.forEach(q=>{tmp.remove(q);q.material.dispose()})})}
function hitFx(a,g,h,c,z=1){const p=head(a);p.z+=.2;burst(p,g?54:26,g?6:4,g?.2:.13);shock(p,g?2.8:1.7);star(p.clone().add(vA.subVectors(cam.position,p).normalize().multiplyScalar(.8)),(g?1.5:.95)*z,c||(g?'#ff8a3c':'#ffd24a'));kick(g?.3:.12);stop(g?95:55);punch=Math.max(punch,g?1:.5);a.splat.visible=true;a.shut.visible=true;a.eyes.visible=false;
 a.p.sway=1;to(a.p,{lean:g?-.8:-.55,sq:.3},.07,ez.out).then(()=>to(a.p,{lean:.12,sq:-.12},.16)).then(()=>to(a.p,{lean:0,sq:0},.34,ez.back));tw(.7,t=>a.p.sway=1-t);
 wait(1).then(()=>{if(!a.dead){a.splat.visible=false;a.shut.visible=false;a.eyes.visible=true}});h()}
// Night eyes: his eyes light up and his head turns all the way round, sweeping a beam over everyone
const beamG=(()=>{const g=new T.ConeGeometry(1,1,30,1,true);g.translate(0,-.5,0);const c=[];for(let i=0;i<g.attributes.position.count;i++)c.push(1,.68,.1,g.attributes.position.getY(i)>-.5?.5:0);g.setAttribute('color',new T.Float32BufferAttribute(c,4));return g})();keepG.add(beamG);
const beamM=new T.MeshBasicMaterial({vertexColors:true,transparent:true,depthWrite:false,side:T.FrontSide,fog:false,toneMapped:false});
async function gaze(a,sfx,zoom){if(!a||a.dead||!a.glo)return;const b=new T.Mesh(beamG,beamM),D=new T.Vector3(),dn=new T.Vector3(0,-1,0),hit=new Set();sfx('hoot');if(zoom&&!reduce)focus(head(a),.18,1.3);
 to(a.p,{sq:.13,lean:.08,aR:-.5,aL:-.5},.2,ez.back);await wait(.18);a.glo.visible=true;const e=head(a);e.y+=.1*a.s;burst(e,16,2.4,.08,['#ffb21c','#fff3c4']);shock(e,1.5,'#ffc23a');tmp.add(b);
 const far=Math.max(...avs.filter(v=>v!==a).map(v=>v.home.distanceTo(a.home)))+.8,others=avs.filter(v=>v!==a&&!v.dead).map(v=>[v,((yawTo(a.home,v.home)-a.yaw)%6.283+6.283)%6.283]);
 await tw(1.35,t=>{const q=t*6.283,y=a.yaw+q;a.p.owl=q;D.set(Math.sin(y),-.16,Math.cos(y)).normalize();b.position.copy(e).addScaledVector(D,.3*a.s);b.quaternion.setFromUnitVectors(dn,D);const k=Math.min(1,t*8,(1-t)*8);b.scale.set(.85*k+.01,far*k+.01,.6*k+.01);
  for(const[v,w]of others)if(q>=w&&!hit.has(v)){hit.add(v);shock(new T.Vector3(v.home.x,.09,v.home.z),1.7*v.s,'#ffc23a',true);sfx('tick')}},t=>t<.5?2*t*t:1-(-2*t+2)**2/2);
 a.p.owl=0;tmp.remove(b);to(a.p,{sq:0,lean:0,aR:0,aL:0},.25,ez.back)}
const gazeOff=()=>avs.forEach(a=>{if(a.glo)a.glo.visible=false});
// plays one resolved round. cb.on(kind,data) lets the interface react in sync
// A round plays in phases, one after another: guards up, the legendary cutscene, powers, quiet moves, throws, the boss, knockouts, presents and rescues
const s0F=a=>head(a);
async function play(res,after,cb){
 const A=res.acts,E=res.events,all=k=>E.filter(e=>e.e===k),one=k=>E.find(e=>e.e===k),balls=all('ball'),ko=one('ko'),blz=all('blizzard'),item=one('item'),bump=one('bump'),drop=one('drop'),bs=one('boss'),digs=all('dig'),toss=all('pass'),pows=all('power'),st=id=>after.players.find(p=>p.id===id);
 const face=(a,v)=>lerpA(0,yawTo(a.home,v.home)-a.yaw,1),hold=(a,s)=>{if(a.scy&&a!==boss)sty(a,s,11)};
 avs.forEach(a=>{a.aim.visible=false;a.look=0});if(boss&&boss.dr&&boss.shell.on){const o=cb;cb={on(k,d){o.on(k==='hit'&&d.id==='boss'?'shell':k,d)}}}cb.on('reveal',res);
 const done=ids=>cb.on('done',ids);
 const cut=async(L,t)=>{cb.on('cut',L);const u=by(L[0].by);focus(head(u),.3,.5);for(const e of L){const a=by(e.by);to(a.p,{aR:-2.9,aL:-2.9,hop:.35},.18,ez.out).then(()=>to(a.p,{aR:0,aL:0,hop:0},.25));shock(new T.Vector3(a.g.position.x,.1,a.g.position.z),2.4,'#ffd24a',true);burst(head(a),16,3.5,.09,['#ffd24a','#fff'])}await wait(t)};
 // the owl looks before anyone moves, unless a person already did it while picking
 const ey=pows.filter(e=>e.k==='eyes'&&!e.pre);if(ey.length){await cut(ey,.75);cb.on('night',true);await Promise.all(ey.map(e=>gaze(by(e.by),k=>cb.on('sfx',k),true)));await wait(.2);cb.on('night',false)}gazeOff();
 // 1. guards go up
 let up=0;for(const a of avs){let x=A[a.id];if(!x)continue;if(x.was&&x.was.t!=='power')x=x.was;
  if(x.t==='block'||x.t==='mirror'){up=1;hold(a,'guard')}
  if(x.t==='block'){to(a,{fort:1},.28,ez.back);to(a.p,{sq:.24,lean:.12},.25);burst(new T.Vector3(a.home.x,.2,a.home.z),10,2,.1);up=2}
  if(x.t==='mirror'){a.sh.visible=true;tw(.35,t=>a.sh.scale.setScalar(Math.max(.01,t)),ez.back);to(a.p,{aR:-1.5,aL:-1.5},.25);cb.on('sfx','ice')}}
 if(up>1)cb.on('sfx','fort');await wait(up?.4:.2);
 // the snow bunny leaves a stand-in and ducks into the snow behind it, ears showing
 const dcy=pows.filter(e=>e.k==='decoy'),dec=[];if(dcy.length){if(!pows.some(e=>e.k==='wrath'))await cut(dcy,.8);await Promise.all(dcy.map(async e=>{const a=by(e.by),h=a.home,o=h.clone().setY(0).normalize(),d=decoy(a.s),side=new T.Vector3(o.z,0,-o.x).multiplyScalar(h.x>.4?-.95*a.s:.95*a.s);d.position.copy(h);d.rotation.y=a.yaw;tmp.add(d);a.dec=d;dec.push(a);cb.on('sfx','whoosh');burst(new T.Vector3(h.x,.7,h.z),44,4,.17);a.run=h.clone().add(side).addScaledVector(o,.25);tw(.32,t=>{a.g.position.lerpVectors(h,a.run,t);a.p.hop=Math.sin(t*Math.PI)*.7;d.scale.setScalar(a.s*Math.max(.01,ez.back(t)))}).then(()=>{burst(new T.Vector3(a.run.x,.1,a.run.z),18,2.6,.12);return to(a.p,{sink:-.74},.2)});a.am.visible=a.ring.visible=false;await wait(.6)}))}
 // sliders dodge at the moment the first attack reaches them
 let sl=pows.filter(e=>e.k==='slide').map(e=>by(e.by));const slide=()=>{const q=sl;sl=[];if(!q.length)return;cb.on('sfx','whoosh');for(const a of q){const P0=a.home,dir=P0.x>.5?-1:1;tw(1.15,t=>{const q=Math.sin(t*Math.PI);a.g.position.x=P0.x+dir*q*1.15;a.p.turn=t*Math.PI*2*dir;a.p.lean=q*1.15;if(Math.random()<.5)burst(new T.Vector3(a.g.position.x,.15,a.g.position.z),2,1.6,.09)},ez.io).then(()=>{a.p.turn=a.p.lean=0;setAmmo(a,Math.min(6,a.ammo+1))})}};
 const fall=async k=>{cb.on('ko',k);for(const id of k.ids){const a=by(id);a.ice.visible=false;a.sh.visible=false;bury(a);burst(new T.Vector3(a.g.position.x,.4,a.g.position.z),50,5,.2);shock(new T.Vector3(a.home.x,.08,a.home.z),2.6,'#fff',true)}kick(.3);await wait(.7)};
 // 2. the legendary move, alone on stage. Its knockouts land before anyone else moves
 const wr=pows.filter(e=>e.k==='wrath');
 for(let i=0;i<wr.length;i++)await wrath(wr[i],cb,i>0,slide);
 if(wr.length){done(wr.map(e=>e.by));const g=wr[wr.length-1].ko;if(g){await fall({ids:g,list:true});await wait(.35)}const h=avs.filter(a=>A[a.id]&&A[a.id].t==='hold'&&A[a.id].was.to).map(a=>a.id);if(h.length&&!after.over){cb.on('hold',h);await wait(.55)}}
 // 3. the other powers. Self-help together, then each one with a target takes its turn
 const run=async e=>{const a=by(e.by),v=e.to&&by(e.to),P0=a.home,up=c=>new T.Vector3(a.g.position.x,c,a.g.position.z);
  if(e.k==='patch'){for(let i=0;i<3;i++){burst(up(.3+i*.5),12,1.6,.12,['#fff','#b6ffd6']);shock(up(.1),1.6+i*.5,'#8dffbb',true);await wait(.13)}to(a.p,{sq:-.25},.12).then(()=>to(a.p,{sq:0},.4,ez.back));cb.on('heal',e)}
  if(e.k==='gift'){const g=gift2('#22b573','#ffd24a');tmp.add(g);await tw(.5,t=>g.position.set(P0.x,7*(1-t)+1.2,P0.z+.9*a.s),ez.in);tmp.remove(g);burst(g.position,44,5,.13,['#ffd24a','#fff','#22b573']);shock(g.position.clone(),2.2,'#ffd24a');kick(.12);cb.on('item',{id:e.by,k:e.item});to(a.p,{hop:.5},.18,ez.out).then(()=>to(a.p,{hop:0},.2,ez.in));await wait(.5)}
  if(e.k==='steal'){to(a.p,{turn:lerpA(0,yawTo(P0,v.home)-a.yaw,1),aR:-1.5,aL:-1.5},.2);for(let i=0;i<Math.max(1,e.n);i++){if(e.n){if(v!==boss)setAmmo(v,Math.max(0,v.ammo-1));cb.on('sfx','pick');fly(head(v),head(a),false,.5).then(()=>setAmmo(a,Math.min(6,a.ammo+1)));await wait(.13)}}await wait(.45);to(a.p,{turn:0,aR:0,aL:0},.25);cb.on('stole',e)}
  if(e.k==='rush'){const s=P0.clone(),f=v.home.clone().lerp(s,(1.1*v.s*.8)/Math.max(1.2,s.distanceTo(v.home)));a.run=f;to(a.p,{turn:lerpA(0,yawTo(s,v.home)-a.yaw,1),lean:.75},.14);cb.on('sfx','whoosh');await tw(.42,t=>{a.g.position.lerpVectors(s,f,t);if(Math.random()<.7)burst(up(.15),3,2,.12)},ez.in);if(e.ok){to(v,{fort:-.4},.1);kick(.25);hitFx(v,true,()=>cb.on('hit',{id:v.id,n:e.n,by:a.id}))}else cb.on('dodge',{to:v.id});await wait(.4);to(a.p,{lean:0,turn:0},.25);await tw(.32,t=>{a.g.position.lerpVectors(f,s,t);a.p.hop=Math.abs(Math.sin(t*9))*.15},ez.io);a.run=null}
  if(e.k==='frenzy')return frenzy(e,cb);if(e.k==='edge')return edge(e,cb);if(e.k==='sleigh')return sleighRide(e,cb,pows.filter(x=>x.k==='sleigh').indexOf(e)>0);
  if(e.k==='hammer'){const f=v.home.clone().sub(P0).setY(0).normalize(),R0=hammer(),sz=1.12*Math.max(a.s,1),L=1.95*sz,T1=new T.Vector3(v.g.position.x,0,v.g.position.z),big=v.s>1.8,hy=e.r==='fort'?.75:big?2.1+(v.dr?v.drop||0:0):1.15*v.s,gp=P0.clone().setY(1.95*a.s).addScaledVector(f,.15),q0=new T.Quaternion(),ax=new T.Vector3().crossVectors(new T.Vector3(0,1,0),f).normalize();
   // aim points the handle: 0 is straight up, 1.6 is level and coming down on the target
   const q1=new T.Quaternion(),side=v.home.x>P0.x+.3?1:-1,aim=(p,th,roll=0)=>{R0.position.copy(p);R0.quaternion.setFromAxisAngle(f,roll*side).multiply(q1.setFromAxisAngle(ax,th)).multiply(q0.setFromUnitVectors(new T.Vector3(0,0,1),f))};
   to(a.p,{turn:lerpA(0,yawTo(P0,v.home)-a.yaw,1),aR:-3,aL:-3,lean:-.22,sq:-.08},.28,ez.back);cb.on('sfx','charge');tmp.add(R0);aim(gp,.1,.95);
   for(let i=0;i<10;i++)wait(i*.05).then(()=>{const c=gp.clone().add(new T.Vector3(rr(-.9,.9),rr(.9,2.6),rr(-.9,.9)));burst(c,3,.5,.12,['#bdf1ff','#fff','#6fd8ff'],.3,-1.5)});
   await tw(.52,t=>{R0.scale.setScalar(Math.max(.01,t*sz));aim(gp,.1-.3*t,1.15-.35*t)},ez.back);shock(R0.localToWorld(new T.Vector3(0,1.75,0)),2.6,'#9ff0ff');cb.on('sfx','ice');await tw(.26,t=>aim(gp,-.2-.3*t,.8+.12*t));
   if(!reduce)focus(head(v),.22,.45);to(a.p,{lean:.5,aR:-1.3,aL:-1.3,sq:.06},.2,ez.in);cb.on('sfx','whoosh');
   const g1=T1.clone().addScaledVector(f,-L*Math.sin(1.62)).setY(hy-L*Math.cos(1.62)),mid=gp.clone().lerp(g1,.5).setY(Math.max(gp.y,g1.y)+1.1),A2=new T.Vector3(),B2=new T.Vector3();
   await tw(.3,t=>{A2.lerpVectors(gp,mid,t);B2.lerpVectors(mid,g1,t);A2.lerp(B2,t);aim(A2,-.5+2.12*t*t,.92*(1-t)**1.5)},ez.in);
   const im=T1.clone().setY(.12),c=T1.clone().setY(hy);cb.on('sfx','hammer');kick(.75);stop(110);punch=1;
   for(let i=0;i<4;i++)wait(i*.05).then(()=>shock(im,3+i*2.1,i%2?'#fff':'#7fe2ff',true));burst(c,54,6.5,.2,['#bdf1ff','#fff','#6fd8ff']);burst(im,46,6,.2);if(!big)frost(im);
   if(e.r==='hit'){to(v,{fort:-.4},.1);hitFx(v,true,()=>cb.on('hit',{id:v.id,n:e.n,by:a.id}));wait(.2).then(()=>freezeFx(v))}
   if(e.r==='fort'){to(v,{fort:-.5},.1);burst(c,50,6,.24);cb.on('broke',{to:v.id})}
   if(e.r==='mirror'){v.sh.visible&&tw(.12,t=>v.sh.scale.setScalar(Math.max(.01,1-t))).then(()=>v.sh.visible=false);burst(c,40,5,.14,['#bff0ff','#fff']);cb.on('block',{to:v.id})}
   if(e.r==='dodge')cb.on('dodge',{to:v.id});
   await wait(.34);const hd=R0.localToWorld(new T.Vector3(0,1.75,0));tmp.remove(R0);burst(hd,60,5.5,.2,['#bdf1ff','#fff','#8fe4ff']);burst(R0.position.clone(),14,3,.12,['#bdf1ff','#c98a5a']);cb.on('sfx','shatter');to(a.p,{turn:0,lean:0,sq:0,aR:0,aL:0},.3);await wait(.45)}};
 const self=pows.filter(e=>e.k==='patch'||e.k==='slide'&&sl.length),aimed=pows.filter(e=>['steal','rush','hammer','edge','sleigh','frenzy'].includes(e.k)),free=pows.filter(e=>e.k==='boulder'||e.k==='double'),T1=aimed.length+self.length>3?.65:.85;
 for(let i=0;i<self.length;i+=3){const L=self.slice(i,i+3);await cut(L,T1);if(!balls.length&&!blz.length&&!bs&&L.some(e=>e.k==='slide')&&sl.length){slide();await wait(1)}await Promise.all(L.map(run));done(L.map(e=>e.by));await wait(.15)}
 for(const e of aimed){if(e.k==='sleigh')cb.on('cue',[e]);else await cut([e],T1);await run(e);done([e.by]);await wait(.1)}
 // 4. quiet moves: packing, passing, walking to the present or to a buried friend
 const grabs=[];let q=0;for(const a of avs){const x=A[a.id];if(!x)continue;
  if(x.t==='frozen'){q=1;a.p.sway=.35;wait(.35).then(()=>{a.p.sway=0;a.ice.visible=false;burst(head(a),26,4,.14,['#bdeeff','#fff']);cb.on('sfx','ice')})}
  if(x.t==='load'||x.t==='pass')hold(a,'plant');if(x.t==='grab'||x.t==='dig')hold(a,'sling');
  if(x.t==='load'){to(a.p,{lean:.75,aR:-.5,aL:-.5},.25).then(()=>{burst(new T.Vector3(a.home.x,.15,a.home.z),8,1.6,.09);return wait(.15)}).then(()=>to(a.p,{lean:0,aR:0,aL:0},.3)).then(()=>setAmmo(a,Math.min(6,a.ammo+1)))}
  if(x.t==='dig'){const v=by(x.to),s=a.home.clone(),e=v.home.clone().lerp(s,1.35/Math.max(1.4,s.distanceTo(v.home)));a.run=e;to(a.p,{turn:lerpA(0,yawTo(s,v.home)-a.yaw,1)},.15);tw(.55,t=>{a.g.position.lerpVectors(s,e,t);a.p.hop=Math.abs(Math.sin(t*12))*.2},ez.io).then(async()=>{for(let i=0;i<4;i++){cb.on('sfx','crunch');to(a.p,{lean:.7,aR:-1.6,aL:-.4},.1).then(()=>to(a.p,{lean:.35,aR:-.4,aL:-1.6},.1));burst(new T.Vector3(v.home.x,.4,v.home.z),7,2.4,.1);await wait(.22)}to(a.p,{lean:0,aR:0,aL:0},.2)})}
  if(['load','grab','dig'].includes(x.t))q=1;if(x.t==='grab')grabs.push(a);if(x.t==='pass')to(a.p,{turn:face(a,by(x.to)),aR:-1},.25)}
 if(Object.values(A).some(x=>x.t==='load'))cb.on('sfx','crunch');
 grabs.forEach(a=>{const s=a.home.clone(),e=s.clone().multiplyScalar((grabs.length>1?1.02:.95)/Math.max(1,s.length()));a.run=e;to(a.p,{turn:lerpA(0,yawTo(s,new T.Vector3())-a.yaw,1)},.15);tw(.6,t=>{a.g.position.lerpVectors(s,e,t);a.p.hop=Math.abs(Math.sin(t*12))*.2},ez.io)});
 if(q)await wait(.66);
 if(bump){cb.on('bump',bump);burst(new T.Vector3(0,1,0),24,4,.12,['#fff','#ffd24a']);shock(new T.Vector3(0,1,0),1.8,'#ffd24a');kick(.2);grabs.forEach(a=>{a.p.sway=1;tw(.7,t=>a.p.sway=1-t);to(a.p,{lean:-.4},.1).then(()=>to(a.p,{lean:0},.4))});await wait(.45)}
 if(toss.length)await Promise.all(toss.map(async b=>{const a=by(b.by),v=by(b.to),s=head(a),e=head(v);to(a.p,{aR:-2.4},.12).then(()=>to(a.p,{aR:0},.3));to(v.p,{aR:-2.2,aL:-2.2},.25);setAmmo(a,Math.max(0,a.ammo-1));cb.on('sfx','whoosh');await fly(s,e,false,.55);to(v.p,{aR:0,aL:0},.25);setAmmo(v,Math.min(6,v.ammo+1));cb.on('pass',b)}));
 for(const b of blz){cb.on('blizzard',b);wait(.2).then(slide);const t0=by(b.by);to(t0.p,{aR:-3,aL:-3},.2);const o=stm;await tw(1.1,t=>{gust=Math.sin(t*Math.PI);for(let i=0;i<3;i++)burst(new T.Vector3(rr(-5,5),rr(.5,3),rr(-5,5)),1,5,.12,null,.2,2);kick(.12)},ez.lin);gust=0;to(t0.p,{aR:0,aL:0},.3);
  for(const a of avs){const x=A[a.id];const hh=b.hit.find(z=>z[0]===a.id);if(hh)hitFx(a,false,()=>cb.on('hit',{id:a.id,n:hh[1],by:b.by}));else if(x&&(x.t==='block'||x.t==='mirror'))burst(head(a),10,2,.1)}await wait(.5)}
 done(avs.filter(a=>A[a.id]&&['load','pass','frozen'].includes(A[a.id].t)).map(a=>a.id));
 // 5. everyone winds up, then all the throws leave together
 const lethal=ko&&balls.length;let slowed=false;
 if(balls.length){if(free.length)cb.on('cut',free);for(const a of avs){const b=balls.find(b=>b.by===a.id);if(!b)continue;const x=A[a.id];hold(a,'back');to(a.p,{turn:face(a,by(b.via||b.to))},.3);to(a.p,{aR:x.t==='giant'||a.ci===5&&x.t==='power'?-2.95:-3.9,aL:x.t!=='throw'?-2.95:-1.1,lean:-.3,sq:.14},.42,ez.back)}await wait(free.length?.8:.52);slide()}
 if(balls.length){cb.on('throw',balls);
  await Promise.all(balls.map(async(b,i)=>{const a=by(b.by),v=by(b.to);await wait(i*.05+(balls.slice(0,i).some(z=>z.by===b.by)?.22:0));if(a.scy&&a!==boss){sty(a,'swing',26);wait(.45).then(()=>{if(a.st==='swing')sty(a,null)})}to(a.p,{aR:-.35,aL:b.g?-.35:.7,lean:.42,sq:-.16},.1,ez.out).then(()=>to(a.p,{aR:0,aL:0,lean:0,sq:0},.42,ez.back)).then(()=>to(a.p,{turn:0},.25));if(b.fury)burst(s0F(a),16,2.6,.1,['#b46bff','#fff'],1,3);if(A[a.id].t!=='power')setAmmo(a,Math.max(0,a.ammo-(b.g?3:1)));else if(balls.find(z=>z.by===b.by)===b){const pw=pows.find(e=>e.by===b.by);if(pw&&pw.cost)setAmmo(a,Math.max(0,a.ammo-pw.cost))}
   let s=head(a);s.y+=.35;
   if(b.via){const d=by(b.via).dec,m=d.position.clone().setY(1.05*by(b.via).s);await fly(s,m,b.g,(b.g?.5:.34)+s.distanceTo(m)*.028);burst(m,24,4,.14);shock(m,1.6,'#ffd24a');star(m,.9);cb.on('decoy',b);tw(.6,t=>d.rotation.z=Math.sin(t*16)*.32*(1-t),ez.lin);if(b.to===b.via)return;s=m;await wait(.16);cb.on('sfx','whoosh')}
   const e=head(v);const dist=s.distanceTo(e);const dir=e.clone().sub(s).setY(0).normalize();
   if(b.res==='block'||b.res==='mirror')e.addScaledVector(dir,-1.05).setY(.85);if(b.res==='dodge')e.addScaledVector(dir,2.6).setY(.1);
   if(lethal&&ko.ids.includes(b.to)&&!slowed){slowed=true;wait(.12).then(()=>{if(!reduce){scale=.38;focus(head(v),.42,.7)}})}
   await fly(s,e,b.g,(b.g?.56:.38)+dist*.028);
   if(b.res==='dodge'){burst(e,14,2.5,.1);cb.on('dodge',b)}
   else if(b.res==='block'){burst(e,18,3,.11);shock(e,1);to(v,{fort:.8},.06).then(()=>to(v,{fort:1},.2));cb.on('block',b)}
   else if(b.res==='mirror'){if(v===boss)to(v.p,{lean:.7},.07,ez.out).then(()=>to(v.p,{lean:.3},.25));shock(e,2.2,v===boss?'#ffb08a':'#7fdcff');burst(e,16,3,.09,['#bff0ff','#fff']);cb.on('mirror',b);await fly(e,head(a),b.g,.42);hitFx(a,b.g,()=>cb.on('hit',{id:a.id,n:b.n,by:v.id}))}
   else{if(b.res==='smash'){burst(e,40,5,.2);to(v,{fort:-.4},.1);cb.on('smash',b)}hitFx(v,b.g||!!b.fury,()=>{if(b.fury)cb.on('fury',b);cb.on('hit',{id:v.id,n:b.n,by:a.id})},b.fury?'#b46bff':undefined);if(slowed)scale=1}
  }));scale=1}
 if(balls.length||blz.length){done([...balls,...blz].map(b=>b.by).concat(dec.map(a=>a.id)));await wait(.3)}
 // 6. the boss answers, then the fallen fall, then presents open and friends come back
 if(bs){slide();cb.on('strike',bs);await bossAct(bs,cb)}if(boss){if(!boss.dr||!boss.up)boss.pose=null;if(!boss.dead)to(boss.p,{turn:0,lean:0},.3)}
 // a cut from the round before opens up again
 const bl=all('bleed');if(bl.length){for(const e of bl){const v=by(e.id);const m=head(v);m.y-=.25*v.s;const cr=new T.Mesh(cutG,new T.MeshBasicMaterial({color:'#c79bff',transparent:true,side:T.DoubleSide,depthWrite:false,depthTest:false,fog:false,toneMapped:false}));cr.renderOrder=23;cr.quaternion.copy(cam.quaternion);cr.rotateZ(.6);cr.position.copy(m).addScaledVector(vA.subVectors(cam.position,m).normalize(),.9);tmp.add(cr);tw(.42,t=>{cr.scale.set(.8*v.s*(.5+.5*Math.min(1,t*3)),.8*v.s*(.4+.6*Math.min(1,t*3)),1);cr.material.opacity=t<.4?1:1-(t-.4)/.6;if(t===1){tmp.remove(cr);cr.material.dispose()}},ez.lin);cb.on('bleed',e);hitFx(v,false,()=>cb.on('hit',{id:v.id,n:e.n,by:e.by,bleed:1}),'#b46bff');burst(m,22,2.6,.1,['#b46bff','#7a2dff','#e3c8ff'],.8,7)}await wait(.6)}
 if(ko)await fall(ko);
 // Christmas Miracle: light pours down and he stands back up
 for(const e of all('miracle'))await miracle(by(e.id),cb);for(const e of all('grudge'))cb.on('grudge',e);
 // Payback: the lives he lost come back to his hand as snowballs, in a flare of red
 const pay=all('payback');if(pay.length&&!after.over){for(const e of pay){const a=by(e.id),g=new T.Vector3(a.home.x,.1,a.home.z);for(let i=0;i<2;i++)wait(i*.1).then(()=>shock(g,2.2+i*1.1,'#ff2438',true));burst(head(a),30,3.4,.12,['#ff2438','#ff7a3a','#fff'],1.1,5);const gl=glow('#ff2438',.1,[a.home.x,1.1*a.s,a.home.z+.4],.9);tmp.add(gl);tw(.6,t=>{gl.scale.setScalar(.4+3.4*t);gl.material.opacity=.9*(1-t);if(t===1){tmp.remove(gl);gl.material.dispose()}});to(a.p,{aR:-2.5,hop:.25},.14,ez.out).then(()=>to(a.p,{aR:0,hop:0},.25));setAmmo(a,Math.min(6,a.ammo+e.n))}cb.on('payback',pay);await wait(.55)}
 // Last Stand: down to one life, he plants his feet and the fight changes
 for(const e of all('stand')){if(after.over)break;const a=by(e.id),g=new T.Vector3(a.home.x,.1,a.home.z);a.low=true;await wait(.55);to(a.p,{lean:.3,sq:.16,aR:-1.1,aL:.4},.16,ez.out);await wait(.2);cb.on('stand',e);for(let i=0;i<3;i++)wait(i*.09).then(()=>shock(g,2+i*1.2,i%2?'#fff':'#b46bff',true));burst(head(a),40,4,.13,['#b46bff','#7a2dff','#fff'],1.3,2);const gl=glow('#9a4dff',.1,[a.home.x,1.1*a.s,a.home.z+.4],.9);tmp.add(gl);tw(.7,t=>{gl.scale.setScalar(.4+3.6*t);gl.material.opacity=.9*(1-t);if(t===1){tmp.remove(gl);gl.material.dispose()}});kick(.18);to(a.p,{lean:-.1,sq:-.1,aR:-2.6,aL:-.4},.18,ez.back);await wait(.5);to(a.p,{lean:0,sq:0,aR:0,aL:0},.3);await wait(.15)}
 if(drop)cb.on('drop',drop);
 if(item&&!after.over){const a=by(item.id),cs={cocoa:['#ffb27a','#fff'],pile:['#fff','#cfe9ff'],mirror:['#7fdcff','#fff'],blizzard:['#ffd24a','#fff','#ff6b78']}[item.k];const g=gf;if(g)await tw(.25,t=>{g.position.y=t*.9;g.rotation.y+=.2;g.scale.setScalar(1+t*.2)});giftOff();burst(new T.Vector3(0,1.1,0),40,5,.13,cs);shock(new T.Vector3(0,1.1,0),2.4,cs[0]);cb.on('item',item);to(a.p,{hop:.6},.2,ez.out).then(()=>to(a.p,{hop:0},.2,ez.in));to(a.p,{aR:-3,aL:-3},.2);await wait(.75);to(a.p,{aR:0,aL:0},.2)}
 for(const d of digs){if(d.ok){const v=by(d.to);if(v.dead){unbury(v);burst(new T.Vector3(v.home.x,.5,v.home.z),46,5,.17);shock(new T.Vector3(v.home.x,.1,v.home.z),2.6,'#8dffbb',true);kick(.15)}}cb.on('dig',d)}
 if(digs.length)await wait(.6);
 for(const a of dec){const d=a.dec;a.dec=null;tmp.remove(d);burst(new T.Vector3(a.home.x,.8,a.home.z),46,4.5,.18);a.am.visible=a.ring.visible=true;to(a.p,{sink:0},.18)}if(dec.length)cb.on('sfx','crunch');
 {const up=avs.filter(a=>a.away);if(up.length){await Promise.all(up.map(a=>dropIn(a,cb)));await wait(.2)}}
 for(const a of avs){if(a.run){const s=a.g.position.clone(),e=a.home;a.run=null;if(!a.dead)to(a.p,{turn:lerpA(0,yawTo(s,e)-a.yaw,1)},.1);const mv=tw(.5,t=>{a.g.position.lerpVectors(s,e,t);a.p.hop=a.dead?0:Math.abs(Math.sin(t*10))*.18});mv.then(()=>to(a.p,{turn:0},.2))}
  a.st=null;if(!a.dead)to(a.p,{turn:0,sq:0,lean:0,aR:0,aL:0},.3);to(a,{fort:a.dead?-.5:a.noFort||melt?-.5:.16},.3);if(st(a.id)&&!st(a.id).frozen)a.ice.visible=false;a.warn.visible=false;if(a.sh.visible)tw(.25,t=>{a.sh.scale.setScalar(Math.max(.01,1-t));if(t===1)a.sh.visible=false});const s=st(a.id);if(s){setAmmo(a,s.ammo);a.low=a.ci===12&&s.alive&&s.hp===1}}
 await wait(.5)}
let gust=0;
// Krampus' signature move: close-up, the list, a leap, then chains out of the ground
function chain(s,e){const g=new T.Group(),d=s.distanceTo(e),n=Math.max(4,Math.round(d/.24)),m=mat('#6d7488',{roughness:.3});for(let i=0;i<n;i++){const k=mesh(G.t,m,[0,0,0],[.085,.13,.085],[0,0,0]);k.position.lerpVectors(s,e,(i+.5)/n);k.position.y+=Math.sin((i+.5)/n*Math.PI)*.55;k.lookAt(e);k.rotateX(1.57);k.rotateY(i%2?1.57:0);k.visible=false;g.add(k)}tmp.add(g);return{g,grow(t){g.children.forEach((k,i)=>k.visible=i/n<t)},shake(x){g.children.forEach((k,i)=>k.position.y+=Math.sin(now*60+i)*x)}}}
function cracks(p){const base=seed;for(const [k,c,y] of[[2.3,'#050307',.06],[1,'#ff3a1a',.075]]){seed=base;crack1(p,k,c,y)}seed=base+7}
function crack1(p,wide,color,y){const s=[],N=14,rr=(a,b)=>a+rn()*(b-a);for(let i=0;i<N;i++){let a=i/N*6.283+rr(-.15,.15),x=0,z=0,w=.16*wide;const L=rr(3.4,6.4),k=6;for(let j=0;j<k;j++){const b=a+rr(-.4,.4),l=L/k,x2=x+Math.cos(b)*l,z2=z+Math.sin(b)*l,w2=.16*wide*(1-(j+1)/k),nx=-Math.sin(b),nz=Math.cos(b);s.push(x+nx*w,0,z+nz*w,x2+nx*w2,0,z2+nz*w2,x-nx*w,0,z-nz*w,x2+nx*w2,0,z2+nz*w2,x2-nx*w2,0,z2-nz*w2,x-nx*w,0,z-nz*w);x=x2;z=z2;w=w2}}
 const g=new T.BufferGeometry();g.setAttribute('position',new T.Float32BufferAttribute(s,3));const m=new T.Mesh(g,new T.MeshBasicMaterial({color,transparent:true,depthWrite:false,side:T.DoubleSide,toneMapped:false,fog:false}));m.renderOrder=wide>1?1:2;m.position.set(p.x,y,p.z);tmp.add(m);tw(.3,t=>m.scale.setScalar(Math.max(.02,t)),ez.out);wait(1.7).then(()=>tw(.6,t=>{m.material.opacity=1-t;if(t===1){tmp.remove(m);g.dispose();m.material.dispose()}}))}
async function wrath(e,cb,short,slide){const a=by(e.by),s=a.s,yaw=a.yaw+a.p.turn,f=new T.Vector3(Math.sin(yaw),0,Math.cos(yaw)),r=new T.Vector3(f.z,0,-f.x),H=a.home,at=(u,v,y)=>new T.Vector3(H.x+f.x*u*s+r.x*v*s,y*s,H.z+f.z*u*s+r.z*v*s),s0=sun.intensity,wide=Wd>Hd;
 const cut=(p,l,k,snap)=>{cineK=k;goal.p.copy(p);goal.l.copy(l);goal.off=wide?0:Hd*.1;if(snap){view.p.copy(p);view.l.copy(l);view.off=goal.off}};
 const solo=on=>{avs.forEach(v=>{if(v!==a)v.g.visible=on;if(v.dec)v.dec.visible=on});if(gf)gf.visible=on;if(beam)beam.visible=on};solo(false);
 const nt=[skyU.a.value,skyU.b.value,skyU.c.value,sc.fog.color,...sc.children.filter(o=>o.name==='mt').map(o=>o.material.color)].map(c=>[c,c.clone()]),night=t=>nt.forEach(([c,o])=>c.copy(o).multiplyScalar(1-.9*t));
 cb.on('cine',{s:'open',e,short});cb.on('sfx','bell');tw(.45,t=>{sun.intensity=lerp(s0,.16,t);hemi.intensity=lerp(.6,.09,t);night(t)});fire.position.copy(at(1.3,.2,.5));tw(.6,t=>fire.intensity=5*t);
 const far=wide?1:1.45;cut(at(5.4*far,1.5,.7),at(0,0,1.25),3,true);cut(at(3.3*far,-.5,.75),at(0,0,1.42),1.5);
 const eyes=[-1,1].map(x=>{const g=glow('#ff3a1a',.1,[0,0,0],1);tmp.add(g);g.position.copy(at(.52,x*.175,1.38));tw(.5,t=>g.scale.setScalar(.1+.75*s*t));return g});
 sty(a,'plant',9);to(a.p,{lean:.12,aR:-1.15,aL:-.5,sq:-.05},.5,ez.back);let on=true;(async()=>{while(on){burst(at(rr(-.6,1),rr(-1,1),.05),2,.5,.075,['#ff7a1a','#ffc62e'],5,-.8);await wait(.05)}})();
 await wait(short?.35:.95);const gap=Math.min(.24,1.3/e.out.length);for(let i=0;i<(short?0:e.out.length);i++){cb.on('cine',{s:'strike',i});sty(a,'lift',24);wait(.09).then(()=>{if(a.st==='lift')sty(a,'plant',34)});cb.on('sfx','slash');kick(.1);await wait(gap)}
 cb.on('sfx','roar');sty(a,'raise',14);to(a.p,{lean:-.35,aR:-2.7,aL:-2.6,sq:-.12},.22,ez.back);a.p.sway=.5;kick(.3);await wait(short?.35:.6);a.p.sway=0;cb.on('cine',{s:'list'});on=false;eyes.forEach(g=>tmp.remove(g));
 cut(at(4.3*far,1.1,.4),at(0,0,1.7),7,true);goal.l.copy(at(0,0,2.8));to(a.p,{sq:.3,lean:.2,aR:.4,aL:.4},.16);await wait(.18);cb.on('sfx','whoosh');to(a.p,{sq:-.22,lean:-.25,aR:-3,aL:-3},.16);sty(a,'back',16);burst(at(0,0,.1),40,5,.18);await tw(.4,t=>a.drop=5*t,ez.out);
 fire.position.copy(at(1.4,1.3,1.2));cut(at(3.1*far,3.6*far,.75),at(.75,0,1.05),6,true);await wait(.24);sty(a,'smash',22);to(a.p,{aR:-1.25,aL:-1.25,lean:.42},.17,ez.in);await tw(.15,t=>a.drop=5*(1-t),ez.in);a.drop=0;sty(a,'smash',60);goal.p.copy(at(2.6*far,3*far,.6));goal.l.copy(at(1,0,.75));to(a.p,{sq:.34},.05).then(()=>to(a.p,{sq:.06},.3,ez.back));
 cb.on('sfx','ko');cb.on('sfx','big');kick(1);stop(130);const g0=at(1.75,.08,0).setY(.12);cracks(g0);star(g0.clone().setY(.5),1.5,'#ff3a1a');burst(g0,46,8,.2,['#0a070d','#1c0a12','#3a0a14']);burst(g0,110,9,.22);burst(g0,50,7,.15,['#ff7a1a','#ffc62e']);for(let i=0;i<4;i++)wait(i*.07).then(()=>shock(g0,4+i*3,['#ffc62e','#ff5a1a','#fff','#ff5a1a'][i],true));fire.position.set(g0.x,1.3,g0.z);fire.intensity=6;await wait(.55);solo(true);shot('arena');view.p.copy(goal.p);view.l.copy(goal.l);view.off=goal.off;cineK=5;cb.on('cine',{s:'boom'});kick(.4);
 await wait(.22);if(e.out.some(o=>o[1]==='dodge'))wait(.25).then(slide);cb.on('sfx','chain');const cs=e.out.map(([id,res])=>{const v=by(id),d=v.home.clone().sub(H).setY(0).normalize(),p0=g0.clone().setY(.1),blk=res==='block',p1=new T.Vector3(v.g.position.x,.85*v.s+(v.dr?v.drop||0:0),v.g.position.z);if(blk)p1.addScaledVector(d,-1.05*v.s).setY(.6);const c=chain(p0,p1);tw(.3,t=>c.grow(t),ez.in).then(()=>{if(res==='dodge')return;if(res==='nice'){burst(p1,34,4,.12,['#ffd76a','#fff','#ffb03a']);for(let i=0;i<2;i++)wait(i*.1).then(()=>shock(p1,1.8+i,'#ffe08a'));cb.on('nice',{to:v.id});return}if(blk){burst(p1,22,4,.11,['#ffc62e','#fff','#cfe0ff']);shock(p1,1.5,'#cfe0ff');to(v,{fort:.72},.06).then(()=>to(v,{fort:1},.22));cb.on('block',{to:v.id});return}const w=mesh(G.t,mat('#6d7488',{roughness:.3}),[p1.x,.72*v.s,p1.z],[.62*v.s,.62*v.s,.3],[1.5,.12,0]);tmp.add(w);c.w=w;burst(p1,10,2.5,.09,['#ffc62e','#fff']);});return{v,c,res,d}});
 await wait(.42);tw(.34,()=>cs.forEach(o=>o.c.shake(.02)));await wait(.36);if(!reduce)scale=.45;to(a.p,{aR:-2.7,aL:-2.2,lean:-.35,sq:-.1},.13,ez.out);sty(a,'back',22);cb.on('sfx','chain');
 for(const o of cs){if(o.res==='block'||o.res==='nice')continue;if(o.res==='dodge'){cb.on('dodge',{to:o.v.id});continue}const n=e.out.find(x=>x[0]===o.v.id)[2],P=o.v.g.position.clone(),Q=P.clone().addScaledVector(o.d,-.75);tw(.12,t=>o.v.g.position.lerpVectors(P,Q,t),ez.out).then(()=>wait(.25)).then(()=>tw(.35,t=>o.v.g.position.lerpVectors(Q,P,t)));hitFx(o.v,true,()=>cb.on('hit',{id:o.v.id,n,by:a.id}))}
 await wait(.3);scale=1;cs.forEach(o=>{tmp.remove(o.c.g);if(o.c.w){burst(o.c.w.position,14,3.5,.1,['#8a92a8','#ffc62e']);tmp.remove(o.c.w)}});
 if(e.heal){for(let i=0;i<3;i++)wait(i*.1).then(()=>shock(g0,1.8+i*.7,'#ffc62e',true));cb.on('heal',e)}cb.on('cine',{s:'close'});const f0=fire.intensity;tw(.7,t=>{sun.intensity=lerp(.16,s0,t);hemi.intensity=lerp(.09,.6,t);night(1-t);fire.intensity=f0*(1-t)});sty(a,null);to(a.p,{lean:0,aR:0,aL:0,sq:0},.4);await wait(.75);cineK=0}
// Feeding frenzy: he slips under the ice, a wake races across the snow, and he comes up jaws first. Then again for the next one
async function frenzy(e,cb){const a=by(e.by),P0=a.home.clone(),s=a.s,ice=['#bfe9ff','#fff','#8fd4f5'],J=a.jaw,j0=J?J.rotation.x:0,jaw=(x,d,f)=>J&&to(J.rotation,{x},d,f);let from=P0.clone();
 // down he goes: a crouch, a grin, and a dive
 to(a.p,{turn:lerpA(0,yawTo(P0,by(e.to).home)-a.yaw,1),sq:.2,lean:.12},.2);jaw(.42,.2);await wait(.24);cb.on('sfx','whoosh');to(a.p,{hop:.55,lean:.9,sq:-.12,aR:.7,aL:.7},.16,ez.out);await wait(.17);jaw(j0,.1);to(a.p,{hop:0,sink:-1.35,lean:1.1},.16,ez.in);await wait(.15);const hole=p=>{const g=p.clone().setY(.12);burst(g,44,5,.18);burst(g,20,4,.12,ice);shock(g,2.3,'#bfe9ff',true);cb.on('sfx','shatter')};hole(P0);kick(.16);a.ring.visible=a.am.visible=false;await wait(.16);
 const bumps=[];
 for(let i=0;i<e.out.length;i++){const[id,res,n]=e.out[i],v=by(id),big=v===boss,T0=v.home.clone(),d=T0.clone().sub(from).setY(0),L=Math.max(.01,d.length());d.normalize();const again=big&&i>0,side=new T.Vector3(d.z,0,-d.x),U=new T.Vector3(1,0,0).applyQuaternion(cam.quaternion).setY(0).normalize(),N0=new T.Vector3(-U.z,0,U.x),at3=q=>T0.clone().addScaledVector(U,q*(big?.95*v.s+.2:1.06*v.s)).addScaledVector(N0,N0.dot(new T.Vector3().copy(cam.position).sub(T0))>0?(big?1.25:-.62):(big?-1.25:.62)),room=q=>Math.min(9,...avs.filter(x=>x!==a&&x!==v&&!x.dead).map(x=>x.home.distanceTo(at3(q)))),tx=vA.copy(T0).dot(U),sg2=big?(i?1:-1):Math.abs(tx)>.5?-Math.sign(tx):room(1)>room(-1)+.2?1:-1,spot=at3(sg2);
  // the wake: humps of snow rise and fall along the line
  if(!again||1){const A=from.clone(),B=spot.clone(),n2=Math.max(4,Math.round(A.distanceTo(B)/.36)),t2=Math.min(.55,.2+A.distanceTo(B)*.05);cb.on('sfx','crunch');for(let k=0;k<n2;k++){const q=(k+.5)/n2,p=A.clone().lerp(B,q),m=S(snowM,[p.x+rr(-.07,.07),0,p.z+rr(-.07,.07)],.01);tmp.add(m);bumps.push(m);wait(t2*q).then(()=>{burst(p.clone().setY(.15),3,2,.09,k%2?ice:null);tw(.5,t=>{const h=Math.sin(Math.min(1,t*1.25)*Math.PI);m.scale.set(.34*s*(.5+h*.5),.26*s*h+.004,.34*s*(.5+h*.5));if(t===1)tmp.remove(m)},ez.lin)})}if(!reduce&&!i)focus(head(v),.2,.9);await wait(t2+.05)}
  // up through the ice, jaws wide, then shut
  a.run=spot;a.g.position.copy(spot);a.p.turn=lerpA(0,big?yawTo(spot,T0):yawTo(spot,T0.clone().addScaledVector(U,sg2*.2).addScaledVector(N0,(N0.dot(vA.copy(cam.position).sub(T0))>0?1:-1)*.55))-a.yaw,1);a.p.sink=-1.35;a.p.lean=-.35;jaw(1,.06);hole(spot);if(big)cb.on('strike',e);to(a.p,{sink:0,hop:big?1.75+(v.dr?v.drop||0:0):.42,sq:-.2,aR:-1.9,aL:-1.9},.13,ez.out);await wait(.13);to(a.p,{lean:.55,sq:.06,aR:-1,aL:-1},.08,ez.in);await wait(.07);jaw(-.02,.045);cb.on('sfx','bite');kick(.3);
  const m=head(v);m.addScaledVector(U,sg2*.4*v.s);
  if(res==='hit'){to(v,{fort:-.4},.1);burst(m,30,4.5,.12,ice);hitFx(v,!again,()=>cb.on('hit',{id:v.id,n,by:a.id}),'#7fd0ff',.55)}
  else if(res==='block'){burst(m,24,4,.14);to(v,{fort:.72},.06).then(()=>to(v,{fort:1},.22));cb.on('block',{to:v.id})}
  else if(res==='mirror'){shock(m,2,'#bff0ff');cb.on('sfx','clang');cb.on('block',{to:v.id})}
  else cb.on('dodge',{to:v.id});
  await wait(.3);from=spot.clone();
  if(i<e.out.length-1){jaw(.3,.1);to(a.p,{hop:.5+(big&&v.dr?v.drop||0:0),lean:.9,sq:-.1,aR:.7,aL:.7},.11,ez.out);await wait(.11);to(a.p,{hop:0,sink:-1.35,lean:1.1},.13,ez.in);await wait(.12);hole(from)}}
 // a look back over his shoulder, then he swims home
 jaw(.3,.12);await wait(.12);to(a.p,{hop:.4,lean:.9,aR:.7,aL:.7},.12,ez.out);await wait(.12);to(a.p,{hop:0,sink:-1.35,lean:1.1},.13,ez.in);await wait(.13);hole(from);await wait(.26);a.g.position.copy(P0);a.run=null;a.p.turn=0;a.p.lean=0;hole(P0);a.ring.visible=a.am.visible=true;to(a.p,{sink:0,hop:.35,sq:-.15,aR:-1.5,aL:-1.5},.15,ez.out);await wait(.15);to(a.p,{hop:0,sq:.18,aR:0,aL:0},.12,ez.in).then(()=>to(a.p,{sq:0},.25,ez.back));jaw(j0,.3);await wait(.32)}
// ---- Santa's sleigh. Reindeer in pairs with a red-nosed leader, all facing +z, with him standing in it
function deer(lead){const g=new T.Group(),b=new T.Group(),c=mat('#9a5a34'),d=mat('#7a4426'),lt=mat('#d9ad80'),an=mat('#e8cfa0'),rd=mat('#c01a33'),au=goldM(),hf=mat('#2b1a16');
 b.add(mesh(G.cap,c,[0,1,0],[.5,.62,.5],[1.57,0,0]),S(lt,[0,.88,.12],[.2,.17,.4]),mesh(G.cap,c,[0,1.33,.5],[.26,.36,.26],[.55,0,0]),S(c,[0,1.62,.68],[.17,.17,.19]),mesh(G.cap,lt,[0,1.56,.88],[.19,.16,.17],[1.5,0,0]),lead?S(lit('#ff2a3c',1.8),[0,1.6,1.06],.085):S(hf,[0,1.6,1.04],.055),S(lt,[0,1.12,-.56],[.08,.11,.08]));
 for(const q of[-1,1]){b.add(S(hf,[q*.13,1.68,.8],[.03,.045,.025]),S(c,[q*.24,1.7,.6],[.14,.065,.05],[0,0,q*.45]),mesh(G.cap,an,[q*.13,1.93,.58],[.055,.22,.055],[-.25,0,-q*.35]),mesh(G.cap,an,[q*.25,2.14,.5],[.05,.18,.05],[-.3,0,-q*.75]),mesh(G.cap,an,[q*.13,2.1,.6],[.045,.13,.045],[.3,0,q*.25]),mesh(G.cap,an,[q*.3,2.24,.56],[.04,.1,.04],[.4,0,q*.1]))}
 b.add(mesh(new T.TorusGeometry(.265,.04,8,22),rd,[0,1,.24]),mesh(new T.TorusGeometry(.265,.035,8,22),rd,[0,1,-.16]),mesh(G.b,rd,[0,1.27,.04],[.22,.03,.5]));for(let i=-2;i<=2;i++)b.add(S(au,[Math.sin(i*.55)*.28,1-Math.cos(i*.55)*.28+.02,.28],.045));weld(b);g.add(b);
 const L=[];for(const[x,z]of[[-.14,.34],[.14,.34],[-.14,-.36],[.14,-.36]]){const l=new T.Group();l.position.set(x,.86,z);l.add(mesh(G.cap,d,[0,-.2,0],[.13,.24,.14]));const k=new T.Group();k.position.y=-.4;k.add(mesh(G.cap,d,[0,-.18,0],[.09,.2,.095]),mesh(G.y,hf,[0,-.4,.01],[.06,.09,.07]));weld(k);l.add(k);weld(l,true,[k]);g.add(l);L.push([l,k,z])}
 if(lead){const q=glow('#ff3044',1.1,[0,1.6,1.12],.95);g.add(q)}return{g,b,run(t){L.forEach(([l,k,z],i)=>{const p=t+(z>0?0:Math.PI*.9)+(i%2)*.45;l.rotation.x=Math.sin(p)*.95;k.rotation.x=Math.max(-.2,Math.cos(p))*1.15*(z>0?1:.9)});b.position.y=Math.sin(t*1+.6)*.07;b.rotation.x=Math.sin(t+.2)*.07}}}
function sleighOf(ci,seat){const g=new T.Group(),bd=new T.Group(),r=mat('#b8182f',{roughness:.4}),rd=mat('#7d0c1f',{roughness:.5}),au=goldM(),w=mat('#ffffff',{roughness:.95});
 const sh=new T.Shape();sh.moveTo(-1.25,.5);sh.quadraticCurveTo(-1.62,1.35,-1.42,2.02);sh.quadraticCurveTo(-1.05,2.1,-.95,1.62);sh.quadraticCurveTo(-.7,1.12,-.05,1.18);sh.quadraticCurveTo(.7,1.24,.95,1.55);sh.quadraticCurveTo(1.25,1.95,1.62,1.62);sh.quadraticCurveTo(1.72,1.3,1.46,1.36);sh.quadraticCurveTo(1.3,.6,.8,.5);sh.closePath();
 for(const q of[-1,1]){const e=new T.ExtrudeGeometry(sh,{depth:.09,bevelEnabled:false,curveSegments:12});e.rotateY(-Math.PI/2);bd.add(mesh(e,r,[q*.62+.045,0,0]));const P=sh.getPoints(12).map(p=>new T.Vector3(q*.64,p.y,p.x));bd.add(mesh(new T.TubeGeometry(new T.CatmullRomCurve3(P.slice(8),false),70,.045,7),au));
  const rn=new T.CatmullRomCurve3([[-1.55,.12],[-.8,.08],[.8,.08],[1.7,.14],[2.15,.5],[2.08,.92],[1.78,.86]].map(([z,y])=>new T.Vector3(q*.56,y,z)));bd.add(mesh(new T.TubeGeometry(rn,46,.05,7),au));for(const z of[-.85,.0,.8])bd.add(mesh(G.cap,au,[q*.58,.3,z],[.07,.3,.07],[0,0,q*.12]));
  for(let i=0;i<3;i++)for(let k=0;k<3;k++)bd.add(mesh(G.b,au,[q*.7,.86,-.75+i*.72],[.02,.3,.035],[k*1.047,0,0]))}
 bd.add(mesh(G.b,rd,[0,.54,-.2],[1.22,.1,2.1]),mesh(G.b,r,[0,1.2,-1.36],[1.22,1.35,.1],[-.12,0,0]),mesh(G.b,r,[0,1,1.18],[1.22,.95,.09],[.42,0,0]),mesh(G.b,rd,[0,.9,-.95],[1.1,.42,.55]));for(let i=0;i<9;i++)bd.add(mesh(G.f,w,[-.6+i*.15,1.92,-1.42],[.11,.1,.11]));
 const sk=sackOf(1.35);sk.position.set(0,1,-1.02);bd.add(sk);for(const[x,y,z,c,t]of[[-.36,1.12,-.75,'#22b573',.3],[.38,1.1,-.78,'#3aa0ff',-.4]])bd.add(mesh(G.b,mat(c),[x,y,z],[.3,.3,.3],[0,t,.1]),mesh(G.b,au,[x,y,z],[.31,.08,.31],[0,t,.1]));weld(bd);g.add(bd,glow('#ffc23a',2.4,[0,2.1,-1.1],.6));
 const n=avatar(ci,seat);sc.remove(n.g);n.w.visible=n.ring.visible=n.am.visible=false;n.sack.visible=false;n.g.position.set(0,.62,.05);n.g.scale.setScalar(.9);g.add(n.g);
 const D=[[0,6.25,1],[-.52,4.55],[.52,4.55],[-.52,2.95],[.52,2.95]].map(([x,z,l],i)=>{const d=deer(l);d.g.position.set(x,0,z);d.o=i*1.3;g.add(d.g);return d}),rm=mat('#5a1420');for(const q of[-1,1]){const c=new T.CatmullRomCurve3([[q*.3,1.45,.75],[q*.3,1.22,2.6],[q*.28,1.3,4.6],[q*.14,1.3,6.4]].map(v=>new T.Vector3(...v)));g.add(mesh(new T.TubeGeometry(c,30,.022,5),rm))}
 return{g,bd,n,D,run(t){D.forEach(d=>d.run(t*13+d.o));bd.rotation.x=Math.sin(t*6)*.025;n.g.rotation.x=bd.rotation.x;n.h.rotation.x=Math.sin(t*6+1)*.03}}}
const moonT=(()=>{const c=document.createElement('canvas');c.width=c.height=256;const x=c.getContext('2d'),g=x.createRadialGradient(108,100,20,128,128,128);g.addColorStop(0,'#fffdf0');g.addColorStop(.7,'#ffeec0');g.addColorStop(1,'#f2cf8a');x.fillStyle=g;x.beginPath();x.arc(128,128,127,0,7);x.fill();for(const[a,b,r]of[[80,84,24],[150,60,14],[170,140,30],[96,170,20],[130,118,11],[60,130,12],[190,90,9],[140,200,13]]){x.fillStyle='#e0b97033';x.beginPath();x.arc(a,b,r,0,7);x.fill();x.fillStyle='#fff8dc44';x.beginPath();x.arc(a+2,b+3,r*.8,0,7);x.fill()}return new T.CanvasTexture(c)})();
const rid=g=>g.traverse(o=>{if(o.isMesh&&!keepG.has(o.geometry))o.geometry.dispose()});
const coalSack=()=>{const g=new T.Group(),m=mat('#7a5238',{roughness:.95}),k=mat('#17141d',{flatShading:true,roughness:.6});g.add(S(m,[0,0,0],[.62,.6,.58]),S(m,[-.24,-.16,.1],.4),S(m,[.26,-.14,0],.4),mesh(G.c,m,[0,.6,0],[.32,.46,.32]),mesh(G.t,mat('#d3203a'),[0,.66,0],[.17,.17,.2],[1.57,0,0]));for(const[x,y,z,q]of[[0,.86,0,.17],[.15,.82,.07,.13],[-.14,.8,.06,.14],[.03,.83,-.15,.13]])g.add(mesh(G.ico,k,[x,y,z],[q,q,q],[x*9,y*5,z*7]));for(const q of[-1,1])g.add(mesh(G.t,mat('#d3203a'),[q*.2,.66,.18],[.13,.08,.1],[0,0,q*.5]));return weld(g)};
// Sleigh Ride: a whistle, a gallop across the moon, and a sack of coal over the side
async function sleighRide(e,cb,short){const a=by(e.by),v=by(e.to),s=a.s,H=a.home.clone(),yaw=a.yaw+a.p.turn,f=new T.Vector3(Math.sin(yaw),0,Math.cos(yaw)),r=new T.Vector3(f.z,0,-f.x),big=v===boss,wide=Wd>Hd,far=wide?1.1:1.72,s0=sun.intensity,h0=hemi.intensity,gold=['#ffd76a','#fff','#ffb03a'];
 const nt=[skyU.a.value,skyU.b.value,skyU.c.value,sc.fog.color,...sc.children.filter(o=>o.name==='mt').map(o=>o.material.color)].map((c,i)=>[c,c.clone(),new T.Color(['#24407f','#132a63','#0a1741','#1a2f6b'][i]||'#101d49')]),g1=skyU.g.value,light=t=>{sun.intensity=lerp(s0,.62,t);hemi.intensity=lerp(h0,.44,t);skyU.g.value=g1*(1-t);nt.forEach(([c,o,q])=>c.copy(o).lerp(q,t))};
 const at=(u,w,y)=>new T.Vector3(H.x+f.x*u*s+r.x*w*s,y*s,H.z+f.z*u*s+r.z*w*s),cut=(p,l,k,snap)=>{cineK=k;goal.p.copy(p);goal.l.copy(l);goal.off=wide?0:Hd*.04;if(snap){view.p.copy(p);view.l.copy(l);view.off=goal.off}};
 const others=avs.filter(x=>x!==a),alone=on=>{others.forEach(x=>{x.g.visible=!on;if(x.dec)x.dec.visible=!on});if(gf)gf.visible=!on;if(beam)beam.visible=!on;a.w.visible=a.ring.visible=a.am.visible=!on};
 // 1. he looks up, raises a hand and calls them in
 cb.on('sleigh',{s:'dip'});cb.on('sfx','bells');to(a.p,{lean:-.08,sq:.06},.2);await wait(.2);alone(true);light(1);cb.on('sleigh',{s:'open',e});cut(at(3.9*far,1.5,1.05),at(0,0,1.3),3,true);cut(at(3.2*far,1,.95),at(0,0,1.42),1.2);to(a.p,{aR:-2.75,aL:.25,lean:-.16,sq:-.06},.38,ez.back);let on=true;(async()=>{while(on){burst(at(rr(-1,1),rr(-1.2,1.2),.05),2,.5,.07,gold,5.5,-1.2);await wait(.045)}})();
 await wait(.42);star(at(.1,.55,2.35),.42*s,'#ffe08a');shock(at(.1,.55,2.35),1.2*s,'#ffe08a');await wait(short?.2:.36);to(a.p,{sq:.26,lean:.15,aR:.3,aL:.3},.14);await wait(.16);on=false;cb.on('sfx','whoosh');burst(at(0,0,.1),46,5,.17);burst(at(0,0,.4),40,5,.12,gold);to(a.p,{sq:-.25,aR:-3,aL:-3},.1);await tw(.26,t=>a.p.hop=7*t,ez.in);a.b.visible=a.f.visible=false;a.away=true;a.p.hop=0;to(a.p,{sq:0,aR:0,aL:0,lean:0},.01);
 const Z=a.ride||sleighOf(a.ci,a.seat),O=new T.Vector3(0,42,0);a.ride=null;Z.g.visible=true;sc.remove(Z.g);tmp.add(Z.g);let gt=0,trail=true;const go=(async()=>{while(trail){Z.run(gt+=.0166);for(let i=0;i<2;i++){const p=Z.g.localToWorld(new T.Vector3(rr(-.6,.6),rr(0,.5),rr(-1.9,-1.2)));burst(p,1,.25,.1,gold,.4,.9)}if(Math.random()<.35){const d=Z.D[Math.floor(Math.random()*5)];burst(d.g.getWorldPosition(new T.Vector3()),1,.6,.08,['#ffffff','#ffe9b0'],.3,.7)}await wait(.0166)}})();
 // 2. across the moon
 const arena=[...sc.children].filter(o=>o.visible&&o!==sky&&o!==tmp&&!o.isLight&&o.name!=='mt'&&!o.isInstancedMesh&&!avs.some(x=>x.g===o)&&!rings.includes(o)&&!stars.includes(o)&&!(sun.target===o));
 if(!short){arena.forEach(o=>o.visible=false);a.g.visible=false;const MR=wide?10:9.2,mo=new T.Mesh(new T.CircleGeometry(1,64),new T.MeshBasicMaterial({map:moonT,transparent:true,fog:false,toneMapped:false,depthWrite:false}));mo.position.copy(O).add(new T.Vector3(0,2.2,-30));mo.scale.setScalar(MR);mo.renderOrder=-1;const hal=glow('#ffe2a0',MR*4.6,[mo.position.x,mo.position.y,mo.position.z-.5],.55);hal.renderOrder=-2;tmp.add(hal,mo);
  Z.g.rotation.set(0,Math.PI/2,0);Z.n.R.rotation.x=-2.5;cam.fov;cut(O.clone().add(new T.Vector3(-1.6,.6,wide?19:33)),O.clone().add(new T.Vector3(-.5,2.6,0)),1.6,true);goal.p.x+=2.6;goal.l.x+=1;goal.off=0;view.off=0;cb.on('sleigh',{s:'moon'});cb.on('sfx','gallop');
  await tw(1.5,t=>{Z.g.position.set(O.x-(wide?13:10.5)+(wide?24:18.5)*t,O.y+.4+3.1*Math.sin(t*2.5)+Math.sin(t*9)*.12,O.z);Z.g.rotation.z=.2*Math.cos(t*2.5)},ez.lin);
  // 3. beside him in the air: he lifts the sack over his head and lets it go
  Z.n.R.rotation.x=0;const cs=coalSack();Z.g.add(cs);cs.scale.setScalar(.95);Z.g.rotation.set(-.08,0,0);hal.visible=mo.visible=false;const nk=O.clone().add(new T.Vector3(0,2.2,0));Z.g.position.copy(O);cut(O.clone().add(new T.Vector3(wide?4.4:4.9,2.7,wide?4.6:6.6)),nk,2.5,true);cut(O.clone().add(new T.Vector3(wide?3.9:4.5,2.2,wide?3.9:5.6)),nk.clone().add(new T.Vector3(0,.15,0)),1.6);goal.off=wide?0:Hd*.03;
  const bob=t=>{Z.g.position.y=O.y+Math.sin(gt*5)*.1;Z.g.rotation.z=Math.sin(gt*2.5)*.03};cb.on('sfx','hoist');Z.n.L.rotation.z=.25;Z.n.R.rotation.z=-.25;const hold=t=>{Z.n.L.rotation.x=Z.n.R.rotation.x=lerp(-1.15,-1.95,t);cs.position.set(0,lerp(1.5,2.15,t),lerp(.98,.95,t));Z.n.b.rotation.x=-.2*t};cs.scale.setScalar(.8);hold(0);await tw(.24,bob);await tw(.38,t=>{bob();hold(t)},ez.back);await tw(.16,bob);cb.on('sfx','whoosh');
  await tw(.42,t=>{bob();const q=Math.min(1,t*2.2);Z.n.L.rotation.x=Z.n.R.rotation.x=lerp(-1.95,-1.1,q);Z.n.b.rotation.x=lerp(-.2,.28,q);Z.n.b.rotation.y=.5*q;cs.position.set(3.7*t,2.15+2.6*t-5*t*t,.95+2.6*t);cs.rotation.z=-t*2.4;cs.scale.setScalar(.8+.3*t)},ez.lin);Z.g.remove(cs);rid(cs);tmp.remove(mo,hal);mo.geometry.dispose();mo.material.dispose();hal.material.dispose();arena.forEach(o=>o.visible=true);a.g.visible=true}
 // 4. back on the ground: his shadow sweeps over, the sack comes down
 alone(false);a.b.visible=a.f.visible=false;cb.on('sfx','bells');
 const G0=new T.Vector3(v.g.position.x,0,v.g.position.z),D0=G0.clone().negate().setY(0),up=big&&v.dr?v.drop||0:0,top=(big?1.9:1.35)*v.s+up,cs=coalSack(),k=big?1.5:1.05*v.s,sd=new T.Mesh(new T.CircleGeometry(1,40),new T.MeshBasicMaterial({color:'#0a1130',transparent:true,opacity:0,depthWrite:false}));sd.rotation.x=-1.57;sd.position.set(G0.x,.085,G0.z);tmp.add(sd,cs);cs.visible=false;Z.n.L.rotation.set(0,0,0);Z.n.R.rotation.set(-2.6,0,0);Z.n.b.rotation.set(0,0,0);
 if(D0.length()<.5)D0.set(0,0,1);D0.normalize();const U0=new T.Vector3(D0.z,0,-D0.x),cd=(big?14.5:9.4)*(wide?.72:1.12),low=(q,y,ly,snap)=>cut(G0.clone().addScaledVector(D0,cd*q).addScaledVector(U0,.9).setY(y),G0.clone().setY(ly),1.1,snap);low(1,big?1.7:1.2,big?4.7+up*.6:3.25,true);low(.94,big?1.6:1.1,big?4.2+up*.6:2.8);goal.off=0;view.off=0;const side=avs.filter(x=>x!==v&&x!==a&&x.g.visible&&x.home.distanceTo(goal.p.clone().setY(0))<2.3);side.forEach(x=>x.g.visible=false);
 const SK=big?.85:.66,sy=(big?7.4:4.35)+up*.75;Z.g.scale.setScalar(SK);Z.g.rotation.set(0,Math.atan2(U0.x,U0.z),0);const pass=tw(1.35,t=>{const q=t*2-1;Z.g.position.copy(G0).addScaledVector(U0,q*10.5).addScaledVector(D0,-.9).setY(sy+.9*q*q);Z.g.rotation.x=-q*.1},ez.lin);
 await wait(.56);cs.visible=true;cb.on('sfx','fall');const y0=sy+.2;await tw(.42,t=>{cs.position.set(G0.x,lerp(y0,top,t*t),G0.z+.1);cs.rotation.set(Math.sin(t*5)*.25,t*1.4,0);cs.scale.setScalar(k*(.6+.4*t));sd.material.opacity=.45*t;sd.scale.setScalar((big?2.3:1.25)*(1.5-.5*t))},ez.lin);tmp.remove(cs,sd);rid(cs);sd.geometry.dispose();sd.material.dispose();
 const m=new T.Vector3(G0.x,top,G0.z+.2),g0=G0.clone().setY(.1),dark=['#17141d','#2c2735','#3d3648'];side.forEach(x=>x.g.visible=true);const back=wait(.36).then(()=>{cb.on('sleigh',{s:'drop',to:v.id});shot('arena');cineK=3.2;wait(.7).then(()=>cineK=0)});kick(.6);stop(110);punch=1;cb.on('sfx','coal');burst(m,64,6.5,.2,dark,1.1);burst(m,26,5,.13,gold);for(let i=0;i<3;i++)wait(i*.06).then(()=>shock(g0,2.6+i*1.8,['#fff','#ffd76a','#ff5a5a'][i],true));if(big)for(let i=0;i<9;i++)burst(m,3,4,.3,dark);
 if(e.r==='hit'){to(v,{fort:-.4},.1);hitFx(v,true,()=>cb.on('hit',{id:v.id,n:e.n,by:a.id}),'#ffb52e',.55)}
 if(e.r==='fort'){if(e.n){to(v,{fort:-.4},.1);burst(m,46,5.5,.22);cb.on('smash',{to:v.id});hitFx(v,true,()=>cb.on('hit',{id:v.id,n:e.n,by:a.id}),'#ffb52e',.55)}else{burst(m,34,5,.2);to(v,{fort:.7},.06).then(()=>to(v,{fort:1},.22));cb.on('block',{to:v.id})}}
 if(e.r==='mirror'){shock(m,2.2,'#bff0ff');cb.on('sfx','clang');cb.on('block',{to:v.id})}
 if(e.r==='dodge')cb.on('dodge',{to:v.id});
 if(e.gave&&e.gave.length)for(const id of e.gave){const w=by(id),p0=w.home.clone().setY(6),b=S(ballM,[0,0,0],.2),q=glow('#ffd76a',1,[0,0,0],.9);tmp.add(b,q);tw(.75,t=>{b.position.set(w.home.x+Math.sin(t*6)*.18*(1-t),lerp(6,1.5*w.s,t),w.home.z+.35);q.position.copy(b.position);if(Math.random()<.5)burst(b.position,1,.3,.08,gold,.3,1)},ez.out).then(()=>{tmp.remove(b,q);q.material.dispose();burst(head(w),20,2.6,.1,gold);shock(head(w),1.5,'#ffd76a');to(w.p,{aR:-2.6,hop:.25},.12,ez.out).then(()=>to(w.p,{aR:0,hop:0},.25));setAmmo(w,Math.min(6,w.ammo+1));cb.on('gave',{to:id})})}
 await pass;trail=false;await back;await wait(.3);cb.on('sleigh',{s:'close'});tmp.remove(Z.g);scrap(Z.n.g);Z.g.traverse(o=>{if(o.isMesh&&!keepG.has(o.geometry))o.geometry.dispose()});tw(.55,t=>light(1-t));await wait(e.gave&&e.gave.length?.5:.3)}
// everything Sleigh Ride needs is built and drawn once, tiny and out of sight, before the match starts, so nothing stutters later
function readySleigh(a){if(!a||a.ride)return;const Z=a.ride=sleighOf(a.ci,a.seat),cs=coalSack(),mo=new T.Mesh(new T.CircleGeometry(1,64),new T.MeshBasicMaterial({map:moonT,transparent:true,fog:false,toneMapped:false,depthWrite:false})),c=new T.PerspectiveCamera(40,1,.1,60);
 Z.g.position.set(0,0,-420);cs.position.set(3,2,-420);mo.position.set(-3,2,-422);sc.add(Z.g,cs,mo);c.position.set(9,4,-400);c.lookAt(0,1,-420);c.updateMatrixWorld();const au=R.shadowMap.autoUpdate;R.shadowMap.autoUpdate=false;R.setViewport(0,0,2,2);R.setScissor(0,0,2,2);R.setScissorTest(true);R.render(sc,c);R.setScissorTest(false);R.setViewport(0,0,Wd,Hd);R.shadowMap.autoUpdate=au;sc.remove(cs,mo);rid(cs);mo.geometry.dispose();mo.material.dispose();Z.g.visible=false}
// the rivals meet: Santa up close, Krampus roaring, then the two of them nose to nose
async function faceoff(cb){const a=avs.find(x=>x.ci===4&&x!==boss),b=avs.find(x=>x.ci===8);if(!a||!b)return;const wide=Wd>Hd,s0=sun.intensity,h0=hemi.intensity,g1=skyU.g.value,big=b===boss,gold=['#ffd76a','#fff','#ffb03a'],red=['#ff5a1a','#ff2438','#ffc62e'];
 const nt=[skyU.a.value,skyU.b.value,skyU.c.value,sc.fog.color,...sc.children.filter(o=>o.name==='mt').map(o=>o.material.color)].map((c,i)=>[c,c.clone(),new T.Color(['#3a2a5c','#1a1f52','#0a1236','#221c4e'][i]||'#141338')]),light=t=>{sun.intensity=lerp(s0,.6,t);hemi.intensity=lerp(h0,.42,t);skyU.g.value=g1*(1-t);nt.forEach(([c,o,q])=>c.copy(o).lerp(q,t))};
 const cut=(p,l,k,snap)=>{cineK=k;goal.p.copy(p);goal.l.copy(l);goal.off=0;if(snap){view.p.copy(p);view.l.copy(l);view.off=0}},near=(v,u,w,y,ly,k,snap)=>{const f=new T.Vector3(Math.sin(v.yaw),0,Math.cos(v.yaw)),r=new T.Vector3(f.z,0,-f.x),q=wide?1:1.62;cut(v.home.clone().addScaledVector(f,u*v.s*q).addScaledVector(r,w*v.s*q).setY(y*v.s),v.home.clone().setY(ly*v.s),k,snap)};
 const show=(...L)=>{for(const x of avs){x.g.visible=L.includes(x);x.w.visible=x.ring.visible=x.am.visible=!L.length}if(!L.length)avs.forEach(x=>x.g.visible=true);if(gf)gf.visible=!L.length;if(beam)beam.visible=!L.length},pose=b.pose;let on=true;const drift=(f)=>(async()=>{const me=drift.id=(drift.id||0)+1;while(on&&drift.id===me){f();await wait(.05)}})();
 cb('dip');await wait(.2);b.pose=null;light(1);show(a);cb('nick');near(a,4,1.5,.85,1.32,1.4,true);near(a,3.3,1.05,.8,1.4,1.4);to(a.p,{aR:-1.9,aL:-.3,lean:.06},.35,ez.back);drift(()=>burst(a.home.clone().add(new T.Vector3(rr(-1.3,1.3),.1,rr(-.6,1.2))),2,.5,.07,gold,5,-1.1));await wait(.34);const st=a.R.localToWorld(new T.Vector3(0,-.75,0));star(st,.3*a.s,'#ffe08a');shock(st,1*a.s,'#ffe08a');await wait(.75);
 show(b);cb('krampus');near(b,4.1,-1.5,.75,1.42,1.5,true);near(b,3.2,-1,.7,1.5,1.5);fire.position.copy(b.home).add(new T.Vector3(0,.5,1.6*b.s));fire.intensity=5;to(b.p,{lean:.2,aL:-.6},.2);sty(b,'plant',12);drift(()=>burst(b.home.clone().add(new T.Vector3(rr(-1.2,1.2)*b.s,.1,rr(-.4,1)*b.s)),2,.5,.08,red,5,-1));await wait(.22);cb('roar');sty(b,'raise',14);to(b.p,{lean:-.3,aR:-2.7,aL:-2.5,sq:-.12},.2,ez.back);b.p.sway=.45;kick(.45);wait(.35).then(()=>kick(.3));await wait(1.25);b.p.sway=0;
 // nose to nose in the middle
 cb('dip');await wait(.12);show(a,b);cb('clash');sty(b,'stare',60);const da=.9*a.s,db=.9*b.s,mid=(da-db)/2,W0=da+db+.72*(a.s+b.s),D=Math.max(W0/(.611*Math.min(1.6,Wd/Hd)),2.75*Math.max(a.s,b.s)/.5),A1=new T.Vector3(-da+mid*0,0,0),B1=new T.Vector3(db,0,0),A0=A1.clone().setX(-da-1.9),B0=B1.clone().setX(db+1.9),cx=(db-da)/2,ly=.98*Math.max(a.s,b.s);
 to(a.p,{turn:lerpA(0,.82-a.yaw,1),aR:-.5,aL:.4,lean:.12},.01);to(b.p,{turn:lerpA(0,-.82-b.yaw,1),aR:.4,aL:-.5,lean:.12,sq:0},.01);a.run=A1;b.run=B1;a.g.position.copy(A0);b.g.position.copy(B0);fire.position.set(db+.6,1,1.5);fire.intensity=3.5;cut(new T.Vector3(cx,ly*.75,D*1.12),new T.Vector3(cx,ly,0),1.1,true);cut(new T.Vector3(cx,ly*.7,D*.97),new T.Vector3(cx,ly,0),1.1);
 const gl=[glow('#ffc23a',3.4*a.s,[-da-.5,1.2*a.s,-1.2],.5),glow('#ff3a1a',3.4*b.s,[db+.5,1.2*b.s,-1.2],.55)];tmp.add(...gl);drift(()=>{burst(new T.Vector3(rr(-da-1.2,-.2),.1,rr(-.5,.8)),1,.5,.07,gold,5,-1);burst(new T.Vector3(rr(.2,db+1.2),.1,rr(-.5,.8)),1,.5,.07,red,5,-1)});
 let hit=0;await tw(.62,t=>{a.g.position.lerpVectors(A0,A1,t);b.g.position.lerpVectors(B0,B1,t);const h=Math.abs(Math.sin(t*Math.PI*2));a.p.hop=h*.16;b.p.hop=h*.13;if(t>=.5&&!hit){hit=1;kick(.18);for(const v of[a,b])burst(v.g.position.clone().setY(.1),12,2.4,.12)}},ez.lin);a.p.hop=b.p.hop=0;
 const m=new T.Vector3(0,1.05*Math.min(a.s,b.s),.75);cb('hit');kick(.55);stop(70);burst(m,30,5.5,.13,gold);burst(m,30,5.5,.13,red);shock(m,2.6,'#ffd76a');wait(.08).then(()=>shock(m,3.8,'#ff4a2a'));for(const v of[a,b])burst(v.g.position.clone().setY(.1),18,3,.14);
 to(a.p,{lean:.34,aR:-1.5,sq:.08},.12,ez.out);to(b.p,{lean:.34,aL:-1.5,sq:.08},.12,ez.out);a.p.sway=b.p.sway=.12;await wait(1.7);cb('dip');await wait(.2);on=false;gl.forEach(g=>{tmp.remove(g);g.material.dispose()});a.p.sway=b.p.sway=0;fire.intensity=0;for(const v of[a,b]){v.run=null;v.g.position.copy(v.home);to(v.p,{turn:0,lean:0,aR:0,aL:0,sq:0,hop:0},.01)}b.pose=pose;show();light(0);cineK=0;shot('arena');view.p.copy(goal.p);view.l.copy(goal.l);view.off=goal.off;cb('close');await wait(.15)}
// he drops back out of the sky at the end of the round
async function dropIn(a,cb){a.away=false;a.p.hop=8;a.b.visible=a.f.visible=true;cb.on('sfx','bells');to(a.p,{aR:-2.6,aL:-2.6,sq:-.18},.05);await tw(.38,t=>{a.p.hop=8*(1-t);if(Math.random()<.6)burst(new T.Vector3(a.home.x+rr(-.3,.3),8*(1-t)*a.s+1.5,a.home.z),1,.4,.1,['#ffd76a','#fff'],.3,1)},ez.in);a.p.hop=0;const g=new T.Vector3(a.home.x,.1,a.home.z);burst(g,40,4,.16);shock(g,2.6,'#ffd76a',true);kick(.12);cb.on('sfx','crunch');to(a.p,{sq:.26,aR:-.3,aL:-.3},.07,ez.out).then(()=>to(a.p,{sq:0,aR:0,aL:0},.32,ez.back));await wait(.25)}
async function miracle(a,cb){const g=new T.Vector3(a.home.x,.1,a.home.z),col=['#ffe08a','#fff','#ffb52e'],ray=(a0,a1,o)=>{const q=new T.CylinderGeometry(a0,a1,7,40,8,true),c=[],p=q.attributes.position,n=q.attributes.normal;for(let i=0;i<p.count;i++){const h=(p.getY(i)+3.5)/7;c.push(1,.8+.12*h,.38+.3*h,o*(1-h)**1.3*(.35+.65*Math.abs(n.getZ(i))))}q.setAttribute('color',new T.Float32BufferAttribute(c,4));return new T.Mesh(q,new T.MeshBasicMaterial({vertexColors:true,transparent:true,opacity:0,side:T.FrontSide,depthWrite:false,fog:false,toneMapped:false}))},bm=ray(.95,1.25,1),bi=ray(.45,.8,1),s0=sun.intensity,h0=hemi.intensity,dim=t=>{sun.intensity=lerp(s0,s0*.55,t);hemi.intensity=lerp(h0,h0*.6,t)};bm.position.set(g.x,3.55,g.z);bi.position.copy(bm.position);tmp.add(bm,bi);
 a.splat.visible=true;to(a.p,{sq:.34,lean:.4,aR:.5,aL:.5},.25);await wait(.4);cb.on('sfx','miracle');if(!reduce)focus(head(a),.26,1);tw(.35,t=>{dim(t);bm.material.opacity=t;bi.material.opacity=t;bm.scale.set(t+.01,1,t+.01);bi.scale.set(t+.01,1,t+.01)},ez.out);const gl=glow('#ffe08a',.1,[g.x,1.2*a.s,g.z+.5],.9);tmp.add(gl);
 await wait(.25);a.splat.visible=a.shut.visible=false;a.eyes.visible=true;for(let i=0;i<3;i++)wait(i*.12).then(()=>shock(g,2+i*1.1,i%2?'#fff':'#ffd24a',true));(async()=>{for(let i=0;i<16;i++){burst(new T.Vector3(g.x+rr(-.8,.8),.2,g.z+rr(-.6,.6)),3,.6,.1,col,5,-1.5);await wait(.05)}})();cb.on('miracle',{id:a.id});tw(.8,t=>{gl.scale.setScalar(.5+3.6*Math.sin(t*3.14))},ez.lin);
 await to(a.p,{hop:.75,sq:-.14,lean:-.12,aR:-2.8,aL:-2.8},.4,ez.out);await wait(.25);to(a.p,{hop:0},.2,ez.in).then(()=>{burst(g,22,3,.13);to(a.p,{sq:.14,aR:0,aL:0,lean:0},.08).then(()=>to(a.p,{sq:0},.25,ez.back))});await tw(.4,t=>{dim(1-t);bm.material.opacity=bi.material.opacity=1-t});for(const o of[bm,bi]){tmp.remove(o);o.geometry.dispose();o.material.dispose()}tmp.remove(gl);gl.material.dispose();await wait(.15)}
// Winter's Edge: the world goes dark, his eyes light up, and he's already past you when the cut lands
// a crescent: thick in the middle, a point at each end, centred on where the blade passes through
const cutG=(()=>{const p=[],ix=[],N=36,A=1.25;for(let i=0;i<=N;i++){const t=i/N*2-1,a=t*A,w=.17*Math.cos(t*Math.PI/2)**.8;p.push(Math.cos(a)*(1.5+w)-1.5,Math.sin(a)*1.5,0,Math.cos(a)*(1.5-w*.35)-1.5,Math.sin(a)*1.5,0);if(i<N){const o=i*2;ix.push(o,o+1,o+2,o+1,o+3,o+2)}}const g=new T.BufferGeometry();g.setAttribute('position',new T.Float32BufferAttribute(p,3));g.setIndex(ix);return g})();keepG.add(cutG);
async function edge(e,cb){const a=by(e.by),v=by(e.to),s=a.s,P0=a.home.clone(),d=v.home.clone().sub(P0).setY(0).normalize(),R=new T.Vector3(d.z,0,-d.x),big=v===boss,s0=sun.intensity,h0=hemi.intensity,wide=Wd>Hd,far=wide?1.15:1.85,col=['#b46bff','#fff','#9fe4ff'];
 const nt=[skyU.a.value,skyU.b.value,skyU.c.value,sc.fog.color,...sc.children.filter(o=>o.name==='mt').map(o=>o.material.color)].map(c=>[c,c.clone()]),C=new T.Color('#1a0c3a'),light=t=>{sun.intensity=lerp(s0,.55,t);hemi.intensity=lerp(h0,.34,t);nt.forEach(([c,o])=>c.copy(o).lerp(C,.86*t))};
 // the camera always sits on his sword side, so the blade is in the picture
 const spot=(u,w,y)=>P0.clone().addScaledVector(d,u*s).addScaledVector(R,w*s).setY(y*s),cam1=(u,w,y,ly,k,snap)=>{cineK=k;goal.p.copy(spot(u*far,w*far,y));goal.l.copy(spot(.15,.3,ly));goal.off=wide?0:Hd*.05;if(snap){view.p.copy(goal.p);view.l.copy(goal.l);view.off=goal.off}};
 const others=avs.filter(x=>x!==a&&x.g.visible),alone=on=>{others.forEach(x=>x.g.visible=!on);if(gf)gf.visible=!on;if(beam)beam.visible=!on;a.w.visible=a.ring.visible=a.am.visible=!on};alone(true);
 const K=a.kat,k0=K.rotation.x,z0=K.rotation.z,tip=(q=1.3)=>K.localToWorld(new T.Vector3(0,.1,q)),turnTo=lerpA(0,yawTo(P0,v.home)-a.yaw,1);
 // 1. he raises the blade beside his face. A glint runs up the steel and his eyes light
 cb.on('edge',{s:'open',e});cb.on('sfx','draw');tw(.3,light);a.p.turn=turnTo;cam1(3.3,1.6,1.2,1.42,3,true);cam1(2.95,1.2,1.1,1.42,1.1);
 to(a.p,{aR:-1.62,aL:-.35,lean:-.06,sq:-.04},.34,ez.back);to(K.rotation,{x:-.02,y:-.34,z:1.25},.34,ez.back);
 let on=true;(async()=>{while(on){const q=spot(rr(-1,1),rr(-1.3,1.3),rr(.05,.5));burst(q,2,.5,.065,col,2.6,-1);await wait(.05)}})();
 await wait(.42);const eye=[-1,1].map(q=>{const g=glow('#c58bff',.1,[0,0,0],1);g.position.copy(spot(.58,q*.165,1.38));tmp.add(g);tw(.28,t=>g.scale.setScalar(.1+.55*s*t));return g});cb.on('sfx','ice');
 const gl=glow('#ffffff',.5*s,[0,0,0],1);tmp.add(gl);await tw(.26,t=>{gl.position.copy(tip(.2+1.15*t));gl.scale.setScalar((.35+.55*Math.sin(t*3.14))*s)});tmp.remove(gl);gl.material.dispose();star(tip(),.42*s,'#e3c8ff');shock(tip(),.7*s,'#fff');cb.on('sfx','slash');
 // 2. he drops low with the blade drawn back
 await wait(.2);cb.on('sfx','whoosh');to(a.p,{aR:.55,aL:-1.1,lean:.36,sq:.17},.26,ez.io);to(K.rotation,{x:2.2,y:0,z:1.25},.26,ez.io);cam1(2.5,2.1,.75,.95,3.4);await wait(.46);on=false;
 // 3. back to the arena, and he's gone in a streak. He stops beside his rival, blade out, where everyone can see him
 alone(false);shot('arena');view.p.copy(goal.p);view.l.copy(goal.l);view.off=goal.off;cineK=0;eye.forEach(g=>{tmp.remove(g);g.material.dispose()});cb.on('edge',{s:'dash',to:v.id});
 // his spot is in the open between them, on whichever side has more room
 const fw=big?2.7:.95*Math.max(1,v.s*.8),ofs=big?1.25:1.02*Math.max(1,v.s*.85),at2=q=>v.home.clone().addScaledVector(d,-fw).addScaledVector(R,q*ofs),room=q=>Math.min(9,...avs.filter(x=>x!==a&&x!==v&&!x.dead).map(x=>x.home.distanceTo(at2(q)))),sd=room(1)>=room(-1)?1:-1,E=at2(sd),side=Math.sign(vA.subVectors(E,v.home).dot(new T.Vector3(1,0,0).applyQuaternion(cam.quaternion)))||1,up=big&&v.dr?v.drop||0:0,A=P0.clone().setY(.95*s),B=E.clone().setY(.95*s+up),L=A.distanceTo(B),sm=(c,o)=>new T.Mesh(G.b,new T.MeshBasicMaterial({color:c,transparent:true,opacity:o,depthWrite:false,fog:false,toneMapped:false})),st=[sm('#ffffff',.95),sm('#9a4dff',.5)];st.forEach(q=>{q.lookAt(new T.Vector3().subVectors(B,A));q.visible=false;tmp.add(q)});
 to(a.p,{lean:.75,aR:.4,sq:-.05},.05);a.run=E;cb.on('sfx','whoosh');await tw(.14,t=>{a.g.position.lerpVectors(P0,E,t);a.p.hop=up*t;st.forEach((q,n)=>{q.visible=true;q.position.lerpVectors(A,B,t*.5);q.scale.set([.035,.13][n]*s,[.05,.3][n]*s,Math.max(.01,L*t))})},ez.in);
 to(a.p,{turn:lerpA(0,yawTo(v.home,P0)+side*.45-a.yaw,1),aR:-1.2,aL:.6,lean:.26,sq:.18},.09,ez.out);to(K.rotation,{x:1.05,y:0,z:.9},.09,ez.out);
 // the streak thins out from behind him
 tw(.3,t=>{st.forEach((q,n)=>{q.position.lerpVectors(A,B,.5+.5*t);q.scale.z=Math.max(.01,L*(1-t));q.material.opacity=[.95,.5][n]*(1-t*.7);if(t===1){tmp.remove(q);q.material.dispose()}})},ez.out);
 // 4. one still moment. The cut opens across his rival, and only then it lands
 const m=head(v);m.y-=.22*v.s;cb.on('edge',{s:'cut',id:v.id});if(!reduce){scale=.35;focus(m,.1,.5)}const cz=big?1.7:1.05*v.s,cr=new T.Mesh(cutG,new T.MeshBasicMaterial({color:'#f6ecff',transparent:true,side:T.DoubleSide,depthWrite:false,depthTest:false,fog:false,toneMapped:false})),cr2=cr.clone();cr2.material=cr.material.clone();cr2.material.color.set('#a35cff');cr2.material.opacity=.7;
 for(const[q,z]of[[cr2,1.16],[cr,1]]){q.renderOrder=q===cr?23:22;q.quaternion.copy(cam.quaternion);q.rotateZ(side>0?.5:2.65);q.position.copy(m).addScaledVector(vA.subVectors(cam.position,m).normalize(),.9);tmp.add(q);tw(.15,t=>q.scale.set(cz*z*(.35+.65*t),cz*z*(.25+.75*t),1),ez.out)}
 await wait(.1);scale=1;light(.4);
 if(e.r==='hit'){to(v,{fort:-.4},.1);burst(m,54,6.5,.16,col);hitFx(v,true,()=>cb.on('hit',{id:v.id,n:e.n,by:a.id}),'#b46bff')}
 if(e.r==='fort'){to(v,{fort:-.5},.1);burst(m,70,6.5,.22);burst(m,26,5,.14,col);kick(.35);stop(70);cb.on('broke',{to:v.id});if(e.n)hitFx(v,true,()=>cb.on('hit',{id:v.id,n:e.n,by:a.id}),'#b46bff')}
 if(e.r==='mirror'){burst(m,44,6,.12,['#fff','#ffd24a','#bff0ff']);shock(m,2.2,'#bff0ff');kick(.2);cb.on('sfx','clang');if(v!==boss&&v.sh.visible)tw(.12,t=>v.sh.scale.setScalar(Math.max(.01,1-t))).then(()=>v.sh.visible=false);cb.on('block',{to:v.id})}
 if(e.r==='dodge')cb.on('dodge',{to:v.id});
 for(let i=0;i<3;i++)wait(i*.06).then(()=>shock(new T.Vector3(v.home.x,.1,v.home.z),(2.2+i*1.3)*(big?1.5:1),i%2?'#fff':'#b46bff',true));
 tw(.34,t=>{cr.material.opacity=1-t;cr2.material.opacity=.7*(1-t);for(const q of[cr,cr2])q.scale.y*=1-t*.12;if(t===1)for(const q of[cr,cr2]){tmp.remove(q);q.material.dispose()}});await wait(.42);cb.on('edge',{s:'close'});tw(.5,t=>light(.4*(1-t)));
 // 5. he flicks the snow off, sheathes, and hops home
 cb.on('sfx','sheath');to(a.p,{aR:.5,lean:.05,sq:0},.13,ez.out).then(()=>to(a.p,{aR:-.5,aL:-.35},.2));to(K.rotation,{x:.35},.14).then(()=>to(K.rotation,{x:k0,y:0,z:z0},.22));burst(tip(.9),10,2,.08,col);await wait(.32);to(a.p,{turn:0},.34);await tw(.36,t=>{a.g.position.lerpVectors(E,P0,t);a.p.hop=up*(1-t)+Math.sin(t*Math.PI)*.8},ez.io);a.run=null;a.p.hop=0;burst(new T.Vector3(P0.x,.1,P0.z),14,2.4,.12);to(a.p,{turn:0,aR:0,aL:0,sq:.12,lean:0},.07).then(()=>to(a.p,{sq:0},.25,ez.back));await wait(.15)}
// icy breath: a cone of blue flakes from one head to another
function breath(s,e,d){let n=0;const v=new T.Vector3();return tw(d,t=>{for(let i=0;i<4;i++){const k=Math.min(1,t*1.5)*Math.random();v.lerpVectors(s,e,k);v.x+=rr(-.5,.5)*k;v.y+=rr(-.4,.5)*k;v.z+=rr(-.3,.3);burst(v,1,.8,.13,['#9fe4ff','#fff','#5cc6f5'],.4,1)}},ez.lin)}
function freezeFx(a){a.ice.visible=true;a.ice.scale.set(.01,.01,.01);tw(.3,t=>a.ice.scale.set(1.5*Math.max(.01,t),2*Math.max(.01,t),1.35*Math.max(.01,t)),ez.back);burst(head(a),34,4,.13,['#bdeeff','#fff']);shock(head(a),2,'#7fdcff');kick(.12);freezeCb&&freezeCb(a.id)}let freezeCb=null,flapCb=null;
async function bossAct(B,cb){const a=boss;if(!a||a.dead)return;if(a.dr)return dragonAct(B,cb);const vs=B.out.map(o=>[by(o[0]),o[1],o[2]]),mid=vs.length?vs.reduce((s,v)=>s.add(v[0].home),new T.Vector3()).multiplyScalar(1/vs.length):new T.Vector3();
 const land=()=>{for(const[v,r,n]of vs){if(r==='hit')hitFx(v,n>1||B.k==='slam',()=>cb.on('hit',{id:v.id,n,by:'boss'}));if(r==='block'){burst(new T.Vector3(v.home.x,.8,v.home.z),20,3.4,.13);to(v,{fort:.7},.06).then(()=>to(v,{fort:1},.2));cb.on('block',{to:v.id})}if(r==='smash'){burst(new T.Vector3(v.home.x,.8,v.home.z),44,5,.2);to(v,{fort:-.4},.1);cb.on('smash',{to:v.id});hitFx(v,true,()=>cb.on('hit',{id:v.id,n,by:'boss'}))}if(r==='dodge')cb.on('dodge',{to:v.id});if(r==='mirror'){shock(head(v),2.4,'#7fdcff');cb.on('mirror',{to:v.id});const n2=n;fly(head(v),head(a),false,.4).then(()=>hitFx(a,true,()=>cb.on('hit',{id:'boss',n:n2,by:v.id})))}if(r==='frost')freezeFx(v)}};
 a.pose=null;
 if(B.k==='boulder'){to(a.p,{aR:-2.95,aL:-2.95,lean:-.32,sq:.16},.36,ez.back);await wait(.42);to(a.p,{aR:-.3,aL:-.3,lean:.5,sq:-.14},.11,ez.out).then(()=>to(a.p,{aR:0,aL:0,lean:0,sq:0},.5,ez.back));cb.on('sfx','whoosh');await Promise.all(vs.map(([v])=>{const s=head(a);s.y+=1.1*a.s;s.z+=.6;return fly(s,head(v),true,.62)}));cb.on('sfx','ko');kick(.45);stop(80);land();await wait(.6)}
 if(B.k==='feast'){const g=gift2('#22b573','#ffd24a');tmp.add(g);const m=head(a);m.z+=.75*a.s;m.y-=.15;g.scale.setScalar(1.1);to(a.p,{turn:0,aR:-1.7,aL:-1.7},.3);await tw(.45,t=>g.position.lerpVectors(new T.Vector3(a.home.x-1.4,1.2,a.home.z),m,t),ez.out);if(B.ok){for(let i=0;i<3;i++){cb.on('sfx','crunch');to(a.p,{sq:.14},.08).then(()=>to(a.p,{sq:0},.1));burst(m,9,2.4,.1,['#22b573','#ffd24a','#fff']);g.scale.setScalar(1.1-(i+1)*.36);await wait(.24)}tmp.remove(g);for(let i=0;i<3;i++)wait(i*.1).then(()=>shock(new T.Vector3(a.home.x,.1,a.home.z),3+i*1.6,'#8dffbb',true));burst(head(a),36,4,.14,['#8dffbb','#fff'])}else{cb.on('sfx','block');tmp.remove(g);burst(g.position,46,5.5,.15,['#22b573','#ffd24a','#fff']);kick(.2);to(a.p,{lean:-.5},.1,ez.out).then(()=>to(a.p,{lean:0},.4,ez.back))}cb.on('feast',B);await wait(.6);to(a.p,{aR:0,aL:0,turn:0},.3)}
 if(B.k==='swipe'){to(a.p,{turn:lerpA(0,yawTo(a.home,mid)-a.yaw,1)*.8,aR:-3.1,lean:-.3,sq:.12},.4,ez.back);sty(a,'back',12);await wait(.5);cb.on('sfx','whoosh');const s=a.home.clone(),e=s.clone().lerp(mid,.42);to(a.p,{aR:-.9,lean:.6,sq:-.12},.13,ez.out);sty(a,'swing',26);await tw(.16,t=>a.g.position.lerpVectors(s,e,t),ez.out);
  for(const[v]of vs){const h=head(v);for(let i=-1;i<2;i++)claw(new T.Vector3(h.x+i*.32,h.y+.1,h.z+.5),i)}land();kick(.35);stop(80);await wait(.5);sty(a,null);to(a.p,{turn:0,aR:0,lean:0,sq:0},.35);await tw(.4,t=>a.g.position.lerpVectors(e,s,t))}
 if(B.k==='slam'){to(a.p,{sq:.3,aR:-.6,aL:-.6},.3);await wait(.36);cb.on('sfx','whoosh');to(a.p,{sq:-.15,aR:-3,aL:-3},.2);await tw(.42,t=>a.drop=2.6*t,ez.out);await tw(.17,t=>a.drop=2.6*(1-t),ez.in);a.drop=0;to(a.p,{sq:.4,aR:-.5,aL:-.5},.06).then(()=>to(a.p,{sq:0,aR:0,aL:0},.5,ez.back));kick(.8);stop(90);cb.on('sfx','ko');cb.on('slam');const g=new T.Vector3(a.home.x,.1,a.home.z+1);burst(g,90,9,.26);for(let i=0;i<4;i++)wait(i*.08).then(()=>shock(g,5+i*3.2,i%2?'#fff':'#ffb08a',true));await wait(.16);for(const[v]of vs)burst(new T.Vector3(v.home.x,.1,v.home.z),16,4.5,.18,null,1.5);land();await wait(.55)}
 if(B.k==='frost'){to(a.p,{lean:-.35,sq:-.1,aR:.4,aL:.4,turn:lerpA(0,yawTo(a.home,mid)-a.yaw,1)*.8},.35);await wait(.42);to(a.p,{lean:.5,sq:.1},.12);cb.on('sfx','wind');await Promise.all(vs.map(([v])=>breath(head(a),head(v),.75)));cb.on('sfx','ice');land();await wait(.35);to(a.p,{lean:0,sq:0,aR:0,aL:0,turn:0},.35)}
 vs.forEach(([v])=>v.warn.visible=false);await wait(.25)}
// ---- Frostfang's entrance and attacks
const mouth=a=>a.mg.getWorldPosition(new T.Vector3());
async function roar(a,cb,sc2=1){a.ds='roar';a.dq=14;cb&&cb.on('sfx','droar');kick(.3*sc2);for(let i=0;i<4;i++)wait(i*.11).then(()=>shock(mouth(a),2.4+i*1.5,i%2?'#fff':'#7feaff'));burst(mouth(a),40,6,.13,['#bff4ff','#fff','#5fd8ff'],.6,2);await wait(.75)}
async function arrive(a){a.fx=1;a.ds='stoop';a.dq=9;a.drop=15;const h=a.home,s=new T.Vector3(h.x-5,0,h.z-7);a.g.position.copy(s);await wait(1);tw(1.15,t=>{a.g.position.lerpVectors(s,h,t)},ez.out);await tw(.8,t=>a.drop=lerp(15,2.6,t),ez.io);a.ds='flare';a.dq=16;kick(.15);burst(new T.Vector3(h.x,.1,h.z+.6),40,5,.18,null,.5);await tw(.42,t=>a.drop=2.6*(1-t),ez.in);a.drop=0;a.ds='tail';a.dq=12;kick(.75);for(let i=0;i<4;i++)shock(new T.Vector3(h.x,.1,h.z),4+i*2.6,i%2?'#fff':'#7feaff',true);burst(new T.Vector3(h.x,.3,h.z),110,8.5,.24);to(a.p,{sq:.3},.08).then(()=>to(a.p,{sq:0},.35,ez.back));await wait(.4);a.ds='roar';a.dq=9;kick(.3);for(let i=0;i<9;i++)wait(i*.15).then(()=>shock(mouth(a),2.4+i*1.5,i%2?'#fff':'#7feaff'));burst(mouth(a),50,6,.13,['#bff4ff','#fff','#5fd8ff'],.6,2);await wait(1.7);a.ds=null;a.fx=0}
// one big icicle, point down
function icicle(l){const g=new T.Group(),m=mesh(shard(l,l*.2),crys,[0,0,0],[1,1,1],[Math.PI,0,0]);m.position.y=l;g.add(m,ink2(m));return g}
const ink2=m=>{const o=ink(m.geometry);o.position.copy(m.position);o.rotation.copy(m.rotation);return o};
function beamOf(){const g=new T.Group(),L=(r,c,o)=>{const q=new T.CylinderGeometry(r,r*.45,1,16,1,true);q.rotateX(Math.PI/2);q.translate(0,0,.5);const m=new T.Mesh(q,new T.MeshBasicMaterial({color:c,transparent:true,opacity:o,blending:o<.9?T.AdditiveBlending:T.NormalBlending,depthWrite:false,side:T.DoubleSide,toneMapped:false,fog:false}));g.add(m);return m};L(.62,'#1aa6ff',.38);L(.4,'#5fdcff',.6);L(.2,'#ffffff',.95);tmp.add(g);return g}
async function dragonAct(B,cb){const a=boss,H=a.home,vs=B.out.map(o=>[by(o[0]),o[1],o[2]]).filter(v=>v[0]),ground=v=>new T.Vector3(v.home.x,.12,v.home.z),mid=vs.length?vs.reduce((s,v)=>s.add(v[0].home),new T.Vector3()).multiplyScalar(1/vs.length):new T.Vector3();a.fx=1;
 const land=([v,r,n])=>{const g=ground(v),c=g.clone().setY(.8);
  if(r==='hit')hitFx(v,n>1,()=>cb.on('hit',{id:v.id,n,by:'boss'}));
  if(r==='block'){burst(c,16,3.2,.12);to(v,{fort:.75},.06).then(()=>to(v,{fort:1},.2));cb.on('block',{to:v.id})}
  if(r==='break'){burst(c,46,5,.2);shock(c,2,'#bff4ff');to(v,{fort:-.5},.12);cb.on('broke',{to:v.id})}
  if(r==='smash'){burst(c,44,5,.2);to(v,{fort:-.4},.1);cb.on('smash',{to:v.id});hitFx(v,true,()=>cb.on('hit',{id:v.id,n,by:'boss'}))}
  if(r==='dodge')cb.on('dodge',{to:v.id});
  if(r==='mirror'){shock(head(v),2.4,'#7fdcff');cb.on('mirror',{to:v.id});fly(head(v),head(a),false,.4).then(()=>hitFx(a,true,()=>cb.on('hit',{id:'boss',n,by:v.id})))}};
 if(B.k==='icicle'){await roar(a,cb,.7);const L=[];for(const o of vs){const v=o[0];for(let i=0;i<3;i++){const c=icicle(i?.8:1.5),p=ground(v);p.x+=i?(i*2-3)*.55:0;p.z+=i?.35:0;p.y=i?4.6+i*.3:4.2;c.position.copy(p);c.scale.setScalar(.01);tmp.add(c);L.push({c,p,o,i});wait(i*.07).then(()=>tw(.3,t=>c.scale.setScalar(Math.max(.01,t)),ez.back))}}cb.on('sfx','ice');v1shadow(vs);await wait(.62);
  await Promise.all(L.map(async(q,k)=>{await wait((q.i?.12+q.i*.05:0)+Math.floor(k/3)*.07);await tw(.2,t=>{q.c.position.y=lerp(q.p.y,.35,t)},ez.in);tmp.remove(q.c);burst(ground(q.o[0]).setY(.4),q.i?10:30,5,.16,['#bff0ff','#fff','#7fd8ff']);if(!q.i){kick(.22);stop(35);cb.on('sfx','shatter');shock(ground(q.o[0]),2.4,'#9fe8ff',true);land(q.o)}}));a.ds=null;await wait(.6)}
 if(B.k==='beam'){a.ds='beam';a.dq=8;cb.on('sfx','charge');const sk=.55;for(let i=0;i<14;i++)wait(i*.04).then(()=>{const m=mouth(a);burst(m.add(new T.Vector3(rr(-1.5,1.5),rr(-.8,1),rr(.2,1.4))),1,.2,.12,['#9ff0ff','#fff'],.2,-1)});await wait(sk);
  // guards who can hold it raise one shared wall of light
  const T0=[...vs].sort((p,q)=>p[0].home.x-q[0].home.x),x0=T0.length?T0[0][0].home.x-1.6:-2,x1=T0.length?T0[T0.length-1][0].home.x+1.6:2,b=beamOf(),gz=mid.z,done2=new Set();a.ds='gape';a.dq=22;cb.on('sfx','dbreath');cb.on('beam',B);kick(.25);
  await tw(.95,t=>{const m=mouth(a),x=lerp(x0,x1,t);let z=gz;if(T0.length){let bd=1e9;for(const o of T0){const d=Math.abs(o[0].home.x-x);if(d<bd){bd=d;z=o[0].home.z}}}b.tz=b.tz===undefined?z:lerp(b.tz,z,.25);const e=new T.Vector3(x,B.ok?1:.35,b.tz-(B.ok?1.05:0));b.position.copy(m);b.lookAt(e);const w=1+Math.sin(now*50)*.1;b.scale.set(w,w,m.distanceTo(e));a.p.turn=Math.atan2(x-H.x,b.tz-H.z)*.55;kick(.13);burst(e,B.ok?5:4,B.ok?4.5:3.4,.15,['#9ff0ff','#fff','#4fd2ff'],1.1,6);for(const o of T0)if(!done2.has(o)&&x>=o[0].home.x){done2.add(o);if(B.ok)shock(ground(o[0]).setY(1).add(new T.Vector3(0,0,-.9)),2.2,'#9ff4ff');land(o)}},ez.lin);T0.forEach(o=>{if(!done2.has(o))land(o)});
  b.children.forEach(m=>{const o=m.material.opacity;tw(.18,t=>m.material.opacity=o*(1-t))});await wait(.2);b.traverse(m=>{if(m.isMesh){m.geometry.dispose();m.material.dispose()}});tmp.remove(b);if(B.ok){cb.on('held',B);for(let i=0;i<3;i++)shock(new T.Vector3(mid.x,1,mid.z-1),3+i*2,'#9ff4ff');cb.on('sfx','block');to(a.p,{lean:-.4},.12).then(()=>to(a.p,{lean:0},.4,ez.back))}a.ds=null;to(a.p,{turn:0},.35);await wait(.5)}
 if(B.k==='tail'){cb.on('sfx','dgrowl');a.ds='tail';a.dq=16;to(a.p,{turn:-.7},.3);await wait(.36);const s=H.clone(),e=s.clone().lerp(new T.Vector3(mid.x*.5,0,mid.z),.5);cb.on('sfx','whoosh');await tw(.24,t=>{a.g.position.lerpVectors(s,e,t);a.drop=Math.sin(t*Math.PI)*.8},ez.io);a.drop=0;a.ds='spin';a.dq=30;cb.on('sfx','whoosh');let hitd=0;await tw(.62,t=>{a.p.turn=-.7+t*(Math.PI*2+.7);a.d.tw=Math.sin(t*Math.PI)*-.12;const q=e.clone();q.x+=Math.sin(a.p.turn+Math.PI)*2.6;q.z+=Math.cos(a.p.turn+Math.PI)*2.6;q.y=.15;burst(q,4,3.6,.17);if(t>.42&&!hitd){hitd=1;kick(.4);stop(50);cb.on('sfx','ko');for(let i=0;i<2;i++)shock(new T.Vector3(e.x,.12,e.z),6+i*3,i?'#fff':'#9fe8ff',true);for(const o of vs){if(o[1]==='jump'){to(o[0].p,{hop:1.05},.17,ez.out).then(()=>to(o[0].p,{hop:0},.2,ez.in));cb.on('jump',{to:o[0].id})}else land(o)}}},ez.io);a.p.turn=0;a.d.tw=0;a.ds=null;await wait(.3);await tw(.4,t=>{a.g.position.lerpVectors(e,s,t);a.drop=Math.sin(t*Math.PI)*.7});a.drop=0}
 if(B.k==='fly'){if(B.down){a.up=false;a.ds='fall';a.dq=18;cb.on('sfx','dhurt');a.p.sway=.6;const d0=a.drop||0;await tw(.4,t=>a.drop=d0*(1-t)+Math.sin(t*Math.PI)*.25,ez.in);a.drop=0;a.p.sway=0;kick(.75);stop(80);cb.on('sfx','ko');cb.on('fell',B);for(let i=0;i<4;i++)shock(new T.Vector3(H.x,.1,H.z),4+i*2.4,i%2?'#fff':'#ffd24a',true);burst(new T.Vector3(H.x,.3,H.z+.6),100,8,.24);to(a.p,{sq:.35},.06).then(()=>to(a.p,{sq:0},.45,ez.back));a.ds='tired';await wait(.8)}
  else{a.ds='roar';a.dq=10;cb.on('sfx','dgrowl');const d0=a.drop||0;await tw(.55,t=>a.drop=lerp(d0,2.1,t),ez.out);cb.on('soar',B);await wait(.35);a.ds=null;a.pose='dive'}}
 if(B.k==='dive'){const d0=a.drop||0;a.ds='roar';a.dq=12;cb.on('sfx','droar');await wait(.4);a.ds='fly';a.wp=.02;a.dq=14;cb.on('sfx','whoosh');await tw(.55,t=>a.drop=lerp(d0,9.5,t),ez.in);a.ds='stoop';a.dq=14;v1shadow(vs,.7);await wait(.6);const s=H.clone(),e=vs.length?mid.clone().lerp(H,.16):new T.Vector3(0,0,-1);cb.on('sfx','whoosh');a.g.position.copy(e.clone().lerp(s,.8));const p0=a.g.position.clone();await tw(.24,t=>{a.g.position.lerpVectors(p0,e,t);a.drop=9.5*(1-t)},ez.in);a.drop=0;a.up=false;a.ds='tail';kick(.9);stop(100);cb.on('sfx','ko');cb.on('sfx','big');for(let i=0;i<4;i++)wait(i*.06).then(()=>shock(new T.Vector3(e.x,.1,e.z),4+i*3,i%2?'#fff':'#7feaff',true));burst(new T.Vector3(e.x,.3,e.z),120,9.5,.26);to(a.p,{sq:.4},.06).then(()=>to(a.p,{sq:0},.45,ez.back));vs.forEach(land);await wait(.6);a.ds='fly';await tw(.55,t=>{a.g.position.lerpVectors(e,s,t);a.drop=Math.sin(t*Math.PI)*1.8});a.drop=0;a.ds=null;shock(new T.Vector3(H.x,.1,H.z),3,'#fff',true)}
 if(B.k==='armor'){const sh=a.shell,c=new T.Vector3(H.x,1.1*a.s,H.z);if(B.ok){sh.hot=1;kick(.2);await wait(.3);cb.on('sfx','shatter');cb.on('sfx','big');kick(.6);stop(90);sh.on=false;sh.k=0;burst(c,120,8,.27,['#bff0ff','#fff','#6fd6ff']);for(let i=0;i<3;i++)shock(c,3+i*2.4,i?'#fff':'#ffd24a');cb.on('crack',B);a.ds='fall';cb.on('sfx','dhurt');a.p.sway=1;await wait(.45);a.p.sway=0;a.ds='tired';await wait(.6)}
  else{sh.hot=2.2;cb.on('sfx','charge');for(let i=0;i<3;i++){shock(c,2+i,'#7feaff');kick(.14);await wait(.17)}cb.on('sfx','shatter');cb.on('sfx','ko');cb.on('boom',B);sh.on=false;sh.k=0;a.ds='roar';a.dq=30;cb.on('sfx','droar');kick(.7);stop(80);burst(c,120,10,.27,['#bff0ff','#fff','#6fd6ff']);for(let i=0;i<4;i++)shock(new T.Vector3(H.x,.1,H.z),5+i*3,i%2?'#fff':'#7feaff',true);
   await Promise.all(vs.map(async(o,i)=>{const q=mesh(shard(1.1,.2),crys,[0,0,0]),p0=c.clone(),p1=head(o[0]);tmp.add(q);q.quaternion.setFromUnitVectors(new T.Vector3(0,1,0),p1.clone().sub(p0).normalize());await tw(.26+i*.02,t=>q.position.lerpVectors(p0,p1,t),ez.lin);tmp.remove(q);land(o)}));a.ds=null;await wait(.55)}}
 if(a.ds!=='tired')a.ds=null;a.fx=0;vs.forEach(([v])=>v.warn.visible=false);await wait(.25)}
// shadows that gather under whoever is about to be hit from above
function v1shadow(vs,d=.6){for(const[v]of vs){const m=new T.Mesh(new T.CircleGeometry(1.15,32),new T.MeshBasicMaterial({color:'#0f2148',transparent:true,opacity:0,depthWrite:false}));m.rotation.x=-1.57;m.position.set(v.home.x,.06,v.home.z);tmp.add(m);tw(d,t=>{m.material.opacity=.5*t;m.scale.setScalar(1.5-.6*t);if(t===1)wait(.15).then(()=>{tmp.remove(m);m.geometry.dispose();m.material.dispose()})})}}
const claws=[];for(let i=0;i<9;i++){const s=new T.Shape();s.moveTo(0,.8);s.quadraticCurveTo(.16,0,0,-.8);s.quadraticCurveTo(.02,0,0,.8);const m=new T.Mesh(new T.ShapeGeometry(s),new T.MeshBasicMaterial({color:'#fff',transparent:true,depthTest:false,side:T.DoubleSide,toneMapped:false,fog:false}));m.renderOrder=22;m.visible=false;sc.add(m);claws.push(m)}let cli=0;
function claw(p,i){const m=claws[cli=(cli+1)%9];m.visible=true;m.position.copy(p);tw(.3,t=>{m.quaternion.copy(cam.quaternion);m.rotateZ(-.5);m.scale.set(1.9*(1-t),1.5*Math.min(1,t*5),1);m.material.color.set(t<.25?'#fff':'#ff4d5e');if(t===1)m.visible=false},ez.lin)}
// shows who the boss is about to hit, and his stance
// on every difficulty his pose is an honest tell. Target circles only show on Easy
function intent(I,dif=0){avs.forEach(a=>a.warn.visible=!!I&&!dif&&I.to.includes(a.id)&&!a.dead);const a=boss;if(!a||a.dead)return;a.pose=I?I.k:null;a.pk=0;a.p.turn=a.p.lean=0;a.tired=I&&['rest','stun','crash'].includes(I.k);if(a.dr){a.up=!!I&&(I.k==='fly'||I.k==='dive');a.ds=null;a.shell.on=!!I&&I.k==='armor';a.shell.hot=0}if(I&&I.k==='stun')freezeFx(a);else a.ice.visible=false}
function win(ids){avs.forEach(a=>a.st=null);avs.forEach(a=>{a.warn.visible=a.ice.visible=false});mode='win';const a=by(ids[0]);if(!a)return;ids.forEach(i=>{const v=by(i);v.splat.visible=false;v.shut.visible=false;v.eyes.visible=true;if(!v.dead)return;v.dead=false;v.shut.visible=false;v.eyes.visible=true;v.mound.visible=false;v.p.sink=0});a.splat.visible=false;a.party=true;ids.forEach(i=>{const v=by(i);v.party=true;if(v.kat)to(v.kat.rotation,{x:.75,y:.5,z:1.2},.35,ez.back)});orbit={c:a.home.clone(),t:0,s:Math.max(1,(a.s||1)/1.35)};let n=0;const pop=()=>{if(!orbit||n++>14)return;burst(new T.Vector3(a.home.x+rr(-1.6,1.6),2.9*orbit.s,a.home.z+rr(-1.4,1.4)),22,3.5,.085,['#e5344b','#ffd24a','#1d9bf0','#22b573','#fff'],1,5);wait(.4).then(pop)};pop()}
function aim(id,g,ally){const m=by(mine),v=id&&by(id);if(m&&!m.dead){const t=v?cl(lerpA(0,yawTo(m.home,v.home)-m.yaw,1),-.9,.9):0;m.look=t*.55;to(m.p,{turn:t*.7},.22)}avs.forEach(a=>{const on=a.id===id;if(on&&!a.aim.visible)tw(.25,t=>a.aim.scale.setScalar(1.7-.7*t),ez.out);a.aim.visible=on;a.aim.children.forEach(c=>c.material.color.set(ally?'#1fbf78':g?'#ff8a00':'#ff2442'))})}
const v3=new T.Vector3();
function screen(id){const a=id==='gift'?null:by(id);if(id==='gift'){if(!gf)return null;v3.set(0,.9,0)}else{if(!a)return null;v3.set(a.g.position.x,((a.ci===8?2.72:a.ci===12?2.5:2.38)+a.p.sink*.85+(a.dead?.15:0))*a.s,a.g.position.z)}v3.project(cam);return{x:(v3.x+1)/2*Wd,y:(1-v3.y)/2*Hd}}
const foot2=id=>{const a=by(id);if(!a)return null;v3.set(a.home.x,0,a.home.z+.95*a.s).project(cam);return{x:(v3.x+1)/2*Wd,y:(1-v3.y)/2*Hd}};
const body=id=>{const a=by(id);v3.set(a.g.position.x,.9,a.g.position.z).project(cam);return{x:(v3.x+1)/2*Wd,y:(1-v3.y)/2*Hd}};
// ---- frame
let slow=0,frames=0;
function step(raw){
 const dt=raw*scale;now+=dt;
 for(const w of tws.slice()){w.t+=dt;const t=cl(w.t/w.d);w.f(w.e(t)===undefined?t:t>=1?1:w.e(t));if(t>=1){const k=tws.indexOf(w);if(k>=0){tws.splice(k,1);w.r()}}}
 for(const a of hero?[...avs,hero]:avs){const p=a.p,i=Math.sin(now*2.4+a.ph),blink=(now+a.ph)%3.7<.12;let hop=p.hop,ar=p.aR,al=p.aL;
  if(a.tired&&!a.dead){p.lean=lerp(p.lean,.34+Math.sin(now*5)*.05,.08);ar+=-.25;al+=-.25;a.h.rotation.z=Math.sin(now*3)*.12;if(Math.random()<dt*2.2){vA.copy(head(a));vA.y+=.6*a.s;burst(vA,3,1.6,.1,['#ffd24a','#fff'],1,2)}}
  let zR=.24+i*.05,zL=-.24-i*.05,hx=0,sx=1,sy=1,rz=0;if(a===boss){if(!a.hold){a.hold=S(ballM,[0,2.55,.12],.01);a.hold.add(ink(a.hold.geometry));a.b.add(a.hold)}a.hk=lerp(a.hk||0,a.pose==='boulder'&&!a.dead?a.pk||0:0,.2);a.hold.visible=a.hk>.03;a.hold.scale.setScalar(Math.max(.01,.52*a.hk))}
  if(a.ci===8&&a!==boss&&a!==hero&&!a.dead&&Math.random()<dt*2.5){vA.set(a.g.position.x+rr(-.6,.6),.1,a.g.position.z+rr(-.5,.5));burst(vA,1,.3,.07,['#ffc62e'],5,-.4)}
  if(a.ci===12&&a!==hero&&!a.dead&&Math.random()<dt*(a.low?16:2)){vA.set(a.g.position.x+rr(-.6,.6),.2,a.g.position.z+rr(-.5,.5));burst(vA,1,.3,.07,['#b46bff','#dff0ff'],5,-.3)}
  if(a===boss&&a.pose&&!a.dead&&!a.tired){a.pk=Math.min(1,(a.pk||0)+dt*1.8);const k=a.pk*(2-a.pk),w=Math.sin(now*9)*.06;
   if(a.pose==='swipe'){ar=lerp(ar,-2.85+w*2,k);zR=lerp(zR,.75,k);zL=lerp(zL,-.6,k);rz=.16*k;p.turn=lerp(p.turn,.3*k,.12)}
   if(a.pose==='boulder'){ar=lerp(ar,-3.05,k);al=lerp(al,-3.05,k);zR=lerp(zR,.12,k);zL=lerp(zL,-.12,k);rz=w*.6;if(Math.random()<dt*5){vA.copy(head(a));vA.y+=1.3*a.s;burst(vA,1,.7,.12,null,.3,3)}}
   if(a.pose==='slam'){zR=lerp(zR,1.25+w,k);zL=lerp(zL,-1.25-w,k);p.lean=lerp(p.lean,.16*k,.12);sy*=1-.27*k+w*.35;sx*=1+.16*k;0}
   if(a.pose==='frost'){ar=lerp(ar,.75,k);al=lerp(al,.75,k);p.lean=lerp(p.lean,-.3*k,.12);hx=-.3*k;sx*=1+.13*k+w*.6;if(Math.random()<dt*22*k){vA.copy(head(a));vA.z+=.7*a.s;burst(vA,1,1.3,.15,['#7fd8ff','#fff','#b8ecff'],.6,.5)}}
   if(a.pose==='guard'){ar=lerp(ar,-1.75,k);al=lerp(al,-1.75,k);zR=lerp(zR,-.75,k);zL=lerp(zL,.75,k);p.lean=lerp(p.lean,.3*k,.12);hx=.62*k}
   if(a.pose==='feast'){p.turn=lerp(p.turn,-1.25*k,.12);ar=lerp(ar,1.5+w*4,k);al=lerp(al,1.5-w*4,k)}}
  if(a.party){hop=Math.abs(Math.sin(now*6))*.45;ar=al=-2.9+Math.sin(now*12)*.3}
  a.g.position.y=a.drop||0;if(a.warn.visible)a.warn.scale.setScalar(1+Math.sin(now*7)*.07);a.b.position.y=hop+p.sink;a.f.position.y=hop*.94+p.sink*.5;a.f.rotation.x=hop*.5;a.g.rotation.y=a.yaw+p.turn+(a===hero?.12+Math.sin(now*.6)*.16:0);
  const o=a.sp,sdt=Math.min(dt,.033),dy=(hop-(a.lh||0))/Math.max(sdt,.004);a.lh=hop;const k1=170,c1=11;o.vx+=(-k1*(o.x+p.lean*.75)-c1*o.vx)*sdt;o.x+=o.vx*sdt;o.vy+=(-k1*(o.y+cl(dy*.02,-.12,.12))-c1*o.vy)*sdt;o.y+=o.vy*sdt;
  const q=p.sq+o.y*.6-(a.dead?0:i*.022);a.b.scale.set(1+q*.6,1-q,1+q*.6);a.b.rotation.x=p.lean;a.b.rotation.z=Math.sin(now*34)*.13*p.sway;a.h.rotation.z=a.dead?Math.sin(now*2)*.12:i*.035;a.h.rotation.x=a.dead?0:cl(o.x*.8,-.6,.6)+(a.hx=lerp(a.hx||0,hx,.2));a.hy=lerp(a.hy||0,a.look||Math.sin(now*.7+a.ph)*.16,.12);a.h.rotation.y=a.dead?0:a.hy+(p.owl||0);if(a.glo&&a.glo.visible)a.glo.children.forEach((g,i)=>g.scale.setScalar(.62+Math.sin(now*7)*.07));
  a.R.rotation.set(ar,0,zR);a.L.rotation.set(al,0,zL);if(a.scy)grip(a,Math.min(dt,.05));
  if(a===boss){a.b.scale.x*=sx;a.b.scale.z*=sx;a.b.scale.y*=sy;a.b.rotation.z+=rz}a.eyes.scale.y=blink&&!a.dr?.12:1;if(a.dr)drag(a,Math.min(dt,.05));
  a.w.position.y=(a.fort-1)*1.12;a.w.visible=a.fort>-.3&&!a.noFort&&!(a.drop>.02);a.w.children.forEach(c=>{if(c.material===inkM)c.visible=a.fort>.3});a.aim.rotation.z=now*.9}
 if(gf&&!tws.some(w=>0))gf.rotation.y+=dt*.8;
 const wx=.35+stm*3+gust*9,wy=1+stm*1.6+gust*2;for(let i=0;i<flakeN;i++){const k=i*3,s=.6+(i%7)*.1;flP[k]+=dt*s*(wx+Math.sin(now+i)*.3);flP[k+1]-=dt*s*wy;if(flP[k+1]<0){flP[k+1]=13;flP[k]=rr(-14,14)}if(flP[k]>14)flP[k]-=28}flG.attributes.position.needsUpdate=true;
 for(let i=0;i<PN;i++){const q=ps[i];if(q.l>0){q.t+=dt;q.vy-=q.g*dt;q.x+=q.vx*dt;q.y+=q.vy*dt;q.z+=q.vz*dt;if(q.y<.03){q.y=.03;q.vy=0;q.vx*=.8;q.vz*=.8}const s=q.s*Math.max(0,1-q.t/q.l);if(q.t>=q.l)q.l=0;dum.position.set(q.x,q.y,q.z);dum.rotation.set(q.r+q.t*6,q.r,q.t*4);dum.scale.set(s,q.f?s*.35:s,s);dum.updateMatrix();pm.setMatrixAt(i,dum.matrix);q.z0=0}else if(q.z0===0||q.z0===undefined){q.z0=1;dum.scale.setScalar(0);dum.updateMatrix();pm.setMatrixAt(i,dum.matrix)}}pm.instanceMatrix.needsUpdate=true;
 for(const aura of Object.values(auraOf))if(aura.visible){aura.r1.rotation.z=now*.16;aura.r2.rotation.z=-now*.24;const q=Math.sin(now*2.1);aura.gl.scale.setScalar(5.2+q*.35);aura.r1.scale.setScalar(1+q*.04);aura.ring2.scale.setScalar(1+((now*.45)%1)*.55);aura.ring.scale.setScalar(1+q*.02);if(Math.random()<dt*20){const t=Math.random()*6.28;vA.set(Math.cos(t)*1.15,.1,Math.sin(t)*1.1);burst(vA,1,.35,.085,aura===auraOf[12]?['#b46bff','#e6f4ff']:['#ffc62e','#ffe9a0'],6.5,-.6)}}
 for(const[g,o]of bulbs)g.material.opacity=.5+.35*Math.sin(now*2.2+o);
 smoke.forEach((s,i)=>{const t=(now*.16+i/7)%1;s.position.set(-7.95+t*1.4+Math.sin(t*6+i)*.15,hill(-8.6,-8.8)+5.2+t*3.2,-9.95);s.scale.setScalar(.6+t*1.9);s.material.opacity=.32*(1-t)});
 // camera
 if(orbit){orbit.t+=raw;const t=Math.sin(orbit.t*.4)*.55,w0=Wd>Hd,H=w0?Hd*.62:Math.max(150,wb.b-wb.t),d=3.5*orbit.s*Hd/(2*Math.tan(cam.fov*Math.PI/360)*H),sh=w0?-d*.2:0;goal.p.set(orbit.c.x+Math.sin(t)*d-sh,1.2+d*.13,orbit.c.z+Math.cos(t)*d);goal.l.set(orbit.c.x-sh,1.75*orbit.s,orbit.c.z);goal.off=Hd/2-(w0?Hd*.62:(wb.t+wb.b)/2);const w=avs.find(a=>a.party);if(w)w.p.turn=lerpA(w.p.turn,yawTo(w.home,goal.p)-w.yaw,.05)}
 const k=1-Math.exp(-raw*(cineK||(orbit?2.2:3.6)));view.p.lerp(goal.p,k);view.l.lerp(goal.l,k);view.off=lerp(view.off,goal.off,k);
 shake*=Math.exp(-raw*7);cam.position.copy(view.p);punch*=Math.exp(-raw*8);const z=foc.k+punch*.035;if(z>.001){vA.copy(foc.k>.02?foc.p:view.l);cam.position.lerp(vA,z);vA.lerp(view.l,1-Math.min(1,foc.k*1.7))}else vA.copy(view.l);
 cam.lookAt(vA);cam.position.x+=rr(-1,1)*shake;cam.position.y+=rr(-1,1)*shake;cam.setViewOffset(Wd,Hd,0,view.off,Wd,Hd);cam.updateMatrixWorld();sky.position.copy(cam.position)}
let last=0,onframe=()=>{},sm=.0167;
function loop(t){requestAnimationFrame(loop);const real=(t-last)/1000||.016;last=t;sm+=(Math.min(real,.05)-sm)*.25;let dt=real>.06?Math.min(real,.25):sm;if(freeze>0){freeze-=real;dt*=.04}step(dt);R.render(sc,cam);onframe();
 // slow phones give up shadow detail first and only then a little resolution, so the picture stays sharp
 if(++frames>90&&real<.3){slow=slow*.97+(real>.026?1:0)*.03;if(slow>.75){slow=0;frames=0;if(sun.shadow.mapSize.x>1024){sun.shadow.mapSize.set(1024,1024);sun.shadow.map&&sun.shadow.map.dispose();sun.shadow.map=null}else if(q>.8){q-=.1;size()}}}}
setInterval(()=>{if(document.hidden){step(1)}},1000);
size();for(const g of[...stars,...rings])g.visible=true;{const a=avatar(0,0);a.sh.visible=a.mound.visible=a.aim.visible=true;const b=S(ballM,[0,-5,0],.1);b.add(ink(G.s));sc.add(b);R.compile(sc,cam);scrap(a.g);sc.remove(b)}for(const g of[...stars,...rings])g.visible=false;view.p.copy(goal.p);view.l.copy(goal.l);requestAnimationFrame(loop);
return{faceoff,readyNick:()=>avs.forEach(a=>{if(a.ci===4)readySleigh(a)}),portrait,gaze:(id,f)=>gaze(by(id),f),SEAT,CH,setHero,setup,clear,play,win,aim,screen,body,feet:foot2,heroPop,dropGift,giftOff,intent,onFreeze:f=>freezeCb=f,onFlap:f=>flapCb=f,melt(on){melt=on;avs.forEach(a=>{if(!a.dead)to(a,{fort:on?-.5:.16},1)})},big:id=>{const a=by(id);return a&&a.s||1},storm,shot,wait,burst,frame:f=>onframe=f,box(t,b){if(box.top!==t||box.bottom!==b){box={top:t,bottom:b};if(mode==='arena')fit()}},winBox(t,b){wb={t,b}},menuBox(t,b){mb={t,b};if(mode==='menu')shot('menu')},info:()=>({c:R.info.render.calls,tr:R.info.render.triangles,g:R.info.memory.geometries,t:R.info.memory.textures,o:sc.children.length,a:avs.length}),reset(){orbit=null;clear();giftOff();storm(false);shot('menu')},get hero(){return hero},get count(){return avs.length}}
})();
