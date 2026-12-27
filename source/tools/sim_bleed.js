// how often a bleed kills, with and without the Bandage. BM=off or lethal, node sim_bleed.js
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

const mode=process.env.BM||'off',B0=E.botMove,want=(m,id)=>{const p=m.players.find(q=>q.id===id);if(!p.bleed||mode==='off')return false;if(mode==='always')return true;return p.hp===1||mode==='mix'&&p.hp===2&&R()<.5};
E.botMove=(m,id)=>want(m,id)?{t:'bandage'}:B0(m,id);const sm=(m,id)=>want(m,id)?{t:'bandage'}:smart(m,id);
const st={cut:0,dead:0,pat:0,pdead:0,full:0,fulld:0},R0=E.resolve;let live=null;E.resolve=(m,a)=>{const pre=m.players.map(p=>({id:p.id,b:p.bleed,hp:p.hp,al:p.alive,by:p.bleed&&m.players.find(q=>q.id===p.bleed).char}));const r=R0(m,a);if(live!==null)for(const q of pre)if(q.al&&q.b&&q.by===live){const now=m.players.find(p=>p.id===q.id),pt=a[q.id]&&a[q.id].t==='bandage';st.cut++;if(!now.alive)st.dead++;if(pt){st.pat++;if(!now.alive)st.pdead++}if(q.hp===1){st.full++;if(!now.alive)st.fulld++}}return r};
const G=8000,K=[2,3,4,6,8];for(const c of [12,23]){live=c;for(const k in st)st[k]=0;const p=K.map(k=>run(c,k,sm,G).w),b=K.map(k=>run(c,k,null,G).w),f=(x,y)=>y?(x/y*100).toFixed(0)+'%':'-';console.log(mode.padEnd(8),N[c].padEnd(8),'person',p.map(x=>x.toFixed(1).padStart(5)).join(''),'| bot',b.map(x=>x.toFixed(1).padStart(5)).join(''),'| bleeding at 1 life and dies',f(st.fulld,st.full),' any bleed dies next round',f(st.dead,st.cut),' bandaged',f(st.pat,st.cut),'and died anyway',f(st.pdead,st.pat))}
