import build as b
from build import *
def vehicle(model,name,xyz,side=False,slope=False):
 raw=Path('source/'+model+'.glb').read_bytes();n=struct.unpack_from('<I',raw,12)[0];g=json.loads(raw[20:20+n])
 a=-pi/2 if side else 0;t=-theta if slope else 0
 for o in g['nodes']:
  x,z,y=o['translation'];y=-y
  x,z=x*cos(t)+z*sin(t),-x*sin(t)+z*cos(t)
  x,y=x*cos(a)-y*sin(a),x*sin(a)+y*cos(a)
  o['translation']=[x+xyz[0],z+xyz[2],-y-xyz[1]]
  o['rotation']=[-sin(a/2)*sin(t/2),sin(a/2)*cos(t/2),-cos(a/2)*sin(t/2),cos(a/2)*cos(t/2)]
  o['name']=name+'_'+o['name']
 js=json.dumps(g).encode();js+=b' '*(-len(js)%4);tail=raw[20+n:]
 Path('source/'+name+'.glb').write_bytes(struct.pack('<4sIII4s',b'glTF',2,20+len(js)+len(tail),len(js),b'JSON')+js+tail)
vehicle('SnowCrawler','Park',[-7.2,-3.2,5.504])
vehicle('Snowmobile_Red','Red',[8.15,2.25,5.5],True)
vehicle('Snowmobile_Mustard','Gold',[11.9,2.25,5.5],True)
vehicle('Snowmobile_Red','Ride',[8.15,11+9*cos(theta),1.89],True,True)
vehicle('SnowCrawler','Drive',[-20-7.7*cos(theta),0,5.5-7.7*sin(theta)+.14],False,True)
obj('Snow');box(0,0,-2.5,500,500,1,7)
obj('Rail')
for s in S:
 for y,z,w,h,c in [(4.1,-.21,.9,.42,5),(4.1,-.7,.33,.56,6),(4.1,-1,.83,.15,5)]:box(0,s*y,z,240,w,h,c)
for x in range(-90,90,3):
 if -51<x<-27:continue
 box(x,0,-1.51,1.18,13.2,.96,9,.1)
save('source/Set')
