from pathlib import Path
import hashlib,json,zipfile
D=Path(__file__).resolve().parent
P=Path.home()/'ROBLOX/Project Knowledge/20 Proposals'
src=P/'Ticket Deck - Cases Quantity/Ticket Deck v4 - Cases Quantity.rbxlx'
backup=P/'Ticket Deck - Settings S1/Backups/Ticket Deck - Before Settings S1.rbxlx'
sha=lambda x:hashlib.sha256(x).hexdigest()
old=backup.read_bytes()
assert not backup.samefile(src) and src.read_bytes()==old
assert sha(old)=='940676091095fc6bfe8aa0a9eb858fa97a4857b92bf9e5ee1abb678b391d48c1'
i=old.index(b'<![CDATA[',old.index(b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'))+9
j=old.index(b']]>',i)
s=old[i:j].decode()
assert sha(s.encode())=='f2b6413c16f4bcbc33e59be7f1783ade691d887b11822533502b376a49c76e2d'
def rep(a,b,n=1):
 global s
 assert s.count(a)==n,(a[:150],s.count(a),n)
 s=s.replace(a,b)
def after(a,b):rep(a,a+b)
def run(a,b,replacement):
 at=s.index(a);rep(s[at:s.index(b,at)],replacement)
model=(D/'SettingsModel.luau').read_text()
view=(D/'SettingsView.luau').read_text()
effects=(D/'SettingsEffects.luau').read_text()
run('local opts=frame(root,"HUDOptions"', 'local surface={active=false', '''local settings={active=false,narrow=false,walletBottom=0}
settings.model=(function()
'''+model+'''
end)().new({skipOwned=false})
local pref=settings.model:get("uiScale")
local function saleConfirmEnabled() return settings.model:get("saleConfirm") end
local function setSaleConfirmEnabled(value)
	if settings.set then settings.set("saleConfirm",value==true)
	else settings.model:set("saleConfirm",value==true);sf:SetAttribute("ConfirmSales",saleConfirmEnabled()) end
end
sf:SetAttribute("ConfirmSales",saleConfirmEnabled())
''')
rep('local lit=selected==i or (i==9 and opts.Visible)','local lit=selected==i')
rep('\topts.Visible=false\n','')
for key in ['before','selected']:
 a=f'{key}==8 and upgrade'
 rep(a,a+f' or {key}==9 and settings')
rep('upgrade.active and upgrade\n','upgrade.active and upgrade or settings.active and settings\n',2)
rep('''		elseif i==9 then
			-- Use the existing preferences window, not a second tray/surface.
			if selected>0 then change(selected);tray.Visible=false end
			opts.Visible=not opts.Visible
			layout();play(s2)
		else change(i) end''','''		else change(i) end''')
rep('''	q.f.BackgroundTransparency=(i==1 or q.press or lit) and 0 or q.hover and .025 or .07''','''	local adjust=(settings.model:get("hudTransparency")-20)/100
	local original=(i==1 or q.press or lit) and 0 or q.hover and .025 or .07
	q.f.BackgroundTransparency=math.clamp(original+adjust,0,.68)''')
rep('local deck=frame(root,"Deck",ink,1);bevel(deck,tone,.70)','local deck=frame(root,"Deck",ink,1);local deckBacking=bevel(deck,tone,.70)')
rep('\tlocal shortSettings=opts.Visible and (yy<298 or (landscape and h<560))\n','')
after('\tbox(tixPaper,stubX,stubY,tixW,th)\n','''\tlocal wash=(settings.model:get("hudTransparency")-20)/100
	cashPaper.BackgroundTransparency=math.clamp(.12+wash,0,.72)
	tixPaper.BackgroundTransparency=math.clamp(.16+wash,0,.72)
	deckBacking.BackgroundTransparency=math.clamp(.70+wash,0,.96)
''')
after('\trebirth.walletBottom=surface.walletBottom\n','\tsettings.walletBottom=surface.walletBottom\n')
rep('wal.Visible=not modal and not shortSettings and not (low and tray.Visible)','wal.Visible=not modal and not (low and tray.Visible)')
rep('deck.Visible=not shortSettings and not (modal and modal.narrow)','deck.Visible=not (modal and modal.narrow)')
rep('if selected>0 then trayD.Text=low','if selected>0 and notes[selected-1] then trayD.Text=low')
run('\tlocal ow,oh=math.min(330,w-16)', '\tif modal and modal.reflow then', '')
run('local function toggleWallet()', 'if RS:IsStudio() then\n\t-- Diagnostics', '''local function toggleWallet()
	if settings.set then
		settings.set("walletPosition",walletTop and "Docked" or "Top center")
		play(s2)
	end
end
''')
rep('''		local p=sf:GetAttribute("QA_Scale");if p==90 or p==100 or p==115 then pref=p end
		local m=sf:GetAttribute("QA_Wallet");if m=="Top" or m=="Docked" then walletTop=m=="Top" end''','''		local p=sf:GetAttribute("QA_Scale")
		if settings.set and type(p)=="number" then settings.set("uiScale",p) end
		local m=sf:GetAttribute("QA_Wallet")
		if settings.set and (m=="Top" or m=="Docked") then settings.set("walletPosition",m=="Top" and "Top center" or "Docked") end''')
rep('''	elseif k.KeyCode==Enum.KeyCode.Escape and opts.Visible then opts.Visible=false;layout()
''','')
rep('elseif k.KeyCode==Enum.KeyCode.M then sf:SetAttribute("SoundEnabled",not sf:GetAttribute("SoundEnabled"));layout()','''elseif k.KeyCode==Enum.KeyCode.M and settings.set then
		local current=settings.model:get("masterVolume")
		settings.set("masterVolume",current>0 and 0 or (settings.lastMaster or 100))''')
after('\tlocal rap=label(q,"RAP",compact(24680).." RAP","number",14,gold)\n','\trap.Visible=settings.model:get("overheadRap")\n')
rep('if not wal.Visible or opts.Visible or tray.Visible','if not wal.Visible or settings.active or tray.Visible')
rep('or upgrade.active or rebirth.active then credit.Visible=false end','or upgrade.active or rebirth.active or settings.active then credit.Visible=false end')
rep('local instant=false','local instant=settings.model:get("skipAnimation")',1)
after('''local function active(n)
	return surface.active and state==n
end
''','''sf:GetAttributeChangedSignal("SkipAnimation"):Connect(function()
	if state=="Closed" or state=="Select" or state=="Quantity" then instant=settings.model:get("skipAnimation") end
end)
''')
rep('''            chip.BackgroundColor3=instant and C("C8F7D9") or C("E3EBF2")
            desc.TextColor3=instant and C("134D36") or C("2A445A")
            tag.BackgroundColor3=instant and C("176742") or C("455E74")
            flag.TextColor3=sheet;flag.Text=instant and "ON" or "OFF"''','''            local owned=settings.model:get("skipOwned")
            chip.BackgroundColor3=instant and C("C8F7D9") or C("E3EBF2")
            desc.TextColor3=instant and C("134D36") or C("2A445A")
            tag.BackgroundColor3=instant and C("176742") or C("455E74")
            flag.TextColor3=sheet;flag.Text=not owned and "PASS" or instant and "ON" or "OFF"
            toggle:SetAttribute("Eligible",owned)
            toggle:SetAttribute("Enabled",owned and instant)''')
rep('''            instant=not instant;sf:SetAttribute("SkipAnimation",instant)
            paintSwitch();syncDecision();soundMotion("catchA",instant and 1.24 or .89,.13)''','''            if not settings.model:get("skipOwned") then
                sf:SetAttribute("SettingsLastDenied","gamepass-required")
                change(5)
                return
            end
            settings.set("skipAnimation",not instant)
            instant=settings.model:get("skipAnimation")
            paintSwitch();syncDecision();soundMotion("catchA",instant and 1.24 or .89,.13)''')
rep('''surface.show=function()
	state="Select";surface.active=true;oddsOpen=false;showArt=false;layer.Visible=true''','''surface.show=function()
	instant=settings.model:get("skipAnimation")
	state="Select";surface.active=true;oddsOpen=false;showArt=false;layer.Visible=true''')
after('        attr("S1Owned",table.concat(owned,","))\n','''        local hasSkip=session:owns("skip")
        sf:SetAttribute("ShopS1SkipOwned",hasSkip)
        if settings.setSkipOwned then settings.setSkipOwned(hasSkip) end
''')
after('local saleErrorReceipt\n','local autoPreviewText\n')
after('''	sf:SetAttribute("MockQuantity",quantity)
''','''	-- Safety-only Auto-Sell decision for this revealed mock item. A match
	-- never sells, credits, removes, or changes the current manual receipt.
	local allowed,why=settings.model:shouldAutoSell({rarity=pool[itemIndex][2],unitRap=currentStack.unit,locked=false,protected=false})
	autoPreviewText=settings.model:get("autoSell") and (allowed and "Auto-Sell preview: would sell" or "Auto-Sell preview: would keep") or nil
	sf:SetAttribute("SettingsAutoSellLast",why)
	sf:SetAttribute("SettingsAutoSellReceipt",receipt)
''')
rep('kicker.Text=saleErrorReceipt==receipt and "Sale exceeds wallet limit" or "YOU UNBOXED.."','kicker.Text=saleErrorReceipt==receipt and "Sale exceeds wallet limit" or autoPreviewText or "YOU UNBOXED.."')
rep('''		local wink=not f.reduced and s>0 and s<1 and n>=5
		local spark=not f.reduced and (f.spark or 0)>.005''','''		local particlesAllowed=settings.model:get("particles")
		local wink=particlesAllowed and not f.reduced and s>0 and s<1 and n>=5
		local spark=particlesAllowed and not f.reduced and (f.spark or 0)>.005''')
rep('''    local function burst(host,w,h)
        if cx.reduced() then return end''','''    local function burst(host,w,h)
        if cx.reduced() or not settings.model:get("particles") then return end''')
rep('if not RebirthAudio.play(sf,fallback) then fallback() end','''-- Native waveform cannot join a SoundGroup. Use the original bundled
    -- arrangement through the UI bus whenever its effective gain is reduced.
    if settings.model:get("masterVolume")*settings.model:get("uiVolume")<10000
        or not RebirthAudio.play(sf,fallback) then fallback() end''')
w=(D/'SettingsWiring.luau').read_text().replace('__SETTINGS_EFFECTS__',effects).replace('__SETTINGS_VIEW__',view)
rep('\nlayout()\nsf:SetAttribute("Ready",true)\n','\n'+w+'\nlayout()\nsf:SetAttribute("Ready",true)\n')
assert ']]>' not in s and 'opts.Visible' not in s and 'QA_SettingsFixture' not in s
asset=s.replace('__SETTINGS_QA__','').encode()
place=old[:i]+asset+old[j:]
assert place[:i]+old[i:j]+place[i+len(asset):]==old
out=D/'release';out.mkdir(exist_ok=True)
name='Ticket Deck v4 - Settings S1'
p=out/(name+'.rbxlx');p.write_bytes(place)
(out/'CaseClicker.SettingsS1.client.luau').write_bytes(asset)
archive=out/(name+'.zip')
with zipfile.ZipFile(archive,'w') as z:
 info=zipfile.ZipInfo(p.name,(2026,12,17,15,47,0))
 z.writestr(info,place,compress_type=zipfile.ZIP_DEFLATED,compresslevel=6)
with zipfile.ZipFile(archive) as z:assert z.namelist()==[p.name] and z.read(p.name)==place
qaPath=D/'qa';qaPath.mkdir(exist_ok=True)
fixture=(D/'SettingsQA.luau').read_text()
q=s.replace('__SETTINGS_QA__',fixture).encode()
assert q.replace(fixture.encode(),b'')==asset
qa=old[:i]+q+old[j:]
(qaPath/'Settings S1 - QA.rbxlx').write_bytes(qa)
proof=dict(backup=sha(old),place=sha(place),zip=sha(archive.read_bytes()),client=sha(asset),qa=sha(qa),
 unchanged_xml_outside_client=sha(old[:i]+old[j:]),mock_only=True,view=sha(view.encode()),model=sha(model.encode()))
(out/'assembly.json').write_text(json.dumps(proof,indent=2)+'\n')
print(json.dumps(proof,indent=2))
