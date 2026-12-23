import json,struct
from pathlib import Path
for p in sorted(Path('exports').glob('*.glb')):
 b=p.read_bytes()
 g=json.loads(b[20:20+struct.unpack_from('<I',b,12)[0]])
 print('\n###',p.stem,'\n\n| Object | Pivot XYZ | Triangles |\n|---|---|---:|')
 for node in g['nodes']:
  x,z,y=node['translation']
  print('|',node['name'],'|',', '.join(f'{v:g}' for v in (x,-y,z)),'|',sum(g['accessors'][r['indices']]['count']//3 for r in g['meshes'][node['mesh']]['primitives']),'|')
