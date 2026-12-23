from hashlib import sha256
from pathlib import Path
import difflib,json,re

D=Path(__file__).resolve().parent
backup=D/'Balanced 284b - verified backup.rbxlx'
before=backup.read_bytes()
digest=lambda data:sha256(data).hexdigest()
assert digest(before)=='284b0785910de9cbe5f1273461dd96b8943b4ac09de94b3af83ccb7893933b5d'
matches=list(re.finditer(rb'<ProtectedString name="Source"><!\[CDATA\[(.*?)\]\]></ProtectedString>',before,re.S))
key=[m for m in matches if b'local function mountSessionCases()' in m[1] and b'local OfficialRegistry=(function()' in m[1]]
assert len(key)==1,(len(key),len(matches))
m=key[0]
old=s=m[1].decode('utf-8')
def sub(a,b):
    global s
    assert s.count(a)==1,(a[:180],s.count(a))
    s=s.replace(a,b,1)

sub('local function collectibleImage(host,entry,old)', '''local function collectibleUri(entry)
    assert(OfficialRegistry.byId[entry.localId]==entry)
    return ("rbxthumb://type=Asset&id=%s&w=150&h=150"):format(entry.assetId)
end
local function collectibleImage(host,entry,old)''')
sub('''    local art=frame(host,"CopyArtwork",C("303237"),.12)''','''    local art=frame(host,"CopyArtwork",C("303237"),.12)''')
a=s.index('    local pending=label(art,"ImageStatus"')
b=s.index('    return art\nend',a)
s=s[:a]+'''    -- Real item immediately; do not turn a cold or failed thumbnail into a row of spinners.
    local fallbackColors={"CCD8FF","C6EED4","FFD8D4","F9E2A3","32364B","EBCEF9","FFDAB8"}
    local rarity=entry[2]
    local fallback=label(art,"ImageStatus",entry[1],"bold",10,rarity==5 and white or C("222736"))
    fallback.BackgroundTransparency=0;fallback.BackgroundColor3=C(fallbackColors[rarity])
    fallback.ZIndex=pic.ZIndex+1;fallback.TextWrapped=true;fallback.TextScaled=true
    scale(fallback,.035,.035,.93,.93)
    local cap=Instance.new("UITextSizeConstraint")
    cap.MinTextSize=7;cap.MaxTextSize=19;cap.Parent=fallback
    local expired=false
    local function show()
        if not art.Parent or not fallback.Parent or not pic.Parent then return end
        local loaded=pic.IsLoaded==true
        fallback.Visible=not loaded
        art:SetAttribute("ThumbnailState",loaded and "loaded" or expired and "unavailable" or "pending")
    end
    pic:GetPropertyChangedSignal("IsLoaded"):Connect(show)
    pic.Image=collectibleUri(entry)
    show()
    task.delay(12,function() expired=true;show() end)
'''+s[b:]
needle='local odds=OfficialRegistry.odds\nlocal left,right,center='
sub(needle,'''local odds=OfficialRegistry.odds
local reelSlots=16
local function decoyEntry(tier,slot)
    local total=OfficialRegistry.total(tier)
    local sampleTicket=math.floor((slot-.5)*total/reelSlots)+1
    return pool[assert(OfficialRegistry.atTicket(tier,sampleTicket))]
end
-- Both native waits run off the render/opening clock. One winner flight is independent
-- of one four-image decoy flight. Only the newest unsent winner and selected tier queue survive.
local function makeThumbnailWarmer(preload,defer,now)
    local selected,cursor
    local decoyBusy,winnerBusy=false,false
    local pendingWinner
    local inFlight,recent,order={},{},{}
    local function track(uris)
        for _,uri in ipairs(uris) do inFlight[uri]=true end
    end
    local function completed(uris)
        for _,uri in ipairs(uris) do
            inFlight[uri]=nil
            if recent[uri] then table.remove(order,table.find(order,uri)) end
            recent[uri]=now()
            order[#order+1]=uri
            if #order>128 then recent[table.remove(order,1)]=nil end
        end
    end
    local function ready(uri)
        return not inFlight[uri] and (recent[uri]==nil or now()-recent[uri]>=60)
    end
    local pumpDecoys,pumpWinner
    pumpDecoys=function()
        if decoyBusy or winnerBusy or pendingWinner or selected==nil then return end
        if cursor>reelSlots then return end
        -- Coalesce resize and rapid case changes; the deferred turn reads the latest selection.
        decoyBusy=true
        defer(function()
            local uris,seen={},{}
            if selected and not winnerBusy and not pendingWinner then
                while cursor<=reelSlots and #uris<4 do
                    local uri=collectibleUri(decoyEntry(selected,cursor))
                    cursor+=1
                    if not seen[uri] and ready(uri) then
                        seen[uri]=true;uris[#uris+1]=uri
                    end
                end
            end
            if #uris>0 then
                track(uris)
                pcall(preload,uris)
                completed(uris)
            end
            decoyBusy=false
            pumpWinner()
            pumpDecoys()
        end)
    end
    pumpWinner=function()
        if winnerBusy or not pendingWinner then return end
        local uri=pendingWinner
        pendingWinner=nil
        if inFlight[uri] then return end -- exact URI request already in flight (also covers a matching decoy)
        winnerBusy=true
        local uris={uri}
        track(uris)
        defer(function()
            pcall(preload,uris)
            completed(uris)
            winnerBusy=false
            pumpWinner()
            pumpDecoys()
        end)
    end
    return {
        select=function(tier)
            if selected==tier then return end
            selected=tier;cursor=1
            pumpDecoys()
        end,
        winner=function(entry)
            pendingWinner=collectibleUri(entry)
            pumpWinner()
        end,
        clear=function()
            selected=nil;pendingWinner=nil
            -- Do not spawn a replacement flight to work around a hung native yield.
        end,
    }
end
local function preloadCaseThumbnails(uris)
    local probes={}
    local ok=pcall(function()
        for _,uri in ipairs(uris) do
            local probe=Instance.new("ImageLabel")
            probes[#probes+1]=probe
            probe.Visible=false
            probe.Image=uri
        end
        game:GetService("ContentProvider"):PreloadAsync(probes)
    end)
    for _,probe in ipairs(probes) do probe:Destroy() end
    return ok
end
local caseThumbWarm=makeThumbnailWarmer(preloadCaseThumbnails,task.defer,os.clock)
local left,right,center=''')
sub('local openingSeconds = 8\nlocal settleSeconds = .52\nlocal reelTiles = 96','local openingSeconds,fastestSeconds = 8,3\nlocal settleSeconds = .52\nlocal reelTiles = 96')
sub('''function Motion.Duration(tier,reduced) return if reduced then reducedEnd else forTier(tier).finish end
function Motion.ReelTravel() return reelTiles end''','''function Motion.Duration(tier,reduced,requested)
    if reduced then return reducedEnd end
    if type(requested)~="number" or requested~=requested then requested=openingSeconds end
    return math.clamp(requested,fastestSeconds,forTier(tier).finish)
end
function Motion.ReelTravel(duration)
    return math.round(reelTiles*Motion.Duration(nil,false,duration)/openingSeconds)
end''')
sub('''function Motion.Sample(tier,elapsed,reduced)
	local p=forTier(tier)
	local t=math.max(0,elapsed)''','''function Motion.Sample(tier,elapsed,reduced,duration)
	local p=forTier(tier)
	local seconds=math.max(0,elapsed)
	local length=Motion.Duration(tier,reduced,duration)
	local t=reduced and seconds or (seconds>=length and p.finish or seconds*(p.finish/length))''')
sub('return {elapsed=t,latchA=1','return {elapsed=seconds,latchA=1')
sub('return {elapsed=t,latchA=a','return {elapsed=seconds,latchA=a')
sub('-- Begin({tier=string|1..7,reduced=bool,ticks=number,callbacks={','-- Begin({tier=string|1..7,reduced=bool,duration=seconds,ticks=number,callbacks={')
sub('''	local speed=math.clamp(config.speed or 1,1,1.15)
	local reduced=config.reduced==true''','''	local standardDuration=Motion.Duration(config.tier,false,config.duration)
	local phaseScale=standardDuration/openingSeconds
	local reduced=config.reduced==true''')
sub('''	local function slot(t,id,pitch,gain)
		if elapsed<t''','''	local function slot(t,id,pitch,gain)
		t*=phaseScale
		if elapsed<t''')
sub('lastFrame=Motion.Sample(config.tier,t,reduced)','lastFrame=Motion.Sample(config.tier,t,reduced,standardDuration)')
sub('stepFrame(Motion.Duration(config.tier,reduced))','stepFrame(Motion.Duration(config.tier,reduced,standardDuration))')
sub('''		elapsed+=math.max(0,dt)*(reduced and 1 or speed)
		local f=stepFrame(elapsed)''','''		local length=reduced and reducedEnd or standardDuration
		local nextElapsed=elapsed+math.max(0,dt)
		elapsed=nextElapsed>=length-1e-9 and length or nextElapsed
		local f=stepFrame(elapsed)''')
sub('elapsed-lastTick>=minTickInterval*speed and elapsed<p.lock-tickGate','elapsed-lastTick>=minTickInterval and elapsed<p.lock*phaseScale-tickGate')
sub('''	if state=="Select" then renderSelection(w,h)
	elseif state=="Quantity" then renderQuantity(w,h)''','''	if state=="Select" then caseThumbWarm.select(index);renderSelection(w,h)
	elseif state=="Quantity" then caseThumbWarm.select(index);renderQuantity(w,h)''')
sub('''local reelSlots=16
local resultVersion,stampReceipt,noAskReceipt=0,0,nil
local winner=6+OpeningMotion.ReelTravel()''','''local resultVersion,stampReceipt,noAskReceipt=0,0,nil
local openingDuration=OpeningMotion.Duration(nil,false)
local winner=6+OpeningMotion.ReelTravel(openingDuration)''')
sub('''	committedWinner=itemIndex
	setCaseBux(remaining)''','''	committedWinner=itemIndex
	openingDuration=OpeningMotion.Duration(index,false,upgrade.model and upgrade.model:quote("speed").value)
	winner=6+OpeningMotion.ReelTravel(openingDuration)
	-- Request the exact committed item's native URI immediately, even without visible artwork.
	caseThumbWarm.winner(sample.entry)
	sf:SetAttribute("CaseOpeningDurationSeconds",instant and 0 or OpeningMotion.Duration(index,reduced(),openingDuration))
	setCaseBux(remaining)''')
sub('''		local total=OfficialRegistry.total(index)
		local sampleTicket=math.floor((slot-.5)*total/reelSlots)+1
		local i=assert(OfficialRegistry.atTicket(index,sampleTicket))
		slips[slot]=buildSlip("Decoy"..slot,i,false)''','''		slips[slot]=buildSlip("Decoy"..slot,decoyEntry(index,slot))''')
sub('local function buildSlip(labelIndex,i,isHero)\n\t\tlocal palette=fields[pool[i][2]]','local function buildSlip(labelIndex,entry)\n\t\tlocal palette=fields[entry[2]]')
sub('local image=collectibleImage(art,pool[i])','local image=collectibleImage(art,entry)')
sub('local hero,heroArt,lens=buildSlip(winner,itemIndex,true)','local hero,heroArt,lens=buildSlip(winner,pool[itemIndex])')
sub('''	-- Live hero and atlas share their reel crop. Only the centered winner
	-- grows to fill the wider area revealed when the ticket unfolds.''','''	-- Native hero and decoys share their reel crop and exact-name fallback.
	-- Only the centered winner grows to fill the unfolded ticket.''')
sub('The single live 3D hero grows on the pointer.','The single native image card grows at the pointer.')
sub('OpeningMotion.Sample(index,OpeningMotion.Duration(index,false),false)','OpeningMotion.Sample(index,openingDuration,false,openingDuration)')
sub('OpeningMotion.Sample(index,0,reduced())','OpeningMotion.Sample(index,0,reduced(),openingDuration)')
sub('ticks=winner-6,speed=upgrade.model and OpeningMotion.Duration(index,false)/upgrade.model:quote("speed").value or 1,','ticks=winner-6,duration=openingDuration,')
sub('if active("Opening") and receipt==id and animation then animation:Reduce() end','''if active("Opening") and receipt==id and animation then
					sf:SetAttribute("CaseOpeningDurationSeconds",OpeningMotion.Duration(index,true))
					animation:Reduce()
				end''')
sub('''surface.hide=function()
	quantityDraft=nil;refreshQuantity=nil
	halt();state="Closed";oddsOpen=false;showArt=false;surface.active=false;surface.narrow=false''','''surface.hide=function()
	quantityDraft=nil;refreshQuantity=nil
	caseThumbWarm.clear()
	halt();state="Closed";oddsOpen=false;showArt=false;surface.active=false;surface.narrow=false''')
sub('description="Shorten the opening animation.", price=1000, step=1000, base=80, gain=-1, limit=3','description="0.5 seconds faster per level (minimum 3.0 s).", price=1000, step=1000, base=80, gain=-5, limit=10')
sub('local value = item.base + item.gain * purchases','local value = item.base + item.gain * (item.limit and math.min(purchases,item.limit) or purchases)')
assert '<![CDATA[' not in s and ']]>' not in s
new=s.encode()
candidate=before[:m.start(1)]+new+before[m.end(1):]
assert candidate[:m.start(1)]+m[1]+candidate[m.start(1)+len(new):]==before
output=D/'Case Clicker - Main Native Thumbnail and Speed Review 2.rbxlx'
assert not output.exists() or output.read_bytes()==candidate
output.write_bytes(candidate)
(D/'TicketDeckThumbnailSpeed.client.luau').write_text(s)
(D/'thumbnail-speed.diff').write_text(''.join(difflib.unified_diff(old.splitlines(keepends=True),s.splitlines(keepends=True),fromfile='TicketDeckV4/balanced',tofile='TicketDeckV4/thumbnail-speed')))
report={'baselineSha256':digest(before),'candidateSha256':digest(candidate),'sourceSha256':digest(new),'unchangedOutsideExactClientCData':True,'backupPath':str(backup),'candidatePath':str(output),'maxQueuedDecoySelection':16,'maxActiveDecoyBatch':4,'maxActiveWinnerBatch':1,'normalSeconds':8,'fastestSeconds':3,'speedLevels':10,'reducedMotionSeconds':.2}
(D/'thumbnail-speed-report.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report))

