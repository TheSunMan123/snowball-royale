# reads the ids of imported models out of a place saved as .rbxlx. python3 -I read_ids.py place.rbxlx
import sys,json,os,xml.etree.ElementTree as E
H=os.path.dirname(os.path.abspath(__file__))+'/'; I=json.load(open(H+'cast_info.json'))['mesh']; O=json.load(open(H+'roblox_ids.json')); P={}; n=0; tex={}
for it in E.parse(sys.argv[1]).getroot().iter('Item'):
    if it.get('class')!='MeshPart': continue
    q={p.get('name'):p for p in it.find('Properties')}; g=lambda k:''.join(q[k].itertext()).strip() if k in q else ''
    k=g('Name'); t=g('TextureContent') or g('TextureID'); m=g('MeshContent') or g('MeshId')
    if k.startswith('paint_'): P[k[-1]]=t; continue
    if k not in I or any('8462917575' in x for x in(t,)): continue  # the first four, imported earlier, are replaced by the versions with player colours
    s=[float(x) for x in g('InitialSize').split()]
    if max(abs(a-b) for a,b in zip(s,I[k]['s']))>.004: print('size?',k,s,I[k]['s']); continue
    O[k]={'mesh':m,'tex':t,'size':s,'at':I[k]['c'],**({'glow':I[k]['glow']} if 'glow' in I[k] else {})}; n+=1; tex[t]=tex.get(t,0)+1
print(n,'of',len(I),'missing',[k for k in I if k not in O or O[k]['size']!=O[k]['size']][:9],tex,P)
json.dump(O,open(H+'roblox_ids.json','w'),indent=0); base=max((t for t in tex if t),key=lambda t:tex[t]); json.dump({'0':base,**P},open(H+'paint_ids.json','w'))
