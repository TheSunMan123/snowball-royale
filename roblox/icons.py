# draws the web game's little icons and its logo into one picture for Roblox. python3 icons.py game.html -> icons.png, src/Icons.luau
from playwright.sync_api import sync_playwright as P
from PIL import Image
import io,sys,os,re,json
H=os.path.dirname(os.path.abspath(__file__))+'/'; s=open(sys.argv[1]).read(); assert s.count('const IC={')==1
open('/tmp/ic.html','w').write(s.replace('const IC={','const IC=window.__IC={'))
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); g=b.new_page(viewport={'width':1100,'height':700},device_scale_factor=1)
    g.goto('file:///tmp/ic.html'); g.wait_for_timeout(2500); IC=g.evaluate('__IC'); L=g.evaluate("(()=>{const l=document.querySelector('#logo,.logo');return l?l.outerHTML.slice(0,3000):[...document.querySelectorAll('[id]')].map(e=>e.id).join(' ')})()"); css=g.evaluate("[...document.styleSheets].map(s=>[...s.cssRules].map(r=>r.cssText).join('')).join('')")
    g.set_viewport_size({'width':1024,'height':700}); g.evaluate("(()=>{const l=document.querySelector('#logo'),d=[...document.querySelectorAll('svg')].filter(x=>x!==l&&x.querySelector('defs'));document.body.innerHTML='';document.body.className='';document.documentElement.style.background=document.body.style.background='transparent';for(const x of[...d,l])document.body.append(x);d.forEach(x=>{x.style.position='absolute';x.style.width=x.style.height=0});l.style.cssText='position:fixed;left:24px;top:10px;width:860px;height:409px;margin:0;transform:none;animation:none;filter:none'})()"); g.wait_for_timeout(700); g.screenshot(path='/tmp/logo.png',omit_background=True,clip=dict(x=0,y=0,width=1024,height=424)); b.close()
USE='p0 p1 p2 p3 p4 p5 p6 p7 p8 p9 p11 p12 p13 p19 p22 p23 p24 p25 p26 p37 miracle payback head stand storm crown throw giant block load grab mirror blizzard bandage pass dig heart cocoa grab frozen bleed feud shd knee check gear chat left right pile rest charge'.split()
USE=[k for i,k in enumerate(USE) if k not in USE[:i] and k in IC]; C=100
if 'pile' in USE: USE.remove('pile')
html='<style>body{margin:0;background:transparent}@font-face{}.i{position:absolute;width:92px;height:92px}.i svg{width:92px;height:92px}.heart,.heart path{fill:#ff4d63}#logo{position:absolute;left:40px;top:612px;width:944px!important}</style>'+''.join(f'<div class="i {k}" style="left:{i%10*C+4}px;top:{i//10*C+4}px;color:#fff">{IC[k]}</div>' for i,k in enumerate(USE))+'<div class="i" style="left:904px;top:504px;filter:grayscale(1) brightness(.55);opacity:.8">'+IC['heart']+'</div>'
with P() as p:
    b=p.chromium.launch(args=['--use-gl=swiftshader']); g=b.new_page(viewport={'width':1024,'height':1024})
    ff=re.findall(r'@font-face\{[^}]*\}',s); g.set_content('<style>'+''.join(ff)+'</style>'+html); g.wait_for_timeout(1500); g.evaluate('document.fonts.ready.then(()=>1)'); g.screenshot(path=H+'icons.png',omit_background=True); b.close()
im=Image.open(H+'icons.png'); lg=Image.open('/tmp/logo.png'); im.paste(lg,(0,600)); im.save(H+'icons.png'); print(im.size,im.mode,len(USE),im.getbbox())
R=lambda a:f'{{ {a[0]}, {a[1]}, {a[2]}, {a[3]} }}'
open(H+'src/Icons.luau','w').write('-- where each icon sits in the picture made by icons.py: left, top, width, height\nreturn {\n'+''.join(f'\t["{k}"] = {R((i%10*C,i//10*C,C,C))},\n' for i,k in enumerate(USE))+f'\toff = {R((900,500,C,C))},\n\tlogo = {R((14,600,890,424))},\n}}\n')
