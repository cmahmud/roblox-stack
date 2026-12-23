# Read-only structural check on the saved shrine. Does not simulate play.
from pathlib import Path
import xml.etree.ElementTree as ET
from itertools import product
from math import dist
from json import dumps

def inspect(file):
    doc=ET.parse(file)
    def name(item):
        return item.findtext('./Properties/string[@name="Name"]')
    w=doc.find('Item[@class="Workspace"]')
    (m,)= [v for v in w.iter('Item') if name(v)=='Rainbell']
    (pads,)= [v for v in m.findall('Item') if name(v)=='Pads']
    def pos(p,k='CoordinateFrame[@name="CFrame"]'):
        vec=p.find('Properties/'+k)
        return tuple(float(vec.findtext(d)) for d in 'XYZ')
    def box(p):
        u=pos(p)
        v=pos(p,'Vector3[@name="size"]')
        return tuple((x-y/2,x+y/2) for x,y in zip(u,v))
    plates={name(o):pos(o) for o in pads.findall('Item')}
    assert set(plates)=={'Rain','Root','Bloom','Heartstone','Wisp1','Wisp2','Wisp3','Wisp4'}
    game=[v for k,v in plates.items() if k.startswith('Wisp')]
    seq=[(plates['Heartstone'],)+k for k in product(game,repeat=4) if all(k[i]!=k[i+1] for i in range(3))]
    assert len(seq)==108
    srcs={name(p):p.findtext('Properties/ProtectedString[@name="Source"]') for p in doc.iter('Item') if name(p) in ('CC08TempleServer','CC08TempleClient')}
    assert len(srcs)==2 and all(srcs.values())
    parts=[i for i in m.iter('Item') if i.get('class')=='Part']
    solids=[i for i in parts if i.findtext('Properties/bool[@name="CanCollide"]')=='true']
    for p in solids:
        assert p.findtext('Properties/bool[@name="Anchored"]')=='true'
        assert float(p.findtext('Properties/float[@name="Transparency"]'))<.95
    # Walkable staircase, passage, side tiles and rear chamber are axis-aligned here.
    def clear(xrange,zrange):
        for p in solids:
            if name(p) in ('Left','Right'):continue
            x,y,z=box(p)
            if x[0]<xrange[1] and x[1]>xrange[0] and z[0]<zrange[1] and z[1]>zrange[0] and y[0]<27.7 and y[1]>20.49:
                raise AssertionError((name(p),box(p)))
    clear((89,109),(311,322))
    clear((96,102),(322,333))
    clear((90,108),(333,348))
    steps=sorted([box(o) for o in solids if name(o)=='Granite rise'],key=lambda b:b[2][0])
    assert len(steps)==6 and max(steps[i+1][1][1]-steps[i][1][1] for i in range(5))<.65
    lights=len(m.findall('.//Item[@class="PointLight"]'))
    return dict(parts=len(parts),solid=len(solids),lights=lights,plates=plates,validChasePaths=len(seq),longestChaseStuds=round(max(sum(dist(a,b) for a,b in zip(s,s[1:])) for s in seq),2),stairs=len(steps),runtime=sorted(srcs))
if __name__=="__main__":
    root=Path(__file__).resolve().parent
    if root.name=="Authoring": root=root.parent
    print(dumps(inspect(next(root.glob('*Build 08.rbxlx'))),indent=2))

