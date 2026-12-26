// one character against every other: node tools/sim_matchups.js 10000 12
const C=+process.argv[3]||12,{duo,NM}=require('./sim_nick_matchups.js'),E=require('../src/engine.js'),L=[8,4,7,2,5,6,11,0,3,9,1,12].filter(x=>x!==C);
console.log(NM[C],'1v1');for(const c of L)console.log(' ',NM[c].padEnd(8),duo(C,c,2).join(' to '));
console.log('4 players, with each one in the match');for(const c of L)console.log(' ',NM[c].padEnd(8),NM[C],duo(C,c,4).join(', them '));
const G=+process.argv[2]||10000,F=E.BOTC,all=(c,n)=>{let w=0;for(let g=0;g<G;g++){const m=E.newMatch([c,...[...F].filter(x=>x!==c).sort(()=>Math.random()-.5).slice(0,n-1)].map((x,i)=>({id:'p'+i,name:'x',char:x})));let k=0;while(!m.over&&++k<200){E.startRound(m);const a={};m.players.forEach(p=>{if(p.alive&&!p.frozen)a[p.id]=E.botMove(m,p.id)});E.resolve(m,a)}if(m.winners.includes('p0'))w+=1/m.winners.length}return Math.round(w/G*100)};
if(!process.env.Q)for(const n of[2,3,4,6,8])console.log(n,'players, fair',Math.round(100/n),[12,8,4,7,2,5,6,11,0,3,9,1].map(c=>NM[c]+' '+all(c,n)).join(', '));
