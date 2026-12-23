from pathlib import Path
import json,struct,numpy as np
out=Path(__file__).resolve().parent
def folder(s):return out.parents[1]/'Models'/('v3-'+s)/'exports'
s=folder('storage-medbay');g=folder('garage-vehicles');b=folder('bunk-rooms')
def read(f):
 a=f.read_bytes();n=struct.unpack_from('<I',a,12)[0];return json.loads(a[20:20+n]),a[28+n:]
def stats(d,ids):
 v=[];t=0
 for i in ids:
  n=d['nodes'][i]
  for p in d['meshes'][n['mesh']]['primitives']:
   a=d['accessors'][p['attributes']['POSITION']]
   v.extend(np.array([a['min'],a['max']])+n.get('translation',[0]*3))
   t+=d['accessors'][p['indices']]['count']//3
 return len(ids),t,np.ptp(v,axis=0).round(5).tolist()
def chunk(v,k):return struct.pack('<I',len(v))+k+v
def merge(name,files,count):
 assert len(files)==count
 m={k:[] for k in 'nodes meshes materials images textures bufferViews accessors'.split()}
 data=bytearray();seen={};roots=[];checks=[];x=0
 for f in files:
  d,a=read(f);ids=d['scenes'][0]['nodes'];st=stats(d,ids);print(f.stem,*st)
  if not name:continue
  assert not d.get('extensionsUsed') and not d.get('samplers')
  o={k:len(v) for k,v in m.items()};images={};views={}
  for i,h in enumerate(d['images']):
   v=d['bufferViews'][h['bufferView']];j=v.get('byteOffset',0);raw=a[j:j+v['byteLength']]
   if raw not in seen:
    seen[raw]=len(m['images']);m['images'].append(h.copy())
   images[i]=seen[raw]
  for i,v in enumerate(d['bufferViews']):
   j=v.get('byteOffset',0);raw=a[j:j+v['byteLength']]
   if raw in seen and seen[raw]<o['images']:continue
   views[i]=len(m['bufferViews']);m['bufferViews'].append(dict(v,byteOffset=len(data)));data.extend(raw);data.extend(bytes(-len(data)%4))
  for h in m['images'][o['images']:]:h['bufferView']=views[h['bufferView']]
  for t in d['textures']:t['source']=images[t['source']]
  for r in d['materials']:
   q=r['pbrMetallicRoughness'].get('baseColorTexture')
   if q:q['index']+=o['textures']
  for u in d['accessors']:u['bufferView']=views[u['bufferView']]
  for w in d['meshes']:
   for p in w['primitives']:
    for k in p['attributes']:p['attributes'][k]+=o['accessors']
    p['indices']+=o['accessors'];p['material']+=o['materials']
  for n in d['nodes']:n['mesh']+=o['meshes']
  for k in 'nodes meshes materials textures accessors'.split():m[k].extend(d[k])
  roots.append(len(m['nodes']));checks.append(st);assert st[2][0]<45
  m['nodes'].append(dict(name=f.stem,children=[i+o['nodes'] for i in ids],translation=[x,0,0]));x+=50
 if not name:return
 m.update(asset={'version':'2.0'},scene=0,scenes=[dict(nodes=roots)],buffers=[dict(byteLength=len(data))])
 j=json.dumps(m).encode();v=chunk(j+b' '*(-len(j)%4),b'JSON')+chunk(data,b'BIN\0')
 f=out/(name+'.glb');f.write_bytes(struct.pack('<4sII',b'glTF',2,len(v)+12)+v)
 r,_=read(f);assert checks==[stats(r,r['nodes'][i]['children']) for i in roots]
merge('',[s/'StorageCar.glb',s/'MedbayCar.glb',g/'GarageCar.glb',b/'BunkCar.glb',folder('locomotive')/'Engine.glb'],5)
merge('CampKit',sorted(folder('camp-kit').glob('*.glb')),18)
merge('Furniture',sorted((b/'furniture').glob('*.glb')),15)
merge('Pines',sorted(s.glob('Pine_?.glb')),3)
merge('Vehicles',[folder('crawler-hauler')/'SnowCrawler.glb',*sorted(g.glob('Snowmobile_*.glb')),g/'CargoSled.glb'],6)
