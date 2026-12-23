"""Offline independent swept clearance regression. No Studio access, inputs, or gameplay changes.
Treat each native primitive conservatively as its full oriented bounding box.
Run only after the parent's save. Does not assess Terrain or substitute for gameplay."""
from pathlib import Path
import numpy as np
import xml.etree.ElementTree as E
import json
import sys
basename = 'Case Clicker - Mountain Valley Build 03.rbxlx'
file = Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[2] / basename
if not file.is_file() and len(sys.argv)==1:
    file = Path(__file__).resolve().parent.parent / 'cc-valley' / basename
if not file.is_file():
    raise SystemExit(f'Pass the path to {basename} as the first argument.')
vec = lambda e: np.array([float(e.findtext(k)) for k in 'XYZ'])
roots = E.parse(file).find("Item[@class='Workspace']")
root = next(e for e in roots.findall("Item") if e.findtext('Properties/string[@name="Name"]') == 'CCWorld03Larch')
data=[]; counts={}; geom=set(); duplicates=[];count=0
for e in root.iter("Item"):
    cls=e.get("class");counts[cls]=counts.get(cls,0)+1
    p=e.find('Properties')
    assert cls not in ('LuaSourceContainer','Script','MeshPart','ModuleScript','LocalScript','SpecialMesh','UnionOperation','PartOperation'),cls
    cf=p.find('CoordinateFrame[@name="CFrame"]')
    if cf is None:continue
    count+=1
    name=p.findtext('string[@name="Name"]')
    sz=vec(p.find('Vector3[@name="size"]'))
    center=vec(cf)
    rot=np.array([[float(cf.findtext(f'R{i}{j}')) for j in range(3)] for i in range(3)])
    key=tuple(np.concatenate([center,rot.reshape(-1),sz]).round(3))
    if key in geom:duplicates.append(name)
    geom.add(key)
    assert p.findtext('bool[@name="Anchored"]')=='true'
    if p.findtext('bool[@name="CanCollide"]')!='false':
        data.append([name,center,rot,sz/2])
p=next(e for e in roots.findall("Item") if e.findtext('Properties/string[@name="Name"]')=='CCWorld02Parasol')
for e in p.iter("Item"):
    props=e.find("Properties");cf=props.find('CoordinateFrame[@name="CFrame"]')
    if cf is None:continue
    xyz=vec(cf)
    if not (168<xyz[0]<173 and abs(xyz[2]-68.15)<.005):continue
    if props.findtext("string[@name='Name']") in ('East retaining curb','Invisible cliff safety plane'):
        assert props.findtext("bool[@name='CanCollide']")=='false'
names=[d[0] for d in data]
centers=np.array([d[1] for d in data]);rot=np.array([d[2] for d in data]);half=np.array([d[3] for d in data])
# Every 0.25 stud along route, test 2.7 studs width for standing-room penetrations.
legs=[
 ('threshold',[171.19,2.8,70.5],[177,2.8,70.5]),
 ('lane',[177,2.8,70.5],[212,9,70.5]),
 ('hall',[212,9,70.5],[249.55,9,70.5]),
 ('library',[245.3,9,70.5],[245.3,9,92.2]),
 ('chart',[220.5,9,70.5],[220.5,9,45.6]),
 ('tie-in',[220.5,9,56],[211,9,56]),
 ('trestle',[211,9,56],[190,17,56]),
 ('lookout',[190,17,56],[181.5,17,56]),
]
vert=rot[:,1,:] # for p = origin + vector(0,t,0)
flat=np.abs(vert)<1e-7
v=np.where(flat, 1., vert)
def vertical(points):
    # Ray-box interval in each native part local basis, conservative rectangular test.
    d=np.einsum('pnj,njk->pnk',points[:,None,:]-centers[None,:,:],rot)
    t0=(-half-d)/v;t1=(half-d)/v
    entry=np.where(flat,-np.inf,np.minimum(t0,t1)).max(axis=2)
    exit=np.where(flat,np.inf,np.maximum(t0,t1)).min(axis=2)
    accepted=(entry<exit)&~((np.abs(d)>half)&flat).any(axis=2)
    return entry,exit,accepted
results={}
for name,start,end in legs:
    a,t=np.array(start),np.array(end)
    points=np.linspace(a,t,int(np.ceil(np.linalg.norm(t-a)/.25))+1)
    side=np.cross(t-a,[0,1,0]);side=side/np.linalg.norm(side)
    points=np.vstack([points+side*k for k in np.linspace(-1.35,1.35,7)])
    misses=0;violations={};minhead=100.;maxfloor=0.
    for j in range(0,len(points),80):
        x=points[j:j+80]
        entry,exit,accepted=vertical(x)
        ok=accepted&(exit<.48)&(exit>-.48)
        misses+=int((~ok.any(axis=1)).sum())
        maxfloor=max(maxfloor,float(np.abs(np.where(ok,exit,-np.inf).max(axis=1)).max()))
        hit=accepted&(entry<6.75)&(exit>.48)
        minhead=min(minhead,float(np.where(accepted&(exit>.48),entry,100).min()))
        for row,col in np.argwhere(hit):
            key=names[col]
            if key not in violations:violations[key]={"xyz":x[row].round(3).tolist(),"count":0}
            violations[key]["count"]+=1
    results[name]={"sampled":len(points),"unsupported":misses,"blocked":violations,"minY":round(minhead,3) if minhead<99 else None,"worstDelta":round(maxfloor,3)}
print(json.dumps({"kinds":counts,"parts":count,"colliders":len(data),"duplicate":duplicates,"results":results},indent=2))

