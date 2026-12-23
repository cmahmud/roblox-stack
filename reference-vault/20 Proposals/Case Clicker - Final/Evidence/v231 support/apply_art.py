"""Case Clicker v2.3.1 native artwork. Pure transformation of exact place script sources."""
from pathlib import Path
HERE=Path(__file__).resolve().parent
def one(s,a,b):
    assert s.count(a)==1,'art anchor absent/duplicated: '+a[:130]
    return s.replace(a,b,1)
def apply(src):
    hud=next(k for k in src if k.endswith('/TicketDeckV4'))
    boot='ServerScriptService/Services/Bootstrap'
    src[boot]=one(src[boot],'local registry = PoolRegistry.get()\n','local registry = PoolRegistry.get()\n'+(HERE/'art_hints.luau').read_text())
    s=src[hud]
    s=one(s,'local function collectibleImage(host,entry,old,observe)','local function collectibleImage(host,entry,old,observe,pendingLabel)')
    s=one(s,'fallback.Visible=not loaded and expired','''fallback.Visible=not loaded and (expired or pendingLabel==true)
        if pendingLabel then fallback.Text=expired and "Artwork unavailable" or "Loading…" end''')
    a=s.index('-- One worker and at most 16 temporary image probes.')
    b=s.index('local left,right,center=',a)
    s=s[:a]+(HERE/'art_warm.luau').read_text()+s[b:]
    a=s.index('-- Show disclosure only after the native visible thumbnails load.')
    b=s.index('-- Reusable, bounded row pool:',a)
    s=s[:a]+(HERE/'art_reveal.luau').read_text()+'\n'+s[b:]
    s=one(s,'local function bounds()','local function bounds(forState)')
    s=one(s,'local opening=state~="Select"\n\tif state=="Quantity" then','local layoutState=forState or state\n\tlocal opening=layoutState~="Select"\n\tif layoutState=="Quantity" then')
    s=one(s,'if state=="Select" then renderSelection(w,h)' ,'if state=="Select" then caseThumbWarm.select(index);renderSelection(w,h)')
    s=one(s,'local parts,tier,hero={},nil,nil','local parts,tier,hero={},nil,nil\n    local primes={}')
    s=one(s,'box(parking,x+math.round(w*.5)-15,y+8,30,30)','box(parking,-4,-4,1,1) -- Mounted off-canvas; unrevealed heroes never peek through the case.')
    # Rebuilds park real labels before destroying the old UI. Prepare the actual
    # labels once / receipt, hand those same loaded labels to reel and summary.
    a=s.index('    function api.takeSamples(index,hosts)')
    b=s.index('    function api.hero(entry,host)',a)
    s=s[:a]+'''    function api.prepare(index,stripEntries,groups,withReel,visibleCount)
        tier=index;purgeSamples()
        for _,art in pairs(primes) do art:Destroy() end
        table.clear(primes)
        if withReel then
            for i=1,math.min(reelSlots,#stripEntries) do
                parts[i]=create(stripEntries[i])
                move(parts[i],parking)
            end
        end
        if groups then
            for i=1,math.min(visibleCount,#groups) do
                local entry=pool[groups[i][1]]
                if entry then
                    local art=collectibleImage(parking,entry,nil,nil,true)
                    scale(art,0,0,1,1)
                    primes[entry.assetId]=art
                end
            end
        end
    end
    function api.resultArt(host,entry)
        local art=primes[entry.assetId]
        if art then
            primes[entry.assetId]=nil
            art.Parent=host
            art.ZIndex=host.ZIndex+1
            local pic=art:FindFirstChild("NativeCopyThumbnail")
            if pic then pic.ZIndex=art.ZIndex+1 end
            local placeholder=art:FindFirstChild("ImageStatus")
            if placeholder and pic then placeholder.ZIndex=pic.ZIndex+1 end
            return art
        end
        return collectibleImage(host,entry,nil,nil,true)
    end
    function api.ready()
        local function actual(art)
            local p=art and art:FindFirstChild("NativeCopyThumbnail")
            return p~=nil and p.IsLoaded
        end
        if not hero or not actual(hero.art) then return false end
        for _,part in pairs(parts) do if not actual(part.art) then return false end end
        for _,art in pairs(primes) do if not actual(art) then return false end end
        return true
    end
    function api.takeSamples(index,hosts)
        for i,part in pairs(parts) do if hosts[i] then move(part,hosts[i]) end end
        strip.Visible=false
    end
'''+s[b:]
    s=one(s,'strip.Visible=false;tier=nil;purgeSamples()','''strip.Visible=false;tier=nil;purgeSamples()
        for _,art in pairs(primes) do art:Destroy() end
        table.clear(primes)''')
    s=one(s,'\tcaseThumbWarm.begin(sample.entry,nextStrip,r.groups)','''	local _,_,_,height=bounds("Reward")
	local visibleCount=caseThumbWarm.visibleCount(height)
	caseArt.prepare(index,nextStrip,r.groups,not (instant or skipAnim or r.skipApplied==true),visibleCount)
	caseThumbWarm.begin(sample.entry,nextStrip,r.groups,visibleCount)
	sf:SetAttribute("CaseArtReceiptId",r.id)
	sf:SetAttribute("CaseArtRevealMode",(instant or skipAnim or r.skipApplied==true) and "skip" or "normal")
	sf:SetAttribute("CaseArtRevealState","pending")
	sf:SetAttribute("CaseArtWaitMs",nil);sf:SetAttribute("CaseSkipVeilMs",nil)''')
    s=one(s,'local pic=collectibleImage(hero,e);scale(pic,0,0,1,1);hero.ClipsDescendants=true','local pic=caseArt.resultArt(hero,e);scale(pic,0,0,1,1);hero.ClipsDescendants=true')
    s=one(s,'\tlocal reduceQueued=false\n\tanimation=OpeningMotion.Begin','''	-- A receipt is already committed. Hold the closed case for cold assets,
	-- not a blank winner in a completed fast/normal spin. No roll or second charge.
	local started=os.clock()
	if not caseArt.ready() then
		local tip=label(panel,"PreparingCaseArt","Preparing artwork…","bold",14,text)
		box(tip,0,math.max(0,panel.AbsoluteSize.Y-26),panel.AbsoluteSize.X,24)
		tip.Visible=false;tip.ZIndex=10
		while active("Opening") and receipt==id and not caseArt.ready() and os.clock()-started<12 do
			task.wait(.03)
			if tip.Parent and os.clock()-started>.20 then tip.Visible=true end
		end
		if tip.Parent then tip:Destroy() end
	end
	if not active("Opening") or receipt~=id then return end
	sf:SetAttribute("CaseArtWaitMs",math.round((os.clock()-started)*1000))
	q3OpenLockEnd=os.clock()+OpeningMotion.Duration(index,reduced(),openingDuration)
	local reduceQueued=false
	animation=OpeningMotion.Begin''')
    s=one(s,'revealPictures(host,list,3,y0,bw-6,sh,nil)','revealPictures(host,list,3,y0,rh-3,sh,nil) -- veil only the art gutter, never a row action')
    s=one(s,'sf:SetAttribute("CaseArtWaitMs",nil);sf:SetAttribute("CaseSkipVeilMs",nil)','sf:SetAttribute("CaseArtWaitMs",nil);sf:SetAttribute("CaseSkipVeilMs",nil);sf:SetAttribute("CaseArtPreloadState",nil)')
    s=one(s,'sf:SetAttribute("CaseArtWaitMs",math.round((os.clock()-started)*1000))','sf:SetAttribute("CaseArtWaitMs",math.round((os.clock()-started)*1000))\n\tsf:SetAttribute("CaseArtPreloadState",caseArt.ready() and "ready" or "timeout")')
    src[hud]=s
    return src
