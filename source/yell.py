# the King's shout, "Kneel!": a real sounding voice first (its own pitch curve, a longer vowel, a bigger throat, breath and rasp), then a stone hall around it.
# python3 yell.py tries takes, keeps the one that is heard as "kneel" most often, and writes s/kneel.mp3
import sherpa_onnx as so, soundfile as sf, numpy as np, subprocess, sys, parselmouth as pm
from parselmouth.praat import call
from scipy.signal import butter,sosfilt,fftconvolve,resample_poly
D='../kok/kokoro-multi-lang-v1_0/'; W='../sherpa-onnx-whisper-base.en/base.en-'; R=44100
t=so.OfflineTts(so.OfflineTtsConfig(model=so.OfflineTtsModelConfig(kokoro=so.OfflineTtsKokoroModelConfig(model=D+'model.onnx',voices=D+'voices.bin',tokens=D+'tokens.txt',data_dir=D+'espeak-ng-data',dict_dir=D+'dict',lexicon='../lex-us.txt'),num_threads=2),max_num_sentences=1))
w=so.OfflineRecognizer.from_whisper(encoder=W+'encoder.int8.onnx',decoder=W+'decoder.int8.onnx',tokens=W+'tokens.txt',num_threads=2)
bp=lambda x,a,b,o=2:sosfilt(butter(o,[a,b],'band',fs=R,output='sos'),x)
rng=np.random.default_rng(7)
def smooth(n,hz): k=max(1,int(R/hz)); return np.convolve(rng.standard_normal(n+k),np.hanning(k)/np.sqrt((np.hanning(k)**2).sum()),'same')[:n]
def make(sid,speed,top,low,throat,stretch,out):
    a=t.generate('Kneel!',sid=sid,speed=speed); x=np.array(a.samples,float); i=np.where(abs(x)>.012)[0]; x=x[max(0,i[0]-600):i[-1]+2400]
    s=pm.Sound(x/abs(x).max()*.9,a.sample_rate); s=call(s,'Change gender',70,400,throat,0,1,1); T=s.duration
    m=call(s,'To Manipulation',.01,60,400); p=call('Create PitchTier','p',0,T)
    # a shout jumps up fast, holds with a little unsteadiness, then drops away
    for u in np.linspace(0,1,40):
        f=np.interp(u,[0,.14,.3,.52,.8,1],[low*1.2,top*.95,top*1.06,top*.9,top*.7,low]); call(p,'Add point',u*T,f*(1+.012*np.sin(u*T*2*np.pi*5.3)*(u>.35)+rng.normal(0,.007)))
    d=call('Create DurationTier','d',0,T)
    for u,k in((0,1),(.2,1),(.32,stretch),(.62,stretch),(.78,1.05),(1,1)): call(d,'Add point',u*T,k)
    call([p,m],'Replace pitch tier'); call([d,m],'Replace duration tier'); s=call(m,'Get resynthesis (overlap-add)'); v=resample_poly(s.values[0],R,int(s.sampling_frequency)); v/=abs(v).max()
    n=len(v); e=np.sqrt(np.convolve(v*v,np.hanning(1400)/700,'same')); u=np.linspace(0,1,n)
    # rasp: uneven roughness from the throat, strongest mid shout, and air pushed out with it
    rough=1+.3*np.clip(smooth(n,75),-1.6,1.6)*np.interp(u,[0,.2,.45,1],[0,.7,1,.5]); air=bp(rng.standard_normal(n),900,5200)*e*(.1+.1*u)
    y=v*rough+air; y+=.75*bp(y,60,170)+.3*bp(y,2000,3600); y=np.tanh(1.5*y)/np.tanh(1.5)
    # the hall: a tail of thousands of tiny echoes, darker as it dies
    N=int(1.5*R); h=rng.standard_normal(N); q=np.arange(N)/R; ir=.6*bp(h,90,3200)*np.exp(-q*4.6)+.4*bp(h,90,900)*np.exp(-q*2.9); ir[:int(.018*R)]=0; ir/=np.sqrt((ir**2).sum())
    z=np.concatenate([y,np.zeros(N-1)]); z+=.2*fftconvolve(y,ir)[:len(z)]; z*=np.interp(np.arange(len(z)),[0,len(z)-R*.4,len(z)],[1,1,0]); z*=.92/abs(z).max()
    sf.write('/tmp/kv/y.wav',z,R); subprocess.run(['ffmpeg','-y','-loglevel','error','-i','/tmp/kv/y.wav','-af','loudnorm=I=-11:TP=-1','-ar','32000','-ac','1','-b:a','96k',out],check=True); return n/R
def hear(f):
    a=np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i',f,'-f','f32le','-ac','1','-ar','16000','-'],capture_output=True).stdout,np.float32); o=[]
    for pad in(0,3000,6000,9000): s=w.create_stream(); s.accept_waveform(16000,np.concatenate([np.zeros(pad,np.float32),a])); w.decode_stream(s); o.append(s.result.text.strip()[:14])
    return sum(x.split(' ')[0].strip('.!,').lower() in('neil','kneel','neal','kneels') for x in o),o
if __name__=='__main__':
    best=(-1,)
    for k,(sid,sp,th,top) in enumerate([(18,.75,.8,98),(18,.75,.78,94),(18,.75,.8,92),(18,.75,.81,98),(18,.7,.8,96),(18,.75,.79,98),(18,.75,.8,95),(18,.8,.8,96),(14,.85,.8,98),(14,.85,.79,94),(14,.85,.8,98),(14,.8,.8,96)]):
        f=f'/tmp/kv/y{k}.mp3'; L=make(sid,sp,top,top*.58,th,1.45,f); c,o=hear(f); print(k,sid,sp,th,top,round(L,2),c,o,flush=True)
        if c>best[0]: best=(c,f)
    print(best); subprocess.run(['cp',best[1],'s/kneel.mp3'])
