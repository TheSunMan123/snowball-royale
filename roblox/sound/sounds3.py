# the last announcer lines: presents, giants and mirrors. python3 sounds3.py
import os
HERE=os.path.dirname(os.path.abspath(__file__))+'/'; os.chdir(HERE); s=open('sounds2.py').read(); exec(s[s.index('import json'):s.index("W=json")])
V=[]
for k in 'giant mirror cocoa pile getmirror getblizzard blizzard bump dig'.split(): x=dec(SB+f'v/{k}.mp3'); V.append((k,np.tanh(x*(.2/rms(x))*1.05)/1.05))
vo,n=pack(V,'announcer3.ogg','6'); print(len(vo),round(n,1)); p='../src/Sounds.luau'; s=open(p).read()
if 'voice3' in s: s=s[:s.index('\tvoice3')]+'}\n'
open(p,'w').write(s.rstrip()[:-1]+'\tvoice3 = {\n'+''.join(f'\t\t{k} = {{ {a:.4f}, {b:.4f} }},\n' for k,(a,b) in vo.items())+'\t},\n}\n')
