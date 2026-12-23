"""Check sampled lateral clearance through Build 02 solid rectangular parts.

Usage: python3 geometry_check.py /path/to/the/local/Build02.rbxlx
Needs NumPy; reads only XML and the adjacent route_audit_v2.luau points as text.
This is an offline independent check, not an engine, avatar or multiplayer test.
"""
import sys
from pathlib import Path
import xml.etree.ElementTree as X
tree=X.parse(Path(sys.argv[1]))
m=next(k for k in tree.findall(".//Item[@class=\"Model\"]") if k.find("Properties/string[@name=\"Name\"]").text=="CCWorld02Heritage")
def prop(p,n):
 return next(k for k in p if k.attrib["name"]==n)
def q(p,n):
 return tuple(float(k.text) for k in prop(p,n))
def info(g):
 for i in g.findall(".//Item"):
  p=i.find("Properties")
  if i.attrib["class"] not in ["Part","Seat","WedgePart"]:continue
  yield prop(p,"Name").text, q(p,"CFrame"),q(p,"size"),prop(p,"CanCollide").text=="true",prop(p,"Color3uint8").text

import numpy as np, re
samples=Path(__file__).with_name("route_audit_v2.luau").read_text().split("local routes={")[1].split("\n}")[0]
paths={k:[tuple(map(float,w.split(","))) for w in re.findall("V\\((.*?)\\)",s)] for k,s in re.findall("(\\w+)=\\{(.*)\\}",samples)}
old=next(k for k in tree.findall(".//Item[@class=\"Workspace\"]/Item") if k.find("Properties/string[@name=\"Name\"]").text=="CC Expansion")
boxes=[(n,cf,sz) for g in [m,old] for n,cf,sz,solid,c in info(g) if solid and cf[0]>104 and cf[2]<-11]
cc=np.array([cf[:3] for _,cf,_ in boxes])
rot=np.array([cf[3:] for _,cf,_ in boxes]).reshape(-1,3,3)
ext=np.array([sz for _,_,sz in boxes])*.5
def intersects(st,en):
 count=0; defects=[]
 for n in range(0,len(st),18):
  order=np.arange(n,min(n+18,len(st)))
  v=np.einsum("ijk,nij->nik",rot,st[order,None,:]-cc[None,:,:])
  d=np.einsum("ijk,nj->nik",rot,en[order]-st[order])
  d=np.where(np.abs(d)<1e-10,1e-10,d)
  p,q=(-ext[None,:,:]-v)/d,(ext[None,:,:]-v)/d
  near=np.minimum(p,q).max(axis=-1);far=np.maximum(p,q).min(axis=-1)
  test=np.maximum(0,near)<=np.minimum(1,far)
  for j,k in zip(*np.nonzero(test)):defects.append((st[n+j].round(2).tolist(),boxes[k][0]))
  count+=len(order)
 return count,defects
print("solid box count",len(boxes), "paths",paths.keys())
total=defects=0
for name,route in paths.items():
 start=[];finish=[];ln=0.
 for idx,(a,b) in enumerate(zip(route,route[1:])):
  a,b=np.array(a),np.array(b)
  side=np.cross(b-a,[0,1,0]);L=np.linalg.norm(side)
  side=side/L;ln+=np.linalg.norm(b-a)
  reach=1.53 if name in ["cove","workshop","link"] else (2.6 if name=="main" and idx==0 else 3.56)
  for p in np.linspace(a,b,num=int(np.ceil(L/.45))+1):
   for h in [.55,1.4,2.1,2.45,3.25,4.7,5.75]:
    start.append(p+[0,h,0]-reach*side)
    finish.append(p+[0,h,0]+reach*side)
 nc,err=intersects(np.array(start),np.array(finish));print(name,round(ln,2),"studs",nc,"clearance slices",len(err),"intersections",err[:6])
 total+=nc;defects+=len(err)
print("Total clearance slices", total, "intersections", defects)
if len(paths)!=6 or total<10000 or defects: raise SystemExit(1)

