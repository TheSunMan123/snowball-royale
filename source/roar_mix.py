# Frostfang's voice, mixed from public domain (CC0) recordings: bulls by felix.blume, pig by TheAcidRomance, cat by Zabuhailo, dogs by polipa, wind by klangfabrik
import numpy as np,soundfile as sf,subprocess
from scipy.signal import butter,sosfiltfilt,fftconvolve,resample_poly
from fractions import Fraction
SR=44100;rng=np.random.default_rng(5)
def load(f,a,b):
    x,_=sf.read(f);x=x[int(a*SR):int(b*SR)].astype(float);n=int(.012*SR);x[:n]*=np.linspace(0,1,n);x[-n:]*=np.linspace(1,0,n);return x/np.abs(x).max()
def slow(x,r):           # r<1: slower and deeper, like running the tape at reduced speed
    f=Fraction(1/r).limit_denominator(60);return resample_poly(x,f.numerator,f.denominator)
def glide(x,r0,r1):      # speed changes along the way, for a pitch that rises then falls
    n=len(x);T=int(n/((r0+r1)/2));r=np.linspace(r0,r1,T);p=np.cumsum(r);return np.interp(p[p<n-1],np.arange(n),x)
def band(x,lo,hi):return sosfiltfilt(butter(3,[lo,hi],'band',fs=SR,output='sos'),x)
def low(x,f):return sosfiltfilt(butter(3,f,'low',fs=SR,output='sos'),x)
def high(x,f):return sosfiltfilt(butter(3,f,'high',fs=SR,output='sos'),x)
def lev(x,win=.05):      # evens out the loudness so layers sit together
    e=np.sqrt(low(x**2,1/win/2).clip(1e-6));return x/(e+.08*e.max())
def fit(x,n,at=0):
    o=np.zeros(n);a=int(at*SR);x=x[:max(0,n-a)];o[a:a+len(x)]=x;return o
def env(n,pts):t=np.arange(n)/SR;return np.interp(t,[p[0] for p in pts],[p[1] for p in pts])
def rough(n,f,d):        # throat flutter: irregular pulses a few dozen times a second
    ph=np.cumsum(f*(1+.35*low(rng.standard_normal(n),6)*18))/SR;return 1-d+d*(.5+.5*np.sin(2*np.pi*ph))**1.6
def hall(x,mix,T=2.2):   # echo off a mountain valley
    n=int(T*SR);t=np.arange(n)/SR;ir=rng.standard_normal(n)*np.exp(-t*3.1);ir=low(ir,2600);ir[:int(.035*SR)]=0
    for d,g in[(.17,.5),(.31,.34),(.52,.2)]:ir[int(d*SR)]+=g*40
    ir/=np.sqrt((ir**2).sum());w=fftconvolve(x,ir)[:len(x)+n];y=np.zeros(len(w));y[:len(x)]=x;return y+mix*w
def out(name,x,tail=.35,lufs=-12,br='80k'):
    e=np.abs(x);k=np.nonzero(e>e.max()*.012)[0][-1];x=x[:k+1];n=min(len(x),int(tail*SR));x[-n:]*=np.linspace(1,0,n)**1.5;x=high(x,45);x=x-.62*low(x,150)+.55*band(x,260,1300);x/=np.abs(x).max();sf.write(name+'.wav',x*.9,SR)
    subprocess.run(['ffmpeg','-y','-loglevel','error','-i',name+'.wav','-af',f'loudnorm=I={lufs}:TP=-1.2:LRA=11','-ar','32000','-ac','1','-b:a',br,name+'.mp3'],check=True);print(name,round(len(x)/SR,2),'s')
bull=load('1-202111-A-3.wav',.55,2.0);bull2=load('1-202111-A-3.wav',2.98,4.35);pig=load('1-260640-C-2.wav',.55,2.62);pigA=load('1-260640-A-2.wav',.02,1.98);cat=load('3-146972-A-5.wav',.12,3.3);dog=load('2-117271-A-0.wav',3.35,4.98);wind=load('3-117504-A-16.wav',.1,4.9);grunt=load('2-158746-A-2.wav',0,2.0)
wn=lambda n:rng.standard_normal(n)
def body(n,E,seed=0):return np.tanh(E*1.0)
# ---- the big roar: a rattling growl that opens into a full-throated bellow, then falls away down the valley
n=int(3.1*SR);A=env(n,[(0,0),(.1,.5),(.34,.62),(.55,1),(1.55,1),(2.2,.62),(3.0,0)])
l1=fit(lev(glide(bull,.5,.4)),n,.12)*env(n,[(0,.5),(.5,1),(2.4,.9),(3.1,.2)])
l2=fit(lev(glide(pig,.5,.35)),n,.34)*env(n,[(.3,0),(.62,1),(1.6,.9),(2.6,.1)])
l3=fit(lev(glide(cat,.66,.45)),n,.3)*env(n,[(.3,0),(.6,.8),(1.8,.6),(2.8,0)])
l4=fit(lev(slow(grunt,.62)),n,0)*env(n,[(0,1),(.5,.7),(.9,.25),(2,.4),(3,.3)])
sub=np.sin(2*np.pi*np.cumsum(env(n,[(0,58),(.55,82),(1.6,70),(3,44)]))/SR);air=band(wn(n),900,5200)
x=(1.15*low(l1,2600)+.6*band(l2,220,3600)+.42*band(l3,500,6500)+.7*band(l4,120,2200))*rough(n,31,.42)+.28*sub+.24*air*A
x=np.tanh(1.25*x*A/np.sqrt((x**2).mean())*.75);x=x+.45*band(x,350,1500);out('droar',hall(x,.2))
# ---- a short growl for attacks
n=int(1.5*SR);A=env(n,[(0,0),(.07,.8),(.3,1),(.8,.8),(1.45,0)])
x=(1.0*low(fit(lev(glide(bull2,.62,.5)),n),2400)+.75*band(fit(lev(slow(grunt,.55)),n),120,2600)+.5*band(fit(lev(glide(pigA,.55,.42)),n,.05),250,3600))*rough(n,27,.6)+.2*np.sin(2*np.pi*np.cumsum(env(n,[(0,70),(1.5,46)]))/SR)
x=np.tanh(1.3*x*A/np.sqrt((x**2).mean())*.8);x+=.4*band(x,300,1400);out('dgrowl',hall(x,.13,1.2),lufs=-13)
# ---- hurt: a higher shriek that breaks and drops
n=int(1.9*SR);A=env(n,[(0,0),(.04,1),(.7,.95),(1.2,.6),(1.85,0)])
x=.95*band(fit(lev(glide(pig,.95,.5)),n),300,6000)+.6*band(fit(lev(glide(cat,1.0,.55)),n),500,7000)+.8*low(fit(lev(glide(bull,.8,.5)),n,.05),2200)
x=np.tanh(1.2*x*rough(n,36,.3)*A/np.sqrt((x**2).mean())*.8);x+=.3*band(x,500,1800);out('dhurt',hall(x,.18,1.8),lufs=-13)
# ---- ice breath: a roar behind a freezing rush of air
n=int(2.0*SR);A=env(n,[(0,0),(.12,1),(1.15,1),(1.95,0)]);w=lev(fit(wind,n));gust=band(wn(n),1800,9000)*(1+.5*low(wn(n),9)*20)
x=(.7*low(fit(lev(glide(bull2,.52,.42)),n),1800)+.5*band(fit(lev(glide(pig,.5,.4)),n),220,2600))*rough(n,30,.4)+.55*band(w,250,6000)+.5*gust*env(n,[(0,.4),(.3,1),(1.2,.8),(2,.2)])
x=np.tanh(1.1*x*A/np.sqrt((x**2).mean())*.8);out('dbreath',hall(x,.12,1.3),lufs=-13)
# ---- one beat of the great wings: a soft thump of air and a rustle of skin
n=int(.62*SR);A=env(n,[(0,0),(.09,.55),(.17,1),(.3,.4),(.6,0)]);p=low(wn(n),240)*7*A**1.5+band(wn(n),350,1500)*.8*A+band(wn(n),1800,5200)*.18*env(n,[(0,.2),(.12,1),(.35,.2),(.6,0)])
out('dflap',np.tanh(p*1.4),tail=.15,lufs=-20,br='56k')
