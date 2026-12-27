// writes down every note of the web game's effects, so sounds.py can play them. node web_fx.js audio.js
const s=require('fs').readFileSync(process.argv[2],'utf8'),i=s.indexOf('const FX={'),j=s.indexOf('\n// recorded sounds');let src=s.slice(i,j).replace('const FX=','');src=src.replace(/;\s*$/,'');
let t=0,L=[],Q=[];const tone=(f,f2,n,v,type='sine',d=0)=>L.push(['t',t+d,f,f2,n,v,type]),noise=(n,v,f1,f2,type='bandpass',Q=.8,at=.004)=>L.push(['n',t,n,v,f1,f2,type,Q,at]),beast=(k,v)=>L.push(['s',t,k,v]),smp=beast,setTimeout=(f,ms)=>Q.push([t+ms/1000,f]);
const FX=eval('('+src+')'),o={};for(const k in FX){t=0;L=[];Q=[];FX[k]();while(Q.length){Q.sort((a,b)=>a[0]-b[0]);const[q,f]=Q.shift();t=q;f()}o[k]=L}
require('fs').writeFileSync(__dirname+'/web_fx.json',JSON.stringify(o));console.log(Object.keys(o).length,'effects');
