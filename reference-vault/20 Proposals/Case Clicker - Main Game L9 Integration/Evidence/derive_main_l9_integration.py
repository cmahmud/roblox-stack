from pathlib import Path
import hashlib
import json
import re
import xml.etree.ElementTree as E
OUT=Path(__file__).resolve().parent
C1='5b4b59821df960c95c19abfc43c288c7f54523a2be46b7a2e6169225e586ce90'
L9='ca65e621e47beb24783127f530fb617e94b5d662ca7d8536bd8342a842c4a448'
craw=(OUT/'C1 v2 - verified Main source backup.rbxlx').read_bytes()
lraw=(OUT/'L9 r3 - verified Catalogue source backup.rbxlx').read_bytes()
def sha(b): return hashlib.sha256(b).hexdigest()
assert (sha(craw),sha(lraw))==(C1,L9)
def swap(s,a,b):
    assert s.count(a)==1,a[:180]
    return s.replace(a,b,1)
def name(i): return i.findtext("Properties/string[@name='Name']")
def source(i): return i.findtext("Properties/ProtectedString[@name='Source']")
def one(doc,klass,n):
    found=[i for i in doc.iter('Item') if i.get('class')==klass and name(i)==n]
    assert len(found)==1,(klass,n)
    return found[0]
croot,lroot=E.fromstring(craw),E.fromstring(lraw)
main=one(croot,'LocalScript','TicketDeckV4')
lc=one(lroot,'LocalScript','TicketDeckV4')
wear_c=one(croot,'Script','Catalogue Owned Wear A6')
wear_l=one(lroot,'Script','Catalogue Owned Wear A6')
assert 'CCCatalogueOwnedWearA6' in source(wear_c) and 'CCCatalogueOwnedWearA6' in source(wear_l)
assert all(x in source(wear_c) for x in ('10476359','11884330'))
assert all(x not in source(wear_c) for x in ('1365767','628771505','172309919','1029025'))
legacy=source(main)
m=legacy.index('local function mountCatalogue(ctx)')
end=legacy.index('\n\tlocal rarityFx=RarityBackdrop.new',m)
assert legacy[m:end].count('CCCatalogueOwnedWearA6')==1
adapter=(OUT/'main-catalogue-adapter.luau').read_text()
merged_legacy=legacy[:m]+adapter+'\n'+legacy[end:]
merged_legacy=swap(merged_legacy,'\twal.Visible=not modal and not (low and tray.Visible)\n\tdeck.Visible=not (modal and modal.narrow)',
'''\tlocal browsingCatalogue=inventorySurface.catalogueActive==true
\twal.Visible=not browsingCatalogue and not modal and not (low and tray.Visible)
\tdeck.Visible=not browsingCatalogue and not (modal and modal.narrow)''')
merged_legacy=swap(merged_legacy,'\t\t\t\tdropPopup();stage.Visible=false;rarityFx:clear();catalogueView.show()',
                    '\t\t\t\tdropPopup();catalogueView.show()')
merged_legacy=swap(merged_legacy,'\t\t\tstage.Visible=false;rarityFx:clear();catalogueView.show()','\t\t\tcatalogueView.show()')
start=merged_legacy.index('\tcatalogueView=mountCatalogue(')
stop=merged_legacy.index('\n\tinv.show=function()',start)
merged_legacy=merged_legacy[:start]+'''\tcatalogueView=mountCatalogue({
        opened=function()
            inv.catalogueActive=true;stage.Visible=false;rarityFx:clear();layout()
        end,
        closed=function()
            inv.catalogueActive=false
            if inv.active then stage.Visible=true;construct(false);layout() end
        end,
        hidden=function() inv.catalogueActive=false end,
        unavailable=function(reason)
            local n=stage:FindFirstChild("CatalogueAvailability")
            if not n then
                n=line(stage,"CatalogueAvailability","",8,36,300,32,13,ink)
                n.ZIndex=50;n.BackgroundColor3=C("FBFCFF");n.BackgroundTransparency=.08
                n.TextWrapped=true
            end
            n.Text=reason;n.Visible=true
            task.delay(4,function() if n.Parent then n.Visible=false end end)
        end,
    })'''+merged_legacy[stop:]
assert 'CCCatalogueOwnedWearA6' not in merged_legacy
assert merged_legacy.count('function() if inv.active then')<50
catalogue=source(lc)
addon=swap(catalogue,'local UserInputService=game:GetService("UserInputService")\n','')
addon=swap(addon,'gui.ResetOnSpawn=false;gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets;gui.DisplayOrder=10',
'''gui.ResetOnSpawn=false;gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets;gui.DisplayOrder=11
gui:SetAttribute("CatalogueOpen",false)''')
addon=swap(addon,'TicketDeckLiveCatalogueL8','TicketDeckLiveCatalogueL9')
addon=swap(addon,'local assetsAllowed={[10476359]=8,[11884330]=42,[1365767]=8,[628771505]=8,[172309919]=8,[1029025]=8}',
   'local assetsAllowed={[10476359]=8,[11884330]=42} -- Match the unchanged C1 local equip contract.')
addon=swap(addon,'local dockBack,dockFace,dockText,dockEdge=C("0A1521"),C("2C4452"),C("F9FAE9"),C("FFD16C")\n','')
addon=swap(addon,'''local dock=frame(canvas,"TicketDeck",0,0,204,58,dockBack,.24)
frame(dock,"Edge",2,0,200,2,dockEdge)
''','')
addon=swap(addon,''' pos(dock,math.floor((vw-204)/2),vh-68,204,58)
 dock.Visible=not opened
''','')
addon=swap(addon,'''button(dock,"OpenCatalogue","▣   CATALOGUE",3,4,198,49,dockFace,dockText,toggle)
''','')
addon=swap(addon,''' if not opened then clearSelection();model=nil;listRestore=nil end
 draw()
end''',''' if not opened then clearSelection();model=nil;listRestore=nil end
 draw()
 gui:SetAttribute("CatalogueOpen",opened)
end''')
addon=swap(addon,'''UserInputService.InputBegan:Connect(function(input,processed)
 if processed or input.KeyCode~=Enum.KeyCode.Escape or not opened then return end
 if selected then resetSelection() else toggle() end
end)
''','')
finish=addon.rfind('\ndraw()')
assert finish>0 and not addon[finish+len('\ndraw()'):].strip()
addon=addon[:finish]+'''
draw()
local route=Instance.new("BindableFunction")
route.Name="CCLiveCatalogueRoute"
route.OnInvoke=function(command)
 if command=="Open" then
  if not opened then toggle() end
  return true
 elseif command=="Hide" then
  if opened then toggle() end
  return true
 elseif command=="Back" then
  if opened then
   if selected then resetSelection() else toggle() end
  end
  return true
 end
 return false
end
route.Parent=gui
'''
assert 'game.PlaceId~=0' in addon and 'InputBegan' not in addon and 'button(dock' not in addon
assert addon.count('CreateHumanoidModelFromDescriptionAsync')==source(lc).count('CreateHumanoidModelFromDescriptionAsync')==1
assert addon.count('CCCatalogueOwnedWearA6')==1 and addon.count('rbxthumb://type=Asset')==1
kids=[]
for i in lc.findall("Item[@class='ModuleScript']"):
    if not (name(i) or '').startswith('L7CatalogueData'): continue
    ref=i.get('referent')
    assert ref.encode() not in craw
    pattern=rb'<Item class="ModuleScript" referent="'+ref.encode()+rb'"><Properties>.*?</Properties></Item>'
    found=re.findall(pattern,lraw,re.S)
    assert len(found)==1 and source(i).encode() in found[0]
    kids.append(found[0])
assert len(kids)==9
ref=b'RBXCC9B63F575CB045889221362EA205E901'
assert ref not in craw
assert all(']]>' not in s for s in (merged_legacy,addon))
block=b'<Item class="LocalScript" referent="'+ref+b'"><Properties><string name="Name">CCLiveCatalogueL9</string><bool name="Disabled">false</bool><ProtectedString name="Source"><![CDATA['+addon.encode()+b']]></ProtectedString></Properties>'+b''.join(kids)+b'</Item>\n            '
start=b'<Item class="LocalScript" referent="'+main.get('referent').encode()+b'">'
def once(b,a,z):
    assert b.count(a)==1,(a[:150], b.count(a))
    return b.replace(a,z,1)
place=once(craw,start,block+start)
place=once(place,legacy.encode(),merged_legacy.encode())
inv=once(once(place,block+start,start),merged_legacy.encode(),legacy.encode())
assert inv==craw
root=E.fromstring(place)
a=one(root,'LocalScript','CCLiveCatalogueL9')
carrier=next((i for i in root.iter('Item') if i.get('class')=='StarterPlayerScripts'),None)
assert carrier is not None and a in carrier.findall('Item') and one(root,'LocalScript','TicketDeckV4') in carrier.findall('Item')
assert len(a.findall('Item'))==9 and source(a)==addon
assert source(one(root,'Script','Catalogue Owned Wear A6'))==source(wear_c)
assert sum(i.get('class') in ('Script','LocalScript','ModuleScript') for i in root.iter('Item'))==56
def wk(doc):
    return E.tostring(one(doc,'Workspace','Workspace'))
assert wk(root)==wk(croot)
world=sha(wk(root))
assert wk(lroot)==wk(croot)
file=OUT/'Case Clicker - Main Local Game L9 Catalogue Integration Review.rbxlx'
file.write_bytes(place)
(OUT/'TicketDeckMainL9Bridge.client.luau').write_text(merged_legacy)
(OUT/'CCLiveCatalogueL9Integration.client.luau').write_text(addon)
report=dict(place=file.name,sha256=sha(place),base_c1_sha256=C1,source_l9_sha256=L9,workspace_sha256=world,
     workspace_instances=21731,all_nonbridge_unrelated_C1_bytes_unchanged=True,
     canonical_note='C1 v2 is most recent located full HUD branch; L9 includes same world but replaces full mock/game HUD',
     source_rollback_bit_exact=True,wear_server_exact_c1=sha(source(wear_c).encode()),wear_allowlist_unchanged=[10476359,11884330],
     catalogue_shards_exact_l9=9,script_count=56,new_l9_script_bytes=len(addon.encode()),legacy_script_bytes=len(merged_legacy.encode()),
     entry='Inventory > List desktop / Inventory > Filter > Accessory catalogue narrow',legacy_catalogue_listener_removed=True,
     official_reward_eligibility=0,marketplace_and_trading_implemented=False,studio_only_catalogue=True)
(OUT/'main-l9-build-report.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report,indent=2))
