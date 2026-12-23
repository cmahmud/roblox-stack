#!/opt/homebrew/bin/python3
"""Encode original local Shop S2 art without retouching or asset uploads.
Usage: python3 -B build_atlas.py [input] [destination]
Input path: directory containing key.png files OR directory containing tiles.json
{
 "skip": {"path": "skip.rgba", "width": 180, "height": 124},
 "vip": {"parts": ["vip-part00.bin", ...], "codec":"rle", "width":128, "height":128},
 "radio": {"path":"radio.png"}, ...
}
Alternatively a manifest {"keys":[...], "width":96, "height":96, "cols":4,
"codec":"rgba","path":"sheet.rgba"} describes packed row-major tiles (width/height
are per tile). Use cols=1 for a stream of consecutive RGBA sprites.
"""
import base64, json, sys, re, hashlib
from compression import zstd
from pathlib import Path
from PIL import Image
ROOT=Path(__file__).resolve().parent
PRODUCTS="skip unobtainables vip double radio tag luck15 luck30 bux19 bux49 bux99 bux249 bux499".split()
ALL=PRODUCTS+"redeem gift owned".split()
GUTTER=4
def sha(src): return hashlib.sha256(src).hexdigest()
def require(cond,reason):
    if not cond: raise ValueError(reason)
def unrle(b,n):
    out=bytearray(); pos=0
    while pos<len(b):
        a=b[pos];pos+=1
        if a:
            require(pos+3<=len(b),"truncated RLE color")
            out+=b[pos:pos+3];out.append(a);pos+=3
        else:
            require(pos<len(b),"truncated RLE span")
            out+=bytes((b[pos]+1)*4);pos+=1
        require(len(out)<=n,"RLE overflow")
    require(len(out)==n,"RLE did not fill assigned rectangle")
    return bytes(out)
def readraw(folder,entry,w,h):
    files=entry["parts"] if "parts" in entry else [entry["path"]]
    require(len(set(files))==len(files),"duplicate file chunks")
    paths=[(folder/f).resolve(strict=True) for f in files]
    require(all(f.is_relative_to(folder) for f in paths),"input files must be under raw folder")
    codec=entry.get("codec","png" if paths[0].suffix.lower()==".png" else "rgba")
    if codec=="png":
        require(len(paths)==1,"one PNG per entry")
        with Image.open(paths[0]) as im:
            require(im.width<=1024 and im.height<=1024,"oversize image")
            require(not w or w==im.width,"wrong PNG width")
            require(not h or h==im.height,"wrong PNG height")
            w,h=im.size
            b=im.convert("RGBA").tobytes()  # read channels only
    else:
        require(isinstance(w,int) and isinstance(h,int) and 0<w<=1024 and 0<h<=16384 and w*h<=16*1024*1024,"bad input size")
        b=b''.join(p.read_bytes() for p in paths)
        if codec=="rle": b=unrle(b,4*w*h)
        else: require(codec=="rgba","unknown codec")
    require(len(b)==4*w*h and (not entry.get("sha256") or sha(b)==entry["sha256"]),"size or SHA-256 mismatch")
    return w,h,b
def extract(b,sw,x,y,w,h):
    return b''.join(b[4*(row*sw+x):4*(row*sw+x+w)] for row in range(y,y+h))
def unpack(folder):
    tiles=folder/"tiles.json"
    manifest=json.loads(tiles.read_text()) if tiles.exists() else {k:dict(path=k+".png") for k in ALL if (folder/(k+".png")).is_file()}
    if "keys" in manifest:
        keys=manifest["keys"]; w=manifest["width"]; h=manifest["height"]; cols=manifest.get("cols",1)
        require(len(set(keys))==len(keys),"duplicate key")
        W,H,b=readraw(folder,manifest,w*cols,h*((len(keys)+cols-1)//cols))
        items={key:(w,h,extract(b,W,(i%cols)*w,(i//cols)*h,w,h)) for i,key in enumerate(keys)}
    else:
        items={key:readraw(folder,m,m.get("width"),m.get("height")) for key,m in manifest.items()}
    require(set(PRODUCTS)<=items.keys()<=set(ALL),"missing products or unexpected keys: "+str(set(PRODUCTS)-items.keys())+" / "+str(items.keys()-set(ALL)))
    return {k:items[k] for k in ALL if k in items}
def pack(items):
    # Preserve every pixel; transparent guard bands prevent neighbor bleed.
    shelves=[]
    for cols in range(1,len(items)+1):
        rects={};width,height=0,0
        for i,(k,(w,h,_)) in enumerate(items.items()):
            if not i%cols: x=0;y=height
            rects[k]=(x+GUTTER,y+GUTTER,w,h)
            x+=w+2*GUTTER
            width=max(width,x);height=max(height,y+h+2*GUTTER)
        if width<=1024 and height<=1024:
            shelves.append((width*height+3*(width-height)**2//8,width,height,rects))
    require(shelves,"packed atlas exceeds EditableImage budget")
    _,W,H,rects=min(shelves,key=lambda p:p[:3])
    packed=bytearray(W*H*4); hashes=set(); metadata={}
    for k,(x,y,w,h) in rects.items():
        b=items[k][2]
        require(len(b)==w*h*4 and w>=16 and h>=16,k+" dimensions")
        alpha=b[3::4]
        opaque=sum(a>127 for a in alpha)
        require(opaque>=w*h*.02,k+" too few visible pixels")
        require(sha(b) not in hashes,k+" duplicate pixel data")
        hashes.add(sha(b))
        for i in range(h):
            p=4*((y+i)*W+x)
            packed[p:p+4*w]=b[i*4*w:(i+1)*4*w]
        metadata[k]=dict(rect=[x,y,w,h],sha256=sha(b),solid_pixels=opaque,coverage=round(opaque/(w*h),4))
    return W,H,bytes(packed),metadata
def verify(text,W,H,items):
    packed=''.join(re.findall(r'^\s*\[\[([a-zA-Z0-9+/=]+)\]\],$',text,re.M))
    raw=zstd.decompress(base64.b64decode(packed,validate=True))
    require(len(raw)==W*H*4 and 'local digest="'+sha(raw)+'"' in text,"atlas payload mismatch")
    require(f'local W,H={W},{H}' in text and "]]>" not in text,"size or CDATA break")
    rects=re.findall(r'^\s*(\w+)=\{(\d+),(\d+),(\d+),(\d+)\},$',text,re.M)
    require([k for k,*coords in rects]==list(items),"bad rect registry")
    bounds=[]
    for k,*coords in rects:
        x,y,w,h=map(int,coords)
        require(x>=GUTTER and y>=GUTTER and x+w+GUTTER<=W and y+h+GUTTER<=H,k+" out of bounds")
        for X,Y,R,B in bounds:
            require(x+w+2*GUTTER<=X or y+h+2*GUTTER<=Y or x>=R+2*GUTTER or y>=B+2*GUTTER,k+" overlap")
        bounds.append((x,y,x+w,y+h))
        require((w,h,extract(raw,W,x,y,w,h))==items[k],k+" round trip")
    return len(rects)
def build(folder,dest):
    items=unpack(folder)
    W,H,raw,metadata=pack(items)
    encoded=zstd.compress(raw,level=16)
    payload=base64.b64encode(encoded).decode("ascii")
    parts=[payload[i:i+16384] for i in range(0,len(payload),16384)]
    src=(ROOT/"ShopArt.template.luau").read_text()
    args=dict(FALLBACK=(ROOT/"ShopArt.fallback.luau").read_text(),W=W,H=H,SHA=sha(raw),
        CATALOG=",".join(json.dumps(k) for k in items),RECTS='\n'.join('    '+k+'={'+','.join(str(n) for n in v['rect'])+'},' for k,v in metadata.items()),
        CHUNKS='\n'.join("            [["+p+"]]," for p in parts))
    for k,v in args.items():
        require(src.count("__"+k+"__")==1,"template token "+k)
        src=src.replace("__"+k+"__",str(v))
    checked=verify(src,W,H,items)
    qa=dict(dimensions=[W,H],rgba_sha256=sha(raw),module_sha256=sha(src.encode()),module_bytes=len(src.encode()),
        texture_bytes=len(raw),zstd_bytes=len(encoded),gutter=GUTTER,base64_chunks=len(parts),
        products=len(PRODUCTS),distinct_rects_verified=checked,icons=metadata)
    dest.mkdir(parents=True,exist_ok=True)
    (dest/'ShopArt.luau').write_text(src)
    (dest/'atlas.json').write_text(json.dumps(qa,indent=2)+'\n')
    # A lossless PNG serialization of packed texture bytes for asset inspection.
    Image.frombytes("RGBA",(W,H),raw).save(dest/"atlas.png")
    with Image.open(dest/"atlas.png") as im: require(im.tobytes()==raw,"PNG serialization")
    print(json.dumps({k:v for k,v in qa.items() if k!="icons"},indent=2))
if __name__=="__main__":
    build(Path(sys.argv[1]).resolve() if len(sys.argv)>1 else ROOT/"input",
          Path(sys.argv[2]).resolve() if len(sys.argv)>2 else ROOT)
