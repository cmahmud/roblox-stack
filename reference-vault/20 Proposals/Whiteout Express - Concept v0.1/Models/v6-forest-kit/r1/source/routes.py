from read import *
def load(n):
 global tri,lo,hi,name
 name=n
 tri=np.vstack([v[f] for k,v,f,w in read('exports/'+n+'.glb') if not k.startswith('Door')])
 lo=tri.min(1);hi=tri.max(1)
def test(p,d):
 a=np.array(p);b=np.array(d)*.5-.005
 t=tri[((lo<a+b)&(hi>a-b)).all(1)]-a
 if not len(t):return True
 u=t-np.roll(t,1,1)
 axes=np.concatenate([np.cross(u[:,0],u[:,1])[:,None],np.cross(u[:,:,None],np.eye(3)).reshape(-1,9,3)],1)
 r=abs(axes)@b
 q=t@axes.transpose(0,2,1)
 hit=~((q.min(1)>r+1e-6)|(q.max(1)<-r-1e-6)).any(1)
 if hit.any():print(name,p,'blocked',np.round(t[hit][0].mean(0)+a,2));return False
 return True
count=0
def walk(x,y,z,h=9,w=5,depth=4):
 global count
 count+=1
 test([x,y,z+h/2],[w,depth,h])
def stair(x,y,z,s,n,r,t):
 for i in range(n):
  walk(x+s*(i+.5)*t,y,z+r*(i+1),9,t-.05,5)
  walk(x+s*(i+.5)*t,y,z+r*(i+1)+r*2,5.3,4,4)
load('RangerTower')
for i in range(4):
 s=(-1)**i;stair(-5*s,1 if s==1 else -5,[0,6.5,13,20][i],s,10,[.65,.65,.7,1][i],1)
 for y in [-5,-2,1]:walk((7.8 if i<3 else 8.9)*s,y,[6.5,13,20,30][i],9,5,5)
for x,y in [(0,3),(-8.9,7),(8.9,7),(0,15.8)]:walk(x,y,30,9,5,5)
load('LumberMill');stair(-8,10,.5,1,16,11.5/16,1)
for x,y in [(19,-3),(19,4),(8,-16),(-22,-16),(-22,-10),(-13,10)]:walk(x,y,.5)
walk(12,10,12)
for n in ['Large','Small']:
 load('RaiderTent_'+n)
 for y in [-11 if n=='Large' else -8]:walk(0,y,.3,8)
 walk(0,0,.3)
load('RaiderGate');walk(0,0,0,8)
load('RaiderCage');walk(0,-6,0);walk(0,0,0)
load('RaiderWatchPlatform');stair(-13,0,0,1,12,10/12,1);walk(3,0,10)
load('HuntersLodge')
for x,y in [(0,-9),(0,0),(6,2),(14,6),(14,9)]:walk(x,y,.5,9,5,5)
load('ForestLodgeCamp');stair(-4,-6,.6,-1,17,12/17,1)
for x,y in [(0,-12),(0,-6),(0,0),(7,0),(0,7)]:walk(x,y,.77)
for x,y in [(-25,-6),(-25,1),(-20,15),(0,13),(19,14)]:walk(x,y,12.6)
load('FootBridge');walk(0,0,.85)
load('RepairShed');test([0,0,12],[70,30,24])
for n,v,*_ in read('../v5-garage/exports/GarageCar.glb'):
 test(v.mean(0)*0+(v.min(0)+v.max(0))/2+[8.07,0,2.25],np.ptp(v,0))
print(count,'samples')
