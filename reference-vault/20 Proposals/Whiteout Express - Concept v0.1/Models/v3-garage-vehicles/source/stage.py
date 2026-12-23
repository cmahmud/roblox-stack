import json,struct
from pathlib import Path
for car,x,y,name in [('SnowCrawler',-5.85,-3.18,'Crew'),('Snowmobile_Red',-10.9,5.64,'Red'),('Snowmobile_Mustard',.85,5.64,'Gold')]:
 b=Path('exports/'+car+'.glb').read_bytes();n=struct.unpack_from('<I',b,12)[0];g=json.loads(b[20:20+n])
 for o in g['nodes']:
  o['name']=name+'_'+o['name'];p=o['translation'];p[0]+=x;p[1]+=3.6;p[2]-=y
 j=json.dumps(g).encode();j+=b' '*(-len(j)%4)
 Path('source/'+name+'.glb').write_bytes(struct.pack('<4sIII4s',b'glTF',2,len(b)+len(j)-n,len(j),b'JSON')+j+b[20+n:])
