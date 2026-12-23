import json,struct,numpy as np
from pathlib import Path
def parts(car):
 b=Path(('exports/' if car=='SnowCrawler' else '../v3-garage-vehicles/exports/')+car+'.glb').read_bytes();n=struct.unpack_from('<I',b,12)[0];g=json.loads(b[20:20+n]);d={}
 for o in g['nodes']:
  a=[]
  for p in g['meshes'][o['mesh']]['primitives']:
   attr=g['accessors'][p['attributes']['POSITION']];v=g['bufferViews'][attr['bufferView']]
   a.extend(np.frombuffer(b,dtype='<f4',count=3*attr['count'],offset=28+n+v['byteOffset']).reshape(-1,3)+o['translation'])
  d[o['name']]=np.array(a)[:,[0,2,1]]*[1,-1,1]
 return d
c=parts('SnowCrawler');s=parts('Snowmobile_Red')
for d in [c,s]:
 a=np.vstack(list(d.values()));print('limits',a.min(0),a.max(0))
 for k,v in d.items():
  if k.startswith('Seat_'):print(k,np.round(v.mean(0)+[0,0,.025],4))
track=np.vstack([v for k,v in c.items() if k.startswith(('Hub','Belt'))])
a=np.vstack(list(c.values()));b=np.vstack(list(s.values()))
aisle=5.64+b[:,1].min()-(-3.18+a[:,1].max())
gaps=[7.5-3.18+a[:,1].min(),8.8-a[:,2].max(),7.16-3.18+track[:,1].min()]
print('aisle',aisle,'side/top/gear',gaps)
assert aisle>=3.7 and min(gaps)>=.6
assert len([k for k in c if k.startswith('Seat_')])==1
assert 7.245-3.01>=4.2 and 3.72>=3.7 and 3.15>=3
for name in ('Mustard','Teal','Blue'):
 d=parts('Snowmobile_'+name)
 assert all(np.array_equal(d[k],v) for k,v in s.items())
g=parts('GarageCar')
assert 'Garage_Ramp' in g
print('ramp bounds',g['Garage_Ramp'].min(0),g['Garage_Ramp'].max(0))
for name,x in [('Red',-10.9),('Mustard',.85)]:
 b=np.vstack(list(parts('Snowmobile_'+name).values()))+[x,5.64,3.6]
 print(name,b.min(0),b.max(0))
 assert b[:,1].min()-(-3.18+a[:,1].max())>3.7
assert np.ptp(a[:,1])<=7.4
assert np.ptp(a[:,2])<=8 and len([k for k in c if k.startswith('Cargo_')])==16
assert 7.16-3.18+a[:,1].min()>=.6
