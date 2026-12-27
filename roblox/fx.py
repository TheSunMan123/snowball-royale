# paints the effect pictures: soft glow, light rays, moon, comic star. python3 fx.py -> fx.png
import cairocffi as c, math, numpy as np
from PIL import Image
S=1024; a=np.zeros((S,S,4),np.float32); h=512
y,x=np.mgrid[0:h,0:h]; dx,dy=(x+.5-h/2)/(h/2),(y+.5-h/2)/(h/2); r=np.hypot(dx,dy); t=np.arctan2(dy,dx)
def put(i,rgb,al): X,Y=(i%2)*h,(i//2)*h; a[Y:Y+h,X:X+h,:3]=rgb; a[Y:Y+h,X:X+h,3]=np.clip(al,0,1)
put(0,1,np.clip(1-r,0,1)**1.9)
ray=np.clip(.5+np.cos(t*12)*2.2,0,1); put(1,1,ray*np.clip(1-r,0,1)**1.1*np.clip(r*5,0,1)*.9)
al=np.clip((.985-r)*h/2,0,1); m=np.array([1,.945,.78])*np.clip(1-.16*r**2-.07*(dx+dy),0,1.0)[...,None]
for (cx,cy,q) in [(-.38,-.34,.19),(.17,-.53,.11),(.33,.09,.23),(-.25,.33,.16),(.02,-.08,.09),(-.53,.02,.09),(.48,-.3,.07),(.09,.56,.1)]: m=m*(1-.12*np.clip((q-np.hypot(dx-cx,dy-cy))*h/2/3,0,1)[...,None])
put(2,m,al)
s=c.ImageSurface(c.FORMAT_ARGB32,h,h); z=c.Context(s); z.translate(h/2,h/2); z.set_line_join(c.LINE_JOIN_ROUND); z.set_line_width(14)
for R,q,col in((235,.62,(.11,.145,.28,1)),(212,.6,(1,1,1,1))):
    z.new_path(); [z.line_to((R if i%2==0 else R*q)*math.cos(i/24*2*math.pi),(R if i%2==0 else R*q)*math.sin(i/24*2*math.pi)) for i in range(24)]; z.close_path(); z.set_source_rgba(*col); z.stroke_preserve(); z.fill()
b=np.frombuffer(bytes(s.get_data()),np.uint8).reshape(h,h,4).astype(np.float32)/255; al=b[...,3]; put(3,b[...,2::-1]/np.maximum(al,1e-3)[...,None],al)
Image.fromarray((a*255+.5).astype(np.uint8)).save('fx.png')
