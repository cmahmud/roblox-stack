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
  if i==14 and k==1:
   d.rectangle((0,0,255,255),fill="#ffe7ba")
   label=Image.new('RGB',(256,130),'#ffe7ba');ImageDraw.Draw(label).text((128,65),'FUEL',font=ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial Bold.ttf',85),fill='#202c38',anchor='mm');tile.paste(label.resize((256,256)))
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
 if cut and E and y<-8 and z-h/2<11.7 and x-a/2<4 and x+a/2>-1:
  for l,u in [(x-a/2,min(-1,x+a/2)),(max(4,x-a/2),x+a/2)]:
   if u>l:solid((u+l)/2,y,z,u-l,b,h,c,min(r,(u-l)/3))
  if z+h/2>11.7:solid(1.5,y,(11.7+z+h/2)/2,5,b,z+h/2-11.7,c)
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
box(0,0,3.14,36,19.2,.68,6)
obj('Floor',(0,0,3.6),1)
for j in range(18):
 edges=[-17.5]+list(np.arange(-14.5+(j*3.21)%7,16,8.75))+[17.5]
 for a,b in zip(edges,edges[1:]):box((a+b)/2,j-8.5,3.54,b-a-.007,.982,.12,14)
def windows(s):return [-14,-8.5,6.5,14] if E and s<0 else [-14,-8.5,1.3,6.5,14]
cut=True
for s in S:
 wins=windows(s)
 obj('Body')
 for x,w,z,h in [(0,36,5.4,3.6),(0,36,12.55,2.3)]+[((a+b)/2,b-a,9.3,4.2) for a,b in zip([-18]+[x+1.6 for x in wins],[x-1.6 for x in wins]+[18])]:
  box(x,s*9.45,z,w,.3,h,0)
  obj('Lining',(0,0,3.6),1);box(x,s*9.15,z,w,.3,h,2);obj('Body')
 box(0,s*9.29,13.775,36,.6,.19,1)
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
 wins=windows(s);cut=True
 obj('Coachwork')
 for z,h,c in [(3.65,.28,4),(4,.32,1),(6.72,.14,4),(6.97,.12,3),(11.8,.19,4),(13.35,.35,1),(13.64,.12,4)]:box(0,9.69*s,z,36,.2,h,c)
 for i in range(33):
  x=i*1.1-17.6
  if E and s<0 and -1<x<4:continue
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
 cut=False
 box(-3.5,9.98*s,9.32,2.56,.19,2.7,14)
 obj('Roof',(0,0,13.7))
 box(0,s*9.97,14.13,37,.27,.6,1,.09)
 for j in range(16):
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
 box(0,s*8.9,2.94,36.55,.61,.91,6,.09)
 box(0,s*9.22,3.21,36.6,.12,.14,5)
 box(0,s*6.2,1.94,9,2.7,1.72,6,.13)
 for x in [-3,0,3]:box(x,s*7.59,1.93,2.55,.14,1.26,15)
 if s==end:box(18.9*s,0,2.55,2.6,1.25,.77,6,.12)
 if s==end:Z(19.72*s,0,2.1,.9,.48,5)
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
arch(0,35,9,13.56,.14,2)
for x in [-17.34,-11.3,-3.5,4,10.5,17.34]:arch(x,.28,8.78,13.43,.19,9)
for s in S:
 wins=windows(s);cut=True
 obj('Joinery',(0,0,3.6),1)
 for i in range(35):box(i-17,s*8.95,5.25,.98,.11,3.3,8)
 for z,h,c in [(3.86,.46,9),(6.86,.27,9),(7.05,.13,4),(11.99,.25,9),(13.42,.34,8)]:box(0,s*8.84,z,35,.32,h,c)
 for j in range(4):box(0,s*8.995,12.24+j*.31,35,.035,.035,8)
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
  for X in [s*17.5,s*18]:
   face([[X,a,13.7],[X,b,13.7],[X,b,14.97-.012*b*b],[X,a,14.97-.012*a*a]],1,[s if abs(X)==18 else -s,0,0])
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
for x in [-12,-4,4,12]:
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
 obj('Body')
 for z,h in [(5.3,3.4),(12.85,1.7)]:box(17.75,0,z,.5,18,h,0)
 for s in S:
  box(17.75,s*8.5,9.5,.5,1,5,0)
  for y in ([0,8] if s==1 else [-8]):box(17.78,y,9.5,.75,.38,5.3,4,.07)
  box(17.86,0,9.5+s*2.54,.78,16.6,.22,4)
 obj('CabTrim',(17.5,0,3.6),1)
 for i in range(18):box(17.46,i-8.5,5.27,.13,.98,3.34,8)
 for z in [3.88,6.92,12.22,13.51]:box(17.32,0,z,.28,17.86,.22,9)
 for y in [-8,0,8]:box(17.31,y,9.51,.22,.31,5.21,9)
 obj('Glass_Windscreen',(17.75,0,7))
 face([[17.75,y,z] for y,z in [(-8,7),(8,7),(8,12),(-8,12)]],16)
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
  for x in [-11.5,11.5]:
   box(x,6.83*s,1.46,5.28,.36,.37,5,.09)
   for t in S:tube((x+t*2.4,6.65*s,1.4),(x+t*2.4,7.2*s,1.4),.29,4)
  for a,b in [(-17,-1.4),(4.4,17)]:
   for z in [4.39,4.91]:
    beam((a,s*10,z),(b,s*10,z),.19,6)
    for x in np.linspace(a,b,6):beam((x,s*9.57,z),(x,s*10.21,z),.23,4)
 obj('Pilot')
 box(19.32,0,4.53,3.07,17.8,2.45,1,.32)
 box(19.52,0,5.81,3.54,18,.31,4,.12)
 box(19.27,0,6.24,2.9,14.5,.66,0,.28)
 box(18.59,0,12.57,1.63,18.6,.42,1,.13)
 for s in S:
  box(20.93,6.46*s,4.58,.26,3.94,1.88,15)
  for z,r,c in [(6.17,.68,6),(6.17,.51,4),(6.17,.4,17)]:X(20.07+(c==4)*.7+(c==17)*.9,7.59*s,z,.7 if c==6 else .22,r,c)
  for j in range(3):
   z1,z2=[(.15,.65),(.65,3.6),(3.6,4.03)][j]
   def pl(y,z):return [24.35-.29*y-.46*z,y*s,z]
   panel([pl(0,z1),pl(10,z1),pl(10,z2),pl(0,z2)],[-.31,0,0],[4,0,6][j])
  for y in [1,3,5,7,9]:
   beam(pl(y,.7),pl(y,3.6),.09,1)
   for z in [1,3.27]:X(*pl(y,z),.13,.12,4,8)
  beam((19,5*s,2.6),(21.9,5*s,2.6),.32,6)
 for x,r,h,c in [(18,1.73,1.04,6),(19,1.53,.35,4),(19.35,1.26,.15,6),(19.5,1.14,.2,17)]:X(x,0,12.96,h,r,c,24)
 obj('Roof',(0,0,13.7))
 for z,h,r,c,R in [(15.7,1.13,2,1,2),(16.83,.33,1.8,4,1.8),(17.16,2.04,1.22,6,1.45),(19.2,1.38,1.45,6,2.18),(20.58,.41,2.29,4,2.29),(20.99,.15,1.93,6,1.93)]:Z(-10,5.95,z,h,r,c,16,R)
 for y in [-4.8,-3.6]:
  Z(10,y,15.6,1.55,.23,6);X(9,y,17.15,2,.31,4);X(11,y,17.15,1,.31,4,12,.75);X(12,y,17.15,.05,.64,6)
 item('Boiler',-10,6)
 for x in [-14,-7]:box(x,6,4.16,1.46,4.7,1.12,6,.15)
 X(-15.6,6,7,10.6,2.44,6,20)
 for x in [-15.65,-12,-8,-5.4]:X(x,6,7,.36,2.56,4,20)
 Z(-10,6,9,5.5,.84,6,12)
 for z in [9.6,13.7]:Z(-10,6,z,.22,1,4,12)
 for z in [6.38,7.32]:X(-15.3,3.48,z,9.9,.13,4)
 item('Firebox',-4,6);box(-4,6,6.02,2.35,5,4.84,1,.22)
 for x,h,r,c in [(-2.86,.27,1.98,6),(-2.59,.24,1.71,4),(-2.35,.14,1.5,17)]:X(x,6,6,h,r,c)
 for i in range(-3,4):Z(-2.17,6+i*.41,6-(d:=(2.42-(i*.41)**2)**.5),2*d,.085,6)
 for t in S:
  for z in [4.12,7.92]:X(-2.83,6+t*2,z,.13,.128,4)
 for x in [-13,-8]:
  tube((x,3.71,7),(x,3.21,7),.24,4)
  for i in range(8):
   u=i*pi/4;v=u+pi/4
   beam((x+.61*cos(u),3.21,7+.61*sin(u)),(x+.61*cos(v),3.21,7+.61*sin(v)),.098,10)
   if i%2==0:beam((x,3.21,7),(x+.61*cos(u),3.21,7+.61*sin(u)),.062,10)
 item('Coal',-10,-6.72)
 box(-10,-6.72,4.77,6.7,3.78,2.34,9,.12)
 for z in [4,5.87]:box(-10,-6.72,z,6.82,3.91,.23,6)
 for i in range(7):
  for j in range(4):Z(-12.67+i*.88,-8+j*.85,5.9,random.uniform(.41,.92),.61,6,6,.32)
 desk('Tools',-4,-7,4.66);desk('Radio',2,7,5);desk('Chart',8,7,5.3)
 item('Receiver',2,7,6.6);box(2,7,7.51,3.42,1.66,1.82,1,.17);box(1.42,6.15,7.62,1.77,.14,1.09,15)
 for i in S:tube((3,6.2,7.53+i*.39),(3,5.87,7.53+i*.39),.24,4)
 beam((.7,7,8.3),(1.25,7,10.27),.06,6)
 item('Route',8,7,6.6);box(8,7,6.64,4,2.45,.08,11)
 for i in range(5):beam((6.3+i*.65,7+.67*sin(i*2),6.7),(6.95+i*.65,7+.67*sin((i+1)*2),6.7),.045,10)
 for x in [6,10]:beam((x,5.7,6.83),(x,8.3,6.83),.19,3)
 item('Driver',11.91,-4.79);Z(11.91,-4.79,3.6,.27,1.43,6);Z(11.91,-4.79,3.87,1.61,.41,4)
 cushion(11.91,-4.79,5.45,2.73,3,.64,10);box(10.67,-4.79,6.92,.6,3,3.45,10,.27)
 item('Console',15.82,-5.74);box(15.82,-5.74,5.04,2.68,5.17,2.88,1,.18);box(15.82,-5.74,6.58,2.97,5.36,.27,2,.09)
 box(16.89,-5.74,7.32,.54,5.31,1.53,9,.1)
 for i in [-1,0,1]:
  gauge(16.62,-5.74+i*1.62,7.35,.66)
  y=-5.74+i*1.65;Z(15.31,y,6.7,.22,.42,6);beam((15.31,y,6.92),(15+i*.39,y,7.82),.092,4);Z(15+i*.39,y,7.72,.37,.22,[10,1,5][i])
 obj('Pilot')
 for s in S:
  for i in range(3):
   y=s*(.62+1.27*i)
   beam((20.91,y,5.47),(20.91,y+s*1.03,4.18),.21,4)
  box(17.66,s*8.52,9.52,.81,.92,5.2,1,.09)
  for y in [2,6]:X(17.85,s*y,11.86,.34,.15,6);beam((18.14,s*y,11.78),(18.14,s*(y+1.35),8.81),.065,6)
 item('Toolbox',-4,-7,6.6)
 box(-4,-7,7.15,3.3,1.63,1.1,10,.11);box(-4,-7,7.69,3.4,1.69,.18,6,.06)
 for s in S:box(-4+s,-6.13,7.51,.26,.14,.47,4);Z(-4+s*.56,-7,7.75,.43,.08,6)
 X(-4.56,-7,8.16,1.12,.1,6)
else:
 obj('Body')
 for s in S:
  box(-17.75,8.25*s,8,.5,1.5,8.8,1)
  box(-18.09,7.71*s,8,.22,.35,8.8,4)
  for z in [4.4,6,7.6,9.2,10.8]:beam((-18.14,7.88*s,z),(-18.14,8.79*s,z+.64),.18,4)
 box(-17.75,0,13.05,.5,18,1.3,1)
 box(-18.11,0,12.68,.25,15.78,.44,4)
 box(-18.75,0,3.32,2.5,16,.56,5)
 for y in [-6,-3,0,3,6]:tube((-20,y-1.13,3.54),(-20,y+1.13,3.54),.18,4)
 obj('Garage_Ramp',(-20,0,3.6))
 def ramp(t,y):return [-20-8.55*t,y,3.6*(1-t)]
 panel([ramp(0,-7.5),ramp(1,-7.5),[-27.76,-7.5,.014],[-20,-7.5,3.29]],[0,15,0],5)
 for i in range(1,16):
  t=i/16;beam(ramp(t,-7.33),ramp(t,7.33),.067,6)
 for s in S:
  beam(ramp(0,7.33*s),ramp(.95,7.33*s),.16,4)
  for i in range(5):beam(ramp(i/5,7.33*s),ramp(i/5+.09,7.33*s),.17,6)
 for s in S:
  y=s*4.63;c=10 if s<0 else 5
  obj('Snowmobile_'+str(s),(-10.7,y,3.6),1)
  box(-9.7,y,4.37,5.92,2,.99,6,.43)
  for t in S:
   for x in np.arange(-12,-7,.96):
    for r,k,d in [(.48,6,1.06),(.31,12,1.14),(.127,4,1.21)]:tube((x,y+t,4.16),(x,y+t*d,4.16),r,k,10)
   Y=y+t*1.36
   box(-13.1,Y,3.72,4.34,.46,.24,6,.1)
   beam((-15.19,Y,3.73),(-16,Y,4.28),.15,6)
   beam((-16,Y,4.28),(-15.28,Y,4.23),.09,c);beam((-15.28,Y,4.23),(-14.95,Y,3.8),.09,c)
   for x in [-12,-14]:beam((x,Y,3.84),(-13,y+t*.78,5.15),.123,6)
   Z(-13,Y,3.81,1.31,.098,6)
   for j in range(5):Z(-13,Y,4+j*.18,.1,.21,10)
   beam((-13,Y,5.03),(-13,y+t*.72,5.44),.11,6)
   box(-9.78,y+t*1.29,4.82,5.6,.74,.22,6,.07)
   for j in range(9):box(-7.7-j*.48,y+t*1.34,4.96,.08,.58,.069,12)
  for j in range(14):box(-12.31+j*.4,y,3.67,.18,2.15,.14,6)
  box(-10.52,y,5.12,7.33,2.52,.64,c,.26)
  cushion(-9.3,y,5.4,4.84,2.27,.79,6)
  box(-7.13,y,6.14,.51,2.39,1.28,6,.24)
  # swept hood
  rings=[]
  for x,w,h in [(-15,.65,5.64),(-14.44,1.25,6.12),(-12.66,1.43,6.73),(-11.56,1.21,6.22)]:
   q=A([[x,y+w*a,z] for a,z in [(-.7,4.93),(.7,4.93),(1,5.48),(.76,h-.17),(.55,h),(-.55,h),(-.76,h-.17),(-1,5.48)]])
   if rings:
    for i in range(8):face([p[i-1],p[i],q[i],q[i-1]],3 if i in [3,7] else c,(p[i]+p[i-1])/2-[p[i,0],y,5.52])
   else:face(q,c,[-1,0,0])
   rings.append(q);p=q
  face(q,c,[1,0,0])
  for t in S:
   X(-14.86,y+t*.45,5.69,-.24,.38,6,10);X(-15.1,y+t*.45,5.69,-.06,.29,17,10)
   beam((-12.69,y+t,6.54),(-11.99,y+t*.84,7.85),.063,6)
   beam((-12.09,y,6.18),(-11.41,y+t*.79,6.98),.09,6)
   beam((-11.41,y+t*.79,6.98),(-11.22,y+t*1.49,6.93),.126,6)
   beam((-7.09,y+t*.8,4.91),(-5.08,y,4.2),.096,6)
  beam((-11.99,y-.84,7.85),(-11.99,y+.84,7.85),.076,6)
  box(-15.07,y,5.19,.24,1.16,.47,15,.06)
  for t in S:
   beam((-15.33,y+t*.75,4.81),(-14.14,y+t*1.22,5.11),.09,6)
   beam((-14.14,y+t*1.22,5.11),(-13.78,y+t*.83,5.22),.09,6)
   beam((-12.94,y+t*.55,6.69),(-14.39,y+t*.54,6.115),.056,6)
   beam((-11.5,y+t*.89,5.58),(-7.42,y+t*.89,5.58),.073,3)
  beam((-15.33,y-.75,4.81),(-15.33,y+.75,4.81),.09,6)
  box(-12.04,y,6.59,.49,1.39,.61,6,.12)
  X(-11.81,y,6.64,.09,.24,4);X(-11.72,y,6.64,.03,.19,11)
  obj('Glass_Cowl'+str(s),(-10.7,y,3.6))
  face([[-12.69,y-1,6.54],[-12.69,y+1,6.54],[-11.99,y+.84,7.85],[-11.99,y-.84,7.85]],16)
  obj('CargoSled_'+str(s),(-2.82,y,3.6),1)
  box(-2.82,y,4.19,4.88,3.1,.34,8,.08)
  for t in S:
   box(-2.82,y+t*1.14,3.82,4.85,.22,.44,6,.07)
   box(-2.82,y+t*1.49,4.71,4.88,.15,.78,2,.06)
   box(-2.82+t*2.36,y,4.71,.16,2.88,.78,2)
  box(-2.82,y,4.91,4.25,2.62,1.1,1,.19)
  for t in S:box(-2.82+t*1.29,y,5.47,.23,2.72,.09,3)
 for t in S:
  item('WallLamp',-17.4,t*8.2,9)
  for z,r,h,k in [(9,.43,.19,6),(9.19,.32,.88,17),(10.07,.46,.23,4)]:Z(-17.22,t*8.21,z,h,r,k)
  item('BayGuide',-8,t*2.52)
  for j in range(9):box(-16.4+j*2,t*2.52,3.605,1.19,.108,.01,3)
 desk('Workbench',5.6,7,7.66)
 item('Vice',7.86,6.3,6.6)
 Z(7.86,6.3,6.6,.28,.68,6);box(7.86,6.3,7.09,1.05,1.53,.55,12,.08)
 for t in S:box(7.86,6.3+t*.52,7.48,1.22,.28,.51,6,.07)
 tube((7.86,5.62,7.08),(7.86,5.17,7.08),.15,4);X(7.2,5.17,7.08,1.32,.08,6)
 item('Pegboard',5.6,8.53,6.6);box(5.6,8.53,8.61,6.75,.22,4.02,9,.09)
 for j in range(6):
  x=3.14+j*.95;Z(x,8.27,7.46,1.84,.121,5 if j%2 else 10);box(x,8.31,9.43,.78,.31,.34,6,.08)
  beam((x,8.52,9.16),(x,8.06,9.16),.079,4)
 for x in [10.94,12.87]:
  item('Fuel',x,7);box(x,7,4.93,1.78,2.13,2.66,10,.19)
  for t in S:beam((x+t*.62,5.93,4.12),(x-t*.62,5.93,5.74),.068,9);Z(x+t*.49,7,6.21,.52,.1,6)
  X(x-.49,7,6.73,.98,.1,6);Z(x,6.41,6.26,.22,.32,4)
 item('Spares',15.53,6.4)
 for j in range(3):
  Z(15.53,6.4,3.6+j*.9,.87,1.47,6,16);Z(15.53,6.4,4.47+j*.9,.03,.87,12,16)
 item('Skis',6,-8.1)
 for j in range(4):
  x=4+j;box(x,-8.1,6.82,.67,.3,6.44,12,.14);beam((x,-8.1,9.95),(x,-7.76,10.74),.21,12)
 for z in [4.5,8.22]:box(5.5,-8.42,z,4.81,.77,.19,9);box(5.5,-7.86,z,4.81,.17,.23,4)
 item('Winch',13,-6.4);box(13,-6.4,3.85,5.3,3.36,.5,6,.12)
 for t in S:
  box(13+t*2,-6.4,4.91,.39,2.3,1.85,10,.09)
  X(13+t*1.79,-6.4,5.53,-t*.2,1.39,5)
 for i in range(16):X(11.4+i*.2,-6.4,5.53,.19,1.04,6)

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
