// Trophy for the Hunter and Greg. node rules25.js
const E=require('../src/engine.js');let bad=0;const T=(n,c,x='')=>{if(!c)bad++;console.log(c?'PASS':'FAIL',n,x)},ld={t:'load'};
const mk=cs=>{const m=E.newMatch(cs.map((c,i)=>({id:'p'+i,name:'x',char:c})));m.round=4;m.players.forEach(p=>{p.ammo=2;p.pow=E.uses(p.char)});return m},P=(m,i)=>m.players[i],go=(m,a)=>{const r=E.resolve(m,a,()=>.9);m.round++;return r},tr=r=>r.events.filter(e=>e.e==='trophy').length,shot={t:'power',to:'p1'};
let m=mk([23,0,1,2]);P(m,1).hp=1;let r=go(m,{p0:shot,p1:ld,p2:ld,p3:ld});T('Hunter: knockout with the gun',tr(r)===1&&P(m,0).ammo===3);
m=mk([23,0,1,2]);r=go(m,{p0:shot,p1:ld,p2:ld,p3:ld});T('no knockout, nothing',!tr(r)&&P(m,0).ammo===2);
m=mk([23,0,1,2]);P(m,1).hp=1;r=go(m,{p0:{t:'throw',to:'p1'},p1:ld,p2:ld,p3:ld});T('a plain throw gives nothing',!tr(r)&&P(m,0).ammo===1);
m=mk([23,0,1,2]);P(m,1).hp=1;P(m,0).hp=1;r=go(m,{p0:shot,p1:ld,p2:{t:'throw',to:'p0'},p3:ld});T('nothing if he is buried too',!tr(r));
m=mk([24,0,1,2]);go(m,{p0:{t:'power'},p1:ld,p2:ld,p3:ld});const a0=P(m,0).ammo;P(m,1).hp=2;r=go(m,{p0:{t:'throw',to:'p1'},p1:ld,p2:ld,p3:ld});T('Greg: knockout while raging',tr(r)===1&&P(m,0).ammo===a0);
m=mk([24,0,1,2]);P(m,1).hp=1;r=go(m,{p0:{t:'throw',to:'p1'},p1:ld,p2:ld,p3:ld});T('Greg calm: nothing',!tr(r)&&!P(m,1).alive);
m=mk([23,0]);P(m,1).hp=1;r=go(m,{p0:shot,p1:ld});T('not in 1v1',!tr(r));
let q=0,n=0;for(let g=0;g<6000;g++){m=E.newMatch([23,24,...E.BOTC.filter(c=>c<23||c>24).sort(()=>Math.random()-.5)].slice(0,3+g%6).map((c,i)=>({id:'p'+i,name:'x',char:c})));let k=0;while(!m.over&&++k<200){E.startRound(m);const a={};m.players.forEach(p=>{if(p.alive&&!p.frozen)a[p.id]=E.botMove(m,p.id)});n+=tr(E.resolve(m,a));if(m.players.some(p=>p.ammo<0||p.ammo>6||p.hp<0))q++}if(k>=200)q++}T('6000 random matches',!q,n+' trophies');console.log('bad',bad)
