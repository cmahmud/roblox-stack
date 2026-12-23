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
   for j in range(32,226,24):d.rounded_rectangle((25,j,230,j+13),5,'#122432',outline='#668082',width=3)
  if i==14 and k==0:
   d.rounded_rectangle((6,8,249,247),22,outline='#e6b766',width=6)
   font=ImageFont.truetype('/System/Library/Fonts/Supplemental/Georgia Bold.ttf',65)
   for j,t in enumerate(['W','03']):d.text((128,76+j*102),t,'#ffe3a5',font,anchor='mm')
  im.paste(tile,(256*(i%4),256*(i//4)))
 im.save('textures/'+name+'.png')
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
  n=['Exterior','Interior','Pine','Glass','Lantern'][i];p=dict(metallicFactor=0,roughnessFactor=.72);m=dict(name=n,pbrMetallicRoughness=p)
  if i<3:
   j=len(g['images']);g['images'].append(dict(name=n,mimeType='image/png',bufferView=view(Path('textures/'+n+'.png').read_bytes())));g['textures'].append(dict(source=j));p['baseColorTexture']=dict(index=j)
  elif i==3:p.update(baseColorFactor=[1,.76,.46,.105],roughnessFactor=.13);m.update(alphaMode='BLEND',doubleSided=True)
  else:p['baseColorFactor']=[1,.65,.26,1];m['emissiveFactor']=[1,.48,.12] if i==3 else [1,.73,.32]
  g['materials'].append(m)
 total=0
 if name=="exports/BunkCar":ao=np.array(Image.open("source/AO.png").convert("L"))/255
 for j,(n,bs) in enumerate(D.items()):
  x,y,z=P[n].tolist();g['nodes'].append(dict(name=n,mesh=j,translation=[x,z,-y]));g['scenes'][0]['nodes'].append(j);pr=[]
  for i,(v,w,u,f) in bs.items():
   pr.append(dict(attributes=dict(POSITION=acc(v,'VEC3'),NORMAL=acc(w,'VEC3'),TEXCOORD_0=acc(u,'VEC2')),indices=acc(f,'SCALAR'),material=used.index(i)));total+=len(f)//3
   if name=="exports/BunkCar":
    ids=np.arange(total-len(f)//3,total);a=ao[ids//224*8+3,ids%224*8+4]
    weights=np.repeat(.67+.33*a,3);q=np.bincount(f,weights)/np.maximum(1,np.bincount(f))
    pr[-1]['attributes']['COLOR_0']=acc(np.column_stack([q,q,q,np.ones(len(q))]),'VEC4')
  g['meshes'].append(dict(name=n,primitives=pr))
 print(name,total,max((sum(len(v[3])//3 for v in bs.values()),n) for n,bs in D.items()))
 g['buffers']=[dict(byteLength=len(data))];js=json.dumps(g).encode();js+=b' '*(-len(js)%4)
 Path(name+'.glb').write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(js)+len(data),len(js),b'JSON')+js+struct.pack('<I4s',len(data),b'BIN\0')+data)
obj('Body')
box(0,0,3.14,36,19.2,.68,6)
obj('Floor',(0,0,3.6),1)
for j in range(18):
 edges=[-17.5]+list(np.arange(-14.5+(j*3.21)%7,16,8.75))+[17.5]
 for a,b in zip(edges,edges[1:]):box((a+b)/2,j-8.5,3.54,b-a-.007,.982,.12,14)
wins=[-14,-8.5,1.3,6.5,14]
for s in S:
 obj('Body')
 for x,w,z,h in [(0,36,5.4,3.6),(0,36,12.55,2.3)]+[((a+b)/2,b-a,9.3,4.2) for a,b in zip([-18]+[x+1.6 for x in wins],[x-1.6 for x in wins]+[18])]:
  box(x,s*9.45,z,w,.3,h,0)
  obj('Lining',(0,0,3.6),1);box(x,s*9.15,z,w,.3,h,2);obj('Body')
 box(0,s*9.29,13.775,36,.6,.19,1)
 obj('Glass_Side'+str(s),(0,9.34*s,9.3))
 for x in wins:face([[x+a,9.34*s,z] for a,z in [(-1.6,7.2),(1.6,7.2),(1.6,11.4),(-1.6,11.4)]],16,[0,s,0])
 obj('Body')
 for t in S:box(17.75*s,t*5.75,7.65,.5,6.5,8.1,1)
 box(s*17.75,0,12.7,.5,18,2,1)
 obj('Door'+str(s),(17.75*s,-2.5,3.6))
 for z,h in [(5.495,3.77),(11.185,.99)]:box(17.75*s,0,z,.36,4.97,h,0)
 for t in S:box(17.75*s,t*2.0675,9.035,.36,.835,3.31,0)
 obj('Glass_Door'+str(s),(17.75*s,-2.5,3.6))
 face([[17.75*s,y,z] for y,z in [(-1.65,7.38),(1.65,7.38),(1.65,10.69),(-1.65,10.69)]],16,[s,0,0])
def arch(x,w,y,z,h,c):
 for a,b in zip(np.linspace(-y,y,17),np.linspace(-y,y,17)[1:]):
  def pt(i,j,k):return [x+i*w/2,j,z+1.2*(1-(j/10)**2)+k*h]
  for i in S:
   face([pt(i,a,0),pt(i,b,0),pt(i,b,1),pt(i,a,1)],c,[i,0,0])
   face([pt(-1,a,i>0),pt(1,a,i>0),pt(1,b,i>0),pt(-1,b,i>0)],c,[0,0,i])
 for i in S:face([pt(-1,i*y,0),pt(1,i*y,0),pt(1,i*y,1),pt(-1,i*y,1)],c,[0,i,0])
obj('Roof',(0,0,13.7));arch(0,36.9,10,13.7,1.04,5)
def smooth(b,start):
 v,w=b[:2];q={}
 for a,n in zip(v[start:],w[start:]):q[tuple(a)]=q.get(tuple(a),0)+n
 for i in range(start,len(v)):
  n=q[tuple(v[i])];w[i]=n/max(1e-9,np.linalg.norm(n))
def drift(x,s):
 return .28+.11*sin(x*1.68+s)+.11*cos(x*.89)+sum(.67*np.exp(-((x-a)/1.41)**2) for a in [-14+s,2*s,12+s])
def snow():
 b=D[key][0];start=len(b[0]);old=None
 for x in np.linspace(-18.57,18.57,67):
  def edge(s):
   d=drift(x,s);y=10.26+.33*d;z=14.84-d
   return [(s*9.87,15.29+.16*d),(s*y,15.09),(s*(y+.06),z+.19),(s*(y-.09),z),(s*9.89,z+.08)]
  row=edge(-1)[::-1]+[(y,16.52-.012*y*y+.055*cos(x*.69+y*.4)) for y in np.linspace(-9,9,13)]+edge(1)
  ring=[[x,y,z] for y,z in row]+[[x,y,15.89-.012*y*y] for y in np.linspace(9,-9,9)]
  if old:
   for j in range(len(row)+9):face([old[j-1],ring[j-1],ring[j],old[j]],7)
  else:first=ring
  old=ring
 smooth(b,start)
 for ring,d in [(first,-1),(old,1)]:
  for j in range(12):
   def lower(k):return ring[31-k*2//3] if k%3==0 else [ring[0][0],ring[5+k][1],15.89-.012*ring[5+k][1]**2]
   face([ring[5+j],ring[6+j],lower(j+1),lower(j)],7,[d,0,0])
  for ids in [[0,1,2,3,4,5,31],[22,21,20,19,18,17,23]]:
   pts=[ring[k] for k in ids];center=[ring[0][0],np.sign(pts[0][1])*10.05,14.92]
   for j in range(7):face([pts[j-1],pts[j],center],7,[d,0,0])
snow()
if stage==1:save('source/shell');quit()
for s in S:
 obj('Coachwork')
 for z,h,c in [(3.65,.28,4),(4,.32,1),(6.72,.14,4),(6.97,.12,3),(11.8,.19,4),(13.35,.35,1),(13.64,.12,4)]:box(0,9.69*s,z,36,.2,h,c)
 for i in range(33):
  x=i*1.1-17.6
  box(x,9.61*s,5.39,.052,.06,2.48,1)
  if i%2==0:
   for z in (4.33,6.43):tube((x,9.63*s,z),(x,9.71*s,z),.072,4,6)
 for x in [-17.7,-11.24,-3.5,10.54,17.7]:
  box(x,9.72*s,8.67,.34,.3,9.84,1,.055)
  for z in [5,8,10.8,12.7]:tube((x,s*9.86,z),(x,s*9.93,z),.095,4,6)
 for x in wins:
  for t in S:
   box(x+t*1.71,s*9.68,9.3,.25,.36,4.58,1,.05)
   box(x+t*1.54,s*9.65,9.3,.09,.21,4.2,4)
   box(x,s*9.69,9.3+t*2.19,3.85,.45,.24,1,.055)
  box(x,s*9.85,7.27,3.6,.4,.15,7,.06)
  box(x,s*9.6,10.14,3.25,.24,.12,4)
  box(x,s*9.6,9.3,.1,.19,4.18,1)
 box(-3.5,9.98*s,9.32,2.56,.19,2.7,14)
 obj('Roof',(0,0,13.7))
 box(0,s*9.97,14.13,37,.27,.6,1,.09)
 for j in range(16):
  x=-17+j*2.17+random.uniform(-.45,.45);d=drift(x,s)
  Z(x,s*(10.12+.15*d),15.01-d,-random.uniform(.54,1.43),.14,7,6,0)
 for t in S:
  obj('Vestibules')
  box(s*18.81,t*5.48,3.37,1.62,5.94,.38,5,.08)
  for j in range(3):box(s*18.84,t*(8.45+j*.55),3.15-.62*j,1.68,.69,.2,6)
  for y in [2.66,7.92]:Z(19.43*s,t*y,3.52,3,.095,4)
  for z in [5,6.5]:tube((19.43*s,2.66*t,z),(19.43*s,7.92*t,z),.095,4)
  box(18.03*s,2.72*t,7.74,.28,.32,8.34,4)
  obj('Marker%d%d'%(s,t),(18*s,4*t,10))
  for z,r,h,c in [(9.2,.51,.26,6),(9.46,.39,1,17),(10.46,.54,.26,4)]:Z(s*18.29,t*4,z,h,r,c)
 obj('Vestibules');box(18.82*s,0,3.37,1.65,5,.38,5)
 box(18.08*s,0,11.92,.24,5.78,.37,4)
 obj('Door'+str(s),(17.75*s,-2.5,3.6))
 for t in S:
  X=17.75*s+t*.2
  box(X,0,5.47,.06,3.95,2.65,1)
  for u in S:
   box(X,u*1.73,9.035,.06,.16,3.31,4);box(X,0,9.035+u*1.735,.06,3.62,.16,4)
  tube((17.75*s+t*.2,2,7.12),(17.75*s+t*.5,2,7.12),.16,4)
 obj('Chassis')
 box(0,s*8.9,2.94,36.55,.61,.91,6,.09)
 box(0,s*9.22,3.21,36.6,.12,.14,5)
 box(0,s*6.2,1.94,9,2.7,1.72,6,.13)
 for x in [-3,0,3]:box(x,s*7.59,1.93,2.55,.14,1.26,15)
 box(18.9*s,0,2.55,2.6,1.25,.77,6,.12)
 Z(19.72*s,0,2.1,.9,.48,5)
 obj('Bogie'+str(s),(11.5*s,0,1.4))
 for t in S:
  x=11.5*s+t*2.4;tube((x,-6,1.4),(x,6,1.4),.32,6)
  for f in S:
   for y,r,d,c in [(4.04,1.65,.19,6),(4.23,1.4,.65,5),(4.88,1.19,.12,6),(5,.65,.26,5),(6.45,.48,.24,4)]:tube((x,y*f,1.4),(x,(y+d)*f,1.4),r,c,14)
   box(x,f*5.94,1.4,1.35,1.19,1.36,6,.14)
  box(s*11.5,t*5.85,2.34,7.19,1,.59,5,.1)
  box(s*11.5,t*5.85,.78,4.5,.8,.28,6)
  for u in S:
   for j in range(5):Z(11.5*s+u*.61,t*5.85,.93+j*.22,.16,.49,5,8)
obj('Roof',(0,0,13.7))
for z,h,r,c in [(15.44,.7,1.04,5),(16.14,2.1,.57,6),(17.73,.19,.68,4),(18.24,.38,.94,5),(18.62,.18,.79,7)]:Z(11.93,7.17,z,h,r,c,12)
if stage==2:save('source/outer');quit()
def item(n,x,y,z=3.6):obj(n+str((x,y)),(x,y,z),1)
def accent(x,s):return (10 if x< -3.5 else 12) if s>0 else (1 if x< -3.5 else 5)
def cushion(x,y,z,a,b,h,c):
 mesh=D[key][mat];start=len(mesh[0]);rings=[]
 for t,r in [(0,.87),(.24,.99),(.69,1),(1,.85)]:
  q=[]
  for j in range(16):
   u=j*pi/8;f=lambda v:np.sign(v)*abs(v)**.39
   q.append(A([x+a*.5*r*f(cos(u)),y+b*.5*r*f(sin(u)),z+t*h]))
  if rings:
   for i in range(16):face([rings[i-1],rings[i],q[i],q[i-1]],c)
  else:face(q,c,[0,0,-1])
  rings=q
 face(q,c,[0,0,1]);smooth(mesh,start)
obj('Roof',(0,0,13.7),1)
arch(0,35,9,13.56,.14,2)
for x in [-17.34,-11.3,-3.5,4,10.5,17.34]:arch(x,.28,8.78,13.43,.19,9)
for s in S:
 obj('Joinery',(0,0,3.6),1)
 for i in range(35):box(i-17,s*8.95,5.25,.98,.11,3.3,8)
 for z,h,c in [(3.86,.46,9),(6.86,.27,9),(7.05,.13,4),(11.99,.25,9),(13.42,.34,8)]:box(0,s*8.84,z,35,.32,h,c)
 for j in range(4):box(0,s*8.995,12.24+j*.31,35,.035,.035,8)
 for t in S:
  for j in range(7):box(s*17.46,t*(3+j*.92),8.64,.13,.906,10.08,8)
  box(s*17.3,t*2.65,7.78,.27,.32,8.36,9)
  for z in [4,7,12]:box(s*17.3,t*5.79,z,.25,6.22,.26,9)
 for x in wins:
  for t in S:
   box(x+1.68*t,8.87*s,9.3,.21,.32,4.42,9)
   box(x,s*8.78,9.3+t*2.18,3.87,.5,.2,9)
   for i in range(3):
    a=x+t*(1.19+i*.225);b=x+t*(1.56+i*.16);y=s*(8.42+.1*(i%2))
    tube((a,y,11.61),(b,y,8.35),.22,accent(x,s),6,.13);tube((b,y,8.35),(a,y,7.27),.13,accent(x,s),6,.23)
   box(x+t*1.7,s*8.39,8.37,.74,.43,.17,4)
  box(x,9*s,9.3,.1,.23,4.2,9);box(x,9*s,10.15,3.25,.23,.13,9)
  tube((x-2.2,s*8.49,11.66),(x+2.2,s*8.49,11.66),.09,4)
 for x in [-3.5,10.5]:
  box(x,s*6.03,6.19,.18,5.91,5.18,0)
  box(x,s*6.03,8.83,.28,5.96,.19,2)
  box(x,s*3.18,6.28,.29,.32,5.36,9)
 for x,l,t in [(-13.68,-5.17,-8.54),(6.55,-1.85,1.49)]:
  y=s*6.36;f=1 if x>0 else -1
  item('Berth',x,y)
  box(x,y,4.62,6.32,3.47,.45,9,.09)
  for u in S:
   box(x+u*3.11,y,5.06 if u==f else 4.74,.21,3.68,2.92 if u==f else 2.28,8,.085)
   for v in S:Z(x+u*3.1,y+v*1.76,3.6,3.12,.125,9);Z(x+u*3.1,y+v*1.76,6.72,.21,.16,4)
  cushion(x,y,4.83,6.03,3.43,.66,11)
  cushion(x-f*.65,y,5.35,4.8,3.59,.56,accent(x,s))
  cushion(x+f*1.44,y,5.61,.64,3.62,.39,11)
  cushion(x+f*2.25,y,5.45,1.36,2.61,.73,11)
  for u in S:
   box(x+u*1.44,s*4.59,4.13,2.74,.21,.83,8)
   box(x+u*1.44,s*4.44,4.17,.66,.13,.12,4)
  item('Locker',l,s*6.76)
  box(l,s*6.76,7.21,2.58,3.86,7.22,1,.11)
  box(l,s*4.77,7.23,2.33,.17,6.81,0,.073)
  box(l,s*4.66,9.39,1.63,.1,.96,15)
  box(l-.77,s*4.55,7.27,.15,.22,.8,4,.06)
  box(l,s*4.66,8.29,.85,.12,.44,3)
  for u in S:
   box(l+u*1.301,s*6.76,7.24,.046,3.45,6.66,0)
   for z in [4.26,9.84]:box(l+u*1.35,s*6.76,z,.088,3.54,.15,4)
   for v in S:box(l+u*1.34,s*6.76+v*1.64,7.05,.09,.13,5.56,1)
   box(l+u*1.35,s*6.76,8.71,.087,1.73,.98,15)
  col=accent(x,s)
  box(l,s*4.654,6.09,2.27,.085,.37,col)
  for u in S:box(l+u*1.338,s*6.76,6.09,.062,3.33,.37,col)
  Y=s*6.58
  if col==10:
   item('WritingDesk',t,Y)
   for i in S:
    for k in S:Z(t+i*1.19,Y+k*.94,3.6,2.39,.12,9)
   box(t,Y,6.1,2.84,2.37,.23,2,.075)
   for j in range(2):box(t-.53,Y,6.32+j*.21,1.14,1.42,.21,[10,0][j])
   Z(t+.66,Y,6.215,.69,.33,11,18);Z(t+.66,Y,6.905,.025,.27,9,18)
   for i in range(7):
    def handle(j):return (t+.94+.29*sin(j*pi/7),Y,6.56+.22*cos(j*pi/7))
    tube(handle(i),handle(i+1),.06,11,6)
  elif col==12:
   item('Planter',t,Y);Z(t,Y,3.6,1.54,.68,8,12,1.02);Z(t,Y,5.14,.22,1.09,2,12);Z(t,Y,5.36,.04,.96,9,12)
   for j in range(11):
    a=j*2.4;h=1.25+.18*j;u=cos(a);v=sin(a)
    tube((t,Y,5.38),(t+.71*u,Y+.71*v,5.38+h*.72),.07,1,6,.31)
    tube((t+.71*u,Y+.71*v,5.38+h*.72),(t+u,Y+v,5.38+h),.31,1,6,0)
  elif col==1:
   item('Sofa',t,Y);box(t,Y,4.08,2.94,2.46,.96,9,.12)
   cushion(t,Y,4.54,3,2.56,.62,1);box(t,Y+s*1.04,5.58,2.96,.57,2.21,1,.25)
   for u in S:box(t+u*1.29,Y,5.01,.44,2.32,1.21,1,.2)
   cushion(t-.33,Y,5.16,1.19,1.17,.56,11)
  else:
   item('Bookshelf',t,Y)
   for u in S:box(t+u*1.23,Y,5.07,.16,1.83,2.94,9)
   for z in [3.71,5.03,6.48]:box(t,Y,z,2.7,1.88,.2,2,.06)
   for j in range(6):box(t-.91+j*.32,Y,4.34,.29,1.43,1.06,[10,5,0][j%3])
   Z(t,Y,5.13,1.03,.51,4,14)
  item('Rack',x,s*7.65,11.97)
  for j in range(4):box(x,s*(6.57+j*.64),12.08,5.68,.34,.19,9)
  for u in S:tube((x+u*2.73,s*6.5,12),(x+u*2.73,s*8.99,13.3),.09,4)
  box(x,s*7.65,12.75,3.47,1.82,1.16,8,.16)
  for u in S:box(x+u*1.08,s*7.65,12.76,.18,1.86,1.19,9)
  box(x,s*6.66,12.74,.68,.14,.19,4)
for x in [-13,-5,3,12]:
 item('Pendant',x,0,14.7)
 for z,h,r,R,c in [(13.86,.91,.095,.095,6),(13.51,.38,.93,.32,0),(13.38,.14,1,1,4),(12.79,.59,.48,.62,17),(12.66,.14,.51,.51,4)]:Z(x,0,z,h,r,c,12,R)
x=11.93;y=7.17;item('Fireside',x,y)
box(x,y,3.68,2.53,3.43,.16,5)
for u in S:
 for v in S:Z(x+.71*u,y+.71*v,3.76,.66,.155,6)
for z,h,r,c in [(4.27,.21,1.26,5),(4.48,3.18,1.15,6),(7.66,.21,1.29,5),(7.87,6.59,.44,6),(8.04,.2,.53,4),(11.1,.17,.52,5)]:Z(x,y,z,h,r,c,14)
Z(x,y,13.91,.32,.77,5,14)
for d,r,c in [(1.08,.91,5),(1.21,.76,4),(1.28,.64,17)]:tube((x,y-d+.14,6.11),(x,y-d,6.11),r,c,12)
for i in range(-2,3):box(x+i*.22,y-1.32,6.1,.082,.1,1.21,6)
item('Counter',15.34,7.38);box(15.34,7.38,4.95,3.69,2.8,2.7,8,.11);box(15.34,7.38,6.41,3.86,2.96,.24,2,.085)
item('Table',14,-5.82)
for u in S:
 for v in S:Z(14+u*1.81,-5.82+v*1.45,3.6,2.79,.21,9)
for j in range(4):box(14,-7.32+j,6.5,4.67,.994,.26,2,.07)
for x in [13,14,15]:Z(x,-6,6.63,.13,.45,11);Z(x,-6,6.76,.42,.31,0)
for s in S:
 obj('Body')
 for j in range(16):
  a=-9.6+j*1.2;b=a+1.2
  for X in [s*17.5,s*18]:
   face([[X,a,13.7],[X,b,13.7],[X,b,14.97-.012*b*b],[X,a,14.97-.012*a*a]],1,[s if abs(X)==18 else -s,0,0])
 obj('Vestibules')
 for f in S:
  for xx in [18.28,19.37]:
   tube((xx*s,7.87*f,3.2),(xx*s,9.74*f,1.56),.13,5)
  tube((17.99*s,7.9*f,6.5),(19.43*s,7.9*f,6.5),.095,4)
  box(18.08*s,f*6.25,7.81,.19,4.39,7.4,0,.07)
  for z in [4.45,7.3,11.19]:box(18.21*s,f*6.25,z,.12,4.44,.14,4)
 obj('Chassis')
 for j in range(3):box((j-1)*11,s*6,2.67,1.19,5.8,.44,5)
 obj('Joinery',(0,0,3.6),1)
 for x in [-16.61,-11.35,-6.51,-3.5,.14,3.86,9.28,11.64,16.54]:
  box(x,s*8.89,9.59,.17,.26,4.89,8)
 for x in [-5.17,-1.85]:
  for z in [5.08,9.88]:box(x+.98,s*4.65,z,.16,.16,.53,4)
  for i in range(3):box(x,s*4.665,5.01+.2*i,1.33,.11,.09,1)
if stage==3:save('source/inside');quit()
if stage==5:
 old=D;D={};obj('Occlusion')
 b=D.setdefault(key,{}).setdefault(0,[[],[],[],[]])
 for name,bs in old.items():
  for m,(v,w,u,f) in bs.items():
   for a in np.array(f).reshape(-1,3):
    i=len(b[0]);j=i//3
    b[0].extend(np.array(v)[a]+P[name] if False else [v[k]+P[name] for k in a]);b[1].extend(w[k] for k in a)
    b[2].extend((A([[.1,.1],[.9,.1],[.5,.95]])+[j%224,j//224])/224);b[3].extend(range(i,i+3))
 save('source/aoProxy');quit()
save('exports/BunkCar')
def pine(label,H,R,counts,seed):
 random.seed(seed);D.clear();obj('Pine_'+label,(0,0,0),2)
 Z(0,0,0,H*.94,R*.116,9,9,.18)
 for level,N in enumerate(counts):
  f=level/len(counts);angle=level*2.37+seed
  for j in range(N):
   t=angle+2*pi*(j+random.uniform(-.16,.16))/N
   u=A([cos(t),sin(t),0]);v=A([-sin(t),cos(t),0]);up=A([0,0,1])
   length=R*(1-.82*f)*random.uniform(.79,1.16)
   z=H*(.247+f*.726+random.uniform(-.026,.026))
   drop=H*(.118-.046*f)*random.uniform(.82,1.17)
   width=length*(.46+.22*f);thick=H*(.067-.029*f)
   mesh=D[key][2];start=len(mesh[0]);last=None
   for a,b,h,d in [(.03,.37,.72,0),(.54,1,1,.31),(.92,.52,.57,.81)]:
    ring=[a*length*u+v*(width*b*cos(i*pi/4))+up*(z-drop*d+thick*h*sin(i*pi/4)) for i in range(8)]
    for i in range(8):
     c=7 if i in (1,2) else (1 if level%2 else 0)
     k=(i+1)%8
     if last is None:face([ring[k],ring[i],up*z],c)
     else:face([last[i],last[k],ring[k],ring[i]],c)
    last=ring
   for i in range(8):face([last[i],last[(i+1)%8],u*length+up*(z-drop*.91)],7 if i in (1,2) else 1)
   smooth(mesh,start)
 Z(0,0,H*.844,H*.107,R*.196,0,8,R*.078)
 Z(0,0,H*.90,H*.10,R*.185,7,8,.053)
 save('exports/Pine_'+label)
pine('A',20,6.6,[8,8,7,7,6,5,4],11)
pine('B',26,7.7,[8,8,7,6,6,5,4,3],26)
pine('C',32,8.2,[8,7,6,6,5,5,4,3,3],47)
D.clear();item('Five stud traveller',.3,-.91)
x=.3;y=-.91
for s in S:
 box(x,y+s*.48,4.55,1,.89,1.9,6,.13);box(x-.09,y+s*.48,3.92,1.29,.94,.64,9,.12)
 box(x,y+s*1.38,6.3,1,.94,1.88,12,.18)
 box(x,y+s*1.38,5.44,1.02,.92,.64,9,.13)
box(x,y,6.39,1.18,1.92,1.98,12,.18)
Z(x,y,7.24,.99,.78,3,12);Z(x,y,7.21,.29,.91,10,12);Z(x,y,8.11,.49,.87,10,12,.68)
for s in S:tube((x-.72,y+s*.29,7.82),(x-.8,y+s*.29,7.82),.073,6)
save('source/traveller')
