// Mjolnir the Storm Ram, case by case
const E=require('../src/engine.js');let bad=0;const T=(n,k)=>{if(!k)bad++;console.log(k?'PASS':'FAIL',n)};
const mk=(cs)=>{const m=E.newMatch(cs.map((c,i)=>({id:'p'+i,name:'x',char:c})));m.round=4;m.giftWait=99;m.players.forEach(p=>{p.ammo=3});return m},go=(m,a)=>{E.startRound(m,()=>.99);m.gift=false;return E.resolve(m,a,()=>.5)},ld={t:'load'},bl={t:'block'},pw={t:'power',to:'p1'},all=(m,o)=>Object.fromEntries(m.players.map(p=>[p.id,o[p.id]||ld]));
let m=mk([22,1,2]),P=m.players,r=go(m,all(m,{p0:pw}));T('the throw takes a life',P[1].hp===2&&P[0].pow===0&&P[0].axe==='p1');P[0].hp=2;r=go(m,all(m,{}));T('it strikes again next round',P[1].hp===1&&!P[0].axe);T('catching it gives a life and the axe',P[0].hp===3&&P[0].pow===1&&r.events.some(e=>e.e==='axe'&&e.heal));
m=mk([22,1,2]);P=m.players;go(m,all(m,{p0:pw,p1:bl}));go(m,all(m,{p1:bl}));T('a fort stops both',P[1].hp===3);
m=mk([22,1,2]);P=m.players;go(m,all(m,{p0:pw}));P[1].hp=1;P[1].alive=true;go(m,all(m,{p2:{t:'throw',to:'p1'}}));T('the axe comes home if its target is gone',P[0].pow===1&&!P[0].axe);
m=mk([22,1]);P=m.players;P[0].hp=2;go(m,all(m,{p0:pw}));go(m,all(m,{}));T('1v1: two hits, no life, no second throw',P[1].hp===1&&P[0].hp===2&&P[0].pow===0);
m=mk([22,1,2]);P=m.players;go(m,all(m,{p0:bl,p1:{t:'throw',to:'p0'}}));T('blocking a hit charges him',P[0].charged===true);go(m,all(m,{p0:{t:'throw',to:'p1'}}));T('the charged throw takes 2',P[1].hp===1&&!P[0].charged);
m=mk([22,1,2]);P=m.players;go(m,all(m,{p0:bl}));T('blocking nothing doesn\'t',!P[0].charged);
m=mk([22,1,2]);P=m.players;P[0].charged=true;go(m,all(m,{p0:{t:'throw',to:'p1'},p1:bl}));T('a blocked charge is spent',!P[0].charged&&P[1].hp===3);go(m,all(m,{p0:{t:'throw',to:'p1'}}));T('and the next one is normal',P[1].hp===2);
m=mk([22,1,2]);P=m.players;P[0].hp=1;go(m,all(m,{p0:pw,p2:{t:'throw',to:'p0'}}));go(m,all(m,{}));T('a fallen thrower doesn\'t break anything',!P[0].alive);
m=mk([22,9,2]);P=m.players;go(m,all(m,{p0:pw,p1:{t:'power'}}));T('Mochi\'s decoy dodges it',P[1].hp===3);
let odd={};for(let i=0;i<6000;i++){const n=2+i%7,cs=[22,...Array(n-1).fill(0).map(()=>E.ORDER[Math.floor(Math.random()*E.ORDER.length)])],m=mk(cs);m.round=0;let k=0;while(!m.over&&++k<200){E.startRound(m);const a={};m.players.forEach(p=>{if(p.alive&&!p.frozen)a[p.id]=E.botMove(m,p.id)});E.resolve(m,a);JSON.parse(JSON.stringify(m));for(const p of m.players)if(p.hp<0||p.hp>3||p.ammo<0||p.ammo>6||p.pow>1||Number.isNaN(p.hp))odd[p.char+':'+p.hp+':'+p.ammo+':'+p.pow]=1}if(k>=200)odd.long=1}
T('6000 matches, nothing odd '+Object.keys(odd),!Object.keys(odd).length);console.log('bad',bad);
