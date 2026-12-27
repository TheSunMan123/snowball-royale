# the Blender models: our characters and the clearing, smooth, with soft shading painted into the corners. python3 models.py -> chars.glb, world.glb, info.json, previews
import bpy,bmesh,math,json,random,sys,os
from mathutils import Vector as V,Matrix as M,Quaternion as Q
from mathutils.bvhtree import BVHTree
D=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','shapes.json'))); random.seed(5)
bpy.ops.wm.read_factory_settings(use_empty=True); SC=bpy.context.scene
B=lambda p:V((p[0],-p[2],p[1])) # game axes (y up) to Blender's (z up)
lin=lambda h:[((c/255)/12.92 if c/255<=.04045 else ((c/255+.055)/1.055)**2.4) for c in(int(h[i:i+2],16) for i in(0,2,4))]
C=M(((1,0,0),(0,0,-1),(0,1,0))).to_4x4()
PAL=[] # every colour used. Each gets a 64x16 strip in one small picture, dark to light, so the soft shadows travel with it
def cell(h):
    if h not in PAL: PAL.append(h)
    i=PAL.index(h); assert i<256; return i%8*64,i//8*16+8
UVX=lambda x,k:(x+6+(1-k)/.7*50)/512
class Part: # one mesh in the making: pieces with their own colour, joined at the end
    def __init__(s,name): s.name=name; s.bm=bmesh.new(); s.cl=s.bm.loops.layers.float_color.new('Col'); s.uv=s.bm.loops.layers.uv.new('UV')
    def add(s,bm,mat,colour,flat=False):
        bm.transform(mat); me=bpy.data.meshes.new('t'); bm.to_mesh(me); bm.free(); n=len(s.bm.faces); s.bm.from_mesh(me); bpy.data.meshes.remove(me); s.bm.faces.ensure_lookup_table()
        c=lin(colour)+[1]; cx,cy=cell(colour)
        for f in s.bm.faces[n:]:
            f.smooth=not flat
            for l in f.loops: l[s.cl]=c; l[s.uv].uv=(UVX(cx,1),1-cy/512)
    def mat(s,p,size=(1,1,1),q=None,rot=None):
        R=(C@Q((q[3],q[0],q[1],q[2])).to_matrix().to_4x4()) if q else C.copy()
        if rot: R=C@(M.Rotation(rot[1],4,'Y')@M.Rotation(rot[0],4,'X')@M.Rotation(rot[2],4,'Z'))
        return M.Translation(B(p))@R@M.Diagonal((*size,1))
    # every shape below is made in game axes, 1 across, and then sized
    def ball(s,p,size,colour,q=None,rot=None,seg=36,f=None):
        seg=max(8,round(seg*(.68 if seg<80 else .8)))
        b=bmesh.new(); bmesh.ops.create_uvsphere(b,u_segments=seg,v_segments=seg*2//3,radius=.5); b.transform(M.Rotation(-math.pi/2,4,'X'))
        if f:
            for v in b.verts: v.co*=f(v.co.normalized())
        s.add(b,s.mat(p,size,q,rot),colour)
    def rock(s,p,size,colour,rot=None):
        b=bmesh.new(); bmesh.ops.create_icosphere(b,subdivisions=2,radius=.5)
        for v in b.verts: v.co*=1+random.uniform(-.07,.07)
        s.add(b,s.mat(p,size,None,rot or [random.random()*6 for _ in'xyz']),colour,True)
    def capsule(s,p,size,colour,q=None,rot=None,seg=20):
        seg=max(6,round(seg*.7)); w,h,d=size; b=bmesh.new(); bmesh.ops.create_uvsphere(b,u_segments=seg,v_segments=10,radius=.5); b.transform(M.Rotation(-math.pi/2,4,'X')); r=max(w,d)/2; k=max(0,h/2-r)
        for v in b.verts: up=v.co.y>0 if abs(v.co.y)>1e-6 else True; v.co=V((v.co.x*w,v.co.y*2*r+(k if up else -k),v.co.z*d))
        s.add(b,s.mat(p,(1,1,1),q,rot),colour)
    def turn(s,p,prof,colour,q=None,rot=None,seg=40,size=(1,1,1),f=None,flat=False): # a profile [(radius,height)] spun around the up axis
        b=bmesh.new(); R=[]
        for r,h in prof:
            if r<1e-5: R.append([b.verts.new((0,h,0))]); continue
            ring=[]
            for i in range(seg):
                a=i/seg*math.tau; k=f(a,h) if f else 1; ring.append(b.verts.new((math.sin(a)*r*k,h,math.cos(a)*r*k)))
            R.append(ring)
        for A,Z in zip(R,R[1:]):
            if len(A)==1 and len(Z)==1: continue
            for i in range(seg):
                j=(i+1)%seg
                if len(A)==1: b.faces.new((A[0],Z[j],Z[i]))
                elif len(Z)==1: b.faces.new((A[i],A[j],Z[0]))
                else: b.faces.new((A[i],A[j],Z[j],Z[i]))
        bmesh.ops.recalc_face_normals(b,faces=b.faces); s.add(b,s.mat(p,size,q,rot),colour,flat)
    def torus(s,p,R,r,colour,rot=None,size=(1,1,1),seg=72,sides=14,f=None):
        b=bmesh.new(); G=[]
        for i in range(seg):
            a=i/seg*math.tau; g=[]
            for j in range(sides):
                t=j/sides*math.tau; k=r*(f(a,t) if f else 1); g.append(b.verts.new((math.sin(a)*(R+k*math.cos(t)),k*math.sin(t),math.cos(a)*(R+k*math.cos(t)))))
            G.append(g)
        for i in range(seg):
            for j in range(sides): b.faces.new((G[i][j],G[(i+1)%seg][j],G[(i+1)%seg][(j+1)%sides],G[i][(j+1)%sides]))
        bmesh.ops.recalc_face_normals(b,faces=b.faces); s.add(b,s.mat(p,size,None,rot),colour)
    def box(s,p,size,colour,rot=None,bev=.03):
        b=bmesh.new(); bmesh.ops.create_cube(b,size=1)
        for v in b.verts: v.co=V((v.co.x*size[0],v.co.y*size[1],v.co.z*size[2]))
        if bev: bmesh.ops.bevel(b,geom=b.edges[:],offset=min(bev,min(size)*.45),segments=2,affect='EDGES',profile=.5)
        s.add(b,s.mat(p,(1,1,1),None,rot),colour,False)
    def done(s,ao=None):
        me=bpy.data.meshes.new(s.name); bmesh.ops.triangulate(s.bm,faces=s.bm.faces); s.bm.to_mesh(me); s.bm.free(); o=bpy.data.objects.new(s.name,me); SC.collection.objects.link(o); me.color_attributes.active_color_index=0; return o
def shade(objs,ground=True,strength=.62,rays=40,reach=.55):
    if not objs: return # soft shadow where things touch, painted into the colours
    vs,fs=[],[]
    for o in objs:
        n=len(vs); vs+=[v.co.copy() for v in o.data.vertices]; fs+=[[n+i for i in p.vertices] for p in o.data.polygons]
    if ground: n=len(vs); vs+=[V((x,y,0)) for x,y in((-9,-9),(9,-9),(9,9),(-9,9))]; fs.append([n,n+1,n+2,n+3])
    T=BVHTree.FromPolygons(vs,fs); dirs=[]
    for i in range(rays): z=1-(i+.5)/rays; a=i*2.399963; r=math.sqrt(1-z*z); dirs.append(V((r*math.cos(a),r*math.sin(a),z)))
    for o in objs:
        me=o.data; val=[]
        for v in me.vertices:
            n=v.normal; q=V((0,0,1)).rotation_difference(n); p=v.co+n*.012; s=w=0
            for d in dirs:
                h=T.ray_cast(p,q@d,reach); w+=d.z
                if h[0] is not None: s+=d.z*(1-h[3]/reach)
            val.append(1-strength*min(1,s/w*1.35))
        col=me.color_attributes['Col'].data; uv=me.uv_layers['UV'].data
        for l in me.loops:
            k=val[l.vertex_index]; c=col[l.index].color; col[l.index].color=(c[0]*k,c[1]*k,c[2]*k**.86,1); uv[l.index].uv.x+=(1-k)/.7*50/512
RED,DRED,LRED='e5344b','b82038','ff6a78'
def scarf(P):
    knit=lambda a,t:1+.075*math.cos(a*30)*(.6+.4*math.cos(t))+.03*math.cos(t*5+a*30)
    P.torus((0,1.0,0),.375,.125,RED,size=(1,1.0,.94),seg=120,sides=9,f=knit)
    P.torus((0.0,.965,0),.36,.12,DRED,rot=(.07,0,.05),size=(1,.9,.94),seg=90,sides=8,f=knit)
    P.ball((.1,.93,.46),(.2,.17,.13),RED)
    for x,y,h,r in((.2,.72,.44,.18),(.03,.77,.34,-.12)):
        P.capsule((x,y,.52),(.17,h,.085),RED,rot=(-.1,0,r))
        for k in(0,1): P.box((x+math.sin(r)*(h*.24+k*.075),y-h*.24-k*.075,.565+k*.006),(.175,.028,.03),'fff2ec',rot=(-.13,0,r),bev=.012)
        for k in range(4): P.capsule((x+math.sin(r)*h*.5+(k-1.5)*.038,y-h*.52,.545),(.03,.1,.03),DRED if k%2 else RED,rot=(-.13,0,r),seg=8)
def arms(n,colour,wing=False):
    out=[]
    for sd,nm in((-1,'armL'),(1,'armR')):
        P=Part(f'{n}_{nm}'); P.capsule((sd*.5,.655,0),(.25,.5,.27 if not wing else .3),colour)
        P.torus((sd*.5,.535,0),.115,.05,'fff2ec',size=(1,1,1.08),seg=48,sides=7,f=lambda a,t:1+.1*math.cos(a*16))
        P.ball((sd*.5,.415,.005),(.31,.32,.33),RED); P.capsule((sd*.4,.47,.13),(.12,.19,.12),RED,rot=(.5,0,-sd*.35)); out.append(P)
    return out
def eyes(n,brow):
    P=Part(f'{n}_eyes')
    for s in(-1,1):
        P.ball((s*.17,1.39,.452),(.15,.195,.075),'201c30',rot=(-.12,s*.33,0),seg=28); P.ball((s*.17+.032,1.432,.49),(.055,.06,.03),'ffffff',seg=16); P.ball((s*.17-.025,1.345,.488),(.028,.03,.02),'cfd8ff',seg=12)
        P.capsule((s*.175,1.55,.408),(.045,.165,.045),brow,rot=(-.35,s*.35,math.pi/2+s*.13),seg=14)
    return P
def cheeks(P,c='ff9d9d'):
    for s in(-1,1): P.ball((s*.33,1.245,.345),(.13,.09,.05),c,rot=(0,s*.75,0),seg=18)
def feet(n,colour,toes=None):
    P=Part(f'{n}_feet')
    for s in(-1,1):
        P.ball((s*.24,.11,.09),(.38,.24,.52),colour,rot=(0,s*.12,0))
        if toes:
            for k in(-1,0,1): P.ball((s*.24+k*.105+s*.02,.075,.31),(.15,.14,.22),toes,rot=(0,k*.35,0),seg=16)
    return P
CH={}
def pip():
    N,W,O='2c3f63','fefefe','fea31a'; b=Part('pip_body'); b.ball((0,.6,0),(1.1,1.16,.99),N,seg=48); b.ball((0,.585,.13),(.87,1.03,.84),W,seg=48); scarf(b); b.ball((0,.3,-.47),(.3,.13,.4),N,rot=(.55,0,0),seg=20); b.ball((0,.33,-.5),(.16,.1,.34),'3b5280',rot=(.6,0,0),seg=16)
    h=Part('pip_head'); h.ball((0,1.32,0),(1,.94,.91),N,seg=48)
    for s in(-1,1): h.ball((s*.17,1.28,.14),(.48,.6,.67),W,seg=40)
    h.turn((0,1.262,.4),[(.135,0),(.128,.05),(.1,.12),(.06,.185),(.02,.215),(0,.22)],O,rot=(math.pi/2+.08,0,0),size=(1.05,1,.62)); h.turn((0,1.212,.4),[(.1,0),(.09,.05),(.055,.11),(.018,.138),(0,.14)],'e07f0c',rot=(math.pi/2+.22,0,0),size=(1,1,.5)); cheeks(h,'ffc2c8')
    for x,l,r in((0,.32,-.1),(-.06,.23,.28),(.06,.22,-.42)): h.capsule((x*1.2,1.83,-.03),(.085,l,.085),N,rot=(-.3,0,r),seg=12)
    return[b,h,*arms('pip',N,True),eyes('pip','3a2430'),feet('pip',O,'ffb63e')]
def frosty():
    W,K='f8f9fe','2b2838'; b=Part('frosty_body'); lump=lambda n:1+.012*math.sin(n.x*9+1)*math.sin(n.y*8)*math.sin(n.z*10); b.ball((0,.6,0),(1.1,1.16,.99),W,seg=54,f=lump); scarf(b)
    for y,z in((.27,.42),(.44,.49),(.61,.505)): b.rock((-.1,y,z),(.115,.115,.09),K)
    h=Part('frosty_head'); h.ball((0,1.32,0),(1,.94,.91),W,seg=48,f=lump)
    h.turn((0,1.27,.42),[(.092,0),(.088,.06),(.08,.09),(.082,.1),(.07,.18),(.071,.19),(.055,.27),(.056,.28),(.036,.37),(.014,.43),(0,.44)],'fe8a2b',rot=(math.pi/2-.1,0,0))
    for x,y,z in((-.17,1.135,.39),(-.09,1.095,.41),(0,1.08,.42),(.09,1.095,.41),(.17,1.135,.39)): h.rock((x,y,z),(.066,.066,.05),K)
    cheeks(h,'ffc4cc'); h.turn((0,1.69,-.02),[(0,0),(.47,0),(.51,.015),(.52,.035),(.5,.055),(.33,.06),(.3,.1),(.325,.45),(.335,.52),(.32,.545),(.29,.55),(0,.535)],K,rot=(-.06,0,.05),seg=56)
    h.turn((0,1.745,-.02),[(.308,0),(.325,.01),(.33,.1),(.318,.115),(.3,.115)],RED,rot=(-.06,0,.05),seg=56)
    for x,r in((-.07,.7),(.07,-.7)): h.ball((.13+x,1.83,.3),(.075,.17,.035),'2f8a4d',rot=(0,.4,r),seg=14)
    for x,y in((.1,1.81),(.16,1.81),(.13,1.85)): h.ball((x,y,.325),(.05,.05,.05),'ff4d5e',seg=12)
    return[b,h,*arms('frosty',W),eyes('frosty','4a4560'),feet('frosty','e8ebfa')]
def rudy():
    F,T,A='a9693f','d9a878','6b4230'; b=Part('rudy_body'); b.ball((0,.6,0),(1.1,1.16,.99),F,seg=48); b.ball((0,.57,.155),(.74,.86,.76),T,seg=40); scarf(b); b.ball((0,.42,-.5),(.24,.2,.2),'fff4e4',rot=(.4,0,0),seg=18)
    for x,y,z in((-.28,.86,-.34),(.24,.78,-.42),(.02,.92,-.4),(-.12,.64,-.47),(.36,.58,-.31)): b.ball((x,y,z),(.11,.11,.06),'e8c49a',rot=(0,math.atan2(x,z),0),seg=14)
    h=Part('rudy_head'); h.ball((0,1.32,0),(1,.94,.91),F,seg=48); h.ball((0,1.19,.33),(.55,.42,.46),T,seg=36); h.ball((0,1.3,.565),(.225,.215,.2),'fe2f3f',seg=28); h.ball((-.045,1.35,.65),(.06,.045,.03),'ffd0d4',seg=12); h.capsule((0,1.1,.548),(.022,.15,.022),'7a4a30',rot=(0,0,math.pi/2),seg=8); cheeks(h,'e8836e')
    for s in(-1,1):
        h.ball((s*.52,1.44,-.02),(.42,.21,.14),F,rot=(0,0,s*.32),seg=24); h.ball((s*.53,1.445,.035),(.29,.125,.08),'f0b9a0',rot=(0,0,s*.32),seg=20)
        for a,bb,w in(((.2,1.66),(.3,1.92),.1),((.3,1.9),(.33,2.2),.088),((.3,1.93),(.52,2.1),.078),((.5,2.08),(.54,2.24),.066),((.27,1.8),(.44,1.86),.062)):
            dx,dy=bb[0]-a[0],bb[1]-a[1]; h.capsule((s*(a[0]+bb[0])/2,(a[1]+bb[1])/2,-.04),(w,math.hypot(dx,dy)+w,w),A,rot=(0,0,-s*math.atan2(dx,dy)),seg=14)
    h.ball((0,1.73,.08),(.2,.13,.2),F,seg=16); h.ball((.05,1.77,.1),(.12,.12,.13),F,seg=14)
    return[b,h,*arms('rudy',F),eyes('rudy','3a2430'),feet('rudy','5a3728')]
def bjorn():
    F,H='f3f1ee','2b7de0'; b=Part('bjorn_body'); b.ball((0,.6,0),(1.1,1.16,.99),F,seg=48); b.ball((0,.56,.14),(.72,.8,.76),'ffffff',seg=36); scarf(b); b.ball((0,.38,-.5),(.25,.24,.2),F,seg=18)
    h=Part('bjorn_head'); h.ball((0,1.32,0),(1,.94,.91),F,seg=48); h.ball((0,1.19,.35),(.46,.35,.42),'ffffff',seg=32); h.ball((0,1.275,.54),(.185,.135,.11),'2b2838',seg=24); h.ball((-.03,1.305,.59),(.05,.03,.02),'8a86a5',seg=10); h.capsule((0,1.16,.557),(.018,.1,.018),'5a5568',seg=8); h.capsule((0,1.11,.545),(.018,.12,.018),'5a5568',rot=(0,0,math.pi/2),seg=8); cheeks(h,'ffbdbd')
    for s in(-1,1): h.ball((s*.39,1.66,-.02),(.31,.31,.24),F,seg=24); h.ball((s*.39,1.655,.06),(.19,.19,.12),'e8b9b4',seg=20)
    rib=lambda n:1+.022*math.cos(math.atan2(n.x,n.z)*22)*max(0,1-abs(n.y)**4)-(.14 if n.y<-.02 else 0); h.ball((0,1.56,-.04),(.93,.72,.92),H,seg=88,f=rib)
    h.torus((0,1.56,-.03),.44,.105,'ffffff',rot=(-.06,0,0),size=(1,1,.97),seg=104,sides=9,f=lambda a,t:1+.09*math.cos(a*26))
    h.ball((0,1.95,-.04),(.25,.25,.25),'ffffff',seg=20)
    for i in range(34): z=1-(i+.5)/34*1.9; a=i*2.4; r=math.sqrt(max(0,1-z*z)); h.ball((.125*r*math.cos(a),1.95+.125*z,-.04+.125*r*math.sin(a)),(.075,.075,.075),'ffffff' if i%3 else 'e6ecff',seg=8)
    return[b,h,*arms('bjorn',F),eyes('bjorn','4a4560'),feet('bjorn','e4e0da','f8f5f0')]
for n,f in(('pip',pip),('frosty',frosty),('rudy',rudy),('bjorn',bjorn)): CH[n]=[p.done() for p in f()]; shade(CH[n])
# ---- the clearing
WO={}
def pine(n,seed,dark,lite):
    R=random.Random(seed); P=Part(n); P.turn((0,0,0),[(0,0),(.26,0),(.2,.12),(.16,.5),(.15,1)],'6d4a3a',seg=16)
    for k in range(5):
        w=1.25-k*.21; y=.5+k*.62; ph=R.random()*6; n2=9-k; wav=lambda a,h,ph=ph,n2=n2,y=y:1+.09*abs(math.sin(a*n2/2+ph))*(1 if h<.35 else 0)
        P.turn((0,y,0),[(0,.12),(w*.6,.03),(w,-.06),(w*1.02,0),(w*.72,.34),(w*.4,.72),(w*.12,1.05),(0,1.1)],dark if k%2 else lite,seg=54,f=wav)
        P.turn((0,y+.05,0),[(w*.99,-.035),(w*1.0,.03),(w*.76,.36),(w*.43,.75),(w*.14,1.1),(0,1.14)] if k==4 else [(w*.8,.2),(w*.82,.27),(w*.68,.45),(w*.42,.78),(w*.14,1.08),(0,1.12)],'f7faff',seg=54,f=lambda a,h,ph=ph,n2=n2:1+.12*math.sin(a*n2+ph)*(1 if h<.4 else .15))
    o=P.done(); shade([o],strength=.5,rays=28,reach=.7); return o
WO['pineA']=pine('pineA',1,'2a6350','2f6f59'); WO['pineB']=pine('pineB',4,'34745c','3d8266')
def cabin():
    P=Part('cabin'); L=['8a5a3c','7c4f34','93623f']
    for k in range(7):
        y=.22+k*.37
        for z in(1.62,-1.62): P.turn((-2.2,y,z),[(0,0),(.2,0),(.2,4.4),(0,4.4)],L[k%3],rot=(0,0,-math.pi/2),seg=18); 
        for x in(1.98,-1.98): P.turn((x,y+.18,-1.95),[(0,0),(.2,0),(.2,3.9),(0,3.9)],L[(k+1)%3],rot=(math.pi/2,0,0),seg=18)
        for x in(-2.21,2.21): P.turn((x-(.01 if x<0 else -.01),y,1.62),[(0,0),(.13,0),(0,.004)],'d9ad7c',rot=(0,0,-math.pi/2 if x>0 else math.pi/2),seg=16)
    for z in(1.5,-1.5): 
        for k in range(6): P.box((0,2.78+k*.27,z),(4.1-k*.68,.27,.16),L[k%3],bev=.05)
    a=.69
    for s in(-1,1):
        P.box((s*1.34,3.42,0),(3.5,.13,4.7),'6d4128',rot=(0,0,-s*a),bev=.04); P.box((s*1.3,3.6,0),(3.62,.3,4.86),'f7faff',rot=(0,0,-s*a),bev=.14)
        for i in range(9): P.ball((s*2.62,2.42,-2.2+i*.55),(.5,.42,.62),'f7faff',seg=14)
        for i in range(10): P.turn((s*2.68,2.32,-2.15+i*.48),[(.055,0),(.04,-.12-.06*(i%3)),(0,-.32-.12*(i%3))],'cfe9ff',seg=8)
    P.ball((0,4.55,0),(.7,.36,4.9),'f7faff',seg=24); P.box((1.25,4.3,-.7),(.62,1.6,.62),'8f8a99',bev=.05); P.ball((1.25,5.12,-.7),(.85,.32,.85),'f7faff',seg=18)
    P.box((0,1.05,1.86),(1.02,2.0,.12),'5b3524',bev=.03); P.box((0,1.02,1.92),(.86,1.84,.1),'b22f3e',bev=.03)
    for x in(-.21,.21): P.box((x,1.02,1.97),(.34,1.6,.05),'c43c4c',bev=.03)
    P.ball((.31,.98,2.02),(.09,.09,.09),'ffd36b',seg=12); P.torus((0,1.5,2.0),.21,.065,'2f7a55',rot=(math.pi/2,0,0),seg=40,sides=8,f=lambda a,t:1+.25*math.sin(a*14)); P.ball((0,1.3,2.06),(.12,.09,.06),'ff4d5e',seg=10)
    for x in(-1.35,1.35):
        for d in(-.5,.5): P.box((x+d,1.6,1.88),(.12,1.12,.14),'f4e6d4',bev=.03); P.box((x,1.6+d,1.88),(1.12,.12,.14),'f4e6d4',bev=.03)
        P.box((x,1.6,1.9),(.06,.9,.1),'f4e6d4',bev=.01); P.box((x,1.6,1.9),(.9,.06,.1),'f4e6d4',bev=.01); P.ball((x,1.12,2.0),(1.2,.24,.34),'f7faff',seg=16)
    P.box((0,.07,2.35),(1.5,.14,.9),'7c4f34',bev=.03)
    for x in range(-5,6): P.ball((x*.44,.06,1.95 if abs(x)>2 else 9),(.8,.4,.6),'f7faff',seg=14) if abs(x)>2 else None
    o=P.done(); shade([o],strength=.55,rays=24,reach=.8); w=Part('cabin_glow')
    for x in(-1.35,1.35): w.box((x,1.6,1.84),(.92,.92,.06),'ffffff',bev=0)
    return o,w.done()
WO['cabin'],WO['cabin_glow']=cabin()
P=Part('rim'); R=random.Random(3); ph=[R.random()*6 for _ in range(6)]
P.torus((0,.02,0),2.2,.34,'fbfdff',seg=170,sides=14,f=lambda a,t:1+.17*math.sin(a*7+ph[0])+.12*math.sin(a*13+ph[1])+.05*math.sin(a*29+ph[2])); WO['rim']=P.done(); shade([WO['rim']],strength=.35,rays=24)
snow=lambda k:(lambda n:1+k*math.sin(n.x*7+1.3)*math.sin(n.y*6+.4)*math.sin(n.z*8+2))
P=Part('snowball'); P.ball((0,0,0),(1,1,1),'fbfdff',seg=30,f=snow(.05)); WO['snowball']=P.done(); shade([WO['snowball']],ground=False,strength=.2)
P=Part('fort')
for r in range(3):
    for c in range(-2,3):
        a=c*.36+(.18 if r%2 else 0)-.03; P.ball((math.sin(a)*1.15,.2+r*.33,math.cos(a)*1.05),(.55,.47,.55),'fbfdff',rot=(r,a,c),seg=20,f=snow(.05))
WO['fort']=P.done(); shade([WO['fort']],strength=.6,reach=.4)
P=Part('mound'); P.ball((0,.12,0),(1.75,1.15,1.6),'fbfdff',seg=40,f=snow(.09))
for i in range(9): a=i*.7; P.ball((math.sin(a)*.78,.08,math.cos(a)*.72),(.62,.44,.58),'fbfdff',seg=16,f=snow(.06))
WO['mound']=P.done(); shade([WO['mound']],strength=.45)
P=Part('post'); P.turn((0,0,0),[(0,0),(.16,0),(.1,.1),(.085,.3),(.08,3.3),(.12,3.34),(.12,3.42),(0,3.44)],'7b452b',seg=16); P.ball((0,3.47,0),(.38,.25,.38),'f7faff',seg=18); P.ball((0,.05,0),(.6,.26,.6),'f7faff',seg=18)
for y in(.7,1.4,2.1,2.8): P.torus((0,y,0),.085,.02,RED,rot=(.45,0,0),seg=24,sides=6)
WO['post']=P.done(); shade([WO['post']],strength=.4)
P=Part('star'); b=bmesh.new(); top=[b.verts.new((math.cos(math.pi/2+i*math.pi/5)*(.55 if i%2==0 else .24),math.sin(math.pi/2+i*math.pi/5)*(.55 if i%2==0 else .24),0)) for i in range(10)]
for z in(.17,-.17):
    c=b.verts.new((0,0,z)); [b.faces.new((top[i],top[(i+1)%10],c)) for i in range(10)]
bmesh.ops.recalc_face_normals(b,faces=b.faces); P.add(b,P.mat((0,0,0)),'ffffff',True); WO['star']=P.done()
P=Part('gift'); 
for x,z,s,c,r in((0,0,1,'e5344b','fff2ec'),(1.0,.25,.8,'1d9bf0','ffd24a'),(-.9,.3,.7,'22b573','fff2ec')):
    P.box((x,.33*s,z),(.74*s,.62*s,.74*s),c,bev=.03); P.box((x,.67*s,z),(.82*s,.16*s,.82*s),c,bev=.03); P.box((x,.4*s,z),(.16*s,.74*s,.85*s),r,bev=.01); P.box((x,.4*s,z),(.85*s,.74*s,.16*s),r,bev=.01)
    for k in(-1,1): P.torus((x+k*.15*s,.88*s,z),.12*s,.045*s,r,rot=(math.pi/2,0,k*.6),seg=24,sides=8)
    P.ball((x,.82*s,z),(.17*s,.13*s,.17*s),r,seg=12)
WO['gift']=P.done(); shade([WO['gift']],strength=.5)
mt=bpy.data.materials.new('Paint'); mt.use_nodes=True; nt=mt.node_tree; bs=nt.nodes['Principled BSDF']; 
import numpy as np
px=np.ones((512,512,4),np.float32); srgb=lambda v:np.where(v<=.0031308,v*12.92,1.055*np.maximum(v,1e-9)**(1/2.4)-.055)
for i,h in enumerate(PAL):
    x0,y0=i%8*64,i//8*16; c=lin(h)
    for x in range(64): k=1-min(1,max(0,(x+.5-6)/50))*.7; px[y0:y0+16,x0+x,:3]=srgb(np.array([c[0]*k,c[1]*k,c[2]*k**.86]))
print(len(PAL),'colours'); img=bpy.data.images.new("paint",512,512); img.pixels.foreach_set(px[::-1].ravel()); img.filepath_raw=os.path.dirname(os.path.abspath(__file__))+'/paint.png'; img.file_format='PNG'; img.save(); img=bpy.data.images.load(os.path.dirname(os.path.abspath(__file__))+'/paint.png')
at=nt.nodes.new('ShaderNodeTexImage'); at.image=img; nt.links.new(at.outputs[0],bs.inputs['Base Color']); bs.inputs['Roughness'].default_value=.62
info={}; ALL=[o for L in CH.values() for o in L]+list(WO.values())
for o in ALL:
    o.data.materials.append(mt); vs=[v.co for v in o.data.vertices]; lo=[min(v[i] for v in vs) for i in range(3)]; hi=[max(v[i] for v in vs) for i in range(3)]
    info[o.name]={'c':[round((lo[0]+hi[0])/2,4),round((lo[2]+hi[2])/2,4),round(-(lo[1]+hi[1])/2,4)],'s':[round(hi[0]-lo[0],4),round(hi[2]-lo[2],4),round(hi[1]-lo[1],4)],'tris':len(o.data.polygons)}
json.dump(info,open('info.json','w'),indent=0); print({k:v['tris'] for k,v in info.items()})
def out(L,f):
    bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in L]; bpy.ops.export_scene.gltf(filepath=f,use_selection=True,export_format='GLB',export_yup=True,export_vertex_color='NONE',export_apply=False,export_animations=False)
out([o for L in CH.values() for o in L],'chars.glb'); out(list(WO.values()),'world.glb'); bpy.ops.wm.save_as_mainfile(filepath=os.path.dirname(os.path.abspath(__file__))+'/snowball.blend')
# ---- pictures, to look at before anything is uploaded
SC.render.engine='CYCLES'; SC.cycles.samples=14; SC.cycles.use_denoising=False; SC.render.resolution_x,SC.render.resolution_y=1500,620; w=bpy.data.worlds.new('w'); SC.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.78,.85,1,1); w.node_tree.nodes['Background'].inputs[1].default_value=.75; SC.view_settings.view_transform='Standard'
sun=bpy.data.objects.new('s',bpy.data.lights.new('s','SUN')); sun.data.energy=2.6; sun.data.angle=.2; sun.rotation_euler=(.75,.2,.6); SC.collection.objects.link(sun); cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); SC.collection.objects.link(cam); SC.camera=cam
def look(p,t,fov): cam.location=p; cam.rotation_euler=(V(t)-V(p)).to_track_quat('-Z','Y').to_euler(); cam.data.angle=fov
fl=Part('floor'); fl.box((0,-.05,0),(60,.1,60),'eaf1ff',bev=0); fl=fl.done(); fl.data.materials.append(bpy.data.materials.new('w'))
for o in WO.values(): o.hide_render=True
for i,(n,L) in enumerate(CH.items()):
    for o in L: o.location=((i-1.5)*1.7,0,0); o.rotation_euler=(0,0,(.25-.17*i))
look((0,-7.2,1.7),(0,0,1.02),math.radians(56)); SC.render.filepath='/tmp/f/bl1.png'; bpy.ops.render.render(write_still=True)
for L in CH.values():
    for o in L: o.rotation_euler=(0,0,2.3)
SC.render.filepath='/tmp/f/bl3.png'; bpy.ops.render.render(write_still=True)
for L in CH.values():
    for o in L: o.hide_render=True
for n,p in dict(cabin=(-4.6,2.5,0),cabin_glow=(-4.6,2.5,0),pineA=(-.8,3,0),pineB=(1.7,3.6,0),rim=(2.2,-.6,0),fort=(-1.4,-1.6,0),mound=(5.2,1.2,0),snowball=(-3.2,-2,.5),post=(4.2,3,0),gift=(6.6,2.6,0),star=(6.4,3,2.6)).items(): WO[n].location=p; WO[n].hide_render=False
look((.6,-13,4.2),(.6,1,1.6),math.radians(62)); SC.render.filepath='/tmp/f/bl2.png'; bpy.ops.render.render(write_still=True)
