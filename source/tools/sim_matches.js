const E=require('../src/engine.js');
for(let n=2;n<=8;n++){let R=[],draw=0,used={},wins=Array(n).fill(0);
 for(let g=0;g<4000;g++){const m=E.newMatch([...Array(n)].map((_,i)=>({id:'p'+i,name:'P',char:i,bot:1})));let k=0;
  while(!m.over){if(++k>80)throw'stuck';E.startRound(m);const a={};m.players.filter(p=>p.alive).forEach(p=>{a[p.id]=E.botMove(m,p.id);used[a[p.id].t]=(used[a[p.id].t]||0)+1});
   E.resolve(m,a);m.players.forEach(p=>{if(p.hp<0||p.hp>3||p.ammo<0||p.ammo>6||p.fort<0||p.fort>2||p.alive!==(p.hp>0))throw JSON.stringify(p)})}
  if(!m.winners.length)throw'nowin';R.push(m.round);if(m.winners.length>1)draw++;else wins[+m.winners[0][1]]++}
 R.sort((a,b)=>a-b);const s=Object.values(used).reduce((a,b)=>a+b);
 console.log(n,'rounds med',R[2000],'p90',R[3600],'max',R[3999],'shared',(draw/40).toFixed(1)+'%',Object.entries(used).map(([k,v])=>k+' '+Math.round(v/s*100)).join(' '))}
