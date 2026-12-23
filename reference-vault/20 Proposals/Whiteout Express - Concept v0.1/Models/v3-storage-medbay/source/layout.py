import struct,json
from pathlib import Path
for car,x,y in [('StorageCar',-20.2,0),('MedbayCar',20.2,0),('Pine_A',-31,24),('Pine_B',-8,28),('Pine_C',20,27)]:
 b=Path('exports/'+car+'.glb').read_bytes()
 n=struct.unpack_from('<I',b,12)[0]
 g=json.loads(b[20:20+n])
 for node in g['nodes']:
  node['translation'][0]+=x;node['translation'][2]-=y
  node['name']=car+' '+node['name']
 js=json.dumps(g).encode();js+=b' '*(-len(js)%4)
 Path('source/'+car+'Layout.glb').write_bytes(struct.pack('<4sIII4s',b'glTF',2,len(b)+len(js)-n,len(js),b'JSON')+js+b[20+n:])
