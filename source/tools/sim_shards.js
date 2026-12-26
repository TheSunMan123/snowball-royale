const{game,E}=require('./sim_raids.js');const O=[.15,.25,.75],D=['Easy','Normal','Nightmare'],SPR=11; // about 11 seconds a round
const G=8000,N=20000,q=(a,p)=>a[Math.floor(a.length*p)];
console.log('health',E.BHP);
for(const[pol,name]of[['casual','random taps'],['learner','learning'],['good','good'],['expert','expert']])for(let d=0;d<3;d++){const out=[];for(const real of[1,3,5]){let w=0,rw=0,rl=0;for(let g=0;g<G;g++){const x=game(5,d,pol,'krampus',0,'bot',real);w+=x.w;x.w?rw+=x.r:rl+=x.r}const p=w/G,ra=(rw+rl)/G,U=[],F=[];
 if(p>.003)for(let n=0;n<N;n++){let s=0,l=0,r=0;while(s<6){r++;if(Math.random()<p){if(l+O[d]>=1.5-1e-9||Math.random()<O[d]){s++;l=0;if(s===1)F.push(r)}else l+=O[d]}}U.push(r)}
 U.sort((a,b)=>a-b);const m=U.reduce((a,b)=>a+b,0)/U.length;out.push(`${real} real: win ${(p*100).toFixed(0)}% rounds ${ra.toFixed(1)} (win ${(rw/w).toFixed(1)}) | shard/raid ${(6/m*100).toFixed(1)}% unlock avg ${m.toFixed(0)} mid ${q(U,.5)} lucky10 ${q(U,.1)} unlucky10 ${q(U,.9)} first ${(F.reduce((a,b)=>a+b,0)/F.length).toFixed(1)} hrs ${(m*ra*SPR/3600).toFixed(1)}`)}
 console.log(name.padEnd(12),D[d]);out.forEach(o=>console.log('   ',o))}
