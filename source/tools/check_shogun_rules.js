const E=require('../src/engine.js');let bad=0;const T=(n,c)=>{if(!c)bad++;console.log(c?'PASS':'FAIL',n)};const mk=(cs,o={})=>{const m=E.newMatch(cs.map((c,i)=>({id:'p'+i,name:'p'+i,char:c})),0,o.boss,1,o.raid||'krampus');m.round=4;return m},p=(m,i)=>m.players.find(q=>q.id===i),ed={t:'power',to:'p1'},ld={t:'load'};
let m=mk([12,0,1]),r=E.resolve(m,{p0:ed,p1:ld,p2:ld});T('open rival loses 2',p(m,'p1').hp===1);
m=mk([12,0,1]);r=E.resolve(m,{p0:ed,p1:{t:'block'},p2:ld});T('fort: 1 life and it breaks',p(m,'p1').hp===2&&p(m,'p1').fort===0);
m=mk([12,0,1]);p(m,'p1').item='mirror';E.resolve(m,{p0:ed,p1:{t:'mirror'},p2:ld});T('mirror stops it, no bounce',p(m,'p1').hp===3&&p(m,'p0').hp===3);
m=mk([12,9,1]);E.resolve(m,{p0:ed,p1:{t:'power'},p2:ld});T('dodged',p(m,'p1').hp===3);
m=mk([12,0]);E.resolve(m,{p0:ed,p1:ld});T('1v1: 1 life',p(m,'p1').hp===2);m=mk([12,0]);E.resolve(m,{p0:ed,p1:{t:'block'}});T('1v1: fort stops it but breaks',p(m,'p1').hp===3&&p(m,'p1').fort===0);
m=mk([12,0,1]);r=E.resolve(m,{p0:{t:'block'},p1:{t:'throw',to:'p0'},p2:{t:'throw',to:'p0'}});T('Discipline: one ball a round, even for two hits',p(m,'p0').ammo===2&&r.events.filter(e=>e.e==='discipline').length===1);
m=mk([12,0,1]);E.resolve(m,{p0:{t:'block'},p1:ld,p2:ld});T('nothing if nobody hits him',p(m,'p0').ammo===1);
m=mk([12,0,1]);p(m,'p1').ammo=3;E.resolve(m,{p0:{t:'block'},p1:{t:'giant',to:'p0'},p2:ld});T('a giant counts',p(m,'p0').ammo===2&&p(m,'p0').hp===2);
m=mk([12,8,1]);E.resolve(m,{p0:{t:'block'},p1:{t:'power'},p2:ld});T('blocking the naughty list counts',p(m,'p0').ammo===2);
m=mk([12,0,1]);p(m,'p0').ammo=6;E.resolve(m,{p0:{t:'block'},p1:{t:'throw',to:'p0'},p2:ld});T('not past 6',p(m,'p0').ammo===6);
m=mk([12,0,1]);E.resolve(m,{p0:ld,p1:{t:'throw',to:'p0'},p2:ld});T('losing a life gives nothing',p(m,'p0').ammo===2);
m=mk([12,0,1,2,3],{boss:1});for(let i=0;i<2;i++){m.intent={k:'slam',to:['p0','p1','p2','p3','p4']};E.resolve(m,{p0:{t:'block'},p1:ld,p2:ld,p3:ld,p4:ld})}T('raids: works once',p(m,'p0').ammo===2);
m=mk([12,0,1,2,3],{boss:1});m.intent={k:'guard',to:[]};E.resolve(m,{p0:{t:'power',to:'boss'},p1:ld,p2:ld,p3:ld,p4:ld});T('horn guard turns the blade',p(m,'boss').hp===44);m=mk([12,0,1,2,3],{boss:1});m.intent={k:'rest',to:[]};E.resolve(m,{p0:{t:'power',to:'boss'},p1:ld,p2:ld,p3:ld,p4:ld});T('4 on a worn out boss',p(m,'boss').hp===40);
m=mk([12,0,1,2,3],{boss:1,raid:'dragon'});m.intent={k:'fly',to:[]};E.resolve(m,{p0:{t:'power',to:'boss'},p1:ld,p2:ld,p3:ld,p4:ld});T('knocks the dragon out of the air',m.next==='crash');console.log('bad',bad)
