# finishes the web game's characters in Blender: joins, trims, soft shadows, one paint picture per player colour. python3 cast.py -> cast1.glb.., paint_*.png, cast_info.json
import bpy,json,math,sys,os,time
import numpy as np
from mathutils import Vector as V
HERE=os.path.dirname(os.path.abspath(__file__))+'/'; os.chdir(HERE); PIC=os.environ.get('PIC','/tmp/')
W=json.load(open('web.json')); REST=json.load(open('rest.json')); # weapons are kept around their own grip, at the size they're held
for c,r in REST.items():
    if r['kat']:
        for k,o in W[c]['out'].items():
            if k.startswith('kat'): o['p']=[v*(r['kat'][2][0] if r['kat'][2][0]<.99 else 1) for v in o['p']]
src=open("models.py").read()
head=src[:src.index('CH={}\n')].replace('strength=.62,rays=40','strength=.62,rays=26').replace("RED,DRED,LRED='e5344b','b82038','ff6a78'","RED,DRED,LRED='seat','seatd','ff6a78'")
SEAT=[['e5344b','b82038'],['1d9bf0','1476c2'],['ffb400','d18c00'],['22b573','178a55'],['a94fe0','8234b5'],['ff7a1a','d15c08'],['14b8b0','0d8d88'],['ec5aa8','c23d85']]
head=head.replace("lin=lambda h:","lin=lambda h:[.78,.034,.07] if h=='seat' else [.48,.015,.04] if h=='seatd' else "); exec(head)
four=src[src.index('def pip():'):src.index("for n,f in(('pip'")]; exec(four)
# the hat band on Frosty stays red whoever plays him
NAME={'0':'pip','1':'frosty','2':'rudy','5':'bjorn','3':'jingle','4':'nick','6':'ginger','7':'yuki','9':'mochi','11':'hoot','25':'lumi','26':'murray','13':'sammy','23':'hunter','24':'greg','12':'shogun','19':'horseman','22':'mjolnir','37':'king','8':'krampus'}
MINE={'pip':pip,'frosty':frosty,'rudy':rudy,'bjorn':bjorn}
CAP=dict(body=7600,head=8200,armL=1800,armR=1800,feet=1700,eyes=1900,kat=3600,pum=6500,nk=900,all=9000)
def snap(h): return 'seat' if h in('ff00fe','fe00fe','fe00fd','ff00ff') else h
near={}
EXTRA={'prop_coal','prop_steedR',*[f'prop_deer_{i}' for i in range(8)],*[f'prop_steed_{i}' for i in range(6)]}; FROZEN=0 # these came later: they use the colours the paint pictures already have
def key(h): # colours a hair apart share a strip
    if h.startswith('seat'): return h
    if h in near: return near[h]
    if FROZEN: near[h]=min((k for k in PAL if not k.startswith('seat')),key=lambda k:sum((int(k[i:i+2],16)-int(h[i:i+2],16))**2 for i in(0,2,4))); return near[h]
    c=[int(h[i:i+2],16) for i in(0,2,4)]
    for k in near.values():
        if not k.startswith('seat') and max(abs(a-int(k[i:i+2],16)) for a,i in zip(c,(0,2,4)))<=3: near[h]=k; return k
    near[h]=h; return h
def fromweb(name,o,cap):
    p=np.array(o['p'],np.float64).reshape(-1,3); f=np.array(o['f'],np.int32).reshape(-1,3); fl=np.array(o['fl'],bool); c=np.array(o['c'],np.int64)
    a=p[f]; area=np.linalg.norm(np.cross(a[:,1]-a[:,0],a[:,2]-a[:,0]),axis=1)>1e-9; f,fl=f[area],fl[area]
    # points in the same place with the same colour become one, so shading is smooth and trimming keeps the outline
    k=np.round(np.column_stack([p*20000,c])).astype(np.int64); _,first,inv=np.unique(k,axis=0,return_index=True,return_inverse=True); inv=inv.ravel(); f=inv[f]; ok=(f[:,0]!=f[:,1])&(f[:,1]!=f[:,2])&(f[:,0]!=f[:,2]); f,fl=f[ok],fl[ok]; p,c=p[first],c[first]
    me=bpy.data.meshes.new(name); me.from_pydata([(x,-z,y) for x,y,z in p],[],f.tolist()); at=me.attributes.new('ci','INT','POINT'); at.data.foreach_set('value',c.astype(np.int32)); me.polygons.foreach_set('use_smooth',(~fl).tolist() if len(fl)==len(me.polygons) else [True]*len(me.polygons)); me.validate(); me.update(); ob=bpy.data.objects.new(name,me); SC.collection.objects.link(ob); n=len(me.polygons)
    if n>cap:
        m=ob.modifiers.new('d','DECIMATE'); m.ratio=cap/n; m.use_collapse_triangulate=True; dg=bpy.context.evaluated_depsgraph_get(); e=ob.evaluated_get(dg); m2=bpy.data.meshes.new_from_object(e,preserve_all_data_layers=True,depsgraph=dg); ob.modifiers.clear(); ob.data=m2; me=m2; me.name=name
    me.validate(); col=me.color_attributes.new('Col','FLOAT_COLOR','CORNER'); uv=me.uv_layers.new(name='UV'); vals=np.zeros(len(me.vertices),np.int32); me.attributes['ci'].data.foreach_get('value',vals)
    for poly in me.polygons:
        # a triangle takes one colour, the one most of its corners have
        q=[int(vals[v]) for v in poly.vertices]; h=key(snap('%06x'%max(q,key=q.count))); cc=lin(h)+[1]; cx,cy=cell(h)
        for l in poly.loop_indices: col.data[l].color=cc; uv.data[l].uv=(UVX(cx,1),1-cy/512)
    return ob
ALL={}; INFO={}; GLOW={}; t0=time.time(); only=os.environ.get('ONLY')
for c,n in NAME.items():
    if only and n not in only.split(','): continue
    if n in MINE:
        L=[p.done() for p in MINE[n]()]; piv={'head':[0,1.32,0],'armR':[.5,.86,0],'armL':[-.5,.86,0]}; kp=''
        L=[o for o in L]
        for o in L: o.name=o.data.name=n+'_'+o.name.split('_')[1].split('.')[0]
    else:
        L=[]; piv,kp=W[c]['piv'],W[c]['kp']; gl={}
        for k,o in W[c]['out'].items():
            b,_,em=k.partition('|')
            if b=='shut' or n=='horseman' and b=='nk' and 0: continue
            nm=f'{n}_{b}'
            if em: gl.setdefault(b,[]).append((em[1:],o)); continue
            L.append(fromweb(nm,o,CAP[b]))
        for b,G in gl.items():
            for i,(em,o) in enumerate(G): ob=fromweb(f'{n}_{b}_glow{i}',o,900); GLOW[ob.name]=em; L.append(ob)
    shade([o for o in L if '_glow' not in o.name and '_kat' not in o.name]); shade([o for o in L if o.name.endswith('_kat')],ground=False,strength=.45); ALL[n]=L; INFO[n]={'piv':piv,'kp':kp}; print(n,round(time.time()-t0),{o.name.split('_',1)[1]:len(o.data.polygons) for o in L},flush=True)
if not only:
    L=[]
    for k,r in W.items():
        if k in EXTRA: continue
        if k.startswith('prop_'): ob=fromweb(k,r['out']['all'],9000 if k!='prop_sleigh' else 14000); shade([ob],strength=.5); L.append(ob)
    ALL['props']=L; FROZEN=1; print(len(PAL),'colours before the extras')
    ALL['extra']=X=[fromweb(k,W[k]['out']['all'],2600 if k=='prop_coal' else 5200 if 'deer' in k else 9000) for k in W if k in EXTRA]; [shade([o],strength=.5) for o in X]
print(len(PAL),'colours')
srgb=lambda v:np.where(v<=.0031308,v*12.92,1.055*np.maximum(v,1e-9)**(1/2.4)-.055)
def paint(i):
    px=np.ones((512,512,4),np.float32)
    for j,h in enumerate(PAL):
        x0,y0=j%8*64,j//8*16; c=lin(SEAT[i][0] if h=='seat' else SEAT[i][1] if h=='seatd' else h)
        for x in range(64): k=1-min(1,max(0,(x+.5-6)/50))*.7; px[y0:y0+16,x0+x,:3]=srgb(np.array([c[0]*k,c[1]*k,c[2]*k**.86]))
    im=bpy.data.images.new('p',512,512); im.pixels.foreach_set(px[::-1].ravel()); im.filepath_raw=HERE+f'paint_{i}.png'; im.file_format='PNG'; im.save(); return bpy.data.images.load(HERE+f'paint_{i}.png')
IM=[paint(i) for i in range(8)]
def matl(nm,im=None,glow=None):
    m=bpy.data.materials.new(nm); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']; b.inputs['Roughness'].default_value=.62
    if im: a=nt.nodes.new('ShaderNodeTexImage'); a.image=im; nt.links.new(a.outputs[0],b.inputs['Base Color'])
    else: b.inputs['Base Color'].default_value=(*lin(glow),1); b.inputs['Emission Color'].default_value=(*lin(glow),1); b.inputs['Emission Strength'].default_value=1.5
    return m
MT=matl('Paint',IM[0]); ids=[]
for n,L in ALL.items():
    for o in L:
        o.data.materials.clear(); o.data.materials.append(matl(o.name,None,GLOW[o.name]) if o.name in GLOW else MT); vs=np.array([v.co for v in o.data.vertices]); lo,hi=vs.min(0),vs.max(0); m,s=(lo+hi)/2,hi-lo
        INFO.setdefault('mesh',{})[o.name]={'c':[round(float(m[0]),4),round(float(m[2]),4),round(float(-m[1]),4)],'s':[round(float(s[0]),4),round(float(s[2]),4),round(float(s[1]),4)],'tris':len(o.data.polygons),**({'glow':GLOW[o.name]} if o.name in GLOW else {})}
json.dump(INFO,open('cast_info.json','w' if not only else 'a')) if not only else None
if not only:
    N=[n for n in ALL if n!='extra']; G=[N[i:i+7] for i in range(0,len(N),7)]+[['extra']]
    for i,g in enumerate(G):
        bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for n in g for o in ALL[n]]
        bpy.ops.export_scene.gltf(filepath=HERE+f'cast{i+1}.glb',use_selection=True,export_format='GLB',export_yup=True,export_vertex_color='NONE',export_animations=False)
        print('cast',i+1,g,sum(len(ALL[n]) for n in g),'pieces',os.path.getsize(f'cast{i+1}.glb')//1024,'KB')
SC.render.engine='CYCLES'; SC.cycles.samples=10; SC.cycles.use_denoising=False; w=bpy.data.worlds.new('w'); SC.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.78,.85,1,1); w.node_tree.nodes['Background'].inputs[1].default_value=.75; SC.view_settings.view_transform='Standard'
sun=bpy.data.objects.new('s',bpy.data.lights.new('s','SUN')); sun.data.energy=2.6; sun.data.angle=.2; sun.rotation_euler=(.75,.2,.6); SC.collection.objects.link(sun); cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); SC.collection.objects.link(cam); SC.camera=cam
f=Part('floor'); f.box((0,-.05,0),(80,.1,80),'eaf1ff',bev=0); f=f.done(); f.data.materials.append(bpy.data.materials.new('w'))
def look(p,t,fov): cam.location=p; cam.rotation_euler=(V(t)-V(p)).to_track_quat('-Z','Y').to_euler(); cam.data.angle=fov
N=[n for n in ALL if n!='props']; SC.render.resolution_x,SC.render.resolution_y=1500,520; bpy.context.view_layer.update()
for o in ALL.get('props',[]): o.hide_render=True
for r in range(0,len(N),5):
    for n in N:
        for o in ALL[n]: o.hide_render=n not in N[r:r+5]
    for i,n in enumerate(N[r:r+5]):
        for o in ALL[n]: o.location=((i-2)*2.1,0,0); o.rotation_euler=(0,0,.22-.11*i)
    for i,n in enumerate(N[r:r+5]):
        c={v:k for k,v in NAME.items()}[n]; R=REST.get(c)
        if R and R['kat']:
            from mathutils import Matrix as MX,Quaternion as QQ
            p,q=R['kat'][0],R['kat'][1]; loc=MX.Translation(V((p[0],-p[2],p[1])))@(C@QQ((q[3],q[0],q[1],q[2])).to_matrix().to_4x4()@C.inverted())
            for o in ALL[n]:
                if '_kat' in o.name: o.matrix_world=MX.Translation(V(((i-2)*2.1,0,0)))@MX.Rotation(.22-.11*i,4,'Z')@loc
    look((0,-8.6,1.9),(0,0,1.25),math.radians(64)); SC.render.filepath=PIC+f'cast_{r//5}.png'; bpy.ops.render.render(write_still=True)
if ALL.get('props'):
    for n in N:
        for o in ALL[n]: o.hide_render=True
    for i,o in enumerate(ALL['props']): o.hide_render=False; o.location=((i-2.5)*2.8,0,0); o.rotation_euler=(0,0,.6)
    look((0,-13,3.4),(0,0,1.1),math.radians(62)); SC.render.filepath=PIC+'cast_props.png'; bpy.ops.render.render(write_still=True)
print('ok')
