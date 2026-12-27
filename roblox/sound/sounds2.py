# the second batch: the web game's own effects note for note, with a little outdoor space added, the recorded beasts, and the rest of the announcer. python3 sounds2.py
import json,os
HERE=os.path.dirname(os.path.abspath(__file__))+'/'; os.chdir(HERE); src=open('sounds.py').read(); exec(src[:src.index("S={}\n")]); exec(src[src.index('def save('):src.index('fx,n1=')]); exec(src[src.index('dec=lambda'):src.index('LINES=')]); exec("rms=lambda x:np.sqrt((x[np.abs(x)>.02]**2).mean())")
W=json.load(open('web_fx.json')); KIND={'bandpass':'band','lowpass':'low','highpass':'high'}
def play(ev):
    L=[]
    for e in ev:
        if e[0]=='t': _,t,f,f2,n,v,k=e; L.append(tone(max(f,1),max(f2,1),n,v,{'sine':'sine','triangle':'tri'}.get(k,'saw')*1,t)*(.8 if k in('sawtooth','square') else 1))
        elif e[0]=='n': _,t,n,v,f1,f2,k,Q,at=e; L.append(noise(n,v*1.25,f1,f2,KIND[k],Q,at,t))
        else: _,t,k,v=e; L.append(at_(dec(SB+f's/{k}.mp3')*v,t))
    return mix(*L)
USE=dict(draw=.6,slash=.7,sheath=.6,clang=.6,chain=.55,bell=.85,bgrowl=.75,cock=.6,blast=.95,thunder=.9,thunder2=1,zap=.6,rumble=.8,hoot=.55,hooves=.7,charge=.6,shatter=.75,ice=.5,bite=.8,bells=.4,gallop=.55,hoist=.45,fall=.4,coal=.9,miracle=.6,heal2=.5,gift=.55,drop=.4,frost=.6,pop=.5,hammer=1,headoff=.7,pay=.6,screech=.6,twang=.6,whip=.7,calm=.45,lose=.5,roar=1,bear=1,neigh=.9,kneelyell=1)
def trim(x): m=np.abs(x)>.002*np.abs(x).max(); return x[:np.nonzero(m)[0][-1]+1]
S=[]
for k,v in USE.items():
    x=play(W[k]); dry=k in('roar','bear','neigh','kneelyell'); x=x if dry else air(x,.14,.4); x=trim(x); S.append((k,x/np.abs(x).max()*v*.95))
fx,n1=pack(S,'effects2.ogg','6')
LINES='tko gift miracle rival shogunin nickin boss horsein stormin kingin feud crown headoff p3 p4 p6 p7 p8 p9 p11 p12 p13 p19 p22 p23 p24 p25 p26 p37 teamup twin tlose tslam trest tguard tfeast angry rage bwin blose'.split(); V=[]
for k in LINES: x=dec(SB+f'v/{k}.mp3'); V.append((k,np.tanh(x*(.2/rms(x))*1.05)/1.05))
vo,n2=pack(V,'announcer2.ogg','6'); print(len(fx),round(n1,1),len(vo),round(n2,1))
f=lambda t:'\n'.join(f'\t\t{k} = {{ {a:.4f}, {b:.4f} }},' for k,(a,b) in t.items())
p='../src/Sounds.luau'; s=open(p).read()
if 'fx2' in s: s=s[:s.index('\tfx2')]+'}\n'
s=s.rstrip(); assert s.endswith('}'); open(p,'w').write(s[:-1]+f'\tfx2 = {{\n{f(fx)}\n\t}},\n\tvoice2 = {{\n{f(vo)}\n\t}},\n}}\n')
