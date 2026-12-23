import hashlib, importlib.util, json, re, sys, zipfile, os
from pathlib import Path
base=Path(__file__).resolve().parent
backup=Path.home()/'ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Inventory I2/Backups/Ticket Deck - Before Inventory I3.rbxlx'
sha=lambda b:hashlib.sha256(b).hexdigest()
orig=backup.read_bytes()
assert sha(orig)=='3bee5a4e809aefa9bccb11885cee683f12b9fa15cf493f92ec29e8680ff8db4e'
marker=b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'
i=orig.index(b'<![CDATA[',orig.index(marker))+9
j=orig.index(b']]>',i)
src=orig[i:j].decode()
assert sha(src.encode())=='15c59495de6c09022e1d82f51211bda5476cf471772c00ab8170d36aad7d59e7'
active=sys.argv[1:] or ['overlay/overlay.py','chrome/chrome.py']
patches={}
for arg in active:
    p=base/arg
    spec=importlib.util.spec_from_file_location('patch_'+p.stem,p)
    m=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    next_=m.apply(src)
    assert next_!=src,p
    src=next_
    patches[arg]=sha(p.read_bytes())
assert ']]>' not in src
assert not re.search(r'DataStoreService|:FireServer\(|:InvokeServer\(|:PromptPurchase\(|HttpService:RequestAsync|InsertService',src)
data=src.encode()
new=orig[:i]+data+orig[j:]
assert new[:i]+orig[i:j]+new[i+len(data):]==orig
tag=os.environ.get('I3_STAGE','')
out=base/'work'
stem='Ticket Deck v4 - Inventory I3'+tag
f=out/(stem+'.rbxlx')
f.write_bytes(new)
(out/('CaseClicker.I3'+tag+'.client.luau')).write_text(src)
with zipfile.ZipFile(out/(stem+'.zip'),'w',zipfile.ZIP_DEFLATED,compresslevel=7) as z:
    z.write(f,f.name)
with zipfile.ZipFile(out/(stem+'.zip')) as z:assert z.read(f.name)==new
result=dict(backup=sha(orig),place=sha(new),zip=sha((out/(stem+'.zip')).read_bytes()),client=sha(data),patches=patches,changed_xml_sources=1)
(out/('assembly'+tag+'.json')).write_text(json.dumps(result,indent=2))
print(json.dumps(result,indent=2))
