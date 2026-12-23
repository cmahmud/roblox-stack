import numpy as np, math, random, json, struct, sys
from math import sin,cos,pi
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
stage=int(sys.argv[1])
random.seed(26);rng=np.random.default_rng(3)
# pine green, deep, ochre, cream, gold, steel, dark, snow, wood, walnut, red, ivory, blue, stripe, nameplate, vent
palette='28626a 163c45 c58851 f1d49b dfa653 526073 26313e e4f4ff ad633b 663c30 a44b40 f5e4bf 577786 963f37 163c45 2b4247'.split()
for k,name in enumerate(['Exterior','Interior','Pine']):
 im=Image.new('RGB',(1024,1024))
 for i,c in enumerate(palette):
  if k==1:c={1:'386551',5:'bc8939',12:'446991',14:'a96e48'}.get(i,c)
  if k==2:c={0:'234a37',1:'18392c'}.get(i,c)
  y,x=np.mgrid[:256,:256];noise=rng.normal(0,1,(256,256))
  edge=np.minimum.reduce([y,x,255-y,255-x])
  w=y+4*np.sin(x*.037+y*.05)+2*sin(i)+2*np.cos(.08*x+.1*y)
  v=noise*4+4*np.sin(x*.06+y*.03)-38*np.exp(-edge/9)+20*np.exp(-((edge-7)/2)**2)
  if i in (2,8,9):v+=7*np.sin(w*.44)+4*np.sin(w*1.3)+6*np.sin(w*.15)-17*(np.sin(w*.27)>.96)
  if i in (0,1,5):v+=55*((edge<11)&(noise>1.1))
  if i==13:v+=30*((x%64<11)|(y%64<11))+40*((x%64<3)|(y%64<3))
  if k==2 and i in [0,1]:v+=12*np.sin(x*.46+y*.2)-y*.12
  if k==1 and i==14:v=v*.65+4*np.sin(w*.5)+3*np.sin(w*.12)
  tile=Image.fromarray(np.clip(np.array(bytes_to_rgb:=list(bytes.fromhex(c)))+v[:,:,None],0,255).astype('uint8'))
  d=ImageDraw.Draw(tile)
  if i==15:
   for j in range(32,226,24):d.rounded_rectangle((25,j,230,j+13),5,'#125632',outline='#668082',width=3)
  if i==14 and k==0:
   d.rounded_rectangle((6,8,249,247),22,outline='#e6b766',width=6)
   font=ImageFont.truetype('/System/Library/Fonts/Supplemental/Georgia Bold.ttf',65)
   for j,t in enumerate(['W','03']):d.text((128,76+j*102),t,'#ffe3a5',font,anchor='mm')
  im.paste(tile,(256*(i%4),256*(i//4)))
 if not Path('textures/'+name+'.png').exists():im.save('textures/'+name+'.png')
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
   j=len(g['images']);g['images'].append(dict(name=n,mimeType='image/png',bufferView=view(Path(('../v3-storage-medbay/textures/' if i==2 else 'textures/')+n+'.png').read_bytes())));g['textures'].append(dict(source=j));p['baseColorTexture']=dict(index=j)
  elif i==3:p.update(baseColorFactor=[1,.76,.46,.105],roughnessFactor=.13);m.update(alphaMode='BLEND',doubleSided=True)
  elif i>=5:
   rgb=[.88,.095,.001] if i==5 else [1,.63,.006]
   p['baseColorFactor']=rgb+[1];m['emissiveFactor']=rgb
  else:p['baseColorFactor']=[1,.65,.26,1];m['emissiveFactor']=[1,.48,.12] if i==3 else [1,.73,.32]
  g['materials'].append(m)
 total=0
 if stage==4:ao=np.array(Image.open("source/AO.png").convert("L"))/255
 for j,(n,bs) in enumerate(D.items()):
  x,y,z=P[n].tolist();g['nodes'].append(dict(name=n,mesh=j,translation=[x,z,-y]));g['scenes'][0]['nodes'].append(j);pr=[]
  for i,(v,w,u,f) in bs.items():
   pr.append(dict(attributes=dict(POSITION=acc(v,'VEC3'),NORMAL=acc(w,'VEC3'),TEXCOORD_0=acc(u,'VEC2')),indices=acc(f,'SCALAR'),material=used.index(i)));total+=len(f)//3
   if stage==4 and i!=2:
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
   Z(s*(W-.24),y+v,h+.14,-random.uniform(1.11,2.44),random.uniform(.1,.23),7,5,0)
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
def wall(w,y,holes,c):
 for j in range(10):
  a=-w
  for x,r,lo,hi in holes+[(w,0,0,10)]:
   if lo<=j<hi:
    if x-r>a:B((a+x-r)/2,y,1.5+j,x-r-a,.72,1.009,c,.048)
    a=x+r
 for x,r,lo,hi in holes:
  for s in S:B(x+s*(r+.14),y,1+(lo+hi)/2,.28,1.03,hi-lo+.46,3,.04)
  for k in ([lo-.13,hi+.13] if lo else [hi+.13]):B(x,y,1+k,2*r+.94,1.21,.26,9,.045)
  if lo:
   B(x,y,1+(lo+hi)/2,.15,.31,hi-lo,3);B(x,y,1+(lo+hi)/2,2*r,.31,.16,3)
   part('Glass');face([[x+i*r,y,1+z] for i,z in [(-1,lo),(1,lo),(1,hi),(-1,hi)]],16,[0,1,0]);obj(name)
def cabin(n,w,d,c):
 begin(n);f=-d+(3 if w>5 else 1.65);b=d-.35
 B(0,0,-.39,2*w,2*d,2.22,5,.14)
 for j in range(int(w)):
  if w==5 and j==2:
   for y in [-2,4]:B(0,y,.85,1.99,6 if y<0 else 2,.3,8)
   continue
  B(-w+1+2*j,0,.85,1.99,2*d,.3,8,.035)
 for s in S:
  for j in range(10):B(s*(w-.36),(b+f)/2,j+1.5,.72,b-f,1.009,8,.046 if w>5 else 0)
  B(s*(w-.36),(b+f)/2,11.28,.72,b-f,.6,9)
  for y in [f,b]:B(s*(w-.32),y,6,.98,.96,10.2,9,.08)
  B(s*(w-1),-d+.51,6,.55,.55,10,c,.07)
  for z in [1.5,10.3]:B(s*(w-1),-d+.51,z,.69,.69,.46,4,.04)
  beam((s*(w-1),-d+.51,8.7),(s*(w-3),-d+.51,10.8),.26,9)
 for y in [f,b]:
  gable(w+1.35,y,10.77,4.5,c)
  B(0,y,10.82,2*w+.21,1.02,.48,9,.07)
 holes=[(0,2.5,0,9)]
 if w>5:holes.extend([(s*w*.63,2,3,7) for s in S])
 wall(w-.39,f,sorted(holes),8);wall(w-.39,b,[(0,1.8,3,7)],8)
 B(0,f,9.55,5,.73,.9,9)
 B(0,-d-.55,.24,6.7,1.26,.52,9,.09)
 part('Door',0,(-2.5,f,1))
 for i in range(5):B(i-2,f,5.05,.994,.37,8.07,c,.04)
 for s in S:
  for z in [2,7.87]:B(0,f+s*.22,z,4.92,.12,.34,9,.035)
  tube((1.86,f,4.72),(1.86,f+s*.5,4.72),.21,4)
 obj(name)
 for i in (S if w>5 else []):
  B(i*3.45,f-.61,7.9,.23,.74,.23,6);light(i*3.45,f-.88,5.93)
 roof(w,d,0,11.4,4.5,c)
 if w==5:
  obj(name)
  # Recessed blue water and a chamfered ice lip in the cut floorboard
  Z(0,2,.72,.09,.96,1,12)
  for a,b,z,t in [(1.42,.97,1.015,1.07),(.97,.82,1.07,1.07),(.82,.78,1.07,.79)]:
   def ring(k,r,h):
    u,v=cos(k*pi/4),sin(k*pi/4)
    if r>1.4:r=1.055/max(abs(u),abs(v))
    return (r*u,2+r*v,h)
   for k in range(8):face([ring(k,a,z),ring(k+1,a,z),ring(k+1,b,t),ring(k,b,t)],7)
  Z(-2.72,1,2.48,.31,.81,2,9)
  for k in range(3):
   u,v=cos(k*2*pi/3),sin(k*2*pi/3)
   beam((-2.72+.61*u,1+.61*v,1.04),(-2.72+.42*u,1+.42*v,2.5),.13,9)
  Z(2.79,1,1,1.09,.49,5,8,.68);Z(2.79,1,2.09,.07,.7,4,8);Z(2.79,1,2.16,.01,.59,6,8)
  for t in S:beam((2.79+t*.64,1,2.05),(2.79,1,2.77),.047,6)
  tube((3.93,-2.42,4),(3.93,3.57,6.42),.105,2,6,.036)
  beam((3.93,-2.45,4),(3.93,-1.18,4.51),.16,9)
  tube((3.99,-1.12,4.24),(3.61,-1.12,4.24),.31,4,8)
  for y in [-1.7,2.6]:B(4.06,y,3.93+.404*(y+2.42),.53,.16,.16,6)
  B(-3.43,3.63,3,.99,1.35,.18,9)
  Z(-3.43,3.63,3.09,.17,.41,6,6);Z(-3.43,3.63,3.26,.78,.33,17,6);Z(-3.43,3.63,4.04,.34,.46,6,6,.14)
  return
 part('Trim')
 for s in S:
  for t in S:
   x=s*w*.63+t*2.89
   B(x,f-.47,6,1.07,.22,4.22,c,.055)
   for z in [4.4,7.6]:B(x,f-.61,z,1.12,.11,.16,4)
  B(s*w*.63,f-.64,3.94,4.61,.61,.22,7,.09)
  for i in range(5):
   x=s*(4+i*1.57);Z(x,-d-1.28,11.56+4.5*(1-abs(x)/(w+1.35)),-1.29-.68*sin(i*1.4)**2,.16,7,5,0)
  B(s*(w-.07),(f+b)/2,2,.33,b-f,.26,9)
  B(s*(w-.07),(f+b)/2,9.89,.33,b-f,.22,9)
  for j in range(4):B(s*(w-.57),-d+(j+.5)*d*.5,.31,1.13,d*.5-.02,.8,5 if j%2 else 12,.08)
 tube((0,f-.36,12.69),(0,f-.56,12.69),1.19,4,12)
 tube((0,f-.56,12.69),(0,f-.61,12.69),1.02,1,12)
 for a in range(3):
  dx=.72*cos(pi*a/3);dz=.72*sin(pi*a/3)
  beam((-dx,f-.68,12.69-dz),(dx,f-.68,12.69+dz),.09,11)
 part('Hearth',1)
 x=w-2.7;y=b-2.69
 B(x,y,1.17,4,4,.34,6,.08)
 for s in S:
  for t in S:Z(x+s*1.2,y+t*1.17,1.3,.8,.2,6)
 B(x,y,3.44,3.2,3,3,6,.22);B(x,y-1.51,3.48,2.42,.22,1.77,4,.1);B(x,y-1.66,3.48,2.1,.12,1.51,17,.04)
 for i in range(-2,3):B(x+.36*i,y-1.75,3.48,.09,.1,1.62,6)
 Z(x,y,4.9,7,.62,6)
 part('Chimney')
 for i in range(7):B(x,y,11.5+i,2.5,2.5,.99,[5,12][i%2],.12)
 B(x,y,18,3.07,3.07,.58,6,.09);B(x,y,18.43,3.2,3.2,.62,7,.24);Z(x,y,18.66,.56,.86,6)
 part('Furniture',1)
 x=-w+3.1
 for s in S:
  for t in S:B(x+s*1.94,2+t*4.1,4.62,.34,.34,7.24,9,.06)
 for z in [2.2,6.3]:
  B(x,2,z,4.1,8.3,.49,9,.1);B(x,2,z+.48,4,8,.58,11,.22);B(x,1,z+.77,4.12,6.1,.46,10 if z<4 else 1,.18);B(x,5,z+.91,3.41,1.62,.65,3,.29)
  B(x,3.59,z+1.01,3.97,.25,.04,3)
 x=w-3.36
 for s in S:
  for t in S:B(x+s*1.55,-2+t*2.3,2.42,.37,.37,2.84,9,.05)
 B(x,-2,3.94,3.86,5.44,.42,2,.08);light(x,-1,4.15)
 for i in range(3):Z(x-.8,-3,4.15+i*.14,.14,.6,11)
 for z in [5,7]:
  B(w-1.47,-2,z,1.59,5,.25,9,.04)
  for i in range(4):Z(w-1.5,-3.6+i,z+.12,.84,.39,[10,1,5,12][i]);Z(w-1.5,-3.6+i,z+.95,.15,.4,4)
 if w>10:
  for s in S:
   B(s*2.61,b-.62,6,.95,.46,5.33,10,.15)
   B(s*2.61,b-.63,5.29,1.05,.54,.25,4,.065)
   B(s*6,b-.49,6,.27,.25,10,9,.04)
   for j in range(3):
    tube((s*7+j*.69,b-2.74,1.38),(s*7+j*.69,b-.62,1.38),.36,9)
    tube((s*7+j*.69,b-2.74,1.38),(s*7+j*.69,b-2.79,1.38),.29,2)
  Z(0,5,10,5.9,.095,6);light(0,5,8)
  for j in range(4):
   B(-5+j*.86,b-1.13,4,.74,1,1.5,[1,10,12,5][j],.06)
  B(-3.69,b-1.12,3.14,4.41,1.49,.25,9,.07)
 B(0,1,1.04,5.12,7,.08,13)
cabin('Cabin_Large',15,12,0)
cabin('Cabin_Small',10,9,10)
cabin('FishingHut',5,5,0)
begin('StationShelter')
gable(14,4.6,10,3.22,0)
for i in range(10):B(0,4.6,i+1,28,.54,.99,0,.045)
for x in [-13,13]:
 for y in [-4,4]:
  B(x,y,4.38,.76,.76,11.76,9,.07)
  for z in [.63,9.8]:B(x,y,z,.93,.93,.5,4,.06)
  beam((x,y,8),(x*.81,y,10.46),.28,2)
 for z in [1,2,3]:B(x,0,z,.42,8,.85,0,.05)
B(0,-4,10.42,27,.8,.77,9,.1)
B(0,-4.55,9.75,12,.51,2.36,4,.11);B(0,-4.85,9.75,11.58,.19,1.98,1,.09)
for x in [-7,7]:
 for i in range(3):B(x,1.4+i*.83,2.01,10,.81,.33,2,.055)
 for i in range(2):B(x,3.58,3+i,10,.31,.85,8,.05)
 for s in S:
  B(x+s*4,2.55,1,.51,2.39,2,9,.05);B(x+s*4,3.89,3,.44,.36,3,9)
 Z(x,0,9,3.02,.1,6);light(x,0,7)
roof(14,5,0,10.98,2.65,0)
begin('TraderStall')
for s in S:
 for t in S:B(s*5.5,t*3.46,3.99,.51,.51,10.98,9,.055)
 B(0,s*3.46,9.19,12,.43,.48,4)
for i in range(9):B(0,3.56,i+.5,11,.41,.99,0,.05)
B(0,-3,1.6,11.4,1.7,3.2,10,.1);B(0,-3,3.32,12,2.32,.35,2,.08)
for j in range(11):
 x=(j-5)*1.16;c=10 if j%2==0 else 11
 B(x,0,9.64,1.16,9.8,.44,c,.09)
 B(x,-4.8,9.04,1.159,.3,1.48,c,.12)
 tube((x,-5,8.44),(x,-4.66,8.44),.58,c,10)
for x in [-3,0,3]:
 B(x,-3,3.78,2.68,1.65,.63,9,.07)
 for j in range(3):
  Z(x+j*.78-.78,-3,4,.8+.1*j,.36,[10,4,0][int(x/3)],8,.32)
  Z(x+j*.78-.78,-3,4.8+.1*j,.15,.34,3)
for z in [3,5]:
 B(0,2.71,z,10,1.4,.32,8,.06)
 for i in range(8):Z(i*1.2-4.2,2.62,z+.16,1.2,.48,[4,3,10,1][i%4],8,.35)
begin('PlatformSection')
for i in range(20):B(i-9.5,0,3.37,1,12,.46,8,.038)
for s in S:
 B(0,s*5.57,2.67,20,.79,1,9,.055)
 B(0,s*5.94,2.83,20,.12,.18,4)
 for x in [-8,0,8]:B(x,s*5.4,.45,1,1,3.9,9,.08)
B(0,5.51,3.73,20,.98,.43,7,.18)
begin('PlatformSteps')
for i in range(6):
 B(0,i-2.5,.6*i+.46,7,1,.28,8,.05)
 for s in S:B(s*2.8,i-2.5,.3*i+.16,.42,.95,.6*i+.32,9)
begin('LanternPost')
B(0,0,5,.62,.62,10,0,.07);B(.86,0,9.85,2.94,.59,.54,9,.05)
beam((0,0,8),(1.55,0,9.78),.15,4)
for z in [.32,1.22,9.38]:B(0,0,z,.89,.89,.48,4,.055)
B(.86,0,10.24,3.07,.77,.39,7,.16);Z(1.95,0,9,.66,.08,6);light(1.95,0,7)
begin('Campfire')
for s in S:
 tube((-3.5,s*4,.84),(3.5,s*4,.84),.89,9,10)
 for t in S:tube((3.5*t,s*4,.84),(3.54*t,s*4,.84),.73,2)
for i in range(11):
 a=i*2*pi/11;x,y=cos(a),sin(a)
 Z(x*2,y*2,-.07,.69,.66,5,7,.46)
 beam((x*1.49,y*1.49,.25),(.3*x,.3*y,1.55),.32,9)
 part('Glow');tube((x*.65,y*.65,.52),(x*.8,y*.8,2+sin(i*2)*.81),.48,18,6,0);obj(name)
part('Glow');tube((0,0,.64),(.32,0,3.55),.91,18,7,0)
for i in range(6):
 a=i*pi/3;x,y=cos(a),sin(a)
 tube((.86*x,.86*y,.66),(.88*x-.17*y,.88*y+.17*x,1.96+.37*cos(3*a)),.39,19,6,0)
begin('Crate')
B(0,0,1.6,3.2,3.2,3.2,8,.1)
for s in S:
 for t in S:B(s*1.54,t*1.54,1.6,.33,.33,3.2,9,.035)
 for z in [.23,2.97]:
  B(0,s*1.64,z,3.48,.28,.44,2,.04);B(s*1.64,0,z,.28,3,.44,2,.04)
 beam((-1.38,s*1.66,.4),(1.38,s*1.66,2.8),.17,2)
begin('Barrel')
Z(0,0,0,2,1.32,8,14,1.57);Z(0,0,2,2,1.57,8,14,1.32)
for z in [.15,1.2,2.61,3.67]:Z(0,0,z,.18,1.4+min(z,3.8-z)*.13,6,14)
Z(0,0,4,.09,1.19,2,14);Z(.7,0,4.09,.13,.21,9)
begin('Sled')
for s in S:
 B(0,s*1.41,.16,7,.28,.32,10,.06);beam((3.43,s*1.41,.17),(4.47,s*1.41,1.35),.17,10)
 for x in [-2,2]:B(x,s*1.41,.66,.31,.29,1.12,6,.04)
for i in range(5):B(0,(i-2)*.71,1.28,6.8,.68,.27,2,.05)
B(4.45,0,1.34,.31,3.21,.31,10,.06)
begin('Signpost')
B(0,0,3.71,.57,.57,7.42,9,.05)
for z,c,s in [(4.8,0,-1),(6.61,10,1)]:
 B(s*.65,-.41,z,6,.35,1.49,c,.07);B(s*.65,-.41,z+.82,6.05,.47,.25,7,.09)
 for x in [-.16,.16]:tube((x,-.57,z),(x,-.69,z),.09,4)
begin('FenceSection')
for s in S:
 B(s*4.58,0,2,.8,.82,4,9,.06);B(s*4.58,0,4.12,.84,.98,.44,7,.16)
for z in [1.36,3]:B(0,0,z,9,.41,.79,8,.07)
B(0,0,3.46,9,.48,.22,7,.08)
begin('WoodPile')
for i in range(3):
 for j in range(5-i):
  x=(j-2+i/2)*1.1;z=.56+i*.96
  tube((x,-1.6,z),(x,1.6,z),.56,9,8)
  for s in S:tube((x,s*1.6,z),(x,s*1.64,z),.44,2,7)
B(0,0,3,3.76,3.4,.58,7,.24)
for i in range(2):
 begin(['SnowRock_A','SnowRock_B'][i])
 for j in range(2+i):
  x=j*2;y=sin(j*4);r=2.51-j*.47;h=r*(.76+i*.62)
  Z(x-1-i,y,-.47,h+.47,r,5,11,r*.75);
  mesh=D[key][0];start=len(mesh[0]);last=None
  for rad,dz,wave in [(.68,-.44,.23),(.822,-.36,.29),(.859,-.12,.22),(.81,.19,.12),(.61,.46,.065),(.29,.57,.02)]:
   row=[]
   for k in range(11):
    a=k*2*pi/11;drop=.48*sin(3*a+j)+.46*cos(5*a-j)
    row.append([x-1-i-r*rad*sin(a),y+r*rad*cos(a),h+dz+wave*drop])
   if last:
    for k in range(11):face([last[k-1],last[k],row[k],row[k-1]],7)
   else:face(row,7,[0,0,-1])
   last=row
  for k in range(11):face([row[k-1],row[k],[x-1-i,y,h+.6]],7)
  smooth(mesh,start)
begin('FallenLog')
tube((-5,0,1),(5,0,1),1.06,9,12,.86)
for s in S:
 for j in range(3):tube((s*(5+j*.02),0,1),(s*(5.02+j*.02),0,1),.78-j*.23,[2,8,2][j],10)
 beam((s*2,0,1),(s*3,s*1.56,2.37),.26,9)
B(-.41,0,1.98,8.8,1.31,.48,7,.2)
import copy
def count(d):return sum(len(t[3])//3 for b in d.values() for t in b.values())
offset=0;origins={};starts={}
for n,(D,P) in kit.items():
 starts[n]=offset;save('exports/'+n);offset+=count(D)
if stage==5:
 D={};P={};obj('Occlusion');b=D.setdefault(key,{}).setdefault(0,[[],[],[],[]])
 for k,(d,p) in enumerate(kit.values()):
  for n,bs in d.items():
   for m,(v,w,u,f) in bs.items():
    for a in np.array(f).reshape(-1,3):
     i=len(b[0]);j=i//3
     b[0].extend([v[l]+p[n]+[k%5*48,k//5*48,0] for l in a]);b[1].extend(w[l] for l in a)
     b[2].extend((A([[.1,.1],[.9,.1],[.5,.95]])+[j%256,j//256])/256);b[3].extend(range(i,i+3))
 save('source/aoProxy')
def scene(label,items):
 global D,P
 D={};P={}
 for i,(n,x,y,z) in enumerate(items):
  d,p=kit[n]
  cursor=starts.get(n,0)
  for k,t in d.items():
   idx=k+'_'+str(i);origins[idx]=cursor;cursor+=count({k:t});D[idx]=t;P[idx]=p[k]+[x,y,z]
 save('source/'+label)
names=list(kit)
scene('buildings',[(names[i],x,y,0) for i,x,y in [(1,-16,13),(3,14,14),(2,-15,-25),(4,15,-16)]])
scene('props',[(names[i],x,y,0) for i,x,y in [(7,-12,8),(8,-4,3),(9,6,0),(10,10,0),(11,1,-5),(12,14,6),(13,6,8),(14,-12,-6),(15,10,-6),(16,-15,0),(17,-7,-12)]])
for label in 'ABC':
 raw=Path('../v3-storage-medbay/exports/Pine_'+label+'.glb').read_bytes()
 end=20+int.from_bytes(raw[12:16],'little');g=json.loads(raw[20:end])
 def read(i):
  a=g['accessors'][i];v=g['bufferViews'][a['bufferView']]
  return np.frombuffer(raw,dtype={5126:'<f4',5125:'<u4',5123:'<u2'}[a['componentType']],offset=end+8+v['byteOffset'],count=v['byteLength']//(2 if a['componentType']==5123 else 4)).reshape(a['count'],-1)
 n='Pine_'+label
 kit[label]=({n:{2:[read(i)[:,[0,2,1]]*[1,-1,1] for i in [0,1]]+[read(2),read(3).flatten()]}},{n:A([0,0,0])})
items=[(names[i],x,y,z) for i,x,y,z in [(0,-25,12,0),(1,28,18,0),(3,12,-13,3.6),(4,-3,8,0),(2,42,-8,0),(6,-20,-22,0),(8,-10,-1,0),(7,-25,-17,3.6),(7,28,-17,3.6),(14,-37,-3,0),(12,-12,-18,3.6),(11,-20,-14,3.6),(9,-26,-12,3.6),(10,-22,-11,3.6),(13,-31,-10,0),(17,32,-21,0),(15,-32,-21,0),(16,37,-19,0)]]
scene('camp-scene',items+[('PlatformSection',x,-13,0) for x in [-20,0,20]]+[('ABCBCABCBCAA'[i],x,y,0) for i,(x,y) in enumerate([(-44,-9),(-48,3),(-45,18),(-34,32),(-20,33),(-8,27),(5,24),(16,31),(35,30),(44,14),(51,3),(55,-12)])])
