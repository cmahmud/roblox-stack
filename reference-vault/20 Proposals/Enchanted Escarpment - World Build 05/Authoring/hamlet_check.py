"""Approximate Build05 switchback route test for saved Roblox XML only.
No Studio or gameplay. Sample .5 studs at 3 offsets, verify continuous
floor and 5.5-stud envelope free of visible colliding parts. Terrain
voxels and feet collision physics require independent Studio walk QA.
"""
from pathlib import Path
import xml.etree.ElementTree as ET
from collections import Counter
import math
import sys

def xyz(e):
    return tuple(float(e.findtext(c)) for c in "XYZ")

def name(e):
    return e.findtext("Properties/string[@name='Name']")

class Box:
    def __init__(self, elem):
        self.label = name(elem)
        frame = elem.find("Properties/CoordinateFrame[@name='CFrame']")
        self.xyz = xyz(frame)
        self.axes = tuple(tuple(float(frame.findtext(f'R{r}{c}')) for r in range(3)) for c in range(3))
        self.halves = tuple(v*.5 for v in xyz(elem.find("Properties/Vector3[@name='size']")))
        self.rad = tuple(sum(abs(ax[i])*r for ax,r in zip(self.axes,self.halves)) for i in range(3))

    def vertical(self,x,z):
        dx, dz = x-self.xyz[0], z-self.xyz[2]
        if abs(dx) > self.rad[0]+1e-5 or abs(dz) > self.rad[2]+1e-5:
            return None
        lo, hi = -math.inf, math.inf
        for (i,j,k),r in zip(self.axes,self.halves):
            s = dx*i+dz*k
            if abs(j)<1e-6:
                if abs(s)>r+1e-5:
                    return None
                continue
            a,b = sorted(((-r-s)/j,(r-s)/j))
            lo,hi=max(a,lo),min(b,hi)
            if hi<lo:
                return None
        return self.label, self.xyz[1]+lo, self.xyz[1]+hi

def audit(route):
    problems=Counter()
    samples=0
    for a,b in zip(route,route[1:]):
        x1,y1,z1=a
        dx,dy,dz=(v-u for u,v in zip(a,b))
        dist=math.hypot(dx,dz)
        steps=math.ceil(2*dist)
        for idx in range(steps+1):
            f=idx/steps
            for off in (-1.2,0,1.2):
                samples+=1
                x,y,z=x1+dx*f+off*dz/dist,y1+dy*f,z1+dz*f-off*dx/dist
                spans=[hit for box in boxes if (hit:=box.vertical(x,z)) is not None]
                floors=[hi for _,_,hi in spans if y-.38<=hi<=y+.38]
                if not floors:
                    problems["missing surface"]+=1
                    continue
                floor=max(floors)
                for label,lo,hi in spans:
                    if hi>floor+.15 and lo<floor+5.5:
                        problems[label]+=1
    return samples,dict(problems)

path=Path(sys.argv[1]) if len(sys.argv)>1 else next(Path(__file__).parent.glob("*05.rbxlx"))
root=ET.parse(path).getroot()
hamlet=next((e for e in root.iter("Item") if name(e)=="Bellflower Steps"),None)
if hamlet is None:
    raise SystemExit("Bellflower Steps not serialized yet")
allparts=[e for e in root.iter("Item") if e.get("class") in {"Part","TrussPart","SpawnLocation","WedgePart","MeshPart"}]
boxes=[Box(e) for e in allparts if e.findtext("Properties/bool[@name='CanCollide']")=="true"]
boxes=[b for b in boxes if b.xyz[0]-b.rad[0] < -35 and b.xyz[0]+b.rad[0] > -179]
print("Bellflower part count:",sum(1 for e in hamlet.iter("Item") if e.get("class") in {"Part","TrussPart"}))
routes={
"main": [(-63.5,1.04,24),(-70.4,2.11,24),(-71,2,24),(-107,2,24),(-107,2,19),(-107,23,-34),(-107,23,-39),(-143.5,23,-39),(-143.5,23,-34),(-143.5,51,23),(-143.5,51,28),(-155,51,28),(-155,51,4),(-167.5,51,4)],
"shortcut entry":[(-90,2,24),(-90,2,-7.5),(-115.5,2,-7.5)],
"shortcut mid":[(-121,23,-7.5),(-122,23,-7.5),(-122,23,-53),(-146.5,23,-53)],
"skywalk":[(-38,17,-49),(-69,17,-49)]+[(-69-50.28*i/5,17.05+6*i/5-4*i/5*(1-i/5),-49) for i in range(1,6)]+[(-125,23,-49),(-125,23,-39)],
"shortcut upper":[(-152,51,-53),(-155,51,-53),(-155,51,28)]
}
for label,route in routes.items():
    print(label, audit(route))

