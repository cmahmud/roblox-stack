from PIL import Image,ImageDraw,ImageFont,ImageOps
from pathlib import Path
from itertools import combinations
import json,random
P=Path('.');(P/'Icons').mkdir(exist_ok=True)
names=['Common','Uncommon','Rare','Epic','Legendary','Mythical','Ultimate']
labels=['Skid Tote','Stack Tower','Rescue Wedge','Arc Carrier','Bullion Safe','Octant Canister','Signal Strongbox']
B=Image.new('RGB',(1900,1160),'#ebe3cf');d=ImageDraw.Draw(B)
fonts=Path('/System/Library/Fonts/Supplemental')
def T(x,y,s,z=24,fg='#242f35',b=False):
 f='Georgia Bold.ttf' if z>42 else ('Arial Bold.ttf' if b else 'Arial.ttf');d.text((x,y),s,fill=fg,font=ImageFont.truetype(str(fonts/f),z))
def paste(o,im,x,y):
 o.paste(im,(x,y),im.getchannel('A'))
def icon(img,w,h):
 # Use the same framed image and relative camera construction for both view sizes.
 # Alpha-free renderer noise under 10/255 does not count as geometry.
 # One common crop was chosen from the maximum physical envelope, preserving relative visual mass.
 # Center both sizes on the same photograph coordinate under fixed focal scale.
 crop=(81,83,719,567); cut=img.crop(crop)
 cut.thumbnail((w-4,h-4),Image.Resampling.LANCZOS)
 out=Image.new('RGBA',(w,h),(0,0,0,0));out.alpha_composite(cut,((w-cut.width)//2,(h-cut.height)//2))
 return out
def gray(img):
 g=ImageOps.grayscale(img.convert('RGB'));out=Image.merge('RGBA',(g,g,g,img.getchannel('A')));return out
stats=[]
T(53,36,'CASE CLICKER / PARALLEL CHECKPOINT 01 / CASES',20,'#8b4732',True)
T(50,74,'Seven cases, seven constructions',55,b=True)
T(54,150,'Original Blender geometry • equal presentation and separate native-size tests • no Studio integration',23)
imgs={}
for i,n in enumerate(names):
 imgs[n]=Image.open(f'Case {n}.png').convert('RGBA')
 assert imgs[n].getchannel('A').getbbox()
 x=53+(i%4)*450;y=226+(i//4)*388
 d.rectangle((x,y,x+423,y+358),fill='#263741')
 T(x+14,y+11,n.upper(),19,'#ebd39b',True)
 T(x+14,y+302,labels[i],32,'#f5ead1',True)
 a=imgs[n].copy()
 a.thumbnail((417,295),Image.Resampling.LANCZOS)
 paste(B,a,x+(423-a.width)//2,y+39)
 for sz in [(40,32),(64,52)]:
  o=icon(imgs[n],*sz);o.save(f'Icons/{n} {sz[0]}x{sz[1]}.png')
  gg=gray(o);gg.save(f'Icons/{n} {sz[0]}x{sz[1]} gray.png')
 icon40=Image.open(f'Icons/{n} 40x32.png');icon64=Image.open(f'Icons/{n} 64x52.png')
 paste(B,icon40,x+320,y+10);paste(B,icon64,x+350,y+11)
 # report native silhouette overlap as a red-team indicator, never as human-recognition proof
for w,h in [(40,32),(64,52)]:
 sets={}
 for n in names:
  a=Image.open(f'Icons/{n} {w}x{h}.png').getchannel('A')
  sets[n]={i for i,p in enumerate(a.getdata()) if p>=128}
 ranked=sorted([(len(sets[a]&sets[b])/len(sets[a]|sets[b]),a,b) for a,b in combinations(names,2)],reverse=True)
 print(w,h,ranked[:4]);stats.append(dict(width=w,height=h,largestPairs=ranked[:7]))
(P/'Icon silhouette audit.json').write_text(json.dumps(stats,indent=2))
T(1407,630,'Review holds',31,b=True)
T(1409,691,'These are design candidates.',24,b=True)
T(1409,735,'Not shipped Roblox meshes;',21)
T(1409,764,'no final material or tier lock.',21)
T(1409,819,'Native icon grids included.',21)
T(1409,848,'Grayscale removes color cues.',21)
T(55,1080,'Side-by-side studies show real 3D renders. Fine engraved marks are not used as icon identifiers.',21)
B.save('Seven Cases - Construction Review.jpg',quality=94)
for w,h in [(40,32),(64,52)]:
 rng=random.Random(7591); rnd=names[:];rng.shuffle(rnd)
 G=Image.new('RGB',(2*70+7*110,440),'#26343c');gd=ImageDraw.Draw(G)
 gd.text((30,23),f'NATIVE {w}×{h}  /  GRAYSCALE RECOGNITION',fill='#f7e1b1',font=ImageFont.truetype(str(fonts/'Arial Bold.ttf'),26))
 gd.text((31,64),'Rows: exactly 1×, then 2× nearest-neighbor. Labels intentionally withheld.',fill='white',font=ImageFont.truetype(str(fonts/'Arial.ttf'),16))
 for i,n in enumerate(rnd):
  a=Image.open(f'Icons/{n} {w}x{h} gray.png').convert('RGBA')
  x=68+i*110
  paste(G,a,x,131);paste(G,a.resize((w*2,h*2),Image.Resampling.NEAREST),x-12,229)
  gd.text((x+12,376),str(i+1),fill='#efdec3',font=ImageFont.truetype(str(fonts/'Arial Bold.ttf'),22))
 G.save(f'Icons - {w}x{h} grayscale review.png')
(P/'Blind grid key.json').write_text(json.dumps(dict((str(i+1),n) for i,n in enumerate(rnd)),indent=2))
