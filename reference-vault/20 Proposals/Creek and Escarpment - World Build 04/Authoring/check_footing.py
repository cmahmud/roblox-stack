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
boxes=[Box(p) for p in xml.iter('Item') if p.get('class') in {'Part','TrussPart','WedgePart'} and p.findtext("Properties/bool[@name='CanCollide']")=='true']
print(len(boxes),Counter(b.type for b in boxes))

def check(name,points):
 errs=Counter()
 count=0
 for (X,Y,Z),(U,V,W) in zip(points,points[1:]):
  a,b,c=U-X,V-Y,W-Z
  d=ceil(hypot(a,b,c))
  e=hypot(a,c)
  for i in range(d+1):
   for tab in [-.95,0,.95]:
    x,y,z=X+i*a/d-tab*c/e,Y+i*b/d,Z+i*c/d+tab*a/e
    spans=[r for p in boxes if (r:=p.ray(x,z))]
    tops=[hi for lo,hi,_ in spans if y-1.13<=hi<=y+1.15]
    count+=1
    if not tops:
     errs['hole']+=1
     continue
    top=max(tops)
    for lo,hi,t in spans:
     if lo<top+5.2 and hi>top+.16: errs[t]+=1
 print(name,count,errs)
check('east',[(81,1,59),(81,17,-44),(81,17,-51),(68,17,-51)])
check('west',[(-106,33,12),(-106,33,-10),(-94,33,-10),(-94,33,-14),(-94,17,-47),(-94,17,-51),(-69,17,-51)])
check('splash',[(-15,1,-31),(-15,1,-70),(-11,1,-70),(-11,1,-84),(11,1,-84),(11,1,-70),(15,1,-70),(15,1,-31)])
check('ford',[(-19,1,3),(19,1,3)])
check('arch',[(-54,1,82),(-53,1,82),(-28,11,82),(28,11,82),(53,1,82),(54,1,82)])

