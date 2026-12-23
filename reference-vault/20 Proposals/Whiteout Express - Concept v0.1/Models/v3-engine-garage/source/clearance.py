import sys;car=sys.argv[1];w=2.999 if car=='Engine' else 2.45
import numpy as np,json,struct
from pathlib import Path
b=Path('exports/'+car+'.glb').read_bytes();n=struct.unpack_from('<I',b,12)[0];g=json.loads(b[20:20+n])
def arr(i,dtype):
 a=g['accessors'][i];v=g['bufferViews'][a['bufferView']]
 return np.frombuffer(b,dtype,offset=28+n+v.get('byteOffset',0),count=a['count']*(3 if dtype=='<f4' else 1))
for node in g['nodes']:
 for p in g['meshes'][node['mesh']]['primitives']:
  v=(arr(p['attributes']['POSITION'],'<f4').reshape(-1,3)+node['translation'])[:,[0,2,1]]*[1,-1,1]
  if node['name']=='Lining':assert np.isclose(abs(v[:,1]).min(),9)
  tri=v[arr(p['indices'],'<u4').reshape(-1,3)]
  assert not np.any(((tri.max(1)>[-17,-w,3.601])&(tri.min(1)<[17,w,11.7])).all(1)),node['name']
print('18-stud wall span, checked corridor clear between end trims')
