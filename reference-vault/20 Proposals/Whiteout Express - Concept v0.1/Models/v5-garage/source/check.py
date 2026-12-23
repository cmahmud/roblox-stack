from build import *
for file in ['exports/GarageCar','source/Raised']:
 shells=[];names=[];total=0
 for n,p,m,v,w,u,c,f in read(file+'.glb'):
  a,d,e=v[f].transpose(1,0,2);dots=(np.cross(d-a,e-a)*w[f].mean(1)).sum(1)
  assert dots.min()>0,(n,dots.min())
  total+=len(f)
  for j in islands(v,f):
   q=v[f[j]].reshape(-1,3);shells.append([q.min(0),q.max(0)]);names.append(n)
 lo,hi=A(shells).transpose(1,0,2)
 print(total,lo.min(0),hi.max(0))
 edges=(lo[:,None]<=hi[None]+.0001).all(2);edges &= edges.T.copy()
 seen=set()
 for j in range(len(names)):
  if j in seen:continue
  group={j}
  while True:
   prev=len(group);group.update(np.where(edges[list(group)].any(0))[0])
   if len(group)==prev:break
  seen.update(group)
  assert len(group)==len(names),(names[j],len(group))
 for j,n in enumerate(names):
  if 'Ramp_' not in n or 'Raised' not in file:continue
  dist=np.minimum(hi,hi[j])-np.maximum(lo,lo[j])
  for k in np.where((dist>.0002).all(1))[0]:
   assert names[k]==n,(n,names[k])
from collections import Counter
def bounds(file):
 meshes=list(read(file+'.glb'));v=np.vstack([i[3] for i in meshes]);counts=Counter()
 for n,p,m,q,w,u,c,f in meshes:counts[n]+=len(f)
 print(file,len(counts),counts.most_common(1),v.min(0).round(4),v.max(0).round(4))
 return v.min(0),v.max(0)
a,b=bounds('source/Park')
r,s=bounds('source/Red')
g,h=bounds('source/Gold')
assert r[0]-b[0]>=4 and 17.17-h[0]>=4 and r[1]+8.53>=4 and 5.09-b[1]>=4
assert r[0]>4.75 and h[0]<13.75 and s[2]<14.2
assert b[2]<14.3 and a[1]>-7.5 and b[1]<7.5
for name in ['Ride','Drive','SnowCrawler','Snowmobile_Red','Snowmobile_Mustard']:
 l,u=bounds('source/'+name)
 if name=='Drive':assert l[2]>-2 and max(abs(l[1]),abs(u[1]))<3.51
 if name=='Ride':assert l[0]>4.75 and u[0]<13.75
assert math.degrees(theta)<=25
bounds('exports/GarageCar')
print('hinge',9*cos(theta)-.34*sin(theta),5.5-9*sin(theta)-.34*cos(theta),math.degrees(theta))
