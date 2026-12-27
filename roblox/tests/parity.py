# plays the same random matches through the web game's rules (JS) and the Roblox rules (Luau) and compares every round
import json,subprocess,random,sys
H='/home/claude/rbx/'
open('/tmp/par.js','w').write("""const E=require('/home/claude/sb/src/engine.js'),fs=require('fs'),C=[0,1,2,5],N=['pip','frosty','rudy','bjorn'],out=[];const R=Math.random;
for(let g=0;g<4000;g++){const n=2+g%7,cs=Array.from({length:n},()=>Math.floor(R()*4)),m=E.newMatch(cs.map((c,i)=>({id:'p'+i,name:'x',char:C[c]})));const G={ch:cs.map(c=>N[c]),r:[]};m.giftWait=1e9;let k=0;while(!m.over&&++k<80){m.gift=false;E.startRound(m);const a={};m.players.forEach(p=>{if(p.alive){const b=E.botMove(m,p.id);a[p.id]={t:b.t,to:b.to}}});const x=E.resolve(m,a);G.r.push({a,s:m.players.map(p=>[p.hp,p.ammo,p.fort,p.pow,p.alive?1:0,p.hits,p.kos].join()).join('|'),b:x.events.filter(e=>e.e==='ball').map(e=>[e.by,e.to,e.res,e.n].join()).join('|'),w:m.winners.join()})}out.push(G)}
const L=v=>typeof v==='string'?JSON.stringify(v):Array.isArray(v)?'{'+v.map(L).join(',')+'}':v===undefined?'nil':typeof v==='object'?'{'+Object.entries(v).filter(e=>e[1]!==undefined).map(([k,x])=>'["'+k+'"]='+L(x)).join(',')+'}':String(v);
fs.mkdirSync('/tmp/par',{recursive:true});for(let i=0;i<out.length;i+=50)fs.writeFileSync('/tmp/par/d'+(i/50)+'.luau','return '+L(out.slice(i,i+50)));""")
subprocess.run(['node','/tmp/par.js'],check=True)
open('/tmp/par/run.luau','w').write("""local R=req("Rules") local bad,rounds,games=0,0,0
for f=0,79 do for _,G in req("d"..f) do games+=1 local ps={} for i,c in G.ch do ps[i]={id="p"..(i-1),name="x",char=c} end local m=R.newMatch(ps)
 for _,r in G.r do R.startRound(m) local x=R.resolve(m,r.a) rounds+=1 local s,b={},{} for i,p in m.players do s[i]=table.concat({p.hp,p.ammo,p.fort,p.pow,p.alive and 1 or 0,p.hits,p.kos},",") end for _,e in x.events do if e.e=="ball" then table.insert(b,table.concat({e.by,e.to,e.res,e.n},",")) end end
 if table.concat(s,"|")~=r.s or table.concat(b,"|")~=r.b or table.concat(m.winners,",")~=r.w then bad+=1 if bad<4 then print("DIFF",table.concat(G.ch," "),m.round,"\\n lua",table.concat(s,"|"),"\\n js ",r.s,"\\n",table.concat(b,"|"),"\\n",r.b,table.concat(m.winners,","),r.w) end break end end end end
print(games,"matches",rounds,"rounds, different:",bad)
local W,N={},{} for g=1,12000 do local ps={} for i=1,4 do ps[i]={id="p"..i,name="x",char=R.ORDER[math.random(4)]} N[ps[i].char]=(N[ps[i].char] or 0)+1 end local m,k=R.newMatch(ps),0 while not m.over do k+=1 assert(k<100) R.startRound(m) local a={} for _,p in m.players do if p.alive then a[p.id]=R.botMove(m,p.id) end end R.resolve(m,a) end for _,w in m.winners do local c=R.find(m,w).char W[c]=(W[c] or 0)+1/#m.winners end end
for _,c in R.ORDER do print(c,string.format("%.0f%% of 4-player bot matches",W[c]/N[c]*100)) end""")
print(subprocess.run([H+'lua/target/release/lua','/tmp/par/run.luau',H+'src','/tmp/par'],capture_output=True,text=True))
