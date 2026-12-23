from pathlib import Path
import struct,json
with open('source/objects.md','w') as f:
 for car,dx in [('Engine',0)]:
  b=Path('exports/'+car+'.glb').read_bytes();n=struct.unpack_from('<I',b,12)[0];g=json.loads(b[20:20+n])
  print('\n## '+car+'\n\nObject | Local pivot XYZ | Triangles\n---|---|---:',file=f)
  for node in g['nodes']:
   x,z,y=node['translation']
   t=sum(g['accessors'][pr['indices']]['count']//3 for pr in g['meshes'][node['mesh']]['primitives'])
   print(node['name'],'|',', '.join('%g'%k for k in (x,-y,z)),'|',t,file=f)
