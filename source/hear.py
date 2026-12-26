import sherpa_onnx as so, subprocess, numpy as np, re, glob, difflib
W='../sherpa-onnx-whisper-base.en/base.en-'
r=so.OfflineRecognizer.from_whisper(encoder=W+'encoder.int8.onnx',decoder=W+'decoder.int8.onnx',tokens=W+'tokens.txt',num_threads=2)
src=open('say.py').read(); L=eval(src[src.index('L={')+2:src.index('have=')])
n=lambda s:re.sub(r"[^a-z0-9 ]","",s.lower()).split()
for f in sorted(glob.glob('v/*.mp3')):
    a=np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i',f,'-f','f32le','-ac','1','-ar','16000','-'],capture_output=True).stdout,np.float32)
    s=r.create_stream(); s.accept_waveform(16000,a); r.decode_stream(s); t=s.result.text
    k=f[2:-4]; q=difflib.SequenceMatcher(None,n(L[k]),n(t)).ratio()
    if q<.93 or k=='end': print(f'{q:.2f} {len(a)/16000:.1f}s',f,t)
