import numpy as np, math, random, json, struct, sys
from math import sin,cos,pi
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
stage=int(sys.argv[1])

car=sys.argv[2];E=car=='Engine'
end=-1 if E else 1
random.seed(26);rng=np.random.default_rng(3)
# pine green, deep, ochre, cream, gold, steel, dark, snow, wood, walnut, red, ivory, blue, stripe, nameplate, vent
palette='28626a 163c45 c58851 f1d49b dfa653 526073 26313e e4f4ff ad633b 663c30 a44b40 f5e4bf 577786 963f37 163c45 2b4247'.split()

palette[:2]=['a44035','552830'] if E else ['bc6033','43343a']
palette[14]=palette[1]
for k,name in enumerate(['Exterior','Interior']):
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
   for j,t in enumerate(['W','01' if E else '05']):d.text((128,76+j*102),t,'#ffe3a5',font,anchor='mm')
  im.paste(tile,(256*(i%4),256*(i//4)))
 im.save('textures/'+car+name+'.png')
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

cut=False
def box(x,y,z,a,b,h,c,r=0):
 if cut and E and y<-8 and z-h/2<11.7 and x-a/2<-4.5 and x+a/2>-9.5:
  for l,u in [(x-a/2,min(-9.5,x+a/2)),(max(-4.5,x-a/2),x+a/2)]:
   if u>l:solid((u+l)/2,y,z,u-l,b,h,c,min(r,(u-l)/3))
  if z+h/2>11.7:solid(-7,y,(11.7+z+h/2)/2,5,b,z+h/2-11.7,c)
 else:solid(x,y,z,a,b,h,c,r)
def solid(x,y,z,a,b,h,c,r=0):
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
   j=len(g['images']);g['images'].append(dict(name=n,mimeType='image/png',bufferView=view(Path('textures/'+car+n+'.png').read_bytes())));g['textures'].append(dict(source=j));p['baseColorTexture']=dict(index=j)
  elif i==3:p.update(baseColorFactor=[1,.76,.46,.105],roughnessFactor=.13);m.update(alphaMode='BLEND',doubleSided=True)
  else:p['baseColorFactor']=[1,.65,.26,1];m['emissiveFactor']=[1,.48,.12] if i==3 else [1,.73,.32]
  g['materials'].append(m)
 total=0
 if stage==4:ao=np.array(Image.open("source/"+car+"AO.png").convert("L"))/255
 for j,(n,bs) in enumerate(D.items()):
  x,y,z=P[n].tolist();g['nodes'].append(dict(name=n,mesh=j,translation=[x,z,-y]));g['scenes'][0]['nodes'].append(j);pr=[]
  for i,(v,w,u,f) in bs.items():
   pr.append(dict(attributes=dict(POSITION=acc(v,'VEC3'),NORMAL=acc(w,'VEC3'),TEXCOORD_0=acc(u,'VEC2')),indices=acc(f,'SCALAR'),material=used.index(i)));total+=len(f)//3
   if stage==4:
    ids=np.arange(total-len(f)//3,total);a=ao[ids//224*8+3,ids%224*8+4]
    weights=np.repeat(.67+.33*a,3);q=np.bincount(f,weights)/np.maximum(1,np.bincount(f))
    pr[-1]['attributes']['COLOR_0']=acc(np.column_stack([q,q,q,np.ones(len(q))]),'VEC4')
  g['meshes'].append(dict(name=n,primitives=pr))
 print(name,total,max((sum(len(v[3])//3 for v in bs.values()),n) for n,bs in D.items()))
 g['buffers']=[dict(byteLength=len(data))];js=json.dumps(g).encode();js+=b' '*(-len(js)%4)
 Path(name+'.glb').write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(js)+len(data),len(js),b'JSON')+js+struct.pack('<I4s',len(data),b'BIN\0')+data)
obj('Body')
box(-7,0,3.14,22,19.2,.68,6)
obj('Floor',(0,0,3.6),1)
for j in range(18):
 edges=[-17.5]+list(np.arange(-14.5+(j*3.21)%7,3,8.75))+[3.5]
 for a,b in zip(edges,edges[1:]):box((a+b)/2,j-8.5,3.54,b-a-.007,.982,.12,14)
def windows(s):return [-14,0] if s<0 else [-14,-7,0]
cut=True
for s in S:
 wins=windows(s)
 obj('Body')
 for x,w,z,h in [(-7,22,5.4,3.6),(-7,22,12.55,2.3)]+[((a+b)/2,b-a,9.3,4.2) for a,b in zip([-18]+[x+1.6 for x in wins],[x-1.6 for x in wins]+[4])]:
  box(x,s*9.45,z,w,.3,h,0)
  obj('Lining',(0,0,3.6),1);box(x,s*9.15,z,w,.3,h,2);obj('Body')
 box(-7,s*9.29,13.775,22,.6,.19,1)
 obj('Glass_Side'+str(s),(0,9.34*s,9.3))
 for x in wins:face([[x+a,9.34*s,z] for a,z in [(-1.6,7.2),(1.6,7.2),(1.6,11.4),(-1.6,11.4)]],16,[0,s,0])
 obj('Body')
 if s!=end:continue
 for t in S:box(17.75*s,t*5.75,7.65,.5,6.5,8.1,1)
 box(s*17.75,0,12.7,.5,18,2,1)
 obj('Door'+str(s),(17.75*s,-2.5,3.6))
 for z,h in [(5.495,3.77),(11.185,.99)]:box(17.75*s,0,z,.36,4.97,h,0)
 if s!=end:continue
 for t in S:box(17.75*s,t*2.0675,9.035,.36,.835,3.31,0)
 obj('Glass_Door'+str(s),(17.75*s,-2.5,3.6))
 face([[17.75*s,y,z] for y,z in [(-1.65,7.38),(1.65,7.38),(1.65,10.69),(-1.65,10.69)]],16,[s,0,0])
cut=False
def arch(x,w,y,z,h,c):
 for a,b in zip(np.linspace(-y,y,17),np.linspace(-y,y,17)[1:]):
  def pt(i,j,k):return [x+i*w/2,j,z+1.2*(1-(j/10)**2)+k*h]
  for i in S:
   face([pt(i,a,0),pt(i,b,0),pt(i,b,1),pt(i,a,1)],c,[i,0,0])
   face([pt(-1,a,i>0),pt(1,a,i>0),pt(1,b,i>0),pt(-1,b,i>0)],c,[0,0,i])
 for i in S:face([pt(-1,i*y,0),pt(1,i*y,0),pt(1,i*y,1),pt(-1,i*y,1)],c,[0,i,0])
obj('Roof',(0,0,13.7));arch(-7,22.9,10,13.7,1.04,5)
def smooth(b,start):
 v,w=b[:2];q={}
 for a,n in zip(v[start:],w[start:]):q[tuple(a)]=q.get(tuple(a),0)+n
 for i in range(start,len(v)):
  n=q[tuple(v[i])];w[i]=n/max(1e-9,np.linalg.norm(n))
def drift(x,s):
 return .28+.11*sin(x*1.68+s)+.11*cos(x*.89)+sum(.67*np.exp(-((x-a)/1.41)**2) for a in [-14+s,2*s,12+s])
def snow():
 b=D[key][0];start=len(b[0]);old=None
 for x in np.linspace(-18.57,4.57,43):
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
 wins=windows(s);cut=True
 obj('Coachwork')
 for z,h,c in [(3.65,.28,4),(4,.32,1),(6.72,.14,4),(6.97,.12,3),(11.8,.19,4),(13.35,.35,1),(13.64,.12,4)]:box(-7,9.69*s,z,22,.2,h,c)
 for i in range(20):
  x=i*1.1-17.6
  if E and s<0 and -9.5<x<-4.5:continue
  box(x,9.61*s,5.39,.052,.06,2.48,1)
  if i%2==0:
   for z in (4.33,6.43):tube((x,9.63*s,z),(x,9.71*s,z),.072,4,6)
 for x in [-17.7,-11.52,-3.28,3.7]:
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
 cut=False
 box(-11.52,9.98*s,9.32,2.56,.19,2.7,14)
 obj('Roof',(0,0,13.7))
 box(-7,s*9.97,14.13,23,.27,.6,1,.09)
 for j in range(10):
  x=-17+j*2.17+random.uniform(-.45,.45);d=drift(x,s)
  Z(x,s*(10.12+.15*d),15.01-d,-random.uniform(.54,1.43),.14,7,6,0)
 if s==end:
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
 box(-7,s*8.9,2.94,22.55,.61,.91,6,.09)
 box(-7,s*9.22,3.21,22.6,.12,.14,5)
 if s==end:box(18.9*s,0,2.55,2.6,1.25,.77,6,.12)
 if s==end:Z(19.72*s,0,2.1,.9,.48,5)
 if s>0:continue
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
arch(-7,21,9,13.56,.14,2)
for x in [-17.34,-11.3,-3.5,3.34]:arch(x,.28,8.78,13.43,.19,9)
for s in S:
 wins=windows(s);cut=True
 obj('Joinery',(0,0,3.6),1)
 for i in range(21):box(i-17,s*8.95,5.25,.98,.11,3.3,8)
 for z,h,c in [(3.86,.46,9),(6.86,.27,9),(7.05,.13,4),(11.99,.25,9),(13.42,.34,8)]:box(-7,s*8.84,z,21,.32,h,c)
 for j in range(4):box(-7,s*8.995,12.24+j*.31,21,.035,.035,8)
 if s==end:
  for t in S:
   for j in range(7):box(s*17.46,t*(3+j*.92),8.64,.13,.906,10.08,8)
   box(s*17.3,t*2.65,7.78,.27,.32,8.36,9)
   for z in [4,7,12]:box(s*17.3,t*5.79,z,.25,6.22,.26,9)
 for x in wins:
  for t in S:
   box(x+1.68*t,8.87*s,9.3,.21,.32,4.42,9)
   box(x,s*8.78,9.3+t*2.18,3.87,.5,.2,9)
  box(x,9*s,9.3,.1,.23,4.2,9);box(x,9*s,10.15,3.25,.23,.13,9)
cut=False
for s in S:
 obj('Body')
 for j in range(16):
  a=-9.6+j*1.2;b=a+1.2
  for X in ([-17.5,-18] if s<0 else [3.5,4]):
   face([[X,a,13.7],[X,b,13.7],[X,b,14.97-.012*b*b],[X,a,14.97-.012*a*a]],1,[s if X in [-18,4] else -s,0,0])
 if s!=end:continue
 obj('Vestibules')
 for f in S:
  for xx in [18.28,19.37]:
   tube((xx*s,7.87*f,3.2),(xx*s,9.74*f,1.56),.13,5)
  tube((17.99*s,7.9*f,6.5),(19.43*s,7.9*f,6.5),.095,4)
  box(18.08*s,f*6.25,7.81,.19,4.39,7.4,0,.07)
  for z in [4.45,7.3,11.19]:box(18.21*s,f*6.25,z,.12,4.44,.14,4)
def X(x,y,z,h,r,c,n=16,R=None):tube((x,y,z),(x+h,y,z),r,c,n,R)
def beam(a,b,r,c):tube(a,b,r,c,8)
def panel(points,delta,c):
 a=A(points);b=a+delta
 for i in range(len(a)):face([a[i-1],a[i],b[i],b[i-1]],c,a[i-1]+a[i]-2*a.mean(0))
 face(a,c,-A(delta));face(b,c,delta)
for x in [-13,-6,1]:
 item('Lamp',x,0,13.9)
 for z,h,r,c in [(13.7,1.1,.09,6),(13.51,.2,.95,4),(13,.51,.62,17),(12.9,.11,.49,6)]:Z(x,0,z,h,r,c,12)
def desk(n,x,y,w):
 item(n,x,y)
 for s in S:
  for t in S:box(x+s*(w/2-.32),y+t*1.14,4.96,.36,.36,2.72,9,.05)
 box(x,y,6.45,w,3,.3,2,.09)
 box(x,y,5.91,w-.5,2.55,.69,8,.07)
 for i in S:box(x+i*w*.22,y-np.sign(y)*1.32,5.92,.77,.21,.14,4,.05)
def gauge(x,y,z,r):
 X(x,y,z,-.18,r,4);X(x-.18,y,z,-.04,r*.82,11)
 for i in range(7):
  u=i*pi/6;beam((x-.24,y+.59*r*cos(u),z+.59*r*sin(u)),(x-.24,y+.77*r*cos(u),z+.77*r*sin(u)),.034,6)
 beam((x-.28,y,z),(x-.28,y+r*.33,z+r*.49),.05,10)
if E:
 before=set(D)
 obj('SideJamb')
 for t in S:box(1.5+t*2.64,-9.3,7.7,.26,1,8.2,4)
 obj('SideDoor',(-1,-9.3,3.6))
 for z,h in [(5.4,3.56),(11.34,.68)]:box(1.5,-9.3,z,4.94,.46,h,1)
 for s in S:
  box(1.5+s*2.03,-9.3,9.1,.89,.46,3.8,1)

  box(1.5,-9.3+s*.25,5.44,4.23,.09,2.86,0)
  box(3.5,-9.3+s*.36,7,.49,.29,.16,4)
 obj('Glass_SideDoor',(-1,-9.3,3.6));face([[x,-9.3,z] for x,z in [(-.1,7.2),(3.1,7.2),(3.1,11),(-.1,11)]],16)
 obj('RunningBoards')
 for i in range(3):box(1.5,-9.83-i*.5,3.32-i*.6,5,.69,.2,5)
 for s in S:
  beam((1.5+s*2,-9.3,3.4),(1.5+s*2,-11,1.88),.14,6)
 for k in D.keys()-before:P[k]=P[k]+A([-8.5,0,0])
 before=set(D)
 item('Coal',-10,-6.72)
 box(-10,-6.72,4.77,6.7,3.78,2.34,9,.12)
 for z in [4,5.87]:box(-10,-6.72,z,6.82,3.91,.23,6)
 for i in range(7):
  for j in range(4):Z(-12.67+i*.88,-8+j*.85,5.9,random.uniform(.41,.92),.61,6,6,.32)
 for k in D.keys()-before:P[k]=P[k]+A([-3.38,0,0])
 before=set(D)
 desk('Radio',2,7,5);desk('Chart',8,7,5.3)
 item('Receiver',2,7,6.6);box(2,7,7.51,3.42,1.66,1.82,1,.17);box(1.42,6.15,7.62,1.77,.14,1.09,15)
 for i in S:tube((3,6.2,7.53+i*.39),(3,5.87,7.53+i*.39),.24,4)
 beam((.7,7,8.3),(1.25,7,10.27),.06,6)
 item('Route',8,7,6.6);box(8,7,6.64,4,2.45,.08,11)
 for i in range(5):beam((6.3+i*.65,7+.67*sin(i*2),6.7),(6.95+i*.65,7+.67*sin((i+1)*2),6.7),.045,10)
 for x in [6,10]:beam((x,5.7,6.83),(x,8.3,6.83),.19,3)
 for k in D.keys()-before:P[k]=P[k]+A([-15,0,0])
 before=set(D)
 item('Driver',11.91,-4.79);Z(11.91,-4.79,3.6,.27,1.43,6);Z(11.91,-4.79,3.87,1.61,.41,4)
 cushion(11.91,-4.79,5.45,2.73,2.76,.64,10);box(10.67,-4.79,6.92,.6,2.76,3.45,10,.27)
 for k in D.keys()-before:P[k]=P[k]+A([-13.6,-2.26,0])
 before=set(D)
 item('Console',15.82,-5.74);box(15.82,-5.74,5.04,2.68,3.94,2.88,1,.18);box(15.82,-5.74,6.58,2.97,4.06,.27,2,.09)
 box(16.89,-5.74,7.32,.54,4.05,1.53,9,.1)
 for i in [-1,0,1]:
  gauge(16.62,-5.74+i*1.31,7.35,.58)
  y=-5.74+i*1.29;Z(15.31,y,6.7,.22,.42,6);beam((15.31,y,6.92),(15+i*.39,y,7.82),.092,4);Z(15+i*.39,y,7.72,.37,.22,[10,1,5][i])
 for k in D.keys()-before:P[k]=P[k]+A([-14.05,-0.72,0])
 before=set(D)
 desk('Tools',-4,-7,4.66)
 item('Toolbox',-4,-7,6.6)
 box(-4,-7,7.15,3.3,1.63,1.1,10,.11);box(-4,-7,7.69,3.4,1.69,.18,6,.06)
 for s in S:box(-4+s,-6.13,7.51,.26,.14,.47,4);Z(-4+s*.56,-7,7.75,.43,.08,6)
 X(-4.56,-7,8.16,1.12,.1,6)
 for k in D.keys()-before:P[k]=P[k]+A([3,14,0])
# cab front and backhead
obj('Body')
box(3.75,0,8.65,.5,9.8,10.1,1)
for s in S:
 box(3.75,s*8.82,8.65,.5,.36,10.1,0)
 for z,h in [(5.3,3.4),(12.65,2.1)]:box(3.75,s*6.77,z,.5,3.74,h,0)
 for y in [4.88,8.62]:box(3.75,s*y,9.35,.83,.22,4.75,4,.06)
 for z in [7,11.66]:box(3.75,s*6.75,z,.83,4,.23,4,.06)
obj('Glass_Cab',(3.75,0,7))
for s in S:face([[3.74,s*y,z] for y,z in [(4.9,7),(8.64,7),(8.64,11.6),(4.9,11.6)]],16)
item('Backhead',2.7,0)
box(2.77,0,7.13,1.51,8.47,7.06,6,.31)
X(3.49,0,9,-1.45,4.27,6,24)
for x,h,r,c in [(2.09,-.2,2.02,4),(1.89,-.23,1.78,6),(1.66,-.17,1.54,17)]:X(x,0,6.17,h,r,c,20)
for i in range(-3,4):
 d=(2.47-(i*.41)**2)**.5;Z(1.42,i*.41,6.17-d,2*d,.09,6)
for i in [-1,0,1]:gauge(2.04,1.83*i,10.23-abs(i)*.48,.79 if i else 1.1)
for s in S:
 for j in range(2):
  y=s*(2.8+j*.71)
  Z(1.87,y,3.61,7.51-j,.18,4)
  for z in [4.18,6.28,9.61]:Z(1.87,y,z,.29,.24,9)
  X(1.87,y,11.12-j,1.25,.19,4)
 X(1.95,2.81*s,7.55,-1,.19,4)
 for j in range(12):
  a=j*pi/6;b=a+pi/6
  pt=lambda u:(1,2.81*s+.83*cos(u),7.55+.83*sin(u))
  beam(pt(a),pt(b),.112,10)
  if j%3==0:beam(pt(a),(1,s*2.81,7.55),.067,4)
# frame
obj('Frame')
box(18.75,0,3.33,29.5,6.79,1.91,6,.17)
box(17.88,0,5.35,28,6.37,2.35,1,.16)
for s in S:
 box(-3.9,6.12*s,1.99,6.9,2.26,1.61,6,.13)
 for x in [-6,-4,-2]:box(x,7.28*s,1.94,1.79,.14,1.23,15)
 box(17.83,4.32*s,7.63,27.73,2.61,.51,6,.09)
 box(17.8,5.64*s,7.65,27.68,.11,.21,4)
 for x in [5,12,20,27,31]:beam((x,3.1*s,6.17),(x,5.32*s,7.56),.16,6)
box(30,0,6.35,4.12,10,2.5,1,.24)
box(32.21,0,5.32,1.32,14.51,2.71,0,.19)
for z in [4.21,6.47]:box(32.91,0,z,.23,14.64,.26,4,.07)
for y in range(-6,7,2):X(32.83,y,5.31,.24,.18,4,8)
# firetube barrel
obj('Barrel',(4,0,11.28))
H=11.28
X(4,0,H,19.23,4.74,0,32)
X(23.22,0,H,5.48,4.79,6,32)
for x in [4.36,9.36,15.6,21.77,23.16,28.28]:
 X(x-.2,0,H,.4,4.88,1 if x<23 else 5,32)
 X(x-.13,0,H,.26,4.95,4,32)
for s in S:
 for z,r,c in [(8.51,.32,6),(9.18,.17,4),(11.28,.105,4)]:
  y=(5.23 if z>10 else 4.59)*s
  X(4,y,z,24.67,r,c,10)
  for x in [5,9.38,15.6,21.77,26.91,28.47]:
   beam((x,3.51*s,z),(x,y,z),.112,5)
   X(x-.098,y,z,.196,r+.073,4 if c==6 else 6,8)
 for x in [6.71,12.52,18.65,25.39]:
  for j in range(5):
   a=(j-2)*.259
   tube((x,s*4.64*cos(a),H+4.64*sin(a)),(x,s*4.94*cos(a),H+4.94*sin(a)),.126,4,6)
 for x in [6.5,19.42]:
  box(x,4.83*s,11.99,3.21,.17,1.5,1,.075)
  box(x,4.94*s,11.99,2.95,.075,1.25,15)
obj('Smokebox',(28.6,0,H))
for x,h,r,c,R in [(28.65,.37,4.68,5,4.68),(29,.19,4.26,4,4.26),(29.18,.37,3.97,6,3.66),(29.54,.27,3.29,5,2.61),(29.81,.17,2.27,6,2.27),(29.97,.31,1.01,4,1.01),(30.26,.23,.76,1,.58)]:
 X(x,0,H,h,r,c,32,R)
for j in range(24):
 a=j*pi/12
 X(29,4.48*cos(a),H+4.48*sin(a),.17,.14,4,6)
 if j%3==0:
  beam((29.99,.79*cos(a),H+.79*sin(a)),(29.88,2.42*cos(a),H+2.42*sin(a)),.1,4)
  X(29.52,3.47*cos(a),H+3.47*sin(a),.42,.23,6,8)
obj('Beacon',(28.9,0,14.42))
box(28.79,0,15.42,2.05,2.21,2.2,6,.22)
for x,h,r,c in [(27.6,2.86,1.73,6),(28.01,.28,1.82,4),(30.32,.4,1.88,4),(30.71,.18,1.62,1),(30.87,.24,1.4,17)]:X(x,0,16.39,h,r,c,24)
obj('Stack',(24.6,0,15))
for z,h,r,c,R in [(15,1.33,2.41,6,2.17),(16.33,.32,2.2,4,2.2),(16.65,3.37,1.5,6,1.68),(20.02,.38,1.91,4,1.91),(20.4,2.14,1.85,6,2.93),(22.54,.5,3.12,5,3.12),(23.04,.23,3.03,4,3.03),(23.27,.04,2.69,6,2.69)]:Z(24.6,0,z,h,r,c,24,R)
for x in [8,14]:
 obj('SteamDome'+str(x),(x,0,15.3))
 for z,h,r,c,R in [(15.2,1.09,2.02,1,1.87),(16.29,.22,1.9,4,1.9),(16.51,1.35,1.61,0,1.61),(17.86,.59,1.61,0,1.27),(18.45,.29,1.27,4,.55)]:Z(x,0,z,h,r,c,16,R)
obj('Bell',(19,0,15.8))
for s in S:Z(19,1.37*s,15.5,3.71,.14,6)
beam((19,-1.4,19.18),(19,1.4,19.18),.17,6)
for z,h,r,R in [(16.8,.24,1.19,1.19),(17.04,1.29,1.11,.67),(18.33,.53,.67,.41),(18.86,.38,.23,.23)]:Z(19,0,z,h,r,4,14,R)
Z(19,0,16.46,.38,.21,6)
obj('Horn',(1,-4,15))
for y in [-4.5,-3.18]:
 Z(1,y,15.41,1.78,.24,6);X(.25,y,17.15,2.2,.33,4);X(2.45,y,17.15,1.42,.33,4,12,.86);X(3.87,y,17.15,.04,.69,6)
# snow saddle
obj('Drift',(4,0,15.6))
for j,x in enumerate(np.linspace(4.06,22.57,40)):
 w=.88+.087*sin(x*1.48)+.063*cos(3.5*x)
 w*=min(1,.21+(22.57-x)*.62)
 row=[]
 for a in np.linspace(-1,1,19):
  r=4.64+.78*(1-abs(a)**5)*min(1,(22.57-x)*.77)+.063*cos(x*1.74+a*4)
  row.append([x,r*sin(a*w),H+r*cos(a*w)])
 if j:
  for i in range(1,19):face([old[i-1],row[i-1],row[i],old[i]],7)
 old=row
smooth(D[key][0],0)
def Y(x,y,z,h,r,c,n=12):tube((x,y,z),(x,y+h,z),r,c,n)
def rim(x,y,z,r,R,h,c):
 def pt(i,d,t):return [x+d*cos(i*pi/12),y+h*t,z+d*sin(i*pi/12)]
 for i in range(24):
  for k,t in enumerate([0,1]):
   face([pt(i,r,t),pt(i,R,t),pt(i+1,R,t),pt(i+1,r,t)],c,[0,h*(2*t-1),0])
   d=[r,R][k]
   face([pt(i,d,0),pt(i+1,d,0),pt(i+1,d,1),pt(i,d,1)],c,[(2*k-1)*cos(i*pi/12),0,(2*k-1)*sin(i*pi/12)])
obj('Axles')
for x in [8.1,15.75,23.4]:Y(x,-4.6,3.6,9.2,.57,6)
for s in S:
 for x in [8.1,15.75,23.4]:
  obj('Drive_%s_%s'%(s,x),(x,4.1*s,3.6))
  rim(x,3.89*s,3.6,3,3.6,.99*s,5)
  rim(x,4.88*s,3.6,2.83,3.31,.18*s,0)
  for j in range(12):
   a=j*pi/6
   tube((x,4.53*s,3.6),(x+3.15*cos(a),4.53*s,3.6+3.15*sin(a)),.2,0,6,.15)
  Y(x,3.85*s,3.6,1.34*s,1,1);Y(x,5.19*s,3.6,.19*s,.78,4)
  Y(x,4.55*s,2.11,.86*s,.49,6)
  Y(x,4.57*s,5.25,.48*s,1.21,1)
 obj('SideRod'+str(s),(15.75,5.71*s,2.11))
 box(15.75,5.71*s,2.11,15.31,.57,.62,5,.09)
 box(15.75,6.01*s,2.11,15.28,.1,.17,4)
 for x in [8.1,15.75,23.4]:
  Y(x,5.39*s,2.11,.79*s,.67,4);Y(x,6.18*s,2.11,.16*s,.44,6);Y(x,6.34*s,2.11,.13*s,.23,5,8)
 obj('ConnectingRod'+str(s),(15.75,6.61*s,2.11))
 beam((15.75,6.61*s,2.11),(26.84,6.61*s,4.66),.27,4)
 Y(15.75,6.4*s,2.11,.49*s,.5,6);Y(15.75,6.89*s,2.11,.13*s,.31,4)
 obj('Piston'+str(s),(26.84,6.61*s,4.66))
 box(26.84,6.61*s,4.66,1.14,.88,1.04,5,.14)
 X(26.84,6.61*s,4.66,1.55,.28,5)
 obj('Cylinder'+str(s),(28.14,6.61*s,4.66))
 X(28,6.61*s,4.66,3.86,1.36,6)
 for x in [28,28.51,31.16,31.78]:X(x,6.61*s,4.66,.2,1.44,4)
 Z(30,6.18*s,5.59,2.11,.46,6)
obj('LeadingTruck',(30,0,1.56))
Y(30,-5,1.56,10,.37,5)
for s in S:
 Y(30,3.87*s,1.56,.99*s,1.56,5,16);Y(30,4.86*s,1.56,.18*s,1.21,1)
 Y(30,5.04*s,1.56,.23*s,.7,4)
 box(30,3.23*s,2.21,2.11,.69,1.78,6,.11)
obj('Plow',(32.7,0,3.3))
for s in S:
 def tip(y,z):return [37.74-.36*y-.49*z,s*y,z]
 for a,b,c in [(.16,.79,4),(.79,3.96,0),(3.96,4.51,6)]:
  panel([tip(0,a),tip(10,a),tip(10,b),tip(0,b)],[-.38,0,0],c)
 for y in [1,3,5,7,9]:
  beam(tip(y,.81),tip(y,3.94),.111,1)
  for z in [1.16,3.61]:X(*tip(y,z),.17,.14,4,6)
 for y in [2,6]:beam((32,y*s,3.91),tip(y,2.7),.34,6)
 for y in [1,3,5,7]:beam(tip(y,3.97),tip(y+1,4.49),.14,4)
obj('Frame')
box(-.42,0,2.67,9.67,6.62,1.16,6,.09)
for s in S:
 box(3.17,s*8.11,5.28,.34,1.02,3.32,9)
 for z in [4.17,6.73]:box(3.21,s*6.75,z,.27,3.93,.17,4)
 for x in [5.22,11.92,18.98,26.64]:
  Z(x,s*5.52,7.83,.88,.083,4)
 X(5.22,s*5.52,8.7,21.42,.089,4)
 for y in [3.62,4.59]:
  box(3.26,s*y,12.38,.19,.25,2.54,4)
# rivet collar and warm marker lights
obj('Smokebox',(28.6,0,H))
for s in S:
 obj('Smokebox',(28.6,0,H))
 Z(30.77,4.36*s,7.49,1.26,.34,6)
 for x,r,c,h in [(30.03,.79,6,1.33),(31.36,.82,4,.17),(31.53,.63,17,.12)]:X(x,4.36*s,8.82,h,r,c,12)
 obj('Backhead(2.7, 0)',(2.7,0,3.6),1)
 for j in range(7):X(2.01,s*3.93,4.25+j*.93,-.15,.101,4,6)
obj('Smokebox',(28.6,0,H))
for s in S:
 for j in range(4):
  y=(.72+j*1.72)*s
  beam((33.04,y,4.58),(33.04,y+.93*s,6.08),.18,6)
 for z in [9.73,12.74]:
  box(29.62,s*3.25,z,.29,1.51,.28,4,.06)
  Z(29.81,s*3.74,z-.31,.62,.19,6)
obj('Barrel',(4,0,H))
for s in S:
 for x in [6.71,12.52,18.65]:
  for z in [10.15,12.47]:
   tube((x,s*4.48,z),(x,s*4.73,z),.126,4,6)
obj('Beacon',(28.9,0,14.42))
for j in range(12):
 a=j*pi/6
 X(30.71,1.749*cos(a),16.39+1.749*sin(a),.088,.089,6,6)
# Keep functional names independent of the starting furniture templates.
for k in list(D):
 if '(' in k:
  n=k.split('(')[0]
  if n!='Lamp':
   D[n]=D.pop(k);P[n]=P.pop(k)

if stage==3:save('source/'+car+'Draft');quit()
if stage==5:
 old=D;D={};obj('Occlusion')
 b=D.setdefault(key,{}).setdefault(0,[[],[],[],[]])
 for name,bs in old.items():
  for m,(v,w,u,f) in bs.items():
   for a in np.array(f).reshape(-1,3):
    i=len(b[0]);j=i//3
    b[0].extend(np.array(v)[a]+P[name] if False else [v[k]+P[name] for k in a]);b[1].extend(w[k] for k in a)
    b[2].extend((A([[.1,.1],[.9,.1],[.5,.95]])+[j%224,j//224])/224);b[3].extend(range(i,i+3))
 save('source/'+car+'Proxy');quit()
save('exports/'+car+'')
