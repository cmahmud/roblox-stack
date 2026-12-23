"""Independent local static checks on Build08 XML (no Terrain or player physics)."""
import numpy as np, json, xml.etree.ElementTree as ET, sys
from pathlib import Path
D=Path(__file__).resolve().parent
if D.name=="Authoring": D=D.parent
world=next(D.glob('*Deepwild*.rbxlx'))
root=ET.parse(world)
n=lambda i:i.findtext('./Properties/string[@name="Name"]')
data=[]
def gather(i,path):
    here=path+[n(i)]
    if i.get('class') in ('Part','TrussPart','WedgePart','Seat','SpawnLocation','MeshPart','UnionOperation'):
        p={j.get('name'):j for j in i.find('Properties')}
        if p['CanCollide'].text=='true' or ('Vehicle' in here and n(i) in ('Sash','SashWindow')):
            f=np.array([float(x.text) for x in p['CFrame']])
            o,rot,h=f[:3],f[3:].reshape(3,3),np.array([float(d.text)/2 for d in p['size']])
            data.append((here,o,rot,h))
    for child in i.findall('Item'):gather(child,here)
gather(root.find('Item[@class="Workspace"]'),[])
static=[e for e in data if 'Vehicle' not in e[0]]
# exact continuous translational SAT swept carrier prisms against authored bounding boxes
def sweep(a,b,d):
 pa,oa,ra,ha=a; pb,ob,rb,hb=b
 lo=0;hi=1
 for v in [*ra.T,*rb.T,*np.cross(ra.T[:,None,:],rb.T).reshape(9,3)]:
    if np.linalg.norm(v)<1e-6:continue
    W=np.abs(v@ra)@ha+np.abs(v@rb)@hb - 1e-5
    m=v@(ob-oa); speed=v@d
    if abs(speed)<1e-7:
      if abs(m)>W:return
    else:
      t,u=sorted(((m-W)/speed,(m+W)/speed));lo=max(lo,t);hi=min(hi,u)
      if lo>hi:return
 return round(float(lo),3),round(float(hi),3)
travel={'Mine':[60,0,0],'Cable':[42,120,-101],'Boat':[0,0,81],'Lift':[0,52.6,0]}
for route,delta in travel.items():
 d=np.array(delta)
 cars=[a for a in data if route in a[0] and 'Vehicle' in a[0]]
 hits=[]
 for a in cars:
    ext=abs(a[2])@a[3]+abs(d)/2; mid=a[1]+d/2
    for b in static:
        if np.any(abs(b[1]-mid)>ext+abs(b[2])@b[3]):continue
        hit=sweep(a,b,d)
        if hit:hits.append((a[0][-1],'.'.join(b[0][-3:]),hit))
 print(route,len(cars),'carrier solids incl doors;',len(hits),'swept clashes',hits[:8])
paths={
"mine_lift":[(228,10.4,-8.35),(234,10.4,-8.35),(241.6,10.4,-9.35),(241.6,10.4,-18),(245,10.4,-21.35)],
"lift_cable":[(245,63,-21.35),(257,63,-21.35),(257,63,-32),(257,63,-41.5),(244,63,-48)],
"cable_den":[(285.9,183,-149.3),(290,183,-149.3),(290,183,-162.8),(286,183,-162.8),(286,183,-167.5)],
"north_dock":[(64.35,1.18,103),(64.35,-2.35,112.76),(64.35,-2.35,120)],
"south_dock":[(64.35,-2.35,201),(64.35,-2.35,208.23),(64.35,17.25,241.5),(64.35,15.93,251.68)],
"temple_stairs":[(99,16.35,296.02),(99,19.4,306.01),(99,19.4,307.56),(99,20,309.5)],
"temple_solve":[(99,20,309.5),(108,20,317),(90,20,317),(108,20,317),(99,20,323.3),(99,20,340.7)],
"temple_approach":[(99,18.76,281.4),(99,18.69,286.3),(99,16,295.8)]}
w=[(92,20,335),(106,20,335),(106,20,346),(92,20,346)]
for j,u in enumerate(w):
 paths['start'+str(j)]=[(99,20,340.7),u,(99,20,333.6),(99,20,318)]
 for k in range(j):paths['wisp'+str(j)+str(k)]=[u,w[k]]
for name,path in paths.items():
 region=np.array(path)
 nearby=[e for e in static if not ('Rainbell' in e[0] and 'Gate' in e[0]) and np.all(e[1]+abs(e[2])@e[3]>region.min(axis=0)-[4,6,4]) and np.all(e[1]-abs(e[2])@e[3]<region.max(axis=0)+[4,8,4])]
 if not nearby: print(name,'no solids nearby: Terrain verification required');continue
 names,O,R,H=map(list,zip(*nearby));O,R,H=map(np.array,(O,R,H))
 issues={}; count=0
 for a,b in zip(path,path[1:]):
    a,b=np.array(a),np.array(b); d=b-a; side=np.cross(d,[0,1,0]);side=side/np.linalg.norm(side)
    for width in (-1,0,1):
        pts=np.linspace(a,b,int(np.linalg.norm(d)*8)+2)+side*width; count+=len(pts)
        def at(y):
            l=np.einsum('kij,ijl->kil',pts[:,None,:]+[0,y,0]-O,R)
            return np.less_equal(abs(l),H+1.e-3).all(axis=-1)
        lacks=np.flatnonzero(~(at(-.05)|at(-.24)|at(-.45)|at(-.7)).any(axis=1))
        if len(lacks) and name!='temple_approach':
            issues.setdefault('floor'+str(width),[]).extend([tuple(np.round(q,2)) for q in pts[lacks]])
        for h in (.86,1.32,2.5,3.45,4.6,5.45):
            for k,j in np.argwhere(at(h)):issues.setdefault('body.'+'.'.join(names[j][-3:]),[]).append(tuple(np.round(pts[k],2)))
 print(name,count,'samples' if name!='temple_approach' else 'body only; Terrain not evaluated', {k:(len(v),v[0],v[-1]) for k,v in issues.items()})

# Test actual boarding profiles in A/B stationary transforms, gate and sash retracted.
for route,delta in travel.items():
    d=np.array(delta)
    cars=[a for a in data if route in a[0] and 'Vehicle' in a[0] and a[0][-1] not in ('Sash','SashWindow')]
    deck=next(a for a in cars if a[0][-1]=='Deck')
    for off,label in ((np.zeros(3),'A'),(d,'B')):
        landing=next(i for i in static if i[0][-3:]==[route,label,'Landing'])
        foot=deck[1]+off+deck[2][:,1]*deck[3][1]
        edge=landing[1]+landing[2][:,1]*landing[3][1]-landing[2][:,2]*landing[3][2]
        gap=(edge-foot)@deck[2][:,2]-deck[3][2]; step=(edge-foot)[1]
        bodies=[a for a in static if a[0][-3:]!=[route,label,'Rail gate'] and np.linalg.norm(a[1]-foot)<=np.linalg.norm(a[3])+20]+[(p,o+off,r,h) for p,o,r,h in cars]
        pts=np.stack(np.meshgrid([-1.15,0,1.15],[.7,1.3,2.5,3.6,4.4,5.7],np.linspace(0,9.65,80)),-1).reshape(-1,3)@deck[2].T+foot
        blocks=[p[-1] for p,o,r,h in bodies if np.less_equal(abs((pts-o)@r),h).all(axis=1).any()]
        print('board',route,label,'gap=%.3f step=%.3f' % (gap,step), 'blocked by',blocks)
        assert not blocks and -.001<=gap<.16 and abs(step)<.035
