from PIL import Image,ImageDraw,ImageFont,ImageOps
from pathlib import Path
import json,math,sys
D=Path(__file__).parent
src=Path.home()/'ROBLOX/Project Knowledge/20 Proposals/Deepways Polish - World Build 11/Studio'
old=json.loads(Path('/tmp/case-clicker-carbon-rail-r2/HUD editable geometry.json').read_text())
print('old type',type(old),list(old)[:1] if isinstance(old,dict) else 'list')
N=['CLICK FOR CASE-BUX','INVENTORY','CASES','TRADE','SHOP','UPGRADES','MARKETPLACE','REBIRTH']; Q=['CASE-BUX','INVENTORY','CASES','TRADE','SHOP','UPGRADES','MARKET','REBIRTH']
titles=['Slip Rail','Latchline','Ticket Deck']; alpha=[.28,.43,.57]
P=['#27D984','#F8BC2C','#FF6954','#44BCFF','#97DE46','#FB64B6','#C18DFF','#39DECC']; Coins=['#75F2AC','#FFCF62','#70D8FF']
INK='#071611'; SMOKE='#09141F'; WHITE='#FCFAF5'
fontp={'square':('/System/Library/Fonts/Supplemental/DIN Alternate Bold.ttf',0),'latch':('/System/Library/Fonts/Supplemental/DIN Condensed Bold.ttf',0),'cond':('/System/Library/Fonts/Avenir Next Condensed.ttc',1),'mono':('/System/Library/Fonts/Menlo.ttc',1)}
fonts={}
def font(k,n):
 if (k,n) not in fonts:
  p,i=fontp[k]; fonts[k,n]=ImageFont.truetype(p,n,index=i)
 return fonts[k,n]
gl=[
([(1,7),(20,4),(23,17),(4,20)],[(8,11),(12,7),(17,11),(13,15)]),
([(2,8),(8,8),(8,3),(16,3),(16,8),(22,8),(21,22),(3,22)],[(8,5),(16,5),(16,8),(8,8)]),
([(2,6),(18,6),(22,9),(22,20),(2,20)],[(4,10),(20,10),(20,12),(4,12)]),
([(1,7),(14,7),(14,3),(23,9),(14,14),(14,10),(1,10)],None),
([(2,9),(5,3),(19,3),(22,9),(21,12),(18,11),(15,13),(12,11),(9,13),(6,11),(2,13)],None),
([(2,10),(12,2),(22,10),(19,13),(12,7),(5,13)],None),
([(2,10),(11,2),(22,2),(22,12),(12,22),(2,12)],[(15,5),(19,5),(19,9),(15,9)]),
([(20,7),(22,4),(22,12),(15,12),(17,9),(13,6),(8,7),(5,11),(6,16),(10,19),(16,18),(19,15),(22,17),(17,22),(10,23),(5,20),(2,16),(2,10),(6,5),(13,3)],None)]
def scene(k,w,h,hover=-1,press=-1,value=10000,delta=0,menu=0):
 m=w<900; p=h>w; face=['square','latch','cond'][k]; shade=alpha[k]; s=[]; checks=[]
 def R(x,y,b,c,f,o=1):s.append(['r',x,y,b,c,f,o])
 def G(points,f,o=1):s.append(['p',points,f,o])
 def T(x,y,v,z=14,f=WHITE,al='c',ff=None,test=True):s.append(['t',x,y,v,z,f,al,ff or face,test])
 def cut(x,y,b,c,n,f,o=1):G([(x+n,y),(x+b,y),(x+b,y+c-n),(x+b-n,y+c),(x,y+c),(x,y+n)],f,o)
 def icon(j,x,y,z,f,back):
  a,b=gl[j]
  def g(a,f):G([(x+z*i/24,y+z*t/24) for i,t in a],f)
  g(a,f)
  if b:g(b,back)
  if j==0:g([(2,4),(15,1),(16,2),(3,5)],f)
  if j==1:R(x+6*z/24,y+13*z/24,12*z/24,4*z/24,back)
  if j==2:
   for i in (6,16):R(x+i*z/24,y+8*z/24,2*z/24,7*z/24,back)
  if j==3:g([(23,17),(10,17),(10,21),(1,15),(10,10),(10,14),(23,14)],f)
  if j==4:
   R(x+4*z/24,y+14*z/24,16*z/24,7*z/24,f);R(x+10*z/24,y+15*z/24,4*z/24,6*z/24,back)
  if j==5:g([(2,19),(12,11),(22,19),(19,22),(12,16),(5,22)],f)
  if j==6:R(x+7*z/24,y+12*z/24,6*z/24,2*z/24,back)
  if j==7:g([(11,8),(14,12),(18,12),(15,15),(16,19),(12,17),(8,19),(9,15),(6,12),(10,12)],f)
 railw=364 if p else 574 if m else [1064,1180,1116][k]; rx=(w-railw)/2; ry=536 if p else 310 if m else 716; rh=124 if p else 64 if m else 74
 if k==0:
  for row in range(2 if p else 1):
   yy=ry+row*58; cut(rx,yy+7,railw,51 if p else rh-10,5,SMOKE,shade); R(rx+7,yy+(55 if p else rh-6),railw-14,2,'#93A7B1',.48)
 else:
  cut(rx,ry,railw,rh,6,SMOKE,shade);R(rx+8,ry+rh-3,railw-16,2,'#0A1420',.76)
 ng=4 if p else 8; gap=(5,3,1)[k]; usable=railw-10-(ng-1)*gap
 aw=usable/ng if p else int(usable*(.15 if m else .18))
 bw=aw if p else (usable-aw)/7
 keys=[]
 for j in range(8):
  col=j%ng; row=j//ng; b=aw if col==0 else bw
  x=rx+5+(col*(aw+gap) if p else 0 if col==0 else aw+gap+(col-1)*(bw+gap)); y=ry+4+row*58; cc=55 if m else 63; cx=x+b/2
  f=P[j]; fy=y+(3 if press==j else -2 if hover==j else 0); active=j==2
  keys.append([N[j],x,y,b,cc])
  if j==0:
   if k==1:
    cut(x,y+2,b,cc-4,5,SMOKE,.81)
    tx=x+3+(4 if press==j else -1 if hover==j else 0); cap=26 if m else 47
    cut(x+3,y+5,cap,cc-10,4,'#095836');cut(tx,fy+2,cap,cc-12,4,f);R(tx+4,fy+4,cap-8,1,'#CEFFE1',.75)
    icon(0,tx+(cap-(17 if m else 24))/2,fy+(14 if m else 16),17 if m else 24,INK,f)
    if m:T(x+33,y+20,'CLICK FOR',10,WHITE,'l');T(x+33,y+37,'CASE-BUX',10,WHITE,'l')
    else:T(x+59,y+24,N[j],18,WHITE,'l');T(x+59,y+44,'+10 PER CLICK',10,'#D3F3DA','l','mono')
   elif k==0:
    cut(x+1,y+5,b-2,cc-6,6,'#095836');cut(x+1,fy+1,b-2,cc-9,6,f);R(x+8,fy+4,b-16,1,'#CEFFE1',.72)
    if m:icon(0,cx-9,fy+7,18,INK,f);T(cx,fy+36,'CLICK FOR BUX',11,INK)
    else:icon(0,x+13,fy+15,24,INK,f);T(x+44,fy+20,'CLICK FOR',15,INK,'l');T(x+44,fy+40,'CASE-BUX',18,INK,'l')
   else:
    tx=x+2; ty=fy+2; wd=b-6; ht=cc-11
    cut(tx,y+6,wd,cc-7,5,'#065236')
    G([(tx+4,ty),(tx+wd-4,ty),(tx+wd,ty+4),(tx+wd,ty+ht*.35),(tx+wd-5,ty+ht*.42),(tx+wd-5,ty+ht*.58),(tx+wd,ty+ht*.65),(tx+wd,ty+ht-4),(tx+wd-4,ty+ht),(tx,ty+ht),(tx,ty+4)],f)
    for e in range(3):R(tx+wd-10,ty+7+e*9,2,3,'#176646')
    if m:icon(0,cx-10,fy+6,16,INK,f);T(cx-3,fy+24,'CLICK FOR',8,INK);T(cx-3,fy+36,'CASE-BUX',11,INK)
    else:icon(0,tx+10,ty+12,24,INK,f);T(tx+43,ty+20,N[j],15,INK,'l');T(tx+43,ty+38,'+10 PER CLICK',10,INK,'l','mono')
   continue
  name=Q[j] if m else N[j]
  if k==0:
   iw=28 if m else 36; ih=24 if m else 32; iy=fy+4
   dim=tuple(math.floor(v*.49) for v in bytes.fromhex(f[1:])); low='#%02x%02x%02x'%dim
   cut(cx-iw/2,iy+3,iw,ih,4,low);cut(cx-iw/2,iy,iw,ih-1,4,f)
   size=17 if m else 22; icon(j,cx-size/2,iy+(3 if m else 4),size,INK,f)
   ly=y+cc-(22 if m else 23)
   cut(x+4,ly,b-8,20,3,SMOKE,.78)
   T(cx,ly+10,name,11 if m else 15)
   if active:R(cx-8,y+cc-2,16,2,f)
  elif k==1:
   top=fy+2; t=21 if m else 31
   cut(x+1,top,b-2,cc-7,5,SMOKE,.85 if active else .76);cut(x+3,top+4,t,cc-14,4,'#1D2631');cut(x+3,top+2,t,cc-16,4,f)
   size=15 if m else 21;icon(j,x+3+(t-size)/2,top+(13 if m else 15),size,INK,f)
   if m and (not p): name={'INVENTORY':'INV.','UPGRADES':'UPGR.'}.get(name,name)
   T(x+t+8,top+23 if m else top+26,name,12 if p else 11 if m else 17,WHITE,'l')
   if active:R(x+t+7,top+cc-10,b-t-12,2,f)
  else:
   top=fy+4
   if active or j==hover:cut(x+1,top,b-2,cc-11,4,'#294754',.50)
   if j%4!=0:R(x,top+10,1,cc-24,'#738798',.38)
   r=20 if m else 33;R(cx-r/2,top+1,r,3 if active else 2,f)
   if active:G([(cx-4,top+3),(cx+4,top+3),(cx,top+7)],f)
   if m:
    icon(j,cx-9,top+6,18,f,SMOKE);cut(x+4,y+cc-21,b-8,19,3,SMOKE,.78);T(cx,y+cc-12,name,11)
   else:
    cut(x+4,top+12,b-8,32,3,SMOKE,.78);icon(j,x+11,top+17,22,f,SMOKE);T(x+39,top+28,name,13 if j==6 else 15,WHITE,'l')
 wx=13 if p else rx; wy=84 if p else 47 if m else ry-55; ws=[110,101,69] if m else [142,130,90]; ht=42 if m else 45
 if k:cut(wx,wy,sum(ws),ht,5,SMOKE,shade)
 for j,(name,b,v) in enumerate(zip(['CASE-BUX','RAP VALUE','TIX'],ws,[f'{value:,}','24,680','36'])):
  f=Coins[j]; ax=wx+5
  if k==0:cut(wx,wy,b-3,ht,4,SMOKE,shade)
  cut(wx+21,wy+3,b-25,ht-6,3,SMOKE,.84)
  if k==1:R(wx+1,wy+8,2,ht-16,f)
  if j==0:icon(0,ax,wy+14-int(delta>0),15,f,SMOKE)
  if j==1:
   for i,vh in enumerate([7,12,18]):R(ax+i*5,wy+28-vh,3,vh,f)
  if j==2:G([(ax,wy+12),(ax+15,wy+12),(ax+15,wy+16),(ax+12,wy+19),(ax+15,wy+22),(ax+15,wy+26),(ax,wy+26),(ax,wy+22),(ax+3,wy+19),(ax,wy+16)],f)
  T(wx+27,wy+12,name,10 if m else 11,f,'l','cond')
  T(wx+b-9,wy+28,v,15 if m else 18,WHITE,'r','mono')
  if j==0 and delta:
   yy=wy-20-round(delta*7);cut(wx+b-43,yy,39,17,3,'#102C23',.94);T(wx+b-24,yy+8,'+10',11,'#8FFAB6','c','mono')
  wx+=b
 if menu>=.3:
  _,x,y,b,_=keys[2]; mw=176 if m else 193; mh=round((96 if m else 106)*menu); mx=min(w-mw-11,max(11,x+b/2-mw/2)); my=y-mh-9
  cut(mx,my,mw,mh,5,SMOKE,.91);R(mx+5,my,mw-10,2,P[2]);T(mx+13,my+16,'CASE SELECT',16,WHITE,'l')
  if mh>=52:icon(2,mx+13,my+33,18,P[2],SMOKE);T(mx+41,my+41,'Common',15,WHITE,'l')
  if mh>=77:T(mx+41,my+63,'Uncommon',14,WHITE,'l')
 return dict(name=titles[k],kind=k,w=w,h=h,items=s,keys=keys,shade=shade,size='Portrait' if p else 'Landscape' if m else 'Desktop')
SZ=[(1440,810),(390,844),(844,390)]
scenes=[scene(k,w,h) for k in range(3) for w,h in SZ]
(D/'Editable geometry.json').write_text(json.dumps(scenes,separators=(',',':')))
backdrops=[('Ridge','Open daylight'),('Moonhollow','Crystal glare'),('Reedglass','Underwater shadow')]
S=2
lc=[((v/255+.055)/1.055)**2.4 if v>10 else v/255/12.92 for v in range(256)]
def lum(p): return .2126*lc[p[0]]+.7152*lc[p[1]]+.0722*lc[p[2]]
def ratio(a,b):return (max(a,b)+.05)/(min(a,b)+.05)
bgc={}
def draw(s,key,verify=False):
 w,h=s['w'],s['h']; z=lambda x:round(S*x)
 if (key,w,h) not in bgc:
  bgc[key,w,h]=Image.new('RGB',(S*w,S*h),'white') if key=='White' else ImageOps.fit(Image.open(src/f'Release-{key}.jpg').convert('RGB'),(S*w,S*h),Image.Resampling.LANCZOS)
 im=bgc[key,w,h].copy(); cr={}
 for tag,*a in s['items']:
  di=ImageDraw.Draw(im)
  if tag=='r':
   x,y,b,c,co,op=a; x0,y0,x1,y1=z(x),z(y),z(x+b),z(y+c)
   if x1<=x0 or y1<=y0:continue
   if op>=1:di.rectangle((x0,y0,x1-1,y1-1),fill=co)
   else:im.paste(co,(x0,y0,x1,y1),Image.new('L',(x1-x0,y1-y0),round(255*op)))
  if tag=='p':
   pp,co,op=a; pts=[(z(x),z(y)) for x,y in pp]
   if op>=1:di.polygon(pts,fill=co)
   else:
    x0=min(x for x,y in pts);x1=max(x for x,y in pts)+1;y0=min(y for x,y in pts);y1=max(y for x,y in pts)+1
    mask=Image.new('L',(x1-x0,y1-y0));ImageDraw.Draw(mask).polygon([(x-x0,y-y0) for x,y in pts],fill=round(255*op));im.paste(co,(x0,y0,x1,y1),mask)
  if tag=='t':
   x,y,t,n,co,al,ft,tst=a; f=font(ft,z(n)); an={'c':'mm','l':'lm','r':'rm'}[al]
   if verify and tst:
    x0,y0,x1,y1=di.textbbox((z(x),z(y)),t,font=f,anchor=an); mask=Image.new('L',(max(1,x1-x0),max(1,y1-y0)))
    ImageDraw.Draw(mask).text((z(x)-x0,z(y)-y0),t,font=f,anchor=an,fill=255)
    a0=lum(tuple(bytes.fromhex(co[1:]))); rr=[ratio(a0,lum(px)) for q,px in zip(mask.getdata(),im.crop((x0,y0,x1,y1)).getdata()) if q>240]
    if rr:cr[t]=round(min(min(rr),cr.get(t,999)),2)
   di.text((z(x),z(y)),t,font=f,fill=co,anchor=an)
 return im.resize((w,h),Image.Resampling.LANCZOS),cr
def tx(im,x,y,value,n=16,c='#FBFAF7',ff='cond'):ImageDraw.Draw(im).text((x,y),value,font=font(ff,n),fill=c)
Panes=['#80EDD1','#FFE098','#A6D1FF']
data=[]; results={}
for light,_ in backdrops+[('White','white')]:
 for s in scenes:
  out,res=draw(s,light,True); data.append(dict(light=light,size=s['size'],name=s['name'],min=min(res.values()),ratios=res))
  if light!='White':
   results[light,s['size'],s['kind']]=out
   out.save(D/f"{s['kind']+1} {s['name']} - {s['size']} - {light}.jpg",quality=91,subsampling=0)
(D/'Contrast QA.json').write_text(json.dumps(data,indent=2))
for dev,cw,ch in [('Desktop',588,331),('Portrait',300,649),('Landscape',588,272)]:
 board=Image.new('RGB',(40+3*(cw+15),126+3*(ch+43)),'#111B27')
 tx(board,23,17,'CASE CLICKER / HUD CONCEPT STUDY',15,'#91C6D1','mono')
 tx(board,22,43,'Carbon Rail Hybrid  /  '+dev,36,ff='square')
 for j in range(3):
  x=23+j*(cw+15);tx(board,x,92,f"{'ABC'[j]}  {titles[j]}  /  {round(100*(1-alpha[j]))}% clear",21,Panes[j],'square')
 for l,(key,desc) in enumerate(backdrops):
  y=126+l*(ch+43)
  for j in range(3):board.paste(results[key,dev,j].resize((cw,ch),Image.Resampling.LANCZOS),(23+j*(cw+15),y))
  tx(board,23,y+ch+6,f'{key.upper()}  /  {desc}',16,'#CFDDEB')
 board.save(D/f'Carbon Rail Hybrid - {dev}.png',optimize=True)
if 'motion' in sys.argv:
 steps=[('Rest',{},430),('Hover',dict(hover=0),200),('Press',dict(press=0),65),('Credit',dict(delta=.2,value=10004),56),('Credit',dict(delta=.4,value=10007),56),('Credit',dict(delta=.6,value=10009),56),('Credit',dict(delta=.8,value=10010),125),('Rest',dict(value=10010),270),('Cases unfold',dict(value=10010,menu=.4,hover=2),65),('Cases unfold',dict(value=10010,menu=.75),65),('Cases open',dict(value=10010,menu=1),520),('Cases close',dict(value=10010,menu=.67),65),('Cases close',dict(value=10010,menu=.33),65),('Rest',dict(value=10010),460)]
 frames=[]
 for label,args,ms in steps:
  sheet=Image.new('RGB',(1050,545),'#111B27');tx(sheet,17,15,'CARBON RAIL  /  MOTION STUDY',18,'#8CE5C9','mono');tx(sheet,744,16,label.upper(),16,ff='mono')
  for k in range(3):
   tile=draw(scene(k,1440,810,**args),'Ridge')[0].crop((119,580,1321,803)).resize((867,161),Image.Resampling.LANCZOS)
   y=38+k*167; sheet.paste(tile,(173,y));tx(sheet,17,y+35,'ABC'[k],26,Panes[k],'mono');tx(sheet,17,y+69,titles[k],22,ff='square')
  frames.append(sheet.convert('P',palette=Image.Palette.ADAPTIVE,colors=128))
 frames[0].save(D/'Carbon Rail Hybrid - Motion.gif',save_all=True,append_images=frames[1:],duration=[a[2] for a in steps],disposal=2,optimize=True,loop=0)
print('minimum actual',min(x['min'] for x in data if x['light']!='White'),'minimum white',min(x['min'] for x in data if x['light']=='White'))
for item in data:
 if item['min']<4.5: print(item['name'],item['size'],item['light'],{k:v for k,v in item['ratios'].items() if v<4.5})

from html import escape
def svg(s):
 w,h=s['w'],s['h']; ss=[f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">']
 fam={'cond':'Avenir Next Condensed','latch':'DIN Condensed','square':'DIN Alternate','mono':'Menlo'}
 for tag,*a in s['items']:
  if tag=='r':
   x,y,b,c,color,alpha=a
   ss.append(f'<rect x="{x:.2f}" y="{y:.2f}" width="{b:.2f}" height="{c:.2f}" fill="{color}" fill-opacity="{alpha}"/>')
  if tag=='p':
   xy,color,alpha=a; points=' '.join(f'{x:.2f},{y:.2f}' for x,y in xy)
   ss.append(f'<polygon points="{points}" fill="{color}" fill-opacity="{alpha}"/>')
  if tag=='t':
   x,y,t,n,color,al,ff,_=a; al={'c':'middle','r':'end','l':'start'}[al]; font=fam[ff]
   ss.append(f'<text x="{x:.2f}" y="{y:.2f}" fill="{color}" font-family="{font},sans-serif" font-size="{n}" font-weight="bold" text-anchor="{al}" dominant-baseline="central">{escape(t)}</text>')
 return '\n'.join(ss+['</svg>'])
for s in scenes: (D/f"{s['name']} - {s['size']}.svg").write_text(svg(s))
zoom=Image.new('RGB',(1380,560),'#111B27')
tx(zoom,28,15,'CARBON RAIL / DESKTOP DETAIL AT NEAR-NATIVE SCALE',18,'#8CE5C9','mono')
for i, title in enumerate(titles):
 y=43+i*170
 tx(zoom,20,y+47,'ABC'[i],27,Panes[i],'mono');tx(zoom,20,y+78,title,21,ff='square')
 tile=results['Moonhollow','Desktop',i].crop((119,652,1321,805));zoom.paste(tile,(160,y))
zoom.save(D/'Carbon Rail Hybrid - Closeup.png',optimize=True)

