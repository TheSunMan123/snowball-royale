import mido, subprocess, random
from mido import Message as M, MidiFile, MidiTrack, MetaMessage
random.seed(4); PPQ=480
def render(name,bpm,length,parts,gain):
    mf=MidiFile(ticks_per_beat=PPQ); ev=[]
    for ch,prog,vol,pan,rev,notes in parts:
        t0=MidiTrack(); mf.tracks.append(t0)
        if ch!=9: ev=[(0,M('program_change',channel=ch,program=prog))]
        else: ev=[(0,M('program_change',channel=9,program=48))]
        ev+= [(0,M('control_change',channel=ch,control=c,value=v)) for c,v in ((7,vol),(10,pan),(91,rev))]
        for rep in range(3):
            for (b,p,d,v) in notes:
                b+=rep*length; v=max(1,min(127,int(v+random.randint(-5,5))))
                ev+=[(int(b*PPQ),M('note_on',channel=ch,note=p,velocity=v)),(int((b+d)*PPQ),M('note_off',channel=ch,note=p))]
        if ch==parts[0][0]: t0.append(MetaMessage('set_tempo',tempo=mido.bpm2tempo(bpm)))
        ev.sort(key=lambda e:(e[0],e[1].type!='note_off')); last=0
        for t,m in ev: t0.append(m.copy(time=t-last)); last=t
    mf.save(name+'.mid'); L=length*60/bpm
    subprocess.run(['fluidsynth','-ni','-g',str(gain),'-R','1','-C','0','-r','44100','-F',name+'.wav','/usr/share/sounds/sf2/FluidR3_GM.sf2',name+'.mid'],check=True,capture_output=True)
    subprocess.run(['ffmpeg','-y','-loglevel','error','-ss',str(L),'-t',str(L+1),'-i',name+'.wav','-af','acompressor=threshold=-16dB:ratio=2.5:attack=8:release=120,volume=3dB,alimiter=limit=0.9','-b:a','96k',name+'.mp3'],check=True)
    print(name,'loop',round(L,4)); return L
# battle: Shchedryk (Leontovych, 1916), new arrangement. 3/4, 32 bars
Bb,A,G=70,69,67
def ost(bars,o=0,v=80): return [n for b in bars for n in ((b*3,Bb+o,.9,v+10),(b*3+1,A+o,.45,v-8),(b*3+1.5,Bb+o,.45,v-8),(b*3+2,G+o,.9,v))]
full=range(32); bass=[43,41,39,38]*8
cel=ost(range(0,32),12,74)
stac=ost(range(8,32),0,78)
low=[]
for b in range(4,32):
    r=bass[b]; low+= [(b*3,r,.8,96),(b*3+1,r+12,.35,70),(b*3+1.5,r,.35,74),(b*3+2,r+12,.6,80)]
vio=[]
for b in range(8,16): r=[74,72,70,69][b%4]; vio+=[(b*3,r,2.9,72),(b*3,r-4 if b%4!=3 else r-3,2.9,60)]
run=[62,64,66,67,69,70]
for b in range(16,24):
    if b%2==0: vio+=[(b*3+i*.5,run[i]+12,.45,82+i*3) for i in range(6)]
    else: vio+=[(b*3,84,1,98),(b*3+1,82,.9,90),(b*3+2,81,.9,86)]
brass=[]
for b in range(16,32):
    c=[(55,58,62),(53,57,60),(51,55,58),(50,54,57)][b%4]
    if b>=24: brass+=[(b*3,n,1.3,92) for n in c]+[(b*3+1.5,n,.4,80) for n in c]+[(b*3+2,n,.8,86) for n in c]
    else: brass+=[(b*3,n,2.7,66) for n in c]
for b in range(24,32):
    m=[79,77,75,74][b%4]; vio+=[(b*3,m,1.4,104),(b*3+1.5,m,.45,90),(b*3+2,m-2 if b%4!=3 else 78,.9,96)]
dr=[]
for b in full:
    dr+=[(b*3+i*.5,83,.2,(74 if i%2==0 else 48)) for i in range(6)]
    if b>=4: dr+=[(b*3,36,.3,112),(b*3+1.5,36,.3,84 if b>=16 else 60)]
    if b>=8: dr+=[(b*3+2,38,.2,64),(b*3+2.5,38,.2,46)]
    if b>=16: dr+=[(b*3+1,38,.2,58)]
    if b%8==7: dr+=[(b*3+1+i*.25,38,.2,52+i*8) for i in range(8)]
    if b%8==0 and b: dr+=[(b*3,49,2,96)]
tim=[(b*3+o,bass[b] if bass[b]>38 else 38,.6,v) for b in range(8,32) for o,v in ((0,104),(2,70),(2.5,80))]
bell=[(b*3,[67,65,63,62][b%4]+12,2.8,88) for b in range(0,32,1) if b%2==0]
B=render('battle',168,96,[(0,8,104,76,70,cel),(1,48,92,40,60,vio),(2,45,104,52,50,stac),(3,43,112,64,40,low),(4,61,84,86,55,brass),(5,47,108,64,55,tim),(6,14,86,64,80,bell),(9,0,100,64,40,dr)],.55)
# menu: Deck the Halls (trad. Welsh), relaxed, 4/4, 16 bars
D=[(0,72,1.5),(1.5,70,.5),(2,69,1),(3,67,1),(4,65,1),(5,67,1),(6,69,1),(7,65,1),(8,67,.5),(8.5,69,.5),(9,70,.5),(9.5,67,.5),(10,69,1.5),(11.5,67,.5),(12,65,1),(13,64,1),(14,65,2)]
E=[(0,67,1.5),(1.5,69,.5),(2,70,1),(3,67,1),(4,69,1.5),(5.5,70,.5),(6,72,1),(7,67,1),(8,69,.5),(8.5,71,.5),(9,72,1),(10,74,.5),(10.5,76,.5),(11,77,1),(12,76,1),(13,74,1),(14,72,2)]
F=D[:8]+[(8,74,.5),(8.5,74,.5),(9,74,.5),(9.5,74,.5),(10,72,1.5),(11.5,70,.5),(12,69,1),(13,67,1),(14,65,2)]
mel=[(o+b,p,d*.95,84) for o,s in ((0,D),(16,D),(32,E),(48,F)) for b,p,d in s]
h1=['F','F','F','F','C','F','C','F']; h2=['C','C','F','C','F','F','C','C']; h3=['F','F','F','F','Bb','F','C','F']
ch=h1+h1+h2+h3; V={'F':(53,57,60,41),'C':(52,55,60,36),'Bb':(53,58,62,46)}
piz=[];bs=[];pad=[]
for i,c in enumerate(ch):
    a,b,d,r=V[c]; t=i*2; bs+=[(t,r,.8,92),(t+1,r+7 if c!='Bb' else r-5,.6,70)]; piz+=[(t+.5,n+12,.3,66) for n in (a,b,d)]+[(t+1.5,n+12,.3,60) for n in (a,b,d)]
    if i>=8: pad+=[(t,n,1.95,54) for n in (a,b,d)]
dm=[(i*.5,83,.2,60 if i%2 else 40) for i in range(128)]+[(i*2,36,.2,70) for i in range(32)]+[(i*2+1,39 if i>=16 else 37,.2,42) for i in range(8,32)]
glk=[(b,p+12,d,58) for b,p,d,v in mel if b>=32]
Mn=render('menu',132,64,[(0,10,110,70,75,mel),(1,45,100,44,55,piz),(2,32,110,64,20,bs),(3,48,76,64,70,pad),(4,9,84,84,75,glk),(9,0,92,64,45,dm)],.6)
