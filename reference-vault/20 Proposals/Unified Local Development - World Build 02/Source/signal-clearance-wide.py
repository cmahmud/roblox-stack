from xml.etree import ElementTree as T
import glob,sys
R=T.parse(sys.argv[1]).getroot()
def name(o):return o.findtext("Properties/string[@name='Name']")
w=R.find("Item[@class='Workspace']")



def coords(a):
 props=a.find('Properties')
 cf=props.find("CoordinateFrame[@name='CFrame']")
 sz=props.find("Vector3[@name='size']")
 if cf==None or sz==None:return
 t=[float(cf.findtext(q)) for q in 'XYZ']
 u=[float(sz.findtext(q)) for q in 'XYZ']
 d=[sum(abs(float(cf.findtext(f'R{r}{c}')))*u[c] for c in range(3)) for r in range(3)]
 return [round(v,2) for i in range(3) for v in [t[i]-d[i]*.5,t[i]+d[i]*.5]]+[props.findtext("bool[@name='CanCollide']")=='true']

g=next(o for o in w.findall('Item') if name(o)=='CCWorld02Signal')
ps = [(x,coords(x)) for x in g.iter('Item') if coords(x)]

import math,collections
def collider(a):
 props=a.find('Properties')
 cf=props.find("CoordinateFrame[@name='CFrame']")
 sz=props.find("Vector3[@name='size']")
 if cf==None or sz==None or props.findtext("bool[@name='CanCollide']")!='true':return
 t=[float(cf.findtext(q)) for q in 'XYZ']
 u=[float(sz.findtext(q))/2 for q in 'XYZ']
 r=[[float(cf.findtext(f'R{r}{c}'))for r in range(3)] for c in range(3)]
 k=coords(a)
 return name(a),t,u,r,k
cols=list(filter(None,[collider(a)for a in w.iter('Item') if a.get('class')!='Terrain']))
def cuts(x,z):
 hit=[]
 for n,(ox,oy,oz),u,rot,k in cols:
  if not k[0]-.01<=x<=k[1]+.01 or not k[4]-.01<=z<=k[5]+.01:continue
  low=-1e6; high=1e6
  for v,(a,b,c) in zip(u,rot):
   d=a*(x-ox)+c*(z-oz)
   if abs(b)<.0001:
    if abs(d)>v+.0001:low=1e9;break
   else:
    l,h=sorted([(-v-d)/b+oy,(v-d)/b+oy])
    low=max(l,low);high=min(h,high)
  if low<=high:hit.append((low,high,n))
 return hit
segments={
 'A-gate':[(46,.8,12.5),(46,.8,-32.4),(46,3.1,-54.1),(46,3.1,-61),(44.15,3.1,-73)],
 'B-gallery':[(44.15,3.1,-73),(44.15,3.1,-86.6),(34,3.16,-86.6),(34,3.1,-73)],
 'C-crossing':[(44.15,3.1,-73),(-6.73,3.1,-73),(-18,4.91,-73),(-29.22,3.1,-73),(-46,3.1,-73)],
 'D-beacon':[(-46,3.1,-73),(-46,3.1,-61)],
 'E-loft':[(-46,3.1,-73),(-67,3.15,-73),(-70,3.21,-73)],
 'F-falls':[(-46,3.1,-73),(-46,3.1,-82)],
 'G-high':[(-56.84,3.1,-73),(-56.84,3.1,-62.04),(-62,3.1,-62.04),(-80,3.1,-62.04),(-83.37,3.1,-62.04),(-83.37,3.1,-63),(-83.37,10.1,-87.17),(-83.37,10.1,-92.0),(-60,10.1,-92.0)],
 'H-secret':[(-54.07,3.1,-73),(-54.07,3.1,-85.26),(-67,3.1,-85.26),(-67,3.1,-89.0)]
}
print("Wider walks, Lantern Steps: saved XML dry-clearance check, oriented boxes only, excludes terrain; not avatar proof.")
print(len(ps),"authored parts",sum(1 for _,c in ps if c[-1]),"colliders")
nt=0
for name1,seg in segments.items():
 bad=collections.defaultdict(list)
 count=0
 for (x,y,z),(x2,y2,z2) in zip(seg,seg[1:]):
  dx=x2-x; dz=z2-z; d=math.hypot(dx,dz);ct=math.ceil(d/.4)
  for i in range(ct+1):
   for w1 in [-2.1,0,2.1]:
    xx=x+dx*i/ct+w1*dz/d;zz=z+dz*i/ct-w1*dx/d
    yy=y+(y2-y)*i/ct
    draws=cuts(xx,zz)
    count+=1
    if not any(abs(top-yy)<.36 for bot,top,n in draws):bad["no floor"].append((xx,yy,zz))
    for bot,top,n in draws:
     if bot<yy+5.95 and top>yy+.48:bad[n].append((xx,yy,zz))
 nt+=count
 print(name1,count,[(k,len(v),[round(a,2) for a in v[0]],[round(a,2) for a in v[-1]])for k,v in bad.items()])

 if bad:raise ValueError(("blocked route",name1))
print(nt,'sample columns passed')
