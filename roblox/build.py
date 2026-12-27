# puts the scripts into one Roblox place file. python3 build.py
import re,os
H=os.path.dirname(os.path.abspath(__file__))+'/'
S=lambda f:open(H+'src/'+f+'.luau').read()
n=[0]
def item(cls,name,props='',kids=''):
    n[0]+=1; return f'<Item class="{cls}" referent="R{n[0]}"><Properties><string name="Name">{name}</string>{props}</Properties>{kids}</Item>\n'
src=lambda f:f'<ProtectedString name="Source"><![CDATA[{S(f)}]]></ProtectedString>'
assert ']]>' not in ''.join(S(f) for f in('Rules','Shapes','World','Avatar','Server.server','Client.client'))
x='<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" version="4">\n'
x+=item('Workspace','Workspace','<bool name="StreamingEnabled">false</bool>')
x+=item('Lighting','Lighting','<token name="Technology">4</token>')
x+=item('Players','Players','<bool name="CharacterAutoLoads">false</bool><int name="MaxPlayersInternal">8</int>')
x+=item('ReplicatedStorage','ReplicatedStorage','',item('Folder','Shared','',''.join(item('ModuleScript',f,src(f)) for f in('Rules','Shapes','World','Avatar'))))
x+=item('ServerScriptService','ServerScriptService','',item('Script','Server',src('Server.server')))
x+=item('StarterPlayer','StarterPlayer','',item('StarterPlayerScripts','StarterPlayerScripts','',item('LocalScript','Client',src('Client.client'))))
x+='</roblox>'
os.makedirs(H+'out',exist_ok=True); open(H+'out/Snowball Royale.rbxlx','w').write(x); print(len(x)//1024,'KB')
