# a horse's whinny, made from scratch: a breathy scream that climbs, shakes and falls, through moving throat resonances
import numpy as np,soundfile as sf,subprocess
from scipy.signal import lfilter,butter
sr=32000;T=1.75;n=int(sr*T);t=np.arange(n)/sr;r=np.random.default_rng(5)
f=np.interp(t,[0,.12,.32,.6,1.0,1.4,1.75],[520,880,1180,1080,800,560,330]);sh=np.interp(t,[0,.25,.45,1.2,1.75],[0,.02,.10,.15,.10]);rate=np.interp(t,[0,.5,1.75],[11,13.5,10]);vib=np.sin(2*np.pi*np.cumsum(rate)/sr)
f=f*(1+sh*vib)*(1+.012*np.convolve(r.normal(size=n),np.ones(200)/14,'same'));p=2*np.pi*np.cumsum(f)/sr
x=sum(np.sin(k*p+k*.4)*k**-.85*(f*k<sr*.45) for k in range(1,13));x=np.tanh(x*1.4);x+=.3*np.sin(p*.5)*np.interp(t,[0,.6,1.75],[.1,.5,1.2])
x+=r.normal(size=n)*np.interp(t,[0,.08,.4,1.3,1.75],[.9,.35,.22,.45,.8])*(.7+.3*vib)
def res(x,fc,bw,g):
    a=np.exp(-np.pi*bw/sr);w=2*np.pi*fc/sr;return g*lfilter([1-a],[1,-2*a*np.cos(w),a*a],x)
y=res(x,1050,260,1.2)+res(x,1900,380,1)+res(x,3100,600,.55)+.12*x
am=np.interp(t,[0,.05,.3,.9,1.45,1.75],[0,.8,1,.85,.4,0])*(1+.35*vib*np.interp(t,[0,.4,1.75],[0,.6,1]));y*=am
b,a=butter(2,[180/(sr/2),9000/(sr/2)],'band');y=lfilter(b,a,y);d=int(.031*sr);e=y.copy()
for i,g in((1,.22),(2.7,.14),(4.9,.09)):
    k=int(d*i);e[k:]+=g*y[:-k]
sf.write('x.wav',e/np.abs(e).max()*.85,sr)
subprocess.run(['ffmpeg','-y','-loglevel','error','-i','x.wav','-af','loudnorm=I=-15:TP=-1.5','-ar','32000','-ac','1','-b:a','80k','s/neigh.mp3'],check=True)
