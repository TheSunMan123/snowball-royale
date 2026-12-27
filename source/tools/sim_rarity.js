// win rates by rarity, for a sensible person and for a bot. node sim_rarity.js
const fs=require('fs');let s=fs.readFileSync(__dirname+'/sim_person.js','utf8');
const i=s.indexOf('if(require.main'); if(i<0){console.log(s.slice(-1500));process.exit()}
eval(s.slice(0,i)+`
const G=5000,T={Common:[0,1,2,3,5,6,7,9,11,13,25,26],Rare:[23,24],Epic:[12,19],Legendary:[4,8,22]},K=[2,3,4,6,8];
for(const t in T){const A=[];for(const c of T[t]){const p=K.map(k=>run(c,k,smart,G).w),b=K.map(k=>run(c,k,null,G).w);A.push([p,b]);console.log(t.padEnd(10),N[c].padEnd(9),'person',p.map(x=>x.toFixed(0).padStart(3)).join(' '),'| bot',b.map(x=>x.toFixed(0).padStart(3)).join(' '))}
console.log('  AVG',t,[0,1].map(j=>K.map((_,q)=>(A.reduce((a,x)=>a+x[j][q],0)/A.length).toFixed(0)).join(' ')).join(' | '))}`);
