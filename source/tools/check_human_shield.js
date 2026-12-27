// Human Shield, the King's raid snowball, and the Uncommons. node rules24.js
const E=require('../src/engine.js');let bad=0;const T=(n,c,x='')=>{if(!c)bad++;console.log(c?'PASS':'FAIL',n,x)},ld={t:'load'};
const mk=(cs,o={})=>{const m=E.newMatch(cs.map((c,i)=>({id:'p'+i,name:'x',char:c,team:o.team?o.team[i]:0})),!!o.team,!!o.boss,1,'krampus');m.round=4;m.players.forEach(p=>{p.ammo=3;p.pow=1});if(o.boss)m.intent={k:'rest',to:[]};return m},P=(m,i)=>m.players.find(p=>p.id==='p'+i);
const go=(m,a,r=()=>.9)=>{const x=E.resolve(m,a,r);m.round++;return x},imp=(m)=>go(m,{p0:{t:'power',to:'p1'},p1:ld,p2:ld,p3:ld});
let m=mk([37,0,1,2]);imp(m);T('impaled rival becomes the shield',P(m,0).subj==='p1'&&P(m,1).hp===1);
let r=go(m,{p0:ld,p1:ld,p2:{t:'throw',to:'p0'},p3:ld});T('next hit lands on them',P(m,0).hp===3&&!P(m,1).alive&&!P(m,0).subj,r.events.find(e=>e.e==='shield')?'':'no event');
r=go(m,{p0:ld,p2:{t:'throw',to:'p0'},p3:ld});T('only one hit',P(m,0).hp===2);
m=mk([37,0,1,2]);imp(m);r=go(m,{p0:ld,p1:{t:'block'},p2:{t:'throw',to:'p0'},p3:{t:'throw',to:'p0'}});T('shield in a fort stops it, second hit gets through',P(m,1).hp===1&&P(m,0).hp===2);
m=mk([37,0,1,2]);imp(m);go(m,{p0:ld,p1:ld,p2:ld,p3:ld});go(m,{p0:ld,p1:{t:'throw',to:'p0'},p2:ld,p3:ld});T('their own hit still lands on him, shield stays',P(m,0).hp===2&&P(m,0).subj==='p1');
r=go(m,{p0:ld,p1:ld,p2:ld,p3:{t:'giant',to:'p0'}});T('waits until needed, a giant too',P(m,0).hp===2&&!P(m,1).alive);
m=mk([37,0,1,2]);imp(m);go(m,{p0:ld,p1:ld,p2:{t:'throw',to:'p1'},p3:ld});T('gone if they are buried',!P(m,1).alive&&!P(m,0).subj);
m=mk([37,0]);go(m,{p0:{t:'power',to:'p1'},p1:ld});T('not in 1v1',!P(m,0).subj&&P(m,1).hp===2);
m=mk([37,0,1,2]);P(m,0).pow=1;go(m,{p0:{t:'power',to:'p1'},p1:{t:'block'},p2:ld,p3:ld});T('a blocked Impale gives none',!P(m,0).subj);
m=mk([37,0,7,2]);imp(m);r=go(m,{p0:ld,p1:ld,p2:{t:'power',to:'p0'},p3:ld});T('Yuki: hammer passes on, no freeze',P(m,0).hp===3&&!P(m,0).frozen);
m=mk([37,0,19,2]);imp(m);r=go(m,{p0:ld,p1:ld,p2:{t:'power',to:'p0'},p3:ld});T('Horseman: takes no snowballs',P(m,0).ammo===4||P(m,0).ammo===5,P(m,0).ammo);
m=mk([37,0,23,2]);imp(m);go(m,{p0:ld,p1:ld,p2:{t:'power',to:'p0'},p3:ld},()=>.1);T('Hunter: no bleed',!P(m,0).bleed);
m=mk([37,0,8,2]);imp(m);P(m,1).hp=1;r=go(m,{p0:ld,p1:ld,p2:{t:'power'},p3:{t:'block'}});T('Naughty list with the shield: knocked out in the list',r.events[0].k==='wrath'&&(r.events[0].ko||[]).includes('p1')&&P(m,0).hp===3);
m=mk([37,19,1,2]);go(m,{p0:{t:'power',to:'p1'},p1:ld,p2:ld,p3:ld});r=go(m,{p0:ld,p1:ld,p2:{t:'throw',to:'p0'},p3:ld});T('Horseman as the shield',P(m,0).hp===3&&P(m,1).hp===2,P(m,1).hp);
m=mk([37,0,1,2],{team:[0,1,1,0]});imp(m);go(m,{p0:ld,p1:ld,p2:{t:'throw',to:'p0'},p3:ld});T('in teams, their teammate hits them',P(m,0).hp===3&&!P(m,1).alive);
m=mk([37,0,1,2,3],{boss:1});m.intent={k:'swipe',to:['p0']};P(m,0).pow=0;P(m,0).ammo=2;r=go(m,{p0:ld,p1:ld,p2:ld,p3:ld,p4:ld});T('raid: a lost life gives a snowball and Impale',P(m,0).hp===2&&P(m,0).ammo===4&&P(m,0).pow===1,P(m,0).ammo);
T('order lists everybody once',new Set(E.ORDER).size===E.ORDER.length&&E.FREE.every(c=>E.ORDER.includes(c)),E.ORDER.join());
m=mk([37,0,1,2]);r=go(m,{p0:{t:'power',to:'p1'},p1:ld,p2:{t:'throw',to:'p0'},p3:ld});T('works in the same round he lands it',P(m,0).hp===3&&!P(m,1).alive&&!P(m,0).subj);
m=mk([37,0,1,2]);P(m,1).hp=2;r=go(m,{p0:{t:'power',to:'p1'},p1:ld,p2:{t:'throw',to:'p0'},p3:{t:'throw',to:'p0'}});T('even if that Impale buries them, but only one hit',P(m,0).hp===2&&!P(m,1).alive);
let q=0,sh=0;for(let g=0;g<6000;g++){const n=3+g%6,cs=[37,...E.BOTC.concat([4,8,12,19,22]).sort(()=>Math.random()-.5)].slice(0,n);m=E.newMatch(cs.map((c,i)=>({id:'p'+i,name:'x',char:c,team:i%2})),g%5===4);let k=0;while(!m.over&&++k<200){E.startRound(m);const a={};m.players.forEach(p=>{if(p.alive&&!p.frozen)a[p.id]=E.botMove(m,p.id)});const b=P(m,0).hp,x=E.resolve(m,a);for(const e of x.events)if(e.e==='shield'){sh++;if(e.id===e.to||e.by===e.to)q++}if(m.players.some(p=>p.hp<0||p.ammo<0||p.ammo>6||p.subj&&!m.players.find(z=>z.id===p.subj).alive))q++}if(k>=200)q++}
T('6000 random matches',!q,sh+' shields');console.log('bad',bad)
