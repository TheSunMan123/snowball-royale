from playwright.sync_api import sync_playwright as P
import http.server,threading,subprocess,time
B=lambda n:subprocess.Popen(['node','tools/broker.js',str(n)]); b1,b2=B(9101),B(9102)
H=type('H',(http.server.SimpleHTTPRequestHandler,),{'log_message':lambda *a:None}); srv=http.server.ThreadingHTTPServer(('127.0.0.1',8129),H); threading.Thread(target=srv.serve_forever,daemon=True).start(); time.sleep(2)
act="(()=>{const V=__sb.V;if(!V||V.over||__sb.phase!=='pick')return;const e=[...document.querySelectorAll('.tag')].find(e=>e.classList.contains('me'));if(!e)return;const m=V.players.find(p=>p.id===e.dataset.id);if(!m.alive)return;const f=V.players.filter(p=>p.alive&&isFoe(V,m,p));f.length&&__sb.choose(m.ammo?{t:'throw',to:f[0].id}:{t:'load'})})()"
hide="v=>{Object.defineProperty(document,'hidden',{configurable:true,get:()=>v});document.dispatchEvent(new Event('visibilitychange'))}"
try:
  with P() as p:
    br=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); G=[]
    for i in range(3):
        g=br.new_context(viewport={'width':360,'height':640}).new_page(); g.add_init_script("if(!localStorage.getItem('sbroyale'))localStorage.setItem('sbroyale',JSON.stringify({char:8,code:'241953c019edda13f272d45164a4590a740e767b1fc6af82fac91b6b5c38b79b'}));window.SB_PEER={host:'127.0.0.1',port:1,path:'/x'};window.SB_RELAY=['ws://127.0.0.1:9101','ws://127.0.0.1:9102','ws://127.0.0.1:9'];const WS=WebSocket;window.SK=[];window.WebSocket=class extends WS{constructor(...a){super(...a);SK.push(this)}};for(const f of['drawElements','drawElementsInstanced','drawArrays'])WebGL2RenderingContext.prototype[f]=function(){};"); g.on('pageerror',lambda e,i=i:print(i,'ERR',str(e)[:300])); g.goto('http://127.0.0.1:8129/dist.html'); G.append(g)
    h,j,k=G; lob=lambda:h.inner_text('#lob').replace('\n',' ')
    h.fill('#pname','Sunny'); h.click('#bnet'); T=time.time(); h.click('#mk'); h.wait_for_selector('#rc',timeout=30000); code=h.inner_text('#rc').strip(); print('room open in',round(time.time()-T,1),'s')
    h.evaluate(hide,True); h.evaluate("SK.forEach(s=>s.close())"); time.sleep(6); h.evaluate(hide,False); h.wait_for_timeout(2500); print('host switched apps, code unchanged:',h.inner_text('#rc').strip()==code)
    def join(g,n,c): 
        g.fill('#pname',n); g.click('#bnet'); g.fill('#jc',c); g.click('#jf .big')
    T=time.time(); join(j,'Mia',code); h.wait_for_function("document.querySelector('#lob').innerText.includes('Mia')",timeout=30000); print('Mia joined in',round(time.time()-T,1),'s')
    T=time.time(); join(k,'<img src=x onerror=1>',"ZZZQ"); k.wait_for_selector('#toast.on',timeout=60000); print('wrong code:',k.inner_text('#toast'),round(time.time()-T,1),'s'); k.wait_for_timeout(500)
    join(k,'<img>Leo',code); h.wait_for_function("document.querySelector('#lob').innerText.includes('Leo')",timeout=30000); print(lob()); h.click('#go'); h.wait_for_function("__sb.phase==='pick'",timeout=60000)
    print('names',h.evaluate("JSON.stringify(__sb.V.players.map(p=>[p.name,p.char,p.pow]))"))
    for r in range(1,9):
        for g in G: g.wait_for_function(f"__sb.V&&(__sb.V.over||__sb.V.round==={r}&&__sb.phase==='pick')",timeout=90000)
        if h.evaluate("__sb.V.over"): break
        for g in G: g.evaluate("(()=>{const V=__sb.V,e=[...document.querySelectorAll('.tag')].find(e=>e.classList.contains('me'));const m=V.players.find(p=>p.id===e.dataset.id);if(!m.alive||m.frozen)return;const f=V.players.filter(p=>p.alive&&isFoe(V,m,p));__sb.choose([V.players[0].id===m.id?{t:'power'}:null,{t:'throw',to:f[0].id},{t:'load'}].find(a=>a&&legal(V,m,a)))})()")
        h.wait_for_function("__sb.phase==='show'",timeout=30000)
        if r==2:
            for i,g in enumerate(G):
                g.wait_for_selector('#cine.on #scroll',state='attached',timeout=30000); print('phone',i+1,'cutscene:',g.evaluate("document.querySelector('#scroll').innerText.replace(/\\n/g,' | ')"))
    for g in G: g.wait_for_selector('#end:not([hidden])',timeout=60000)
    S="JSON.stringify([__sb.V.round,__sb.V.winners,__sb.V.players.map(p=>p.hp)])"; print('in sync',len({g.evaluate(S) for g in G})==1,h.evaluate(S))
finally: b1.kill(); b2.kill()
