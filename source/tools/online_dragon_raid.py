from playwright.sync_api import sync_playwright as P
import http.server,threading,subprocess,time
B=lambda n:subprocess.Popen(['node','tools/broker.js',str(n)]); b1,b2=B(9101),B(9102)
H=type('H',(http.server.SimpleHTTPRequestHandler,),{'log_message':lambda *a:None}); srv=http.server.ThreadingHTTPServer(('127.0.0.1',8129),H); threading.Thread(target=srv.serve_forever,daemon=True).start(); time.sleep(2)
act="(()=>{const V=__sb.V;if(!V||V.over||__sb.phase!=='pick'||window.__r===V.round)return;window.__r=V.round;const e=[...document.querySelectorAll('.tag')].find(e=>e.classList.contains('me'));if(!e)return;const m=V.players.find(p=>p.id===e.dataset.id);if(!m.alive||m.frozen)return;const f=V.players.filter(p=>p.alive&&isFoe(V,m,p));f.length&&__sb.choose([{t:'power',to:f[0].id},V.intent.to.includes(m.id)?{t:'block'}:null,{t:'throw',to:f[0].id},{t:'load'}].find(a=>a&&legal(V,m,a)))})()"
hide="v=>{Object.defineProperty(document,'hidden',{configurable:true,get:()=>v});document.dispatchEvent(new Event('visibilitychange'))}"
try:
  with P() as p:
    br=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); G=[]
    for i in range(3):
        g=br.new_context(viewport={'width':360,'height':640}).new_page(); g.add_init_script("window.SB_PEER={host:'127.0.0.1',port:1,path:'/x'};window.SB_RELAY=['ws://127.0.0.1:9101','ws://127.0.0.1:9102','ws://127.0.0.1:9'];const WS=WebSocket;window.SK=[];window.WebSocket=class extends WS{constructor(...a){super(...a);SK.push(this)}};for(const f of['drawElements','drawElementsInstanced','drawArrays'])WebGL2RenderingContext.prototype[f]=function(){};"); g.on('pageerror',lambda e,i=i:print(i,'ERR',str(e)[:300])); g.goto('http://127.0.0.1:8129/dist.html'); G.append(g)
    h,j,k=G; lob=lambda:h.inner_text('#lob').replace('\n',' ')
    h.fill('#pname','Sunny'); h.click('#bnet'); T=time.time(); h.click('#mk'); h.wait_for_selector('#rc',timeout=30000); code=h.inner_text('#rc').strip(); print('room open in',round(time.time()-T,1),'s')
    h.evaluate(hide,True); h.evaluate("SK.forEach(s=>s.close())"); time.sleep(6); h.evaluate(hide,False); h.wait_for_timeout(2500); print('host switched apps, code unchanged:',h.inner_text('#rc').strip()==code)
    def join(g,n,c): 
        g.fill('#pname',n); g.click('#bnet'); g.fill('#jc',c); g.click('#jf .big')
    T=time.time(); join(j,'Mia',code); h.wait_for_function("document.querySelector('#lob').innerText.includes('Mia')",timeout=30000); print('Mia joined in',round(time.time()-T,1),'s')
    T=time.time(); join(k,'<img src=x onerror=1>',"ZZZQ"); k.wait_for_selector('#toast.on',timeout=60000); print('wrong code:',k.inner_text('#toast'),round(time.time()-T,1),'s'); k.wait_for_timeout(500)
    join(k,'<img>Leo',code); h.wait_for_function("document.querySelector('#lob').innerText.includes('Leo')",timeout=30000); print(lob()); h.click('#md [data-v="2"]'); h.click('#wr [data-v="dragon"]'); h.wait_for_timeout(200); h.click('#dif [data-v="0"]'); h.wait_for_timeout(700); print('friend sees:',j.inner_text('#card').split(chr(10))[1]); h.click('#go'); h.wait_for_function("__sb.phase==='pick'",timeout=60000)
    b1.kill(); print('server 1 killed mid-match'); T=time.time(); did=False
    while time.time()-T<240 and h.evaluate("document.querySelector('#end').hidden"):
        for g in G: g.evaluate(act)
        q=[(g.evaluate("__sb.V?__sb.V.round+__sb.phase:'-'")) for g in G]
        if q!=globals().get('Q'): globals()['Q']=q; print(round(time.time()-T),q,flush=True)
        if not did and h.evaluate("__sb.V.round")>=3: did=True; j.evaluate(hide,True); j.evaluate("SK.forEach(s=>s.close())"); time.sleep(4); j.evaluate(hide,False); print('Mia switched apps for 4 s')
        h.wait_for_timeout(250)
    print('t',round(time.time()-T)); time.sleep(8); st=[g.evaluate("[__sb.phase,__sb.V&&__sb.V.round,__sb.V&&__sb.V.over,document.querySelector('#end').hidden,document.querySelector('#menu').hidden,document.querySelector('#toast').textContent]") for g in G]; print(st,flush=True)
    for g in G: g.wait_for_selector('#end:not([hidden])',timeout=30000)
    S="JSON.stringify([__sb.V.round,__sb.V.winners])"; print('same result on all phones:',len({g.evaluate(S) for g in G})==1,h.evaluate(S))
    [g.evaluate('window.__r=0') for g in G]; h.click('#re'); j.wait_for_function("__sb.V&&__sb.V.round===1&&__sb.phase==='pick'",timeout=60000); print('rematch ok'); T=time.time(); h.click('#bmenu'); h.click('#qt'); j.wait_for_selector('#menu:not([hidden])',timeout=70000); print('host left ->',j.inner_text('#toast'),round(time.time()-T,1),'s')
finally: b1.kill(); b2.kill()
