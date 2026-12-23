from pathlib import Path
D=Path(__file__).parent
oldpath=(D/'r3_base.py') if (D/'r3_base.py').exists() else Path('/tmp/case-clicker-carbon-rail-r3/render.py')
base=oldpath.read_text()
exec(base.split('SZ=')[0].replace("old=json.loads(Path('/tmp/case-clicker-carbon-rail-r2/HUD editable geometry.json').read_text())","old=[]").replace("Path(__file__).parent","Path('/tmp/case-clicker-carbon-rail-r3')"))
D=Path(__file__).parent
D.mkdir(exist_ok=True)
fn=scene
exec(('S=2\n'+base.split('S=2\n')[1].split('Panes=')[0]).replace("z=lambda x:round(S*x)","z=lambda x:round(S*x)").replace("if (key,w,h) not in bgc:","if (key,w,h) not in bgc:"))
labels=['Click for Case-Bux','Inventory','Cases','Trade','Shop','Upgrades','Marketplace','Rebirth']
short=['Case-Bux','Inventory','Cases','Trade','Shop','Upgrades','Market','Rebirth']
titles=['Ticket Deck v2','Long Take','The Assay Book','Switchback']
soft=['#77EAC3','#86DCEB','#FAD48E','#FA9CBA']
main=['#32DB8A','#62F1AB','#35E49A','#4DF296']
AUB='#221722'; INK='#091625'; CREAM='#FFF4DD'
def new(k,w,h,hover=-1,press=-1,value=10000,delta=0,menu=0,avatar=True):
 m=w<900; p=h>w; desktop=not m; opt=0 if desktop else 1 if p else 2
 s=[]; keys=[]
 c=main[k]; fs=['cond','square','latch','cond'][k]
 def R(x,y,b,c,f,o=1):s.append(['r',x,y,b,c,f,o])
 def G(pts,f,o=1):s.append(['p',pts,f,o])
 def T(x,y,v,z=14,f=WHITE,al='c',ff=None,test=True):s.append(['t',x,y,v,z,f,al,ff or fs,test])
 def cut(x,y,b,c,n,f,o=1):G([(x+n,y),(x+b,y),(x+b,y+c-n),(x+b-n,y+c),(x,y+c),(x,y+n)],f,o)
 def ico(j,x,y,z,f,back):
  a,b=gl[j]
  def g(a,color):G([(x+z*i/24,y+z*t/24) for i,t in a],color)
  g(a,f)
  if b:g(b,back)
  if j==0:
   g([(3,4),(15,2),(18,2),(18,3),(3,5)],f)
   R(x+6*z/24,y+10*z/24,2*z/24,3*z/24,back)
  if j==1:R(x+6*z/24,y+13*z/24,12*z/24,4*z/24,back)
  if j==2:
   for i in (6,16):R(x+i*z/24,y+8*z/24,2*z/24,7*z/24,back)
  if j==3:g([(23,17),(10,17),(10,21),(1,15),(10,10),(10,14),(23,14)],f)
  if j==4:
   R(x+4*z/24,y+14*z/24,16*z/24,7*z/24,f);R(x+10*z/24,y+15*z/24,4*z/24,6*z/24,back)
  if j==5:g([(2,19),(12,11),(22,19),(19,22),(12,16),(6,22)],f)
  if j==7:g([(11,8),(14,12),(18,12),(15,15),(16,19),(12,17),(8,19),(9,15),(6,12),(10,12)],f)
 def tick(x,y,z,f,back):
  def pt(a,b):return (x+a*z/22,y+b*z/15)
  G([pt(a,b) for a,b in [(2,1),(20,1),(22,4),(19,7),(22,10),(21,14),(1,14),(0,10),(3,7),(0,4)]],f)
  for a in (4,7,10): R(x+14*z/22,y+a*z/15,1.4*z/22,1.4*z/15,back)
 def pale(f,j):return '#%02x%02x%02x'%tuple(round(v*j) for v in bytes.fromhex(f[1:]))
 if k==0:
  orig=fn(2,w,h,hover=hover,press=press)
  keys=orig['keys']; yy=keys[0][2]-4
  end=next((i for i,(tag,*a) in enumerate(orig['items']) if tag=='p' and i>30 and min(y for _,y in a[0])<yy-6),len(orig['items']))
  for tag,*args in orig['items'][:end]:
    if tag=='p' and args[2]==.57: args[2]=.49
    if tag=='t' and args[2]=='CASE-BUX' and m:args[3]+=1
    if tag=='t' and args[2]=='CLICK FOR CASE-BUX' and desktop:args[3]+=1
    s.append([tag,*args])
  x=keys[0][1]-3; y=yy-37 if not p else yy-43; bw=245 if desktop else 204; ht=36 if desktop else 34
  cut(x,y,bw,ht,5,INK,.55);R(x+9,y+ht-2,bw-18,2,'#738A98',.56)
  wx=x+4
 elif k==1:
  # Chapter typography sits on a tightly cropped graduated edge, not a button rail.
  if opt<2:
   step=47 if desktop else 45; ox=48 if desktop else 13; oy=289 if desktop else 213; b=185 if desktop else 108
   pane=b+ox+24; yy=oy-7; hh=7*step+122
   for j in range(26):
    a=.67*(1-j/26)**1.52
    R(j*pane/26,yy,pane/26+.55,hh,INK,a)
   for i in range(1,8):keys.append([labels[i],ox,oy+(i-1)*step,b,step-1])
   ww=223 if desktop else 163; wh=56 if desktop else 52
   keys.insert(0,[labels[0],ox,oy+7*step+57,ww,wh])
   wx=ox;y=oy+7*step+6;ht=35;bw=(232 if desktop else 182)
  else:
   for i in range(1,8):keys.append([labels[i],28 if i<=4 else w-146,86+47*((i-1)%4),116,45])
   keys.insert(0,[labels[0],(w-184)/2,300,184,53]);wx=(w-225)/2;y=256;ht=34;bw=225
  for j,(name,x,q,b,hh) in enumerate(keys):
   h0=2 if press==j else -2 if hover==j else 0
   if j==0:
    cut(x,q+3,b,hh,9,'#0B6043');cut(x,q+h0,b,hh-2,9,c)
    ico(0,x+11,q+h0+13,25,INK,c)
    # Opposing shutter notches narrow when held; type physically settles with the face.
    n=6 if press==j else 10
    G([(x+b-22,q+h0+9),(x+b-10,q+h0+9),(x+b-16,q+h0+9+n)],INK,.79)
    G([(x+b-22,q+h0+hh-10),(x+b-10,q+h0+hh-10),(x+b-16,q+h0+hh-10-n)],INK,.79)
    T(x+46,q+h0+17,'CLICK FOR',12,INK,'l','mono');T(x+46,q+h0+35,'CASE-BUX',20,INK,'l')
   else:
    f=P[j]; yy=q+hh/2; d=5 if j==2 or hover==j else 0
    cut(x+d-2,yy-(16 if desktop else 14),b-(11 if desktop else 2),32 if desktop else 28,4,INK,.71)
    ico(j,x+d+6,yy-(12 if desktop else 9),24 if desktop else 18,f,INK)
    T(x+d+(41 if desktop else 31),yy, name if not m else short[j],25 if desktop and j==2 else 22 if desktop else 15 if p else 16,WHITE,'l')
    if j==2:R(x-4,yy+11,23,2,f)
 elif k==2:
  bs=91 if p else 139 if desktop else 113; sp=2 if p else 3
  nc=2 if desktop else 4; nr=4 if desktop else 2
  x=26 if desktop else (w-(nc*bs+(nc-1)*sp))/2; q=366 if desktop else 535 if p else 232; hh=64 if desktop else 56
  flw=nc*bs+(nc-1)*sp; flh=nr*hh+(nr-1)*sp
  cut(x-5,q-8,flw+10,flh+16,8,AUB,.76);R(x-5,q-6,flw+10,3,'#AD8055',.90)
  spine=x+2*bs+1.5*sp if nc==4 else x+bs+sp/2;R(spine-1,q-5,2,flh+10,'#A37254',.72)
  for j in range(8):
   ix=j%nc;iy=j//nc; u=x+ix*(bs+sp); v=q+iy*(hh+sp); keys.append([labels[j],u,v,bs,hh])
   n=-2 if hover==j else 3 if press==j else 0
   f=P[j]; backing='#2D202B'
   if j==0:
    cut(u+3,v+5,bs-6,hh-6,5,'#0F6847');cut(u+3,v+2+n,bs-6,hh-14,5,c);ico(0,u+bs/2-11,v+6+n,22,INK,c)
    T(u+bs/2,v+(42 if desktop else 35)+n,'CLICK FOR BUX',17 if desktop else 13,INK)
   else:
    cut(u+3,v+2+n,bs-6,hh-5,5,backing,.92)
    R(u+6,v+7+n,3,hh-17,f,.95)
    z=22 if desktop else 18; ai=u+bs/2-z/2; ay=v+10+n
    qx=u+bs/2; qy=ay+z/2; rr=16 if desktop else 14
    G([(qx-rr,qy-rr*.5),(qx-rr*.5,qy-rr),(qx+rr*.5,qy-rr),(qx+rr,qy-rr*.5),(qx+rr,qy+rr*.5),(qx+rr*.5,qy+rr),(qx-rr*.5,qy+rr),(qx-rr,qy+rr*.5)],pale(f,.29))
    G([(qx-rr,qy-rr*.5),(qx-rr*.5,qy-rr),(qx+rr*.5,qy-rr),(qx+rr,qy-rr*.5),(qx+rr*.5,qy-rr+1),(qx-rr*.5,qy-rr+1)],pale(f,.60))
    ico(j,ai,ay,z,f,pale(f,.29))
    T(u+bs/2,v+hh-13+n,short[j].upper(),17 if desktop else 13,CREAM)
    if j==2:
     G([(u+bs-17,v+4),(u+bs-4,v+4),(u+bs-4,v+18)],'#F3C777')
   if nc==2 and ix==1:R(u-4,v+18,4,8,'#B38353')
   if nc==4 and ix==2:R(u-4,v+18,4,8,'#B38353')
  wx=x+2; y=q-48; bw=flw-4 if desktop else 224; ht=40 if desktop else 35; cut(wx-5,y,bw+10,ht+2,5,AUB,.93)
 elif k==3:
  yy=343 if desktop else 332 if p else 101
  cc=51 if desktop else 49 if m else 50; outer=23 if desktop else 8 if p else 59
  widths=[209,174,143,143,143,159,180,145] if desktop else ([104,102,86,89,82,92,96,90] if p else [143,131,110,110,110,124,130,116])
  for j in range(8):
   b=widths[j]; left=j<4; row=j%4; x=outer+row*(3 if desktop else 1) if left else w-outer-b-row*(3 if desktop else 1)
   q=yy+row*(cc+4)+(0 if left else -20)
   keys.append([labels[j],x,q,b,cc])
   n=3 if press==j else -2 if hover==j else 0; f=P[j]
   form=lambda p0,v0,w0,h0,c0,op=1:G([(p0+8,v0),(p0+w0,v0),(p0+w0-8,v0+h0),(p0,v0+h0)],c0,op)
   if j==0:
    form(x,q+3,b,cc,'#095B40');form(x,q+n,b,cc-3,c)
    ico(0,x+13,q+n+12,25 if desktop else 18,INK,c)
    T(x+(47 if desktop else 37),q+n+(20 if desktop else 16),'CLICK FOR CASE-BUX' if desktop else 'CLICK FOR',16 if desktop else 11,INK,'l')
    T(x+(47 if desktop else 37),q+n+(36 if desktop else 32),'+10 PER CLICK' if desktop else 'CASE-BUX',10,INK,'l','mono')
   else:
    form(x,q+n,b,cc,INK,.86); cap=30 if desktop else 26
    form(x+3,q+n+3,cap,cc-6,f); ico(j,x+(9 if desktop else 7),q+n+14,18 if desktop else 15,INK,f)
    T(x+(44 if desktop else 34),q+n+cc/2,short[j].upper() if m else labels[j].upper(),17 if desktop else 11 if p else 14,WHITE,'l')
    if j==2:R(x+33,q+n+cc-5,b-49,2,f)
  bw=257 if desktop else 203; wx=w-outer-bw-2; y=28 if desktop else 86 if p else 21; ht=44 if desktop else 36
  G([(wx+11,y),(wx+bw,y),(wx+bw-8,y+ht),(wx,y+ht)],INK,.92)
 # Case-Bux and Tix only. Money and label occupy separate nodes where editable; monotonic mock values.
 slots=[round(bw*(.61 if k!=2 else .60)),round(bw*(.39 if k!=2 else .40))]
 for i,b in enumerate(slots):
  f=Coins[i]; dx=wx+6; si=(14 if m else 19); bg=AUB if k==2 else INK
  if k in [0,1]:cut(wx+1,y,b-2,ht+3,3,bg,.86)
  if i==0:ico(0,dx,y+9-int(delta>0),si,f,bg)
  else:tick(dx,y+11,si,f,bg)
  xx=dx+si+4
  T(xx,y+10,'CASE-BUX' if i==0 else 'TIX',9 if m else 10,f,'l','mono')
  T(wx+b-13,y+(24 if m else 24),f'{value:,}' if i==0 else '36',15 if m else 18,CREAM,'r','mono')
  if i==0 and delta:
   v=y-20-round(delta*6)
   cut(wx+b-41,v,38,16,3,'#102C23',.94);T(wx+b-22,v+8,'+10',11,'#88FFB9','c','mono')
  wx+=b
 # One deliberately labeled illustrative block avatar. Scene itself is always an actual Build 11 capture.
 if avatar:
  before_avatar=len(s)
  ax=w*(.61 if desktop else .53 if p else .56); ground=h*(.75 if desktop else .59 if p else .67); z=1.14 if desktop else .86 if p else .83
  def av(q):
   return [(ax+x*z,ground+y*z) for x,y in q]
  G(av([(-26,1),(-12,-5),(18,-5),(28,3),(13,8),(-22,7)]),'#101D24',.36)
  G(av([(-17,-35),(-2,-35),(-2,-4),(-17,-4)]),'#29434C')
  G(av([(2,-35),(17,-35),(17,-4),(2,-4)]),'#243840')
  G(av([(-17,-7),(-2,-7),(-2,1),(-19,1)]),'#16262F')
  G(av([(2,-7),(17,-7),(20,1),(2,1)]),'#16262F')
  G(av([(-14,-67),(13,-67),(18,-57),(16,-32),(-16,-32),(-18,-56)]),'#AC5845')
  G(av([(-15,-65),(14,-65),(13,-53),(-14,-53)]),'#D78555')
  G(av([(-24,-61),(-16,-65),(-17,-43),(-24,-41)]),'#6F3B39')
  G(av([(16,-64),(26,-61),(25,-41),(17,-44)]),'#8D4A3D')
  G(av([(-12,-86),(12,-86),(13,-65),(-11,-65)]),'#CDA477')
  G(av([(-12,-90),(12,-90),(14,-82),(-13,-82)]),'#3E2D2C')
  G(av([(-6,-78),(-4,-78),(-4,-74),(-6,-74)]),'#271D1B')
  G(av([(5,-78),(7,-78),(7,-74),(5,-74)]),'#271D1B')
  G(av([(-2,-70),(4,-70),(4,-69),(-2,-69)]),'#6A4938')
  ay=ground-91*z-42; half=53 if desktop else 46
  cut(ax-half,ay,2*half,34,4,INK,.85)
  G([(ax-4,ay+33),(ax+4,ay+33),(ax,ay+38)],INK,.9)
  T(ax,ay+10,'@Rook',15 if desktop else 13,WHITE,ff='square')
  T(ax,ay+24,'24,680 RAP',11 if desktop else 10,'#FFD380',ff='mono')
  s=s[before_avatar:]+s[:before_avatar]
 if menu>=.3:
  _,x,q,b,c0=keys[2]; mw=188 if desktop else 150; mh=round((108 if desktop else 85)*menu)
  if k in [1,2,3] and not p:
   mx=min(w-mw-10,x+b+7); yy=min(q,h-mh-12)
  else:
   mx=min(w-mw-10,max(9,x+b/2-mw/2)); yy=q-mh-8
  cut(mx,yy,mw,mh,7,AUB if k==2 else INK,.91);R(mx+5,yy,mw-10,2,P[2]);T(mx+11,yy+15,'CASE SELECT',16,WHITE,'l')
  if mh>53:ico(2,mx+13,yy+31,18,P[2],INK);T(mx+39,yy+40,'Common',15,WHITE,'l')
  if mh>79:T(mx+39,yy+64,'Uncommon',13,WHITE,'l')
 return {'name':titles[k],'kind':k,'w':w,'h':h,'items':s,'keys':keys,'size':'Desktop' if desktop else 'Portrait' if p else 'Landscape'}
ZZ=[(1440,810),(390,844),(844,390)]
scenes=[new(k,w,h) for k in range(4) for w,h in ZZ]
(D/'Design geometry.json').write_text(json.dumps(scenes,separators=(',',':')))
out={}; data=[]
for key,desc in [('Ridge','Open daylight'),('Moonhollow','Crystal glare'),('White','White synthetic stress')]:
 for s in scenes:
  im,cr=draw(s,key,True)
  data.append(dict(scene=key,design=s['name'],device=s['size'],min=min(cr.values()),failed={t:r for t,r in cr.items() if r<4.5}))
  if key!='White':
   out[key,s['size'],s['kind']]=im; im.save(D/f"{s['kind']} {s['name']} - {s['size']} - {key}.jpg",quality=93,subsampling=0)
(D/'Contrast QA.json').write_text(json.dumps(data,indent=2))
for dev,cw,ch in [('Desktop',695,391),('Portrait',345,747),('Landscape',695,321)]:
 board=Image.new('RGB',(2*cw+70,132+2*(ch+83)),'#111B26')
 tx(board,25,15,'CASE CLICKER  /  HUD ART DIRECTION',16,'#87C6CC','mono')
 tx(board,24,40,'Four ways to frame the world  /  '+dev,38,ff='square')
 tx(board,25,93,'Actual Build 11 • Ridge capture | avatar and player nameplate illustrative',17,'#B7CBD4','cond')
 for k,title in enumerate(titles):
  x=25+(k%2)*(cw+20);y=131+(k//2)*(ch+83)
  tx(board,x,y,'ABCD'[k]+'  '+title,25,soft[k],'square')
  tx(board,x,y+33,['Refined Ticket Deck','Cinematic','Premium collector','Modern gaming'][k],17,'#CFD8DB','cond')
  board.paste(out['Ridge',dev,k].resize((cw,ch),Image.Resampling.LANCZOS),(x,y+57))
 board.save(D/f'Case Clicker - {dev}.png',optimize=True)
# Each full-width crop preserves actual HUD scale while keeping a manageable animation attachment.
panels=[(136,630,1304,798),(10,493,319,797),(18,335,324,647),(15,327,1425,568)]
steps=[('READY',{},470),('HOVER',dict(hover=0),160),('PRESS',dict(press=0),65),('CONFIRMED +10',dict(delta=.2,value=10003),58),('CONFIRMED +10',dict(delta=.5,value=10007),58),('CONFIRMED +10',dict(delta=.8,value=10010),135),('SETTLED',dict(value=10010),280),('MENU OPENING',dict(value=10010,menu=.45,hover=2),68),('MENU OPENING',dict(value=10010,menu=.72),68),('CASE SELECT',dict(value=10010,menu=1),620),('MENU CLOSING',dict(value=10010,menu=.6),72),('SETTLED',dict(value=10010),380)]
if 'motion' in sys.argv:
 for group,ids in [('Ticket and Cinematic',[0,1]),('Collector and Modern',[2,3])]:
  frames=[]
  for step,kwargs,ms in steps:
   im=Image.new('RGB',(1024,529),'#111B26');tx(im,20,14,'CASE CLICKER / MOTION STUDIES',17,'#A4F4D9','mono');tx(im,758,15,step,14,ff='mono')
   for ii,k in enumerate(ids):
    x=17 if ii==0 else 520; tx(im,x,50,titles[k],24,soft[k],'square')
    mobile_args={a:b for a,b in kwargs.items() if a!='hover'}
    dd=draw(new(k,390,844,**mobile_args),'Moonhollow')[0]
    # HUD / head tag remain visible; crop the top margin but not any buttons, wallet, or revealed menu.
    dl=dd.crop((0,59 if k!=3 else 66,390,694)).resize((279,455),Image.Resampling.LANCZOS)
    im.paste(dl,(x,81-4))
    desk=draw(new(k,1440,810,**kwargs),'Ridge')[0]
    tx(im,x+291,92,'DESKTOP DETAIL',12,'#CCDBEF','mono')
    x0,y0,x1,y1=panels[k]
    if k==0: x0,x1,y0,y1=125,562,627,790
    if k==1: x1,y0=292,605
    if k==2: x1,y0=316,309
    if k==3: x1,y0=251,313
    tile=ImageOps.contain(desk.crop((x0,y0,x1,y1)),(190,292),Image.Resampling.LANCZOS)
    im.paste(tile,(x+292,119))
    if k==3:
     tile=ImageOps.contain(desk.crop((1130,14,1430,88)),(190,110),Image.Resampling.LANCZOS);im.paste(tile,(x+292,401))
   frames.append(im.convert('P',palette=Image.Palette.ADAPTIVE,colors=128))
  frames[0].save(D/f'Motion - {group}.gif',save_all=True,append_images=frames[1:],loop=0,duration=[v[2] for v in steps],disposal=2,optimize=True)
# Show the brighter/darker cut directly, and keep the complete alternate frames adjacent in the vault.
board=Image.new('RGB',(1440,1050),'#111B26');tx(board,20,15,'CASE CLICKER / CRYSTAL GLARE CHECK',20,'#99D1E9','mono');tx(board,20,52,'Same four HUDs, high contrast cave lighting',35,ff='square')
for k in range(4):
 x=20+k*354; tx(board,x,110,titles[k],22,soft[k],'square'); a=out['Moonhollow','Portrait',k]
 board.paste(a.resize((315,681),Image.Resampling.LANCZOS),(x,146)); b=out['Moonhollow','Desktop',k]
 board.paste(b.resize((330,186),Image.Resampling.LANCZOS),(x,844))
board.save(D/'Case Clicker - Crystal Glare.png',optimize=True)
for row in data:
 if row['failed']:print(row)
print('all',len(data))

