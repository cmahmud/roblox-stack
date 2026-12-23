#!/opt/homebrew/bin/python3
"""Assemble Shop S1 only from the verified byte-identical I4 backup."""
import hashlib, json, os, re, sys, zipfile
from pathlib import Path
D=Path(__file__).resolve().parent
baseline=Path.home()/'ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Inventory I4/Backups/Ticket Deck - Before Shop S1.rbxlx'
sha=lambda b:hashlib.sha256(b).hexdigest()
orig=baseline.read_bytes()
assert sha(orig)=='0837a500425b23284750dc73e0546ce3b79ccaedd47bddd679cefc274fcad6ec'
marker=b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'
i=orig.index(b'<![CDATA[',orig.index(marker))+9
j=orig.index(b']]>',i)
src=orig[i:j].decode()
assert sha(src.encode())=='e688c5fb7e652493264696ea3a7e5f4c11f39bd3b45982e3b478dedf863c4452'
intake=os.environ.get('S1_INTAKE')=='1'
files=[D/'logic/ShopModel.luau',D/('work/IntakeArt.luau' if intake else os.environ.get('S1_ART','art/ShopArt.luau')),D/'ui/ShopView.luau']
parts=[f.read_text() for f in files]
for code in parts:
    assert ']]>' not in code
    assert not re.search(r'MarketplaceService|CommerceService|DataStoreService|:FireServer\s*\(|:InvokeServer\s*\(|:Prompt\w*Purchase\s*\(|:RequestAsync\s*\(|:PostAsync\s*\(|:GetAsync\s*\(|InsertService|TeleportService|loadstring\s*\(',code)
def patch(before, after, count=1):
    global src
    assert src.count(before)==count,(before,src.count(before),count)
    src=src.replace(before,after)
patch('local inventorySurface={active=false,narrow=false,walletBottom=0}','local inventorySurface={active=false,narrow=false,walletBottom=0}\nlocal shopSurface={active=false,narrow=false,walletBottom=0}\nshopSurface.walletFits=function(panelY)\n shopSurface.panelY=panelY\n wal.Visible=shopSurface.walletBottom>0 and panelY>=shopSurface.walletBottom\nend')
patch('if surface.active or inventorySurface.active then credit.Visible=false end','if surface.active or inventorySurface.active or shopSurface.active then credit.Visible=false end')
patch('local beforeSurface=before==2 and surface or before==3 and inventorySurface','local beforeSurface=before==2 and surface or before==3 and inventorySurface or before==5 and shopSurface')
patch('local nextSurface=selected==2 and surface or selected==3 and inventorySurface','local nextSurface=selected==2 and surface or selected==3 and inventorySurface or selected==5 and shopSurface')
patch('local modal=surface.active and surface or inventorySurface.active and inventorySurface','local modal=surface.active and surface or inventorySurface.active and inventorySurface or shopSurface.active and shopSurface',2)
patch('inventorySurface.walletBottom=surface.walletBottom','inventorySurface.walletBottom=surface.walletBottom\n\tshopSurface.walletBottom=surface.walletBottom')
patch('if not inventorySurface.active then inventorySurface.panelY=nil end','if not inventorySurface.active then inventorySurface.panelY=nil end\n\tif not shopSurface.active then shopSurface.panelY=nil end')
patch('local function registerPlan(w,h)','shopSurface.facetPaper=facetPaper\nlocal function registerPlan(w,h)')
plug='\ndo\n if RS:IsStudio() and game.PlaceId==0 then\n'
for n,code in zip(['ShopModel','ShopArt','installShopS1'],parts):
    plug+='local '+n+'=(function()\n'+code+'\nend)()\n'
plug+=r'''
local previewSound=Instance.new("Sound")
previewSound.Name="ShopPreviewSFX"
previewSound.SoundId="rbxasset://sounds/volume_slider.ogg"
previewSound.Volume=.28
previewSound.Parent=sf
local resultSound=Instance.new("Sound")
resultSound.Name="ShopResultSFX"
resultSound.SoundId="rbxasset://sounds/action_jump_land.mp3"
resultSound.Volume=.22
resultSound.Parent=sf
task.spawn(function()
  pcall(function() ContentProvider:PreloadAsync({previewSound,resultSound}) end)
  sf:SetAttribute("ShopS1SoundLoaded",previewSound.IsLoaded and resultSound.IsLoaded)
end)
local function shopSound(tone)
  local result=tone=="success" or tone=="confirm" or tone=="reward"
  local s=result and resultSound or previewSound
  if not s.IsLoaded then s=previewSound.IsLoaded and previewSound or s2 end
  s.PlaybackSpeed=result and 1.3 or tone=="error" and .74 or 1.1
  play(s)
end
local ctx={
 root=root,sf=sf,deck=deck,surface=shopSurface,reduced=reduced,tween=tween,
 facetPaper=shopSurface.facetPaper,
 close=function() if selected==5 then change(5) end end,
 requestLayout=layout,layout=layout,compact=compact,
 play=shopSound,sound=shopSound,scale=function() return pref end,
 GuiService=GuiService,UIS=UIS,TS=TS,RS=RS,
 isTouch=function() return UIS.TouchEnabled and not UIS.MouseEnabled end,
 walletTop=function() return wal.Visible end,
}
local component=installShopS1(ctx,ShopModel,ShopArt)
if component then
 for _,key in ipairs({"show","hide","reflow","back"}) do
  if type(component[key])=="function" then shopSurface[key]=component[key] end
 end
end
assert(type(shopSurface.show)=="function","Shop S1 did not install")
sf:SetAttribute("ShopS1MockOnly",true)
 end
end
'''
patch('mountMockCases()\nlayout()\nsf:SetAttribute("Ready",true)','mountMockCases()\n'+plug+'\nlayout()\nsf:SetAttribute("Ready",true)')
data=src.encode()
new=orig[:i]+data+orig[j:]
assert new[:i]+orig[i:j]+new[i+len(data):]==orig
stem='Ticket Deck v4 - Shop S1'+(' Intake' if intake else '')
d=D/('intake' if intake else 'work')
d.mkdir(exist_ok=True)
place=d/(stem+'.rbxlx');place.write_bytes(new)
(d/'CaseClicker.S1.client.luau').write_bytes(data)
with zipfile.ZipFile(d/(stem+'.zip'),'w',zipfile.ZIP_DEFLATED,compresslevel=7) as z:z.write(place,place.name)
with zipfile.ZipFile(d/(stem+'.zip')) as z:assert z.read(place.name)==new
report=dict(backup=sha(orig),place=sha(new),zip=sha((d/(stem+'.zip')).read_bytes()),client=sha(data),sources={f.name:sha(f.read_bytes()) for f in files},changed_xml_sources=1,mock_only=True)
(d/'assembly.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report,indent=2))
