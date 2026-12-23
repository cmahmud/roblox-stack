import build as b, numpy as np, json, struct
from pathlib import Path
def summary(path):
 data=Path(path).read_bytes();g=json.loads(data[20:20+struct.unpack_from('<I',data,12)[0]])
 out={}
 for o in g['nodes']:
  t=0;a=[]
  for pr in g['meshes'][o['mesh']]['primitives']:
   t+=g['accessors'][pr['indices']]['count']//3
   p=g['accessors'][pr['attributes']['POSITION']];a.extend(np.array([p['min'],p['max']])+o.get('translation',[0]*3))
  out[o['name']]=(t,np.array([np.min(a,0),np.max(a,0)])[:,[0,2,1]]*[1,-1,1])
 return out
for car,x in b.cars.items():
 b.car=car
 for n,p,m,v,w,u,c,f in b.read('exports/'+car+'.glb'):
  a,d,e=v[f].transpose(1,0,2);N=np.cross(d-a,e-a);length=np.linalg.norm(N,axis=1)
  bad=(N*w[f].mean(1)).sum(1)<=0
  if bad.any() or (abs(np.linalg.norm(w,axis=1)-1)>.001).any():print(car,n,bad.sum(),length.min(),np.linalg.norm(w,axis=1).min())
def fmt(v):return ' × '.join(f'{i:.3f}' for i in v)
notes=[];last=None
for car,x in b.cars.items():
 b.car=car
 path='exports/'+car+'.glb';s=summary(path);r=summary('source/'+car+'Round.glb')
 assert s.keys()==r.keys()
 for k,(t,a) in s.items():
  assert t==r[k][0] and t<=20000 and np.allclose(a,r[k][1],atol=.0001),(car,k)
 assert {'NearWall','FarWall','Roof','FrontEnd','RearEnd'}<=s.keys()
 assert abs(s['Floor'][1][1,2]-5.5)<.00001
 assert max(s['NearWall'][1][:,1])<-7 and min(s['FarWall'][1][:,1])>7
 v3=sum(t for t,a in summary('source/'+car+'.glb').values());total=sum(t for t,a in s.values());assert total<=1.1*v3
 allv=np.vstack([a for t,a in s.values()]);assert allv[:,2].max()<30
 if last is not None:
  assert abs(last-(x+s['Chassis'][1][1,0]))<.00001
  assert abs(last-(x+s['SillAndAir'][1][1,0]))<.00001
 last=x+s['Chassis'][1][0,0]
 if car!='GarageCar':assert abs(last-(x+s['SillAndAir'][1][0,0]))<.00001
 steps=[]
 for n,p,m,v,w,u,c,f in b.read(path):
  a,d,e=v[f].transpose(1,0,2);assert ((np.cross(d-a,e-a)*w[f].mean(1)).sum(1)>0).all()
  assert np.allclose(np.linalg.norm(w,axis=1),1,atol=.001)
  if n.startswith(('Bogie','Drive_','LeadingTruck')):
   for sign in ([-1,1] if not n.startswith('Drive') else [np.sign(p[1])]):
    y=v[:,1]*sign
    assert abs(v[(y>=3.65)&(y<=4.9),2].min())<.0001,n
    assert not ((v[:,2]<-.0001)&(y>=3.65)).any()
  if n.startswith('GrabStep'):
   assert abs(p[2]-2.2)<.0001 and np.isclose(v[:,2],2.2).any()
   steps.append(str(tuple(p.tolist())))
  if n=='Garage_Ramp':
   assert np.allclose(p,[-20,0,5.5])
   assert np.isclose(v[:,0],-38).any() and np.isclose(v[:,2],-2).any()
   assert not ((v[f][:,:,2].min(1)<=0)&(np.abs(v[f][:,:,1]).min(1)<4.55)&(np.abs(v[f][:,:,1]).max(1)>3.65)).any()
   assert np.degrees(np.arctan(7.5/18))<25
 info=f'{car} at X {x} | {len(s)} meshes | {total:,} triangles vs {v3:,} (+{100*(total/v3-1):.2f}%) | {fmt(np.ptp(allv,axis=0))} | top {allv[:,2].max():.3f}'
 print(info);notes.extend(['## '+info,'','Step centres at tread height '+', '.join(steps)+'.','','| Object | XYZ size | Triangles |','|---|---|---:|'])
 for k,(t,a) in s.items():notes.append(f'| {k} | {fmt(abs(a[1]-a[0]))} | {t:,} |')
 notes.append('')
Path('Notes.md').write_text(Path('source/intro.md').read_text()+'\n'+'\n'.join(notes))
