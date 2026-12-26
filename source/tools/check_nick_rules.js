// Nick case by case
const E=require('../src/engine.js');let bad=0;const T=(n,c)=>{if(!c)bad++;console.log(c?'PASS':'FAIL',n)};const mk=(cs,o={})=>{const m=E.newMatch(cs.map((c,i)=>({id:'p'+i,name:'p'+i,char:c,team:i%2})),o.teams,o.boss,1,o.raid||'krampus');m.round=4;return m},p=(m,i)=>m.players.find(q=>q.id===i),sl=(t='p1')=>({t:'power',to:t}),ld={t:'load'},ev=(r,k)=>r.events.filter(e=>e.e===k);
let m=mk([4,0,1]),r=E.resolve(m,{p0:sl(),p1:ld,p2:{t:'giant',to:'p0'}});m;T('2 lives in the open, used once',p(m,'p1').hp===1&&p(m,'p0').pow===0);
m=mk([4,0,1]);p(m,'p2').ammo=3;r=E.resolve(m,{p0:sl(),p1:{t:'throw',to:'p0'},p2:{t:'giant',to:'p0'}});T('nothing hits him in the sky',p(m,'p0').hp===3&&r.events.filter(e=>e.e==='ball').every(b=>b.res==='dodge'));
m=mk([4,0,1]);r=E.resolve(m,{p0:sl(),p1:{t:'block'},p2:ld});T('a fort takes one',p(m,'p1').hp===2&&p(m,'p1').fort===1);
m=mk([4,0,1]);p(m,'p1').item='mirror';r=E.resolve(m,{p0:sl(),p1:{t:'mirror'},p2:ld});T('mirror stops it',p(m,'p1').hp===3&&p(m,'p0').hp===3);
m=mk([4,4,1]);r=E.resolve(m,{p0:sl(),p1:sl('p0'),p2:ld});T('two sleighs miss each other',p(m,'p0').hp===3&&p(m,'p1').hp===3);
m=mk([4,8,1]);r=E.resolve(m,{p0:ld,p1:{t:'power'},p2:ld});T('the list skips him, not others',p(m,'p0').hp===3&&p(m,'p2').hp===2&&r.events[0].out.some(o=>o[1]==='nice'));
m=mk([4,8]);r=E.resolve(m,{p0:ld,p1:{t:'power'}});T('in 1v1 the list hits him',p(m,'p0').hp===2);
m=mk([4,0]);r=E.resolve(m,{p0:sl(),p1:ld});T('1v1 coal takes 1',p(m,'p1').hp===2);m=mk([4,0]);r=E.resolve(m,{p0:sl(),p1:{t:'block'}});T('1v1 a fort stops it',p(m,'p1').hp===3&&p(m,'p1').blocks===1);
m=mk([4,0,1]);p(m,'p0').hp=1;r=E.resolve(m,{p0:ld,p1:{t:'throw',to:'p0'},p2:ld});T('miracle',p(m,'p0').alive&&p(m,'p0').hp===1&&ev(r,'miracle').length===1&&!ev(r,'ko').length&&p(m,'p1').kos===0);
p(m,'p1').ammo=1;r=E.resolve(m,{p0:ld,p1:{t:'throw',to:'p0'},p2:ld});T('only once',!p(m,'p0').alive&&!ev(r,'miracle').length);
m=mk([4,0,1]);p(m,'p1').ammo=3;p(m,'p0').hp=1;r=E.resolve(m,{p0:ld,p1:{t:'giant',to:'p0'},p2:{t:'throw',to:'p0'}});T('survives a giant and more at once',p(m,'p0').hp===1);
m=mk([4,0]);p(m,'p0').hp=1;r=E.resolve(m,{p0:ld,p1:{t:'throw',to:'p0'}});T('no miracle in 1v1',!p(m,'p0').alive&&m.over);
m=mk([4,0,1]);p(m,'p0').hp=p(m,'p1').hp=1;p(m,'p2').alive=false;p(m,'p2').hp=0;r=E.resolve(m,{p0:{t:'throw',to:'p1'},p1:{t:'throw',to:'p0'}});T('miracle wins a double knockout',m.over&&m.winners.join()==='p0'&&!m.tie);
m=mk([4,0,1,2,3],{boss:1});m.intent={k:'swipe',to:['p0','p1']};p(m,'p3').ammo=0;[1,2,4].forEach(i=>p(m,'p'+i).ammo=2);const h=p(m,'boss').hp;r=E.resolve(m,{p0:sl('boss'),p1:{t:'block'},p2:{t:'block'},p3:{t:'block'},p4:{t:'block'}});T('raid: 1 damage, untouched, gift to the emptiest',p(m,'boss').hp===h-1&&p(m,'p0').hp===3&&p(m,'p3').ammo===1&&p(m,'p1').ammo===2&&ev(r,'power')[0].gave.join()==='p3');
m=mk([4,0,1,2,3],{boss:1});m.intent={k:'rest',to:[]};r=E.resolve(m,{p0:sl('boss'),p1:ld,p2:ld,p3:ld,p4:ld});T('raid: double when he is worn out',p(m,'boss').hp===h-2);
m=mk([4,0,1,2,3],{boss:1,raid:'dragon'});m.intent={k:'fly',to:[]};r=E.resolve(m,{p0:sl('boss'),p1:ld,p2:ld,p3:ld,p4:ld});T('reaches the dragon in the air',m.next==='crash');
m=mk([4,0,1,2,3],{boss:1});m.intent={k:'guard',to:[]};r=E.resolve(m,{p0:sl('boss'),p1:ld,p2:ld,p3:ld,p4:ld});T('horn guard stops it',p(m,'boss').hp===h&&p(m,'p0').hp===3);
let once=1;for(let g=0;g<4000;g++){const m=E.newMatch([4,8,4,1,2,12].slice(0,2+g%5).map((c,i)=>({id:'p'+i,name:'x',char:c})));let k=0,c={};while(!m.over&&++k<200){E.startRound(m);const a={};m.players.forEach(p=>{if(p.alive&&!p.frozen)a[p.id]=E.botMove(m,p.id)});E.resolve(m,a).events.forEach(e=>{if(e.e==='miracle'){c[e.id]=(c[e.id]||0)+1;if(c[e.id]>1)once=0}})}if(!m.over)once=0}T('4000 matches: miracle never twice, all finish',once);console.log('bad',bad)
bad=0;{let m=mk([4,8,1]);p(m,'p0').hp=1;p(m,'p1').ammo=2;let r=E.resolve(m,{p0:ld,p1:{t:'throw',to:'p0'},p2:ld});T('no miracle from Krampus',!p(m,'p0').alive&&ev(r,'grudge').length===1&&!ev(r,'miracle').length&&p(m,'p1').kos===1);
m=mk([4,8,1]);r=E.resolve(m,{p0:sl(),p1:ld,p2:ld});T('coal takes 1 from Krampus',p(m,'p1').hp===2);m=mk([4,8,1]);r=E.resolve(m,{p0:sl(),p1:{t:'block'},p2:ld});T('his fort stops it',p(m,'p1').hp===3);
m=mk([4,0,1,2,3],{boss:1});m.intent={k:'swipe',to:['p0']};p(m,'p0').hp=1;r=E.resolve(m,{p0:ld,p1:ld,p2:ld,p3:ld,p4:ld});T('miracle still works against the raid boss',p(m,'p0').alive&&ev(r,'miracle').length===1)}
console.log('rivals bad',bad)
