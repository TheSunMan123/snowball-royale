// Music, effects and the recorded announcer
const Snd=(()=>{
const D=JSON.parse(document.getElementById('snd').textContent),opt={vol:80,music:true,voice:true,sfx:true};let A,mg,sg,cur,want='menu',bufs={},vsrc,free=0,held=null;const au=new Audio(),urls={};
const bytes=k=>Uint8Array.from(atob(D[k]),c=>c.charCodeAt(0));
const dec=k=>bufs[k]||(bufs[k]=new Promise((y,n)=>A.decodeAudioData(bytes(k).buffer,y,n)));
function unlock(){try{if(navigator.audioSession)navigator.audioSession.type='playback'}catch(e){}
 try{if(!A){A=new(window.AudioContext||window.webkitAudioContext)();const c=A.createDynamicsCompressor();c.connect(A.destination);mg=A.createGain();sg=A.createGain();mg.connect(c);sg.connect(c);mg.gain.value=0;music(want);let i=0;const warm=()=>{const k=Object.keys(D).filter(k=>k[0]==='v')[i++];if(k)dec(k).then(warm,warm)};warm()}if(A.state!=='running')A.resume().catch(()=>{});if(hush.paused){const p=hush.play();p&&p.catch(()=>{})}}catch(e){}}
for(const e of['pointerdown','keydown','touchend','click'])addEventListener(e,unlock,{passive:true});
document.addEventListener('visibilitychange',()=>{if(!A)return;if(document.hidden){A.suspend();au.pause();hush.pause();free=0}else{A.resume().catch(()=>{});const p=hush.play();p&&p.catch(()=>{})}});
// plain stepped fades: scheduled ones behave differently between phones
const fades=new Map(),fade=(n,v,ms,end)=>{clearInterval(fades.get(n));const a=n.gain.value,t0=performance.now(),id=setInterval(()=>{const t=Math.min(1,(performance.now()-t0)/ms);n.gain.value=a+(v-a)*t;if(t>=1){clearInterval(id);fades.delete(n);end&&end()}},25);fades.set(n,id)};
const lvl=()=>opt.music?opt.vol/100*(want==='menu'?1.05:.95):0,duck=(v,t=.15)=>{if(mg)fade(mg,v,t*1000+60)};
// a silent loop in an <audio> tag makes iPhones treat the game as media, so music plays even in silent mode
const hush=new Audio();{const n=4000,b=new Uint8Array(44+n),d=new DataView(b.buffer),w=(o,s)=>[...s].forEach((c,i)=>b[o+i]=c.charCodeAt(0));w(0,'RIFF');d.setUint32(4,36+n,true);w(8,'WAVEfmt ');d.setUint32(16,16,true);d.setUint16(20,1,true);d.setUint16(22,1,true);d.setUint32(24,8000,true);d.setUint32(28,8000,true);d.setUint16(32,1,true);d.setUint16(34,8,true);w(36,'data');d.setUint32(40,n,true);b.fill(128,44);hush.src=URL.createObjectURL(new Blob([b],{type:'audio/wav'}));hush.loop=true}
async function music(k){want=k;if(!A)return;duck(lvl(),.4);if(cur&&cur.k===k)return;let b;try{b=await dec(k)}catch(e){return}if(want!==k||cur&&cur.k===k)return;
 if(cur){const o=cur;fade(o.g,0,700,()=>{try{o.s.stop()}catch(e){}})}
 const s=A.createBufferSource(),g=A.createGain();s.buffer=b;s.loop=true;s.loopStart=.2;s.loopEnd=.2+LOOPS[k];g.gain.value=0;fade(g,1,500);s.connect(g).connect(mg);s.start(0,.05);cur={k,s,g}}
// One line at a time. A line always plays to the end. A new one waits its turn if the wait is short, otherwise it is skipped.
// The clock runs even when the announcer is muted, so every device in a room keeps the same pace.
const left=()=>Math.max(0,free-Date.now()),done=()=>new Promise(r=>setTimeout(r,left()));
function say(k,patience=700){if(!VLEN[k])return;const w=left();if(w>patience)return;clearTimeout(held);free=Date.now()+w+VLEN[k]*1000+120;if(w)held=setTimeout(()=>play(k),w);else play(k)}
async function play(k){if(!opt.voice)return;const end=()=>duck(lvl(),.35);duck(lvl()*.45,.06);
 if(A&&A.state==='running'){try{const b=await dec('v_'+k),g=A.createGain(),t=A.currentTime;vsrc=A.createBufferSource();vsrc.buffer=b;g.gain.setValueAtTime(0,t);g.gain.linearRampToValueAtTime(1.25,t+.012);vsrc.connect(g).connect(sg);vsrc.onended=end;vsrc.start();return}catch(e){}}
 const u=urls[k]||(urls[k]=URL.createObjectURL(new Blob([bytes('v_'+k)],{type:'audio/mpeg'})));au.src=u;au.onended=end;const q=au.play();q&&q.catch(end)}
function quiet(){clearTimeout(held);free=0;au.pause();try{vsrc&&vsrc.stop()}catch(e){}}
function env(g,v,len,at=.004){const t=A.currentTime;g.gain.setValueAtTime(.0001,t);g.gain.exponentialRampToValueAtTime(v,t+at);g.gain.exponentialRampToValueAtTime(.0001,t+len)}
function tone(f,f2,len,v,type='sine',d=0){setTimeout(()=>{const o=A.createOscillator(),g=A.createGain(),t=A.currentTime;o.type=type;o.frequency.setValueAtTime(f,t);o.frequency.exponentialRampToValueAtTime(f2,t+len);env(g,v,len);o.connect(g).connect(sg);o.start();o.stop(t+len+.02)},d*1000)}
let nb;function noise(len,v,f1,f2,type='bandpass',Q=.8,at=.004){if(!nb){nb=A.createBuffer(1,A.sampleRate*2,A.sampleRate);const d=nb.getChannelData(0);for(let i=0;i<d.length;i++)d[i]=Math.random()*2-1}const s=A.createBufferSource(),f=A.createBiquadFilter(),g=A.createGain(),t=A.currentTime;s.buffer=nb;s.loop=true;f.type=type;f.Q.value=Q;f.frequency.setValueAtTime(f1,t);f.frequency.exponentialRampToValueAtTime(f2,t+len);env(g,v,len,at);s.connect(f).connect(g).connect(sg);s.start(t,Math.random());s.stop(t+len+.05)}
const FX={tap(){tone(620,880,.07,.13,'triangle')},pick(){tone(520,780,.09,.18,'triangle');tone(780,1170,.1,.12,'triangle',.05)},no(){tone(220,150,.16,.16,'square')},tick(){tone(1250,1100,.05,.16,'square')},
 whoosh(){noise(.38,.5,500,2600,'bandpass',.9,.12)},splat(){noise(.22,1,1700,260,'lowpass',1);noise(.12,.6,5200,1500);tone(170,52,.16,.6)},big(){noise(.5,1.3,1200,110,'lowpass',1);tone(110,30,.5,1);noise(.3,.6,3500,700)},
 crunch(){for(let i=0;i<3;i++)setTimeout(()=>noise(.07,.4,2600,1300,'bandpass',1.4),i*85)},fort(){tone(150,80,.14,.5);noise(.2,.5,900,350,'lowpass')},block(){noise(.16,.8,800,200,'lowpass');tone(240,90,.1,.5,'triangle')},
 ice(){[1568,2093,2637,3136].forEach((f,i)=>tone(f,f,.5,.12,'sine',i*.05))},wind(){noise(1.5,.9,350,1500,'bandpass',.7,.5)},gift(){[784,988,1175,1568].forEach((f,i)=>tone(f,f,.45,.17,'triangle',i*.07))},drop(){tone(1400,300,.65,.14,'sine')},
 bell(){for(const[f,v]of[[98,.7],[196,.3],[233,.22],[294,.18],[523,.08]])tone(f,f*.995,2.6,v)},slash(){noise(.13,.7,5200,1100,'bandpass',1.6);tone(900,240,.09,.14,'sawtooth')},roar(){tone(95,48,.75,.5,'sawtooth');tone(143,62,.7,.25,'sawtooth');noise(.75,.8,420,160,'lowpass',2,.08)},droar(){tone(118,34,1.25,.55,'sawtooth');tone(171,46,1.15,.32,'sawtooth');tone(410,120,.7,.12,'sawtooth',.05);tone(62,30,1.3,.6,'square');noise(1.25,1.1,900,130,'lowpass',3,.1);noise(.9,.35,2600,900,'bandpass',1.2,.15)},shatter(){noise(.3,.9,6500,1800,'highpass',.7);[2794,3520,4186,2349,3136].forEach((f,i)=>tone(f,f*.92,.28,.1,'triangle',i*.03));tone(180,60,.2,.5)},charge(){tone(140,1150,.7,.16,'sawtooth');tone(210,1700,.7,.1,'sine');noise(.7,.4,500,4200,'bandpass',1.5,.45)},chain(){for(let i=0;i<7;i++)setTimeout(()=>{tone(1900+Math.random()*1700,1300,.07,.13,'square');noise(.05,.3,6200,3800,'bandpass',4)},i*42+Math.random()*18)},ko(){tone(300,48,.7,.7,'triangle');noise(.7,.9,900,90,'lowpass')},win(){[523,659,784,1047,784,1047,1319].forEach((f,i)=>{tone(f,f,.5,.17,'triangle',i*.12);tone(f*2,f*2,.6,.06,'sine',i*.12)})},lose(){[392,370,349,294].forEach((f,i)=>tone(f,f,.45,.16,'triangle',i*.2))}};
const fx=k=>{if(A&&A.state==='running'&&opt.sfx&&FX[k])FX[k]()};
return{unlock,music,say,done,quiet,fx,opt,set(k,v){opt[k]=v;if(k==='music'||k==='vol')duck(lvl());if(k==='voice'&&!v){const f=free;quiet();free=f}}}
})();
