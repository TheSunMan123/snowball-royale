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
open(H+'src/Models.luau','w').write('-- where the middle of every model sits, and its size. Made by build.py from models/roblox_ids.json\nreturn {\n'+''.join(f'\t{n} = {{ at = Vector3.new({", ".join(map(str,m["at"]))}), size = Vector3.new({", ".join(map(str,m["size"]))}) }},\n' for n,m in IDS.items())+'}\n')
assert ']]>' not in ''.join(S(f) for f in('Rules','Shapes','World','Avatar','Models','Sounds','Audio','Server.server','Client.client'))
x='<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" version="4">\n'
x+=item('Workspace','Workspace','<bool name="StreamingEnabled">false</bool>')
x+=item('Lighting','Lighting','<token name="Technology">4</token>')
x+=item('Players','Players','<bool name="CharacterAutoLoads">false</bool><int name="MaxPlayersInternal">8</int>')
x+=item('ReplicatedStorage','ReplicatedStorage','',item('Folder','Shared','',''.join(item('ModuleScript',f,src(f)) for f in('Rules','Shapes','World','Avatar','Models','Sounds','Audio')))+item('Folder','Meshes','',''.join(mesh(n,m) for n,m in IDS.items()))+item('Folder','SoundIds','',''.join(item('StringValue',k,f'<string name="Value">rbxassetid://{v}</string>') for k,v in SND.items())))
x+=item('ServerScriptService','ServerScriptService','',item('Script','Server',src('Server.server')))
x+=item('StarterPlayer','StarterPlayer','',item('StarterPlayerScripts','StarterPlayerScripts','',item('LocalScript','Client',src('Client.client'))))
x+='</roblox>'
os.makedirs(H+'out',exist_ok=True); open(H+'out/Snowball Royale.rbxlx','w').write(x); print(len(x)//1024,'KB')
