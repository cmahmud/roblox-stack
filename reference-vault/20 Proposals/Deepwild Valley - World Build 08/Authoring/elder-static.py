"""Read only. Check the saved place. Oriented box is conservative for wedge tips.
This does not simulate a walk, live animation or Terrain.
Usage: python3 elder-static.py [build.rbxlx]
"""
import xml.etree.ElementTree as ET
import sys,json
from pathlib import Path
from collections import Counter
import numpy as np
D=Path(__file__).resolve().parent
file=Path(sys.argv[1]) if len(sys.argv)>1 else next(p for loc in [D,D.parent] for p in loc.glob('*Deepwild*.rbxlx'))
root=ET.parse(file).getroot()
def name(a):return a.findtext('Properties/string[@name="Name"]')
def child(a,s):return next(k for k in a.findall('Item') if name(k)==s)
def parts(p):
 for e in p.iter("Item"):
  r={h.get("name"):h for h in e.find("Properties")}
  if "size" not in r or "CFrame" not in r:continue
  cf=[float(h.text) for h in r["CFrame"]]
  yield name(e),np.array(cf[0:3]),np.array(cf[3:]).reshape(3,3),np.array([float(h.text) for h in r["size"]]),r["CanCollide"].text=="true"
def overlap(a,b):
 _,p,R,s,_=a
 _,q,T,z,_=b
 if any(abs(p-q)>(np.abs(R)@s+np.abs(T)@z)/2-.015):return False
 # 3+3 independent face normals and 9 crosses of edges.
 axes=np.vstack((R.T,T.T,np.cross(R.T[:,None,:],T.T[None,:,:]).reshape(-1,3)))
 axes=axes[np.linalg.norm(axes,axis=1)>.001];axes/=np.linalg.norm(axes,axis=1)[:,None]
 return all(abs(axes@(p-q))<(abs(axes@R)@s+abs(axes@T)@z)/2-.015)
d=child(child(child(root,"Workspace"),"CC08 Deepwild"),"elder")
results={}
for den,keeper in [("Coalheart Kiln","Caldera"),("The Glassmouth","Hoarfrost"),("The Lightning Cradle","Cumulon")]:
 hill=child(child(d,"Eyries"),den)
 m=child(child(d,"Elders"),keeper)
 flyer=list(parts(m))
 geom=list(parts(hill))
 contacts=Counter(p[0]+" / "+q[0] for p in flyer for q in geom if q[-1] and overlap(p,q))
 rest=next(g for g in geom if g[0]=="Resting stone")
 feet=[t for t in flyer if t[0]=="Foot"]
 assert len(feet)==4
 ledgeY=rest[1][1]+rest[3][1]/2
 delta=max(abs(f[1][1]-f[3][1]/2-ledgeY) for f in feet)
 results[keeper]={"den":den,"animalParts":len(flyer),"animalColliders":sum(t[-1] for t in flyer),"denParts":len(geom),"roostY":round(float(ledgeY),4),"maximumFootToStoneStuds":round(float(delta),5),"staticOBBContacts":dict(contacts),"visibleTrusses":len([g for g in geom if g[0]=="Gilded ascent" and g[-1]])}
print(json.dumps(results,indent=2))
assert all(not d['animalColliders'] and not d['staticOBBContacts'] and d['visibleTrusses']==2 and d['maximumFootToStoneStuds']<.01 for d in results.values()),"Review saved geometry"

