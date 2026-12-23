import numpy as np,json,struct
from pathlib import Path
b=Path('exports/BunkCar.glb').read_bytes();n=struct.unpack_from('<I',b,12)[0];g=json.loads(b[20:20+n])
def arr(i,dtype):
 a=g['accessors'][i];v=g['bufferViews'][a['bufferView']]
 return np.frombuffer(b,dtype,offset=28+n+v.get('byteOffset',0),count=a['count']*(3 if dtype=='<f4' else 1))
for node in g['nodes']:
 for p in g['meshes'][node['mesh']]['primitives']:
  v=(arr(p['attributes']['POSITION'],'<f4').reshape(-1,3)+node['translation'])[:,[0,2,1]]*[1,-1,1]
  if node['name']=='Lining':assert np.isclose(abs(v[:,1]).min(),9)
  tri=v[arr(p['indices'],'<u4').reshape(-1,3)]
  zones=[(-22.4,22.4,-8.48,-4.48)]
  for sign in [-1,1]:
   for x1,x2,y1,y2 in [(18.38,22.38,-8.48,2),(18.38,22.98,-2,2),(2,8,-3.6,4.4),(11,17,-3.6,4.4)]:
    zones.append((min(sign*x1,sign*x2),max(sign*x1,sign*x2),y1,y2))
  if not node['name'].startswith(('Door','Glass_Door')):
   for l,r,d,u in zones:
    assert not np.any(((tri.max(1)>[l,d,3.601])&(tri.min(1)<[r,u,8.601])).all(1)),(node['name'],l,r,d,u)
  if node['name']=='Curtain_2_Open':
   x=v[:,0];print('straight opening',x[x>-5].min()-x[x<-5].max());assert x[x>-5].min()-x[x<-5].max()>=9
print('4-wide routes and 6x8 decorating zones pass')
