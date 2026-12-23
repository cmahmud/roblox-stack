from hashlib import sha256
from pathlib import Path
import difflib,json,re

D=Path(__file__).resolve().parent
before=(D/'Thumbnail Speed 27ee - verified backup.rbxlx').read_bytes()
digest=lambda data:sha256(data).hexdigest()
assert digest(before)=='27eeae391fe2f27930ac0af0192cb3a422fa878f88d99d4ab15bff26e2503280'
m,=[m for m in re.finditer(rb'<ProtectedString name="Source"><!\[CDATA\[(.*?)\]\]></ProtectedString>',before,re.S) if b'local function mountSessionCases()' in m[1] and b'local OfficialRegistry=(function()' in m[1]]
old=s=m[1].decode()
def sub(a,b):
 global s
 assert s.count(a)==1,(a[:200],s.count(a))
 s=s.replace(a,b,1)
sub('local function collectibleImage(host,entry,old)','local function collectibleImage(host,entry,old,observe)')
sub('''    pic:GetPropertyChangedSignal("IsLoaded"):Connect(show)
    pic.Image=collectibleUri(entry)''','''    pic:GetPropertyChangedSignal("IsLoaded"):Connect(show)
    if observe then observe(show) end
    pic.Image=collectibleUri(entry)''')
sub('local reelSlots=16','local reelSlots=8')
a=s.index('-- Both native waits run off the render/opening clock.')
b=s.index('local left,right,center=',a)
s=s[:a]+'''-- One independent best-effort ContentProvider call for the winner. Decoys use
-- the actual persistent rendered labels, not detached throwaway preload objects.
local function makeWinnerWarmer(preload,defer)
    local queued,busy
    local function pump()
        if not queued or busy then return end
        local uri=queued
        busy=uri;queued=nil
        defer(function()
            pcall(preload,uri)
            busy=nil
            pump()
        end)
    end
    return {
        winner=function(entry)
            local uri=collectibleUri(entry)
            if busy==uri then queued=nil;return end
            queued=uri;pump()
        end,
        clear=function() queued=nil end,
    }
end
local function preloadWinnerThumbnail(uri)
    local probe=Instance.new("ImageLabel")
    pcall(function()
        probe.Visible=false
        probe.Image=uri
        game:GetService("ContentProvider"):PreloadAsync({probe})
    end)
    probe:Destroy()
end
local caseThumbWarm=makeWinnerWarmer(preloadWinnerThumbnail,task.defer)
'''+s[b:]
sub('''local panel=frame(layer,"CasePanel",paper,0);panel.Active=true
local state,index="Closed",1''','''local panel=frame(layer,"CasePanel",paper,0);panel.Active=true;panel.ZIndex=2
local function makeCaseArt(layer,screen)
    -- Independent from the panel's rebuild lifecycle. Samples are actually painted
    -- while choosing/confirming; their exact same ImageLabels then enter the reel.
    local parking=frame(layer,"CaseThumbnailParking",paper,1)
    parking.ClipsDescendants=true;parking.ZIndex=1
    local strip=frame(layer,"PossibleRewards",paper,.04)
    strip.ZIndex=3;strip.ClipsDescendants=true;strip.Visible=false
    local title=readout(strip,"Caption","Possible rewards · examples only",0,0,1,1,15,text,Enum.Font.SourceSansBold)
    local tiles={}
    local parts,tier,hero={},nil,nil
    local function move(part,host)
        part.art.Parent=host
        scale(part.art,0,0,1,1)
        part.refresh()
    end
    local function create(entry)
        local part={entry=entry}
        part.art=collectibleImage(parking,entry,nil,function(fn) part.refresh=fn end)
        scale(part.art,0,0,1,1)
        return part
    end
    local function purgeSamples()
        for _,p in ipairs(parts) do p.art:Destroy() end
        table.clear(parts)
    end
    local function useTier(newTier)
        if tier==newTier then return end
        purgeSamples();tier=newTier
        for i=1,reelSlots do parts[i]=create(decoyEntry(tier,i)) end
    end
    local function heroFor(entry)
        if hero and hero.entry~=entry then hero.art:Destroy();hero=nil end
        if not hero then hero=create(entry) end
        return hero
    end
    local api={}
    function api.park()
        strip.Visible=false
        for _,part in ipairs(parts) do move(part,parking) end
        if hero then move(hero,parking) end
    end
    function api.anchor(x,y,w)
        box(parking,x+math.round(w*.5)-15,y+8,30,30)
    end
    function api.strip(index,x,y,w,h)
        useTier(index)
        strip.Visible=true;box(strip,x,y,w,h)
        box(title,5,0,w-10,19)
        local chip=math.max(12,math.min(h-21,math.floor((w-12-(reelSlots-1)*4)/reelSlots)))
        local x0=math.floor((w-reelSlots*chip-(reelSlots-1)*4)*.5)
        for i,part in ipairs(parts) do
            local tile=tiles[i]
            if not tile then
                tile=frame(strip,"PossibleReward"..i,ink,1)
                tiles[i]=tile
            end
            box(tile,x0+(i-1)*(chip+4),19,chip,chip)
            move(part,tile)
        end
    end
    function api.takeSamples(index,hosts)
        useTier(index)
        for i,part in ipairs(parts) do
            move(part,assert(hosts[i]))
        end
        strip.Visible=false
    end
    function api.hero(entry,host)
        local part=heroFor(entry)
        if host then move(part,host) end
        return part.art
    end
    function api.clear()
        strip.Visible=false;tier=nil;purgeSamples()
        if hero then hero.art:Destroy();hero=nil end
        screen:SetAttribute("CaseSampleThumbnailsLoaded",0)
        screen:SetAttribute("CaseWinnerThumbnailLoaded",false)
    end
    function api.refresh()
        local loaded=0
        for _,part in ipairs(parts) do
            part.refresh()
            if part.art:GetAttribute("ThumbnailState")=="loaded" then loaded+=1 end
        end
        if hero then hero.refresh() end
        if screen:GetAttribute("CaseSampleThumbnailsLoaded")~=loaded then
            screen:SetAttribute("CaseSampleThumbnailsLoaded",loaded)
        end
        local winnerLoaded=hero~=nil and hero.art:GetAttribute("ThumbnailState")=="loaded"
        if screen:GetAttribute("CaseWinnerThumbnailLoaded")~=winnerLoaded then
            screen:SetAttribute("CaseWinnerThumbnailLoaded",winnerLoaded)
        end
    end
    return api
end
local caseArt=makeCaseArt(layer,sf)
local state,index="Closed",1
do
    -- Allow cached/moved images to prove actual readiness even if an IsLoaded
    -- notification is late. Sample only nine labels and only while Cases is open.
    local last=0
    RS.RenderStepped:Connect(function(dt)
        if state=="Closed" then last=0;return end
        last+=dt
        if last<.15 then return end
        last=0
        caseArt.refresh()
    end)
end''')
sub('''	panel:ClearAllChildren();applyFrame=nil;refreshQuantity=nil
	local x,y,w,h,small=bounds()''','''	caseArt.park()
	panel:ClearAllChildren();applyFrame=nil;refreshQuantity=nil
	local x,y,w,h,small=bounds()
	caseArt.anchor(x,y,w)''')
sub('''	if state=="Select" then caseThumbWarm.select(index);renderSelection(w,h)
	elseif state=="Quantity" then caseThumbWarm.select(index);renderQuantity(w,h)''','''	if state=="Select" then renderSelection(w,h)
	elseif state=="Quantity" then renderQuantity(w,h)''')
sub('''    local body=h-48-fh
    local stack=hero>0''','''    local body=h-48-fh
    local minTap=UIS.TouchEnabled and 48 or 36
    local sampleH=body>=minTap+43 and math.clamp(body-minTap,43,62) or 0
    if sampleH>0 then
        body-=sampleH
        if not wide and body<84+minTap then hero=0 end
        if hero>0 then hero=math.min(hero,body-minTap) end
        count=math.clamp(math.floor((body-hero)/minTap),1,#names)
        step=math.min(step,math.floor((body-hero)/count))
        caseArt.strip(index,panel.Position.X.Offset,panel.Position.Y.Offset+48+body,w,sampleH)
    end
    local stack=hero>0''')
sub('''    panel.Position=UDim2.fromOffset(x,y)
end
for _,property in ipairs({"OnScreenKeyboardPosition","OnScreenKeyboardVisible"}) do''','''    panel.Position=UDim2.fromOffset(x,y)
    local w,h=panel.Size.X.Offset,panel.Size.Y.Offset
    caseArt.anchor(x,y,w)
    if d.focused and UIS.OnScreenKeyboardVisible then
        caseArt.park();return
    end
    local floor=math.min(root.AbsoluteSize.Y-4,deck.Visible and deck.Position.Y.Offset-5 or math.huge)
    local stripH=51
    if y+h+stripH+4<=floor then caseArt.strip(index,x,y+h+4,w,stripH)
    else caseArt.park() end
end
for _,property in ipairs({"OnScreenKeyboardPosition","OnScreenKeyboardVisible"}) do''')
sub("""	cancel.NextSelectionRight=submit;submit.NextSelectionLeft=cancel
	updates()
	if not instant then prepareWithoutView(index) end""","""	cancel.NextSelectionRight=submit;submit.NextSelectionLeft=cancel
	updates()
	positionQuantity()
	if not instant then prepareWithoutView(index) end""")
sub('''	caseThumbWarm.winner(sample.entry)
	sf:SetAttribute("CaseOpeningDurationSeconds"''','''	caseArt.hero(sample.entry) -- mounted before any motion or result widget
	caseThumbWarm.winner(sample.entry)
	sf:SetAttribute("CaseOpeningDurationSeconds"''')
sub('local full=math.min(w,10*chip)','local full=math.min(w,7*chip)')
sub('''		local image=collectibleImage(art,entry)
		scale(image,0,0,1,1)
		slip.Visible=false
		return slip,art,image
	end
	for slot=1,reelSlots do
		slips[slot]=buildSlip("Decoy"..slot,decoyEntry(index,slot))
	end
	local hero,heroArt,lens=buildSlip(winner,pool[itemIndex])''','''		slip.Visible=false
		return slip,art
	end
	local hosts={}
	for slot=1,reelSlots do
		slips[slot],hosts[slot]=buildSlip("Decoy"..slot,decoyEntry(index,slot))
	end
	local hero,heroArt=buildSlip(winner,pool[itemIndex])
	local mounted=false''')
sub('''		if not group.Visible then return 0 end
		local r=f.reel or 0''','''		if not group.Visible then return 0 end
		if not mounted then
			mounted=true
			caseArt.takeSamples(index,hosts)
			caseArt.hero(pool[itemIndex],heroArt)
		end
		local r=f.reel or 0''')
sub('local first=math.floor(edgeL/chip)','local first=math.floor((edgeL+(t>0 and grow or 0))/chip)')
sub('fixed window of 16 decoy frames','fixed window of eight previously rendered decoy frames')
sub('''	local renderRibbon=not instant and makeRibbon(panel,w,room,middle,chip,lip)
	local particles=not instant and glowFx(panel,metal,index)''','''	local renderRibbon=not instant and makeRibbon(panel,w,room,middle,chip,lip)
	-- Keep actual sample art painting even during the cold-start hinge stage.
	if isOpening then
		local sampleH=math.min(55,math.floor(paperH*.33))
		local rowW=math.min(middle-10,360)
		caseArt.strip(index,panel.Position.X.Offset+math.floor((w-rowW)*.5),
			panel.Position.Y.Offset+paperH-sampleH-3,rowW,sampleH)
	end
	local particles=not instant and glowFx(panel,metal,index)''')
sub('''		local vp,shown
		swapPrize=function()
			if shown==itemIndex then return end
			shown=itemIndex
			vp=collectibleImage(art,pool[itemIndex],vp)
			scale(vp,0,0,1,1)
		end''','''		swapPrize=function()
			caseArt.hero(pool[itemIndex],art)
		end''')
sub('''	caseThumbWarm.clear()
	halt();state="Closed"''','''	caseThumbWarm.clear()
	caseArt.clear()
	halt();state="Closed"''')
sub('description="0.5 seconds faster per level (minimum 3.0 s).", price=1000, step=1000, base=80, gain=-5, limit=10','description="0.1 seconds faster per level (minimum 3.0 s).", price=1000, step=1000, base=80, gain=-1, limit=50')
new=s.encode()
assert '<![CDATA[' not in s and ']]>' not in s
candidate=before[:m.start(1)]+new+before[m.end(1):]
assert candidate[:m.start(1)]+m[1]+candidate[m.start(1)+len(new):]==before
out=D/'Case Clicker - Main Native Thumbnail and Speed Review 3 - Fifty Speed Levels.rbxlx'
assert not out.exists() or out.read_bytes()==candidate
out.write_bytes(candidate)
(D/'TicketDeckVisibleThumbnail.client.luau').write_bytes(new)
(D/'visible-thumbnails.diff').write_text(''.join(difflib.unified_diff(old.splitlines(keepends=True),s.splitlines(keepends=True),fromfile='TicketDeckV4/review2',tofile='TicketDeckV4/review3')))
r={'baselineSha256':digest(before),'candidateSha256':digest(candidate),'sourceSha256':digest(new),'unchangedOutsideExactClientCData':True,'candidatePath':str(out),'renderSampleLimit':8,'maxLiveCaseArt':9,'sourceSiblings':'TicketDeckVisibleThumbnail.client.luau; visible-thumbnails.diff'}
(D/'visible-thumbnails-report.json').write_text(json.dumps(r,indent=2)+'\n')
print(json.dumps(r))

