# the Roblox sounds: every effect in one file, every announcer line in another, plus two music loops. python3 sounds.py -> *.ogg and ../src/Sounds.luau
import numpy as np,subprocess,json,random,os
os.chdir(os.path.dirname(os.path.abspath(__file__)))
from scipy.signal import lfilter,fftconvolve
R=44100; rng=np.random.default_rng(11); SB='../../source/'
T=lambda n:np.arange(int(n*R))/R
def env(n,at=.004,k=6.9): t=T(n); return np.minimum(1,t/at)*np.exp(-k*np.maximum(0,t-at)/n)
def tone(f,f2,n,v,kind='sine',d=0,at=.004,vib=0): # the pitch slides from f to f2
    t=T(n); fr=f*(f2/f)**(t/n)*(1+vib*np.sin(t*34)); p=np.cumsum(fr)/R
    w=np.sin(2*np.pi*p) if kind=='sine' else 2*np.abs(2*(p%1)-1)-1 if kind=='tri' else np.tanh(3*np.sin(2*np.pi*p))
    return at_(w*env(n,at)*v,d)
def at_(x,d): return np.concatenate([np.zeros(int(d*R)),x])
def noise(n,v,f1,f2,kind='band',Q=.8,at=.004,d=0): # filtered noise, the filter sliding from f1 to f2
    x=rng.uniform(-1,1,int(n*R)); L=len(x); out=np.zeros(L); z=np.zeros(2); B=256
    for i in range(0,L,B):
        f=min(f1*(f2/f1)**(i/L),R*.45); w=2*np.pi*f/R; a=np.sin(w)/(2*Q); c=np.cos(w)
        b={'band':[a,0,-a],'low':[(1-c)/2,1-c,(1-c)/2],'high':[(1+c)/2,-(1+c),(1+c)/2]}[kind]; A=[1+a,-2*c,1-a]
        out[i:i+B],z=lfilter(np.array(b)/A[0],np.array(A)/A[0],x[i:i+B],zi=z)
    return at_(out*env(n,at)*v,d)
def grains(n,count,v,f,spread,d=0,size=.018): # snow is a crowd of tiny crackles
    out=np.zeros(int(n*R)+2000)
    for _ in range(count):
        t=rng.beta(1.3,2.6)*n; g=noise(size*rng.uniform(.5,1.6),v*rng.uniform(.3,1),f*rng.uniform(1-spread,1+spread),f*.6,'band',2.5,.001); i=int(t*R); out[i:i+len(g)]+=g[:len(out)-i]
    return at_(out,d)
def mix(*L):
    o=np.zeros(max(map(len,L)))
    for x in L: o[:len(x)]+=x
    return o
def air(x,wet=.16,n=.32): # a little outdoor space, soft like snow
    h=rng.uniform(-1,1,int(n*R))*np.exp(-T(n)*16); h=lfilter([.3],[1,-.7],h); h/=np.sqrt((h**2).sum()); w=fftconvolve(x,h); return mix(x,w*wet)
bell=lambda f,n,v,d=0:mix(tone(f,f,n,v,'sine',d),tone(f*2.76,f*2.75,n*.45,v*.3,'sine',d),tone(f*5.4,f*5.38,n*.22,v*.14,'sine',d))
def whoosh(p): return mix(noise(.34,1.5,420*p,2500*p,'band',1.1,.13),noise(.22,.35,3000*p,6500*p,'high',.7,.1))
def splat(p): return air(mix(noise(.2,1.1,1700*p,240,'low',1),noise(.1,.8,5200*p,1500,'band',.9),tone(175*p,50,.17,.75),grains(.34,34,.75,3600*p,.5,.02)))
def crunch(p): return air(mix(*[mix(grains(.12,22,1,2500*p,.5,i*.13),noise(.09,.5,900*p,400,'low',1,.01,i*.13),tone(120,70,.07,.25,'sine',i*.13)) for i in range(3)]),.1)
S={}
for i,p in enumerate((1,.9,1.12)): S[f'whoosh{i+1}']=(whoosh(p),.5); S[f'splat{i+1}']=(splat(p),.8); S[f'crunch{i+1}']=(crunch(p),.55)
S['heave']=(mix(noise(.55,1.6,240,1500,'band',.9,.24),tone(80,150,.45,.35,'sine',0,.2)),.6)
S['big']=(air(mix(noise(.5,1.4,1200,100,'low',1),tone(115,28,.6,1.2),noise(.25,.7,4200,800),grains(.7,80,.9,3000,.6,.04),noise(.6,.5,400,90,'low',.8,.05,.08)),.24,.5),1)
S['fort']=(air(mix(*[mix(tone(150+i*28,82,.12,.55,'sine',i*.075),noise(.12,.6,1000+i*250,350,'low',1,.004,i*.075),grains(.1,12,.6,3000,.4,i*.075)) for i in range(3)]),.12),.6)
S['block']=(air(mix(noise(.18,1,900,180,'low',1),tone(210,80,.13,.7,'tri'),grains(.25,22,.6,2600,.5,.01))),.7)
S['smash']=(air(mix(noise(.32,1.2,1900,200,'low',1),tone(170,46,.24,.8),grains(.6,70,1,2800,.6,.02),*[tone(140-i*12,70,.08,.35,'sine',.12+i*.09) for i in range(4)]),.2,.4),.9)
S['slide']=(mix(noise(.75,1.2,3200,1300,'band',1.4,.14),noise(.7,.5,7200,3800,'high',.8,.2),*[bell(1568*2**(k/12),.3,.12,.1+i*.09) for i,k in enumerate((0,4,7,12))]),.55)
S['patch']=(air(mix(*[mix(bell(f,.8,.3,i*.085),tone(f/2,f/2,.5,.12,'tri',i*.085)) for i,f in enumerate((523,659,784,1047))],grains(.5,20,.3,6000,.3,.2)),.3,.6),.6)
S['rush']=(mix(*[mix(noise(.07,.9,420,140,'band',1.3,.004,i*.075),tone(135,55,.07,.6,'sine',i*.075),grains(.06,6,.5,2800,.4,i*.075)) for i in range(7)],*[bell(3140+i%3*450,.18,.11,i*.09) for i in range(6)],noise(.6,.8,400,2600,'band',.9,.4)),.7)
S['ram']=(air(mix(tone(190,42,.28,1.1),noise(.2,1.2,1500,220,'low',1),noise(.06,.8,4200,1800),grains(.4,40,.8,3000,.5,.03)),.2,.4),.95)
S['boulder']=(mix(tone(58,96,.8,.8,'sine',0,.4),noise(.85,1.3,120,420,'low',.9,.45),grains(.8,60,.7,1500,.5)),.8)
S['ko']=(air(mix(tone(320,46,.65,.8,'tri'),noise(.65,1,1100,90,'low'),grains(.9,90,.7,2600,.6,.1),tone(70,34,.6,.7,'sine',.28),noise(.4,1,700,120,'low',.9,.02,.28)),.25,.5),.95)
S['tap']=(mix(tone(620,880,.07,.5,'tri'),noise(.02,.3,5000,3000)),.3)
S['pick']=(mix(bell(784,.22,.4),bell(1175,.3,.35,.055),noise(.03,.3,4200,2200)),.38)
S['ready']=(mix(bell(1319,.2,.25),bell(1760,.22,.2,.04)),.2)
S['no']=(mix(tone(220,150,.16,.4,'tri'),tone(110,80,.14,.3)),.32)
S['tick']=(mix(tone(1250,1100,.05,.5,'tri'),noise(.02,.4,6000,3500)),.34)
S['go']=(air(mix(*[bell(f,.9,.3,i*.05) for i,f in enumerate((523,784,1047))],*[bell(3140+i%3*520,.2,.12,.1+i*.1) for i in range(7)]),.25,.5),.5)
S['round']=(air(mix(bell(659,.5,.35),bell(988,.6,.3,.09)),.25,.4),.32)
S['wind']=(mix(noise(2.2,1.5,320,1300,'band',.9,.9),noise(2.0,.7,900,420,'band',3,.7,.2),tone(73,69,1.8,.4,'sine',.1,.5)),.7)
S['dodge']=(mix(noise(.22,1,1400,5200,'band',1.2,.08),bell(1568,.18,.12,.08)),.4)
S['win']=(air(mix(*[mix(bell(f,.7,.3,i*.12),tone(f,f,.4,.22,'tri',i*.12),tone(f/2,f/2,.35,.18,'tri',i*.12)) for i,f in enumerate((523,659,784,1047,784,1047,1319))],*[mix(bell(f,1.6,.24,.86),tone(f/2,f/2,1.4,.12,'tri',.86)) for f in(1047,1319,1568)],*[bell(3140+i%3*520,.2,.1,.9+i*.1) for i in range(9)]),.3,.7),.75)
S['lose']=(air(mix(*[mix(bell(f,.8,.26,i*.22),tone(f/2,f/2*.99,.6,.24,'tri',i*.22)) for i,f in enumerate((392,370,349,294))]),.3,.7),.55)
def save(x,f,q='6'):
    x=np.clip(x,-1,1); subprocess.run(['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(R),'-ac','1','-i','-','-c:a','libvorbis','-q:a',q,f],input=(x*32767).astype('<i2').tobytes(),check=True)
def pack(items,f,q):
    out=[np.zeros(int(.1*R))]; tab={}; n=len(out[0])
    for k,x in items:
        g=min(300,len(x)//4); x=x.copy(); x[-g:]*=np.linspace(1,0,g); tab[k]=(n/R,(n+len(x))/R); gap=np.zeros(int(.18*R)); out+=[x,gap]; n+=len(x)+len(gap)
    save(np.concatenate(out),f,q); return tab,n/R
def trim(x):
    m=np.abs(x)>.002*np.abs(x).max(); i=np.nonzero(m)[0]; return x[:i[-1]+1]
fx,n1=pack([(k,trim(x)/np.abs(x).max()*v*.95) for k,(x,v) in S.items()],'effects.ogg','6')
dec=lambda f,ch=1:np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i',f,'-f','s16le','-ar',str(R),'-ac',str(ch),'-'],capture_output=True,check=True).stdout,'<i2').astype(float)/32768
LINES='welcome r1 first ko0 ko1 ko2 dko block storm final2 win winner lose draw quiet p0 p1 p2 p5'.split(); V=[]
rms=lambda x:np.sqrt((x[np.abs(x)>.02]**2).mean())
for k in LINES: x=dec(SB+f'v/{k}.mp3'); V.append((k,np.tanh(x*(.2/rms(x))*1.05)/1.05))
vo,n2=pack(V,'announcer.ogg','6')
for k,L in(('battle',34.285714),('menu',29.090909)):
    x=dec(SB+k+'.mp3',2).reshape(-1,2)[int(.2*R):int(round((.2+L)*R))]; subprocess.run(['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(R),'-ac','2','-i','-','-c:a','libvorbis','-q:a','5',k+'.ogg'],input=(np.clip(x,-1,1)*32767).astype('<i2').tobytes(),check=True)
f=lambda t:'\n'.join(f'\t\t{k} = {{ {a:.4f}, {b:.4f} }},' for k,(a,b) in t.items())
open('../src/Sounds.luau','w').write(f'-- where each sound sits inside its file. Made by sound/sounds.py: change that, not this\nreturn {{\n\tfx = {{\n{f(fx)}\n\t}},\n\tvoice = {{\n{f(vo)}\n\t}},\n}}\n')
print(len(fx),'effects',round(n1,1),'s;',len(vo),'lines',round(n2,1),'s')
