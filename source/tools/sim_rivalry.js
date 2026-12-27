// the Hunter against Greg. N=4000 node sim_rivalry.js
// strength when a sensible person plays, not a bot. node sim_person.js [games]
const E=require('../src/engine.js'),N=['Pip','Frosty','Rudy','Jingle','Nick','Bjorn','Ginger','Yuki','Krampus','Mochi','','Hoot','Shogun','Sammy',,,,,,'Horseman',,,'Mjolnir','Hunter','Greg','Lumi','Murray'];
const R=Math.random,pool=c=>E.BOTC.filter(x=>x!==c).sort(()=>R()-.5);
// a person playing sensibly: power as soon as it's ready, block when rivals are armed, finish off the weakest
function smart(m,id,o={}){const p=m.players.find(q=>q.id===id),f=m.players.filter(q=>q.alive&&q!==p),ok=a=>E.legal(m,p,a),k=E.POWERS[p.char].k,armed=f.filter(q=>q.ammo>0).length/f.length;
 const weak=f.slice().sort((a,b)=>a.hp-b.hp||a.fort-b.fort||R()-.5)[0],fat=f.slice().sort((a,b)=>(b.hp>=2)-(a.hp>=2)||a.hp-b.hp||R()-.5)[0];
 if(!o.nopow){const a={t:'power',to:(k==='thunder'?fat:k==='steal'?f.slice().sort((a,b)=>b.ammo-a.ammo)[0]:weak).id};if(ok(a)&&!(k==='patch'&&p.hp>1))return a}
 const g={t:'giant',to:weak.id},t={t:'throw',to:weak.id},b={t:'block'};
 if(o.turtle&&p.axe&&ok(b))return b;
 if(p.charged&&ok(t))return t;
 if(ok(b)&&p.fort>1&&R()<armed*(p.hp===1?.75:.45))return b;
 if(ok(t)&&R()<.8)return t;return{t:'load'}}
const chill=(m,id)=>{if(R()<.4){const p=m.players.find(q=>q.id===id),t=m.players.filter(q=>q.alive&&q!==p),a=[{t:'load'},{t:'block'},{t:'throw',to:t[Math.floor(R()*t.length)].id}].filter(a=>E.legal(m,p,a));return a[Math.floor(R()*a.length)]||{t:'load'}}return E.botMove(m,id)};
function one(cs,pol,bot=E.botMove){const m=E.newMatch(cs.map((x,i)=>({id:'p'+i,name:'x',char:x})));let k=0,at=0,thr=0,all=0,pw=0;while(!m.over&&++k<200){E.startRound(m);const a={};m.players.forEach(p=>{if(p.alive&&!p.frozen)a[p.id]=p.id==='p0'&&pol?pol(m,p.id):bot(m,p.id)});for(const i in a){if(i!=='p0'&&a[i].to){const n=m.players.filter(q=>q.alive&&q.id!==i).length;if(m.players[0].alive){all+=1/n;thr+=a[i].to==='p0'}}if(i==='p0'&&a[i].t==='power')pw++}E.resolve(m,a)}
 return{w:m.winners.includes('p0')?1/m.winners.length:0,r:m.round,thr,all,pw}}
const run=(c,n,pol,G,bot)=>{let w=0,r=0,t=0,a=0,p=0;for(let g=0;g<G;g++){const x=one([c,...pool(c).slice(0,n-1)],pol,bot);w+=x.w;r+=x.r;t+=x.thr;a+=x.all;p+=x.pw}return{w:w/G*100,r:r/G,tg:t/a,p:p/G}};
module.exports={E,N,smart,chill,one,run,pool};


const G=+process.env.N||4000,foe=(m,c)=>m.players.find(q=>q.char===c),me=(m,id)=>m.players.find(q=>q.id===id);
const HS={early:smart,wait:(m,id)=>{const p=me(m,id),g=foe(m,24);if(g.alive&&p.pow){const a={t:'power',to:g.id};if(E.raging(m,g)&&E.legal(m,p,a))return a;if(g.pow&&p.hp>1)return smart(m,id,{nopow:1})}return smart(m,id)},
 before:(m,id)=>{const p=me(m,id),g=foe(m,24),a={t:'power',to:g.id};if(g.alive&&p.pow){if(E.raging(m,g))return E.legal(m,p,{t:'block'})&&R()<.7?{t:'block'}:smart(m,id,{nopow:1});if(E.legal(m,p,a))return a}return smart(m,id)}};
const GS={early:smart,hunt:(m,id)=>{const p=me(m,id),h=foe(m,23),a={t:'throw',to:h.id};if(h.alive&&E.raging(m,p)&&E.legal(m,p,a))return a;return smart(m,id)},
 late:(m,id)=>{const p=me(m,id),h=foe(m,23);if(h.alive&&h.pow&&p.pow&&p.hp>1)return smart(m,id,{nopow:1});return smart(m,id)}};
function one2(n,ph,pg,S){const cs=[23,24,...pool(23).filter(x=>x!==24).slice(0,n-2)];cs.sort(()=>R()-.5);const m=E.newMatch(cs.map((x,j)=>({id:'p'+j,name:'x',char:x})));let k=0,ho=999,go=999;const H=()=>foe(m,23),Q=()=>foe(m,24);
 while(!m.over&&++k<200){E.startRound(m);const a={};m.players.forEach(p=>{if(p.alive){const f=p.char===23?ph:p.char===24?pg:null;a[p.id]=f?f(m,p.id):E.botMove(m,p.id)}});const h0=H().alive,g0=Q().alive;E.resolve(m,a);if(h0&&!H().alive)ho=m.round;if(g0&&!Q().alive)go=m.round}
 const w=m.winners.length||1,hw=m.winners.includes(H().id)?1/w:0,gw=m.winners.includes(Q().id)?1/w:0,mo=m.mo||[];S.h+=hw;S.g+=gw;S.o+=ho>go?1:ho===go?.5:0;S.n++;S.r+=m.round;S.m+=mo.length;}
const out=[];for(const n of[2,3,4,6]){const M=[],T={h:0,g:0,o:0,n:0,r:0,m:0,any:0,f:0,d:0,b:0,fi:0};for(const a in HS){const row=[];for(const b in GS){const S={h:0,g:0,o:0,n:0,r:0,m:0,any:0,f:0,d:0,b:0,fi:0};for(let i=0;i<G;i++)one2(n,HS[a],GS[b],S);for(const k in S)T[k]+=S[k];row.push([S.h/S.n,S.g/S.n])}M.push(row)}
 // where two good players end up: each keeps switching to whatever works best against the other
 const x=[1,1,1],y=[1,1,1];for(let t=0;t<20000;t++){const A=M.map(r=>r.reduce((s,c,j)=>s+c[0]*y[j],0)),B=[0,1,2].map(j=>M.reduce((s,r,i)=>s+r[j][1]*x[i],0));x[A.indexOf(Math.max(...A))]++;y[B.indexOf(Math.max(...B))]++}
 const X=x.reduce((a,b)=>a+b),Y=y.reduce((a,b)=>a+b);let h=0,g=0;M.forEach((r,i)=>r.forEach((c,j)=>{h+=c[0]*x[i]/X*y[j]/Y;g+=c[1]*x[i]/X*y[j]/Y}));const P=z=>(z*100).toFixed(0);
 console.log(n+'p','good players H/G',P(h)+'/'+P(g),'| mix H',x.map(v=>P(v/X)).join(' '),'G',y.map(v=>P(v/Y)).join(' '),'| range H',P(Math.min(...M.flat().map(c=>c[0])))+'-'+P(Math.max(...M.flat().map(c=>c[0]))),'G',P(Math.min(...M.flat().map(c=>c[1])))+'-'+P(Math.max(...M.flat().map(c=>c[1]))),'| rounds',(T.r/T.n).toFixed(1))}
