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
# Hollow Woods: God Rest Ye Merry, Gentlemen (traditional English), new spooky arrangement. E minor, 4/4, 20 bars
import sys
A1=[(-1,64,1),(0,64,1),(1,71,1),(2,71,1),(3,69,1),(4,67,1),(5,66,1),(6,64,1),(7,62,1),(8,64,1),(9,66,1),(10,67,1),(11,69,1),(12,71,2.8)]
B1=[(31,71,1),(32,72,1),(33,69,1),(34,71,1),(35,72,1),(36,74,1),(37,76,1),(38,71,1),(39,69,1),(40,67,1),(41,64,1),(42,66,1),(43,67,1),(44,69,2),(46,67,1),(47,69,1),(48,71,2),(50,72,1),(51,71,1),(52,71,1),(53,69,1),(54,67,1),(55,66,1),(56,64,2),(58,67,.5),(58.5,66,.5),(59,64,1),(60,69,2),(62,67,1),(63,69,1),(64,71,1),(65,72,1),(66,74,1),(67,76,1),(68,71,1),(69,69,1),(70,67,1),(71,66,1),(72,64,4.5)]
wrap=lambda L:[((b+80)%80,p,d,v) for b,p,d,v in L]
box=wrap([(b,p+12,d*.95,82) for b,p,d in A1]+[(b+16,p+12,d*.95,80) for b,p,d in A1]+[(b,p+12,d*.95,60) for b,p,d in B1])
cla=wrap([(b+16,p,d*.92,64) for b,p,d in A1]+[(b,p,d*.94,82) for b,p,d in B1])
C={'Em':(52,55,59,40),'C':(52,55,60,36),'Am':(52,57,60,45),'B':(51,54,59,47),'G':(50,55,59,43),'D':(50,54,57,38)}
P=['Em','C','Am','B','Em','C','Am','B','Am','G','Em','D','G','B','Em','Am','G','B','Em','B']
cb=[];piz=[];cho=[];tre=[];tick=[];cel=[]
for i,c in enumerate(P):
    a,b,d,r=C[c];t=i*4
    cb+=[(t,r,.9,96),(t+2,r+(7 if r<45 else -5),.8,74)]+([(t+3.5,r,.4,60)] if i%2 else [])
    piz+=[(t+k,n+12,.25,64) for k in(1,3) for n in(a,b,d)]+[(t+1.5,d+12,.2,44),(t+3.5,b+12,.2,40)]
    if i>=4: cho+=[(t,n+12,3.9,50 if i<8 else 62) for n in(a,b,d)]
    if i>=8: tre+=[(t,n,3.9,56) for n in(a,d)]
    cel+=[(t+k*.5,[a,b,d,b+12,d+12,b+12,d,b][k]+24,.4,34) for k in range(8)] if i>=8 else []
    tick+=[(t+k,76,.1,46 if k%2==0 else 30) for k in range(4)]+[(t+k*.5,82,.1,26 if k%2 else 38) for k in range(8)]
    if i>=8: tick+=[(t,36,.3,86),(t+2.5,36,.3,54)]
    if i%4==3: tick+=[(t+2+k*.5,45-k,.3,58+k*7) for k in range(4)]
bell=[(b,p,3.6,70) for b,p in((0,52),(16,52),(32,57),(48,55),(64,55),(72,52))]
Wn=render('woods',126,80,[(0,10,112,64,86,box),(1,71,84,46,80,cla),(2,45,96,52,60,piz),(3,43,112,64,40,cb),(4,52,62,80,96,cho),(5,44,58,36,90,tre),(6,8,54,92,90,cel),(7,14,72,64,100,bell),(9,0,86,64,60,tick)],.62)
