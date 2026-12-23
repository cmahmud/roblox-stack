"""Saved-place analytic cross-check, not a character playtest.
Check Oldbound's static route lanes vs *all* intersecting solid part boxes.
No Studio connection or edits. Volume checks conservative for cylinders and
wedges. Terrain/streaming and live walk require independent Studio checks."""
from pathlib import Path
from math import ceil, hypot, inf
from collections import Counter
import base64,json,sys,xml.etree.ElementTree as ET
P=Path(__file__).parent
def name(el):return el.findtext("Properties/string[@name='Name']")
def xyz(el):return tuple(float(el.findtext(t)) for t in 'XYZ')
def dot(a,b):return sum(x*y for x,y in zip(a,b))
def minus(a,b):return tuple(x-y for x,y in zip(a,b))
def cross(a,b):return tuple(a[(i+1)%3]*b[(i+2)%3]-a[(i+2)%3]*b[(i+1)%3] for i in range(3))
class Box:
 def __init__(self,el):
  self.name=name(el)
  mat=el.find("Properties/CoordinateFrame[@name='CFrame']")
  self.c=xyz(mat)
  self.axes=tuple(tuple(float(mat.findtext('R%d%d'%(row,col))) for row in range(3)) for col in range(3))
  self.ext=tuple(v*.5 for v in xyz(el.find("Properties/Vector3[@name='size']")))
  self.r=tuple(sum(abs(axis[i])*h for axis,h in zip(self.axes,self.ext)) for i in range(3))
  self.solid=el.findtext("Properties/bool[@name='CanCollide']")=="true"
  self.animated=bool(shared.get(el.findtext("Properties/SharedString[@name='Tags']")))
  self.anchored=el.findtext("Properties/bool[@name='Anchored']")=="true"
 def yinterval(self,x,z):
  dx,dz=x-self.c[0],z-self.c[2]
  if abs(dx)>self.r[0]+1e-5 or abs(dz)>self.r[2]+1e-5:return
  lo,hi=-inf,inf
  for (i,j,k),h in zip(self.axes,self.ext):
   u=i*dx+k*dz
   if abs(j)<1e-5:
    if abs(u)>h+1e-5:return
   else:
    a,b=sorted(((-h-u)/j,(h-u)/j))
    lo,hi=max(lo,a),min(hi,b)
    if hi<lo-1e-5:return
  return self.name,lo+self.c[1],hi+self.c[1]
 def radius(self,v):return sum(abs(dot(axis,v))*h for axis,h in zip(self.axes,self.ext))
 def touches(self,other):
  d=minus(self.c,other.c)
  if any(abs(a)>b+c+.05 for a,b,c in zip(d,self.r,other.r)):return False
  axes=self.axes+other.axes+tuple(cross(a,b) for a in self.axes for b in other.axes)
  return all(abs(dot(d,u))<=self.radius(u)+other.radius(u)+.05 for u in axes)
def inspect(path):
 global shared
 root=ET.parse(path).getroot()
 shared={x.attrib["md5"]:base64.b64decode(x.text or b"") for x in root.find("SharedStrings")}
 model=next((it for it in root.iter('Item') if name(it)=='Oldbound Pair'),None)
 if model is None:sys.exit("Canopy not serialized")
 own={el for el in model.iter("Item") if el.get('class')=='Part'}
 canopy=[Box(e) for e in own]
 print("parts",len(own),"animated",sum(b.animated for b in canopy),"mobile or moving collider",[(b.name,b.c) for b in canopy if b.animated and b.solid or not b.anchored])
 world=next(el for el in root.iter('Item') if el.get('class')=='Workspace')
 allparts=[Box(e) for e in world.iter('Item') if e.get('class') in {'Part','TrussPart','MeshPart','WedgePart','CornerWedgePart','SpawnLocation'} and e.findtext("Properties/bool[@name='CanCollide']")=="true"]
 boxes=[b for b in allparts if abs(b.c[0])-b.r[0]<110 and abs(b.c[2]-350)-b.r[2]<60]
 links=[set() for _ in canopy]
 for i,b in enumerate(canopy):
  for j in range(i):
   if b.touches(canopy[j]):links[i].add(j);links[j].add(i)
 unseen=set(range(len(links)))
 while unseen:
  q=[unseen.pop()]
  for i in q:
   add=unseen.intersection(links[i]);unseen.difference_update(add);q.extend(add)
  if len(q)>100:print("Grounded component",len(q),"parts")
  elif canopy[q[0]].name!="Amber moth":print("Inspect unconnected:",[(canopy[i].name,tuple(round(v,1) for v in canopy[i].c)) for i in q[:6]])
 for lab,route in json.loads((P/'canopy-route.json').read_text()).items():
  issues=Counter();first={};samples=0
  for start,end in zip(route,route[1:]):
   dx,dy,dz=minus(end,start)
   d=hypot(dx,dz);n=ceil(d*3)
   for i in range(n+1):
    f=i/n
    y=start[1]+dy*f
    if abs(d-19)<.05 and abs(dy-5)<.05:y=start[1]+dy*min(1,max(0,(f*d-3.5)/12))
    for offset in (-1.45,0,1.45):
     x=start[0]+f*dx+offset*dz/d;z=start[2]+f*dz-offset*dx/d
     hits=[v for b in boxes if (v:=b.yinterval(x,z))]
     floor=max([hi for _,_,hi in hits if abs(hi-y)<.35],default=None)
     samples+=1
     bad=[] if floor is not None else ["missing floor"]
     if floor is not None:bad+=[k for k,lo,hi in hits if hi>floor+.25 and lo<floor+5.8]
     for k in bad:
      issues[k]+=1;first.setdefault(k,tuple(round(v,2) for v in (x,y,z)))
  print(lab,samples,dict(issues),first)
if __name__=="__main__":inspect(sys.argv[1] if len(sys.argv)>1 else next(P.glob('*06.rbxlx')))
