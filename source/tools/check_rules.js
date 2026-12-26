const G=require('../src/engine.js');let bad=0,W=0,go=0,ho=0,dbl=0;const f=(c,m)=>{if(!c&&bad++<8)console.log('BAD',m)};
for(let g=0;g<12000;g++){const boss=g%4===0,teams=g%4===1,n=2+g%7,ps=Array.from({length:n},(_,i)=>({id:'p'+i,name:'p'+i,char:Math.random()<.25?8:Math.random()<.25?11:Math.random()<.4?9:i%8,bot:true,team:i%2}));const m=G.newMatch(ps,teams,boss,g%3);
 while(!m.over&&m.round<60){G.startRound(m);const a={};m.players.forEach(p=>{if(p.alive&&!p.boss)a[p.id]=G.botMove(m,p.id)});const before=JSON.parse(JSON.stringify(m.players)),B=i=>before.find(p=>p.id===i),r=G.resolve(m,a),E=r.events.filter(e=>e.k!=='eyes'),w=E.filter(e=>e.k==='wrath');
  const kos=[].concat(...w.map(e=>e.ko||[]),...E.filter(e=>e.e==='ko').map(e=>e.ids)),died=m.players.filter(p=>B(p.id).alive&&!p.alive).map(p=>p.id);
  f(kos.length===new Set(kos).size&&kos.slice().sort().join()===died.slice().sort().join(),'ko list '+kos+' / '+died);
  if(w.length){W++;if(w.length>1)dbl++;f(E.findIndex(e=>e.k!=='wrath'&&e.k!=='eyes'&&e.e)<0||E.slice(0,w.length).every(e=>e.k==='wrath'),'wrath not first');const gone=[].concat(...w.map(e=>e.ko||[]));
   E.slice(w.length).forEach(e=>{f(!gone.includes(e.by)&&!gone.includes(e.to)&&!gone.includes(e.id),'buried acts '+JSON.stringify(e));if(e.hit)f(!e.hit.some(h=>gone.includes(h[0])),'blz');if(e.e==='boss')f(!e.out.some(h=>gone.includes(h[0])),'boss')});
   for(const i in r.acts){const x=r.acts[i];if(x.t==='gone')go++;if(x.t==='hold'){ho++;const p=m.players.find(p=>p.id===i);if(['throw','giant','power'].includes(x.was.t))f(p.pow===B(i).pow&&p.ammo>=B(i).ammo-0,'hold cost')}}}
  m.players.forEach(p=>f(p.hp>=0&&p.ammo>=0&&p.ammo<=6&&(p.boss||p.hp<=3)&&p.alive===p.hp>0,'state'))}
 f(m.over,'never ends')}
console.log('bad',bad,'cutscene rounds',W,'double',dbl,'lost moves',go,'saved moves',ho)
