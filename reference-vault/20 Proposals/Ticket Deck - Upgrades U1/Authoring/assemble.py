from pathlib import Path
import sys, hashlib, zipfile, re, json, importlib.util
D=Path(__file__).resolve().parent
srcdir=Path.home()/'ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Shop S2'
original=srcdir/'Ticket Deck v4 - Shop S2.rbxlx'
backup=srcdir/'Backups/Ticket Deck - Before Upgrades U1.rbxlx'
sha=lambda b:hashlib.sha256(b).hexdigest()
orig=backup.read_bytes()
assert orig==original.read_bytes() and sha(orig)=='af648a7326445bc9955aa7f30f1df3baf50888dc3da82b5bd8d61e7a32396378'
i=orig.index(b'<![CDATA[',orig.index(b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'))+9
j=orig.index(b']]>',i)
s=orig[i:j].decode()
assert sha(s.encode())=='e8d3256993b4631660d3c4a271d9f66b30ea29f041f4edd9861f6a2ca17124d6'
def inject(a,b,n=1):
 global s
 assert s.count(a)==n,(a,s.count(a),n)
 s=s.replace(a,b)
path=D/'dock/patch_dock.py'
spec=importlib.util.spec_from_file_location('dock',path);dock=importlib.util.module_from_spec(spec);spec.loader.exec_module(dock)
s=dock.patch_dock(s)
inject('local shopSurface={active=false,narrow=false,walletBottom=0}', 'local shopSurface={active=false,narrow=false,walletBottom=0}\nlocal upgrade={active=false,narrow=false,walletBottom=0}')
inject('or before==5 and shopSurface','or before==5 and shopSurface or before==8 and upgrade')
inject('or selected==5 and shopSurface','or selected==5 and shopSurface or selected==8 and upgrade')
inject('or shopSurface.active and shopSurface','or shopSurface.active and shopSurface or upgrade.active and upgrade',2)
inject('shopSurface.walletBottom=surface.walletBottom','shopSurface.walletBottom=surface.walletBottom\n\tupgrade.walletBottom=surface.walletBottom')
inject('if surface.active or inventorySurface.active or shopSurface.active then','if surface.active or inventorySurface.active or shopSurface.active or upgrade.active then')
inject('local add=math.min(10,MAX-balance)','local add=math.min(upgrade.model and upgrade.model:quote("click").value or 10,MAX-balance)')
inject('quantity=chain and (quantity%3+1) or 1','quantity=upgrade.model and upgrade.model:quote("multi").value or 1')
inject('local ticks=math.clamp(math.floor(config.ticks or 16),1,64)','local ticks=math.clamp(math.floor(config.ticks or 16),1,64)\n\tlocal speed=math.clamp(config.speed or 1,1,1.15)')
inject('elapsed+=math.max(0,dt)','elapsed+=math.max(0,dt)*(reduced and 1 or speed)')
inject('elapsed-lastTick>=minTickInterval','elapsed-lastTick>=minTickInterval*speed')
inject('OpeningMotion.Begin({tier=index,reduced=reduced(),ticks=winner-6,callbacks={','OpeningMotion.Begin({tier=index,reduced=reduced(),ticks=winner-6,speed=upgrade.model and 2.8/upgrade.model:quote("speed").value or 1,callbacks={')
inject('local component=installShopS1(ctx,ShopModel,ShopArt)', 'shopSurface.u1Sound=shopSound\nlocal component=installShopS1(ctx,ShopModel,ShopArt)')
module=(D/'model/UpgradesModel.luau').read_text()
view=(D/'view/UpgradesView.luau').read_text()
art=(D/'art/UpgradesArt.luau').read_text()
u=(D/'install.luau').read_text().replace('__MODEL__',module).replace('__ART__',art).replace('__VIEW__',view)
inject('\nlayout()\nsf:SetAttribute("Ready",true)','\n'+u+'\nlayout()\nsf:SetAttribute("Ready",true)')
assert ']]>' not in s and not re.search(r'MarketplaceService|CommerceService|DataStoreService|:FireServer\s*\(|:InvokeServer\s*\(|:Prompt\w*Purchase\s*\(|:RequestAsync\s*\(|:PostAsync\s*\(|:GetAsync\s*\(|InsertService|TeleportService|loadstring\s*\(',s)
data=s.encode(); out=orig[:i]+data+orig[j:]
assert out[:i]+orig[i:j]+out[i+len(data):]==orig
w=D/'release';w.mkdir(exist_ok=True)
stem='Ticket Deck v4 - Upgrades U1'
place=w/(stem+'.rbxlx');place.write_bytes(out)
(w/'CaseClicker.U1.client.luau').write_bytes(data)
with zipfile.ZipFile(w/(stem+'.zip'),'w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:z.write(place,place.name)
with zipfile.ZipFile(w/(stem+'.zip')) as z:assert z.read(place.name)==out
r=dict(backup=sha(orig),place=sha(out),zip=sha((w/(stem+'.zip')).read_bytes()),client=sha(data),changed_xml_sources=1,mock_only=True)
(w/'assembly.json').write_text(json.dumps(r,indent=2)+'\n')
print(json.dumps(r,indent=2))
