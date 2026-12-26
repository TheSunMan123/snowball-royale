// Room-code networking over PeerJS (peer to peer). The host's phone runs the match.
const Net=(()=>{
const PRE='sbroyale-26x-',AB='BCDFGHJKLMNPQRSTVWXZ';let peer,conns=new Map(),up=null,on=()=>{},beat,role=null,code='',tries=0,closed=true;
const inside=()=>{try{return !!window.claude||/claude/i.test(location.hostname)}catch(e){return true}};
const opts=()=>window.SB_PEER||{};
const mk=()=>Array.from({length:4},()=>AB[Math.floor(Math.random()*AB.length)]).join('');
const send=(c,d)=>{try{c&&c.open&&c.send(d)}catch(e){}};
function host(cb,k){close();closed=false;role='host';on=cb;code=k||mk();let was=false;const p=peer=new Peer(PRE+code,opts());
 p.on('open',()=>{if(p===peer){was=true;on('open',code)}});
 p.on('connection',c=>{c.on('data',d=>{if(p!==peer||!d||typeof d!=='object')return;c.seen=Date.now();if(d.t!=='pong')on('msg',d,c)});c.on('open',()=>{c.seen=Date.now();conns.set(c.peer,c)});c.on('close',()=>gone(c))});
 p.on('disconnected',()=>{if(p===peer&&!closed)setTimeout(()=>{try{p===peer&&!p.destroyed&&p.reconnect()}catch(e){}},1500)});
 p.on('error',e=>{if(p!==peer)return;if(e.type==='unavailable-id'){if(was)setTimeout(()=>{try{p===peer&&!p.open&&p.reconnect()}catch(e){}},2500);else host(cb,code)}else if(e.type!=='peer-unavailable'&&!p.open&&!conns.size)on('fail','Could not reach the room service. Check your connection, or try phone data instead of Wi-Fi.')});
 beat=setInterval(()=>conns.forEach(c=>{if(Date.now()-c.seen>14000)gone(c);else send(c,{t:'ping'})}),3000)}
function gone(c){if(conns.delete(c.peer)){try{c.close()}catch(e){}on('left',null,c)}}
function join(k,hello,cb){close();closed=false;role='join';on=cb;code=k;tries=0;dial(hello)}
function dial(hello){if(closed)return;try{peer&&peer.destroy()}catch(e){}const p=peer=new Peer(opts());let ok=false,dead=false,seen=Date.now();
 const again=m=>{if(dead||p!==peer||closed)return;dead=true;clearInterval(beat);up=null;if(on('up?')&&tries++<4){on('retry');setTimeout(()=>dial(hello),1800)}else{on('fail',m);close()}};
 const to=setTimeout(()=>{if(!ok)again('Could not connect to that room. If you are on school or work Wi-Fi, try phone data.')},tries?7000:14000);
 p.on('open',()=>{const c=up=p.connect(PRE+code,{reliable:true});c.on('open',()=>{ok=true;tries=0;seen=Date.now();clearTimeout(to);send(c,hello);beat=setInterval(()=>{if(Date.now()-seen>14000)again('Lost the connection to the host.')},3000)});
  c.on('data',d=>{seen=Date.now();if(d&&d.t==='ping')send(c,{t:'pong'});else if(d&&typeof d==='object')on('msg',d)});c.on('close',()=>again('The host left the room.'))});
 p.on('error',e=>{clearTimeout(to);again(e.type==='peer-unavailable'?`No room found with the code ${code}.`:'Could not connect to that room. If you are on school or work Wi-Fi, try phone data.')})}
function close(){closed=true;clearInterval(beat);const p=peer,bye=role==='host'&&conns.size;if(bye)conns.forEach(c=>send(c,{t:'no',m:'The host closed the room.'}));conns.clear();up=null;peer=null;role=null;const end=()=>{try{p&&p.destroy()}catch(e){}};bye?setTimeout(end,400):end()}
const P2P={host,join,close,all:d=>conns.forEach(c=>send(c,d)),drop:c=>gone(c),up:d=>send(up,d)};
const safe=o=>typeof o==='string'?o.replace(/[<>"`&]/g,'').replace(/'/g,'\u2019'):Array.isArray(o)?o.map(safe):o&&typeof o==='object'?Object.fromEntries(Object.entries(o).map(([k,v])=>[safe(k),safe(v)])):o;
// ---- relay: rooms over public message servers (MQTT over secure WebSocket). Works across any mix of Wi-Fi and phone data,
// because phones never have to reach each other directly. Everyone uses every server at once, so one being down doesn't matter.
const SERVERS=()=>window.SB_RELAY||['wss://broker.emqx.io:8084/mqtt','wss://broker.hivemq.com:8884/mqtt','wss://test.mosquitto.org:8081/mqtt','wss://mqtt.eclipseprojects.io:443/mqtt'];
const te=new TextEncoder(),td=new TextDecoder();
function wire(url,topic,onmsg,onup){let ws,ok=false,dead=false,buf=new Uint8Array(0),beat,try1,last=0,n=0;
 const str=s=>{const b=te.encode(s);return[b.length>>8,b.length&255,...b]},pkt=(t,b)=>{const l=[];let x=b.length;do{let d=x%128;x=x>>7;if(x)d|=128;l.push(d)}while(x);const o=new Uint8Array(1+l.length+b.length);o[0]=t;o.set(l,1);o.set(b,1+l.length);return o},tx=p=>{try{ws.readyState===1&&ws.send(p)}catch(e){}};
 const again=()=>{clearInterval(beat);clearTimeout(try1);const was=ok;ok=false;if(was)onup(false);if(!dead)try1=setTimeout(dial,Math.min(8000,700*2**Math.min(4,n++)))};
 function dial(){if(dead)return;clearTimeout(try1);buf=new Uint8Array(0);let w;try{w=ws=new WebSocket(url,'mqtt')}catch(e){return again()}w.binaryType='arraybuffer';const lim=setTimeout(()=>{if(w===ws&&!ok){w.onclose=null;try{w.close()}catch(e){}again()}},9000);
  w.onopen=()=>tx(pkt(16,[...str('MQTT'),4,2,0,40,...str('sb'+Math.random().toString(36).slice(2,14))]));
  w.onclose=()=>{clearTimeout(lim);if(w===ws)again()};
  w.onmessage=e=>{if(w!==ws)return;last=Date.now();const a=new Uint8Array(e.data),j=new Uint8Array(buf.length+a.length);j.set(buf);j.set(a,buf.length);buf=j;
   for(;;){let l=0,m=1,k=1,d;do{if(k>=buf.length)return;d=buf[k++];l+=(d&127)*m;m*=128}while(d&128);if(buf.length<k+l)return;const t=buf[0]>>4,b=buf.slice(k,k+l);buf=buf.slice(k+l);
    if(t===2)tx(pkt(130,[0,1,...str(topic),0]));if(t===9){clearTimeout(lim);ok=true;n=0;beat=setInterval(()=>{tx(new Uint8Array([192,0]));if(Date.now()-last>32000)w.close()},12000);onup(true)}
    if(t===3){const q=b[0]*256+b[1];try{onmsg(JSON.parse(td.decode(b.slice(2+q))))}catch(x){}}}}}
 dial();
 return{get ok(){return ok},send(o){if(ok){const b=te.encode(JSON.stringify(o));const h=str(topic),p=new Uint8Array(h.length+b.length);p.set(h);p.set(b,h.length);tx(pkt(48,p))}},poke(){if(!dead&&(!ok||Date.now()-last>15000)){const w=ws;ws=null;n=0;if(w){w.onclose=null;try{w.close()}catch(e){}}clearInterval(beat);ok=false;dial()}},end(){dead=true;clearInterval(beat);clearTimeout(try1);const w=ws;if(w){w.onclose=null;try{tx(new Uint8Array([224,0]));w.close()}catch(e){}}}}}
function relay(name){const me=Math.random().toString(36).slice(2,12),topic='sbroyale26/v3/'+name,L=[],H=[],peers=new Map([[me,{peer:me,sameTab:true,presence:{}}]]),had=new Set(),old=[];let sn=0,live=true;
 const fire=c=>{const p=[...peers.values()];H.forEach(h=>h({peers:p,left:[],...c}))};
 const got=m=>{if(!live||!m||m.f===me||typeof m.f!=='string'||typeof m.i!=='string'||had.has(m.i))return;had.add(m.i);old.push(m.i);if(old.length>3000)had.delete(old.shift());
  if(m.k==='p'&&m.d&&typeof m.d==='object'){const x=peers.get(m.f);if(x&&x.t>m.t)return;const same=x&&JSON.stringify(x.presence)===JSON.stringify(m.d);peers.set(m.f,{peer:m.f,sameTab:false,presence:m.d,t:m.t,seen:Date.now()});if(!x)say();if(!same)fire({})}
  else if(m.k==='l'){const p=peers.get(m.f);if(p){peers.delete(m.f);fire({left:[p]})}}
  else if(m.k==='e'){const p=peers.get(m.f);if(p)p.seen=Date.now();L.forEach(h=>h({peer:m.f,data:m.d}))}};
 const put=o=>{const m={...o,f:me,i:me+(++sn),t:sn};W.forEach(w=>w.send(m))},say=()=>put({k:'p',d:peers.get(me).presence});
 const W=SERVERS().map(u=>wire(u,topic,got,up=>{if(up)say()}));
 let was=Date.now();const tick=setInterval(()=>{const n=Date.now(),slept=n-was>6000;was=n;if(slept){peers.forEach(p=>p.seen=n);W.forEach(w=>w.poke())}say();for(const p of[...peers.values()])if(!p.sameTab&&n-p.seen>20000){peers.delete(p.peer);fire({left:[p]})}},2500);
 const wake=()=>{if(!document.hidden){peers.forEach(p=>p.seen=Date.now());W.forEach(w=>w.poke());say()}};document.addEventListener('visibilitychange',wake);
 return{name,connected:()=>W.some(w=>w.ok),async emit(t,d){put({k:'e',d})},on(t,h){L.push(h);return()=>L.splice(L.indexOf(h),1)},async presence(p){peers.get(me).presence={...peers.get(me).presence,...p};say()},peers:()=>[...peers.values()],onPeers(h){H.push(h);setTimeout(()=>fire({}));return()=>H.splice(H.indexOf(h),1)},
  async leave(){put({k:'l'});live=false;clearInterval(tick);document.removeEventListener('visibilitychange',wake);setTimeout(()=>W.forEach(w=>w.end()),400)}}}
// ---- the same calls over Claude's own room channel, for when the game is opened inside Claude.
// The host broadcasts in small numbered pieces. Players answer through their presence, which survives dropped messages.
const Rm=(()=>{let R=null,g=null,cs=new Map(),cb=()=>{},seq=0,tick,offs=[],outN=0,outQ=[],code='',shut=true,isHost=false;
const ready=inside()?(async()=>{try{R=await Promise.race([window.claude.use('room'),new Promise(r=>setTimeout(()=>r(null),20000))]);if(!R)return false;for(let i=0;i<40&&!R.connected();i++)await new Promise(r=>setTimeout(r,250));if(!R.connected())R=null;return !!R}catch(e){R=null;return false}})():Promise.resolve(false);
const emit=(to,d)=>{if(!g)return;const s=JSON.stringify(d),n=Math.ceil(s.length/900),q=d.t==='ping'||d.t==='emote'?0:++seq,id=Math.random().toString(36).slice(2,9);if(q&&to)seq--;for(let i=0;i<n;i++)g.emit('sb',{to,id,i,n,q:to?0:q,s:s.slice(i*900,i*900+900)}).catch(()=>{})};
const conn=p=>({peer:p,open:true,send:d=>emit(p,d),close(){}});
async function open(name){if(!inside()){const x=relay(name.toLowerCase());for(let i=0;i<48&&!x.connected();i++){if(shut)return x;await new Promise(r=>setTimeout(r,250))}if(x.connected())return x;x.leave();throw new Error('offline')}
 for(let k=0;k<3;k++){try{return await R.join('sb-'+name.toLowerCase())}catch(e){if(e.code==='not_permitted'||e.code==='invalid_argument')throw e;await new Promise(r=>setTimeout(r,900))}}throw new Error('busy')}
async function host(f,k){close();shut=false;isHost=true;cb=f;code=k||mk();seq=0;try{const x=await open(code);if(shut)return x.leave();g=x}catch(e){f('fail','Could not open a room. Try again in a moment.');return}
 g.presence({host:1}).catch(()=>{});const got=new Map();
 offs.push(g.onPeers(ch=>{for(const p of ch.peers){if(p.sameTab||!p.presence||!Array.isArray(p.presence.q))continue;let c=cs.get(p.peer);if(!c){c=conn(p.peer);cs.set(p.peer,c)}
  for(const m of p.presence.q){if(!m||typeof m.n!=='number'||m.n<=(got.get(p.peer)||0))continue;got.set(p.peer,m.n);if(m.d&&typeof m.d==='object')cb('msg',safe(m.d),c)}}
  for(const p of ch.left){const c=cs.get(p.peer);if(c){cs.delete(p.peer);got.delete(p.peer);cb('left',null,c)}}}));
 tick=setInterval(()=>emit(null,{t:'ping',s:seq}),2000);f('open',code)}
async function join(k,hello,f){close();shut=false;isHost=false;cb=f;code=k;outN=0;outQ=[];let seen=0,last=-1,lag=0,here=false;const say=d=>{outQ.push({n:++outN,d});outQ=outQ.slice(-5);g&&g.presence({q:outQ}).catch(()=>{})};up2=say;
 try{const x=await open(k);if(shut)return x.leave();g=x}catch(e){f('fail','Could not join that room. Try again in a moment.');return}
 const parts={};const t0=Date.now();let away=false;const wake=()=>{if(!document.hidden&&inn){seen=Date.now();say(hello)}};document.addEventListener('visibilitychange',wake);offs.push(()=>document.removeEventListener('visibilitychange',wake));
 offs.push(g.on('sb',m=>{const d=m.data;if(!d||typeof d.s!=='string'||d.to&&!g.peers().some(p=>p.sameTab&&p.peer===d.to))return;if(!hostPeer())return;if(m.peer!==hostPeer())return;seen=Date.now();
  const b=parts[d.id]=parts[d.id]||[];b[d.i]=d.s;if(b.filter(x=>x!==undefined).length<d.n)return;delete parts[d.id];let o;try{o=safe(JSON.parse(b.join('')))}catch(e){return}if(!o||typeof o!=='object')return;
  if(o.t==='ping'){if(last>=0&&o.s>last){if(++lag>1){lag=0;last=o.s;say(hello)}}else lag=0;if(last<0)last=o.s;return}
  if(d.q){if(last>=0&&d.q>last+1){last=d.q;say(hello);return}last=d.q}if(o.t==='you'||o.t==='no')inn=true;cb('msg',o)}));
 let hp=null,inn=false,hs=0;const hostPeer=()=>{const h=g.peers().find(p=>p.presence&&p.presence.host&&(!hp||p.peer===hp));if(h&&!hp)hp=h.peer;return hp};
 say(hello);tick=setInterval(()=>{const h=hostPeer(),alive=h&&g.peers().some(p=>p.peer===h);if(alive){here=true;if(!seen)seen=Date.now();if(!inn&&++hs%3===0)say(hello)}if(alive&&inn&&Date.now()-seen>9000&&!away){away=true;f('retry')}else if(Date.now()-seen<4000)away=false;if(!here&&Date.now()-t0>9000){f('fail',`No room found with the code ${k}.`);close()}else if(here&&(!alive&&Date.now()-seen>50000||Date.now()-seen>60000)){f('fail','The host left the room.');close()}},700)}
let up2=()=>{};
function close(){if(!shut&&isHost&&g)emit(null,{t:'no',m:'The host closed the room.'});shut=true;clearInterval(tick);offs.forEach(o=>o());offs=[];cs.clear();up2=()=>{};const x=g;g=null;if(x)setTimeout(()=>x.leave().catch(()=>{}),500)}
return{ready,ok:()=>!!R,host,join,close,send:(c,d)=>c&&c.send(d),all:d=>emit(null,d),up:d=>up2(d),drop:c=>cs.delete(c.peer),get code(){return code}}})();
// ---- outside Claude the host listens on the relay and on the direct connection at once; players try the relay, then direct
const D={host(f){const k=mk();let up=0,bad=0,msg;const w=(ev,d,c)=>{if(ev==='open'){if(!up++)f('open',k)}else if(ev==='fail'){msg=msg||d;if(++bad===2&&!up)f('fail',msg)}else f(ev,d,c)};D.code=k;Rm.host(w,k);P2P.host(w,k)},
 join(k,h,f){D.code=k;let sit=false,off=false;D.stop=()=>off=true;Rm.join(k,h,(ev,d)=>{if(ev==='msg')sit=true;if(ev==='fail'&&!sit&&!off){D.p2p=true;return P2P.join(k,h,(e2,d2)=>f(e2,e2==='fail'&&/^No room/.test(d)?d+' Check the code, and that the host still has the game open.':d2))}return f(ev,d)});D.p2p=false},
 close(){D.stop&&D.stop();Rm.close();P2P.close()},all(d){Rm.all(d);P2P.all(d)},up(d){(D.p2p?P2P:Rm).up(d)},drop(c){Rm.drop(c);P2P.drop(c)},code:'',p2p:false};
const N=()=>inside()?Rm:D;
return{inside,ready:()=>Rm.ok(),wait:()=>Rm.ready,host:f=>N().host(f),join:(...a)=>N().join(...a),close:()=>N().close(),send:(c,d)=>{try{c&&c.open&&c.send(d)}catch(e){}},all:d=>N().all(d),up:d=>N().up(d),drop:c=>N().drop(c),get code(){return N().code}}
})();
