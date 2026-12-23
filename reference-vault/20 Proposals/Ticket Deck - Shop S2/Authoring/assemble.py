#!/opt/homebrew/bin/python3
from pathlib import Path
import hashlib,importlib.util,json,re,os,zipfile
D=Path(__file__).resolve().parent
S=D.parent/'caseclicker-s1'
base=Path.home()/'ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Shop S1/Backups/Ticket Deck - Before Shop S2.rbxlx'
sha=lambda b:hashlib.sha256(b).hexdigest()
orig=base.read_bytes()
assert sha(orig)=='60197f16eb1039d3d7ad56d1f501a6edc196b4ff0e89470304b19b0dc95f0c42'
marker=b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'
i=orig.index(b'<![CDATA[',orig.index(marker))+9
j=orig.index(b']]>',i)
src=orig[i:j].decode()
assert sha(src.encode())=='f3441c8c9672cf4b76ee95ba7982d486540bc9bd22264f228ec0d9498b45141d'
view=(S/'ui/ShopView.luau').read_text()
art1=(S/'hybrid/ShopArt.luau').read_text()
assert sha(view.encode())=='c9dea64df8010a332de25f342c6109fe0749b8ac7ba834bae596680fea7d2f67'
assert sha(art1.encode())=='e4e1e9379b9f7b16b86f9dc304a76df49aa55ea043efefb4f43b2cfdcc751aac'
assert src.count(view)==1 and src.count(art1)==1
parts={}
provisional=os.getenv('S2_PREVIEW')=='1'
def apply(key,txt):
    p=D/key/'patch.py'
    if not p.exists() and provisional:
        return txt
    sp=importlib.util.spec_from_file_location('patch_'+key,p)
    mod=importlib.util.module_from_spec(sp);sp.loader.exec_module(mod)
    next_=mod.apply(txt)
    assert next_!=txt,p
    parts[key]=sha(p.read_bytes())
    return next_
view2=apply('tag',apply('view',view))
artp=D/'art/ShopArt.luau'
art2=artp.read_text() if artp.exists() or not provisional else art1
parts['art']=sha(art2.encode())
src=src.replace(view,view2).replace(art1,art2)
src=apply('cases',src)
src=apply('hud',src)
hook='local component=installShopS1(ctx,ShopModel,ShopArt)'
assert src.count(hook)==1
src=src.replace(hook,'if ShopArt.observe then ShopArt.observe(sf) end\n'+hook)
marker2='sf:SetAttribute("ShopS1MockOnly",true)'
assert src.count(marker2)==1
src=src.replace(marker2,marker2+'\nsf:SetAttribute("ShopS2MockOnly",true)')
assert ']]>' not in src and not re.search(r'MarketplaceService|CommerceService|DataStoreService|:FireServer\s*\(|:InvokeServer\s*\(|:Prompt\w*Purchase\s*\(|:RequestAsync\s*\(|:PostAsync\s*\(|:GetAsync\s*\(|InsertService|TeleportService|loadstring\s*\(',src)
data=src.encode();new=orig[:i]+data+orig[j:]
assert new[:i]+orig[i:j]+new[i+len(data):]==orig
stem='Ticket Deck v4 - Shop S2'+(' Intake' if provisional else '')
d=D/('intake' if provisional else 'work')
d.mkdir(exist_ok=True)
place=d/(stem+'.rbxlx');place.write_bytes(new)
(d/'CaseClicker.S2.client.luau').write_bytes(data)
with zipfile.ZipFile(d/(stem+'.zip'),'w',zipfile.ZIP_DEFLATED,compresslevel=7) as z:z.write(place,place.name)
with zipfile.ZipFile(d/(stem+'.zip')) as z:assert z.read(place.name)==new
report=dict(backup=sha(orig),place=sha(new),zip=sha((d/(stem+'.zip')).read_bytes()),client=sha(data),sources=parts,changed_xml_sources=1,mock_only=True,provisional=provisional)
(d/'assembly.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
