from playwright.sync_api import sync_playwright as P
import re
K=re.search(r"KEY='([0-9a-f]+)'",open('src/ui.js').read())[1]
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader'])
    for n,w,h,t in [('a',390,780,1),('b',375,600,1),('c',844,390,1)]:
        c=b.new_context(viewport={'width':w,'height':h},has_touch=bool(t));g=c.new_page();g.on('pageerror',lambda e:print('ERR',str(e)[:300]));g.add_init_script("localStorage.setItem('sbroyale',JSON.stringify({char:8,code:'%s',name:'Sunny',seen:true,log:14,rivals:1}))"%K);g.goto('file://'+__import__('os').getcwd()+'/dbg.html');g.wait_for_timeout(4200);g.screenshot(path=f'pc_{n}.png');print(n,g.evaluate("['logo','who','psv','raids'].map(i=>{const r=document.getElementById(i).getBoundingClientRect();return i+' '+Math.round(r.top)+'-'+Math.round(r.bottom)}).join(', ')+' / '+innerHeight"))
        g.click('#bsolo');g.click('#go');g.wait_for_function("__sb.phase==='pick'",timeout=90000);g.wait_for_timeout(1500)
        r=g.locator('#pas').bounding_box();g.touchscreen.tap(r['x']+r['width']/2,r['y']+20);g.wait_for_timeout(450);g.screenshot(path=f'pc_{n}1.png');print('  tip on',g.evaluate("document.querySelector('#pat').className"));g.wait_for_timeout(2700);print('  later',repr(g.evaluate("document.querySelector('#pat').className")));c.close()
