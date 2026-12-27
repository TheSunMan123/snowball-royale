import base64,json,glob
b=lambda f:base64.b64encode(open(f,'rb').read()).decode()
N='node_modules/@fontsource/'
fonts=''.join(f"@font-face{{font-family:{n};font-weight:{w};src:url(data:font/woff2;base64,{b(N+p)}) format('woff2')}}\n" for n,w,p in [('Lilita',400,'lilita-one/files/lilita-one-latin-400-normal.woff2'),('Nunito',700,'nunito/files/nunito-latin-700-normal.woff2'),('Nunito',900,'nunito/files/nunito-latin-900-normal.woff2')])
snd={f[:-4]:b(f) for f in ('battle.mp3','menu.mp3','woods.mp3')}; snd.update({'v_'+f[2:-4]:b(f) for f in sorted(glob.glob('v/*.mp3'))}); snd.update({'s_'+f[2:-4]:b(f) for f in sorted(glob.glob('s/*.mp3'))})
lib=lambda f:'<script>'+open(f).read().replace('</script','<\\/script').replace('//# sourceMappingURL','//')+'\n</script>\n'
IN={'world.js':('//@@woods','woods.js','rider.js','deep.js','storm.js','taiga.js','heart.js','kingdom.js','king.js','castle.js','crown.js'),'ui.js':('//@@story','story.js','story2.js')}
def src(f):
    t=open('src/'+f).read()
    if f in IN: assert t.count(IN[f][0])==1; t=t.replace(IN[f][0],''.join(open('src/'+x).read() for x in IN[f][1:]))
    return '<script>\n'+t+'</script>\n'
s=open('src/index.html').read()
s=s.replace('/*FONTS*/',fonts).replace('<!--SCRIPTS-->','<script type="application/json" id="snd">'+json.dumps(snd)+'</script>\n<script>const LOOPS={battle:34.285714,menu:29.090909,woods:38.095238},VLEN='+open('vlen.json').read()+';</script>\n'+lib('node_modules/three/build/three.min.js')+lib('node_modules/peerjs/dist/peerjs.min.js')+src('engine.js')+src('world.js')+src('audio.js')+src('net.js')+src('acct.js')+src('ui.js'))
s=s.replace('@@crew.jpg','data:image/jpeg;base64,'+b('src/crew.jpg')); open('dist.html','w').write(s); print(len(s)//1024,'KB')
