import numpy as np,math,json,struct,glob
from math import sin,cos,pi
from pathlib import Path
A=np.array;S=(-1,1);stage=0
lib=Path('source/v3-storage-medbay/build.py').read_text()
exec(lib[lib.index('def obj'):lib.index("obj('Body')")].replace('if name=="exports/"+car and stage==4:', 'if False:').replace('total+=len(f)//3','total+=len(f)//3\n   if (n,i) in colors:pr[-1]["attributes"]["COLOR_0"]=acc(colors[n,i],"VEC4")'))
def read(path):
 b=Path(path).read_bytes();n=struct.unpack_from('<I',b,12)[0];g=json.loads(b[20:20+n])
 def data(i):
  v=g['bufferViews'][i];j=28+n+v.get('byteOffset',0);return b[j:j+v['byteLength']]
 def get(i):
  a=g['accessors'][i];return np.frombuffer(data(a['bufferView']),{5125:'<u4',5126:'<f4',5123:'<u2'}[a['componentType']]).reshape(a['count'],-1)
 def xyz(v):return A(v)[...,[0,2,1]]*[1,-1,1]
 for im in (g["images"] if path=="source/V4.glb" else []):Path('textures/'+car+im['name']+'.png').write_bytes(data(im['bufferView']))
 for o in g['nodes']:
  p=xyz(o['translation'])
  for pr in g['meshes'][o['mesh']]['primitives']:
   a={k:get(i) for k,i in pr['attributes'].items()}
   if 'rotation' in o:
    x,y,z,t=o['rotation'];axis=A([x,y,z])
    for k in ['POSITION','NORMAL']:
     q=a[k];a[k]=q+2*np.cross(axis,np.cross(axis,q)+t*q)
   yield o['name'],p,[0,1,3,4][pr['material']],xyz(a['POSITION'])+p,xyz(a['NORMAL']),a['TEXCOORD_0'],a.get('COLOR_0'),get(pr['indices']).reshape(-1,3)
def islands(v,f):
 # group adjacent polygons by shared coordinates
 ids=np.unique(v.round(5),axis=0,return_inverse=True)[1].ravel()[f]
 q=np.arange(ids.max()+1)
 while True:
  prev=q.copy();np.minimum.at(q,ids,q[ids].min(1)[:,None]);q=q[q]
  if np.array_equal(q,prev):break
 labels=q[ids[:,0]]
 for k in np.unique(labels):yield np.where(labels==k)[0]
car='GarageCar'
D={};P={};colors={}
L,R=4.65,13.85
def wall(m):
 obj('FarWall',[0,0,5.5],m)
 for l,r in [(-18,L),(R,18)]:
  y=9.45-.3*m
  for low,high in [(5.5,9.1),(13.3,15.6)]:
   box((l+r)/2,y,(low+high)/2,r-l,.3,high-low,[0,3][m])
  for a,b in ([(-18,-15.6),(-12.4,-10.1),(-6.9,-.3),(2.9,L)] if l<0 else [(R,18)]):
   box((a+b)/2,y,11.2,b-a,.3,4.2,[0,3][m])
 box(9.25,9.45-.3*m,14.9,9.2,.3,1.4,[0,3][m])
def copy():
 for n,p,m,v,w,u,c,f in read('source/V4.glb'):
  if n in ['Garage_Ramp','Aisle']:continue
  for k,dx,dy in [('Workbench',-22,0),('Vice',-22,0),('Pegboard',-22,0),('Fuel',-13.05,12.28),('Skis',-12,16.9),('Winch',-13.1,12.6)]:
   if n.startswith(k):
    if k=='Skis':dx=-16.65;dy=16.1
    p=p+[dx,dy,0];v=v+[dx,dy,0]
  if n=='FarWall' and m!=3:wall(m)
  if n.startswith('Skis'):v[:,1]=8.49+(v[:,1]-8.53)*.65
  P[n]=p
  for idx in (islands(v,f) if n in ['FarWall','Deck'] else [np.arange(len(f))]):
   a=v[f[idx]].reshape(-1,3);lo=a.min(0);hi=a.max(0);x,y,z=(lo+hi)/2;dx,dy,h=hi-lo
   if n=='FarWall' and m!=3 and abs(h-4.2)<.001 and abs(dy-.3)<.001 and dx>.6:continue
   if n=='Deck' and len(idx)==28:continue
   if n=="Deck" and lo[0]<-19.9:v[v[:,0]<-19.9,0]=-19.895
   if n=='FarWall' and hi[0]>L and lo[0]<R:
    if dx<30 or h>2:continue
    if lo[2]<14.2:
     tile=int(u[f[idx]].mean((0,1))[0]*4)+4*int(u[f[idx]].mean((0,1))[1]*4)
     for l,r in [(lo[0],L),(R,hi[0])]:box((l+r)/2,y,z,r-l,dy,h,tile)
     continue
   b=D.setdefault(n,{}).setdefault(m,[[],[],[],[]]);ids,ix=np.unique(f[idx].ravel(),return_inverse=True)
   b[3].extend(ix.ravel()+len(b[0]));b[0].extend(v[ids]-p);b[1].extend(w[ids]);b[2].extend(u[ids])
   if c is not None:
    cc=colors.setdefault((n,m),[]);cc.extend([[1]*4]*(len(b[0])-len(ids)-len(cc)));cc.extend(c[ids])
def frame():
 obj('FarWall',P['FarWall'])
 box(9.25,10.1475,5.35,9.5,1.495,.3,6)
 for s in S:
  x=9.25+s*4.78
  box(x,9.88,9.9,.36,1.8,8.84,1,.045)
  box(x,10.76,9.9,.28,.13,8.85,4)
  for j in range(5):box(x,10.85,6.3+j*1.65,.29,.12,.84,6,.03)
  obj('RearEnd',P['RearEnd'])
  box(-18.92,s*7.72,9.9,1.98,.36,8.8,1)
  for z in [5.86,8.7,13.9]:box(-18.98,s*7.93,z,1.96,.12,.16,4)
  obj('FarWall',P['FarWall'])
 box(9.25,9.95,14.4,9.98,1.65,.4,1)
 box(9.25,10.77,14.38,10,.13,.16,4)
 obj('RearEnd',P['RearEnd'])
 box(-19,0,14.52,1.93,15.8,.44,1)
 obj('Chassis',P['Chassis'])
 for s in S:
  for x in [-3,3]:box(x,6.2*s,4.02,.34,.4,1.65,6)
 obj('SillAndAir',P['SillAndAir'])
 for s in S:
  for x in [-5.9,0,5.9]:box(x,s*8.25,3.56,.15,.55,.15,6)
 for sign in S:
  name='Bogie'+str(sign);obj(name,P[name])
  for t in S:
   for side in S:Z(sign*11.5+t*.68,side*6.07,1.07,2.31,.2,6)
 for n in list(P):
  if n.startswith('Skis'):
   obj(n,P[n],1)
   for x in [-6.36,-2]:box(x,8.51,10.12,.18,1.05,.19,6)
  if n.startswith('Winch'):
   obj(n,P[n],1);tube((-.29,6.8,7.43),(3.35,6.8,7.43),.29,5)
   for x in [-.18,3.06]:box(x,6.8,6.47,.16,.32,1.93,6)
 obj('Deck',P['Deck'])
 for j in range(11):
  for y in [.86,4.75]:box(-15+j*1.8,y,5.512,.98,.092,.024,4)
 for x in [8.15,11.9]:
  for s in S:
   box(x+s*1.42,2.45,5.512,.09,11.4,.024,4)
  box(x,-3.23,5.512,2.85,.12,.024,4)
theta=math.asin(7.5/18)
def ramps(side,up):
 origin=A([9.25,11,5.5] if side else [-20,0,5.5])
 out=A([0,1,0] if side else [-1,0,0]);across=A([1,0,0] if side else [0,1,0]);Z=A([0,0,1])
 W=4.5 if side else 7.5
 for i in range(2):
  a=(pi/2-i*pi) if up else -theta
  U=out*cos(a)+Z*sin(a);N=Z*cos(a)-out*sin(a)
  pivot=hinge if i else origin
  name=('Side' if side else 'Rear')+'Ramp_'+('Toe' if i else 'Root')
  obj(name,[0,0,0])
  def slab(l,r,y,d,z,h,c):box((l+r)/2,y,z,r-l,d,h,c)
  for y,d in ([(0,9)] if side else [(0,7.02),(-6.095,2.81),(6.095,2.81)]):
   slab(.025,8.975,y,d,-.14,.28,5)
   for k in range(9):slab(k+.43,k+.57,y,d-.06,.015,.05,6)
  if not side:
   for s in S:slab(.025,2.03 if i else 8.975,s*4.1,1.18,-.14,.28,5)
  for s in S:
   y=s*(W-.16)
   slab(.04,8.68,y,.3,.079,.198,4)
   for k in range(6):slab(k*1.5+.05,k*1.5+.78,y,.305,.182,.04,6)
  if i:
   for s in S:
    for j in range(2):
     tube((3.4+j*1.4,s*.05,.045),(4.55+j*1.4,s*1.68,.045),.085,4,6)
  for j in range(-int(W)+1,int(W)):
   if not i:
    start=len(D[name][0][0]);tube((0,j-.4,0),(0,j+.4,0),.105,4)
    for arr in D[name][0][:2]:
     for k in range(start,len(arr)):
      x,y,z=arr[k];arr[k]=A([x*cos(a)+z*sin(a),y,-x*sin(a)+z*cos(a)])
   tube((0 if i else 9,j-.5,-.34),(0 if i else 9,j+.5,-.34),.05,4 if i else 6) if j%2==i else None
   if j%2==i:box(.059 if i else 8.941,j,-.302,.112,.64,.108,6)
  v,w=D[name][0][:2];M=A([U,across,N])
  # local coordinates U x across point down
  D[name][0][0]=(A(v)+[0,0,.34*i])@M;D[name][0][1]=A(w)@M
  D[name][0][3]=A(D[name][0][3]).reshape(-1,3)[:,::-1].ravel().tolist()
  P[name]=pivot;hinge=origin+9*U-.34*N
def finish():
 for (n,m),cc in colors.items():cc.extend([[1]*4]*(len(D[n][m][0])-len(cc)))
if __name__=='__main__':
 copy();frame();finish()
 for up in [False,True]:
  for side in [False,True]:
   for k in ['Root','Toe']:D.pop(('Side' if side else 'Rear')+'Ramp_'+k,None)
   ramps(side,up)
  save('source/Raised' if up else 'exports/GarageCar')
