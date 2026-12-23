from pathlib import Path
import xml.etree.ElementTree as E
from math import *
from collections import Counter,deque
xml=E.parse(Path('/tmp/cc-world04/Case Clicker - Creek & Escarpment Build 04.rbxlx')).getroot()
def nm(p): return p.findtext("Properties/string[@name='Name']")
land=next(x for x in xml.iter('Item') if nm(x)=='CC04Land')
def xyz(f): return tuple(float(f.findtext(s)) for s in 'XYZ')
class Box:
 def __init__(self,p):
  self.type=p.get('class')
  self.name=nm(p)
  f=p.find("Properties/CoordinateFrame[@name='CFrame']")
  self.x,self.y,self.z=xyz(f)
  self.R=[[float(f.findtext(f'R{j}{i}')) for j in range(3)] for i in range(3)]
  self.h=[i/2 for i in xyz(p.find("Properties/Vector3[@name='size']"))]
  self.bx,self.bz=(sum(abs(R[j])*h for h,R in zip(self.h,self.R)) for j in [0,2])
 def ray(self,x,z):
  x-=self.x;z-=self.z
  if abs(x)>self.bx or abs(z)>self.bz:return None
  lo,hi=-1e5,1e5
  for h,(i,j,k) in zip(self.h,self.R):
   c=i*x+k*z
   if abs(j)<1e-6:
    if abs(c)>h+.0001:return None
   else:
    a,b=(-h-c)/j,(h-c)/j
    if a>b:a,b=b,a
    lo,hi=max(lo,a),min(hi,b)
    if hi<lo:return None
  return lo+self.y,hi+self.y,self.name
boxes=[Box(p) for p in land.iter('Item') if p.findtext("Properties/bool[@name='CanCollide']")=='true']
print(len(boxes),Counter(b.type for b in boxes))
R={}
for b in boxes:
 for x in range(max(-128,ceil(b.x-b.bx)),min(128,int(b.x+b.bx)+1)):
  for z in range(max(-100,ceil(b.z-b.bz)),min(113,int(b.z+b.bz)+1)):
   if v:=b.ray(x,z):R.setdefault((x,z),[]).append(v)
vfoot={}
for (x,z),v in R.items():
 for y0,y,n in sorted(v,key=lambda t:t[1]):
  if y>34: continue
  if not any(lo<y+5 and hi>y+.1 for lo,hi,_ in v):
   vfoot[x,z]=round(y,1);break

# conservative reachability: can step or jump <=5Y from this cell to neighbor toward spawn?
seen=set([(-23,50)]);todo=deque(seen)
while todo:
 x,z=todo.popleft()
 for d,e in [(1,0),(-1,0),(0,1),(0,-1)]:
  k=(x+d,z+e)
  if k in seen or k not in vfoot or vfoot[x,z]-vfoot[k]>5: continue
  seen.add(k);todo.append(k)
print("Reachable cells (reverse 5-stud walk/jump approximation)",len(seen))
nodes=set(vfoot)-seen
while nodes:
 first=nodes.pop(); cc={first};todo=deque(cc)
 while todo:
  x,z=todo.popleft()
  for d,e in [(1,0),(-1,0),(0,1),(0,-1)]:
   k=x+d,z+e
   if k not in nodes:continue
   nodes.remove(k);cc.add(k);todo.append(k)
 if len(cc)>5 and min(vfoot[x,z] for x,z in cc) < 10: print('Potential traps',len(cc),min(x for x,z in cc),max(x for x,z in cc),min(z for x,z in cc),max(z for x,z in cc),Counter(vfoot[x,z] for x,z in cc).most_common(4))

