import numpy as np,json,struct,io,hashlib
from PIL import Image
from pathlib import Path
def check(p):
 b=Path(p+'.glb').read_bytes();n=struct.unpack_from('<I',b,12)[0];g=json.loads(b[20:20+n]);assert 'draco' not in str(g.get('extensionsUsed',[])).lower()
 def data(i):
  v=g['bufferViews'][i];j=28+n+v.get('byteOffset',0);return b[j:j+v['byteLength']]
 ims=sorted(hashlib.sha256(Image.open(io.BytesIO(data(im['bufferView']))).convert('RGB').tobytes()).hexdigest() for im in g['images'])
 ranges=[];tris=[];colors=0
 for o in g['nodes']:
  if 'mesh' not in o:continue
  assert not ('rotation' in o or 'scale' in o)
  t=0
  for pr in g['meshes'][o['mesh']]['primitives']:
   a=g['accessors'][pr['attributes']['POSITION']];ranges.extend(np.array([a['min'],a['max']])+o.get('translation',[0,0,0]));t+=g['accessors'][pr['indices']]['count']//3;colors+=int('COLOR_0' in pr['attributes'])
  tris.append(t)
 assert max(tris)<20000
 dims=np.ptp(ranges,axis=0)[[0,2,1]]
 print(p,len(tris),sum(tris),max(tris),dims,colors,len(ims))
 return sorted(tris),ims,dims
for path in sorted(Path('exports').rglob('*.glb')):
 a,b,c=check(str(path.with_suffix('')));d,e,f=check('source/round/'+path.stem)
 assert a==d and b==e and np.allclose(c,f),path
 if path.stem!='BunkCar':assert 200<=sum(a)<=1000
 else:assert sum(a)<=45000
for p in Path('renders').glob('*.png'):assert Image.open(p).size==(1600,900)
