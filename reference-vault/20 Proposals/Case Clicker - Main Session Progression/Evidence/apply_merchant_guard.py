#!/usr/bin/env python3
"""Detached L9/L10 merchant/Settings transform. Does not touch Cases or progression."""
import argparse
import difflib
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("source", type=Path)
parser.add_argument("destination", type=Path)
parser.add_argument("--retain-backed-autosell", action="store_true",
                    help="Only if the integrator has independently wired an actual atomic Auto-Sell transaction.")
args = parser.parse_args()
assert args.source.resolve() != args.destination.resolve(), "detached output required"
source = args.source.read_text()
s = source

def once(before, after):
    global s
    assert s.count(before) == 1, before
    s = s.replace(before, after, 1)

def section(first, afterLast, replacement):
    global s
    assert s.count(first) == s.count(afterLast) == 1, (first, afterLast)
    i, j = s.index(first), s.index(afterLast)
    assert i < j
    s = s[:i] + replacement + s[j:]

once("Compare offers without leaving the world. No trades can be sent or accepted here.",
     "Trading is not connected. No requests or offers are available.")
once("Browse a future storefront. No Robux prompts, purchases or real items.",
     "The Shop is unavailable. Purchases and code redemption are not connected.")
once("A place for player listings. No buying, selling or balances are connected.",
     "Marketplace is not connected. No listings or sales are available.")
once('if selected>0 and notes[selected-1] then trayD.Text=low and "Design preview only. Gameplay is not connected." or notes[selected-1] end',
     'if selected>0 and notes[selected-1] then trayD.Text=notes[selected-1] end')

section(
'do\n if RS:IsStudio() and game.PlaceId==0 then\nlocal ShopModel=(function()',
'-- U1: confined to the local mock client and one live wallet for the preview.',
'''-- Shop remains a destination, not an entitlement or commerce provider.
-- Cases, Settings, Upgrades and Rebirth share the paper style and menu sounds.
do
local tabs={"Gamepasses","Boosts","Case-Bux","Redeem Codes"}
local names={"Gamepasses","Boosts","Case-Bux","Codes"}
local reason={
 "Ownership is not available in this build.",
 "No boost service is connected.",
 "Case-Bux packs are not available.",
 "Code redemption is not connected.",
}
local tabTints={C("E3D8FF"),C("D3ECF9"),C("CFEFDC"),C("F6DFDA")}
local silver=C("344A5F")
local face=C("ECF0F7")
local panel=frame(root,"ShopUnavailable",C("F7F8FC"),.08)
panel.Visible=false;panel.Active=true;panel.ZIndex=13
local stock=shopSurface.facetPaper(panel,1,1,C("BCC9E9"))
local title=label(panel,"Heading","SHOP","head",24,ink,Enum.TextXAlignment.Left)
local closeShop=button(panel,"CloseShop")
closeShop.Text="×";closeShop.TextColor3=ink;closeShop.TextSize=25
closeShop.BackgroundTransparency=.12;closeShop.BackgroundColor3=face
local note=label(panel,"ServiceStatus","","bold",17,silver)
note.TextWrapped=true
local detail=label(panel,"PurchaseStatus","No purchase or redemption is available.","body",13,silver)
detail.TextWrapped=true
local tab=1
local controls={}
local function showTab(index)
 tab=index
 note.Text=reason[index]
 sf:SetAttribute("ShopSection",tabs[index])
 for i,b in ipairs(controls) do
  b.BackgroundColor3=i==index and tabTints[i] or face
  b:SetAttribute("Selected",i==index)
 end
end
for i,n in ipairs(names) do
 local b=button(panel,"Section"..i)
 controls[i]=b
 b.Text=n;b.TextColor3=ink;b.TextSize=13;b.BackgroundTransparency=.06
 b.Activated:Connect(function() if shopSurface.active then showTab(i);play(s2) end end)
end
closeShop.Activated:Connect(function() if selected==5 then change(5) end end)
shopSurface.u1Sound=function(tone)
 play((tone=="confirm" or tone=="success" or tone=="reward") and s1 or s2)
end
shopSurface.reflow=function()
 if not shopSurface.active then return end
 local ww,wh=root.AbsoluteSize.X,root.AbsoluteSize.Y
 local w=math.max(144,math.floor(math.min(460,ww-16)))
 local side=w>=340 and 4 or 2
 local tabHeight=45
 local rows=4/side
 local h=math.min(267,math.max(152,46+(tabHeight+4)*rows+79))
 local top=math.max(5,shopSurface.walletBottom+6)
 local floor=deck.Position.Y.Offset-7
 shopSurface.narrow=(floor-top<h)
 if shopSurface.narrow then top=5;floor=wh-5 end
 local y=math.max(5,math.floor((floor-h+top)*.5))
 shopSurface.panelY=y
 deck.Visible=not shopSurface.narrow
 box(panel,math.floor((ww-w)*.5),y,w,h)
 box(stock,0,0,w,h)
 box(title,13,1,w-66,43)
 box(closeShop,w-50,1,46,44)
 local bw=math.floor((w-20-(side-1)*4)/side)
 for i,b in ipairs(controls) do
  box(b,10+((i-1)%side)*(bw+4),46+math.floor((i-1)/side)*(tabHeight+4),bw,tabHeight)
 end
 local body=46+(tabHeight+4)*rows
 box(note,10,body,w-20,36)
 box(detail,10,body+39,w-20,h-body-43)
end
shopSurface.show=function()
 shopSurface.active=true;showTab(1);panel.Visible=true;shopSurface.reflow()
end
shopSurface.hide=function()
 shopSurface.active=false;shopSurface.narrow=false;shopSurface.panelY=nil;panel.Visible=false
end
shopSurface.back=function() if selected==5 then change(5) end end
sf:SetAttribute("ShopAvailability","Unavailable")
end

''')

once('say("Skip Animation requires its gamepass.",true)','say("Gamepass ownership is unavailable in this build.",true)')
once('state.Text=locked and "LOCKED" or v and "ON" or "OFF"','state.Text=locked and "N/A" or v and "ON" or "OFF"')
once('button:SetAttribute("State",locked and "Locked" or v and "On" or "Off")',
     'button:SetAttribute("State",locked and "Unavailable" or v and "On" or "Off")')
section(
'            toggle("skipAnimation","Skip Animation","Opens straight to rewards only with the pass.",true,true)',
'            section("Auto-Sell","Off by default.',
'''            toggle("skipAnimation","Skip Animation","Gamepass ownership cannot be checked in this build.",true,true)
            toggle("saleConfirm","Confirm item sales","Ask first when you sell items manually.")
            section("Incoming trade requests","Trading is not connected in this build.")
''')
if args.retain_backed_autosell:
    once('section("Auto-Sell","Off by default. Previews rules on new case rewards, not items in your inventory.")',
         'section("Auto-Sell","Off by default. Applies to eligible new rewards, not existing inventory.")')
    once('toggle("autoSell","Auto-Sell preview",','toggle("autoSell","Auto-Sell",')
    section('            local preview=frame(host,"SettingsAutoSellPreview"',
            '        elseif category=="Interface" then\n',
            '')
else:
    section('            section("Auto-Sell","Off by default.',
            '        elseif category=="Interface" then\n',
            '            section("Auto-Sell","Automatic sales are not connected in this build.")\n')

once('local number=text(chip,"SampleBalance","Case-Bux  12,000",',
     'local number=text(chip,"CurrentBalance","Case-Bux  "..compact(sf:GetAttribute("Balance") or 0),')
once('percent.Text=(s.uiScale or 100).."% / "..(s.hudTransparency or 20).."%"',
     'number.Text="Case-Bux  "..compact(sf:GetAttribute("Balance") or 0)\n'
     '                percent.Text=(s.uiScale or 100).."% / "..(s.hudTransparency or 20).."%"')
once('slider("radiosVolume","Other players’ radios","Preview the radio mix with a local sample.",0,100,1)',
     'section("Other players’ radios","Player radios are not connected in this build.")')
once('local bw=math.floor((w-pad*2-8)/3)\n                for i,entry in ipairs({{"ui","SFX sample"},{"ambience","World sample"},{"radios","Radio sample"}}) do',
     'local bw=math.floor((w-pad*2-4)/2)\n                for i,entry in ipairs({{"ui","Test sound effect"},{"ambience","Test ambience"}}) do')
once('say(entry[2].." playing locally. No other-player audio is connected.")',
     'say("Playing a local test sound.")')
section('local function previewTrade()\n',
        'view=mountSettings({\n',
        '')
once('    preview=previewRule,previewTrade=previewTrade,previewAudio=settings.effects.preview,',
     '    previewAudio=settings.effects.preview,')
once('-- Shop may have already rendered its initial report before the adapter was installed.\nsettings.setSkipOwned(false)',
     '-- No connected source for pass ownership; acquisition and Skip remain unavailable.\nsettings.setSkipOwned(false)')
once('sf:SetAttribute("SettingsMockOnly",true)',
     'sf:SetAttribute("SettingsScope","Local preferences; no persistence or external services")')
# Immutable closure guards for settings endpoints left visible elsewhere in the UI.
deny = 'key=="skipAnimation" or key=="tradeRequests" or key=="radiosVolume"'
if not args.retain_backed_autosell:
    deny += ' or key=="autoSell" or key=="autoSellMaxRap" or key=="autoSellRarities"'
once('function settings.set(key,value)\n',
     f'function settings.set(key,value)\n    if {deny} then return false,"unavailable" end\n')

# Never alter the core gameplay body or progression transaction code.
for a,b in [
    ("local function mountSessionCases()","mountSessionCases()\n\n"),
    ("-- U1: confined to the local mock client","-- Shop owns the local pass, Cases owns the mock receipt"),
]:
    def between(t):
        i = t.index(a)
        return t[i:t.index(b, i + len(a))]
    assert between(s) == between(source), a

for absent in [
    "ShopModel:confirm", "ShopModel:redeem", "ShopS1SkipOwned", "ShopS1MockOnly",
    "Preview ownership", "Preview timer", "Try PIER", "Try BLOOM",
    "LuckStrip", "SettingsPreviewTrade", "SettingsPreviewAutoSell", "Case-Bux  12,000",
]:
    assert absent not in s or (absent=="LuckStrip" and "shopSurface.luckStrip" in s and '"LuckStrip"' not in s), absent
assert 'ShopAvailability","Unavailable' in s and 'settings.setSkipOwned(false)' in s
args.destination.write_text(s)
d = "".join(difflib.unified_diff(source.splitlines(keepends=True), s.splitlines(keepends=True),
                                  fromfile="a/"+args.source.name, tofile="b/"+args.source.name))
args.destination.with_suffix(".patch").write_text(d)
print(args.destination)
