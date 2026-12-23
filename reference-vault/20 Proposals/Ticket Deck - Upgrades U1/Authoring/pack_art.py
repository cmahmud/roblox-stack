from pathlib import Path
from PIL import Image
from compression import zstd
import base64,hashlib,io,json
root=Path(__file__).resolve().parent/'art'
S=112
src=base64.b64decode(''.join(f.read_text() for f in sorted((root/'transport').glob('*.ascii'))),validate=True)
(root/'GPT Image - Upgrade art original.png').write_bytes(src)
sheet=Image.open(io.BytesIO(src)).convert('RGBA')
w,h=sheet.size
assert (w,h)==(1536,1024)
keys=('click','luck','speed','slots','multi')
W,H=3*(S+8),2*(S+8)
pack=Image.new('RGBA',(W,H))
rects=[]
ledger={}
for i,key in enumerate(keys):
 x,y=i%3,i//3
 sprite=sheet.crop((x*w//3,y*h//2,(x+1)*w//3,(y+1)*h//2))
 alpha=sprite.getchannel('A')
 bbox=alpha.point(lambda a:255 if a>=128 else 0).getbbox()
 assert bbox and bbox[2]-bbox[0]>200 and bbox[3]-bbox[1]>200
 sprite.putalpha(alpha.point(lambda a:max(0,min(255,round((a-45)*255/210)))))
 sprite=sprite.crop(tuple(i+( -11 if j<2 else 11) for j,i in enumerate(bbox)))
 sprite.thumbnail((S-4,S-4),Image.Resampling.LANCZOS)
 tile=Image.new('RGBA',(S,S));tile.paste(sprite,((S-sprite.width)//2,(S-sprite.height)//2))
 tile.save(root/(key+'.png'))
 X=x*(S+8)+4;Y=y*(S+8)+4
 pack.paste(tile,(X,Y));rects.append(f' ["{key}"]={{ {X},{Y},{S},{S} }},')
 ledger[key]=hashlib.sha256(tile.tobytes()).hexdigest()
assert len(set(ledger.values()))==5
original=hashlib.sha256(src).hexdigest()
raw=pack.tobytes()
digest=hashlib.sha256(raw).hexdigest()
payload=base64.b64encode(zstd.compress(raw,level=14)).decode()
(root/'atlas.png').write_bytes((lambda f:(pack.save(f,format='PNG'),f.getvalue())[1])(io.BytesIO()))
lines='\n'.join(' ['+'['+payload[i:i+8000]+']'+'],' for i in range(0,len(payload),8000))
head=f'local W,H={W},{H}\nlocal rects={{\n'+ '\n'.join(rects)+'\n}\nlocal encoded=table.concat({\n'+lines+'\n})\n'
tail=(root/'atlas_runtime.luau').read_text()
(root/'UpgradesArt.luau').write_text(head+tail)
(root/'ledger.json').write_text(json.dumps(dict(original=original,atlas=digest,tiles=ledger,dimensions=[W,H]),indent=2)+'\n')
print(original,digest,len(raw),len(payload))
