// Yuki's ice hammer stops the rival's move in the same round. node check_yuki_freeze.js
const E=require('../src/engine.js');let bad=0;const T=(n,c,x='')=>{if(!c)bad++;console.log(c?'PASS':'FAIL',n,x)},ld={t:'load'},h={t:'power',to:'p1'};
const mk=cs=>{const m=E.newMatch(cs.map((c,i)=>({id:'p'+i,name:'x',char:c})));m.round=4;m.players.forEach(p=>{p.ammo=3;p.pow=E.uses(p.char)});return m},P=(m,i)=>m.players[i],go=(m,a)=>E.resolve(m,a,()=>.9),ham=r=>r.events.find(e=>e.k==='hammer');
let m=mk([7,0,1]),r=go(m,{p0:h,p1:{t:'throw',to:'p0'},p2:ld});T('a throw is stopped, ball kept',P(m,0).hp===3&&P(m,1).ammo===3&&P(m,1).hp===2&&ham(r).cx===1&&!r.events.some(e=>e.e==='ball'));T('they can move next round',!P(m,1).frozen);
m=mk([7,0,1]);r=go(m,{p0:h,p1:{t:'giant',to:'p2'},p2:ld});T('a giant is stopped',P(m,2).hp===3&&P(m,1).ammo===3);
m=mk([7,0,1]);r=go(m,{p0:h,p1:ld,p2:ld});T('a reload is stopped',P(m,1).ammo===3&&P(m,2).ammo===4);
m=mk([7,2,1]);r=go(m,{p0:h,p1:{t:'power',to:'p2'},p2:ld});T('a power is stopped and kept',P(m,2).hp===3&&P(m,1).pow===E.uses(2)&&P(m,1).hp===2);
m=mk([7,0,1]);r=go(m,{p0:h,p1:{t:'block'},p2:ld});T('a block still works, fort breaks',P(m,1).hp===3&&P(m,1).fort===0&&!ham(r).cx);
m=mk([7,0,1]);r=go(m,{p0:h,p1:{t:'power'},p2:ld});T('Pip slides away',P(m,1).hp===3&&ham(r).r==='dodge');
m=mk([7,7,1]);r=go(m,{p0:h,p1:{t:'power',to:'p0'},p2:ld});T('two hammers both land',P(m,0).hp===2&&P(m,1).hp===2);
m=mk([7,8,1]);r=go(m,{p0:h,p1:{t:'power'},p2:ld});T('Krampus is not stopped',r.events.some(e=>e.k==='wrath')&&P(m,2).hp<3);
let q=0,n=0,bz=0;for(let g=0;g<9000;g++){m=E.newMatch([7,...E.BOTC.filter(c=>c!==7).sort(()=>Math.random()-.5)].slice(0,2+g%7).map((c,i)=>({id:'p'+i,name:'x',char:c})));let k=0;while(!m.over&&++k<200){E.startRound(m);const a={};m.players.forEach(p=>{if(p.alive&&!p.frozen)a[p.id]=E.botMove(m,p.id)});const z=E.resolve(m,a).events.find(e=>e.k==='hammer');if(z&&z.cx)n++;if(m.players.some(p=>p.ammo<0||p.ammo>6||p.hp<0||p.pow<0||p.frozen))q++}if(k>=200)q++}T('9000 random matches',!q,n+' moves stopped');console.log('bad',bad)
