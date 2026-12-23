from pathlib import Path
from hashlib import sha256
import json, zipfile, re
p=Path(__file__).resolve().parent
base=(p/'v4-unmodified.rbxlx').read_bytes()
assert sha256(base).hexdigest()=='ff93b498e67f075eef0a609b3aa51189d2391f5980a53fc069cce058801ee9ad'
key=b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'
assert base.count(key)==1
start=base.index(key)
i=base.index(b'<![CDATA[',start)+9;j=base.index(b']]>',i)
orig=base[i:j].decode()
assert 'TicketDeckV4' in orig and 'local bLimit=' in orig
src=orig
def rep(a,b):
 global src
 assert src.count(a)==1,(a,src.count(a));src=src.replace(a,b)
def cut(a,b,v):
 global src
 start=src.index(a);end=src.index(b,start);src=src[:start]+v+src[end:]
src=src.replace('"Inventory","Cases"','"Cases","Inventory"').replace('"INVENTORY","CASES"','"CASES","INVENTORY"').replace('"INV.","CASES"','"CASES","INV."')
rep('C("F4B932"),C("FF6D56")','C("FF6D56"),C("F4B932")')
rep('local function art(parent,id,col,ground)','local function art(parent,id,col,ground)\n\tid = id==2 and 3 or id==3 and 2 or id')
cut('local notes={','\t"Compare offers','''local notes={
	"Demo only.",
	"The collection is a separate design review. No inventory data is stored.",
''')
cut('local grip=button(wal,','local opts=', '''local grip=button(root,"SettingsGear")
local gearFill=bevel(grip,C("102431"),.12)
local gear=frame(grip,"MachinedGear",ink,1);box(gear,12,12,24,24)
for k=0,3 do
	local t=bar(gear,.422,0,.156,1,subtle);t.Rotation=k*45
end
local function disc(size,col)
	local h=bar(gear,(1-size)/2,(1-size)/2,size,size,col)
	local u=Instance.new("UICorner");u.CornerRadius=UDim.new(1,0);u.Parent=h
end
disc(.76,subtle);disc(.42,tone);disc(.22,green)
grip.MouseEnter:Connect(function() gearFill.BackgroundColor3=C("275565") end)
grip.MouseLeave:Connect(function() gearFill.BackgroundColor3=C("102431") end)
''')
rep('local done=drawOptButton(opts,"Done")','''local done=drawOptButton(opts,"Done")
local soundOpt,_,soundText=drawOptButton(opts,"Sound")
local motionOpt,_,motionText=drawOptButton(opts,"Motion")
local surface={active=false,narrow=false}
sf:SetAttribute("ReducedMotion",false)
''')
rep('if selected==0 then\n\t\ttween(trayGroup', '''if before==2 and surface.hide then surface.hide() end
	if selected==2 and surface.show then
		tray.Visible=false;surface.show();layout();play(s2);return
	end
	if selected==0 then
		tween(trayGroup''')
rep('local ww=math.min(w-24,','local ww=math.min(w-78,')
rep('local wx=effectiveTop and math.floor((w-ww)/2) or xx+4','local wx=effectiveTop and math.floor((w-ww-54)/2) or math.min(xx+4,w-ww-60)')
rep('wal.Visible=not (low and (opts.Visible or tray.Visible))','''local shortSettings=opts.Visible and (yy<266 or (landscape and h<560))
	wal.Visible=not (low and tray.Visible) and not surface.active and not shortSettings
	deck.Visible=not shortSettings and not (surface.active and surface.narrow)
	grip.Visible=wal.Visible
''')
rep('box(grip,ww-36,0,36,wh)','box(grip,wx+ww+6,math.max(4,wy+math.floor((wh-48)/2)),48,48)')
rep('ww-split-col-45','ww-split-col-18')
rep('ww-split-col-47','ww-split-col-20')
rep('ww-split-col-40','ww-split-col-18')
cut('local ow,oh=low','\tsf:SetAttribute("Layout"','''local ow,oh=math.min(316,w-16),184
	local ox=math.clamp(wx+ww+54-ow,8,math.max(8,w-ow-8))
	local oy=effectiveTop and wy+wh+7 or wy-oh-7
	if shortSettings then
		ox=math.floor((w-ow)/2);oy=math.max(5,math.floor((h-oh)/2))
		if landscape then ow=math.min(ow,math.max(240,w-212));ox=math.floor((w-ow)/2) end
	end
	box(opts,ox,math.max(5,oy),ow,oh)
	box(optTitle,11,3,ow-20,17)
	local cw=math.floor((ow-24)/3)
	for j,k in ipairs(szButtons) do box(k[1],10+(j-1)*(cw+2),22,cw,48);k[2].BackgroundColor3=pref==k[4] and C("235E53") or C("173441") end
	local half=math.floor((ow-22)/2)
	box(relocate,10,74,half,48);box(soundOpt,12+half,74,half,48)
	box(motionOpt,10,126,half,48);box(done,12+half,126,half,48)
	relText.Text=walletTop and "Dock wallet" or low and "Top if it fits" or "Top wallet"
	soundText.Text=sf:GetAttribute("SoundEnabled") and "Sound: on" or "Sound: off"
	motionText.Text=reduced() and "Less motion" or "Full motion"
	motionText.TextSize=ow<282 and 11 or 13
	if surface.active and surface.reflow then surface.reflow() end
''')
rep('relocate.Activated:Connect(toggleWallet)','''relocate.Activated:Connect(toggleWallet)
motionOpt.Activated:Connect(function()
	sf:SetAttribute("ReducedMotion",not sf:GetAttribute("ReducedMotion"));layout()
end)
soundOpt.Activated:Connect(function() sf:SetAttribute("SoundEnabled",not sf:GetAttribute("SoundEnabled"));layout();play(s2) end)
''')
rep('if k.KeyCode==Enum.KeyCode.Escape and opts.Visible then','''if surface.active and (k.KeyCode==Enum.KeyCode.Escape or k.KeyCode==Enum.KeyCode.ButtonB) then surface.back()
	elseif k.KeyCode==Enum.KeyCode.Escape and opts.Visible then''')
rep('sf:SetAttribute("SoundEnabled",not sf:GetAttribute("SoundEnabled"))\n\telseif','sf:SetAttribute("SoundEnabled",not sf:GetAttribute("SoundEnabled"));layout()\n\telseif')
rep('layout()\nsf:SetAttribute("Ready",true)','local function mountMockCases()\n'+(p/'CasesSurface.luau').read_text().replace('-- PLACE_MODELS',(p/'CasesArt.luau').read_text())+'\nend\nmountMockCases()\nlayout()\nsf:SetAttribute("Ready",true)')
assert ']]>' not in src
out=base[:i]+src.encode()+base[j:]
assert out[:i]+orig.encode()+out[i+len(src.encode()):]==base
tag='Ticket Deck v4 - Cases Preview'
f=p/(tag+'.rbxlx')
f.write_bytes(out)
(p/'TicketDeckV4.Cases.client.luau').write_text(src)
with zipfile.ZipFile(p/(tag+'.zip'),'w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:z.write(f,f.name)
with zipfile.ZipFile(p/(tag+'.zip')) as z:assert z.read(f.name)==out
print('Modified one LocalScript only; v4 reversible:', len(src.encode()),len(out),sha256(out).hexdigest())

