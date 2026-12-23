from PIL import Image,ImageDraw,ImageFont
import random,math
random.seed(14)
N='#152f4b';T='#116b70';R='#b43538';G='#ffbe50';W='#fffdf5';B='#dceefa';S='#a2c5df'
def start(w,h):
 global im,d
 im=Image.new('RGB',(w*2,h*2),B);d=ImageDraw.Draw(im)
def save(name):im.resize(tuple(i//2 for i in im.size),Image.Resampling.LANCZOS).save(name+'.png')
def box(x,y,w,h,c,r=0):d.rounded_rectangle((2*x,2*y,2*(x+w),2*(y+h)),r*2,c)
def dot(x,y,r,c):d.ellipse(((x-r)*2,(y-r)*2,(x+r)*2,(y+r)*2),c)
def p(a,c):d.polygon([i*2 for i in a],c)
def l(a,c,w=4):d.line([i*2 for i in a],c,w*2,joint='curve')
def t(x,y,s,z=32,c=N,halo=0,left=False):
 f=ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial Bold.ttf',2*z)
 d.text((2*x,2*y),s,c,f,anchor='lm' if left else 'mm',stroke_width=halo*2,stroke_fill=W)
def tree(x,y,h):
 a=h*.31
 p([x-a,y,x+a*1.9,y-4,x+a,y+6],S)
 box(x-h*.04,y-h*.22,h*.08,h*.22,N)
 for i in range(3):
  b=y-h*(.1+.23*i);u=a*(1-.18*i)
  p([x-u,b,x,b-.45*h,x+u,b,x,b+.05*h],N if not i else T)
  p([x-u*.82,b-.09*h,x,b-.46*h,x+u*.82,b-.09*h,x,b-.04*h],W)
  p([x,b-.46*h,x+u*.82,b-.09*h,x,b-.04*h],S)
def peak(x,y,h):
 p([x-h,y,x,y-h,x+h,y],'#7997bd');p([x,y-h,x+h,y,x+h*.24,y,x-h*.09,y-h*.42],'#4f648d')
 p([x-h*.61,y-h*.39,x,y-h,x+h*.53,y-h*.47,x+h*.22,y-h*.63,x+h*.19,y-h*.51,x,y-h*.71,x-h*.31,y-h*.42,x-h*.28,y-h*.59],W)
def house(x,y,u=1,c=R):
 def q(a):return [v*u+(x if i%2==0 else y) for i,v in enumerate(a)]
 p(q([-60,0,8,10,94,-3,42,-15]),S)
 p(q([-53,0,5,0,5,-45,-24,-72,-53,-45]),c)
 p(q([5,0,60,-10,60,-54,5,-45]),N)
 p(q([-24,-72,31,-82,68,-53,6,-40]),'#bcd9ea')
 l(q([-60,-40,-24,-74,31,-84,68,-53]),W,8)
 l(q([-24,-74,6,-40,68,-53]),W,6)
 for a in [14,36,-43]:box(x+a*u,y-32*u,13*u,17*u,G)
 box(x-21*u,y-33*u,16*u,33*u,N)
def rail(a):
 l(a,W,32);l(a,N,20);l(a,'#a47c64',11)
 for x,y,X,Y in zip(a[::2],a[1::2],a[2::2],a[3::2]):
  h=math.hypot(X-x,Y-y);u=(X-x)/h;v=(Y-y)/h
  for i in range(0,int(h),17):l([x+i*u-12*v,y+i*v+12*u,x+i*u+12*v,y+i*v-12*u],N,5)
 l(a,G,4)
def tower(x,y):
 for a in [-1,1]:l([x+32*a,y,x+21*a,y-79,x-32*a,y],N,6)
 house(x,y-73,.65,T)
def header(title,sub):
 t(64,56,'WHITEOUT EXPRESS     /     '+sub,26,T,0,True);t(60,127,title,65,N,0,True)
start(2400,1350)
for x in range(450,2600,165):peak(x,400,random.randint(190,330))
p([0,340,590,270,980,380,1600,280,2100,390,2400,225,2400,1350,0,1350],'#eff8ff')
p([520,1130,725,675,1030,512,1330,670,1190,1180,930,1350,640,1350],'#8ad4e8')
for i in range(70):
 x=random.randint(690,1180);y=random.randint(735,1230);l([x,y,x+random.randint(12,58),y-4],'#c7f3fc',3)
for x,y in [(5,640),(150,530),(360,610),(455,440),(105,1170),(425,1260),(1450,1090),(1700,875),(2200,860),(2180,1200),(1470,450)]:
 for i in range(32):tree(x+random.randint(-165,165),y+random.randint(-85,95),random.randint(48,132))
for x,y,h in [(1900,590,350),(2190,485,445),(2380,580,300),(1870,1270,315),(2060,1370,410),(2390,1390,505)]:peak(x,y,h)
header('The climb to Summit Refuge','ROUTE STUDY')
box(45,202,755,66,N,22);t(422,234,'45,000 studs  /  4 zones  /  5 camps',34,W)
a=[125,1050,325,1050,505,900,630,900,825,900,1040,730,1190,730,1350,730,1540,565,1730,565,1880,565,2060,372,2260,372]
rail(a)
for x,y in [(345,1033),(857,875),(1392,694),(1922,520)]:
 dot(x,y,24,R);l([x-9,y-3,x+8,y-11,x+6,y+7],W,5)
for x,y,name,lab,extra in [(125,1050,'Base Camp','START',''),(630,900,'Forest Lodge','CAMP 1','Garage car + first snowmobile'),(1190,730,'Lake Station','CAMP 2','Medbay car'),(1730,565,'High Pass Outpost','CAMP 3',''),(2260,372,'Summit Refuge','FINISH','')]:
 house(x,y-28,1.16);dot(x,y,27,W);dot(x,y,21,R);dot(x,y,10,G)
 X=max(200,min(2180,x));w=478 if extra and x==630 else 386
 box(X-w/2,y+42,w,151 if extra else 107,N,22);t(X,y+70,lab,25,G);t(X,y+116,name,38,W)
 if extra:t(X,y+165,extra,29,G)
for x,y,title,items in [(290,685,'Frozen Forest',['Cabins  •  Lumber mill','Ranger tower  •  Raider camp']),(879,453,'Frozen Lake',['Fishing huts  •  Wrecked train','Boathouse  •  Island']),(1395,285,'Abandoned mining town',['Main street  •  Mine tunnels','Ore yard  •  Raider base']),(2100,800,'Mountain Pass',['Tunnels  •  Cliffs  •  Bridges','Avalanche shed  •  Weather station'])]:
 box(x-277,y-46,554,156,W,25);t(x,y,title,42,T);t(x,y+49,items[0],30);t(x,y+86,items[1],30)
tower(380,939);house(216,926);house(74,916,.74,T)
p([744,753,816,681,969,689,1010,739,930,773,815,770],W);house(880,727,.95,T);tree(805,738,97)
for x in [1260,1300]:box(x,449,24,117,R);box(x-3,449,30,11,N)
for x in [1280,1395,1500]:house(x,609-(x-1280)*.43,.85,R)
box(1420,904,395,66,R,22);t(1617,936,'Broken crawler in shed',32,W)
l([1440,904,1440,673],R,5);dot(1440,652,12,R)
tower(2160,326)
for i in range(6):
 x=1950+i*19;y=493-i*20;l([x,y+20,x,y+113],N,7)
l([1944,520,2058,398],N,9)
save('route-overview')
start(2400,1100)
header('Same camps, different stops','FROZEN FOREST')
for i,names in enumerate([['Cabins','Quiet','Ranger tower','Quiet','Lumber mill'],['Lumber mill','Quiet','Raider camp','Quiet','Cabins']]):
 x=46+1170*i
 box(x,221,1136,814,W,40)
 box(x,221,1136,104,N,36);t(x+568,272,'RUN '+('B' if i else 'A'),42,G)
 for j,name in enumerate(names):
  X=x+128+220*j
  box(X-105,352,210,490,B if j%2==0 else '#c7dfed',22)
  for a in range(4):tree(X-76+a*46,random.randint(452,490),random.randint(49,99))
  if name=='Quiet':
   tree(X-30,619,136);tree(X+37,642,113)
  elif name=='Ranger tower':tower(X,619)
  elif name=='Raider camp':
   for k in [-40,35]:
    p([X+k-45,609,X+k,519,X+k+45,609],R);p([X+k-20,609,X+k,563,X+k+20,609],N)
   dot(X,627,15,G)
  elif name=='Cabins':house(X-30,568,.81,T);house(X+30,631,.8)
  else:
   house(X,598,1.2)
   for k in range(3):
    box(X-58,598+k*15,110,14,'#90533a');dot(X-58,605+k*15,7,G)
  t(X,777,name,30,T if j%2 else N)
 rail([x+46,682,x+1090,682])
 for X in [x+46,x+1090]:dot(X,682,22,R);dot(X,682,10,G)
 t(x+152,925,'Base Camp',38);t(x+912,925,'Forest Lodge',38)
 l([x+323,925,x+684,925],T,7);p([x+684,908,x+718,925,x+684,942],T)
save('shuffle-example')
start(2000,1400)
header('Abandoned mining town','ZONE 3    /    SITE PLAN')
t(1440,115,'2,000 × 900 studs',36,T)
p([1850,147,1880,62,1910,147,1880,126],N);t(1880,36,'N',29)
box(0,190,2000,900,'#edf7fc')
for x in range(0,2001,100):l([x,190,x,1090],B,2)
for y in range(190,1091,100):l([0,y,2000,y],B,2)
p([0,190,2000,190,2000,361,1720,295,1410,321,1250,431,980,473,680,439,509,341,260,412,0,391],'#8198b5')
for i in range(115):
 x=random.choice([random.randint(0,165),random.randint(1820,1999),random.randint(165,1800)])
 y=random.randint(285,895) if x<166 or x>1819 else random.randint(238,319)
 tree(x,y,random.randint(42,84))
def dash(a,c,w=6,h=18):
 for x,y,X,Y in zip(a[::2],a[1::2],a[2::2],a[3::2]):
  z=math.hypot(X-x,Y-y)
  for i in range(0,int(z),h*2):
   u=i/z;v=min((i+h)/z,1);l([x+(X-x)*u,y+(Y-y)*u,x+(X-x)*v,y+(Y-y)*v],c,w)
loop=[716,445,627,333,778,246,1160,246,1287,322,1188,444,954,357,716,445]
l(loop,N,38);dash(loop,G,8)
t(950,300,'Walkable tunnel loop',30,N,4)
road=[874,973,469,926,234,781,234,514,467,460,716,445,920,520,1188,444,1510,385,1748,385,1748,517,1748,797,1500,928,1126,973]
for a in [road,[234,781,1748,781],[467,460,467,926],[716,445,716,781],[1188,444,1188,781],[1510,385,1510,920],[1000,781,1000,968]]:
 l(a,'#c1e1ec',38);dash(a,T,7)
for x in [716,1188]:
 dot(x,445,24,N);dot(x,445,13,G)
t(953,417,'Mine entrance',30,N,4);l([840,416,744,439],N,3);t(1270,448,'Exit',27,N,4)
for x in [893,1106]:
 X=470 if x<1000 else 1510
 p([x,1006,X-65,795,X+65,795],'#ffe3a2')
 l([x,1006,X,795],'#be7922',4)
def roof(x,y,w,h,c):
 box(x+7,y+9,w,h,S,6);box(x,y,w,h,N,6);box(x+5,y+5,w-10,h-10,c,4);l([x+6,y+h/2,x+w-6,y+h/2],W,4)
for x in [519,615,769,866,1020,1242,1352,1563,1650]:
 roof(x,645,73,73,T);box(x+24,705,25,19,G)
for x in [735,1165]:
 roof(x,827,95,58,T);box(x+35,821,25,18,G)
t(978,777,'Main Street',36,N,6)
roof(268,541,159,117,N)
for y in [562,613]:box(304,y,93,21,N,8)
box(310,575,81,45,G);box(319,581,30,33,N);box(358,581,26,33,'#c5782f')
t(347,695,'Crawler shed',32,N,5);t(347,731,'Needs repair',25,R,4)
box(762,537,378,88,'#bdcedb',12)
for x in [795,831,867]:
 for y in [561,600]:dot(x,y,15,N)
dot(942,580,31,N);l([942,580,1078,547],'#b36b25',19);l([942,580,1078,547],G,11);dot(1078,547,12,N)
t(962,493,'Ore yard + crane',33,N,5)
roof(1557,441,148,140,R)
for x in [1590,1668]:dot(x,478,21,N);dot(x,478,12,'#924039')
t(1633,529,'Raider',28,W);t(1633,559,'base',28,W)
t(1630,609,'Old smelter',29,N,4)
box(823,962,354,32,'#c38959',4);t(1000,921,'Station platform',29,N,4)
rail([0,1015,2000,1015])
for a,b in [(0,39),(42,81),(84,132),(135,174),(177,239)]:
 box(880+a,1004,b-a,22,N,3);box(883+a,1007,b-a-6,16,R if b==239 else T,3)
dot(1105,1015,7,G);t(1000,1060,'239-stud train',28,N)
box(0,1090,2000,310,N)
for x,s in [(129,'Lootable building'),(652,'Snowmobile path'),(1190,'Walking tunnel'),(1697,'Train sight line')]:t(x,1178,s,31,W,0,True)
box(57,1155,53,41,T);box(75,1187,17,12,G)
dash([533,1178,634,1178],'#62dbd0',7);dash([1076,1178,1174,1178],G,7);p([1570,1178,1676,1158,1676,1198],'#ffe3a2')
for i in range(4):box(65+i*100,1283,100,18,W if i%2==0 else G)
for x,s in [(65,'0'),(265,'200'),(465,'400 studs')]:t(x,1332,s,26,W)
t(1250,1301,'Follow Main Street or circle behind the buildings.',35,W)
save('mining-town-plan')
