from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
dst=Path('renders/Compare');dst.mkdir(exist_ok=True)
thumb=Image.new('RGB',(960,((len(list(Path('renders').glob('*.png')))+2)//3)*200),'#19252d')
for i,p in enumerate(sorted(Path('renders').glob('*.png'))):
 if 'Car' in p.name:continue
 out=Image.new('RGB',(1800,584),'#16232e')
 for j,path in enumerate([Path('source/Before'+p.name) if p.stem.startswith('Mill') else Path('r1')/p,p]):
  im=Image.open(path).convert('RGB');im.thumbnail((900,540));out.paste(im,(j*900+(900-im.width)//2,44+(540-im.height)//2))
  ImageDraw.Draw(out).text((14+900*j,10),['01    ORIGINAL','02    REVISED'][j]+'     /     '+p.stem,fill='#ffdfa2',font=ImageFont.truetype('/System/Library/Fonts/Helvetica.ttc',20))
 out.save(dst/(p.stem+'.jpg'),quality=94)
 im.thumbnail((320,198));thumb.paste(im,(i%3*320,i//3*200))
thumb.save('source/sheet.jpg',quality=90)
