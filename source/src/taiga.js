// The Taiga crew: the Hunter and Greg the Grizzly (rares, and rivals), Lumi the snow lynx and Murray the moose
const TG={tan:'#7d553a',tan2:'#5c3b27',fr:'#b98a5c',ind:'#474d99',ind2:'#30357a',lil:'#a9a6dd',skin:'#f0b88e',must:'#a5683a',must2:'#c0834c',steel:'#59617a',br:'#d9a441',wood:'#7a4527',bear:'#4a342c',bear2:'#33231f',tip:'#8b7566',claw:'#efe3cd'};
// a tuft of fur: a soft cone pointing at d
const tuft=(m,p,d,l=.2,w=.09)=>{const o=mesh(G.k,m,p,[w,l,w*.8]);o.quaternion.setFromUnitVectors(new T.Vector3(0,1,0),new T.Vector3(...d).normalize());return o};
// the snow blaster: two fat barrels side by side along +z, a carved stock and brass bands
function blaster(){const g=new T.Group(),st=mat(TG.steel,{roughness:.28,metalness:.4}),br=mat(TG.br,{roughness:.3,metalness:.3}),wd=mat(TG.wood,{roughness:.6}),w2=mat('#5b3019',{roughness:.7}),bk=mat('#14162a');
 for(const q of[-1,1])g.add(mesh(new T.CylinderGeometry(.075,.062,.92,16),st,[q*.075,0,.56],[1,1,1],[1.57,0,0]),mesh(new T.CylinderGeometry(.112,.075,.13,16),br,[q*.075,0,1.06],[1,1,1],[1.57,0,0]),mesh(G.y,bk,[q*.075,0,1.122],[.084,.02,.084],[1.57,0,0]),S(snowM,[q*.075,0,1.09],.07),mesh(G.k,br,[q*.075,.12,.1],[.03,.11,.03],[-.7,0,0]));
 for(const z of[.24,.62,.9])g.add(mesh(G.b,br,[0,0,z],[.33,.17,.05]));g.add(mesh(G.cap,wd,[0,-.07,.42],[.17,.42,.13],[1.57,0,0]),mesh(G.b,br,[0,0,.08],[.24,.17,.17]),mesh(G.cap,wd,[0,-.04,-.1],[.13,.26,.14],[1.35,0,0]),mesh(G.cap,wd,[0,-.13,-.36],[.14,.3,.25],[1.35,0,0]),mesh(G.b,w2,[0,-.17,-.53],[.13,.26,.06],[-.18,0,0]),mesh(G.t,br,[0,-.12,.04],[.07,.07,.07],[0,1.57,0]));
 g.position.z=.05;const o=new T.Group();o.add(g);return o}
CH.push({n:'Hunter',d:'Taiga trapper',b:TG.tan,bare:1,top:2.4,f(a){const co=mat(TG.tan,{roughness:.9}),c2=mat(TG.tan2,{roughness:.9}),fr=mat(TG.fr,{roughness:.9}),i1=mat(TG.ind,{roughness:.9}),i2=mat(TG.ind2,{roughness:.9}),li=mat(TG.lil,{roughness:.95}),sk=mat(TG.skin,{roughness:.75}),sk2=mat('#e58f6f',{roughness:.8}),mu=mat(TG.must,{roughness:.95}),m2=mat(TG.must2,{roughness:.95}),br=mat(TG.br,{roughness:.3,metalness:.3}),bk=mat('#1d1a2c'),sm=mat(SEAT[a.seat]),dk=mat('#5a3324',{roughness:.8});
 for(const q of[-1,1])a.f.add(mesh(G.y,i2,[q*.2,.3,0],[.15,.3,.15]),mesh(G.cap,dk,[q*.21,.11,.09],[.2,.2,.32],[1.57,0,0]),mesh(G.t,li,[q*.2,.31,.0],[.15,.15,.2],[1.57,0,0]));
 // a long fringed coat
 a.t.add(S(co,[0,.84,0],[.46,.44,.39]),mesh(new T.CylinderGeometry(.43,.57,.5,20),co,[0,.5,0],[1,1,.9]));for(let i=0;i<22;i++){const t=i/22*6.283;a.t.add(mesh(G.k,i%2?fr:c2,[Math.sin(t)*.56,.2,Math.cos(t)*.505],[.045,.15,.03],[Math.PI,t,0]))}
 a.t.add(mesh(G.b,c2,[0,.6,.445],[.05,.75,.03],[.12,0,0]),mesh(G.t,i1,[0,.58,0],[.475,.43,.4],[1.57,0,0]),mesh(G.b,br,[0,.58,.475],[.17,.15,.05]),mesh(G.b,i2,[0,.58,.5],[.09,.075,.03]));for(const y of[.76,.92])a.t.add(S(br,[-.09,y,.42],.028));
 // three claw tears down his side: Greg was here
 for(let i=0;i<3;i++)a.t.add(mesh(G.cap,i2,[-.27+i*.075,.36+i*.012,.475-.02*(2-i)],[.034,.27,.02],[0,-.4,.3]));
 // strap in his player color, with snowballs ready to load
 a.t.add(mesh(G.cap,sm,[.02,.86,.4],[.13,.5,.05],[-.02,0,.82]));for(let i=0;i<4;i++)a.t.add(S(snowM,[-.17+i*.125,1.03-i*.118,.435-.0*i],.05));
 a.t.add(mesh(G.b,dk,[.42,.5,.2],[.18,.2,.13],[0,.9,0]),S(br,[.49,.5,.25],.022));
 // fur collar
 for(let i=0;i<12;i++){const t=i/12*6.283;a.t.add(S(i%2?i1:i2,[Math.sin(t)*.32,1.17+(i%2)*.03,Math.cos(t)*.28],[.15,.11,.14]))}
 for(const[g,q]of[[a.L,-1],[a.R,1]]){g.position.set(q*.46,1.02,0);g.add(S(co,[q*.05,0,0],[.2,.17,.2]),rod(co,[q*.05,0,0],[q*.08,-.4,.02],.2),mesh(G.t,i1,[q*.08,-.43,.02],[.12,.12,.2],[1.57,0,0]),S(i2,[q*.08,-.56,.03],[.125,.13,.13]));for(let i=0;i<5;i++)g.add(mesh(G.k,i%2?fr:c2,[q*(.15+.008*i),-.1-i*.07,-.03],[.03,.11,.03],[Math.PI,0,q*.5]))}
 // his face: all nose, brows and mustache
 a.h.position.y=1.5;a.h.add(S(sk,[0,0,0],[.36,.36,.34]),S(sk2,[-.23,-.05,.24],[.075,.05,.04]),S(sk2,[.23,-.05,.24],[.075,.05,.04]),S(sk2,[0,-.03,.38],[.105,.095,.1]),S(sk,[0,-.27,.13],[.2,.13,.18]),S(sk,[-.35,-.02,-.02],[.06,.09,.06]),S(sk,[.35,-.02,-.02],[.06,.09,.06]));
 for(const q of[-1,1]){a.h.add(S(mu,[q*.09,-.16,.37],[.135,.115,.115]),S(m2,[q*.22,-.19,.34],[.155,.13,.12]),S(mu,[q*.36,-.155,.26],[.14,.115,.11]),S(m2,[q*.47,-.075,.19],[.1,.09,.08]),S(mu,[q*.53,.015,.16],[.06,.06,.055]),tuft(m2,[q*.2,-.32,.36],[q*.3,-1,.2],.12,.09),tuft(mu,[q*.1,-.29,.39],[q*.1,-1,.2],.1,.08),mesh(G.cap,mu,[q*.155,.165,.315],[.085,.2,.08],[0,0,1.57+q*.3]),tuft(mu,[q*.28,.215,.25],[q,.5,0],.12,.06));
  a.eyes.add(S(white,[q*.14,.07,.29],[.07,.075,.05]),S(legO,[q*.135,.065,.33],[.042,.052,.025]),S(white,[q*.135+.014,.085,.352],.013),mesh(G.cap,sk,[q*.14,.125,.305],[.055,.14,.065],[0,0,1.57+q*.25]))}
 // hair under the hat
 a.h.add(S(mu,[0,-.02,-.1],[.37,.33,.3]));for(let i=0;i<7;i++){const t=Math.PI+(i-3)*.42;a.h.add(tuft(i%2?mu:m2,[Math.sin(t)*.33,-.2,Math.cos(t)*.33-.03],[Math.sin(t)*.5,-1,Math.cos(t)*.5],.2,.12))}
 // the hat: raccoon fur gone blue in the cold, with the mask and ears still on, and a ringed tail over his shoulder
 a.h.add(S(i1,[0,.3,-.04],[.41,.29,.4]));for(let k=0;k<3;k++)for(let i=0;i<20;i++){const t=i/20*6.283+k*.16,R=.41-k*.055,y=.19+k*.12,m=[i2,i1,i2][k];a.h.add(tuft(i%5===k?li:m,[Math.sin(t)*R,y,Math.cos(t)*R*.96-.03],[Math.sin(t)*.75,-.8,Math.cos(t)*.75],.19,.13))}
 a.h.add(S(i2,[0,.37,.3],[.25,.1,.1]),S(li,[0,.33,.385],[.1,.075,.09]),S(bk,[0,.345,.475],[.035,.028,.025]),mesh(G.cap,li,[-.13,.455,.27],[.05,.12,.05],[0,0,1.3]),mesh(G.cap,li,[.13,.455,.27],[.05,.12,.05],[0,0,-1.3]));for(const q of[-1,1])a.h.add(S(i2,[q*.23,.56,.06],[.095,.11,.05]),S(li,[q*.23,.555,.095],[.055,.065,.025]),S(br,[q*.115,.385,.375],.024));
 for(let i=0;i<8;i++){const u=i/7,R=.13+Math.sin(u*2.7)*.045,x=.37+Math.sin(u*2)*.17,y=.14-u*.72,z=-.13+u*.12;a.h.add(S(i%2?li:i2,[x,y,z],[R,.095,R]));for(let k=0;k<5;k++){const t=k/5*6.28+i;a.h.add(tuft(i%2?li:i2,[x+Math.sin(t)*R*.8,y-.01,z+Math.cos(t)*R*.8],[Math.sin(t)*.7,-1,Math.cos(t)*.7],.12,.07))}}a.h.add(tuft(i2,[.53,-.66,-.01],[.1,-1,0],.2,.12));
 a.shut.position.set(0,0,-.115);a.shut.scale.set(.85,.85,1);a.aimK=0;a.kat=blaster();a.kat.position.set(.08,-.56,.06);a.kat.rotation.set(-1.25,0,0);a.R.add(a.kat)}});
const HU=CH.length-1;
CH.push({n:'Greg',d:'Grizzly',b:TG.bear,bare:1,top:2.62,f(a){const f1=mat(TG.bear,{roughness:.95}),f2=mat(TG.bear2,{roughness:.95}),f3=mat('#6d5143',{roughness:.95}),tp=mat(TG.tip,{roughness:.95}),mz=mat('#80624f',{roughness:.9}),bk=mat('#15101a',{roughness:.35}),cl=mat(TG.claw,{roughness:.4}),mo=mat('#5d1420'),tn=mat('#c24a58',{roughness:.5}),pk=mat('#c98d84',{roughness:.7}),ir=mat('#767f95',{roughness:.3,metalness:.4}),i2=mat('#4a5168',{roughness:.4,metalness:.3}),sm=mat(SEAT[a.seat],{roughness:.9});
 for(const q of[-1,1]){a.f.add(mesh(G.cap,f2,[q*.29,.26,-.02],[.34,.3,.34]),S(f2,[q*.3,.1,.13],[.21,.12,.27]));for(let i=0;i<4;i++)a.f.add(mesh(G.k,cl,[q*.3+(i-1.5)*.085,.07,.42],[.035,.15,.035],[1.75,0,0]))}
 // a barrel of muscle with a hump, silver at the tips
 a.t.add(S(f1,[0,.78,0],[.62,.6,.52]),S(f1,[0,1.12,-.06],[.56,.38,.46]),S(f1,[0,1.27,-.25],[.46,.34,.32]),S(f3,[0,.7,.2],[.42,.44,.36]));
 for(const[n,y,rx,rz,z,l]of[[22,1.38,.44,.4,-.12,.32],[24,1.12,.6,.5,-.04,.3],[24,.82,.635,.53,0,.24],[22,.52,.58,.49,0,.24]])for(let i=0;i<n;i++){const t=i/n*6.283+y*3,front=Math.cos(t)>.72&&y<1.1;if(front)continue;a.t.add(tuft([f2,f1,tp,f1,f2][(i*7+n)%5],[Math.sin(t)*rx,y+(i%2)*.06,Math.cos(t)*rz+z],[Math.sin(t)*.55,-1,Math.cos(t)*.55],l,.15))}
 for(let i=0;i<7;i++)a.t.add(tuft(i%2?tp:f2,[(i-3)*.09,1.55-Math.abs(i-3)*.05,-.34],[(i-3)*.12,1,-.7],.24,.1));for(let i=0;i<5;i++)a.t.add(tuft(i%2?f3:tp,[(i-2)*.13,1.0-Math.abs(i-2)*.03,.47],[(i-2)*.12,-1,.35],.24,.1));
 // old scars, and a rag in his player color
 for(let i=0;i<3;i++)a.t.add(mesh(G.cap,pk,[.17+i*.07,.72-i*.03,.545-i*.018],[.022,.22,.015],[-.05,.2,-.5]));
 a.t.add(mesh(G.t,sm,[0,1.25,.03],[.4,.36,.5],[1.4,0,0]),tuft(sm,[-.18,1.03,.46],[-.2,-1,.25],.36,.12),tuft(sm,[-.02,1.04,.48],[.1,-1,.25],.28,.1));
 for(const[g,q]of[[a.L,-1],[a.R,1]]){g.position.set(q*.56,1.12,.02);g.add(S(f1,[q*.07,0,0],[.28,.27,.27]),rod(f1,[q*.07,-.02,0],[q*.15,-.36,.04],.3),rod(f2,[q*.15,-.34,.04],[q*.14,-.58,.09],.32),S(f2,[q*.14,-.68,.12],[.19,.17,.19]));for(let i=0;i<4;i++){g.add(tuft(i%2?tp:f2,[q*(.24+.02*i),-.1-i*.11,-.03],[q*.7,-1,-.2],.2,.1));g.add(mesh(G.k,cl,[q*.14+(i-1.5)*.085,-.82,.25],[.036,.24,.036],[2.55,0,(i-1.5)*-.12]))}}
 // the trap he pulled out of the ground, still on his wrist
 a.L.add(mesh(G.t,ir,[-.145,-.5,.07],[.2,.2,.2],[1.45,0,0]));for(let i=0;i<8;i++){const t=i/8*6.283;a.L.add(mesh(G.k,ir,[-.145+Math.sin(t)*.215,-.47,.07+Math.cos(t)*.215],[.035,.1,.035],[0,0,0]))}for(let i=0;i<4;i++)a.L.add(mesh(G.t,i%2?i2:ir,[-.36-.0*i,-.58-i*.095,.07],[.04,.06,.05],[0,i%2?1.57:0,0]));
 // his head: low brow, long muzzle, and a jaw that opens
 a.h.position.set(0,1.68,.16);a.h.scale.setScalar(1.08);a.h.add(S(f1,[0,.02,-.02],[.4,.36,.36]),S(f1,[-.22,-.12,.02],[.2,.2,.24]),S(f1,[.22,-.12,.02],[.2,.2,.24]),S(mz,[0,-.09,.33],[.235,.165,.27]),S(bk,[0,.01,.57],[.115,.08,.065]),mesh(G.cap,f2,[0,.135,.33],[.05,.12,.05],[1.1,0,0]),mesh(G.cap,mz,[0,.07,.36],[.15,.2,.12],[1.2,0,0]),mesh(G.b,mo,[0,-.17,.33],[.24,.05,.32]));
 for(let i=0;i<9;i++){const t=(i-4)*.42;a.h.add(tuft(i%2?tp:f2,[Math.sin(t)*.36,-.16+Math.abs(i-4)*.05,-.02+Math.cos(t)*.06],[Math.sin(t),-.55,-.3],.24,.11))}for(let i=0;i<5;i++)a.h.add(tuft(i%2?tp:f2,[(i-2)*.11,.32,.02],[(i-2)*.2,1,-.5],.17,.09));
 for(const q of[-1,1]){a.h.add(S(f2,[q*.29,.3,-.08],[.125,.14,.07]),S(pk,[q*.29,.29,-.035],[.07,.085,.03]),mesh(G.cap,f2,[q*.17,.165,.31],[.115,.25,.13],[.2,0,1.57+q*.44]),tuft(f2,[q*.3,.24,.22],[q,.7,-.2],.2,.1),mesh(G.k,cl,[q*.125,-.24,.47],[.045,.22,.045],[Math.PI,0,0]),mesh(G.k,cl,[q*.055,-.22,.555],[.026,.1,.026],[Math.PI,0,0]));
  a.eyes.add(S(bk,[q*.18,.065,.3],[.105,.085,.065],[0,q*.3,-q*.3]),mesh(G.f,amberM,[q*.178,.052,.348],[.07,.048,.03],[0,q*.3,-q*.42],false),mesh(G.f,mat('#170a10'),[q*.172,.05,.376],[.017,.034,.012],[0,0,0],false))}
 a.h.add(mesh(G.cap,pk,[.175,.06,.372],[.018,.26,.015],[-.1,.2,-.25]),mesh(G.k,f1,[-.36,.4,-.08],[.07,.12,.08],[0,0,2.6]));
 const J=a.jaw=new T.Group();J.position.set(0,-.17,.12);J.add(S(mz,[0,-.055,.2],[.17,.075,.22]),mesh(G.b,mo,[0,.0,.2],[.22,.03,.3]),S(tn,[0,.015,.24],[.085,.025,.15]));for(const q of[-1,1])J.add(mesh(G.k,cl,[q*.11,.06,.35],[.032,.14,.032]),mesh(G.k,cl,[q*.045,.04,.39],[.02,.07,.02]));J.rotation.x=.3;a.h.add(J);
 a.shut.position.set(0,-.01,-.09);a.haze=glow('#ff3b1f',1.9,[0,1.3,.35],0);a.b.add(a.haze)}});
const GR=CH.length-1;
CH.push({n:'Lumi',d:'Snow lynx',b:'#e9edf7',hd:'#eef1fa',f(a){const w=mat('#f8faff',{roughness:.9}),g=mat('#a9b3cd',{roughness:.9}),g2=mat('#7d88a8',{roughness:.9}),bk=mat('#2a2c44',{roughness:.8}),pk=mat('#f0a3b0'),ey=mat('#59c7e8',{roughness:.2,emissive:'#2a93b8',emissiveIntensity:.35});
 foot(a,'#e9edf7',1.12);a.t.add(S(w,[0,.58,.2],[.38,.44,.34]));for(let k=0;k<4;k++)for(let i=0;i<9;i++){const t=i/9*6.283+k*.35,y=.3+k*.2,h=Math.sqrt(Math.max(0,1-((y-.6)/.58)**2));if(Math.cos(t)>.6)continue;a.t.add(S(k%2?g:g2,[Math.sin(t)*.545*h,y,Math.cos(t)*.495*h],[.055,.05,.05]))};
 a.t.add(mesh(G.cap,w,[0,.36,-.52],[.2,.24,.2],[-.6,0,0]),S(bk,[0,.45,-.64],[.105,.1,.1]));
 for(const q of[-1,1]){a.h.add(mesh(G.k,mat('#eef1fa',{roughness:.9}),[q*.27,.47,-.02],[.16,.36,.1],[0,0,-q*.28]),mesh(G.k,pk,[q*.265,.45,.05],[.09,.24,.04],[0,0,-q*.28]),mesh(G.k,g2,[q*.315,.6,-.025],[.085,.2,.085],[0,0,-q*.28]),tuft(bk,[q*.355,.75,-.03],[q*.32,1,0],.24,.05),tuft(w,[q*.2,.42,.08],[-q*.1,1,.3],.16,.06));
  for(let i=0;i<5;i++)a.h.add(tuft(i%2?g:w,[q*(.43-.025*i),-.02-i*.075,.08],[q*(1-.17*i),-.75,.15],.36-.02*i,.15));
  a.h.add(S(w,[q*.095,-.13,.4],[.125,.1,.1]),S(bk,[q*.13,-.12,.49],.012),S(bk,[q*.17,-.15,.475],.012),mesh(G.cap,g,[q*.12,.36,.32],[.032,.12,.025],[-.6,0,q*.25]),mesh(G.cap,g2,[q*.42,.03,.2],[.03,.15,.03],[0,0,q*1.2]),mesh(G.cap,g2,[q*.4,-.06,.24],[.026,.12,.03],[0,0,q*1.35]))}
 a.eyes.clear();for(const q of[-1,1])a.eyes.add(S(legO,[q*.18,.075,.425],[.1,.098,.05],[0,q*.35,q*.25]),mesh(G.f,ey,[q*.178,.075,.458],[.078,.082,.03],[0,q*.35,0]),S(legO,[q*.17,.075,.487],[.022,.062,.012]),S(white,[q*.17+.028,.108,.488],.02),mesh(G.cap,g2,[q*.19,.2,.41],[.04,.13,.04],[0,0,1.57+q*.3]));
 a.h.add(S(pk,[0,-.045,.475],[.05,.035,.035]),S(w,[0,-.22,.37],[.1,.06,.09]),mesh(G.cap,g,[0,.39,.29],[.032,.13,.025],[-.65,0,0]))}});
const LX=CH.length-1;
CH.push({n:'Murray',d:'Moose',b:'#7a5240',hd:'#7d5543',top:2.75,f(a){const m1=mat('#7d5543',{roughness:.9}),m2=mat('#a57a5e',{roughness:.9}),dk=mat('#50342b',{roughness:.9}),an=mat('#e2c08a',{roughness:.7}),a2=mat('#c69c63',{roughness:.75}),bk=mat('#2c1c1c');
 foot(a,'#3b2622',1.1);a.t.add(S(m2,[0,.5,.24],[.34,.36,.3]));for(let i=0;i<7;i++)a.t.add(tuft(dk,[(i-3)*.11,1.0-Math.abs(i-3)*.05,-.4],[(i-3)*.15,.4,-1],.2,.1));
 // the long droopy nose, and a bell of fur under his chin
 a.h.add(S(m2,[0,-.16,.44],[.265,.21,.24]),S(m1,[0,.0,.36],[.23,.2,.2]),S(m2,[0,-.24,.5],[.235,.14,.2]),mesh(G.cap,dk,[0,-.52,.3],[.13,.22,.12],[.1,0,0]),tuft(dk,[0,-.66,.31],[0,-1,.1],.2,.09));
 for(const q of[-1,1]){a.h.add(S(bk,[q*.115,-.13,.655],[.045,.055,.03]),mesh(G.cap,m1,[q*.5,.17,-.02],[.13,.24,.09],[0,0,q*1.95]),mesh(G.cap,m2,[q*.51,.165,.03],[.07,.17,.04],[0,0,q*1.95]));
  // wide paddles with a row of points
  const A=new T.Group();A.position.set(q*.25,.38,-.05);A.add(rod(a2,[0,0,0],[q*.22,.12,0],.12),mesh(G.s,an,[q*.5,.27,-.03],[.33,.13,.21],[0,0,q*.5]));for(let i=0;i<5;i++){const u=i/4;A.add(tuft(i%2?an:a2,[q*(.3+u*.47),.36+u*.17-(u>.8?.1:0),.1-u*.2],[q*(u*1.3-.25),1,.12-u*.3],.36-Math.abs(u-.5)*.12,.115))}A.add(tuft(an,[q*.24,.2,.13],[q*.25,.35,1],.3,.1),tuft(an,[q*.42,.27,.15],[q*.35,.5,1],.26,.1));a.h.add(A)}
 a.h.add(tuft(dk,[-.06,.44,.18],[-.3,.7,1],.2,.1),tuft(dk,[.07,.45,.16],[.3,.8,1],.22,.1),S(dk,[0,.42,.05],[.17,.08,.16]))}});
const MU=CH.length-1;
// ---- how they move
const dusk=(hex,s1=.6,h1=.4)=>{const s0=sun.intensity,h0=hemi.intensity,g0=skyU.g.value,C=new T.Color(hex),nt=[skyU.a.value,skyU.b.value,skyU.c.value,sc.fog.color,...sc.children.filter(o=>o.name==='mt').map(o=>o.material.color)].map(c=>[c,c.clone()]);return t=>{sun.intensity=lerp(s0,s1,t);hemi.intensity=lerp(h0,h1,t);skyU.g.value=g0*(1-t);nt.forEach(([c,o])=>c.copy(o).lerp(C,.85*t))}};
const onlyShow=L=>avs.forEach(x=>{x.g.visible=!L||L.includes(x);x.w.visible=!L||x.fort>.2&&L.length>1;x.ring.visible=x.am.visible=!L}),stageOff=on=>{if(gf)gf.visible=!on;if(beam)beam.visible=!on};
const look2=(p,l,k,snap,off=0)=>{cineK=k;goal.p.copy(p);goal.l.copy(l);goal.off=off;if(snap){view.p.copy(p);view.l.copy(l);view.off=off}};
const backToArena=()=>{shot('arena');view.p.copy(goal.p);view.l.copy(goal.l);view.off=goal.off;cineK=0};
// the Hunter's gun. At rest it hangs from his right hand. Raised (k=1) the stock sits against his shoulder: he turns side on, both hands hold it, and his cheek goes down to the sight
const kq=new T.Quaternion(),kp=new T.Vector3(),ke=new T.Euler(),kv=new T.Vector3(),kd=new T.Vector3(),kD=new T.Vector3(),TWI=.62,GUNP=[.3,1.3,.36];
function shoulder(a,k){const K=a.kat,rc=a.rec||0;if(K.parent!==a.t)a.t.add(K);
 a.t.rotation.y=TWI*k;a.R.scale.y=a.L.scale.y=1;a.R.updateMatrix();
 K.position.set(.08,-.56,.06).applyMatrix4(a.R.matrix);K.quaternion.copy(a.R.quaternion).multiply(kq.setFromEuler(ke.set(-1.25-a.R.rotation.x,0,0)));
 a.h.position.x=.1*k;a.h.position.z=-.04*k-.07*rc;a.h.position.y=1.5-.05*k;if(k<.002)return;
 // where the gun goes, in body space, undoing the twist of his body
 const c=Math.cos(TWI*k),s=Math.sin(TWI*k),un=v=>{const x=v.x*c-v.z*s,z=v.x*s+v.z*c;v.x=x;v.z=z;return v},pit=(a.aimP||0)+a.p.lean,cp=Math.cos(pit),sp=Math.sin(pit);
 const at=(x,y,z)=>un(kv.set(GUNP[0]+x,GUNP[1]+y*cp+z*sp,GUNP[2]-.2*rc+z*cp-y*sp));
 K.position.lerp(at(0,0,0),k);K.quaternion.slerp(kq.setFromEuler(ke.set(-pit-.3*rc,-TWI*k,0,'YXZ')),k);
 a.h.rotation.y=lerp(a.h.rotation.y,.04,k);a.h.rotation.x=lerp(a.h.rotation.x,.07-pit*.6-.12*rc,k);a.h.rotation.z=lerp(a.h.rotation.z,-.2,k);
 for(const[g,q,x,y,z]of[[a.R,1,.05,-.15,-.06],[a.L,-1,-.02,-.16,.44]]){kp.copy(at(x,y,z)).sub(g.position);const n=kp.length();kd.set(q*.08,-.56,.03);const n0=kd.length();g.quaternion.slerp(kq.setFromUnitVectors(kD.copy(kd).normalize(),kp.normalize()),k);g.scale.y=lerp(1,Math.min(1.5,n/n0),k)}}
// a strip of cloth goes round and round him until the bleeding stops
async function bandage(a,cb,e){const g=new T.Group(),m=new T.MeshStandardMaterial({color:'#fff3e2',roughness:.9,transparent:true}),L=[];for(let i=0;i<3;i++){const o=new T.Mesh(new T.TorusGeometry(.62,.075,10,36,.01),m);o.rotation.x=1.57;o.position.y=.52+i*.15;o.scale.z=.8;g.add(o);L.push(o)}g.scale.setScalar(a.s);g.position.copy(a.home);g.rotation.z=.16;sc.add(g);
 const arm=async()=>{for(let i=0;i<3;i++){cb.on('sfx','whoosh');await to(a.p,{aR:-1.5,aL:-.5,lean:.14},.11);await to(a.p,{aR:-.5,aL:-1.5,lean:.2},.11)}to(a.p,{aR:0,aL:0,lean:0},.22)};arm();
 await tw(.66,t=>L.forEach((o,i)=>{const k=cl(t*3-i);if(k>.01){o.geometry.dispose();o.geometry=new T.TorusGeometry(.62,.075,10,36,6.283*k)}o.visible=k>.01}),ez.lin);if(e)cb.on('bandage',e);burst(head(a).setY(.9*a.s),16,2,.1,['#fff','#7dffb0','#fff3e2'],1,1.5);shock(new T.Vector3(a.home.x,.9*a.s,a.home.z),1.4,'#7dffb0');
 await wait(.7);await tw(.35,t=>m.opacity=1-t);sc.remove(g);L.forEach(o=>o.geometry.dispose());m.dispose()}
// what the crew does every frame
function taigaStep(a,dt,ar){
 if(a.ci===HU&&a.kat)shoulder(a,a.aimK||0);
 if(a.ci!==GR)return;const k=a.rk=lerp(a.rk||0,a.rage&&!a.dead?1:0,Math.min(1,dt*5)),o=a.maw=lerp(a.maw||0,a.roar||0,Math.min(1,dt*16));
 a.jaw.rotation.x=.3+o*.72+k*.14+Math.sin(now*(k>.5?9:2.4)+a.ph)*.03;a.haze.material.opacity=k*(.4+Math.sin(now*11)*.09);
 if(!a.redE){a.redE=new T.Group();for(const q of[-1,1])a.redE.add(glow('#ff2a12',.42,[q*.178,.052,.42],1));a.h.add(a.redE)}a.t.scale.setScalar(1+.07*k);a.h.scale.setScalar(1.08*(1+.07*k));a.redE.visible=k>.02||o>.05;a.redE.children.forEach(s=>s.material.opacity=Math.max(k,o));
 if(k>.5&&Math.random()<dt*16){vA.set(a.g.position.x+rr(-.8,.8)*a.s,.12,a.g.position.z+rr(-.6,.6)*a.s);burst(vA,1,.5,.15,['#ff2a12','#ff7a1a'],5,-.9)}if(k>.5&&now-(a.rgp||0)>.75){a.rgp=now;shock(new T.Vector3(a.g.position.x,.1,a.g.position.z),1.9*a.s,'#ff3b1f',true)}
 if(k>.5&&Math.random()<dt*7){vA.copy(head(a));vA.x+=Math.sin(a.g.rotation.y)*.6*a.s;vA.z+=Math.cos(a.g.rotation.y)*.6*a.s;vA.y-=.1;burst(vA,2,.7,.08,['#fff','#dfe6f5'],.6,-1.4)}}
const muzzle=(a,q=1)=>a.kat.localToWorld(new T.Vector3(q*.075,0,1.24));
function gunFire(a,q,cb){const m=muzzle(a,q),d=muzzle(a,q).sub(a.kat.localToWorld(new T.Vector3(q*.075,0,.4))).normalize();cb.on('sfx','blast');star(m.clone(),.8*a.s,'#8fc4ff');shock(m,1.5*a.s,'#cfe6ff');for(let i=0;i<4;i++)burst(m.clone().addScaledVector(d,.25*i),9,2.6,.13-.015*i,['#fff','#dcecff','#8fb8ff'],.5,1.5);kick(.32);to(a,{rec:1},.045,ez.out).then(()=>to(a,{rec:0},.34,ez.io));to(a.p,{lean:-.16,sq:.07},.05,ez.out).then(()=>to(a.p,{lean:.05,sq:0},.34,ez.io));return m}
// Double Barrel. Rares get a quick cutscene and move on (the owner's wish): the first shot of a match shows the gun coming level, the second skips that
async function blast(e,cb){const a=by(e.by),v=by(e.to),s=a.s,first=!a.fired,big=v===boss,wide=Wd>Hd,P0=a.home.clone(),d=v.home.clone().sub(P0).setY(0).normalize(),R=new T.Vector3(-d.z,0,d.x),q=a.fired%2?1:-1,up=big&&v.dr?v.drop||0:0,far=wide?1.75:1.8,L=dusk('#152250',.75,.46);a.fired=(a.fired||0)+1;
 const turn=lerpA(0,yawTo(P0,v.home)-a.yaw,1),B=head(v);if(big)B.y=1.7*v.s+up;const end=B.clone();if(e.r==='fort')end.addScaledVector(d,-1.05).setY(.95);if(e.r==='mirror')end.addScaledVector(d,-1.05);if(e.r==='dodge')end.addScaledVector(d,3).setY(B.y+.2);if(e.r==='catch')end.setY(2.45*v.s);a.aimP=cl(Math.atan2(end.y-1.35*s,Math.max(1,end.distanceTo(P0)-s)),-.3,.4);
 if(first){cb.on('blast',{s:'open',e});stageOff(true);onlyShow([a]);tw(.25,L);a.p.turn=turn;
  // 1. he snaps the barrels shut and brings them level
  const spot=(u,w,y)=>P0.clone().addScaledVector(d,u*s).addScaledVector(R,w*s).setY(y*s);look2(spot(2.6*far,-1.75*far,2.15),spot(wide?.1:.35,.1,wide?1.02:1.32),3,true,wide?0:Hd*.03);look2(spot(2.05*far,-1.5*far,2.1),spot(wide?.35:.62,.05,wide?1:1.36),1.3,false,wide?0:Hd*.03);
  await wait(.16);cb.on('sfx','cock');to(a,{aimK:1},.3,ez.io);to(a.p,{lean:.05},.3,ez.io);await wait(.36);cb.on('sfx','tick');await wait(.34);
  // 2. straight back to the fight, gun already level
  onlyShow(null);stageOff(false);avs.forEach(x=>x.w.visible=true);backToArena();cb.on('blast',{s:'back',e});tw(.3,t=>L(1-t));await wait(.12)}
 else{to(a.p,{turn,lean:.05},.24,ez.io);to(a,{aimK:1},.24,ez.io);cb.on('sfx','cock');await wait(.34)}
 let hisBall=null,vs=null;const giant=e.pierce===2;if(e.pierce){to(v.p,{turn:lerpA(0,yawTo(v.home,P0)-v.yaw,1),aR:giant?-2.95:-3.6,aL:-2.2,lean:-.28,sq:.12},.2,ez.back);await wait(.26);to(v.p,{aR:-.3,aL:.4,lean:.4,sq:-.14},.09,ez.out).then(()=>to(v.p,{aR:0,aL:0,lean:0,sq:0,turn:0},.5,ez.back));setAmmo(v,Math.max(0,v.ammo-(giant?3:1)));hisBall=new T.Group();const b=S(ballM,[0,0,0],giant?.55:.24);b.add(ink(b.geometry));hisBall.add(b);vs=head(v);hisBall.position.copy(vs);tmp.add(hisBall);cb.on('sfx','whoosh')}
 const M0=gunFire(a,q,cb),ball=new T.Group(),bm=S(ballZ,[0,0,0],[.17,.17,.34]);bm.add(ink(bm.geometry));ball.add(bm,glow('#5f8dff',1.1,[0,0,0],.7));tmp.add(ball);cb.on('blast',{s:'fire',e});
 const dist=M0.distanceTo(end),meet=.46,D2=end.clone().sub(M0).normalize();ball.lookAt(end);ball.quaternion.setFromUnitVectors(new T.Vector3(0,0,1),D2);let broke=false,lp=0;const dur=.26+dist*.024;
 await tw(dur,t=>{ball.position.lerpVectors(M0,end,t);ball.children[0].rotation.z=t*30;
  if(now-lp>.022){lp=now;const g=glow('#bcd4ff',.42,[0,0,0],.55);g.material.blending=T.NormalBlending;g.position.copy(ball.position);tmp.add(g);tw(.3,u=>{g.scale.setScalar(.42*(1-u*.7));g.material.opacity=.55*(1-u);if(u===1){tmp.remove(g);g.material.dispose()}})}
  if(hisBall&&!broke){const u=Math.min(1,t/meet);hisBall.position.lerpVectors(vs,M0.clone().lerp(end,meet),u);hisBall.position.y+=Math.sin(u*3.14)*.25;hisBall.rotation.x=u*6;
   if(t>=meet){broke=true;const p=ball.position.clone();tmp.remove(hisBall);cb.on('sfx','shatter');burst(p,giant?80:52,giant?7:5.4,giant?.2:.15,['#fff','#dcecff','#a9c6f5'],.8,4);for(let i=0;i<3;i++)wait(i*.03).then(()=>shock(p,1.6+i*1.1,i%2?'#8fb8ff':'#fff'));star(p,giant?1.1:.8,'#8fc4ff');kick(.2);if(!reduce){scale=.2;tw(.075,()=>{},ez.lin).then(()=>scale=1)}cb.on('blast',{s:'pierce',e})}}},ez.lin);scale=1;tmp.remove(ball);ball.children[1].material.dispose();
 // 3. it lands
 const col=['#fff','#cfe0ff','#7ea6ff'];
 if(e.r==='hit'){to(v,{fort:-.4},.1);burst(end,e.gd?74:46,e.gd?7.5:6,.16,col);hitFx(v,true,()=>{if(e.gd)cb.on('getback',a.id);cb.on('hit',{id:v.id,n:e.n,by:a.id,gd:e.gd})},e.gd?'#ff4a2a':'#5f8dff',.95);if(e.gd)kick(.5);if(e.bleed){const m=head(v);wait(.3).then(()=>{burst(m,26,2.6,.12,['#ff2f55','#b46bff','#ffc2d2'],.8,7);cb.on('edge',{s:'bleed',id:v.id})})}}
 else if(e.r==='fort'){burst(end,22,3.6,.13);shock(end,1.2);to(v,{fort:.72},.06).then(()=>to(v,{fort:1},.2));cb.on('block',{to:v.id})}
 else if(e.r==='mirror'){shock(end,2.2,'#7fdcff');burst(end,26,4,.12,['#bff0ff','#fff']);cb.on('sfx','clang');cb.on('block',{to:v.id})}
 else if(e.r==='catch')caught(v,end,1,cb,a.id);else cb.on('dodge',{to:v.id});
 await wait(e.r==='hit'&&e.bleed?1.5:.3);to(a,{aimK:0},.3,ez.io);to(a.p,{lean:0,turn:0},.32,ez.back);cb.on('blast',{s:'close',e});await wait(.15)}
// Rage: he gathers himself, rears up and lets it out
async function rage(e,cb){const a=by(e.by),s=a.s,P0=a.home.clone(),wide=Wd>Hd,far=wide?1.15:1.85,D0=new T.Vector3(P0.x>0?-.3:.3,0,.95).normalize(),R=new T.Vector3(D0.z,0,-D0.x),L=dusk('#2c0c18',.62,.36),spot=(u,w,y)=>P0.clone().addScaledVector(D0,u*s).addScaledVector(R,w*s).setY(y*s),off=wide?0:Hd*.04,red=['#ff3b1f','#ff8a3a','#fff'],white=['#fff','#dfe6f5'];
 cb.on('rage',{s:'open',e});stageOff(true);onlyShow([a]);tw(.3,L);a.p.turn=lerpA(0,Math.atan2(D0.x,D0.z)-a.yaw,1);look2(spot(3.5*far,-.9*far,.75),spot(0,0,1.25),3,true,off);look2(spot(2.5*far,-.45*far,.95),spot(0,.02,1.5),2.4,false,off);
 cb.on('sfx','bgrowl');to(a.p,{lean:.5,aR:.35,aL:.35,sq:.14},.2,ez.io);let on=true;(async()=>{while(on){burst(spot(rr(-.6,.6),rr(-1.2,1.2),.08),2,.6,.07,red,4.5,-1.2);await wait(.05)}})();
 await wait(.16);a.rage=true;const ey=[-1,1].map(q=>{const g=glow('#ff2a12',.1,[0,0,0],1);g.position.copy(head(a)).addScaledVector(D0,.5*s).addScaledVector(R,q*.19*s);tmp.add(g);tw(.18,t=>g.scale.setScalar(.1+.8*s*t));return g});await wait(.28);
 // the roar
 a.p.sway=0;ey.forEach(g=>{tmp.remove(g);g.material.dispose()});look2(spot(3.1*far,.3*far,.6),spot(0,0,1.62),2,true,off);look2(spot(2.75*far,.3*far,.6),spot(0,0,1.62),2,false,off);to(a.p,{lean:-.34,aR:-2.5,aL:-2.5,sq:-.2,hop:.12},.16,ez.back);a.roar=1;cb.on('sfx','bear');cb.on('rage',{s:'roar',e});kick(.6);
 for(let i=0;i<6;i++)wait(.03+i*.11).then(()=>{const m=head(a).addScaledVector(D0,.75*s);m.y-=.12*s;shock(m,2+i*.35,i%2?'#ff8a6a':'#fff');burst(m,9,5.5,.1,white,.35,1);if(i%2)kick(.42);for(let k=0;k<5;k++)burst(spot(rr(-2.4,1.2),rr(-2.6,2.6),rr(2.6,4)),2,.8,.13,white,-.2,7)});a.p.sway=.3;await wait(.8);a.p.sway=0;a.roar=0;on=false;
 onlyShow(null);stageOff(false);avs.forEach(x=>x.w.visible=true);backToArena();await wait(.07);to(a.p,{turn:0,lean:0,aR:0,aL:0,sq:0,hop:0},.3,ez.back);kick(.3);for(let i=0;i<3;i++)wait(i*.06).then(()=>shock(P0.clone().setY(.1),2.6+i*1.3,i%2?'#fff':'#ff3b1f',true));cb.on('rage',{s:'close',e});tw(.4,t=>L(1-t));
 for(let i=0;i<(e.n||0);i++){const p=P0.clone().add(new T.Vector3(rr(-.4,.4),5.4,.3));fly(p,P0.clone().add(new T.Vector3(.8,.2,.3)),false,.4).then(()=>{setAmmo(a,Math.min(6,a.ammo+1));cb.on('sfx','crunch')});await wait(.16)}await wait(.42)}
// shot by the Hunter, and he's had enough
// hurt by his rival: he plants his feet, glares back across the ice and shakes a fist. His next hit on him takes 2 lives
async function grudge(e,cb){const a=by(e.id),o=avs.find(x=>x!==a&&x!==boss&&!x.dead&&x.ci===(a.ci===GR?HU:GR));if(!reduce)focus(head(a),.24,1.1);const turn=o?lerpA(0,yawTo(a.home,o.home)-a.yaw,1):0;await wait(.12);cb.on('sfx','bgrowl');cb.on('feud',e);to(a.p,{turn,lean:.22,sq:.08},.18,ez.back);a.roar=a.ci===GR?.6:0;for(let i=0;i<3;i++){shock(head(a),1.5+i*.5,i%2?'#fff':'#ff5a3a');burst(head(a),10,2.6,.11,['#ff5a3a','#ffb08a','#fff'],1,2);await to(a.p,{aL:-2.5},.12,ez.out);await to(a.p,{aL:-1.8},.1)}a.roar=0;await wait(.3);to(a.p,{turn:0,lean:0,sq:0,aL:0},.3,ez.io);await wait(.25)}
// Pounce: a wiggle, a very high leap, and three quick swipes
async function pounce(e,cb){const a=by(e.by),v=by(e.to),s=a.s,big=v===boss,P0=a.home.clone(),d=v.home.clone().sub(P0).setY(0).normalize(),up=big&&v.dr?v.drop||0:0,top=big?2.2*v.s+up:e.r==='fort'?1.05:1.75*v.s,F=v.home.clone().addScaledVector(d,-(big?1.1:e.r==='fort'?1.0:.42)*v.s);if(e.r==='dodge')F.addScaledVector(d,1.7);
 to(a.p,{turn:lerpA(0,yawTo(P0,v.home)-a.yaw,1),lean:.7,sq:.3,aR:-1.1,aL:-1.1},.2,ez.io);cb.on('sfx','crunch');for(let i=0;i<6;i++){a.b.position.x=(i%2?.07:-.07);await wait(.055)}a.b.position.x=0;if(!reduce)focus(head(v),.24,.75);
 cb.on('sfx','whoosh');burst(P0.clone().setY(.15),26,3.6,.14);to(a.p,{sq:-.32,aR:-2.7,aL:-2.7,lean:.95},.1,ez.out);a.run=F;const T0=top-(e.r==='dodge'?top:0),hi=Math.max(2.6,top+1.1);
 await tw(.4,t=>{a.g.position.lerpVectors(P0,F,t);a.p.hop=T0*t/s*.72+Math.sin(t*3.14)*hi/s*.72;if(Math.random()<.5)burst(new T.Vector3(a.g.position.x,a.p.hop*s+.5,a.g.position.z),1,.5,.08,null,.2,2)},ez.lin);
 if(e.r==='hit'){to(v,{fort:-.4},.1);to(a.p,{lean:.6,sq:.15},.06);const m=head(v);if(big)m.y=1.7*v.s+up;for(let i=0;i<3;i++){const c=new T.Mesh(cutG,new T.MeshBasicMaterial({color:i===1?'#8fdcf5':'#fff',transparent:true,side:T.DoubleSide,depthWrite:false,depthTest:false,fog:false,toneMapped:false}));c.renderOrder=22;c.quaternion.copy(cam.quaternion);c.rotateZ(.5+(i-1)*.12);c.position.copy(m).addScaledVector(vA.subVectors(cam.position,m).normalize(),.9).add(new T.Vector3((i-1)*.26*v.s,0,0));tmp.add(c);tw(.3,t=>{c.scale.set(.55*v.s*(.4+.6*Math.min(1,t*4)),.62*v.s*(.3+.7*Math.min(1,t*4)),1);c.material.opacity=1-t*t;if(t===1){tmp.remove(c);c.material.dispose()}});cb.on('sfx','slash');to(a.p,{aR:i%2?-2.6:-.6,aL:i%2?-.6:-2.6},.06);await wait(.07)}
  burst(m,e.soft?60:36,e.soft?6.5:5,.14,['#fff','#cfeefa','#8fdcf5']);if(e.soft)cb.on('soft',e);hitFx(v,!!e.soft,()=>cb.on('hit',{id:v.id,n:e.n,by:a.id}),'#7fd4ee')}
 else if(e.r==='fort'){burst(F.clone().setY(1),30,3.6,.15);to(v,{fort:.72},.06).then(()=>to(v,{fort:1},.2));cb.on('block',{to:v.id})}
 else if(e.r==='mirror'){shock(head(v),2.2,'#7fdcff');cb.on('sfx','clang');cb.on('block',{to:v.id})}
 else cb.on('dodge',{to:v.id});
 await wait(.22);const h0=a.p.hop;to(a.p,{turn:a.p.turn+(a.p.turn>0?-6.283:6.283),lean:.2,aR:-.6,aL:-.6,sq:-.1},.45,ez.io);await tw(.45,t=>{a.g.position.lerpVectors(F,P0,t);a.p.hop=h0*(1-t)+Math.sin(t*3.14)*1.1},ez.lin);a.run=null;a.p.hop=0;a.p.turn=lerpA(0,a.p.turn,1);burst(P0.clone().setY(.12),18,2.6,.12);cb.on('sfx','crunch');to(a.p,{turn:0,lean:0,aR:0,aL:0,sq:.18},.08).then(()=>to(a.p,{sq:0},.25,ez.back));await wait(.25)}
// Antler catch: head down, antlers out. Snowballs thud in and roll down onto his pile
async function antler(e,cb){const a=by(e.by),h=head(a);cb.on('sfx','fort');to(a.p,{lean:.3,sq:.2,aR:-.4,aL:-.4},.16,ez.out);for(let i=0;i<4;i++){a.p.sway=.6;burst(new T.Vector3(a.home.x+(i%2?.5:-.5)*a.s,.12,a.home.z+.2),9,2.2,.11);await wait(.09)}a.p.sway=0;shock(new T.Vector3(h.x,2.4*a.s,h.z),1.9,'#ffe2a6');star(new T.Vector3(h.x,2.4*a.s,h.z+.3),.5,'#ffd98a');cb.on('sfx','tick');for(let i=0;i<(e.n||0);i++){fly(new T.Vector3(h.x,3.6,h.z),new T.Vector3(a.home.x+.8,.2,a.home.z+.3),false,.32).then(()=>setAmmo(a,Math.min(6,a.ammo+1)));await wait(.1)}a.held=true;await wait(.25)}
function caught(a,p,n,cb,from){burst(p,16,2.4,.11);shock(p,1.2,'#ffe2a6');cb.on('sfx','block');to(a.p,{sq:.26},.05,ez.out).then(()=>to(a.p,{sq:.1},.2,ez.back));const g=S(ballM,p.toArray(),n>1?.34:.19);g.add(ink(g.geometry));tmp.add(g);const e=new T.Vector3(a.home.x+.75*a.s,.25,a.home.z+.35);wait(.22).then(()=>tw(.4,t=>{g.position.lerpVectors(p,e,t);g.position.y+=Math.sin(t*3.14)*.35;if(t===1){tmp.remove(g);setAmmo(a,Math.min(6,a.ammo+n))}},ez.io));cb.on('catch',{id:a.id,n,from})}
