import json,numpy as np
from pathlib import Path
def read(path):
 raw=Path(path).read_bytes();end=20+int.from_bytes(raw[12:16],'little');g=json.loads(raw[20:end])
 def arr(i):
  a=g['accessors'][i];b=g['bufferViews'][a['bufferView']];n={'VEC3':3,'SCALAR':1}[a['type']]
  return np.frombuffer(raw,dtype={5126:'<f4',5125:'<u4',5123:'<u2',5121:'u1'}[a['componentType']],offset=end+8+b.get('byteOffset',0)+a.get('byteOffset',0),count=a['count']*n).reshape(-1,n)
 for node in g['nodes']:
  if 'mesh' not in node or node['name'].startswith('Stage'):continue
  for p in g['meshes'][node['mesh']]['primitives']:
   v=arr(p['attributes']['POSITION'])+node.get('translation',[0,0,0])
   yield node['name'],v[:,[0,2,1]]*[1,-1,1],arr(p['indices']).reshape(-1,3),arr(p['attributes']['NORMAL'])[:,[0,2,1]]*[1,-1,1]
if __name__=='__main__':
 for n,v,*_ in read('../v5-garage/exports/GarageCar.glb'):print(n,v.min(0).round(2),v.max(0).round(2))
