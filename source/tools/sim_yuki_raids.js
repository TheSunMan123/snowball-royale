const E=require('../src/engine.js'),{game}=require('./sim_raids.js');const G=+process.argv[2]||4000,F=E.FREE,NM=['Pip','Frosty','Rudy','Jingle','Nick','Bjorn','Ginger','Yuki','Krampus','Mochi','','Hoot'];
// a raid of 5 where slot 0 is a given character. smart(m,p) says when that player fires the power; everyone else plays as usual
const casual=(m,id)=>{const p=m.players.find(q=>q.id===id),o=[{t:'throw',to:'boss'},{t:'throw',to:'boss'},{t:'giant',to:'boss'},{t:'block'},{t:'load'},{t:'load'}].filter(a=>E.legal(m,p,a));return o[Math.floor(Math.random()*o.length)]||{t:'load'}};
const open=m=>['rest','crash','stun'].includes(m.intent.k),R=E.raidMove;
function run(raid,d,c,smart,q,opt={}){const chars=[c,...F.filter(x=>x!==c).sort(()=>Math.random()-.5).slice(0,4)],m=E.newMatch(chars.map((ch,i)=>({id:'p'+i,name:'x',char:ch,bot:true})),0,1,d,raid);let n=0,ext=0,used=0,atk=0;
 while(!m.over&&++n<200){E.startRound(m);const a={},up=m.players.filter(p=>p.alive&&!p.boss&&!p.frozen),am=up.reduce((s,p)=>s+p.ammo,0);if(m.intent.k==='stun')atk++;
  up.forEach(p=>{let x=null;const w={t:'power',to:'boss'};if(p.char===c&&smart&&E.legal(m,p,w)&&smart(m,am,up.length)){x=w;used++}
   else{x=(opt.pol||((m,id)=>R(m,id,Math.random)))(m,p.id);const Y=m.players.find(q=>q.char===c);if(opt.save&&Y.alive&&Y.pow&&m.round>=opt.save&&!open(m)&&x.t==='throw'&&p.ammo<3&&E.legal(m,p,{t:'load'}))x={t:'load'};const hp=['boulder','double','rush'].includes(E.POWERS[p.char].k);if(opt.save&&p.char!==c&&hp){if(m.intent.k==='stun'&&E.legal(m,p,w))x=w;else if(x.t==='power'&&Y.alive&&Y.pow)x=E.legal(m,p,{t:'throw',to:'boss'})?{t:'throw',to:'boss'}:{t:'load'}}if(smart&&p.char===c&&x.t==='power')x=E.legal(m,p,{t:'throw',to:'boss'})?{t:'throw',to:'boss'}:{t:'load'}}a[p.id]=x});
  const b=m.players.find(p=>p.boss),h0=b.hp,st=m.intent.k==='stun';E.resolve(m,a);if(st)ext+=h0-b.hp;if(opt.after)opt.after(m)}
 return{w:m.winners[0]!=='boss',r:m.round,ext,used}}
const rate=(raid,d,c,s,o)=>{let w=0,e=0,r=0;for(let g=0;g<G;g++){const x=run(raid,d,c,s,0,o);w+=x.w;e+=x.ext;r+=x.r}return{w:Math.round(w/G*1000)/10,ext:(e/G).toFixed(1),r:(r/G).toFixed(1)}};
module.exports={run,rate,open};
if(require.main===module){const BJ=require('./sim_raids.js');const src=require('fs').readFileSync(__dirname+'/sim_raids.js','utf8');
 const P={}; { const M={exports:{}};new Function('require','module','exports',src.replace("module.exports={game,F,E}","module.exports={game,F,E,expert,mix}").replace("require.main===module","false"))(require,M,M.exports);P.expert=M.exports.expert;P.good=M.exports.mix(.85)}
 for(const raid of['krampus','dragon'])for(const d of[0,1,2]){console.log('\n'+raid,['Easy','Normal','Nightmare'][d]);
 const L=[...F,8].map(c=>[NM[c],rate(raid,d,c,null).w]).sort((a,b)=>b[1]-a[1]);console.log('  bots:',L.map(x=>x.join(' ')).join(', '),'| avg',(L.reduce((s,x)=>s+x[1],0)/L.length).toFixed(1));
 const ok=k=>(m,am,n)=>!open(m)&&!['guard','armor'].includes(m.intent.k)&&am>=k*n;
 for(const[t,pol]of[['good',P.good],['expert',P.expert]]){const o={pol};
  console.log(' ',t.padEnd(7),'Yuki timed well',[.8,1.2,1.6].map(k=>{const v=rate(raid,d,7,ok(k),o);return v.w+'% (+'+v.ext+')'}).join(' '),'| planned burst',[[3,1.6],[3,2.2],[5,2.2]].map(([a,k])=>{const v=rate(raid,d,7,ok(k),{pol,save:a});return v.w+'% (+'+v.ext+')'}).join(' '),'| same team Bjorn',rate(raid,d,5,m=>open(m),o).w,'Ginger',rate(raid,d,6,m=>open(m),o).w,'Rudy',rate(raid,d,2,m=>open(m)||m.intent.k==='fly',o).w,'Pip',rate(raid,d,0,null,o).w,'Frosty',rate(raid,d,1,null,o).w)}}}
