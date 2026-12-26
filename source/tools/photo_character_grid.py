# character grid in an online room at three phone sizes
from playwright.sync_api import sync_playwright as P
import subprocess,time
b1=subprocess.Popen(['node','tools/broker.js','9108']); time.sleep(1)
try:
 with P() as p:
  for i,(w,h) in enumerate([(390,780),(375,600),(844,390)]):
    b=p.chromium.launch(args=['--use-gl=swiftshader','--enable-webgl','--ignore-gpu-blocklist','--enable-unsafe-swiftshader']); g=b.new_page(viewport={'width':w,'height':h}); g.on('pageerror',lambda e:print('ERR',str(e)[:300])); g.add_init_script("window.SB_PEER={host:'127.0.0.1',port:1,path:'/x'};window.SB_RELAY=['ws://127.0.0.1:9108'];localStorage.setItem('sbroyale',JSON.stringify({char:13,name:'Sunny',seen:true,log:99}));for(const f of['drawElements','drawElementsInstanced','drawArrays'])WebGL2RenderingContext.prototype[f]=function(){}"); g.goto('file://'+__import__('os').path.abspath('dbg.html')); g.wait_for_timeout(1000); g.click('#bnet'); g.click('#mk'); g.wait_for_selector('#mych',timeout=15000); g.click('#mych'); g.wait_for_timeout(1200); g.screenshot(path=f'gr_{i}.png'); b.close()
finally: b1.kill()
