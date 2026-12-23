import build as b
from build import *
for name,x in cars.items():
 rawdata=Path('exports/'+name+'.glb').read_bytes();n=struct.unpack_from('<I',rawdata,12)[0];g=json.loads(rawdata[20:20+n])
 for o in g['nodes']:o['translation'][0]+=x;o['name']=name+'_'+o['name']
 js=json.dumps(g).encode();js+=b' '*(-len(js)%4);tail=rawdata[20+n:]
 Path('source/'+name+'Stage.glb').write_bytes(struct.pack('<4sIII4s',b'glTF',2,20+len(js)+len(tail),len(js),b'JSON')+js+tail)
b.D={};b.P={};b.colors={};b.car='StorageCar'
obj('Snowfield');box(200,0,-2.38,950,950,.76,7)
obj('Rail')
for s in S:
 for y,z,w,h,c in [(4.1,-.21,.9,.42,5),(4.1,-.7,.33,.56,6),(4.1,-1,.83,.15,5)]:box(192,s*y,z,336,w,h,c)
for x in range(28,360,3):
 if 70<x<79:continue
 box(x,0,-1.51,1.18,13.2,.96,9,.1)
obj('Traveller')
x=237.65;y=-12.6
for s in S:
 box(x+s*.47,y,-1.04,.8,1,1.86,12,.1);box(x+s*.47,y-.18,-1.68,.89,1.43,.63,6,.09)
 box(x+s*1.29,y,.94,.65,1.07,1.83,10,.14);box(x+s*1.29,y,-.04,.59,.91,.48,6,.14)
box(x,y,.95,1.97,1.25,2.1,10,.21);box(x,y,1.92,1.94,1.46,.32,4,.1)
box(x,y,2.5,1.35,1.26,1.11,2,.19);box(x,y,3,1.55,1.48,.6,12,.22)
for s in S:box(x+s*.28,y-.631,2.54,.1,.06,.18,6)
save('source/Scenery')
