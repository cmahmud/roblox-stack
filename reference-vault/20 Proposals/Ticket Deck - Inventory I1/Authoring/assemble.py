from pathlib import Path
import hashlib,sys,zipfile,importlib.util,re,json
base=Path('/tmp/caseclicker-i1')
input=Path.home()/'ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Rivetline R8/Backups/Ticket Deck - Before Inventory I1.rbxlx'
orig=input.read_bytes()
sha=lambda b:hashlib.sha256(b).hexdigest()
assert sha(orig)=='26cc0c2d0558f0dc84d408a44914fc70fdc30bfd6b500b1df2b6e12e04f98bdb'
marker=b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'
i=orig.index(b'<![CDATA[',orig.index(marker))+9;j=orig.index(b']]>',i)
before=orig[i:j].decode();src=before
active=sys.argv[1:] or ['hud','cases','model','inventory']
patches={}
for key in active:
    p=base/(key+'.py')
    spec=importlib.util.spec_from_file_location('patch_'+key,p)
    m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
    next_=m.apply(src)
    assert next_!=src,key
    patches[key]=sha(p.read_bytes())
    src=next_
assert ']]>' not in src
bad=r'DataStoreService|:FireServer\(|:InvokeServer\(|:PromptPurchase\(|HttpService:RequestAsync'
assert not re.search(bad,src)
data=src.encode()
new=orig[:i]+data+orig[j:]
assert new[:i]+orig[i:j]+new[i+len(data):]==orig
out=base/'work';stem='Ticket Deck v4 - Inventory I1'
f=out/(stem+'.rbxlx')
f.write_bytes(new)
(out/'CaseClicker.I1.client.luau').write_text(src)
with zipfile.ZipFile(out/(stem+'.zip'),'w',zipfile.ZIP_DEFLATED,compresslevel=7) as z:z.write(f,f.name)
with zipfile.ZipFile(out/(stem+'.zip')) as z:assert z.read(f.name)==new
r=dict(backup=sha(orig),place=sha(new),zip=sha((out/(stem+'.zip')).read_bytes()),patches=patches,changed_xml_sources=1)
(out/'assembly.json').write_text(json.dumps(r,indent=2))
print(json.dumps(r,indent=2))

