# plays the adventure like a person would: menu, map, stage sheet, story lines, the stage, waves, the end. args: stage(0-4) char w h prefix
from playwright.sync_api import sync_playwright as P
import sys,time
s,ch,w,h,pre=int(sys.argv[1]),int(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4]),sys.argv[5]; T=time.time()
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader','--autoplay-policy=no-user-gesture-required'])
    g=b.new_page(viewport={'width':w,'height':h}); g.on('pageerror',lambda e:print('ERR',(e.stack or str(e))[:700])); X=lambda c:g.evaluate("c=>__x(c)",c)
    g.add_init_script("window.VO=[];localStorage.setItem('sbroyale',JSON.stringify({char:%d,name:'Sunny',seen:true,log:99,st:{'':%s}}))"%(ch,[2]*s)); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1500)
    sh=lambda n:g.screenshot(path=f'pl_{pre}{n}.png'); sh('0menu'); g.click('#badv'); g.wait_for_timeout(1200); sh('1map'); g.click(f'[data-s="{s}"]'); g.wait_for_timeout(500); sh('2sheet'); g.click('#go'); g.wait_for_timeout(2600); sh('3talk')
    while g.is_visible('#talk') and 'on' in (g.get_attribute('#talk','class') or ''): g.click('#tkb'); g.wait_for_timeout(120)
    sn=0; last=''
    while time.time()-T<float(sys.argv[6]) if len(sys.argv)>6 else 200:
        g.wait_for_timeout(150)
        if g.is_visible('#send'): break
        if g.is_visible('.bns'): sh(f'5boon'); g.click('.bns button:not(:disabled)'); continue
        if X("phaseV==='pick'&&!acts[me]&&phase==='pick'"):
            k=X("M.wave+'.'+M.round")
            if k!=last: last=k; sn+=1; g.wait_for_timeout(500); sh(f'4r{sn:02d}')
            X("(()=>{const a=storyMove(M,.97);choose(a)})()")
            if not X("!!acts[me]||phaseV!=='pick'"): X("choose({t:'load'})")
    g.wait_for_timeout(2500); sh('6end'); print('rounds',sn,'time',round(time.time()-T),X("JSON.stringify([M&&M.over,V&&V.players.map(p=>p.name+p.hp),W.info(),P.st])"))
    vo=g.evaluate('VO'); print([v['n'] for v in vo],'overlaps',[a['n']+'/'+b['n'] for a,b in zip(vo,vo[1:]) if b['t']<a['t']+a['d']-.05])
