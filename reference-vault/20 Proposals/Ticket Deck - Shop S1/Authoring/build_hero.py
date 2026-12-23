#!/opt/homebrew/bin/python3
from pathlib import Path
from hashlib import sha256
from PIL import Image
from compression import zstd
import base64,json
D=Path(__file__).resolve().parent
P=D/'hybrid'
P.mkdir(exist_ok=True)
src=(D/'fallback/ShopArt.luau').read_text()
parts=sorted(D.glob('hero-part*.bin'))
assert len(parts)==7
b=b''.join(x.read_bytes() for x in parts)
assert len(b)==72436
w,h=180,124
pix=bytearray();i=0
while i<len(b):
 a=b[i];i+=1
 if a:
  pix.extend([*b[i:i+3],a]);i+=3
 else:
  pix.extend(b'\0\0\0\0'*(b[i]+1));i+=1
assert len(pix)==w*h*4 and any(pix[3::4])
raw=bytes(pix)
hero=Image.frombytes("RGBA",(w,h),raw)
hero.save(P/'Skip Animation - generated art.png')
enc=zstd.compress(raw,level=14)
assert zstd.decompress(enc)==raw
blob=base64.b64encode(enc).decode()
text='local fallback=(function()\n'+src+'\nend)()\n'+r'''
local asset
local failed=false
local function image()
 if asset or failed then return asset end
 local ok,value=pcall(function()
  local enc=game:GetService("EncodingService")
  local raw=enc:DecompressBuffer(enc:Base64Decode(buffer.fromstring([[BLOB]])),Enum.CompressionAlgorithm.Zstd)
  assert(buffer.len(raw)==BYTES)
  local a=assert(game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(WIDTH,HEIGHT)}))
  a:WritePixelsBuffer(Vector2.zero,Vector2.new(WIDTH,HEIGHT),raw)
  return a
 end)
 if ok then asset=value else failed=true end
 return asset
end
local shop={}
function shop.mount(host,key,z)
 if key=="skip" and image() then
  local a=Instance.new("ImageLabel")
  a.Name="GeneratedSkipArt"
  a.BackgroundTransparency=1
  a.Size=UDim2.fromScale(1,1)
  a.ScaleType=Enum.ScaleType.Fit
  a.ZIndex=z or host.ZIndex
  a.ImageContent=Content.fromObject(asset)
  a.Parent=host
  return a
 end
 return fallback.mount(host,key,z)
end
return table.freeze(shop)
'''.replace('BLOB',blob).replace('BYTES',str(len(raw))).replace('WIDTH',str(w)).replace('HEIGHT',str(h))
(P/'ShopArt.luau').write_text(text)
print(json.dumps({'scope':'Generated Skip, original native art elsewhere', 'dimensions':[w,h],'rgba_sha256':sha256(raw).hexdigest(),'bytes':len(raw),'packed':len(enc)}))
