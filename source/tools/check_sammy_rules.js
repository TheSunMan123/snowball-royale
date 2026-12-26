// Feeding frenzy, case by case
const E=require('../src/engine.js');let bad=0;const T=(n,c)=>{if(!c)bad++;console.log(c?'PASS':'FAIL',n)},mk=(cs,o={})=>{const m=E.newMatch(cs.map((c,i)=>({id:'p'+i,name:'x',char:c,team:i%2})),o.teams,o.boss,1,o.raid||'krampus');m.round=4;return m},p=(m,i)=>m.players.find(q=>q.id===i),ld={t:'load'},fr=(t='p1')=>({t:'power',to:t}),out=r=>r.events.find(e=>e.k==='frenzy').out;
let m=mk([13,0,1]),r=E.resolve(m,{p0:fr(),p1:ld,p2:ld});T('bites both rivals for 1',p(m,'p1').hp===2&&p(m,'p2').hp===2&&out(r).length===2);
m=mk([13,0]);r=E.resolve(m,{p0:fr(),p1:ld});T('one bite in 1v1',p(m,'p1').hp===2&&out(r).length===1);
m=mk([13,0,1]);r=E.resolve(m,{p0:fr(),p1:{t:'block'},p2:ld});T('a fort stops it, the other still gets bitten',p(m,'p1').hp===3&&p(m,'p2').hp===2);
m=mk([13,0,1]);p(m,'p1').item='mirror';r=E.resolve(m,{p0:fr(),p1:{t:'mirror'},p2:{t:'power'}});T('mirror stops it',p(m,'p1').hp===3);
m=mk([13,1,0]);r=E.resolve(m,{p0:fr(),p1:ld,p2:{t:'power'}});T('Pip slides away',p(m,'p2').hp===3&&p(m,'p1').hp===2);
m=mk([13,0,1,2],{teams:1});r=E.resolve(m,{p0:fr(),p1:ld,p2:ld,p3:ld});T('never bites a teammate',p(m,'p2').hp===3&&p(m,'p1').hp===2&&p(m,'p3').hp===2);
m=mk([13,0,1,2,3],{boss:1});m.intent={k:'slam',to:[]};let h=p(m,'boss').hp;r=E.resolve(m,{p0:fr('boss'),p1:ld,p2:ld,p3:ld,p4:ld});T('bites a boss twice',h-p(m,'boss').hp===2);
m=mk([13,0,1,2,3],{boss:1,raid:'dragon'});m.intent={k:'fly',to:[]};r=E.resolve(m,{p0:fr('boss'),p1:ld,p2:ld,p3:ld,p4:ld});T('reaches the dragon in the air',m.next==='crash');
m=mk([13,0,1,2,3],{boss:1});m.intent={k:'guard',to:[]};h=p(m,'boss').hp;r=E.resolve(m,{p0:fr('boss'),p1:ld,p2:ld,p3:ld,p4:ld});T('horn guard stops it',p(m,'boss').hp===h&&p(m,'p0').hp===3);
m=mk([13,8,0]);p(m,'p1').ammo=0;r=E.resolve(m,{p0:fr(),p1:ld,p2:ld});T('Payback still pays Krampus',r.events.some(e=>e.e==='payback'));console.log('bad',bad)
