"""Offline transfer walkway audit of saved, authored solids only. This is not a live locomotion check or Terrain test."""
import numpy as np, json, xml.etree.ElementTree as ET
from pathlib import Path
D=Path(__file__).resolve().parent
if D.name=="Authoring": D=D.parent
world=next(D.glob('*Deepwild*.rbxlx'))
root=ET.parse(world)
names=[]; matrices=[]; sizes=[]; loc=[]
n=lambda i:i.findtext('./Properties/string[@name="Name"]')
for folder in root.iter('Item'):
    if n(folder) not in ('elder','transit'):continue
    for i in folder.iter('Item'):
        if i.get('class') not in ('Part','TrussPart','WedgePart','Seat'):continue
        p={j.get('name'):j for j in i.find('Properties')}
        if p['CanCollide'].text!='true':continue
        names.append(n(i))
        cf=[float(x.text) for x in p['CFrame']]
        loc.append(cf[:3]); matrices.append(np.array(cf[3:]).reshape(3,3)); sizes.append([float(d.text)/2 for d in p['size']])
O,R,H=np.array(loc),np.array(matrices),np.array(sizes)
paths={
"mine_lift":[(228,10.4,-8.35),(234,10.4,-8.35),(241.6,10.4,-9.35),(241.6,10.4,-18),(245,10.4,-21.35)],
"lift_cable":[(245,63,-21.35),(257,63,-21.35),(257,63,-32),(257,63,-41.5),(244,63,-48)],
"cable_den":[(285.9,183,-149.3),(290,183,-149.3),(290,183,-162.8),(286,183,-162.8),(286,183,-167.5)],
"north_dock":[(64.35,1.18,103),(64.35,-2.35,112.76),(64.35,-2.35,120)],
"south_dock":[(64.35,-2.35,201),(64.35,-2.35,208.23),(64.35,17.25,241.5),(64.35,15.93,251.68)],
}
results={}
def r(x):return [round(v,2) for v in x]
for label,path in paths.items():
    result={'probe_count':0,'unsupported':0,'body_obstructed':0,'wide_unsupported':0,'first':{}}
    for a,b in zip(path,path[1:]):
        a,b=np.array(a),np.array(b)
        delta=b-a; lateral=np.cross(delta,[0,1,0]); lateral=lateral/np.linalg.norm(lateral)
        for q in np.linspace(a,b,int(np.linalg.norm(delta)*8)+2):
            for width in (-1,0,1):
                point=q+width*lateral
                result['probe_count']+=1
                def matches(height):
                    local=np.einsum('ij,ijk->ik',point+[0,height,0]-O,R)
                    return np.flatnonzero((abs(local)<H+0.001).all(axis=1))
                if not any(len(matches(y)) for y in (-.02,-.22,-.47,-.7)):
                    cat='wide_unsupported' if width!=0 else 'unsupported'
                    result[cat]+=1;result['first'].setdefault(cat,r(point))
                for y in (0.8,1.55,2.5,3.4,4.3,5.3):
                    obstacles=matches(y)
                    if len(obstacles):
                        result['body_obstructed']+=1
                        result['first'].setdefault("body_obstructed", [r(point),y,names[obstacles[0]]])
                        break
    results[label]=result
print(json.dumps(results,indent=1))
