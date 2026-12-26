// deeper look at the dragon: skill levels, how people die, how long fights run
const E=require('../src/engine.js'),F=()=>E.FREE[Math.floor(Math.random()*9)];
// policies: bot = normal bots, casual = picks at random from what's allowed, expert = always knows the move and coordinates
function casual(m,id){const p=m.players.find(q=>q.id===id),o=[{t:'throw',to:'boss'},{t:'throw',to:'boss'},{t:'giant',to:'boss'},{t:'block'},{t:'load'},{t:'load'},{t:'grab'},{t:'power',to:'boss'},{t:'blizzard'},{t:'mirror'}].filter(a=>E.legal(m,p,a));return o[Math.floor(Math.random()*o.length)]||{t:'load'}}
function expert(m,id){const p=m.players.find(q=>q.id===id),I=m.intent,up=m.players.filter(q=>q.alive&&!q.boss),ix=up.indexOf(p),L=a=>E.legal(m,p,a)?a:null,th=L({t:'throw',to:'boss'}),gi=L({t:'giant',to:'boss'}),bl=L({t:'block'})||L({t:'mirror'}),ld=L({t:'load'}),pw=L({t:'power',to:'boss'}),dead=m.players.find(q=>E.legal(m,p,{t:'dig',to:q.id})),dg=dead&&{t:'dig',to:dead.id},gr=ix===0?L({t:'grab'}):null,k=I.k,hard=m.dif>0&&['icicle','dive','swipe','boulder','frost'].includes(k),me=I.to.includes(id),K=E.POWERS[p.char].k,hit=['rush','boulder','steal','double','freeze'].includes(K);
 if(E.POWERS[p.char].k==='patch'&&p.hp===1&&pw)return pw;
 if(['rest','crash','stun'].includes(k))return hit&&K!=='freeze'&&pw||gi||th||ld||bl;
 if(k==='guard')return dg||gr||ld||bl||th;if(k==='feast')return gi||(hit&&pw)||th||ld;
 if(k==='fly')return gi||(hit&&K!=='double'&&pw)||dg||gr||ld||bl||th;
 if(k==='armor')return gi||th||(hit&&pw)||bl||ld;
 if(k==='beam'){const can=up.filter(q=>q.fort>0),n=can.indexOf(p);return n>=0&&n<I.need&&bl?bl:dg||th||ld||bl}
 if(k==='tail')return gi||th||bl||ld;
 if(!hard&&me||hard&&p.hp<=(k==='dive'||k==='boulder'?2:1))return bl||(['slide','decoy'].includes(K)&&pw)||th||ld;
 return dg||(p.ammo<3&&Math.random()<.5&&ld)||gi||th||gr||ld||bl}
const mix=q=>(m,id)=>Math.random()<q?expert(m,id):casual(m,id),chill=(m,id)=>{const p=m.players.find(q=>q.id===id);if(Math.random()<.4){const t=m.players.filter(q=>q.alive&&q!==p),L=[{t:'load'},{t:'block'},{t:'throw',to:t[Math.floor(Math.random()*t.length)].id}].filter(a=>E.legal(m,p,a));if(L.length)return L[Math.floor(Math.random()*L.length)]}return E.botMove(m,id)},P={chill,bot:E.botMove,casual,expert,learner:mix(.6),good:mix(.85)};
function game(n,d,pol,raid='dragon',chars,botpol){const m=E.newMatch([...Array(n)].map((_,i)=>({id:'p'+i,name:'x',bot:i>0,char:chars?chars[i%chars.length]:F()})),0,1,d,raid),by={};let c=0;while(!m.over){if(++c>250)return{w:0,r:250,by,stuck:1};E.startRound(m);const a={};m.players.filter(p=>p.alive&&!p.boss&&!p.frozen).forEach(p=>a[p.id]=P[botpol&&p.id!=='p0'?botpol:pol](m,p.id));const r=E.resolve(m,a),b=r.events.find(e=>e.e==='boss');if(b)for(const o of b.out)if(o[2]&&o[1]!=='mirror')by[b.k]=(by[b.k]||0)+o[2]}return{w:m.winners[0]!=='boss',r:m.round,by,hp:m.players.find(p=>p.boss).hp/m.players.find(p=>p.boss).max}}
module.exports={game,F,E};
if(require.main===module){const G=+process.argv[2]||500,raid=process.argv[3]||'dragon';for(const pol of['casual','learner','good','expert','bot'])for(let d=0;d<3;d++)console.log(pol.padEnd(7),['easy','norm','nite'][d],[1,2,3,4,5,6,7,8].map(n=>{let w=0,R=[],s=0;for(let g=0;g<G;g++){const r=game(n,d,pol,raid);w+=r.w;R.push(r.r);s+=r.stuck||0}R.sort((a,b)=>a-b);return`${n}p ${String(Math.round(w/G*100)).padStart(3)}%/${R[G>>1]}-${R[Math.floor(G*.9)]}r${s?' stuck'+s:''}`}).join('  '))
 if(raid==='dragon')for(let d=0;d<3;d++)for(const n of[1,2,4,8]){const by={};let t=0;for(let g=0;g<G;g++){const r=game(n,d,'bot');for(const k in r.by){by[k]=(by[k]||0)+r.by[k];t+=r.by[k]}}console.log('damage share',d,n+'p',Object.entries(by).map(([k,v])=>k+' '+Math.round(v/t*100)+'%').join(' '))}}
