from pathlib import Path
import sys, hashlib, json, math, zipfile, uuid
p=Path(__file__).resolve().parent
b=(p/'cases-review-unmodified.rbxlx').read_bytes()
digest=lambda x:hashlib.sha256(x).hexdigest()
assert digest(b)=='1cc80d6ad277060b1fa8d79ed4b70cd95fcb21afa82415e44b5aaba1482431f2'
k=b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'
i=b.index(b'<![CDATA[', b.index(k))+9
j=b.index(b']]>',i)
orig=b[i:j].decode()
assert orig.count('local function mountMockCases()')==1
prefix=orig.split('local function mountMockCases()')[0]
prefix=prefix.replace('UIS.TouchEnabled or (not portrait and h<590 and w<1120)','UIS.TouchEnabled or (not surface.active and not portrait and h<590 and w<1120)')
footer='''\nend
mountMockCases()
layout()
sf:SetAttribute("Ready",true)
'''
backup=b'<Properties>'
endLocal=b.index(b'</Item>',j)
def lua(x):
    if isinstance(x,(list,tuple)): return '{'+','.join(map(lua,x))+'}'
    if isinstance(x,dict): return '{'+','.join('['+lua(k)+']='+lua(v) for k,v in x.items())+'}'
    if isinstance(x,str): return json.dumps(x,ensure_ascii=False)
    if isinstance(x,bool): return str(x).lower()
    if isinstance(x,(int,float)):
        assert math.isfinite(x)
        return str(x) if isinstance(x,int) else ('%.5f' % x).rstrip('0').rstrip('.')
    if x is None: return 'nil'
    raise TypeError(x)
materials=("Metal","Steel","Aluminum","Aluminium","Brass","Gold","Iron","Silver","DiamondPlate","Nickel")
def prep(t):
    # Batch by movement and finish. One mesh can carry multiple face colors.
    d={}
    for part in t["caseParts"]:
        k=part["group"]
        assert k in ("base","lid","latch1","latch2")
        vertices=part["vertices"];faces=part["triangles"]
        if vertices and isinstance(vertices[0],list):vertices=[x for a in vertices for x in a]
        if faces and isinstance(faces[0],list):faces=[x for a in faces for x in a]
        col=part["color"][:3];assert len(col)==3 and all(0<=v<=255 for v in col)
        assert len(vertices)%3==0 and len(faces)%3==0 and len(vertices)>8 and len(faces)>2
        assert min(faces)>=1 and max(faces)<=len(vertices)//3
        metal=any(a.lower() in part["material"].lower() for a in materials)
        key=k+('.metal' if metal else '.paint')
        bucket=d.setdefault(key,{"v":[],"f":[],"c":[],"k":k,"metal":metal})
        offset=len(bucket["v"])//3;assert len(bucket["f"])//3+len(faces)//3<=20000
        # Keep one coloring range per source material, not repeated on every vertex.
        bucket["c"].append(col+[len(faces)//3]);bucket["v"]+=vertices;bucket["f"]+=[v+offset for v in faces]
    assert any(k.startswith('base.') for k in d) and any(k.startswith('lid.') for k in d)
    core={k:t[k] for k in ('width','height','depth','lidPivot','min','max')}
    core["latchPivots"]=t.get("latchPivots",{})
    core["latchAxes"]=t.get("latchAxes",{})
    core["latchDegrees"]=t.get("latchDegrees",{})
    core["groups"]=list(d.values())
    boxes={}
    for g in core["groups"]:
        bounds_low,bounds_high=boxes.setdefault(g["k"],([math.inf]*3,[-math.inf]*3))
        for i in range(3):
            values=g["v"][i::3]
            bounds_low[i]=min(bounds_low[i], min(values))
            bounds_high[i]=max(bounds_high[i], max(values))
    core["groupBounds"]=boxes
    return core
def module(name,src):
    assert ']]>' not in src
    h=uuid.uuid5(uuid.NAMESPACE_DNS,"case-industrial-"+name).hex
    return ('<Item class="ModuleScript" referent="RBX'+h+'"><Properties><string name="Name">'+name+'</string><ProtectedString name="Source"><![CDATA['+src+']]></ProtectedString></Properties></Item>').encode()
mods=[]
mode='Geometry fallback'
if len(sys.argv)>1 and sys.argv[1]!='-':
    t=json.loads(Path(sys.argv[1]).read_text())
    if isinstance(t,dict): t=t.get('tiers') or t.get('cases')
    assert len(t)==7
    stats={}
    for n,x in enumerate(t,1):
        d=prep(x)
        stats[str(n)]={g["k"]+str(g["metal"]):[len(g["v"])//3,len(g["f"])//3] for g in d["groups"]}
        # Split dense vertex arrays across sibling modules as needed, not the controller.
        mods+=[module('IndustrialMesh'+str(n),"return "+lua(d))]

    icons=Path(sys.argv[1]).parent/"icons/64x52"
    if icons.is_dir():
        import PIL.Image
        for n,image in enumerate(sorted(icons.glob("*.png")),1):
            im=PIL.Image.open(image).convert("RGBA")
            assert im.size==(64,52) and im.getchannel("A").getextrema()==(0,255)
            binstr=''.join(chr(92)+str(v).zfill(3) for v in im.tobytes())
            mods+=[module("IndustrialIcon"+str(n),'return "'+binstr+'"')]
        assert n==7
    (p/'embedded-geometry.json').write_text(json.dumps(stats,indent=2))
    mode='Embedded local geometry + fallback'
def source(file):return (p/file).read_text()
surface=source("Register.luau")
art=source("IndustrialArt.luau")
motion=Path(sys.argv[2]).read_text() if len(sys.argv)>2 and sys.argv[2]!='-' else source("MotionFallback.luau")
src=prefix+'local function mountMockCases()\n'+surface.replace('-- INDUSTRIAL_FALLBACK',source("FallbackArt.luau")).replace('-- INDUSTRIAL_ART',art).replace('-- INDUSTRIAL_MOTION','local OpeningMotion=(function()\n'+motion+'\nend)()').replace('-- INDUSTRIAL_STAGE',source("Stage.luau"))+footer
assert ']]>' not in src
added=b''.join(mods)
rb=b[:i]+src.encode()+b[j:endLocal]+added+b[endLocal:]
assert rb[:i]+orig.encode()+rb[i+len(src.encode()):endLocal+(len(src.encode())-(j-i))]+rb[endLocal+(len(src.encode())-(j-i))+len(added):]==b
name='Ticket Deck v4 - Industrial Cases'
tag=sys.argv[3] if len(sys.argv)>3 else '- preview'
if tag: name+=' '+tag
f=p/(name+'.rbxlx')
f.write_bytes(rb)
(p/'Industrial.Cases.client.luau').write_text(src)
with zipfile.ZipFile(p/(name+'.zip'),'w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:z.write(f,f.name)
with zipfile.ZipFile(p/(name+'.zip')) as z:assert z.read(f.name)==rb
print(mode,'Modules',len(mods),'Place SHA-256',digest(rb),'Source bytes',len(src.encode()),'File',f)

