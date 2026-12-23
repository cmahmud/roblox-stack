from pathlib import Path
import textwrap
src=Path('source/base.py').read_text().splitlines()
def lines(a,b):return textwrap.dedent('\n'.join(src[a-1:b]))
exec(lines(1,121).replace("palette[14]","if car!='GarageCar':palette[:2]=['28626a','163c45']\npalette[14]").replace('if stage==4:', 'if stage==4:'))
def run(a,b):exec(lines(a,b),globals())
def shift(names,d):
 for n in names:P[n]=P[n]+d
def seat(i,x,y,z):
 obj('Seat_'+str(i),(x,y,z));box(x,y,z-.025,.04,.04,.04,6)
if car=='GarageCar':
 exec(lines(122,424)+'\n pass')
 run(425,441);run(498,500)
 before=set(D);run(503,511)
 shift(set(D)-before,[6.35,0,0])
 run(512,515);shift([n for n in D if n.startswith('Fuel')],[-2,-13,0])
 run(519,522);shift([n for n in D if n.startswith('Skis')],[7,0,0])
 run(523,527);shift([n for n in D if n.startswith('Winch')],[1.62,.6,0])
 obj('Aisle',(0,0,3.6),1)
 for y in [.81,4.55]:
  for j in range(12):box(-16+j*2,y,3.606,1.05,.08,.012,3)
else:
 run(158,162);run(254,265);run(300,304)
 if car=='CargoSled':
  y=0;s=1;run(490,495)
  for t in S:beam((-5.2,t,4.2),(-6.45,0,4.45),.09,6)
  shift(D,[2.82,0,-3.6])
 elif car.startswith('Snowmobile'):
  y=0;s=1;c={'Red':10,'Mustard':5,'Blue':12,'Teal':0}[car.split('_')[1]]
  def body():obj('Fairing',(-10.7,0,3.6),1)
  obj('Track',(-9.7,0,4.37),1);run(445,445);run(459,459)
  for t in S:
   for x in np.arange(-12,-7,.96):
    obj('Wheel_%s_%d'%(t,round(x)),(x,t,4.16),1);run(448,448)
   Y=t*1.36;obj('Ski_'+str(t),(-13,Y,3.84),1);run(450,452)
   body();run(453,458);run(473,474)
   obj('Handlebars',(-12.09,0,6.18),1);run(475,476)
  body();run(460,460);run(463,471);run(478,489)
  def coord(p):
   x,y,z=p;return A([(-1.9+(x+11.56)*.74 if x<-11.56 else -1.9+(x+11.56)*1.25),y*.78,z-3.6])
  for n,bs in D.items():
   for v,w,u,f in bs.values():
    v[:]=[coord(a+P[n])-coord(P[n]) for a in v]
    if n.startswith("Wheel_"):
     for point in v:point[0]=point[0]/(1.25 if P[n][0]>-11.56 else .74)
   P[n]=coord(P[n])
  obj('Saddle',(1.2,0,1.8),1)
  box(1.2,0,1.7,6.45,1.9,.32,c,.1)
  for i,x in enumerate([-.38,2.62]):
   cushion(x,0,1.82+i*.14,3,1.94,.65,6)
   seat(i+1,x,0,2.47+i*.14);obj('Saddle',(1.2,0,1.8),1)
  for t in S:
   for x in [1.74,3.79]:Z(x,t*1.18,1.76,.91,.083,4)
   X(1.74,t*1.18,2.67,2.05,.09,6)
   X(3.86,t*1.12,1.48,1.73,.09,6)
   box(5.51,t*.84,1.5,.14,.44,.23,10,.045)
  box(4.86,0,1.62,1.46,2.46,.19,6,.07)
  for t in S:
   box(4.86,t*1.05,2.17,1.28,.13,1,c)
   box(4.86+t*.59,0,2.17,.12,2.02,1,c)
   box(5.53,t*.65,2.62,.09,.21,.33,4)
  obj('CargoBoxLid',(4.2,0,2.7),1);box(4.86,0,2.78,1.38,2.34,.24,6,.09)
  for i in range(5):box(4.86,(i-2)*.38,2.91,1,.12,.06,12)
 else:exec(Path('source/crawler.py').read_text())
if car.startswith('Snowmobile'):
 for n,bs in D.items():
  P[n]=P[n]*[1,.90,1]
  for v,w,u,f in bs.values():
   for point in v:point[1]*=.90
Path('source/'+car+'.json').write_text(json.dumps({n:[*map(float,P[n]),sum(len(a[3])//3 for a in bs.values())] for n,bs in D.items()},indent=1))
run(529,len(src))
