// raids are always 5. h = how many of them are real people
const E=require('../src/engine.js'),{game}=require('./sim_raids.js');const POL=['learner','good','good'];
const rate=(r,d,h,G)=>{let w=0,R=[];for(let g=0;g<G;g++){const x=game(5,d,POL[d],r,0,'bot',h);w+=x.w;R.push(x.r)}R.sort((a,b)=>a-b);return[w/G,R[G>>1]]};
module.exports={rate};
if(require.main===module){const G=+process.argv[2]||2000;for(const r of['krampus','dragon'])for(const d of[0,1,2])console.log(r.padEnd(7),['easy','norm','nite'][d],'hp',(r==='krampus'?E.BHP:E.DHP)[d],[1,2,3,4,5].map(h=>{const x=rate(r,d,h,G);return h+' real '+Math.round(x[0]*100)+'% ('+x[1]+'r)'}).join('  '))}
