from playwright.sync_api import sync_playwright as P
import http.server,threading,subprocess,time
b1=subprocess.Popen(['node','tools/broker.js','9101'])
H=type('H',(http.server.SimpleHTTPRequestHandler,),{'log_message':lambda *a:None}); srv=http.server.ThreadingHTTPServer(('127.0.0.1',8153),H); threading.Thread(target=srv.serve_forever,daemon=True).start(); time.sleep(2)
try:
  with P() as p:
    br=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    def pg(char,raid=0):
        g=br.new_context(viewport={'width':390,'height':780}).new_page(); g.add_init_script("localStorage.getItem('sbroyale')||localStorage.setItem('sbroyale',JSON.stringify({name:'Sunny',seen:true,log:20,char:%d,fill:4}));window.SB_PEER={host:'127.0.0.1',port:1,path:'/x'};window.SB_RELAY=['ws://127.0.0.1:9101'];"%char); g.on('pageerror',lambda e:print('ERR',str(e)[:300])); g.goto('http://127.0.0.1:8153/dbg.html'); g.wait_for_timeout(1500); return g
    X=lambda g,c:g.evaluate("c=>__x(c)",c)
    def join(n,char,c):
        j=pg(char); j.fill('#pname',n); j.click('#bnet'); j.fill('#jc',c); j.click('#jf .big'); j.wait_for_selector('#mych',timeout=30000); j.wait_for_timeout(900); return j
    who=lambda g:X(g,"seats.map(s=>s.name+':'+W.CH[s.char].n+(s.bot?'*':'')).join(' ')")
    dup=lambda g:X(g,"seats.length-new Set(seats.map(s=>s.char)).size")
    h=pg(5); h.click('.raidb.krampus'); h.click('#rnet'); h.wait_for_selector('#rc',timeout=30000); c=h.inner_text('#rc').strip()
    a=join('Ann',5,c); print('Ann wanted Bjorn:',a.inner_text('#mych b'),'| toast:',a.inner_text('#toast')); b=join('Ben',6,c); print(who(h),'dups',dup(h))
    a.screenshot(path='co_a.png'); h.screenshot(path='co_h.png')
    a.click('#mych'); a.wait_for_timeout(400); print('Ann sees taken',a.eval_on_selector_all('#pkg button:disabled','e=>e.map(x=>x.getAttribute("aria-label"))')); a.screenshot(path='co_p.png')
    h.click('#mych'); fz=X(h,"FREE.find(i=>!seats.some(s=>s.char===i))"); h.click(f'#pkg [data-c="{fz}"]'); h.wait_for_timeout(900); print('host moves away; Ann gets Bjorn back:',a.inner_text('#pkh b'),'|',a.eval_on_selector_all('#pkg button:disabled','e=>e.map(x=>x.getAttribute("aria-label"))')); h.click('#go'); h.wait_for_selector('#rc'); print(who(h),'dups',dup(h))
    # both grab the same free one at once
    b.click('#mych'); free=X(h,"FREE.find(i=>!seats.some(s=>s.char===i))"); a.evaluate("i=>document.querySelector(`#pkg [data-c=\"${i}\"]`).click()",free); b.evaluate("i=>document.querySelector(`#pkg [data-c=\"${i}\"]`).click()",free); h.wait_for_timeout(1300); print('same tap: ',who(h),'dups',dup(h),'| screens',a.inner_text('#pkh b'),b.inner_text('#pkh b')); a.click('#go'); a.wait_for_timeout(200); print('Ann back in room:',a.inner_text('#card h2'))
    # Krampus can't be faked
    X(b,"Net.up({t:'char',c:8,k:'nope'})"); h.wait_for_timeout(700); print('fake Krampus:',who(h))
    # match mode: copies allowed for people
    h.click('#md [data-v="0"]'); h.wait_for_timeout(500); a.click('#mych'); hc=X(h,"seats[0].char"); a.click(f'#pkg [data-c="{hc}"]'); h.wait_for_timeout(900); print('match, copy ok:',who(h)); h.click('#md [data-v="2"]'); h.wait_for_timeout(900); print('back to raid:',who(h),'dups',dup(h))
    h.click('#go'); [g.wait_for_function("__sb.phase==='pick'",timeout=90000) for g in (h,a,b)]; print('raid started, picker closed',a.evaluate("document.querySelector('#sheet').hidden"),b.evaluate("document.querySelector('#sheet').hidden"),X(h,"new Set(V.players.filter(p=>!p.boss).map(p=>p.char)).size")); 
    X(h,"M.players.forEach(p=>{if(p.boss)p.hp=1;else p.ammo=3})"); X(h,"V=clone(M);M.intent={k:'rest',to:[]};choose({t:'throw',to:'boss'})"); [X(g,"choose({t:'load'})") for g in (a,b)]
    [g.wait_for_function("!document.querySelector('#end').hidden",timeout=60000) for g in (h,a,b)]; h.wait_for_timeout(800); h.screenshot(path='co_e.png'); a.click('#chr'); fr=X(h,"FREE.find(i=>!seats.some(s=>s.char===i))"); a.click(f'#pkg [data-c="{fr}"]'); a.click('#go'); a.wait_for_timeout(700); print('after match',who(h),'dups',dup(h)); h.click('#re'); [g.wait_for_function("__sb.V&&!__sb.V.over&&__sb.phase==='pick'",timeout=90000) for g in (h,a,b)]; print('rematch Ann plays',X(a,"W.CH[pl(me).char].n"),'expected',X(a,f"W.CH[{fr}].n"))
finally: b1.kill()
