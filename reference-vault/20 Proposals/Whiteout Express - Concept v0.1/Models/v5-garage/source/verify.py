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
a=summary('exports/GarageCar.glb');r=summary('source/Round.glb')
assert a.keys()==r.keys()
for n,(t,v) in a.items():
 assert t==r[n][0] and np.allclose(v,r[n][1],atol=.0001) and t<20000,n
assert sum(t for t,v in a.values())<=33000
print(len(a),'meshes match Blender roundtrip bounds and counts')
