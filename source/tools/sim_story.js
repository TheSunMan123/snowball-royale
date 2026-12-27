// how often each story stage is won, by how carefully someone plays, and by character
const E=require('../src/engine.js');
function run(char,s,skill,G=1500){let w=0,st=0,rd=0;for(let g=0;g<G;g++){const m=E.newStory({id:'me',name:'x',char},0,s);let k=0;
 while(!m.over&&++k<150){E.startRound(m);E.resolve(m,{me:E.storyMove(m,skill)});if(m.clear){const p=m.players[0];E.nextWave(m,['heal','power','balls'].find(b=>E.boonOk(m,b)&&(b!=='heal'||p.hp<3)))}}
 const p=m.players.find(p=>!p.foe);if(m.over&&p.alive){w++;st+=Math.min(3,p.hp)}rd+=m.round}return[w/G*100,st/Math.max(1,w),rd/G]}
module.exports={run};
if(require.main===module){const N=E.WORLDS[0].stages.length;for(let s=0;s<N;s++){console.log('stage',s+1,[.55,.75,.95].map(k=>{let a=0,b=0,r=0;for(const c of E.FREE){const x=run(c,s,k,500);a+=x[0];b+=x[1];r+=x[2]}const n=E.FREE.length;return`skill ${k}: ${(a/n).toFixed(0)}% ${(b/n).toFixed(1)}* ${(r/n).toFixed(0)}r`}).join('   '))}
if(process.argv[2])for(const c of E.ORDER)console.log(['Pip','Frosty','Rudy','Jingle','Nick','Bjorn','Ginger','Yuki','Krampus','Mochi','','Hoot','Shogun','Sammy'][c],[...Array(N)].map((_,s)=>run(c,s,.75,800)[0].toFixed(0)).join(' '))}
