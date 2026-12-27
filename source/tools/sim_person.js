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
if(require.main===module){const G=+process.argv[2]||3000,f=x=>x.toFixed(0).padStart(3);
 const pols={'as a bot':null,'person':smart,'person, blocks while axe is out':(m,i)=>smart(m,i,{turtle:1})};
 console.log('Now, win % at 2/3/4/6/8 players vs Sharp');
 for(const[n,p]of Object.entries(pols)){const r=[2,3,4,6,8].map(k=>run(22,k,p,G));console.log(n.padEnd(34),r.map(x=>f(x.w)).join(' '),'| axes thrown at 4p',r[2].p.toFixed(1),'rounds',r[2].r.toFixed(1))}
 for(const c of[4,8,12,19,23,24,25,26,13,11,9,5,6,7,0])console.log(('person as '+N[c]).padEnd(34),[2,3,4,6,8].map(k=>f(run(c,k,smart,G).w)).join(' '));
 console.log('vs Chill, person as Mjolnir',[2,4,8].map(k=>f(run(22,k,smart,G,chill).w)).join(' '),' Pip',[2,4,8].map(k=>f(run(0,k,smart,G,chill).w)).join(' '));
 console.log('share of attacks aimed at you, 1.00 = equal',[0,8,22,4].map(c=>N[c]+' '+[4,8].map(k=>run(c,k,null,G).tg.toFixed(2)).join('/')).join('  '));}
