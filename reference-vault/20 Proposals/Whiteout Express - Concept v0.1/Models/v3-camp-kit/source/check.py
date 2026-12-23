import numpy as np,struct,json,io
from PIL import Image
from pathlib import Path
def read(path):
 b=path.read_bytes();l=struct.unpack_from('<I',b,12)[0];g=json.loads(b[20:20+l]);data=b[28+l:]
 assert 'KHR_draco_mesh_compression' not in str(g)
 def view(i):
  v=g['bufferViews'][i];a=v.get('byteOffset',0);return data[a:a+v['byteLength']]
 def arr(i):
  a=g['accessors'][i];return np.frombuffer(view(a['bufferView']),{5126:'<f4',5125:'<u4',5123:'<u2',5121:'u1'}[a['componentType']],offset=a.get('byteOffset',0)).reshape(a['count'],-1)
 pics=[]
 for im in g['images']:
  pic=Image.open(io.BytesIO(view(im['bufferView'])));assert pic.size==(1024,1024);pics.append(pic.convert('RGB').tobytes())
 meshes={};tri=0
 for n in g['nodes']:
  if 'mesh' not in n:continue
  assert not any(k in n for k in ['rotation','scale','matrix'])
  pts=[]
  for p in g['meshes'][n['mesh']]['primitives']:
   a=p['attributes'];assert 'COLOR_0' in a and 'TEXCOORD_0' in a
   v=arr(a['POSITION'])+n.get('translation',[0,0,0]);idx=arr(p['indices']).flatten()
   tri+=len(idx)//3;pts.extend(v[idx][:,[0,2,1]]*[1,-1,1])
  meshes[n['name']]=np.array(pts)
 return meshes,tri,sorted(pics)
rows=[]
for path in sorted(Path('exports').glob('*.glb')):
 n=path.stem
 a,t,p=read(path);b,u,q=read(Path('source/'+n+'Round.glb'))
 assert p==q and p and t==u and a.keys()==b.keys(),(n,t,u,a.keys(),b.keys(),len(p),len(q))
 for k in a:
  assert len(a[k])==len(b[k])
  for fn in [np.min,np.max]:assert np.allclose(fn(a[k],0),fn(b[k],0),atol=.0001)
 v=np.concatenate(list(a.values()));lo=v.min(0);hi=v.max(0)
 if n=='PlatformSection':assert np.allclose([lo[0]+20,hi[0],v[v[:,1]<0,2].max()],[10,10,3.6])
 if 'Door_'+n in a:
  f={'Cabin_Large':-9,'Cabin_Small':-6,'FishingHut':-3.35}[n]
  for k,verts in b.items():
   if k.startswith('Door_'):continue
   tr=verts.reshape(-1,3,3)
   assert not np.any(((tr.max(1)>[-1.85,f-2,1.1])&(tr.min(1)<[1.85,1.9,6.1])).all(1)),(n,k)
 cap={'Cabin_Large':14000,'Cabin_Small':10000,'StationShelter':5000,'TraderStall':5000,'FishingHut':5000,'PlatformSection':1500}.get(n,1200)
 assert 200<=t<=cap
 rows.append('| '+n+' | '+' × '.join('%.2f'%x for x in hi-lo)+' | %.2f to %.2f | %d | %d |'%(lo[2],hi[2],t,len(a)))
assert len(rows)==18
print('\n'.join(rows))
