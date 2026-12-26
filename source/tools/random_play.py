from playwright.sync_api import sync_playwright as P
import random,time,sys
A=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader','--autoplay-policy=no-user-gesture-required']
random.seed(71); X=8
with P() as p:
    b=p.chromium.launch(args=A); g=b.new_page(viewport={'width':360,'height':640}); errs=[]
    g.on('pageerror',lambda e:errs.append(str(e)[:300])); g.on('console',lambda m:errs.append(m.text[:300]) if m.type=='error' and 'net::' not in m.text else 0)
    # run the whole game 8x faster, and skip drawing most frames
    g.add_init_script("sessionStorage.setItem('sb_guest','1');localStorage.setItem('sbroyale',JSON.stringify({char:8,code:'%s',name:'S',crew:[['A',8],['B',8],['C',2]]}))"%'241953c019edda13f272d45164a4590a740e767b1fc6af82fac91b6b5c38b79b');g.add_init_script(f"const X={X};const d0=Date.now(),D=Date.now.bind(Date);Date.now=()=>d0+(D()-d0)*X;const st=window.setTimeout.bind(window);window.setTimeout=(f,ms,...a)=>st(f,(ms||0)/X,...a);window.requestAnimationFrame=f=>st(()=>f((performance.now())*X),16);window.addEventListener('unhandledrejection',e=>console.error('REJ '+e.reason));")
    g.goto('file://'+__import__('os').getcwd()+'/dist.html'); g.wait_for_timeout(1500)
    g.evaluate("(()=>{const o=WebGL2RenderingContext.prototype;let k=0;for(const f of['drawElements','drawElementsInstanced','drawArrays']){const r=o[f];o[f]=function(...a){if(window.__draw)return r.apply(this,a)}}})()")
    J="""(rage=>{const s=document.querySelector('#sheet:not([hidden])');const vis=e=>e&&e.offsetParent!==null&&!e.disabled;
      if(s){const go=document.querySelector('#go')||document.querySelector('#sx');if(vis(go))go.click();return}
      if(!document.querySelector('#end').hidden){(Math.random()<.5&&vis(document.querySelector('#re'))?document.querySelector('#re'):document.querySelector('#lv')).click();return}
      if(!document.querySelector('#menu').hidden)return;
      const L=[...document.querySelectorAll('.mv:not([disabled]),.tag')].filter(vis);if(L.length)L[Math.floor(Math.random()*L.length)].click();
      const dn=document.querySelector('#done');if(vis(dn)&&Math.random()<.7)dn.click();if(Math.random()<.05){const c=document.querySelector('#bchat');c.click();const e=document.querySelector('#emo button');e&&e.click()}
      if(Math.random()<rage){document.querySelector('#bmenu').click();const q=document.querySelector('#qt');q&&q.click()}})"""
    T=time.time(); m=0; lastkey=None; lastt=time.time(); seen={'solo':0,'pass':0}; over=0; mem=[]
    while time.time()-T<float(sys.argv[1]):
        if g.evaluate("!document.querySelector('#menu').hidden&&document.querySelector('#sheet').hidden"):
            m+=1; mem.append(g.evaluate("W.info()"))
            k=random.choice(['solo','pass']); seen[k]+=1; g.evaluate(f"document.querySelector('#b{k}').click()")
            g.evaluate(f"document.querySelector('#md [data-v=\"{random.randint(0,2)}\"]')?.click()")
            for q in (['#nr','#sk','#dif'] if k=='solo' else ['#nt','#pb']): g.evaluate("q=>{const L=[...document.querySelectorAll(q+' button')];L.length&&L[Math.floor(Math.random()*L.length)].click()}",q)
            if k=='pass' :
                for _ in range(random.randint(0,3)): g.evaluate("document.querySelector('#add')&&document.querySelector('#add').click()")
            g.evaluate("document.querySelector('#go').click()"); lastt=time.time(); continue
        g.evaluate(J+"(%s)"%random.choice([0,0,0,.02]))
        key=g.evaluate("[__sb.mode,__sb.V&&__sb.V.round,__sb.phase,document.querySelector('#end').hidden,document.querySelector('.hand h2')&&document.querySelector('.hand h2').textContent].join()")
        bad=g.evaluate("(()=>{const V=__sb.V;if(!V)return '';if(W.info().a!==V.players.length)return 'avatars '+W.info().a;for(const p of V.players)if(p.hp<0||(!p.boss&&p.hp>3)||p.alive!==p.hp>0)return JSON.stringify(p);return ''})()")
        if bad: errs.append('STATE '+bad)
        if key!=lastkey: lastkey=key; lastt=time.time()
        elif time.time()-lastt>15: print('STUCK',key,g.evaluate("[document.querySelector('#hint').textContent,!document.querySelector('#sheet').hidden,JSON.stringify(__sb.V&&__sb.V.players.map(p=>[p.id,p.alive,p.bot]))]")); errs.append('stuck'); break
        g.wait_for_timeout(25)
        if len(errs)>4: break
    print('matches started',m,seen,'errors',errs[:5]); print('memory first/last',mem[1:2],mem[-1:])
