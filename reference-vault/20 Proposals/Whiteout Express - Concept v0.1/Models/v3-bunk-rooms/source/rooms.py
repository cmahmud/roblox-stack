def prop(n,c=10):
 B=box
 if n in ('Bed','LoftBed'):
  z=5.6 if n=='LoftBed' else .83
  B(0,0,z+.2,6.5,3.55,.4,9,.08)
  for t in S:
   B(3.12*t,0,z+1,.19,3.48,1.9 if t<0 else 1.2,8,.07)
   for u in S:
    Z(3.12*t,1.71*u,0,z+2,.13,9);Z(3.12*t,1.71*u,z+2,.22,.16,4)
   if z<1:
    B(1.47*t,0,.44,2.85,3.41,.78,8,.05);B(1.47*t,-1.78,.45,.73,.16,.15,4)
   else:B(0,t*1.72,z+1.8,6.2,.12,.22,8)
  if z>1:
   for t in S:B(2.2+t*.57,-1.87,3.6,.12,.14,7.2,9)
   for j in range(7):B(2.2,-1.87,.55+j*.9,1.17,.13,.13,2)
  cushion(0,0,z+.4,6,3.4,.57,11);cushion(.6,0,z+.88,4.83,3.59,.52,c);cushion(-2.23,0,z+.95,1.34,2.86,.64,11)
  B(-1.51,0,z+1.34,.44,3.45,.2,11,.09)
 elif n=='Locker':
  B(0,0,3.47,2.68,2.6,6.94,0,.1);B(0,-1.35,3.48,2.43,.16,6.56,c,.07)
  B(0,-1.44,5.58,1.66,.06,.92,15);B(0,-1.46,4.55,.84,.08,.39,3)
  B(-.82,-1.55,3.44,.15,.2,.81,4,.06)
  for t in S:
   B(t*1.34,0,3.46,.05,2.32,6.39,c)
   for z in [.47,6.44]:B(t*1.37,0,z,.07,2.4,.14,4)
 elif n in ['Chair','Desk']:
  w,h=(2.1,1.65) if n=='Chair' else (4.7,2.9)
  for t in S:
   for u in S:B(t*(w/2-.2),u*.88,h/2,.23,.23,h,9,.04)
  B(0,0,h,w,2.26,.27,2,.065)
  if w<3:B(0,.94,2.71,w,.25,2.04,8,.1);cushion(0,-.1,h+.13,2,1.8,.28,1)
  else:
   for t in S:B(t*1.1,0,2.46,2.15,1.93,.58,8,.04);B(t*1.1,-1,2.46,.54,.18,.13,4)
 elif n in ['Armchair','SmallCouch']:
  w=3.4 if n=='Armchair' else 5.7;c=1 if w<4 else 12
  B(0,0,.51,w,3,1.02,9,.13);B(0,1.21,2.06,w,.66,2.78,c,.25)
  for t in S:B(t*(w/2-.28),-.15,1.52,.56,2.66,1.76,c,.22)
  cushion(0,-.32,1,w-1,2.38,.66,c);cushion(.35,.26,1.66,1.3,1.16,.53,3)
 elif n in ['Bookshelf','WallShelf']:
  h=6 if n=='Bookshelf' else 1.65
  for t in S:B(t*1.62,0,h/2,.18,1.44,h,9,.06)
  for z in np.linspace(.11,h-.11,5 if h==6 else 2):B(0,0,z,3.4,1.5,.22,2,.05)
  if h<2:
   for t in S:B(t*1.62,-.73,.8,.12,.06,.17,4)
  if h==6:
   for j in range(3):
    for k in range(7):B(-1.31+.39*k,0,.22+j*1.445+.49,.36,1.23,.98,[1,10,12,5][(j+k)%4])
 elif n=='RoundRug':
  for i,r in enumerate([3,2.8,2.66,1.58,1.47,.45]):Z(0,0,i*.012,.025,r,[9,3,10,4,10,3][i],24)
 elif n=='FloorLamp':
  for z,h,r,R,c in [(0,.23,.83,.67,9),(.23,.33,.38,.2,4),(.56,4.28,.1,.1,9),(4.84,1.63,1.1,.68,3),(4.8,.12,1.13,1.13,4),(6.42,.13,.71,.71,4),(6.55,.22,.13,.13,9)]:Z(0,0,z,h,r,c,12,R)
 elif n=='PottedPlant':
  Z(0,0,0,1.24,.57,8,12,.84);Z(0,0,1.16,.21,.91,2,12);Z(0,0,1.36,.03,.77,9,12)
  for j in range(11):
   a=j*2.4;h=1.3+.18*j;u=cos(a);v=sin(a);p=(.71*u,.71*v,1.38+h*.72)
   tube((0,0,1.38),p,.07,1,6,.31);tube(p,(u,v,1.38+h),.31,1,6,0)
 elif n=='Trunk':
  B(0,0,.77,3.63,2,1.54,8,.12);B(0,0,1.73,3.69,2.04,.47,2,.15)
  for t in S:B(t*1.11,0,1,.21,2.09,1.97,9,.05)
  B(0,-1.07,1.47,.58,.11,.41,4,.04)
 elif n=='TableStove':
  for z,h,r,c in [(0,.15,1,6),(.15,.96,.89,0),(1.11,.16,1,4),(1.27,.12,.73,6),(1.39,.05,.57,10)]:Z(0,0,z,h,r,c,14)
  for t in S:tube((t*.32,-.78,.57),(t*.32,-.97,.57),.14,4)
 else:
  for t in S:B(t*1.39,-.13,1.83,.13,.05,.16,4)
  B(0,0,1.83,2.77,.13,3.66,11)
  for t in S:B(t*1.39,0,1.83,.21,.25,3.66,9,.04);B(0,0,1.83+t*1.73,2.78,.26,.2,4,.04)
names='Bed LoftBed Locker Desk Chair Armchair SmallCouch Bookshelf WallShelf RoundRug FloorLamp PottedPlant Trunk TableStove PosterFrame'.split()
def make(n,c=10):
 global D
 keep=D;D={};obj(n,(0,0,0),1);prop(n,c)
 v,w,u,f=D[n][1];v=A(v);lo=v.min(0);hi=v.max(0);v-=((hi[0]+lo[0])/2,(hi[1]+lo[1])/2,lo[2]);D[n][1][0]=v
 if stage in (3,4) and c==10:save('exports/furniture/'+n)
 out=D[n];D=keep;return out
for n in names:make(n)
obj('Dividers',(0,0,3.6),1)
for x in [-10.3,0,10.3]:
 for j in range(5):box(x,2.4,4.584+1.968*j,.26,13.2,1.968,2)
 for j in range(14):
  y=-4.2+j*.94;z=14.76-.012*max(y*y,(y+.94)**2)
  box(x,y+.47,(z+13.44)/2,.26,.94,z-13.44,2)
  box(x,y+.47,5.25,.28,.927,3.3,8)
 for z,h,c in [(3.83,.44,9),(6.93,.26,9),(11.74,.22,9),(11.87,.07,4),(13.22,.29,8)]:box(x,2.4,z,.4,13.2,h,c)
 box(x,-4.12,8.94,.48,.46,10.68,9,.06)
 for z in [4,7,11.5,13.45]:box(x,-4.12,z,.52,.51,.17,4)
for i,(x,c) in enumerate(zip([-16.8,-5.15,5.15,16.8],[10,5,12,1]),1):
 s=1 if x>0 else -1
 for n,X in [('Bed',x-(1.46 if abs(x)>10 else 1.53)*s),('Locker',x+(3.45 if abs(x)>10 else 3.25)*s)]:
  data=make(n,c);obj(n+'_'+str(i),(X,6.65 if n=='Bed' else 7.03,3.6),1);D[key]=data
 obj('Sconce_'+str(i),(x-3.26*s,8.5,10.1),1)
 X=x-3.26*s
 box(X,8.6,10.1,.84,.62,1.96,9,.07)
 for z,h,r,k in [(9.29,.2,.47,4),(9.49,1.17,.38,17),(10.66,.24,.52,4),(10.9,.2,.25,6)]:Z(X,8.06,z,h,r,k)
 obj('Arch_'+str(i),(x,-4.12,12),1)
 path=[(s*.02,-4.1),(s*10.28,-4.1)] if abs(x)<10 else [(s*10.41,-4.1),(s*18.22,-4.1),(s*18.22,2.32),(s*22.79,2.32)]
 for a,b in zip(path,path[1:]):
  l=math.dist(a,b);u,v=(A(b)-a)/l
  box(*((A(a)+b)/2),13.47,l if u else .34,.34 if u else l,1.72,8)
  tube((*a,11.58),(*b,11.58),.085,4)
  for j in range(8):
   def rail(t):return (*((1-t)*A(a)+t*A(b)),11.83+.93*4*t*(1-t))
   p,q=rail(j/8),rail((j+1)/8)
   for t in S:
    a1,b1=[A(h)+A([-v,u,0])*.145*t for h in [p,q]]
    face([a1,b1,[*b1[:2],12.68],[*a1[:2],12.68]],8,[-v*t,u*t,0])
   tube(rail(j/8),rail((j+1)/8),.18,9,6)
 for status in ['Open','Closed']:
  obj('Curtain_%s_%s'%(i,status),(*path[0],11.58),1)
  if status=='Open':
   for a,b in [(path[0],path[1]),(path[-1],path[-2])]:
    d=(A(b)-a)/math.dist(a,b)
    for j in range(3):
     p=A(a)+d*(.15+.134*j);q=A(a)+d*(.16+.1*j)
     tube((*p,11.62),(*q,6.64),.165,c,6,.113);tube((*q,6.64),(*p,3.74),.113,c,6,.163)
    Z(*(A(a)+d*.25),6.57,.23,.28,4)
  else:
   for a,b in zip(path,path[1:]):
    count=round(math.dist(a,b)*3)
    for j in range(count+1):
     p=A(a)+(A(b)-a)*j/count+A([a[1]-b[1],b[0]-a[0]])*.095*(-1)**j/math.dist(a,b)
     r=[[*p,z] for z in [3.72,4.04,4.16,11.08,11.23,11.6]]
     if j:
      for k,col in enumerate([c,4,c,3,c]):
       f=[old[k],r[k],r[k+1],old[k+1]];face(f,col);face(f[::-1],col)
     old=r
 obj('Pendant_'+str(i),(x,-6.24,14.2),1)
 for z,h,r,R,k in [(13.25,.99,.09,.09,6),(12.9,.38,.86,.32,0),(12.79,.14,.91,.91,4),(12.25,.54,.45,.59,17),(12.14,.14,.5,.5,4)]:Z(x,-6.24,z,h,r,k,10,R)
