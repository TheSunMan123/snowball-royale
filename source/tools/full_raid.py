# full raids start to finish: errors, announcer overlaps, rounds, end screen. args: raid dif bots
from playwright.sync_api import sync_playwright as P
import sys,time
A=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader','--autoplay-policy=no-user-gesture-required']
raid,dif,n,ch=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4]); T=time.time()
with P() as p:
    b=p.chromium.launch(args=A); g=b.new_page(viewport={'width':390,'height':760}); g.on('pageerror',lambda e:print('ERR',str(e)[:400])); g.on('console',lambda m:print('C',m.text[:200]) if m.type=='error' else 0)
    g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:%d,dif:%d,hp0:%d,name:'Sunny',seen:true}));window.SB_K8=1;window.VO=[];for(const f of['drawElements','drawElementsInstanced','drawArrays'])WebGL2RenderingContext.prototype[f]=function(){};window.SX=[];const x=AudioBufferSourceNode.prototype.stop;AudioBufferSourceNode.prototype.stop=function(...a){if(!this.loop)(window.CUT=window.CUT||[]).push(this.buffer&&this.buffer.duration);return x.apply(this,a)}"%(ch,dif,n))
    g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1500); g.click('.raidb.'+raid); g.click('#go'); g.click('#go'); ks=[]
    while time.time()-T<235:
        try: g.wait_for_function("__sb.phase==='pick'||__sb.V.over",timeout=60000)
        except Exception as e: print('STUCK',g.evaluate("[__sb.phase,__sb.V.round,__sb.V.intent]")); break
        if g.evaluate("__sb.V.over"): break
        ks.append(g.evaluate("(()=>{const V=__sb.V,m=V.players[0];if(m.alive&&!m.frozen)__sb.choose(botMove(V,m.id));return V.intent.k})()"))
        try: g.wait_for_function("__sb.phase==='show'||__sb.V.over",timeout=30000)
        except Exception: pass
    if g.evaluate("__sb.V.over"): g.wait_for_selector('#end:not([hidden])',timeout=60000); g.wait_for_timeout(3500); print(g.inner_text('#ttl'),'|',g.inner_text('#sub'))
    else: print('time up at round',g.evaluate("__sb.V.round"))
    V=g.evaluate("VO"); print(' '.join(ks)); print([v['n'] for v in V]); print('overlaps',[(a['n'],b['n']) for a,b in zip(V,V[1:]) if b['t']<a['t']+a['d']-.03],'cut',g.evaluate('window.CUT||[]'),'dragon sounds',g.evaluate('SX.filter(x=>x[0]!=="dflap").map(x=>x.join("@")).join(" ")'),'flaps',g.evaluate('SX.filter(x=>x[0]==="dflap").length'),'info',g.evaluate("W.info()"))
