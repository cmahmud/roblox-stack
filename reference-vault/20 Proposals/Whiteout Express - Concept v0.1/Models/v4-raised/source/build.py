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
 for im in g['images']:Path('textures/'+car+im['name']+'.png').write_bytes(data(im['bufferView']))
 for o in g['nodes']:
  p=xyz(o['translation'])
  for pr in g['meshes'][o['mesh']]['primitives']:
   a={k:get(i) for k,i in pr['attributes'].items()}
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
def transfer():
 global orig
 orig=0
 for n,p,m,v,w,u,col,f in read('source/'+car+'.glb'):
  orig+=len(f)
  if n.startswith('Bogie') or n in ['Garage_Ramp','RunningBoards']:continue
  dz=1.9
  if n=='Plow':dz=0
  if n.startswith('Drive_'):
   # keep axle spacing, increase radius to 3.76
   v[:,1]=np.sign(v[:,1])*np.where(abs(v[:,1])<3.91,3.59,abs(v[:,1]));v[:,0]=p[0]+(v[:,0]-p[0])*3.76/3.6;v[:,2]*=3.76/3.6;dz=0;p[2]=3.76
   w[:,[0,2]]*=3.6/3.76
  if n.startswith(('Axles','SideRod','ConnectingRod','Cylinder','Piston')):dz=.16
  if n=='LeadingTruck':
   v[:,0]=30+(v[:,0]-30)*1.25;v[:,2]*=1.25;dz=0;p[2]=1.95;w[:,[0,2]]/=1.25
  if n=='Aisle':v[:,2]=3.6+(v[:,2]-3.6)*2
  w/=np.maximum(1e-12,np.linalg.norm(w,axis=1)[:,None])
  if n.startswith('Arch_'):
   a,d,e=v[f].transpose(1,0,2);bad=(np.cross(d-a,e-a)*w[f].mean(1)).sum(1)<0
   f=f.copy();f[bad]=f[bad,::-1]
  groups={}
  split=n in ('Body','Joinery','Vestibules','Coachwork','Lining','Frame','Chassis')
  for idx in (islands(v,f) if split else [np.arange(len(f))]):
   a=v[f[idx]].reshape(-1,3);x,y,z=(a.min(0)+a.max(0))/2;dx,dy,h=np.ptp(a,axis=0)
   name=n
   if n in ('Body','Joinery','Lining','Coachwork'):
    if n=='Body' and z<3.6:name='Deck'
    elif n in ('Coachwork','Lining') or (abs(y)>8.1 and (abs(x)<end-.85 or abs(y)>8.65) and dy<2.2):name='NearWall' if y<0 else 'FarWall'
    else:name='FrontEnd' if x>0 else 'RearEnd'
   if n=='Body' and name!='Deck':
    for k in idx:
     tri=v[f[k]]
     if (abs(tri[:,1].mean())>9.01 or (tri[:,2].min()>13.67 and abs(tri[:,1].mean())>8.98)) and np.ptp(tri[:,1])<.65 and tri[:,2].max()<13.9:
      side='NearWall' if tri[:,1].mean()<0 else 'FarWall'
     else:side='FrontEnd' if tri[:,0].mean()>0 else 'RearEnd'
     groups.setdefault(side,[]).append(k)
    continue
   if n=='Vestibules':
    if z<3.3 and abs(y)>8:continue
    if z>7 and abs(x)<end+.4:name='FrontEnd' if x>0 else 'RearEnd'
   if n=='Frame' and x<4 and z>3.6:name='FrontEnd'
   if n=='Chassis' and abs(y)>5 and z<2.1: v[np.unique(f[idx]),2]-=.88
   if n.startswith('Glass_Side') and 'Door' not in n:name='NearWall' if y<0 else 'FarWall'
   if n in ('SideJamb','SlideTrack'):name='NearWall'
   if n=='Glass_Cab':name='FrontEnd'
   groups.setdefault(name,[]).extend(idx)
  for name,idx in groups.items():
   pivot=p+[0,0,dz] if name==n else A([0.,0.,5.5])
   P[name]=pivot
   b=D.setdefault(name,{}).setdefault(m,[[],[],[],[]]);ids,ix=np.unique(f[idx].ravel(),return_inverse=True)
   b[3].extend(ix.ravel()+len(b[0]));b[0].extend(v[ids]+[0,0,dz]-pivot);b[1].extend(w[ids]);b[2].extend(u[ids])
   if col is not None:colors.setdefault((name,m),[]).extend(col[ids])
def bogie(x):
 obj('Bogie'+str(int(np.sign(x))),(x,0,2))
 for t in S:
  a=x+t*2.4;tube((a,-6.2,2),(a,6.2,2),.36,6)
  for s in S:
   for y,r,d,c,k in [(3.39,2.22,.2,6,16),(3.59,2,1.24,5,16),(4.83,1.69,.17,6,16),(5,.86,.36,5,12),(6.56,.58,.28,4,10),(6.84,.24,.09,6,8)]:
    tube((a,s*y,2),(a,s*(y+d),2),r,c,k)
   box(a,s*5.98,2,1.56,1.35,1.54,6,.15)
   box(a+t*1.62,s*5.21,1.48,.39,.38,1.18,5)
   tube((a+t*1.62,s*5.21,1.5),(a+t*.9,s*5.88,3.43),.135,6,6)
 for s in S:
  y=s*6.07
  box(x,y,3.52,7.96,1.08,.74,5,.12);box(x,y,1.02,5.54,.94,.34,6)
  box(x,y,4.13,5.9,.93,.54,6);box(x,y,4.56,3.2,1.5,.36,5)
  for t in S:
   for j in range(6):Z(x+t*.68,y,1.18+j*.33,.245,.54,5 if j%2 else 6,8)
   tube((x+t*3.51,y,3.37),(x+t*2.66,y,1.7),.22,5,6)
  for t in S: tube((x+2.4*t,y+s*.53,3.53),(x+2.4*t,y+s*.68,3.53),.145,4,6)
  box(x,y+s*.58,3.56,6.74,.08,.11,4)
def step(x,width,y):
 obj('GrabStep_'+str(x),(x,y,2.2))
 box(x,y,2.01,width,1.77,.38,6,.075)
 box(x,y-.89,2.035,width-.08,.1,.26,4)
 for i in range(4):box(x,y-.61+i*.4,2.185,width-.19,.13,.03,5)
 for s in S:
  a=x+s*(width/2-.24)
  tube((a,y-.62,1.91),(a,y+1.5,4.92),.16,5,6)
  box(a,y+.63,3.45,.26,.32,2.91,6)
  if width>3:
   for z in (4.88,9.66):tube((a,-9.48,z),(a,-11.04,z),.128,6)
   Z(a,-11.04,4.88,4.78,.122,4)
  else:
   Z(a,y+.64,2.2,5.84,.1,4);tube((a,y+.64,8.04),(a,y+1.98,8.04),.1,4)
def ramp():
 obj('Garage_Ramp',(-20,0,5.5))
 def lane(l,r,a,b,h,c,depth):
  start=len(D.get(key,{}).get(0,[[]])[0]);box(-20-(l+r)/2,(a+b)/2,5.5+h-depth/2,r-l,b-a,depth,c)
  v,w=D[key][0][:2]
  for i in range(start,len(v)):
   v[i][2]+=v[i][0]*7.5/18;w[i]=w[i].copy();w[i][0]-=w[i][2]*7.5/18;w[i]/=np.linalg.norm(w[i])
 for a,b in [(-7.5,-4.69),(-3.51,3.51),(4.69,7.5)]:
  lane(0,18,a,b,0,5,.32)
  for j in range(1,18):lane(j-.063,j+.063,a+.04,b-.04,.048,6,.06)
 for s in S:
  lane(0,12.12,s*4.1-.59,s*4.1+.59,0,5,.32)
  lane(0,17.9,s*7.32-.15,s*7.32+.15,.25,4,.33)
  for j in range(9):lane(j*2,j*2+.81,s*7.32-.16,s*7.32+.16,.27,6,.04)
def gear():
 for s in S:
  if not engine or s<0:bogie(s*(15.1 if bunk else 11.5))
 obj('SillAndAir')
 for s in S:
  if not (engine and s>0 or garage and s<0):
   box(s*(end+1.89),0,5.315,.62,5,.29,5)
   for j in range(3):box(s*(end+1.69+j*.19),0,5.466,.08,4.95,.03,6)
  mid=-7 if engine else 0
  box(mid,s*8.74,4.19,end*2-1 if not engine else 21,.67,.64,6)
  box(mid,s*9.09,4.02,end*2-1 if not engine else 21,.065,.12,5)
  a,b=(-7.1,2.7) if engine else (-6.38,6.38)
  tube((a,7.96*s,2.69),(b,7.96*s,2.69),.68,5,12)
  for x in [a+.48,b-.48,(a+b)/2]:
   tube((x,7.96*s,2.69),(x+.23,7.96*s,2.69),.74,6,12)
   box(x,7.96*s,3.83,.24,.35,1.12,6)
  tube((a,8.43*s,3.56),(b,8.43*s,3.56),.09,4,6)
  if engine:
   for x in [8.1,15.75,23.4]:
    for j in range(24):
     def pt(i,r,y):return [x+r*cos(i*pi/12),s*y,3.76+r*sin(i*pi/12)]
     for y in (3.4,3.59):face([pt(j,3.79,y),pt(j+1,3.79,y),pt(j+1,3.36,y),pt(j,3.36,y)],6,[0,s*(1 if y>3.5 else -1),0])
     for r in (3.36,3.79):face([pt(j,r,3.4),pt(j+1,r,3.4),pt(j+1,r,3.59),pt(j,r,3.59)],6,(A(pt(j,r,3.4))-[x,s*3.4,3.76])*np.sign(r-3.5))
    
    box(x,4.13*s,8.39,4.74,1.31,.73,6,.1)
    for j in range(3):box(x,4.93*s,8.09+j*.23,3.42-j*.42,.41,.16,5)
   tube((30,3.39*s,1.95),(30,3.59*s,1.95),2.18,6,16)
   box(30,s*6.61,6.89,3.31,1.74,1.91,6,.16)
   tube((32,6*s,6.31),(34.4,6*s,2.53),.34,5)
   box(15.75,6.02*s,2.27,15.29,.13,.25,4)
 if garage:ramp()
 if engine:step(-7,5.98,-10.63)
 elif bunk:step(-24.53,2.18,-9.61);step(24.53,2.18,-9.61)
 elif garage:step(19.03,2.18,-9.61)
 else:step(0,6.02,-10.63)
cars=dict(Engine=282.3,StorageCar=241.9,BunkCar=196.,MedbayCar=150.1,GarageCar=109.7)
if __name__=='__main__':
 for car in cars:
  engine=car=='Engine';garage=car=='GarageCar';bunk=car=='BunkCar';end=23.5 if bunk else 18
  D={};P={};colors={};transfer();gear()
  print(car,orig,round(orig*1.1),list(D)[:18])
  save('exports/'+car)
