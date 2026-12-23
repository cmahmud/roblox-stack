import numpy as np, math, random, json, struct, sys
from math import sin,cos,pi
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
random.seed(26);rng=np.random.default_rng(3)
A=np.array;S=(-1,1);D={};P={};mat=0
def obj(n,p=(0,0,0),m=0):
 global key,mat
 key=n;P[n]=A(p);mat=m
def face(v,c,normal=None,uv=None):
 a=A(v,float);n=np.cross(a[1]-a[0],a[2]-a[0]);l=np.linalg.norm(n)
 if l<1e-7:return
 n/=l
 if normal is not None and n@normal<0:a=a[::-1];n=-n
 if uv is None:
  q=np.delete(a,np.argmax(abs(n)),axis=1)
  if abs(n[0])>.9 and n[0]<0 or n[1]>.9:q[:,0]*=-1
  if np.ptp(q[:,1])>np.ptp(q[:,0])*1.3 and c in [2,8,9]:q=q[:,::-1]
  uv=(q-q.min(0))/np.maximum(.0001,np.ptp(q,axis=0))
 u=(A([c%4,c//4])+.015+.97*A(uv)*[1,-1]+[0,.97])/4
 b=D.setdefault(key,{}).setdefault(c-13 if c>=16 else mat, [[],[],[],[]]);j=len(b[0])
 b[0].extend(a-P[key]);b[1].extend([n]*len(a));b[2].extend(u)
 for i in range(1,len(a)-1):b[3].extend([j,j+i,j+i+1])
def box(x,y,z,a,b,h,c,r=0):
 p=A([x,y,z]);d=A([a,b,h])/2;r=min(r,min(d)*.85)
 for i in range(3):
  j=(i+1)%3;k=(i+2)%3
  for s in S:
   v=[]
   for t,u in [(-1,-1),(1,-1),(1,1),(-1,1)]:
    q=d-r;q[i]=d[i]*s;q[j]*=t;q[k]*=u;v.append(p+q)
   face(v,c,A(v).mean(0)-p)
   if r:
    for t in S:
     v=[]
     for u,f in [(-1,j),(1,j),(1,k),(-1,k)]:
      q=d-r;q[f]+=r;q[i]*=u;q[j]*=s;q[k]*=t;v.append(p+q)
     face(v,c,A(v).mean(0)-p)
 if r:
  for s in S:
   for t in S:
    for u in S:face([p+(d-r+e*r)*[s,t,u] for e in np.eye(3)],c,A([s,t,u]))
def tube(a,b,r,c,N=8,R=None):
 a=A(a);b=A(b);w=b-a;w=w/np.linalg.norm(w);u=np.cross(w,[0,0,1] if abs(w[2])<.9 else [1,0,0]);u/=np.linalg.norm(u);v=np.cross(w,u)
 q=A([u*cos(t*2*pi/N)+v*sin(t*2*pi/N) for t in range(N)])
 l=a+r*q;h=b+(r if R is None else R)*q
 face(l,c,-w)
 if R!=0:face(h,c,w)
 for i in range(N):face([l[i-1],l[i],h[i]]+([] if R==0 else [h[i-1]]),c,q[i]+q[i-1])
def Z(x,y,z,h,r,c,N=8,R=None):tube((x,y,z),(x,y,z+h),r,c,N,R)
def save(name):
 data=bytearray();g=dict(asset={'version':'2.0'},scene=0,scenes=[{'nodes':[]}],nodes=[],meshes=[],materials=[],images=[],textures=[],bufferViews=[],accessors=[])
 def view(b):
  i=len(data);data.extend(b);data.extend(bytes(-len(data)%4));g['bufferViews'].append(dict(buffer=0,byteOffset=i,byteLength=len(b)));return len(g['bufferViews'])-1
 def acc(v,t):
  a=A(v,'<u4' if t=='SCALAR' else '<f4')
  if t=='VEC3':a=a[:,[0,2,1]]*[1.,1.,-1.];a=a.astype('<f4')
  g['accessors'].append(dict(bufferView=view(a.tobytes()),componentType=5125 if t=='SCALAR' else 5126,count=len(a),type=t,min=np.atleast_1d(a.min(0)).tolist(),max=np.atleast_1d(a.max(0)).tolist()));return len(g['accessors'])-1
 used=sorted(set(i for b in D.values() for i in b))
 for i in used:
  n=['Exterior','Interior','Pine','Glass','Lantern','FlameOrange','FlameGold'][i];p=dict(metallicFactor=0,roughnessFactor=.72);m=dict(name=n,pbrMetallicRoughness=p)
  if i<3:
   j=len(g['images']);g['images'].append(dict(name=n,mimeType='image/png',bufferView=view(Path(('../v3-storage-medbay/textures/' if False else 'textures/')+n+'.png').read_bytes())));g['textures'].append(dict(source=j));p['baseColorTexture']=dict(index=j)
  elif i==3:p.update(baseColorFactor=[1,.76,.46,.23],roughnessFactor=.13);m.update(emissiveFactor=[.72,.29,.055],alphaMode='BLEND',doubleSided=True)
  elif i>=5:
   rgb=[.88,.095,.001] if i==5 else [1,.63,.006]
   p['baseColorFactor']=rgb+[1];m['emissiveFactor']=rgb
  else:p['baseColorFactor']=[1,.65,.26,1];m['emissiveFactor']=[1,.48,.12] if i==3 else [1,.73,.32]
  g['materials'].append(m)
 total=0
 if False:ao=np.array(Image.open("source/AO.png").convert("L"))/255
 for j,(n,bs) in enumerate(D.items()):
  x,y,z=P[n].tolist();g['nodes'].append(dict(name=n,mesh=j,translation=[x,z,-y]));g['scenes'][0]['nodes'].append(j);pr=[]
  for i,(v,w,u,f) in bs.items():
   pr.append(dict(attributes=dict(POSITION=acc(v,'VEC3'),NORMAL=acc(w,'VEC3'),TEXCOORD_0=acc(u,'VEC2')),indices=acc(f,'SCALAR'),material=used.index(i)));total+=len(f)//3
   if False and i!=2:
    ids=(origins[n]+np.arange(len(f)//3) if name.startswith("source/") else offset+np.arange(total-len(f)//3,total));a=ao[ids//256*8+3,ids%256*8+4]
    if name.startswith("source/"):origins[n]+=len(f)//3
    weights=np.repeat(.67+.33*a,3);q=np.bincount(f,weights)/np.maximum(1,np.bincount(f))
    pr[-1]['attributes']['COLOR_0']=acc(np.column_stack([q,q,q,np.ones(len(q))]),'VEC4')
  g['meshes'].append(dict(name=n,primitives=pr))
 print(name,total,max((sum(len(v[3])//3 for v in bs.values()),n) for n,bs in D.items()))
 g['buffers']=[dict(byteLength=len(data))];js=json.dumps(g).encode();js+=b' '*(-len(js)%4)
 Path(name+'.glb').write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(js)+len(data),len(js),b'JSON')+js+struct.pack('<I4s',len(data),b'BIN\0')+data)
def smooth(b,start):
 v,w=b[:2];q={}
 for a,n in zip(v[start:],w[start:]):q[tuple(a)]=q.get(tuple(a),0)+n
 for i in range(start,len(v)):
  n=q[tuple(v[i])];w[i]=n/max(1e-9,np.linalg.norm(n))
B=box
kit={}
def begin(n):
 global name,D,P
 name=n;D={};P={};kit[n]=(D,P);obj(n)
def part(n,m=0,p=(0,0,0)):obj(n+'_'+name,p,m)
def beam(a,b,r,c):tube(a,b,r,c,6)
def light(x,y,z):
 prev=key;old=mat
 Z(x,y,z,.21,.69,6);Z(x,y,z+1.44,.56,.84,6,8,.28)
 for s in S:Z(x+s*.54,y,z+.2,1.26,.066,4,5)
 part('Glow');Z(x,y,z+.19,1.27,.53,17)
 obj(prev,P[prev],old)
def roof(w,d,y,h,rise,accent):
 part('Roof')
 W=w+1.35;L=d+1.25
 for s in S:
  # continuous ridge, mitred fascia
  for a,b,t,c in [(-L,L,0,9),(-L-.12,-L,.04,accent),(L,L+.12,.04,accent)]:
   def pt(x,v,k):return [s*x,y+v,h+rise*(1-x/W)+k]
   for z in [-.67,.04]:face([pt(x,v,z) for x,v in [(0,a),(W,a),(W,b),(0,b)]],c,[0,0,z])
   for v in [a,b]:
    face([pt(x,v,z) for x,z in [(0,-.67),(W,-.67),(W,.04),(0,.04)]],c,[0,v-(a+b)/2,0])
   face([pt(W,v,z) for v,z in [(a,-.67),(b,-.67),(b,.04),(a,.04)]],c,[s,0,0])
  for v in S:
   beam((0,y+v*(L+.13),h+rise-.47),(s*W,y+v*(L+.13),h-.47),.105,4)
  for j in range(9):
   v=-L+2*L*(j+.3)/9
   Z(s*(W-.24),y+v,h+.14,-random.uniform(1.11,1.95 if name=="RangerTower" else 2.44),random.uniform(.1,.23),7,5,0)
 # loft a rounded snowy cap with dipping hems
 mesh=D[key][0];start=len(mesh[0]);last=None
 for j in range(19):
  v=(j-9)/9;ring=[]
  for i in range(17):
   u=(i-8)/8;edge=max(abs(u),abs(v));wave=.14*sin(i*2+j)+.12*cos(j*2-i)
   x=u*(W+.44+wave*.5);yy=y+v*(L+.57+wave)
   z=h+rise*(1-abs(u))+.87+.18*cos(i+j*.7)+wave*.45-.38*edge**10
   ring.append(A([x,yy,z]))
  if last:
   for i in range(16):face([last[i],last[i+1],ring[i+1],ring[i]],7,[0,0,1])
  for a,b in (list(zip(ring,ring[1:])) if abs(v)==1 else [])+([(last[0],ring[0]),(ring[-1],last[-1])] if last else []):
   def lip(p,k):
    x,l,z=p;return [x*k,y+(l-y)*k,h+rise*(1-abs(x)/W)-.14+.16*sin(x*1.6+l*1.3)]
   mid=[lip(p,1.008) for p in (a,b)];low=[lip(p,.94) for p in (a,b)]
   n=(a+b)/2-[0,y,0];n[2]=0
   face([a,b,*mid[::-1]],7,n);face(mid+low[::-1],7,[0,0,-1])
  last=ring
 smooth(mesh,start)
def gable(w,y,h,r,c):
 for side in S:face([[-w,y+side*.35,h],[w,y+side*.35,h],[0,y+side*.35,h+r]],c,[0,side,0])
exec(Path('source/detail.py').read_text())
def finish():detail();save('exports/'+name)
def post(x,y,z,h,c=9):
 B(x,y,z+h/2,1,1,h,c)
 for t in [.52,h-.52]:B(x,y,z+t,1.16,1.16,.58,6);B(x,y,z+t+.28,1.2,1.2,.1,4)
def stair(x,y,z,s,n,r,t,w=5.5):
 for i in range(n):B(x+s*t*(i+.5),y,z+r*(i+1)-.29,t+.04,w,.58,2)
 for a in S:
  Y=y+a*(w/2+.02)
  beam((x,Y,z-.12),(x+s*t*n,Y,z+n*r-.12),.43,9)
  beam((x,Y,z+3),(x+s*t*n,Y,z+n*r+3),.18,8)
  for i in [0,n/2,n]:Z(x+s*i*t,Y,z+i*r-.3,3.45,.15,9,6)
def pane(x,y,z,w,h):
 part('Glass');B(x,y,z,w,.13,h,16)
 obj(name)
 if name!='ForestLodgeCamp' or y<0:
  for t in S:
   if name=="LumberMill" and y<0 and (x-19)*t<0:continue
   X=x+t*4.12
   B(X,y-.44,z,1.6,.36,h,0 if z<14 else 10)
   for k in S:B(X,y-.65,z+k*h*.34,1.6,.12,.28,4)
  B(x,y-.48,z-h/2,6.4 if name=="LumberMill" else 7.45,1.18,.37,9)
 obj(name)
 for s in S:
  B(x+s*w/2,y,z,.38,.95,h+.3,9)
  B(x,y,z+s*h/2,w+.75,1.18,.36,2)
 B(x,y,z,.22,.36,h,4);B(x,y,z,w,.38,.2,4)
def wall(x,y,z,w,h,door=True,c=8):
 for s in S:
  X=x+s*(w/4+1.5) if door else x+s*w/4
  W=w/2-3 if door else w/2
  for i in range(10):
   H=h/10;v=z+(i+.5)*H
   if W>=8 and 3<=i<7:
    for a in S:B(X+a*(W/4+1.5),y,v,(W-6)/2,.76,H-.042,c)
   else:B(X,y,v,W,.76,H-.042,c)
  if W>=8:pane(X,y,z+h*.5,6,h*.4)
 if door:
  B(x,y,z+h-.75,6,1,1.5,9)
  for s in S:B(x+s*3.15,y,z+h/2,.5,1,h,2)
def bench(x,y,z,w=7):
 B(x,y,z+2.8,w,2.6,.44,2,.08)
 for s in S:B(x+s*(w/2-.55),y,z+1.3,.65,2.3,2.6,9)
 B(x,y,z+.55,w-.5,2,.25,8)
def rail(a,b,z):
 for h in [.9,3.1]:beam((*a,z+h),(*b,z+h),.24,8)
 for p in np.linspace(a,b,1+math.ceil(math.dist(a,b)/5)):Z(*p,z,3.35,.29,9,6);Z(*p,z+3.3,.19,.36,7)
begin('RangerTower')
for i in range(4):
 s=(-1)**i;stair(-5*s,1 if i%2==0 else -5,[0,6.5,13,20][i],s,10,[.65,.65,.7,1][i],1,6)
 if i<3:B(s*7.9,-2,[6.5,13,20][i]-.4,5.8,12,.8,8)
for s in S:B(s*8.5,2.5,29.7,7,33,.6,8)
B(0,4,29.55,10,12,.9,8);B(0,14.5,29.55,10,9,.9,8);B(0,-11,29.55,10,6,.9,8)
wall(0,3,30,11,10.5);wall(0,12.5,30,11,10.5,False)
for s in S:
 x=s*5.45
 for z in [31.5,39]:B(x,7.75,z,.8,10,3,0)
 part('Glass');B(x,7.75,35.25,.25,10,4.5,16);obj(name)
 for y in [3,5.5,7.75,10,12.5]:B(x,y,35,.85,.36,10,9)
 for y in [-8.65,4.65]:
  post(8*s,y,0,30)
  beam((8*s,y,23),(10.6*s,y+(11 if y>0 else -5),29.4),.49,9)
 for i in range(3):
  for a in S:beam((-8,-2+6.65*s,10*i+5+a*4.5),(8,-2+6.65*s,10*i+5-a*4.5),.33,8)
 rail((12*s,-14),(12*s,19),30);rail((-12,2.5+s*16.5),(12,2.5+s*16.5),30)
for y in [3,12.5]:gable(6,y,40.5,3,0)
bench(0,10.8,30,9);light(3,10.8,33)
roof(6,5.1,7.75,41,3,10)
obj(name)
for z,r,c,h,R in [(43,2.8,6,1.9,2.3),(44.9,2.4,4,.4,2.4),(45.3,2,17,4,2),(49.3,2.8,10,2,.4),(51.3,.5,4,1,0)]:
 obj('Lamp_Beacon' if c==17 else name);Z(0,7.75,z,h,r,c,8,R)
for a in range(6):Z(2*cos(a*pi/3),7.75+2*sin(a*pi/3),45,4.7,.15,6)

def maps(x,y,z):
 B(x,y,z+.05,2.9,1.65,.1,11)
 for i in range(3):B(x-.95+i*.9,y,z+.12,.7,1.2,.05,12 if i==1 else 0)
 for i in range(3):B(x-2.4,y,z+.16+i*.32,1.3,1.8,.32,[10,3,1][i])
maps(0,10.8,33.02)
for i in range(3):
 s=(-1)**i;h=[6.5,13,20][i]
 beam((8*s,-8.7,h-1),(8*s,4.7,h-1),.49,9)
 rail((10.79*s,-8),(10.79*s,4),h)
for s in S:
 B(s*8,-9.65,27,1,2.3,.4,9);light(s*8,-10,27.2)
finish()
def turn(n,dx=0,dy=0):
 for v,w,u,f in D[n].values():
  v[:]=[A([dx+y,dy-x,z]) for x,y,z in v];w[:]=[A([y,-x,z]) for x,y,z in w]
def ridge(w,d,h,r,c=10,x=0,y=0):
 roof(d/2,w/2,0,h,r,c);turn(key,x,y)
 part('Truss')
 for s in S:gable(d/2+.6,s*w/2,h-.55,r,c)
 turn(key,x,y);obj(name)
def hearth(x,y,h):
 B(x,y,h/2,6,3,h,5)
 for i in range(int(h)):
  for s in S:B(x+s*1.5,y-1.55,i+.5,2.96,.45,.96,12 if i%3 else 5,.08)
 for s in S:B(x+3*s,y-2,3,1.2,2,6,5,.1)
 B(x,y-2,6,8,2.8,.6,2,.1);B(x,y-2,2.7,5,.55,5.4,6)
 B(x,y-2.3,.4,8,3,.8,5)
 part('Lamp_Fire')
 for i in range(7):Z(x-2+i*.65,y-2.8,.8,1.5+sin(i*2)*.68,.46,18+i%2,6,0)
 obj(name);B(x,y,h,7,4,1,6);B(x,y,h+.65,7.2,4.2,.45,7,.14)
begin('LumberMill')
B(0,0,.25,60,36,.5,9)
for x in [-30,-15,0,15,30]:
 for s in S:
  post(x,s*17.5,0,23)
  for a in S:
   if abs(x+a*5)<31:beam((x,s*17.5,16),(x+a*5,s*17.5,22),.43,8)
 B(x,0,22,1,36,1,9)
for s in S:B(0,17.5*s,21.5,61,1,1.8,10)
B(19,7,11.6,22,21,.8,2)
wall(19,-3,.5,22,10.7)
for x in [8,30]:B(x,7.25,5.85,.7,20.5,10.7,8)
wall(19,17.5,.5,22,10.7,False)
stair(-8,10,.5,1,16,11.5/16,1,6)
rail((8,-3),(30,-3),12);rail((8,-3),(8,6.9),12)
ridge(60,36,23,6)
for x in [-27,-6]:
 for y in [-4,4]:post(x,y,.5,4)
for s in S:B(-14,s*3.8,4.5,32,.75,.66,6)
for x in [-26,-21,-16,-11,-6]:B(x,0,4,1,9,.6,8)
tube((-28,0,6),(-11,0,6),1.72,9,12)
for x in [-28.03,-10.97]:tube((x-.04,0,6),(x+.04,0,6),1.45,2,12)
for y in [-4,4]:post(-6,y,4.5,7)
tube((-6,-5,10),(-6,5,10),.7,4)
tube((-6,-.36,10),(-6,.36,10),5.6,5,32)
for i in range(26):
 a=i*pi/13;tube((-6+5.4*cos(a),0,10+5.4*sin(a)),(-6+6.3*cos(a+.055),0,10+6.3*sin(a+.055)),.56,12,4,.08)
for s in S:tube((-6,s*.34,10),(-6,s*.65,10),1.72,10,12)
for x,y,z in [(19,14,.5),(25,15,12),(-21,14,.5)]:
 bench(x,y,z,9);light(x+3,y,z+3);maps(x,y,z+3.02)
Z(24,10,12,32,2,6,10,1.6)
for z in [31,36,41,43]:Z(24,10,z,1,2.1,10 if z<43 else 4,10)
for s in S:
 B(-17,17.25*s,19,13,1,2.8,9)
 for j in range(5):beam((-22+2.4*j,17.82*s,18),(-20.8+2.4*j,17.82*s,20),.31,2)
 B(7,17.5*s,16,1,1.1,10,9)
 B(7,17.5*s,12,2,2,.5,4);light(7,17.5*s,12.25)
finish()
def slat(a,b,w,d,c):
 a=A(a);b=A(b);u=b-a;u=u/np.linalg.norm(u);v=np.cross(u,[0,1,0]);v/=np.linalg.norm(v);q=np.cross(v,u)
 rings=[[p+v*i*d/2+q*j*w/2 for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]] for p in (a,b)]
 for p in rings:face(p,c,np.mean(p,0)-(a+b)/2)
 for i in range(4):
  p=[rings[j][k] for j,k in [(0,i-1),(0,i),(1,i),(1,i-1)]];face(p,c,np.mean(p,0)-(a+b)/2)
def lash(x,y,z):
 for i in range(3):Z(x,y,z+i*.22,.19,.76,2,8)
def flag(x,y,z):
 B(x,y,z,4,.28,6,10)
 for a in S:
  slat((x+a*1.6,y-.18,z+1),(x,y-.18,z-.4),.22,.48,3)
  B(x+a*1.2,y,z-3.5,1.6,.28,1,10)
 B(x,y-.2,z+1.25,.74,.23,.74,4)
for size,w,d in [('Large',12,11),('Small',8,8)]:
 begin('RaiderTent_'+size)
 B(0,0,.15,w*2,d*2,.3,13)
 B(0,d,4,w*2,.45,8,1)
 for s in S:
  B(w*s,0,4,.44,d*2,8,10)
  B((w+3)*s/2,-d,4,w-3,.5,8,10)
  post(3.55*s,-d,0,11);lash(3.55*s,-d,7)
  for y in [-d,d]:
   beam((s*w,y,7.8),(0,y,14),.4,9)
   gable(w,y,8.7,5.3,10) if s==1 else None
   if y<0:B(s*(w+3)/2,y,8.35,w-3,.6,.7,10)
   else:B(0,y,8.35,2*w,.6,.7,1) if s==1 else None
   beam((s*w,y,8),(s*(w+3),y,0),.11,2)
   Z(s*(w+3),y,0,1.6,.29,9)
  for j in range(5):
   y=(j-2)*d*.42
   slat((0,y,14),(s*(w+1),y,7.5),d*.43,.48,10 if j%3 else 1)
   slat((0,y,14.35),(s*w*.65,y,10.12),d*.43,.6,7)
  slat((s*w*.71,0,9.8),(s*w*.94,0,8.4),2.5,.83,13)
  for j in range(3):B((w-1.6)*s,-d-.31,2+j*1.22,3,.25,1.1,9 if j==1 else 8)
  bench(4*s,d-2,.3,6)
 light(5,d-2,3.32);maps(-3.5,d-2,3.32)
 B(0,0,14,.67,2*d+2,.7,9)
 for s in S:
  slat((s*1.65,-d-.45,11.4),(0,-d-.45,10),.27,.48,3)
 B(0,-d-.42,11.45,.69,.26,.69,4)
 B(0,-d,8.95,6.6,.8,.72,9)
 for x in [-w,w]:
  for y in [-d,d]:lash(x,y,7.3)
 finish()
begin('RaiderBarricade')
for s in S:
 beam((s*4,-2,0),(s*4,2,6),.51,9);beam((s*4,2,0),(s*4,-2,6),.51,8)
for i in range(4):B(0,-.3,1.6+i,13,.5,.97,[9,8,10,8][i])
for x in [-4,4]:lash(x,0,2.7)
finish()
begin('RaiderGate')
for s in S:
 for x in [6,7.3]:
  Z(s*x,0,0,15,.72,9,7);lash(x*s,0,11)
 beam((s*6,0,7),(s*3,0,12),.42,8)
B(0,0,12.5,19,1.2,2,8);B(0,0,13.7,19.4,1.45,.5,7)
flag(0,-.71,13);finish()
begin('RaiderWatchPlatform')
B(5,0,9.6,12,12,.8,8)
for s in S:
 for x in [0,10]:B(x,s*5,5,1,1,10,9)
 beam((0,s*5,1),(10,s*5,9),.42,8)
 B(5,s*5.7,13,12,.5,.5,8)
 for x in [0,10]:B(x,s*5.7,11.5,.5,.5,3,9)
B(10,0,13,.5,12,.5,8)
stair(-13,0,0,1,12,10/12,1,6)
flag(5,-6,8);finish()
begin('RaiderCage')
for s in S:
 for i in range(-6,7,2):
  Z(7*s,i,0,11,.32,8,6)
  if s==1 or abs(i)>3:Z(i,6*s,0,11,.33,9,6)
 for z in [.6,10.4]:
  B(s*7,0,z,1,13,1,9)
  if z>1 or s==1:B(0,s*6,z,15,1,1,8)
 for x in [-3.6,3.6]:post(x,s*6,0,11)
bench(0,4,0);part('Door',p=(-3,-6,0))
for i in range(-3,4):Z(i,-6,0,9.8,.29,8,6)
for z in [1,8.8]:B(0,-6,z,6.6,.9,.75,0)
B(2.8,-6.48,4,1,.6,1.4,4);finish()
begin('RaiderBanner')
post(0,0,0,14);B(0,0,13,6,1,.6,9);lash(0,0,12);flag(0,-.56,10);finish()
begin('LootSack')
for z,h,r,R,c in [(0,.7,1,1.38,2),(.7,1.5,1.38,1.15,2),(2.2,.7,1.15,.38,2),(2.86,.32,.53,.53,10),(3.18,.64,.36,.87,2)]:Z(0,0,z,h,r,c,9,R)
B(0,-1.26,1.27,.88,.23,.97,13);finish()
for n,w,d,h,door,c in [('LootChest',6,3.6,3,0,10),('ToolLocker',4,3,8,1,0),('SupplyCrate_Open',5,4,4,0,8),('Cupboard',6,3,7,1,9)]:
 begin(n)
 for s in S:B(s*(w/2-.15),0,h/2,.3,d,h,c)
 B(0,0,.15,w,d,.3,6);B(0,d/2-.15,h/2,w,.3,h,c)
 if door:
  for i in range(1,4):B(0,0,h*i/4,w,d,.24,2)
  B(0,0,h-.15,w,d,.3,c);part('Door',p=(-w/2,-d/2,0))
  for z in [1,h-2]:Z(-w/2,-d/2,z,1,.21,4)
  B(0,-d/2,h/2,w,.36,h,c,.09)
  for i in range(4):B(0,-d/2-.22,h-1-i*.33,w*.7,.13,.13,6)
  B(w/2-.58,-d/2-.33,h/2,.32,.43,1.5,4)
 else:
  B(0,-d/2+.15,h/2,w,.3,h,c)
  for s in S:
   for a in S:B(w*.34*s,a*d/2,h/2,.45,.2,h,6)
   tube((w*.34*s-.4,d/2,h),(w*.34*s+.4,d/2,h),.18,4)
   for i in [1,2]:B(w*.34*s,-d/2-.13,h*i/3,.25,.14,.25,4)
  part('Lid',p=(0,d/2,h));B(0,0,h+.26,w+.22,d+.2,.56,c,.1)
  for s in S:B(s*w*.34,0,h+.31,.45,d+.26,.64,6)
  B(0,-d/2-.22,h,.86,.3,1.13,4);B(0,-d/2-.4,h,.23,.12,.4,6)
  if n=='SupplyCrate_Open':
   a=-1.86;rot=A([[1,0,0],[0,cos(a),-sin(a)],[0,sin(a),cos(a)]])
   for v,norm,uv,f in D[key].values():v[:]=A(v)@rot.T;norm[:]=A(norm)@rot.T
 finish()
begin('HuntersLodge')
B(0,0,.25,44,30,.5,8)
wall(0,-9,.5,44,11.5);wall(0,15,.5,44,11.5,False)
for s in S:
 for j in range(10):
  for Y,L in ([(3,24)] if j not in range(3,7) else [(-4.5,9),(10.5,9)]):B(s*21.7,Y,1.075+1.15*j,.66,L,1.15,8)
 for x in [7,21.6]:post(s*x,-14.5,0,11)
for y,l in [(-5,8),(10,10)]:B(6,y,6,.61,l,12,9)
for x in [8.5,19.5]:B(x,6,6,5,.62,12,9)
B(14,6,11,6,.62,2,9)
B(6,2,11,.61,6,2,9)
ridge(44,30,12,8,0)
B(0,-14.5,11.45,45,1,1.5,9)
hearth(-10,13,21)
for x,y in [(14,13.05),(15,-6),(-15,-6)]:
 bench(x,y,.5,10);maps(x,y,3.52);light(x+3,y,3.5)
B(-8,1,.56,10,9,.12,13)
for s in S:
 B(-8+s*4,1,1.3,2,7,1.6,9);B(-8+s*4,1,2.3,2.3,7,.6,1,.14)
for s in S:
 for y in [-8.8,3,14.7]:post(s*21.85,y,0,12)
 for z in [4,8.5]:B(21.99*s,3,z,1,7,.62,9)
 part('Glass');B(22.5*s,3,6,.12,6,4.6,16);obj(name)
 for y in [0,3,6]:B(22.6*s,y,6,.3,.32,4,2)
 B(22.6*s,3,6,.32,6,.31,2)
 B(s*7,-15.1,7,1.2,1.7,.45,9);light(s*7,-15.4,7.22)
 B(s*14,-14.5,11,13,1.1,.44,4)
finish()
begin('LogStack_Large')
for j in range(4):
 for i in range(5-j):
  y=(i-2+j/2)*2.2;z=1.1+j*1.89;a=8+sin(i*3+j)
  tube((-a,y,z),(a,y,z),1.12,9,8)
  for s in S:tube((s*a,y,z),(s*(a+.08),y,z),.93,2,6)
for x in [-5,5]:
 for s in S:beam((x,s*5.22,.5),(x,0,8),.16,2)
finish()
begin('Stump')
Z(0,0,0,3,2.5,9,10,1.72);Z(0,0,3,.12,1.55,2,10)
for i in range(7):tube((0,0,2.7),(3*cos(i*.898),3*sin(i*.898),.42),.9,9,6,.43)
for r in [.5,1,1.3]:
 for i in range(10):tube((r*cos(i*pi/5),r*sin(i*pi/5),3.12),(r*cos((i+1)*pi/5),r*sin((i+1)*pi/5),3.12),.035,8,4)
finish()
for k in range(2):
 begin('SnowDrift_'+'AB'[k])
 for i in range(4+k):
  x=i*3-5;y=sin(i*3.8)*2;h=1.4+(.6+k)*sin(i*.7)
  Z(x,y,0,h,4.8,7,10,2.7);Z(x,y,h,.54,2.7,7,10,.82)
 finish()
begin('FootBridge')
for i in range(16):B(i*1.5-11.25,0,.61,1.49,8,.48,8 if i%3 else 2)
for s in S:
 B(0,s*3,.27,24,.7,.54,9)
 rail((-11.5,3.65*s),(11.5,3.65*s),.84)
finish()
begin('TrailMarker')
post(0,0,0,11)
B(0,0,10.9,6,1,.66,9);B(0,0,11.37,6.2,1.2,.36,7,.09)
for i in range(2):
 B(0,-.65,6-i*2,5,.44,1.6,[0,10][i])
 for s in S:slat(((-1)**i,-.92,6-i*2+s*.56),(2*(-1)**i,-.92,6-i*2),.2,.26,3)
Z(2,0,9.9,.8,.12,6);light(2,0,7.94);finish()
begin('WreckedWagon')
B(0,0,2.5,12,6,.55,9)
for s in S:
 for i in range(3):B(0,2.8*s,3.3+i,12-i*(s+1),.4,1,10 if i==2 else 8)
 for x in [-4,4]:B(x,2.53*s,4,.43,.48,4,9)
for x in [-4,4]:
 tube((x,-4,2),(x,4,2),.38,6)
 for s in S:
  if x==4 and s==-1:continue
  for i in range(8):
   def pt(i):return (x+1.85*cos(i*pi/4),s*3.65,2+1.85*sin(i*pi/4))
   tube(pt(i),pt(i+1),.22,6,5)
   if i<4:tube(pt(i),pt(i+4),.12,2,4)
for s in S:beam((-6,s*2,2.4),(-12,s,.22),.26,8)
B(-4,0,3.2,4,5,1,7,.32);finish()
begin('DeadPine')
Z(0,0,0,24,1.5,9,8,.2)
for i in range(12):
 a=i*2.4;h=5+i*1.38;r=7-i*.35
 p=(r*cos(a),r*sin(a),h+2)
 tube((0,0,h),p,.46,9,6,.2);tube(p,(p[0]*1.15,p[1]*1.15,h+4),.25,9,5,.05)
 if i%2: tube((0,0,h+.38),A(p)+[0,0,.17],.23,7,5,.1)
finish()
begin('PineCluster_Far');obj(name,m=2)
for i,(x,y) in enumerate([(-11,0),(-6,6),(0,-3),(4,5),(11,0),(0,10)]):
 h=[22,29,32,26,21,35][i]
 Z(x,y,0,6,.85,9,4)
 Z(x,y,h*.61,h*.39+.4,h*.106,1,6,0)
 Z(x,y,h*.79,h*.21+.4,h*.082,7,6,0)
 for j in range(2):
  z=4+j*.34*h;r=h*(.23-.066*j)
  Z(x,y,z,(h-z)*(.7 if j==0 else 1),r,j,5,0)
  H=(h-z)*(.7 if j==0 else 1)
  for k in range(5):
   a=pi/2+k*2*pi/5;b=a+2*pi/5
   def snow(t,f):return [x+r*f*1.026*cos(t),y+r*f*1.026*sin(t),z+H*(1-f)+.07]
   face([snow(a,.52+.33*(k%2)),snow(b,.52+.33*((k+1)%5%2)),[x,y,z+H]],7,[0,0,1])
finish()
begin('ForestLodgeCamp')
B(0,0,.3,70,40,.6,8)
wall(0,-12,.6,70,12);wall(0,20,.6,70,12,False)
for y in [-12,20]:wall(0,y,12.6,70,12,False,0)
for s in S:
 for j in range(20):
  for Y,L in ([(4,32)] if j not in range(11,15) else [(-10.25,3.5),(-1,5),(9,5),(18.25,3.5)]):B(s*34.75,Y,1.2+j*1.2,.8,L,1.18,8 if j<10 else 0)
 for y in [-12,0,10,20]:post(s*34.65,y,0,25)
 B(s*28,0,12,14,24,1.2,2)
 rail((s*21,-2.8 if s<0 else -11),(s*21,10),12.6)
 for y in [-11,10]:post(s*21,y,0,12)
 for x in [7,22,34]:
  post(s*x,-19,0,12)
  for t in S:
   if x+t*4<35:beam((s*(x+t*4),-19,11.7),(s*x,-19,8),.4,8)
  B(s*x,-19.9,7,.88,1.8,.35,4);light(s*x,-20.35,7.17)
B(0,15,12,70,10,1.2,2)
stair(-4,-6,.6,-1,17,12/17,1,6)

rail((-21,10),(21,10),12.6)
B(0,-19,12,72,1,1,9)
for i in range(7):
 y=-20+i*1.34;z=12.5+i*.54
 B(0,y,z,72,1.42,.84,0);B(0,y,z+.66,72.3,1.44,.68,7)
for y in [-19]:
 B(0,y,14.8,24,1,5.7,9,.18);B(0,y-.5,14.8,23,.32,4.95,4,.12);B(0,y-.72,14.8,22.4,.3,4.4,1,.1)
for x in [-10,10]:B(x,-15.5,15,.6,7,.6,9)
ridge(70,32,25,11,0,y=4)
hearth(0,18,33)
B(17,2,2.6,12,3,4,0);B(17,2,4.8,13,4,.5,2,.12)
for z in [1.2,4]:B(17,.42,z,12,.21,.3,4)
B(0,2,.68,10,24,.16,13)
for x,y,z in [(-27,6,.6),(-28,16,12.6),(27,16,12.6),(27,-8,.6),(17,2,2.03)]:
 if z!=2.03:bench(x,y,z,10)
 light(x+3,y,z+3.02);maps(x,y,z+3.02)
for x in [-14,14]:
 Z(x,2,20,16,.14,6)
 for z,r,c,h in [(19,2,4,.4),(19.4,1.5,17,2),(21.4,2,6,.38)]:
  obj('Lamp_Hall' if c==17 else name);Z(x,2,z,h,r,c,10)
for s in S:
 for x in [7,22,34]:
  post(s*x,-12.37,12.6,12.3)
  beam((s*x,-12.5,20),(s*(x-4),-12.5,24),.34,2)
 for z in [12.5,24.4]:B(0,4+s*16.35,z,71,.64,.56,2)
 B(s*14,-12.36,18,4,.7,6,10)
 for a in S:slat((s*14+a*1.7,-12.79,19),(s*14,-12.79,17),.35,.55,3)
 B(s*14,-12.76,19.5,.76,.24,.76,4)
 for y in [-6,4,14]:
  for t in S:B(s*35.1,y+t*2.52,16,.62,.38,5.5,9);B(s*35.1,y,16+t*2.46,.75,5.5,.48,2)
  part('Glass');B(s*35.36,y,16,.16,4.8,4.8,16);obj(name)
  B(s*35.5,y,16,.24,.4,5,2);B(s*35.5,y,16,.24,5,.4,2)
for x in [-27,27]:
 B(x,-12.55,7,1,2,.5,9);light(x,-13,7.25)
finish()
begin('RepairShed')
for s in S:
 for x in [-35,-21,-7,7,25,35]:post(x,17*s,0,26,0)
 for a,b in [(-35,-21),(-21,-7),(-7,7),(7,25),(25,35)]:
  if a==7 and s==1:continue
  x=(a+b)/2
  for i in range(10):
   if i not in [5,6]:B(x,s*17,1.25+i*2.5,b-a,.7,2.5,8 if i<5 else 0)
  part('Glass');B(x,s*17,15,b-a,.3,5,16);obj(name)
  for t in [.25,.5,.75]:B(a+t*(b-a),s*17,15,.36,.7,5,9)
  for z in [12.5,17.5]:B(x,s*17,z,b-a,1,.42,4)
 B(0,s*17,25.3,71,1.5,1.5,10)
 for x in [-35,35]:
  B(x,s*17,4,1.5,1.5,8,6)
  for z in [2,4,6]:B(x,s*17,z,1.56,1.56,.66,4)
for x in [-35,-21,-7,7,25,35]:
 B(x,0,25.2,1,35,1.3,9)
 for s in S:beam((x,0,25),(x,s*9,29),.35,2)
ridge(70,34,26,7)
for x in [-27,0,29]:
 B(x,-18,5,1,2,.5,9);light(x,-18.5,5.25)
for x in [-35,35]:
 for s in S:beam((x,0,32.3),(x,s*13,25.4),.36,9)
 B(x,0,28,1,9,3,1)
 for y in [-3,0,3]:B(x,y,28,1.12,1,2,4)
for x in [-30,-12,0,30]:
 B(x,18.65,1.4,7,3,2.8,0);B(x,18.65,3,7.3,3.3,.4,2);maps(x,18.65,3.2)
finish()
begin('RaiderBeacon')
Z(0,0,0,23,.57,9);Z(0,0,23,2,.88,4,6,0)
for s in S:
 beam((0,0,6),(s*3,0,.25),.45,8)
 beam((0,0,6),(0,s*3,.25),.45,8)
beam((-6,0,22),(6,0,22),.36,9)
for x in [-3,3]:
 flag(x,0,19);B(x,0,15,2,.27,3,10)
 B(x,-.16,16,1.4,.1,1,9)
for z in [4,12,22]:lash(0,0,z)
Z(0,0,7,2,1.3,6,10,3.3);Z(0,0,9,.48,3.5,4,10)
part('Glow')
for i in range(9):Z(2*cos(i*.7),2*sin(i*.7),9.46,2.65+1.12*cos(i*4),.96,18+i%2,6,0)
finish()
starts={};origins={}
def scene(label,items):
 global D,P
 D={};P={}
 for i,(n,x,y,z) in enumerate(items):
  d,p=kit[n]
  cursor=starts.get(n,0)
  for k,t in d.items():
   idx=k+'_'+str(i);origins[idx]=cursor;D[idx]=t;P[idx]=p[k]+[x,y,z]
 save('source/'+label)
camp=[('RaiderBeacon',-4,-7,0),('RaiderTent_Large',-13,10,0),('RaiderTent_Small',15,12,0),('RaiderWatchPlatform',20,-8,0),('RaiderGate',0,-21,0),('RaiderBanner',6,-5,0),('RaiderCage',-21,-11,0),('RaiderBarricade',-14,-21,0),('RaiderBarricade',14,-21,0),('LootSack',-8,-5,0)]
scene('Raid',camp)
scene('Distance',[('LumberMill',-114,0,0),('RangerTower',-53,0,0),('HuntersLodge',0,0,0),('ForestLodgeCamp',63,0,0)]+[(n,x+140,y,z) for n,x,y,z in camp])
scene('Props',[(n,x,y,0) for n,x,y in [('LootChest',-9,-13),('SupplyCrate_Open',0,-13),('Cupboard',8,-13),('ToolLocker',15,-13),('LootSack',-16,-13),('TrailMarker',-24,-9),('WreckedWagon',-14,0),('LogStack_Large',8,0),('Stump',23,0),('FootBridge',-14,12),('SnowDrift_A',9,12),('SnowDrift_B',25,12),('DeadPine',-30,14),('PineCluster_Far',0,29)]])
