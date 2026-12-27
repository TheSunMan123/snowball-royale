// Rules. The host runs this; every device animates the events it returns.
const RULES={lives:3,maxAmmo:6,giant:3,fort:2,storm:11,secs:15,power:3,rage:15};
const ITEMS={cocoa:{name:'Hot cocoa',rar:'Common',w:34},pile:{name:'Snowball pile',rar:'Common',w:32},mirror:{name:'Ice mirror',rar:'Epic',w:22},blizzard:{name:'Blizzard',rar:'Legendary',w:12}};
// one per character, in character order, once per match
const POWERS=[
{k:'slide',n:'Belly slide',s:'Slide',d:'Dodge everything this round and scoop up a snowball'},
{k:'patch',n:'Patch up',s:'Patch',d:'Get a life back'},
{k:'rush',n:'Antler rush',s:'Rush',d:'Charge a rival. Takes a life, even through a fort',aim:1},
{k:'steal',n:'Sticky fingers',s:'Steal',d:'Steal up to 3 snowballs from a rival',aim:1},
// Santa, a free legendary and Krampus' rival. In the sky for the whole round, and coal for one rival
{k:'sleigh',n:'Sleigh Ride',s:'Sleigh',d:'Fly out of reach and drop coal on a rival for 2 lives. A fort takes one',aim:1},
{k:'boulder',n:'Boulder',s:'Boulder',d:'Throw a free giant snowball',aim:1},
{k:'double',n:'Sugar rush',s:'Double',d:'Throw two free snowballs at once',aim:1},
{k:'hammer',n:'Ice hammer',s:'Hammer',d:'Slam a rival for a life and freeze their move this round. A fort takes the hit, but breaks',aim:1},
// Krampus, unlocked with a code. His power starts a round early and hits everyone, and he has a passive on top
{k:'wrath',n:'Naughty list',s:'List',d:'Hits every rival for a life. Blocking stops it. Heals you if it lands'},
{k:'decoy',n:'Decoy',s:'Decoy',d:'Nothing hits you this round. Throws at you hit another rival instead'},
{k:'none',n:'',s:'',d:''}, // slot 10 is the dragon boss
// the owl looks first and moves second. Everyone locks in, he sees every pick, then he makes a normal move
{k:'eyes',n:'Night eyes',s:'Eyes',d:'See everyone\'s picks, then choose'},
// the Wandering Shogun, unlocked with shards from the ice dragon. One rival, one big strike
{k:'edge',n:'Winter\'s Edge',s:'Edge',d:'Slash a rival for 2 lives. A fort takes one of them, but breaks',aim:1},
// Sammy the leopard seal hunts from under the ice: the rival you pick, then one more
{k:'frenzy',n:'Feeding frenzy',s:'Frenzy',d:'Dive under the ice and bite a rival, then one more. A life each. Forts stop it',aim:1},
// 14 to 18 are the creatures of the Hollow Woods, who have no powers
...Array.from({length:5},()=>({k:'none',n:'',s:'',d:''})),
// the Headless Horseman, who waits at the end of the Hollow Woods. One rival, trampled and robbed
{k:'ride',n:'Midnight Ride',s:'Ride',d:'Ride down a rival for a life and take all their snowballs. A fort stops it',aim:1},
// 20 and 21 are more creatures
...Array.from({length:2},()=>({k:'none',n:'',s:'',d:''})),
// Mjolnir, the Storm Ram. His axe goes out this round and comes back at the end of the next one
{k:'thunder',n:'Thunder Throw',s:'Thunder',d:'Hurl your axe at a rival for a life. Next round it strikes them again, then you catch it. It rests for 2 rounds before you can throw it again. A fort stops each hit',aim:1},
// The Taiga crew. The Hunter and Greg are rares and rivals, Lumi and Murray are common
{k:'blast',n:'Double Barrel',s:'Shoot',d:'Fire a snowball for a life. If your target threw at you, it goes right through their snowball. Half the time the hit makes them bleed. Works twice, with a round of rest in between. Knock a rival out with it and you find a snowball',aim:1},
{k:'rage',n:'Rage',s:'Rage',d:'Roar and shake loose 2 snowballs. For the next 3 rounds every throw takes 2 lives, but a fort stops it and you can\'t block. Knock a rival out while you rage and you find a snowball'},
{k:'pounce',n:'Pounce',s:'Pounce',d:'Leap on a rival for a life. It takes 2 if they\'re reloading or going for the present. A fort stops it',aim:1},
{k:'antler',n:'Antler catch',s:'Catch',d:'Every snowball thrown at you this round lands in your antlers, and you keep it. You find one more on the way'},
// 27 and 28 live in the heart of the Hollow Woods, 29 to 36 in the Fallen Kingdom
...Array.from({length:10},()=>({k:'none',n:'',s:'',d:''})),
// the Corrupt King, who waits at the end of the Fallen Kingdom
{k:'impale',n:'Impale',s:'Impale',d:'Lunge at a rival with your trident for 2 lives. They kneel, so they can\'t attack you next round, and they take the next hit meant for you. A fort stops it, but breaks',aim:1}];
// how many times a power works in a match. Everyone else gets one
const USES={23:2},uses=c=>USES[c]||1;
// always on, for legendary characters only. Playable versions, not raid bosses
const PASSIVE={4:{k:'miracle',n:'Christmas Miracle',d:'The first time you\'d be buried, you survive with 1 life'},8:{k:'payback',n:'Payback',d:'Every life you lose gives you a snowball'},12:{k:'stand',n:'Last Stand',d:'At 1 life, your throws take 2 lives and Winter\'s Edge makes your rival bleed'},19:{k:'head',n:'Lose Your Head',d:'The first hit that would take 2 lives knocks your pumpkin off instead'},37:{k:'crown',n:'Broken Crown',d:'Each time you lose a life, your trident recharges and you can use Impale again'},22:{k:'storm',n:'Storm Charge',d:'Block a hit and your next snowball is charged with lightning. It takes 2 lives'}};
// with only two players nobody can gang up on Krampus, so his kit is toned down there
const duel=m=>!m.boss&&!m.story&&m.players.length===2,DUEL={23:{note:'He gets one shot, not two, and it never makes a rival bleed',pow:'Fire a snowball for a life. If your rival threw at you, it goes right through their snowball'},24:{note:'His roar finds 1 snowball, not 2. He rages for 2 rounds, not 3',pow:'Roar and shake loose a snowball. For the next 2 rounds every throw takes 2 lives, but a fort stops it and you can\'t block'},37:{note:'Impale takes 1 life, nobody takes hits for him, and his crown only gives it back once, at 1 life',pow:'Lunge at your rival with your trident for a life. They kneel, so they can\'t attack you next round. A fort stops it, but breaks',pas:'Once in 1v1: when you drop to 1 life, you can use Impale again'},22:{note:'He throws the axe once, and it only strikes once',pow:'Hurl your axe at your rival for a life. It comes home next round without striking again. A fort stops it',pas:'Block a hit and your next snowball takes 2 lives'},19:{note:'Lose Your Head doesn\'t work',pow:'Ride down your rival for a life and take all their snowballs. A fort stops it',pas:'Doesn\'t work in 1v1'},5:{note:'Boulder costs 1 snowball',pow:'Throw a giant snowball for 1 snowball'},6:{note:'Sugar rush costs 1 snowball',pow:'Throw two snowballs at once for the price of one'},4:{note:'Coal takes 1 life, and there\'s no Miracle',pow:'Fly out of reach and drop coal on your rival for a life. A fort stops it',pas:'Doesn\'t work in 1v1'},8:{note:'No heal, and Payback works once',pow:'Hits your rival for a life. Blocking stops it. No heal in 1v1',pas:'The first time you lose a life, you get a snowball. Works once in 1v1'},
12:{note:'Winter\'s Edge takes 1 life, and the stronger throws cost 2 snowballs',pow:'Slash your rival for a life. A fort stops it, but breaks',pas:'At 1 life, throws that land take 2 lives and cost 2 snowballs, and Winter\'s Edge makes your rival bleed'}};
// the same idea for raids
const RAIDK={12:{note:'Winter\'s Edge does 2 damage, or 3 while he\'s at 1 life. Bosses don\'t bleed',pow:'Slash the boss for 2 damage, or 3 if you\'re at 1 life',pas:'At 1 life, your throws do 2 damage and Winter\'s Edge does 3'},23:{note:'Each shot does 1 damage. He gets both, but bosses don\'t bleed',pow:'Fire a snowball at the boss for 1 damage. Works twice, with a round of rest in between'},24:{note:'His throws do 2 damage while he rages, and he can still block',pow:'Roar and shake loose 2 snowballs. For the next 3 rounds your throws do 2 damage'},25:{note:'Pounce does 1 damage',pow:'Leap on the boss for 1 damage'},26:{note:'Nothing the boss does can hit him that round, and he finds 2 snowballs',pow:'Nothing hits you this round, and you find 2 snowballs'},37:{note:'Impale does 2 damage. Bosses kneel to nobody, but every time you lose a life you also find a snowball',pow:'Lunge at the boss with your trident for 2 damage',pas:'Each time you lose a life, you can use Impale again and you find a snowball'},22:{note:'He throws the axe once. It does 1 damage, then 1 more next round',pow:'Hurl your axe at the boss for 1 damage. Next round it strikes for 1 more'},19:{note:'Midnight Ride does 1 damage and finds you 2 snowballs, since a boss has none to take',pow:'Ride down the boss for 1 damage and pick up 2 snowballs'},4:{note:'Coal does 1 damage, and the teammate with the fewest snowballs gets one',pow:'Fly out of reach, drop coal on the boss, and a snowball for whoever needs it most',pas:'The first time you\'d be buried, you survive with 1 life. Works once'},11:{tip:'Your team sees the boss\'s move',note:'The whole team sees his move and who he\'s after, then everyone can change their pick. In team battles your teammates see every pick too'}};
// characters anyone can play, and the order they appear in. Krampus keeps slot 8 and always comes last
const FREE=[0,1,2,3,4,5,6,7,9,11,13,25,26,23,24],ORDER=[0,1,2,3,7,9,11,25,26,5,6,13,23,24,12,19,4,22,37,8],BOTC=FREE.filter(c=>c!==4);
const TEAMS=['Red','Blue','Gold','Green'],DIFF=['Easy','Normal','Nightmare'];
const newPlayer=(id,name,char,bot,team)=>({id,name,char,team:team||0,dug:false,bot:!!bot,hp:RULES.lives,ammo:1,fort:RULES.fort,item:null,pow:uses(char),frozen:false,alive:true,hits:0,kos:0,blocks:0,taken:0,out:0,grudge:{}});
// a raid is always a team of five: real players first, bots in the empty spots. Boss health on Easy, Normal and Nightmare, tuned by simulation
const PARTY=5;
const BHP=[43,44,37],DHP=[44,42,40];
const RAID={krampus:{n:'Krampus',hp:BHP},dragon:{n:'Frostfang',hp:DHP}};
function newMatch(ps,teams,boss,dif=1,raid='krampus'){if(!RAID[raid])raid='krampus';const m={raid:boss?raid:'',teams:!!(teams||boss),boss:!!boss,dif,tie:false,round:0,gift:false,giftWait:1,storm:false,over:false,winners:[],intent:null,run:0,angry:false,players:ps.map(p=>newPlayer(p.id,p.name,p.char,p.bot,boss?0:p.team))};
 if(boss){const hp=RAID[raid].hp[dif];m.players.push({...newPlayer('boss',RAID[raid].n,raid==='dragon'?10:8,true,1),boss:true,hp,max:hp,pow:0,ammo:0})}if(duel(m))m.players.forEach(p=>p.pow=Math.min(1,p.pow));return m}
const isFoe=(m,p,q)=>p!==q&&(!m.teams||p.team!==q.team),canDig=(m,p,q)=>m.teams&&!m.storm&&q!==p&&q.team===p.team&&!q.alive&&!q.dug;
const bossOf=m=>m.boss?m.players.find(p=>p.boss):null,openB=m=>m.intent&&['rest','stun','crash'].includes(m.intent.k);
function plan(m,ev,rnd){const b=bossOf(m),up=m.players.filter(p=>p.alive&&!p.boss),n=up.length;
 if(!m.angry&&b.hp<=b.max/2){m.angry=true;ev.push({e:'angry'})}
 if(m.round===RULES.rage)ev.push({e:'rage'});
 if(m.raid==='dragon')return planD(m,ev,rnd,b,up);
 if(b.frozen){b.frozen=false;m.run=0;m.intent={k:'stun',to:[]};return}
 // what he does next. Harder settings mix in Horn guard (throws bounce back) and Feast (heals unless the team hits him enough)
 const D=m.dif,lk=m.intent&&m.intent.k,big=n>1,w=m.round===1||m.run>=(n<3?[3,4,5]:[3,4,7])[D]?{rest:1}:{swipe:3.4,boulder:lk==='boulder'?.6:[1,1.8,2.2][D],slam:lk==='slam'?[.6,1,1.6][D]:[2.6,2.8,3][D],frost:lk==='frost'?0:big?[1,1.5,1.8][D]:.4,
  guard:D&&lk!=='guard'?[0,1.5,2.2][D]:0,feast:D&&b.hp<b.max*.8&&lk!=='feast'?[0,1.1,1.5][D]:0,rest:m.run?[1.7,1.2,.8][D]*(D>1&&n>2?.45:1):0};
 let r=rnd()*Object.values(w).reduce((a,c)=>a+c),k;for(k in w){r-=w[k];if(r<0)break}
 const pick=c=>{const L=[...up],o=[];while(o.length<c&&L.length)o.push(L.splice(Math.floor(rnd()*L.length),1)[0].id);return o},more=m.angry&&n>2?1:0;
 m.run=k==='rest'?0:m.run+1;m.intent={k,to:k==='swipe'?pick(Math.ceil(n/[3,2.1,1.4][D])+more+(D&&n>5?1:0)):k==='boulder'?pick(Math.max(1,Math.round(n/[8,4,2.2][D]))):k==='frost'?pick(Math.max(1,Math.round(n/[5,3.5,2.3][D]))):k==='slam'?up.map(p=>p.id):[]};
 if(k==='feast'){m.intent.need=Math.max(1,Math.round(n*[.5,.6,.75][D]));m.intent.heal=Math.max(2,Math.round(b.max*[.06,.08,.1][D]))}
 if(D<2&&(k==='slam'||k==='rest'||k==='guard'||k==='feast')&&m.round>1&&!m['s_'+k]){m['s_'+k]=1;ev.push({e:'tip',k})}}
// the ice dragon. In the air only heavy hits reach him, and what he does next depends on whether the team brought him down
function planD(m,ev,rnd,b,up){const n=up.length,D=m.dif,lk=m.intent&&m.intent.k;let k=m.next;m.next=null;m.shell=0;m.down=false;
 if(b.frozen){b.frozen=false;m.run=0;m.intent={k:'stun',to:[]};return}
 if(!k){const w=m.round===1||m.run>=[3,4,5][D]?{rest:1}:{icicle:lk==='icicle'?.4:2.6,beam:lk==='beam'?.4:[1.6,2.2,2.6][D],tail:lk==='tail'?.3:2,fly:m.round<3||lk==='dive'?0:(m.angry?2.4:1.4)*(n<3?.6:1),armor:b.hp<b.max*.8&&lk!=='armor'?[.7,1.2,1.5][D]:0,rest:m.run?[1.7,1.2,.8][D]:0};
  let r=rnd()*Object.values(w).reduce((a,c)=>a+c);for(k in w){r-=w[k];if(r<0)break}}
 const pick=c=>{const L=[...up],o=[];while(o.length<c&&L.length)o.push(L.splice(Math.floor(rnd()*L.length),1)[0].id);return o};
 m.run=k==='rest'||k==='crash'?0:m.run+1;m.intent={k,to:k==='icicle'?pick(Math.ceil(n/[2.6,1.9,1.5][D])+(m.angry&&n>2?1:0)):k==='dive'?pick(Math.max(1,Math.round(n/[5,3.4,2.8][D]))):[]};
 if(k==='beam')m.intent.need=Math.ceil(n*[.4,.5,.6][D]);if(k==='armor')m.intent.need=Math.max(1,Math.round(n*[.4,.55,.7][D]));
 if(D<2&&['icicle','beam','tail','fly','armor'].includes(k)&&!m['s_'+k]){m['s_'+k]=1;ev.push({e:'tip',k})}}
const DCLUE={icicle:0,beam:0,tail:1,armor:2,rest:2,fly:3,dive:3,crash:3,stun:3};
// what players are told: 0 the move and its targets, 1 the move only, 2 just a clue that fits several moves
const CLUE={swipe:0,boulder:0,slam:1,frost:1,rest:2,guard:2,feast:2,stun:3};
function startRound(m,rnd=Math.random){
 m.round++;const ev=[];for(const p of m.players)if(p.rest&&m.round>=p.rest){p.rest=0;p.pow=1}
 if(m.round===RULES.storm&&!m.boss&&!m.story){m.storm=true;ev.push({e:'storm'})}
 if(m.storm)m.players.forEach(p=>{if(p.alive)p.ammo=Math.min(RULES.maxAmmo,p.ammo+1)});
 if(m.boss)plan(m,ev,rnd);if(m.story)planS(m,ev,rnd);
 if(!m.gift&&m.round>1&&--m.giftWait<=0&&rnd()<.7){m.gift=true;ev.push({e:'gift'})}
 return ev}
// free giants and doubles were as strong as a Legendary in 1v1, so there Bjorn and Ginger pay a snowball for them
const price=(m,p)=>duel(m)&&(p.char===5||p.char===6)?1:0;
// Mjolnir's axe needs a break after he catches it. With none, somebody throwing it whenever they could won 76 to 88% of 4-player matches
const AXE_REST=2;
// Rage lasts the two rounds after the roar (or after the Hunter shoots him)
// Rage lasts a round less in 1v1, and the Hunter's shots only make a rival bleed outside it
const RAGE_N=m=>duel(m)?2:3,GUN_CUT=.5,ROAR=m=>duel(m)?1:2,raging=(m,p)=>!!p&&!p.boss&&!p.foe&&m.round>p.rgS&&m.round<=p.rgS+RAGE_N(m);
const powerOk=(m,p)=>p.pow>0&&!(p.cool>=m.round)&&!raging(m,p)&&(m.story||m.round>=RULES.power-(p.char===8?1:0))&&!(p.char===1&&p.hp>=RULES.lives);
function legal(m,p,a){
 if(!p||!p.alive||p.frozen||p.boss||!a)return false;const foe=m.players.find(q=>q.id===a.to);
 if(p.knee&&a.to===p.knee&&['throw','giant','power'].includes(a.t))return false;
 switch(a.t){
  case'throw':return p.ammo>=1&&!!foe&&foe.alive&&isFoe(m,p,foe);
  case'giant':return p.ammo>=RULES.giant&&!!foe&&foe.alive&&isFoe(m,p,foe);
  case'power':return powerOk(m,p)&&p.ammo>=price(m,p)&&(!POWERS[p.char].aim||!!foe&&foe.alive&&isFoe(m,p,foe));
  case'pass':return m.teams&&!!foe&&foe.alive&&foe!==p&&foe.team===p.team&&p.ammo>=1&&foe.ammo<RULES.maxAmmo;
  case'dig':return !!foe&&canDig(m,p,foe);
  case'block':return !m.storm&&p.fort>0&&(m.boss||m.story||!raging(m,p));
  case'mirror':return !m.storm&&p.item==='mirror';
  case'blizzard':return p.item==='blizzard';
  case'grab':return m.gift;
  // spend the turn and the bleeding stops. Only there while you bleed
  case'bandage':return !!p.bleed;
  case'load':return p.ammo<RULES.maxAmmo}
 return false}
function openGift(p,rnd){let r=rnd()*100,k;for(k in ITEMS){r-=ITEMS[k].w;if(r<0)break}if(k==='cocoa'&&p.hp>=RULES.lives)k='pile';if(k==='cocoa')p.hp++;else if(k==='pile')p.ammo=Math.min(RULES.maxAmmo,p.ammo+3);else p.item=k;return k}
function resolve(m,acts,rnd=Math.random){
 const P=m.players,by=id=>P.find(p=>p.id===id),live=P.filter(p=>p.alive),A={},ev=[],dmg={},from={},shots=[],boss=bossOf(m),dbl=openB(m)?2:1;
 acts=scout(m,acts,rnd);const seen=[],given=acts;
 // Night eyes: whoever used it plays a normal move instead. A person has already picked it (eyes is set), for a bot or an empty clock it's picked here
 for(const p of live)if(usesEyes(m,p,acts[p.id])){const a=acts[p.id].eyes?acts[p.id]:peekMove(m,p.id,given,rnd);acts={...acts,[p.id]:a.t==='power'?{t:'load'}:{t:a.t,to:a.to}};p.pow--;seen.push(p.id);ev.push({e:'power',by:p.id,c:p.char,k:'eyes',...(given[p.id].eyes||given[p.id].pre?{pre:1}:{})})}
 for(const p of live){A[p.id]=p.boss?{t:'boss',k:m.intent.k}:p.foe?p.frozen?{t:'frozen'}:{...p.act}:p.frozen?{t:'frozen'}:legal(m,p,acts[p.id])?{t:acts[p.id].t,to:acts[p.id].to}:p.ammo<RULES.maxAmmo?{t:'load'}:{t:'idle'};p.frozen=false;dmg[p.id]=0;from[p.id]=[]}
 // The Hunter and Greg hold a grudge, once a match each: whoever the other one has hurt takes 2 lives with his next hit on him (the Hunter only with his gun). fd: 1 holding it, 2 used. Never more than 2, never through a fort
 const rivals=(a,b)=>!!a&&!!b&&!a.boss&&!b.boss&&(a.char===23&&b.char===24||a.char===24&&b.char===23);let hitBack=0,shd=0;
 const air=boss&&m.intent.k==='fly',struck=new Set(),/* Human Shield: from the moment Impale lands, that rival takes the next hit meant for the King (their own hits still land on him). One hit, whenever it comes, and only while they're alive. shd says the last hit was passed on, so it brings nothing else with it */
 spare=(v,n,b)=>{const q=n>0&&v.subj&&!v.boss&&(!b||b.id!==v.subj)&&live.find(q=>q.id===v.subj);if(!q)return false;v.subj='';const z=st(q),e={e:'shield',id:v.id,to:q.id,by:b?b.id:'',r:z==='dodge'?'dodge':z==='block'||z==='mirror'?'block':'hit',n:0};ev.push(e);if(e.r==='hit')e.n=hurt(q,n,b);shd=1;return true},hurt=(v,n,b)=>{shd=0;if(spare(v,n,b))return 0;if(v.pk>0&&n>0){v.pk=Math.max(0,v.pk-Math.ceil(n));struck.add(v.id);ev.push({e:'crack',id:v.id,left:v.pk});if(!v.pk)v.bare=3;return 0}if(b&&b.fd===1&&n===1&&rivals(v,b)&&A[v.id]&&A[v.id].t!=='block'&&(b.char===24||A[b.id]&&A[b.id].t==='power')){b.fd=2;n=2;hitBack=1}if(v.wall){v.wall=0;if(!--n)return 0}if(n>1&&!v.foe&&hasHead(v)&&!duel(m)){v.headless=true;ev.push({e:'head',id:v.id});return 0}if(v.boss){if(m.intent.k==='armor'){m.shell+=n;if(b&&b!==v)b.hits+=n;return n}if(air)m.down=true;n*=dbl}if(v.foe&&A[v.id].t==='rest'&&!A[v.id].calm)n*=2;dmg[v.id]+=n;if(b&&b!==v)from[v.id].push([b,n]);return n};
 const st=q=>{const a=A[q.id];return a.t==='power'&&(q.char===0||q.char===9||q.char===4||m.story&&q.char===11||q.char===26&&(m.boss||m.story))||a.t==='fade'||a.t==='circle'||a.t==='stone'?'dodge':a.t==='shield'?'block':a.t==='mock'?'mirror':a.t};
 // the legendary move lands before anything else. Whoever it buries loses their move, and a move aimed at them is kept for later
 const gone=new Set(),lists=live.filter(p=>A[p.id].t==='power'&&POWERS[p.char].k==='wrath');
 for(const p of lists){p.pow--;const e={e:'power',by:p.id,c:p.char,k:'wrath',out:[]};ev.push(e);
  for(const x of live)if(isFoe(m,p,x)){const s=st(x);if(x.char===4&&!duel(m))e.out.push([x.id,'nice',0]);else if(s==='dodge')e.out.push([x.id,'dodge',0]);else if(s==='block'||s==='mirror'){x.blocks++;e.out.push([x.id,'block',0])}else e.out.push([x.id,'hit',hurt(x,x.boss?2:1,p)])}
  e.heal=!duel(m)&&p.hp<RULES.lives&&e.out.some(o=>o[1]==='hit')?1:0;p.hp+=e.heal}
 if(lists.length){for(const p of live)if(dmg[p.id]>=p.hp)gone.add(p.id);
  const up=live.filter(p=>!gone.has(p.id)),done=boss?gone.has('boss')||up.length<2:m.teams?new Set(up.map(p=>p.team)).size<2:up.length<2;
  if(gone.size)ev.filter(e=>e.k==='wrath').pop().ko=[...gone];
  for(const p of live){const a=A[p.id];if(lists.includes(p)||p.boss)continue;if(gone.has(p.id))A[p.id]={t:'gone',was:a};else if(done||a.to&&gone.has(a.to))A[p.id]={t:'hold',was:a}}}
 for(const i of seen)A[i].eyes=1;
 // the ice hammer stops whatever its target was doing this round, unless they were hiding or dodging. Nothing is used up. Two hammers swung at each other both land. Raid bosses and Adventure enemies are frozen for the next round instead
 for(const p of live)if(A[p.id].t==='power'&&POWERS[p.char].k==='hammer'){const q=by(A[p.id].to),a=q&&A[q.id];if(a&&!q.boss&&!q.foe&&!(q.subj&&live.some(x=>x.id===q.subj))&&!['dodge','block','mirror'].includes(st(q))&&['throw','giant','load','power','grab','pass','dig','blizzard'].includes(a.t)&&!(a.t==='power'&&['hammer','wrath'].includes(POWERS[q.char].k)))A[q.id]={t:'iced',was:a}}
 for(const p of live){const t=A[p.id].t;
  if(p.foe){if(t==='throw'||t==='giant')shots.push([p,by(A[p.id].to),t==='giant']);if(t==='throw'&&A[p.id].two)shots.push([p,by(A[p.id].to),false]);continue}
  if(t==='block')p.fort--;else p.fort=Math.min(RULES.fort,p.fort+1);
  if(t==='load')p.ammo++;if(t==='throw'||t==='pass')p.ammo--;if(t==='giant')p.ammo-=RULES.giant;
  if(t==='mirror'||t==='blizzard')p.item=null;
  if(t==='throw'||t==='giant')shots.push([p,by(A[p.id].to),t==='giant'])}
 // powers
 const ward=q=>{const z=st(q);return z==='dodge'?'dodge':z==='mirror'||q.boss&&m.intent.k==='guard'?'mirror':z==='block'?'fort':'hit'},guarded=(q,r)=>{if(r==='fort'||r==='mirror'&&!q.boss){q.blocks++;guard.add(q.id)}},axes=[],shot=[],bag=[],kneel=[],full=(q,n)=>{q.ammo=Math.min(RULES.maxAmmo,q.ammo+n)},chill=[],cuts=[],guard=new Set(),was=new Map(live.map(p=>[p.id,p.blocks]));
 for(const p of live){const a=A[p.id];if(a.t!=='power'||lists.includes(p))continue;p.pow--;p.ammo-=price(m,p);const w=POWERS[p.char].k,q=a.to&&by(a.to),e={e:'power',by:p.id,c:p.char,k:w,to:POWERS[p.char].aim?a.to:undefined,...(price(m,p)?{cost:price(m,p)}:{})};ev.push(e);
  if(w==='slide')p.ammo=Math.min(RULES.maxAmmo,p.ammo+1);
  if(w==='eyes')p.ammo=Math.min(RULES.maxAmmo,p.ammo+2);
  if(w==='patch')p.hp=Math.min(RULES.lives,p.hp+1);
  if(w==='steal'){const deep=q.boss||q.foe,n=Math.min(3,deep?3:q.ammo,RULES.maxAmmo-p.ammo);if(!deep)q.ammo-=n;p.ammo+=n;e.n=n}
  // Santa's coal lands like a giant snowball. Krampus is used to coal, so it only takes 1 from him. In raids it's 1 damage, and the teammate with the fewest snowballs gets one on the way past (every number here is tuned by simulation)
  if(w==='sleigh'){const z=st(q);e.r=z==='dodge'?'dodge':z==='mirror'||q.boss&&m.intent.k==='guard'?'mirror':z==='block'?'fort':'hit';if(e.r==='mirror'&&!q.boss)q.blocks++;if(e.r==='fort'){guard.add(q.id);if(COAL(m,q)>1)e.n=hurt(q,1,p);else q.blocks++}if(e.r==='hit')e.n=hurt(q,COAL(m,q),p);if(m.boss)e.gave=live.filter(x=>!x.boss&&x!==p&&x.ammo<RULES.maxAmmo).sort((a,b)=>a.ammo-b.ammo).slice(0,1).map(x=>{x.ammo++;return x.id})}
  if(w==='frenzy'){const o=live.filter(x=>isFoe(m,p,x)&&x!==q&&!gone.has(x.id)),two=o.length?o[Math.floor(rnd()*o.length)]:null;e.out=[];for(const x of two?[q,two]:q.boss?[q,q]:[q]){const z=st(x);if(z==='dodge')e.out.push([x.id,'dodge',0]);else if(z==='mirror'||x.boss&&m.intent.k==='guard'){if(!x.boss)x.blocks++;e.out.push([x.id,'mirror',0])}else if(z==='block'){x.blocks++;guard.add(x.id);e.out.push([x.id,'block',0])}else e.out.push([x.id,'hit',hurt(x,1,p)])}}
  // Midnight Ride: a life, and every snowball they had. A boss has none to take, so there he finds some on the way past
  if(w==='ride'){const z=st(q);e.r=z==='dodge'?'dodge':z==='mirror'||q.boss&&m.intent.k==='guard'?'mirror':z==='block'?'fort':'hit';if(e.r==='mirror'&&!q.boss||e.r==='fort'){q.blocks++;guard.add(q.id)}if(e.r==='hit'){const deep=q.boss||q.foe,had=deep?2:q.ammo;e.n=hurt(q,1,p);e.took=shd?0:had;if(!shd){if(!deep)q.ammo=0;p.ammo=Math.min(RULES.maxAmmo,p.ammo+had)}}}
  // Thunder Throw: one hit now, and one more when the axe comes home at the end of the next round. Each can be stopped
  if(w==='thunder'){e.r=ward(q);if(e.r==='hit')e.n=hurt(q,1,p);else guarded(q,e.r);axes.push([q,p.id])}
  // Double Barrel: lands like a snowball, but a snowball coming the other way from the same rival is blown apart. A raging Greg's is too heavy for that
  if(w==='blast'){p.cool=m.round+1;const b=A[q.id],mad2=q.char===24&&raging(m,q);e.r=q.char===26&&b.t==='power'&&!m.story?'catch':ward(q);if(!mad2&&!q.boss&&(b.t==='throw'||b.t==='giant')&&b.to===p.id){e.pierce=b.t==='giant'?2:1;shot.push([q,p])}
   if(e.r==='hit'){hitBack=0;e.n=hurt(q,1,p);if(hitBack)e.gd=1;if(!shd)bag.push([p,q]);if(!shd&&!duel(m)&&!q.boss&&rnd()<GUN_CUT){e.bleed=1;cuts.push([q,p.id])}}else if(e.r==='catch')full(q,1);else guarded(q,e.r)}
  if(w==='rage'){const h=p.ammo;full(p,ROAR(m));e.n=p.ammo-h;p.rgS=m.round}
  // Pounce: worse for somebody with their hands full
  if(w==='pounce'){const b=A[q.id].t;e.r=ward(q);if(e.r==='hit'){e.soft=!q.boss&&['load','grab','dig','idle'].includes(b)?1:0;e.n=hurt(q,1+e.soft,p)}else guarded(q,e.r)}
  if(w==='antler'){const h=p.ammo;full(p,m.boss||m.story?2:1);e.n=p.ammo-h}
  if(w==='boulder')shots.push([p,q,true]);
  if(w==='double'){const o=live.filter(x=>isFoe(m,p,x)&&x!==q&&!gone.has(x.id));shots.push([p,q,false],[p,o.length?o[Math.floor(rnd()*o.length)]:q,false])}
  // Impale: a life, and they kneel. Nobody can attack the one they kneel to for a round
  if(w==='impale'){e.r=ward(q);if(e.r==='hit'){e.n=hurt(q,duel(m)?1:2,p);if(!q.boss)kneel.push([q,p.id]);if(!q.boss&&!q.foe&&!duel(m))p.subj=q.id;if(!q.boss&&!q.foe&&dmg[q.id]<q.hp)e.knee=1}else{if(e.r==='fort')q.fort=0;guarded(q,e.r)}}
  if(w==='rush'){e.ok=st(q)!=='dodge'&&!(q.boss&&m.intent.k==='guard');if(e.ok)e.n=hurt(q,1,p)}
  // the hammer: a life, and their move is stopped (see 'iced' above). A fort takes the blow instead and is smashed, a mirror just stops it
  // Winter's Edge: two lives. A fort takes one and breaks, a mirror or Krampus' horns just turn the blade
  if(w==='edge'){const z=st(q);e.r=z==='dodge'?'dodge':z==='mirror'||q.boss&&m.intent.k==='guard'?'mirror':z==='block'?'fort':'hit';if(e.r==='mirror'&&!q.boss)q.blocks++;if(e.r==='fort'){q.fort=0;guard.add(q.id);e.n=EDGE(m)>1?hurt(q,1,p):0}// raid bosses don't bleed, so there the extra life lands with the slash. It isn't doubled on a stunned boss
   if(e.r==='hit'){const last=p.hp===1;e.n=hurt(q,EDGE(m)+(last&&q.boss?1/dbl:0),p);if(last&&!q.boss&&!shd){e.bleed=1;cuts.push([q,p.id])}}}
  if(w==='hammer'){const z=st(q);e.r=z==='dodge'?'dodge':z==='block'?'fort':z==='mirror'?'mirror':'hit';if(e.r==='fort'){q.fort=0;q.blocks++}if(e.r==='mirror')q.blocks++;if(e.r==='hit'){e.n=hurt(q,1,p);if(shd)e.sh=1;else if(q.boss||q.foe){chill.push(q);e.cx=1}else if(A[q.id].t==='iced')e.cx=1}}}
 for(const p of live){const a=A[p.id];
  if(a.t==='blizzard'){const e={e:'blizzard',by:p.id,hit:[]};ev.push(e);for(const q of live)if(isFoe(m,p,q)&&!gone.has(q.id)&&!['block','mirror','dodge'].includes(st(q)))e.hit.push([q.id,hurt(q,q.boss?2:1,p)])}
  if(a.t==='pass'){const q=by(a.to);q.ammo=Math.min(RULES.maxAmmo,q.ammo+1);ev.push({e:'pass',by:p.id,to:q.id})}}
 // Storm Charge: the next plain throw spends it, whether it lands or not
 const zap=new Set(live.filter(p=>p.charged&&A[p.id].t==='throw').map(p=>p.id));for(const p of live)if(zap.has(p.id))p.charged=false;
 for(const[p,q0,g0]of shots){let q=q0,by2=p,via;const rg=A[p.id].t==='throw'&&raging(m,p),g=g0||rg;
  if(A[p.id].t!=='power'&&shot.some(([a,b])=>a===p&&b===q0)){ev.push({e:'ball',by:p.id,to:q0.id,g,res:'pierced',n:0});continue}
  // a throw at the snow bunny's decoy glances off at one of her other rivals
  if(q0.char===9&&A[q0.id].t==='power'){via=q0.id;q0.grudge[p.id]=(q0.grudge[p.id]||0)+1;const o=live.filter(x=>x!==p&&isFoe(m,q0,x)&&!gone.has(x.id)&&!(x.char===9&&A[x.id].t==='power'));if(!o.length){ev.push({e:'ball',by:p.id,to:via,via,g,res:'decoy',n:0});continue}q=o[Math.floor(rnd()*o.length)];by2=q0}
  hitBack=0;const s=st(q);let res='hit',n=g?2:1,fury=0;
  if(s==='dodge'){res='dodge';n=0}
  else if(q.char===26&&s==='power'){res='catch';n=0;full(q,g?2:1)}
  else if(air&&q.boss&&!g){res='dodge';n=0}
  else if(s==='mirror'||q.boss&&m.intent.k==='guard'){res='mirror';n=hurt(p,n,q)}
  else if(s==='block'){guard.add(q.id);const lob=p.foe&&A[p.id].lob,thru=g&&!rg&&!lob;res=thru?'smash':'block';n=thru?1:0;if(!thru)q.blocks++;if(lob)q.fort=0; /* a raging throw is no match for a fort, a real giant is */if(n)n=hurt(q,n,by2)}
  else{if(!g&&zap.has(p.id)&&A[p.id].t==='throw'){n++;fury=2}else if(!g&&fierce(m,p)&&(!duel(m)||p.ammo>0)){if(duel(m))p.ammo--;n++;fury=1}n=hurt(q,fury&&q.boss&&dbl>1?n-.5:n,by2)}
  q.grudge[by2.id]=(q.grudge[by2.id]||0)+(res==='mirror'?0:1);
  ev.push({e:'ball',by:p.id,to:q.id,g,res,n,...(via?{via}:{}),...(fury?{fury}:{}),...(rg?{rg:1}:{}),...(hitBack?{gd:1}:{}),...(!g&&zap.has(p.id)&&A[p.id].t==='throw'?{zp:1}:{})})}
 let heal=0;
 // the boss swings after everyone has thrown, unless that finished him
 if(boss&&m.raid==='dragon'&&dmg.boss<boss.hp&&!openB(m)){const I=m.intent,e={e:'boss',k:I.k,out:[]},n=1+(m.round>=RULES.rage?1:0),T=live.filter(q=>!q.boss&&!gone.has(q.id)&&dmg[q.id]<q.hp),safe=q=>['block','mirror','dodge'].includes(st(q)),out=(q,r,n)=>e.out.push([q.id,r,n]);
  // what each of his attacks does to one player. soft: a fort takes the edge off, brk: the fort breaks
  const strike=(q,n,brk,soft)=>{const s=st(q);if(s==='dodge')out(q,'dodge',0);else if(s==='mirror')out(q,'mirror',hurt(boss,2,q));else if(s==='block'){q.blocks++;if(brk)q.fort=0;if(soft)out(q,'smash',hurt(q,n-1,boss));else out(q,brk?'break':'block',0)}else out(q,'hit',hurt(q,n,boss))};
  if(I.k==='icicle')T.filter(q=>I.to.includes(q.id)).forEach(q=>strike(q,n,true));
  if(I.k==='dive')T.filter(q=>I.to.includes(q.id)).forEach(q=>strike(q,n+1,false,true));
  if(I.k==='beam'){e.need=Math.min(I.need,T.length);e.n=T.filter(safe).length;e.ok=e.n>=e.need;T.forEach(q=>{if(!e.ok)strike(q,n,true);else if(safe(q))strike(q,n,false)})}
  if(I.k==='tail')T.forEach(q=>{if(['load','grab','dig','idle'].includes(st(q))){strike(q,n);q.ammo=Math.max(0,q.ammo-1)}else out(q,safe(q)?'block':'jump',0)});
  if(I.k==='armor'){e.need=I.need;e.n=m.shell;e.ok=m.shell>=I.need;if(e.ok)m.next='crash';else T.forEach(q=>strike(q,n,false))}
  if(I.k==='fly'){e.down=m.down;m.next=m.down?'crash':'dive'}
  ev.push(e)}
 else if(boss&&m.raid!=='dragon'&&boss.alive&&dmg.boss<boss.hp&&!openB(m)&&m.intent.k!=='guard'){const I=m.intent,e={e:'boss',k:I.k,out:[]},n=1+(m.round>=RULES.rage?1:0)+(I.k==='boulder'?1:0);
  if(I.k==='feast'){e.ok=dmg.boss<I.need;e.need=I.need;if(e.ok){e.n=Math.min(I.heal,boss.max-boss.hp+dmg.boss);heal=e.n}}
  for(const id of I.to){const q=by(id);if(!q||!q.alive||gone.has(id))continue;const s=st(q);
   if(s==='dodge')e.out.push([id,'dodge',0]);
   else if(s==='mirror')e.out.push([id,'mirror',hurt(boss,2,q)]);
   else if(s==='block'){q.blocks++;if(I.k==='boulder')e.out.push([id,'smash',hurt(q,n-1,boss)]);else e.out.push([id,'block',0])}
   else if(I.k==='frost'){chill.push(q);e.out.push([id,'frost',0])}
   else e.out.push([id,'hit',hurt(q,n,boss)])}
  ev.push(e)}
 if(m.story)foeMoves(m,A,ev,{live,dmg,gone,hurt,st,by,chill,struck,kneel});
 const grab=live.filter(p=>A[p.id].t==='grab');
 if(grab.length>1)ev.push({e:'bump',ids:grab.map(p=>p.id)});
 if(grab.length===1){const p=grab[0];
  if(dmg[p.id])ev.push({e:'drop',id:p.id});
  else{m.gift=false;m.giftWait=2;ev.push({e:'item',id:p.id,k:openGift(p,rnd)})}}
 // a cut from Winter's Edge takes one more life at the end of the round after it
 for(const q of live)if(q.bleed&&A[q.id].t==='bandage'){q.bleed='';ev.push({e:'bandage',id:q.id})}
 for(const q of live)if(q.bleed){const b=by(q.bleed);q.bleed='';if(!gone.has(q.id))ev.push({e:'bleed',id:q.id,by:b.id,n:hurt(q,1,b)})}for(const[q,b]of cuts)q.bleed=b;
 for(const b of live)if(b.axe){const q=by(b.axe),up=!duel(m)&&q&&q.alive&&!gone.has(q.id),r=up?ward(q):'none',e={e:'axe',id:b.axe,by:b.id,r,n:0};b.axe='';if(r==='hit')e.n=hurt(q,1,b);else if(up)guarded(q,r);ev.push(e);if(!duel(m)&&!m.boss)b.rest=m.round+AXE_REST+1}for(const[q,b]of axes)by(b).axe=q.id;
 const down=[],one=new Set(live.filter(p=>p.hp===1).map(p=>p.id));
 for(const p of live){if(!dmg[p.id])continue;const lost=Math.min(p.hp,dmg[p.id]);p.hp-=lost;p.taken+=lost;if(p.hp<=0&&p.char===4&&!p.boss&&!p.saved&&!duel(m)){if(from[p.id].some(([b])=>b.char===8&&!b.boss))ev.push({e:'grudge',id:p.id});else{p.saved=true;p.hp=1;ev.push({e:'miracle',id:p.id})}}
  // an empty suit of armor falls to pieces instead. Hit the pile, or it gets up again, once
  if(p.hp<=0&&p.foe==='armor'&&!p.pile&&!p.risen){p.pile=1;p.hp=1;ev.push({e:'crumble',id:p.id})}
  from[p.id].forEach(([b,n])=>b.hits+=n);
  if(p.hp<=0){p.alive=false;p.bleed='';p.axe='';p.out=m.round;down.push(p.id);new Set(from[p.id].map(x=>x[0])).forEach(b=>b.kos++)}
  // Payback: a snowball for every life he loses, as long as he's still standing
  else if(PASSIVE[p.char]&&PASSIVE[p.char].k==='payback'&&!p.boss&&lost&&!p.paid&&p.ammo<RULES.maxAmmo){const n=duel(m)?1:Math.min(lost,RULES.maxAmmo-p.ammo);if(duel(m))p.paid=true;p.ammo+=n;ev.push({e:'payback',id:p.id,n})}}
 for(const p of live)if(p.alive&&!p.boss&&!p.charged&&PASSIVE[p.char]&&PASSIVE[p.char].k==='storm'&&p.blocks>was.get(p.id)){p.charged=true;ev.push({e:'charge',id:p.id})}
 for(const p of live)if(p.alive&&p.hp===1&&!one.has(p.id)&&!p.boss&&PASSIVE[p.char]&&PASSIVE[p.char].k==='stand')ev.push({e:'stand',id:p.id});
 // Broken Crown: a life lost wakes the trident up again. In 1v1 only the first time he's down to 1
 for(const p of live)if(p.alive&&!p.boss&&!p.foe&&PASSIVE[p.char]&&PASSIVE[p.char].k==='crown'&&dmg[p.id]>0&&!p.pow&&(!duel(m)||p.hp===1&&!p.crown)){p.crown=1;p.pow=1;ev.push({e:'crown',id:p.id})}
 // in raids there's nobody to hide behind, so there a lost life also gives him a snowball
 if(m.boss)for(const p of live)if(p.alive&&!p.boss&&PASSIVE[p.char]&&PASSIVE[p.char].k==='crown'&&dmg[p.id]>0&&p.ammo<RULES.maxAmmo){p.ammo++;ev.push({e:'payback',id:p.id,n:1,cr:1})}
 for(const p of live)if(p.subj&&(!p.alive||!m.players.some(q=>q.id===p.subj&&q.alive)))p.subj='';
 // Trophy: the Hunter's gun or a raging Greg buries somebody, and he finds a snowball. One a round, and not in 1v1, raids or Adventure
 if(!duel(m)&&!m.boss&&!m.story)for(const p of live)if(p.alive&&p.ammo<RULES.maxAmmo&&(p.char===23&&bag.some(([a,q])=>a===p&&!q.alive)||p.char===24&&raging(m,p)&&live.some(q=>!q.alive&&from[q.id].some(([b])=>b===p)))){p.ammo++;ev.push({e:'trophy',id:p.id,n:1})}
 for(const p of live)p.knee='';for(const[q,b]of kneel)if(q.alive)q.knee=b;
 if(m.story)foeAfter(m,A,ev,{live,dmg,by});
 if(heal&&boss.alive)boss.hp=Math.min(boss.max,boss.hp+heal);
 chill.forEach(q=>{if(q.alive)q.frozen=true});
 for(const p of live)if(p.alive&&!p.fd&&from[p.id].some(([b])=>rivals(p,b)&&b.alive)&&(p.char===24||p.pow>0)){p.fd=1;ev.push({e:'feud',id:p.id})}
 for(const e of ev)if(e.bleed&&!by(e.to).alive)delete e.bleed;
 const late=down.filter(i=>!gone.has(i));if(late.length)ev.push({e:'ko',ids:late});
 for(const p of live)if(A[p.id].t==='dig'){const q=by(A[p.id].to),ok=!dmg[p.id]&&!q.alive;if(ok){q.alive=true;q.dug=true;q.hp=1;q.ammo=0;q.fort=RULES.fort;q.item=null;q.frozen=false;q.out=0}ev.push({e:'dig',by:p.id,to:q.id,ok})}
 const left=P.filter(p=>p.alive);
 if(m.boss){if(!boss.alive||left.length<2){m.over=true;m.winners=boss.alive?['boss']:P.filter(p=>!p.boss).sort((a,b)=>b.alive-a.alive||b.hits-a.hits).map(p=>p.id)}}
 else if(m.story){const h=P.find(p=>!p.foe);if(!h.alive){m.over=true;m.winners=left.map(p=>p.id)}else if(left.length===1){if(m.wave<m.waves.length-1)m.clear=true;else{m.over=true;m.winners=[h.id]}}}
 else if(m.teams){const on=[...new Set(left.map(p=>p.team))];if(on.length<2){m.over=true;let w=on;if(!w.length){const fell=[...new Set(P.filter(p=>down.includes(p.id)).map(p=>p.team))],h=t=>P.filter(p=>p.team===t).reduce((s,p)=>s+p.hits,0),b=Math.max(...fell.map(h));w=fell.filter(t=>h(t)===b)}m.tie=w.length>1;m.winners=P.filter(p=>w.includes(p.team)).sort((a,b)=>b.alive-a.alive||b.hits-a.hits).map(p=>p.id)}}
 else if(left.length<=1){m.over=true;
  if(left.length)m.winners=[left[0].id];
  else{const c=P.filter(p=>down.includes(p.id)),b=Math.max(...c.map(p=>p.hits));m.winners=c.filter(p=>p.hits===b).map(p=>p.id);m.tie=m.winners.length>1}}
 return{acts:A,events:ev,dmg}}
// The rivals cancel out: Krampus's list can't touch Nick, and Nick's Miracle can't save him from Krampus. That keeps them level
// tuned by simulation: one life in 1v1. Last Stand is the same everywhere, bosses included, except that its throws cost an extra snowball in 1v1 (the owner wanted it simple)
const COAL=(m,q)=>duel(m)||m.boss||q&&q.char===8?1:2,EDGE=m=>duel(m)?1:2;
// Lose Your Head: the Horseman's pumpkin takes the first big hit (2 lives or more) for him. Taking any first hit won him 87% of 1v1s. It's off in 1v1
const hasHead=p=>!p.boss&&!p.headless&&!!PASSIVE[p.char]&&PASSIVE[p.char].k==='head';
// Last Stand: the Shogun's plain throws hit harder at 1 life. On a stunned boss the extra life is not doubled (3, not 4)
const fierce=(m,p)=>!p.boss&&!!PASSIVE[p.char]&&PASSIVE[p.char].k==='stand'&&p.hp===1;
const usesEyes=(m,p,a)=>!m.story&&!!a&&!!POWERS[p.char]&&POWERS[p.char].k==='eyes'&&(a.t==='power'||!!a.eyes)&&!p.frozen&&powerOk(m,p);
// the best answer once every other pick is known: try each move on a copy of the match and keep the one that ends best
function peekMove(m,id,acts,rnd=Math.random){
 const me=m.players.find(p=>p.id===id),T=['block','load','grab','mirror','blizzard'].map(t=>({t})),o={};
 for(const q of m.players)if(q!==me)T.push({t:'throw',to:q.id},{t:'giant',to:q.id},{t:'pass',to:q.id},{t:'dig',to:q.id});
 for(const q of m.players)if(acts[q.id])o[q.id]=q!==me&&usesEyes(m,q,acts[q.id])?{t:'load'}:acts[q.id];
 const sum=(M,f)=>M.players.reduce((s,q)=>s+f(q),0),ours=q=>!q.boss&&m.teams&&q.team===me.team,val=M=>{const p=M.players.find(q=>q.id===id),b=bossOf(M);
  let v=p.hp*2.4+(hasHead(p)?2.4:0)+(p.alive?3:0)+p.hits*1.5+p.kos*1.5+Math.min(4,p.ammo)*.4+p.fort*.15+(p.item?1:0)+(M.over&&M.winners.includes(id)?9:0);
  if(M.teams)v+=sum(M,q=>ours(q)&&q!==p?q.hp*1.8+(q.alive?2.5:0)+q.ammo*.3:0);if(b)v+=(M.next==='crash'?4:M.next==='dive'?-1.5:0)-b.hp*.3;return v};
 let best={t:'load'},bv=-1e9;
 for(const a of T){if(!legal(m,me,a))continue;const M=JSON.parse(JSON.stringify(m));resolve(M,{...o,[id]:a},rnd);const v=val(M)+rnd()*.2;if(v>bv){bv=v;best=a}}
 return best}
// raid teammates. Always the same skill, matched to the players each difficulty is balanced around, so a team with bots
// has the same odds as a team of friends. They read his stance like anyone can, but never know hidden targets
const RQ={krampus:[.59,.86,.9],dragon:[.53,.85,.91]};
// In raids and team battles Night eyes is for the whole team: bot teammates pick again now that they know what's coming (re marks one that already has)
const crew=(m,p,L)=>p.alive&&!p.boss&&!p.foe&&!p.frozen&&!L.includes(p)&&(m.boss||m.teams&&!m.story&&L.some(o=>o.team===p.team));
function scout(m,acts,rnd=Math.random){if(!m.boss&&m.teams&&!m.story){const L=m.players.filter(p=>p.alive&&usesEyes(m,p,acts[p.id])),o={...acts};if(L.length)for(const p of m.players)if(p.bot&&crew(m,p,L)&&!usesEyes(m,p,acts[p.id])&&!(acts[p.id]&&acts[p.id].re))o[p.id]={...peekMove(m,p.id,o,rnd),re:1};return o}
 if(!m.boss||!m.players.some(p=>p.alive&&usesEyes(m,p,acts[p.id])))return acts;const o={...acts};
 for(const p of m.players)if(p.bot&&p.alive&&!p.boss&&!p.frozen&&!usesEyes(m,p,acts[p.id])&&!(acts[p.id]&&acts[p.id].re))o[p.id]={...raidMove(m,p.id,rnd,true),re:1};return o}
function raidMove(m,id,rnd,told){
 const p=m.players.find(q=>q.id===id),I=m.intent,k=I.k,up=m.players.filter(q=>q.alive&&!q.boss),bots=up.filter(q=>q.bot),L=a=>legal(m,p,a)?a:null,K=POWERS[p.char].k,B='boss';
 const th=L({t:'throw',to:B}),gi=L({t:'giant',to:B}),bl=L({t:'mirror'})||L({t:'block'}),ld=L({t:'load'}),pw=L({t:'power',to:B}),bz=L({t:'blizzard'}),dead=m.players.find(q=>canDig(m,p,q)),dg=dead?{t:'dig',to:dead.id}:null,gr=bots[0]===p?L({t:'grab'}):null;
 if(!told&&rnd()>RQ[m.raid||'krampus'][m.dif]){const o=[th,th,gi,bl,ld,ld,L({t:'grab'}),pw,bz].filter(Boolean);return o.length?o[Math.floor(rnd()*o.length)]:{t:'load'}}
 const hit=['rush','boulder','steal','double','hammer','wrath','edge','sleigh','frenzy','ride','thunder','blast','rage','pounce'].includes(K)?pw:null,save=['slide','decoy','sleigh','antler'].includes(K)?pw:null,me=I.to.includes(id),any=a=>a||ld||bl||th||{t:'load'},hid=!told&&m.dif>0&&['icicle','dive','swipe','boulder','frost'].includes(k);
 if(!told&&K==='eyes'&&pw&&(hid||!m.dif&&!openB(m)))return pw;if(K==='patch'&&p.hp===1&&pw)return pw;
 if(openB(m))return K!=='hammer'&&hit||bz||gi||th||any();
 if(k==='guard')return dg||gr||any(ld);
 if(k==='feast')return gi||hit||th||any();
 if(k==='fly')return gi||K!=='double'&&hit||dg||gr||any(ld);
 if(k==='armor')return gi||th||hit||bl||any();
 if(k==='tail')return gi||th||bl||any();
 if(k==='beam'){const n=bots.filter(q=>q.fort>0).indexOf(p);return n>=0&&n<I.need&&bl?bl:dg||th||any()}
 if(!hid&&me||hid&&p.hp<=(k==='dive'||k==='boulder'?2:1))return bl||save||th||any();
 return dg||p.ammo<3&&rnd()<.5&&ld||gi||th||gr||any()}
// how keen bots are to throw the axe. It comes back, so there's no reason to save it
const AXE_W=3;
function botMove(m,id,rnd=Math.random){
 if(m.boss)return raidMove(m,id,rnd);
 const p=m.players.find(q=>q.id===id),foes=m.players.filter(q=>q.alive&&isFoe(m,p,q)),mates=m.teams?m.players.filter(q=>q!==p&&q.team===p.team):[],armed=foes.filter(q=>q.ammo>0).length;
 if(p.bleed&&p.hp===1&&legal(m,p,{t:'bandage'}))return{t:'bandage'};
 const w=[],add=(a,n)=>{if(n>0&&legal(m,p,a))w.push([a,n])},K=POWERS[p.char]&&POWERS[p.char].k;
 // bots know no more than a person would: on Nightmare they read his body language about two times in three
 const I=m.intent,nA=m.players.filter(q=>q.alive&&!q.boss).length,knows=m.boss&&(m.dif<2||I.k==='stun'||rnd()<.65),grp=m.boss?CLUE[I.k]:0;
 const dg=m.raid==='dragon',ik=dg&&I.k,sure=dg&&(DCLUE[ik]>2||knows);
 const risk=!m.boss?0:dg?(ik==='icicle'||ik==='dive'?m.dif===0?+I.to.includes(id):sure?I.to.length/nA:.45:ik==='beam'?sure?.62:.45:ik==='tail'?.05:ik==='armor'?.2:0):m.dif===0?+I.to.includes(id):knows?I.to.length/nA:[.45,.7,0,0][grp],aimed=risk>.4,open=m.boss&&(knows||sure)&&openB(m),thr=ik==='fly'?.03:1,low=ik==='tail'&&sure?.06:1;
 const bv=dg?open||ik==='armor'&&sure?4:ik==='fly'?2:aimed?1:2:open?4:knows&&I.k==='guard'?.05:knows&&I.k==='feast'?4:grp===2?1.5:aimed?1:2;
 const heat=m.boss?risk*(p.hp===1?4.2:3):armed/Math.max(1,foes.length)*(p.hp===1?1.5:1);
 for(const q of foes){let s=q.boss?bv:1+(p.grudge[q.id]||0)*.35+(3-q.hp)*.45+(q.ammo?.35:0)+(q.item?.6:0);if(!q.boss&&q.fort===0||q.frozen)s+=1;
  add({t:'throw',to:q.id},s*(raging(m,p)?5:2.4)*thr/foes.length);add({t:'giant',to:q.id},s*(q.hp<=2||q.boss?ik==='fly'?9:3.4:2)/foes.length);
  if(K==='sleigh')add({t:'power',to:q.id},s*(open?1.6:.8+heat)/foes.length);if(['rush','boulder','double','hammer','edge','frenzy','thunder','impale','blast','pounce'].includes(K))add({t:'power',to:q.id},(K==='thunder'&&!m.boss?AXE_W:K==='blast'?1+q.ammo*.35+(p.fd===1&&q.char===24?.8:0):1)*s*(open?K==='hammer'?.1:1.6:K==='double'?.8*thr:ik==='fly'?2:.8)/foes.length);
  if(K==='ride')add({t:'power',to:q.id},s*(open?1.6:.45+q.ammo*.3)/foes.length);
  if(K==='steal')add({t:'power',to:q.id},(q.boss?3:q.ammo)*(p.ammo<3?.45:.1)/foes.length)}
 if(K==='rage')add({t:'power'},1.6+(p.ammo>1?1:0));if(K==='antler')add({t:'power'},heat*1.2);
 if(K==='slide'||K==='decoy')add({t:'power'},heat*(p.hp<3?.9:.35));if(K==='patch')add({t:'power'},p.hp===1?2.6:.8);if(K==='eyes')add({t:'power'},.5+heat*1.4);if(K==='wrath')add({t:'power'},4);
 for(const q of mates){add({t:'dig',to:q.id},(aimed?.8:m.boss?3.4:2.4)*low);add({t:'pass',to:q.id},p.ammo>1&&q.ammo===0?.7:0)}
 add({t:'load'},(p.ammo===0?3.2:p.ammo<3?1.5:.3)*(aimed?.5:1)*low*(ik==='fly'?2:1));if(low<1&&!p.ammo)add({t:'block'},2);
 add({t:'block'},heat*2.1*(p.fort===RULES.fort||m.boss?1:.5));
 add({t:'mirror'},heat*2.2);add({t:'blizzard'},foes.length*.9+(foes.some(q=>q.hp===1)?2:0));
 add({t:'grab'},(1.7+(p.hp<3?.5:0))*(aimed?.3:1)*(m.boss?.7:1)*low);
 let r=rnd()*w.reduce((s,x)=>s+x[1],0);for(const[a,n]of w){r-=n;if(r<=0)return a}
 return w.length?w[0][0]:{t:'load'}}
// ---- Story mode. One player against waves of forest creatures. Every creature shows what it will do next, so each round is a small puzzle.
// Each kind has one trick. seq is the loop of moves it repeats:
// load: packs a snowball, throw: takes a life, fade: nothing can touch it, circle: too high for anything to hit, swoop: steals a snowball or pecks,
// nap: does nothing, wind: starts a giant snowball (brk damage in that round knocks it loose), giant: throws it, fork: a swing that takes a life, call: brings a crow, rest: worn out, takes double damage,
// build: puts its wall back up, shake: snow falls on you, roots: come up under a fort unless you hit him that round, gulp: swallows your snowballs, spit: throws them back
const FOES={
 twig:{c:14,n:'Twig',hp:1,seq:['load','throw'],d:'Packs a snowball, then throws it',tip:'Knock him over before he throws'},
 crow:{c:15,n:'Crow',hp:1,seq:['circle','swoop'],d:'Circles too high to hit, then dives and steals a snowball. If you have none, it pecks you for a life',tip:'Reload while it circles. Hit it or block when it dives'},
 ghost:{c:16,n:'Ghost',hp:2,seq:['load','fade','throw'],d:'Fades out every third round, and nothing can touch it',tip:'Hit it when it\'s solid'},
 pump:{c:17,n:'Pumpkin',hp:3,seq:['nap','wind','giant'],brk:1,d:'Winds up, then throws a giant snowball for 2 lives',tip:'Hit him while he winds up and he drops it'},
 straw:{c:18,n:'Strawjack',hp:7,seq:['fork','rest','call','wind','giant','rest'],mad:['fork','call','rest','fork','wind','giant','rest'],brk:2,big:true,d:'Swings his pitchfork, calls crows and throws giants',tip:'Save your giants for when he\'s worn out'},
 stump:{c:20,n:'Stump',hp:1,wall:1,seq:['load','throw','build'],d:'Hides behind a wall. The first hit only breaks it',tip:'Break the wall, then hit him before he builds it again'},
 // prowl: circles you, bite: 2 lives if you're reloading or going for the present, frost: freezes you unless you block it or hit her first
 // the Horseman: his burning pumpkin (p.pk) takes every hit until it breaks. Then he stumbles around headless, and that's when he can be hurt. Each new pumpkin makes him meaner
 // charge: rides you down for a life and takes all your snowballs, lob: a burning pumpkin for 2 lives. A fort stops it, but melts, grope: headless, light: puts on a new pumpkin
 hound:{c:27,n:'Hound',hp:1,seq:['prowl','prowl','bite'],d:'Prowls around you, then bites. It takes 2 lives if you\'re reloading or going for the present',tip:'Never reload while it bites'},
 wisp:{c:28,n:'Frost Wisp',hp:2,seq:['load','frost','throw'],d:'Breathes frost and freezes you, so you lose your next turn',tip:'Hit her while she breathes in, or block it'},
 rider:{c:19,n:'Headless Horseman',hp:6,pk:2,call:'hound',seqs:[['charge','rest0','lob','rest0'],['charge','lob','rest0','call'],['charge','lob','charge','rest0']],seq:['charge'],big:true,d:'His burning pumpkin takes every hit until you knock it off. Then he can be hurt, until he finds a new one',tip:'Knock the pumpkin off, then hit him with everything you have'},
 // the Fallen Kingdom. pray: heals another one, shield: only a giant gets through, draw: aims (a hit makes him miss), bolt: goes through a fort, stone: nothing hurts it, dive: breaks a fort,
 // mock: throws come back at you, chain: like roots, lash: a swing, bloom: heals herself unless you hit her, storm: like shake, decree: you kneel unless you hit him, impale: 2 lives, a fort stops it but breaks
 serv:{c:29,n:'Servant',hp:1,seq:['pray','load','throw'],d:'Kneels and prays. If nobody hits him, another enemy gets a life back',tip:'Knock him out before you fight the rest'},
 guard:{c:30,n:'Shieldbearer',hp:2,seq:['shield','load','throw'],d:'Hides behind his shield. Snowballs bounce off it',tip:'Wait until the shield is down, or use a giant'},
 bow:{c:31,n:'Crossbow',hp:1,seq:['load','draw','bolt'],brk:1,d:'Takes aim, then fires a bolt that goes right through a fort',tip:'Hit him while he aims and he misses'},
 garg:{c:32,n:'Gargoyle',hp:2,seq:['stone','dive'],d:'Turns to stone, and nothing can hurt it. Then it dives, takes a life and breaks your fort',tip:'Reload while it\'s stone. Hit it as it dives'},
 armor:{c:33,n:'Empty Armor',hp:2,seq:['load','throw'],d:'Falls to pieces when you beat it, then puts itself back together',tip:'Hit the pile before it gets up'},
 jest:{c:34,n:'Jester',hp:2,seq:['load','mock','two'],d:'Mocks you, and anything you throw at him comes right back. Then he throws two snowballs',tip:'Leave him alone while he mocks you'},
 gate:{c:35,n:'The Gatekeeper',hp:8,seq:['shield','lash','chain','rest'],mad:['lash','chain','shield','lash','rest'],big:true,d:'Hides behind his gate, swings his halberd and drags you in with a chain',tip:'A fort won\'t stop the chain. Hit him and he lets go'},
 thorn:{c:36,n:'The Thorn Queen',hp:6,seq:['lash','roots','bloom','call','rest'],mad:['roots','lash','bloom','lash','rest'],big:true,call:'serv',d:'Whips you with vines, sends up roots and heals when she blooms',tip:'Never let her bloom in peace'},
 king:{c:37,n:'The Corrupt King',hp:8,seq:['storm','decree','impale','rest','call'],mad:['decree','impale','storm','impale','rest'],big:true,call:'guard',d:'Calls red lightning, makes you kneel and lunges at you with his trident',tip:'Hit him during his decree and you won\'t have to kneel. Block when he lunges'},
 hollow:{c:21,n:'Old Hollow',hp:8,seq:['shake','roots','gulp','spit','rest'],mad:['roots','shake','gulp','spit','rest'],big:true,d:'Shakes down snow, sends up roots and swallows your snowballs',tip:'Block when he breathes in, and he chokes'}};
const LIVES3=RULES.lives;
const WORLDS=[{k:'woods',n:'The Hollow Woods',s:15,stages:[
 {n:'Lights out',w:[['twig'],['twig','twig']]},
 {n:'Black feathers',w:[['crow','twig'],['crow','twig']]},
 {n:'A cold spot',w:[['ghost'],['ghost','twig']]},
 {n:'The pumpkin patch',w:[['pump'],['crow','pump']]},
 {n:'Strawjack',w:[['twig'],['straw']],mini:'straw'},
 {n:'No way back',w:[['stump'],['stump','twig']]},
 {n:'Cold company',w:[['crow','stump'],['ghost','twig']]},
 {n:'Something rotten',w:[['twig','pump'],['stump','crow']]},
 {n:'Eyes everywhere',w:[['crow','crow'],['twig','stump'],['ghost','pump']]},
 {n:'Old Hollow',w:[['twig'],['hollow']],mini:'hollow'},
 {n:'The heart of the woods',w:[['hound','twig'],['hound','ghost']]},
 {n:'Cold breath',w:[['wisp','twig'],['wisp','crow']]},
 {n:'The pack',w:[['hound','crow'],['hound','hound'],['stump','wisp']]},
 {n:'Hoofprints',w:[['ghost','hound'],['wisp','twig'],['pump','hound']]},
 {n:'The Headless Horseman',w:[['hound'],['rider']],mini:'rider',boss:1}],
 road:{n:'The Hollow Road',pool:{twig:1,crow:2,stump:2,ghost:2.5,hound:2,wisp:2.5,pump:3},budget:[2.5,4.5,5.5]}},
 {k:'kingdom',n:'The Fallen Kingdom',s:15,need:15,stages:[
 {n:'The broken gate',w:[['serv','serv'],['guard','serv']]},
 {n:'Shields up',w:[['guard','serv'],['guard','guard']]},
 {n:'Arrow slits',w:[['bow','serv'],['bow','guard']]},
 {n:'Hold the line',w:[['serv','guard'],['bow','guard'],['serv','bow']]},
 {n:'The Gatekeeper',w:[['bow'],['gate']],mini:'gate'},
 {n:'Stone faces',w:[['garg','serv'],['garg','bow']]},
 {n:'Nobody home',w:[['armor','serv'],['armor','bow']]},
 {n:'The last laugh',w:[['jest'],['jest','guard']]},
 {n:'The great hall',w:[['garg','serv'],['armor','guard'],['jest']]},
 {n:'The Thorn Queen',w:[['serv'],['thorn']],mini:'thorn'},
 {n:'Up the stairs',w:[['garg','bow'],['armor','guard']]},
 {n:'Fools and knights',w:[['jest','serv'],['armor','bow']]},
 {n:'The royal guard',w:[['guard','bow'],['garg','jest'],['armor']]},
 {n:'Kneel',w:[['serv','armor'],['garg','bow'],['jest','guard']]},
 {n:'The Corrupt King',w:[['guard'],['king']],mini:'king',boss:1}]}];
// the road is different every time: three waves, picked at random but never too much at once
function roadWaves(R,rnd=Math.random){const K=Object.keys(R.pool);return R.budget.map(b=>{const w=[];let left=b;while(w.length<3){const o=K.filter(k=>R.pool[k]<=left&&w.filter(x=>x===k).length<2);if(!o.length)break;const k=o[Math.floor(rnd()*o.length)];w.push(k);left-=R.pool[k];if(left<1||w.length===2&&left<2)break}return w})}
const stageOf=(w,s)=>s==='road'?WORLDS[w].road:WORLDS[w].stages[s];
function addFoe(m,k,i=0){const f=FOES[k],p={...newPlayer('f'+(++m.fid),f.n,f.c,true,1),foe:k,hp:f.hp,max:f.hp,ammo:0,fort:0,pow:0,c:f.big?0:i%2,...(f.pk?{pk:f.pk,tier:0}:{}),act:null,loot:0,...(f.wall?{wall:1}:{})};if(f.brk&&!f.big)p.c=0;m.players.push(p);return p}
function newStory(p,world,stage,rnd=Math.random){const S0=stageOf(world,stage),S=stage==='road'?{...S0,w:roadWaves(S0,rnd)}:S0,m={...newMatch([p],true),story:{w:world,s:stage},wave:0,waves:S.w,fid:0,clear:false,giftWait:2};m.players[0].team=0;S.w[0].forEach((k,i)=>addFoe(m,k,i));return m}
// what you choose between waves
const BOONS={heal:{n:'Warm up',d:'Get a life back'},balls:{n:'Stock up',d:'3 more snowballs'},power:{n:'Recharge',d:'Use your power again'}};
const boonOk=(m,k)=>{const p=m.players.find(p=>!p.foe);return k==='heal'?p.hp<LIVES3:k==='balls'?p.ammo<RULES.maxAmmo:!p.pow};
function nextWave(m,boon){const p=m.players.find(p=>!p.foe);if(boon&&boonOk(m,boon)){if(boon==='heal')p.hp++;if(boon==='balls')p.ammo=Math.min(RULES.maxAmmo,p.ammo+3);if(boon==='power'){p.pow=uses(p.char);p.rest=p.cool=0}}
 p.frozen=false;p.bleed='';if(p.axe){p.axe='';if(!p.pow)p.rest=m.round+AXE_REST+1}p.fort=RULES.fort;m.clear=false;m.wave++;m.players=[p];m.waves[m.wave].forEach((k,i)=>addFoe(m,k,i))}
// some moves share a name with something else, so their events are called something different
const EVN={charge:'ride',storm:'doom'};
const AT=['throw','giant','swoop','fork','shake','roots','gulp','bite','frost','charge','bolt','dive','chain','lash','storm','impale','decree'];
function planS(m,ev,rnd){const me=m.players.find(p=>!p.foe).id;
 for(const p of m.players.slice()){if(!p.foe||!p.alive)continue;const f=FOES[p.foe];
  if(f.mad&&!p.mad&&p.hp<=p.max/2){p.mad=true;p.c=0;ev.push({e:'angry',id:p.id})}
  if(p.pile){if(p.pile===1){p.pile=2;p.act={t:'pile'};continue}p.pile=0;p.risen=1;p.hp=Math.max(1,f.hp);p.c=0;ev.push({e:'rise',id:p.id})}
  // headless for two rounds, then a third while he lights a new one
  if(p.bare){if(p.frozen)p.act={t:'frozen'};else if(p.bare>1){p.bare--;p.act={t:'grope'}}else{p.bare=0;p.tier=Math.min(2,p.tier+1);p.c=0;p.act={t:'light'}}continue}
  if(p.frozen){if(p.act&&p.act.t==='wind')p.c=p.foe==='pump'?0:p.c+1;p.act={t:'frozen'};continue}
  const q=f.seqs?f.seqs[p.tier]:p.mad?f.mad:f.seq;let t=q[p.c%q.length];p.c++;
  // he only calls when the sky is empty enough. Otherwise he goes straight on to the next move
  if(t==='call'&&m.players.filter(x=>x.foe===(f.call||'crow')&&x.alive).length>=(p.mad&&!f.call?2:1)){t=q[p.c%q.length];p.c++}
  // a wall that still stands doesn't need building, and with nothing in his belly Old Hollow just chokes
  if(t==='build'&&p.wall){t=q[p.c%q.length];p.c++}
  if(t==='spit'){const n=p.belly||0;p.belly=0;p.act=n?{t:'giant',to:me,spit:n}:{t:'rest',choke:1};continue}
  if(t==='rest0'){p.act={t:'rest',calm:1};continue}
  if(t==='lob'){p.act={t:'giant',to:me,lob:1};continue}
  p.act=t==='two'?{t:'throw',to:me,two:1}:AT.includes(t)?{t,to:me}:{t}}}
// swings and dives come after every snowball has landed, so a creature you just knocked out doesn't get its hit in
function foeMoves(m,A,ev,{live,dmg,gone,hurt,st,by,chill,struck,kneel}){
 for(const p of live){const a=A[p.id];if(!p.foe||!AT.slice(2).includes(a.t)||gone.has(p.id)||dmg[p.id]>=p.hp)continue;const q=by(a.to),s=st(q),e={e:EVN[a.t]||a.t,by:p.id,to:q.id,res:'hit',n:0};
  // roots don't care about a fort, but any hit makes him pull them back
  if(a.t==='decree'){if(s==='dodge')e.res='dodge';else if(dmg[p.id])e.res='let';else kneel.push([q,p.id]);ev.push(e);continue}
  if(a.t==='bolt'){if(s==='dodge')e.res='dodge';else if(s==='mirror'){q.blocks++;e.res='mirror';e.n=hurt(p,1,q)}else e.n=hurt(q,1,p);ev.push(e);continue}
  if(a.t==='dive'||a.t==='impale'){if(s==='dodge')e.res='dodge';else if(s==='mirror'){q.blocks++;e.res='mirror'}else if(s==='block'){q.blocks++;q.fort=0;e.res='broke'}else e.n=hurt(q,a.t==='impale'?2:1,p);ev.push(e);continue}
  if(a.t==='roots'||a.t==='chain'){if(s==='dodge')e.res='dodge';else if(dmg[p.id])e.res='let';else e.n=hurt(q,1,p);ev.push(e);continue}
  if(a.t==='bite'){if(s==='dodge')e.res='dodge';else if(s==='mirror'||s==='block'){q.blocks++;e.res='block'}else{e.deep=['load','grab','idle','dig'].includes(s)?1:0;e.n=hurt(q,e.deep?2:1,p)}ev.push(e);continue}
  if(a.t==='frost'){if(s==='dodge')e.res='dodge';else if(dmg[p.id])e.res='let';else if(s==='mirror'||s==='block'){q.blocks++;e.res='block'}else{chill.push(q);e.res='froze'}ev.push(e);continue}
  if(a.t==='charge'){if(struck.has(p.id)&&!p.pk){e.res='off';ev.push(e);continue}if(s==='dodge')e.res='dodge';else if(s==='mirror'||s==='block'){q.blocks++;e.res='block'}else{e.took=q.ammo;q.ammo=0;e.n=hurt(q,1,p)}ev.push(e);continue}
  if(a.t==='gulp'){if(s==='dodge')e.res='dodge';else if(s==='mirror'||s==='block'){q.blocks++;e.res='block'}else{e.took=Math.min(3,q.ammo);q.ammo-=e.took;p.belly=e.took;e.res=e.took?'steal':'empty'}ev.push(e);continue}
  if(s==='dodge')e.res='dodge';else if(s==='mirror'){q.blocks++;e.res='mirror';if(a.t==='fork'||a.t==='lash')e.n=hurt(p,1,q)}else if(s==='block'){q.blocks++;e.res='block'}
  else if(a.t==='swoop'&&q.ammo>0){q.ammo--;p.loot++;e.res='steal'}else e.n=hurt(q,1,p);
  ev.push(e)}}
function foeAfter(m,A,ev,{live,dmg,by}){const h=m.players.find(p=>!p.foe);
 for(const p of live){if(!p.foe)continue;const f=FOES[p.foe],a=A[p.id];
  if(p.alive&&(a.t==='pray'||a.t==='bloom')&&!dmg[p.id]){const q=a.t==='bloom'?p:live.filter(x=>x.foe&&x!==p&&x.alive&&!x.pile&&x.hp<x.max).sort((a,b)=>(b.max-b.hp)-(a.max-a.hp))[0],n=q?Math.min(a.t==='bloom'?2:1,q.max-q.hp):0;if(n){q.hp+=n;ev.push({e:'mend',id:q.id,by:p.id,n})}}
  if(p.alive&&(a.t==='wind'||a.t==='draw')&&dmg[p.id]>=f.brk){p.c=f.big?p.c+1:0;ev.push({e:'fizz',id:p.id})}
  if(p.alive&&p.bare===3&&h.alive){const n=Math.min(2,RULES.maxAmmo-h.ammo);if(n){h.ammo+=n;ev.push({e:'loot',id:h.id,from:p.id,n})}}
  if(p.alive&&a.t==='light'){p.pk=f.pk;ev.push({e:'relight',id:p.id,tier:p.tier})}
  if(p.alive&&a.t==='build'){p.wall=1;ev.push({e:'wall',id:p.id})}
  if(p.alive&&a.t==='call'){m.players=m.players.filter(x=>!x.foe||x.alive);const c=addFoe(m,f.call||'crow',0);ev.push({e:'spawn',by:p.id,id:c.id,p:{...c}})}
  if(!p.alive&&p.loot&&h.alive){const n=Math.min(p.loot,RULES.maxAmmo-h.ammo);p.loot=0;if(n){h.ammo+=n;ev.push({e:'loot',id:h.id,from:p.id,n})}}}}
// a stand-in player for balance tests. skill is how often they think instead of guessing
function storyMove(m,skill=.85,rnd=Math.random){const p=m.players.find(p=>!p.foe),F=m.players.filter(q=>q.foe&&q.alive),L=a=>legal(m,p,a)?a:null,K=POWERS[p.char].k,at=t=>F.filter(q=>q.act&&q.act.t===t),open=F.filter(q=>!q.act||q.act.t!=='fade'&&q.act.t!=='circle').sort((a,b)=>a.hp+(a.wall?1:0)-b.hp-(b.wall?1:0)),big=open[open.length-1];
 if(rnd()>skill){const o=[{t:'load'},{t:'block'},...F.map(q=>({t:'throw',to:q.id})),{t:'grab'},...F.map(q=>({t:'power',to:q.id}))].filter(L);return o[Math.floor(rnd()*o.length)]||{t:'load'}}
 const fr=at('frost')[0],bt=at('bite').length,hd=F.find(q=>FOES[q.foe].pk&&!q.pk),rt=at('roots')[0],gu=at('gulp')[0],tough=q=>q.hp+(q.wall?1:0),inc=at('bite').length+at('charge').length+at('throw').length+at('fork').length+at('shake').length+2*at('giant').length+(p.ammo?0:at('swoop').length),steal=at('swoop')[0],w=at('wind')[0],r=at('rest')[0],bl=L({t:'mirror'})||L({t:'block'});
 const T=(q,k='throw')=>q&&L({t:k,to:q.id}),pw=POWERS[p.char].aim?T(big,'power'):L({t:'power'}),def=['slide','decoy','sleigh','eyes','antler'].includes(K),bz=L({t:'blizzard'});
 if(K==='patch'&&p.hp<=2&&pw)return pw;if(p.hp<=inc&&(def&&pw||bl))return def&&pw||bl;
 if(hd&&!(inc>=p.hp&&bl))return T(hd,'giant')||!def&&K!=='patch'&&K!=='wrath'&&T(hd,'power')||T(hd)||(bt&&bl)||{t:'load'};
 if(fr&&(F.length>1||p.hp<3))return T(fr)||bl||{t:'load'};if(bt){const b=at('bite')[0];return T(b)||bl||(pw&&!def?pw:null)||def&&pw||L({t:'grab'})||{t:'load'}}
 const pu=F.find(q=>q.pk>0);if(pu&&!def&&open.length===1&&!inc)return p.ammo>=4?T(pu):L({t:'grab'})||L({t:'load'})||T(pu);if(pu&&def&&open.length===1&&!inc)return p.ammo>=4?T(pu):L({t:'grab'})||{t:'load'};if(pu&&inc&&open.length===1)return bl||def&&pw||{t:'load'};
 if(rt)return T(rt,'giant')||T(rt)||!def&&K!=='patch'&&K!=='wrath'&&T(rt,'power')||def&&pw||{t:'load'};if(gu)return bl||def&&pw||p.ammo>2&&T(gu,'giant')||T(gu)||L({t:'grab'})||{t:'load'};
 if(r)return T(r,'giant')||!def&&K!=='patch'&&K!=='wrath'&&T(r,'power')||T(r)||{t:'load'};
 if(w&&(FOES[w.foe].brk<2?T(w):T(w,'giant')))return FOES[w.foe].brk<2?T(w):T(w,'giant');
 if(inc>=2&&(def&&pw||bl))return def&&pw||bl;if(bz&&open.length)return bz;
 if(!def&&K!=='patch'&&pw&&(K==='wrath'?open.length>1:big&&(tough(big)>1||open.length>1)))return pw;
 if(steal&&T(steal))return T(steal);if(inc&&p.ammo<1&&bl)return bl;if(inc&&bl&&!(open[0]&&tough(open[0])===1&&p.hp>1&&p.ammo)&&rnd()<.6)return bl;
 return big&&tough(big)>1&&!(FOES[big.foe].big&&p.ammo<5)&&T(big,'giant')||(inc?null:L({t:'grab'}))||(big&&FOES[big.foe].big&&open.length===1&&p.ammo<3?L({t:'load'}):null)||T(open[0])||L({t:'load'})||bl||{t:'load'}}
if(typeof module!=='undefined')module.exports={roadWaves,stageOf,uses,USES,raging,RAGE_N,hasHead,crew,FOES,WORLDS,BOONS,boonOk,newStory,nextWave,storyMove,fierce,price,BOTC,COAL,scout,PARTY,RQ,raidMove,peekMove,usesEyes,CLUE,DCLUE,BHP,DHP,RAID,RULES,ITEMS,POWERS,PASSIVE,DUEL,RAIDK,duel,FREE,ORDER,TEAMS,newMatch,startRound,resolve,botMove,legal};
