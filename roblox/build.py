# puts the scripts into one Roblox place file. python3 build.py
import re,os,json
H=os.path.dirname(os.path.abspath(__file__))+'/'
S=lambda f:open(H+'src/'+f+'.luau').read()
n=[0]
def item(cls,name,props='',kids=''):
    n[0]+=1; return f'<Item class="{cls}" referent="R{n[0]}"><Properties><string name="Name">{name}</string>{props}</Properties>{kids}</Item>\n'
src=lambda f:f'<ProtectedString name="Source"><![CDATA[{S(f)}]]></ProtectedString>'
J=lambda f:json.load(open(H+f))
IDS,SND=J('models/roblox_ids.json'),J('sound/roblox_ids.json')
v3=lambda n,v:f'<Vector3 name="{n}">'+''.join(f'<{a}>{b}</{a}>' for a,b in zip('XYZ',v))+'</Vector3>'
def mesh(n,m): return item('MeshPart',n,v3('InitialSize',m['size'])+v3('size',[c*3 for c in m['size']])+f'<Content name="MeshContent"><uri>{m["mesh"]}</uri></Content><Content name="TextureContent"><uri>{m["tex"]}</uri></Content><token name="RenderFidelity">0</token><bool name="Anchored">true</bool><bool name="CanCollide">false</bool><bool name="CanQuery">false</bool><bool name="CanTouch">false</bool><token name="Material">272</token>')
open(H+'src/Models.luau','w').write('-- where the middle of every model sits, and its size. Made by build.py from models/roblox_ids.json\nreturn {\n'+''.join(f'\t{n} = {{ at = Vector3.new({", ".join(map(str,m["at"]))}), size = Vector3.new({", ".join(map(str,m["size"]))}){", glow = "+chr(34)+m["glow"]+chr(34) if "glow" in m else ""} }},\n' for n,m in IDS.items())+'}\n')
CI,RE_,PA=J('models/cast_info.json'),J('models/rest.json'),J('models/paint_ids.json')
NAMES={0:'pip',1:'frosty',2:'rudy',5:'bjorn',3:'jingle',4:'nick',6:'ginger',7:'yuki',9:'mochi',11:'hoot',25:'lumi',26:'murray',13:'sammy',23:'hunter',24:'greg',12:'shogun',19:'horseman',22:'mjolnir',37:'king',8:'krampus'}
vv=lambda v:f'Vector3.new({", ".join(map(str,v))})'
def cast():
    o='-- which pieces make up each character, and where they bend. Made by build.py\nlocal C = { names = {}, cast = {} }\n'
    for c,n in NAMES.items():
        I=CI[n]; P=I['piv']; r=RE_.get(str(c)); kp=I['kp']; o+=f'C.names[{c}] = "{n}"\nC.cast.{n} = {{ head = {vv(P["head"])}, armR = {vv(P["armR"])}, armL = {vv(P["armL"])}, kp = "{kp}", pum = {str("pum" in P).lower()}'
        if r and r['kat']: a=r['katR'] if kp=='armR' else r['kat']; o+=f', rest = {{ {", ".join(map(str,a[0]+a[1]))} }}'
        o+=', pieces = { '+', '.join('{ "%s", "%s" }'%(k,k[len(n)+1:].split('_glow')[0]) for k in IDS if k.startswith(n+'_'))+' } }\n'
    return o+'return C\n'
open(H+'src/Cast.luau','w').write(cast())
assert not any(']]>' in S(f) for f in ('World','Models','Sounds','Audio','Engine','Stage','Avatar','Cast','Show','UI','Icons','Goals','Menu','Clips','Save','Server.server','Client.client'))
TOUR=open(H+'tests/Tour.server.luau').read().replace('--PLAN',os.environ.get('TOUR',''))
x='<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" version="4">\n'
x+=item('Workspace','Workspace','<bool name="StreamingEnabled">false</bool>')
x+=item('Lighting','Lighting','<token name="Technology">4</token>')
x+=item('Players','Players','<bool name="CharacterAutoLoads">false</bool><int name="MaxPlayersInternal">8</int>')
x+=item('ReplicatedStorage','ReplicatedStorage','',item('Folder','Shared','',''.join(item('ModuleScript',f,src(f)) for f in('Engine','World','Stage','Avatar','Models','Cast','Show','UI','Icons','Goals','Menu','Clips','Sounds','Audio')))+item('Folder','Meshes','',''.join(mesh(n,m) for n,m in IDS.items()))+item('Folder','Paints','',''.join(item('StringValue',k,f'<string name="Value">{v}</string>') for k,v in PA.items()))+item('Folder','Sheets','',''.join(item('StringValue',k,f'<string name="Value">rbxassetid://{v}</string>') for k,v in J('models/sheet_ids.json').items()))+item('Folder','SoundIds','',''.join(item('StringValue',k,f'<string name="Value">rbxassetid://{v}</string>') for k,v in SND.items())))
x+=item('ServerScriptService','ServerScriptService','',item('Script','Server',(src('Server.server') if not os.environ.get('TOUR') else f'<ProtectedString name="Source"><![CDATA[{TOUR}]]></ProtectedString>'))+item('ModuleScript','Save',src('Save')))
x+=item('StarterGui','StarterGui','<token name="ScreenOrientation">2</token>')
x+=item('StarterPlayer','StarterPlayer','',item('StarterPlayerScripts','StarterPlayerScripts','',item('LocalScript','Client',src('Client.client'))))
x+=item('TextChatService','TextChatService','<bool name="CreateDefaultCommands">false</bool>')
x+='</roblox>'
os.makedirs(H+'out',exist_ok=True); open(H+('out/Tour.rbxlx' if os.environ.get('TOUR') else 'out/Snowball Royale.rbxlx'),'w').write(x); print(len(x)//1024,'KB')
