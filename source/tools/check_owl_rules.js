// Night eyes, case by case
const E=require('../src/engine.js');let bad=0;const T=(n,c)=>{if(!c)bad++;console.log(c?'PASS':'FAIL',n)};
const mk=(cs,o={})=>{const m=E.newMatch(cs.map((c,i)=>({id:'p'+i,name:'p'+i,char:c,team:o.team?i%2:0})),!!o.team,o.boss,o.dif??1,o.raid||'krampus');m.round=o.round||4;return m},p=(m,i)=>m.players.find(q=>q.id===i);
let m=mk([11,1]);let r=E.resolve(m,{p0:{t:'throw',to:'p1',eyes:1},p1:{t:'load'}});T('real move plays after looking',p(m,'p1').hp===2&&p(m,'p0').pow===0&&p(m,'p0').ammo===0&&r.events[0].k==='eyes'&&r.events[0].pre===1);
m=mk([11,1]);r=E.resolve(m,{p0:{t:'power'},p1:{t:'giant',to:'p0'}});T('bot owl plays a normal move',r.acts.p0.t!=='power'&&p(m,'p0').pow===0&&!r.events[0].pre);
let ok=0;for(let i=0;i<200;i++){m=mk([11,1]);p(m,'p1').ammo=3;p(m,'p0').hp=2;r=E.resolve(m,{p0:{t:'power'},p1:{t:'giant',to:'p0'}});if(r.acts.p0.t==='block')ok++}T('blocks a giant that would bury him '+ok/2+'%',ok>190);
m=mk([11,1]);m.round=2;r=E.resolve(m,{p0:{t:'power'},p1:{t:'load'}});T('not before round 3',p(m,'p0').pow===1&&!r.events.length);
m=mk([11,1]);p(m,'p0').pow=0;r=E.resolve(m,{p0:{t:'throw',to:'p1',eyes:1},p1:{t:'load'}});T('only once per match',!r.events.some(e=>e.k==='eyes')&&p(m,'p1').hp===2);
m=mk([11,1]);r=E.resolve(m,{p0:{t:'power',eyes:1},p1:{t:'load'}});T('cannot use the power as the real move',r.acts.p0.t==='load');
m=mk([1,11]);r=E.resolve(m,{p0:{t:'throw',to:'p1',eyes:1},p1:{t:'load'}});T('nobody else can fake it',!r.events.some(e=>e.k==='eyes')&&p(m,'p0').pow===1);
m=mk([11,11,1]);r=E.resolve(m,{p0:{t:'power'},p1:{t:'power'},p2:{t:'load'}});T('two owls',r.events.filter(e=>e.k==='eyes').length===2);
m=mk([11,8,1]);p(m,'p0').hp=1;r=E.resolve(m,{p0:{t:'throw',to:'p1',eyes:1},p1:{t:'power'},p2:{t:'load'}});T('naughty list still buries him',r.acts.p0.t==='gone'&&r.events[0].k==='eyes'&&r.events[1].k==='wrath');
m=mk([11,1]);p(m,'p0').frozen=true;r=E.resolve(m,{p0:{t:'power'},p1:{t:'load'}});T('not while frozen',p(m,'p0').pow===1);
m=mk([11,1,2,3,4],{boss:1,dif:2});m.intent={k:'swipe',to:['p0']};p(m,'p0').hp=1;ok=0;for(let i=0;i<100;i++){const c=JSON.parse(JSON.stringify(m));r=E.resolve(c,{p0:{t:'power'},p1:{t:'load'},p2:{t:'load'},p3:{t:'load'},p4:{t:'load'}});if(r.acts.p0.t==='block')ok++}T('sees the boss coming '+ok+'%',ok>90);
console.log('bad',bad)
