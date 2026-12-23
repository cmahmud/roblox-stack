"""Static cross-check of the saved Build 03 west routes. No Studio connection.
CFrame oriented boxes, including visible noncolliding intrusions; terrain and
avatar behavior require separate live verification. Inputs are read-only.
"""
from pathlib import Path
from xml.etree import ElementTree as ET
import math,collections,json,sys
source=Path(sys.argv[1]) if len(sys.argv)>1 else next(Path('/tmp/cc-valley').glob('*03.rbxlx'))
w=ET.parse(source).find("Item[@class='Workspace']")
def name(item):
 return item.findtext("Properties/string[@name='Name']")
g=[a for a in w.findall("Item") if name(a)=="CCWorld03Falls"]
assert len(g)==1,"Expected exactly one installed west group"
g=g[0]
boxes=[]
for item in w.iter("Item"):
 p=item.find("Properties")
 if p is None or item.get('class')=='Terrain':continue
 f=p.find("CoordinateFrame[@name='CFrame']")
 s=p.find("Vector3[@name='size']")
 if f is None or s is None:continue
 o=tuple(float(f.findtext(a)) for a in 'XYZ')
 h=[float(s.findtext(a))/2 for a in 'XYZ']
 r=[[float(f.findtext(f'R{i}{j}')) for i in range(3)] for j in range(3)]
 ext=[sum(abs(ax[i])*q for ax,q in zip(r,h)) for i in range(3)]
 if any(o[i]+ext[i]<lo or o[i]-ext[i]>hi for i,(lo,hi) in enumerate([(-143,-79),(7,32),(-122,-61)])): continue
 solid=p.findtext("bool[@name='CanCollide']","true")=="true"
 if not solid and float(p.findtext("float[@name='Transparency']",0))>.98: continue
 boxes.append((name(item),o,h,r,ext,solid))
def cut(x,z):
 for tag,(cx,cy,cz),h,r,e,solid in boxes:
  dx,dz=x-cx,z-cz
  if abs(dx)>e[0]+1e-5 or abs(dz)>e[2]+1e-5: continue
  lo,hi=-2e4,2e4
  for d,(a,b,c) in zip(h,r):
   q=a*dx+c*dz
   if abs(b)<1e-6:
    if abs(q)>d+1e-5: lo=2e5;break
   else:
    l,u=sorted([(-d-q)/b+cy,(d-q)/b+cy])
    lo=max(lo,l);hi=min(hi,u)
  if lo<=hi:yield tag,lo,hi,solid
F=10.1
steps=[(-83.37,3.1,-63),(-83.37,F,-87.17),(-83.37,F,-91.04),(-103,F,-91.04),(-117.6,12.32,-91.04),(-132.5,F,-91.04),(-136.5,F,-91.04),(-136.5,F,-87),(-136.5,15.5,-73.2),(-136.5,15.5,-69.2),(-128,15.5,-69.2),(-128,15.5,-73.2),(-128,24.95,-98.4),(-128,24.95,-102)]
loop=[(-136.5,F,-91.04),(-136.5,F,-116.8),(-99,F,-116.8),(-99,F,-91.04)]
bad=collections.defaultdict(list)
total=0
for label,path in [('switchback',steps),('underfall',loop)]:
 for a,b in zip(path,path[1:]):
  dx,dy,dz=[x-y for x,y in zip(b,a)]
  length=math.hypot(dx,dz)
  n=math.ceil(length/.25)
  for offset in [-2.1,-1.05,0,1.05,2.1]:
   prev=None
   for i in range(n+1):
    x,y,z=a[0]+dx*i/n+offset*dz/length,a[1]+dy*i/n,a[2]+dz*i/n-offset*dx/length
    q=tuple(round(t,3) for t in (x,y,z));total+=1
    hits=list(cut(x,z))
    floor=max((hi for tag,lo,hi,solid in hits if solid and -.16<=hi-y<=.51),default=None)
    if floor is None:
     bad[label+' missing floor'].append(q);continue
    if prev is not None and abs(floor-prev)>.47:bad[label+' discontinuity'].append(q)
    prev=floor
    for tag,lo,hi,solid in hits:
     if lo<floor+5.9 and hi>floor+.23:bad[('solid: ' if solid else 'visual: ')+tag].append(q)
print(json.dumps(dict(stations=total,findings={key:[len(v),v[0],v[-1]] for key,v in bad.items()},
 parts=sum(1 for i in g.iter('Item') if i.get('class') in ['Part','WedgePart']),
 stairs=sum(1 for i in g.iter('Item') if name(i).startswith('Tread ')),
 sprays=sum(1 for i in g.iter('Item') if name(i)=='CCValleySpray'),
 scripts=sum(1 for i in g.iter('Item') if 'Script' in i.get('class'))),indent=2))
assert not any(not key.startswith('visual:') for key in bad),"Review interrupted walk"

