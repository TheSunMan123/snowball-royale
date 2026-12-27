// the Stump and Old Hollow, case by case
const E=require('../src/engine.js');let bad=0;const T=(n,k)=>{if(!k)bad++;console.log(k?'PASS':'FAIL',n)};
const mk=(w,char=1)=>{const m=E.newStory({id:'me',name:'x',char},0,5);m.waves=[w];m.wave=-1;m.fid=0;E.nextWave(m,null);m.players[0].ammo=6;m.giftWait=99;return m},me=m=>m.players[0],f=(m,i=1)=>m.players[i],go=(m,a)=>{E.startRound(m,()=>.99);m.gift=false;return E.resolve(m,{me:a},()=>.5)},hit={t:'throw',to:'f1'},big={t:'giant',to:'f1'},ld={t:'load'},bl={t:'block'};
let m=mk(['stump']),r=go(m,hit);T('the first hit only breaks the wall',f(m).alive&&f(m).hp===1&&!f(m).wall&&r.events.some(e=>e.e==='ball'&&e.res==='hit'&&e.n===0));r=go(m,hit);T('the second one gets him',m.over||!f(m).alive);
m=mk(['stump']);go(m,big);T('a giant goes through the wall',!f(m)||!f(m).alive);
m=mk(['stump']);go(m,hit);go(m,ld);r=go(m,ld);T('he builds it again in the third round',f(m).wall===1&&r.events.some(e=>e.e==='wall'));
m=mk(['stump']);go(m,ld);go(m,ld);E.startRound(m,()=>.99);T('a wall that stands isn\'t built again',f(m).act.t==='load');
m=mk(['stump'],6);r=go(m,{t:'power',to:'f1'});T('Sugar rush: one breaks it, one hits',!f(m).alive);
m=mk(['stump','twig'],8);me(m).pow=1;go(m,{t:'power'});T('the Naughty list breaks the wall',f(m).alive&&!f(m).wall&&!f(m,2).alive);
m=mk(['hollow']);go(m,bl);T('a fort stops the snow',me(m).hp===3);go(m,bl);T('a fort doesn\'t stop roots',me(m).hp===2);
m=mk(['hollow']);go(m,bl);r=go(m,hit);T('a hit stops the roots',me(m).hp===3&&r.events.some(e=>e.e==='roots'&&e.res==='let'));
let a=me(m).ammo;r=go(m,ld);T('he swallows 3 snowballs',me(m).ammo===a+1-3||me(m).ammo===6-3);E.startRound(m,()=>.99);T('then spits them back',f(m).act.t==='giant'&&f(m).act.spit===3);E.resolve(m,{me:bl},()=>.5);T('a fort stops half',me(m).hp===2);
m=mk(['hollow']);go(m,bl);go(m,hit);go(m,bl);E.startRound(m,()=>.99);T('block his breath and he chokes',f(m).act.t==='rest'&&f(m).act.choke);let h=f(m).hp;E.resolve(m,{me:hit},()=>.5);T('and takes double damage',f(m).hp===h-2);
m=mk(['hollow']);go(m,ld);go(m,ld);me(m).ammo=0;go(m,{t:'mirror'});
m=mk(['hollow'],0);go(m,bl);r=go(m,{t:'power'});T('Belly slide dodges roots',me(m).hp===3);
let odd={},n=0;for(let i=0;i<9000;i++){const s=5+i%5,c=E.ORDER[i%E.ORDER.length],m=E.newStory({id:'me',name:'x',char:c},0,s);let k=0;while(!m.over&&++k<200){E.startRound(m);E.resolve(m,{me:E.storyMove(m,.6)});const q=JSON.stringify(m);JSON.parse(q);for(const p of m.players)if(p.ammo<0||p.ammo>6||p.hp<0||p.hp>p.max&&p.foe||Number.isNaN(p.hp))odd[p.name+' '+p.hp+' '+p.ammo]=1;if(m.clear)E.nextWave(m,'heal')}if(k>=200)n++}
T('9000 stages, nothing odd '+Object.keys(odd).slice(0,4)+' endless '+n,!Object.keys(odd).length&&n<40);console.log('bad',bad);
