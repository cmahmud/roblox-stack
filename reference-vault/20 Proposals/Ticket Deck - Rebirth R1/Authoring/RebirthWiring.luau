-- Rebirth R1 stock controller. This DO block owns view lifetime, not a second wallet.
do
local function shortRebirth(v)
    if type(v)=="number" then return compact(v) end
    if type(v)~="string" or v:match("[^0-9]") then return "—" end
    local exponent=#v-1
    local suffix=({"M","B","T","QD","QN","SX","SP","OC","NO","DC","UD","DD","TD"})[math.floor(exponent/3)-1]
    if #v<=6 then return compact(tonumber(v)) end
    local n=suffix and exponent%3+1 or 1
    local decimal=v:sub(n+1,n+2):gsub("0+$","")
    return v:sub(1,n)..(decimal=="" and "" or "."..decimal)..(suffix or "e"..exponent)
end
local metrics=frame(root,"TixExactTooltip",C("263249"),.04)
metrics.Visible=false;metrics.ZIndex=31
local curve=Instance.new("UICorner");curve.CornerRadius=UDim.new(0,6);curve.Parent=metrics
local exactText=label(metrics,"ExactAmount","", "bold",14,C("FFF2C7"))
scale(exactText,.035,.02,.93,.96)
exactText.ZIndex=32
fitCaption(exactText).MaxTextSize=16
local target,tipId=nil,0
local function refreshExact()
    if not target or not target.Parent or not target.Visible or (target==rebirth.tixHit and not wal.Visible)
        or (target~=rebirth.tixHit and not rebirth.active) then
        target=nil;metrics.Visible=false;return
    end
    local v=rebirth.arith.exactTix(tickets,rebirth.fraction)
    if not v then metrics.Visible=false;return end
    local w,h=root.AbsoluteSize.X,root.AbsoluteSize.Y
    local p=target.AbsolutePosition-root.AbsolutePosition
    local width=math.max(70,math.min(w-12,math.max(120,#v*8+40)))
    local x=math.clamp(p.X+(target.AbsoluteSize.X-width)/2,6,math.max(6,w-width-6))
    local y=p.Y+target.AbsoluteSize.Y+5
    if y>h-40 or (target==rebirth.tixHit and sf:GetAttribute("ResolvedWallet")=="Docked") then y=math.max(1,p.Y-34) end
    box(metrics,math.floor(x),math.floor(math.max(1,y)),width,31)
    exactText.Text=v.." Tix"
    metrics.Visible=true
end
rebirth.refreshExact=refreshExact
local function bindExact(hit)
    local held,origin,stamp=nil,nil,0
    local function show()
        target=hit;tipId+=1;refreshExact()
    end
    local function hide()
        if target==hit then target=nil;metrics.Visible=false;tipId+=1 end
    end
    hit.MouseEnter:Connect(function()
        if UIS:GetLastInputType()~=Enum.UserInputType.Touch then show() end
    end)
    hit.MouseLeave:Connect(hide)
    hit.SelectionGained:Connect(show);hit.SelectionLost:Connect(hide)
    hit.InputBegan:Connect(function(input)
        if input.UserInputType~=Enum.UserInputType.Touch then return end
        held=input;origin=input.Position;stamp+=1
        local mine=stamp
        task.delay(.45,function()
            if stamp==mine and held==input and hit.Parent and hit.Visible then show() end
        end)
    end)
    hit.InputChanged:Connect(function(input)
        if held==input and (input.Position-origin).Magnitude>12 then held=nil;stamp+=1;hide() end
    end)
    hit.InputEnded:Connect(function(input)
        if input~=held then return end
        held=nil;stamp+=1
        if target==hit then
            local mine=tipId
            task.delay(2.4,function() if tipId==mine then hide() end end)
        end
    end)
    hit.Destroying:Once(hide)
end
rebirth.tixHit=button(wal,"TixExactHit")
rebirth.tixHit.ZIndex=20
bindExact(rebirth.tixHit)

local function snapshotRebirth()
    local inventory=inventorySurface.rebirthData()
    local inventoryQuote=inventory:rebirthSnapshot()
    if not inventoryQuote then return nil end
    local arithmetic=rebirth.arith.quote(balance,inventoryQuote.rap,tickets,rebirth.fraction)
    if not arithmetic then return nil end
    arithmetic.unlockedRap=inventoryQuote.rap
    arithmetic.inv=inventory
    arithmetic.invQuote=inventoryQuote
    arithmetic.cash=balance
    arithmetic.tix=tickets
    arithmetic.fraction=rebirth.fraction
    arithmetic.generation=rebirth.count
    arithmetic.spendable=type(arithmetic.nextWhole)=="number" and rebirth.count<MAX
    return table.freeze(arithmetic)
end
local function commitRebirth(offer)
    -- This is a local transaction, not a purchase. Check every shared input
    -- before mutating anything; no waits, animations, callbacks-as-authority.
    if not rebirth.active or not offer or not offer.eligible or not offer.spendable
        or offer.generation~=rebirth.count or offer.cash~=balance
        or offer.tix~=tickets or offer.fraction~=rebirth.fraction then return nil end
    local inventory=inventorySurface.rebirthData()
    if inventory~=offer.inv or not inventory:rebirthReset(offer.invQuote) then return nil end
    upgrade.model:resetStandard()
    rebirth.count+=1
    rebirth.fraction=offer.nextFraction
    balance=0
    creditEpoch+=1;credit.Visible=false
    tween(vv,{Value=0},0)
    sf:SetAttribute("DisplayedBalance",0)
    sf:SetAttribute("Balance",0)
    setWholeTix(offer.nextWhole)
    inventorySurface.rebirthChanged()
    sf:SetAttribute("RebirthCount",rebirth.count)
    sf:SetAttribute("RebirthAwardedWhole",offer.earnedWhole)
    sf:SetAttribute("RebirthAwardExact",rebirth.arith.exactTix(offer.projectedWhole,offer.projectedFraction))
    sf:SetAttribute("RebirthResetUnlocked",offer.invQuote.unlockedStacks)
    sf:SetAttribute("RebirthKeptLocked",offer.invQuote.lockedStacks)
    sf:SetAttribute("RebirthKeptLockedEquipped",offer.invQuote.lockedEquipped)
    return offer
end
-- Inline small, saving-safe ticket artwork. The authored layered glyph is
-- always available; no uploaded texture is a prerequisite.
__REBIRTH_TIX_ART__
local function ticketArt(parent,x,y,size)
    if RebirthTixArt and RebirthTixArt.mount then
        local art=RebirthTixArt.mount(parent,x,y,size)
        if art then return art end
    end
    return tx(parent,10,x,y,size,C("FBBB3C"),C("9E550C"),C("FFE89E"),C("694311"))
end
__REBIRTH_AUDIO__
__REBIRTH_VIEW__
-- Original timed chord arranged from the shipped Studio-local audio if
-- streamed synthesis is unavailable. Keep generated waveform and stock
-- sample playback distinct in capture diagnostics.
local chord,epoch={},0
local notes={
    {0.000, "action_jump_land.mp3", .72, .25},
    {0.040, "volume_slider.ogg", 1.04, .21},
    {0.109, "volume_slider.ogg", 1.31, .19},
    {0.193, "volume_slider.ogg", 1.56, .15},
}
for i,note in ipairs(notes) do
    local sound=Instance.new("Sound")
    sound.Name="RebirthChord"..i
    sound.SoundId="rbxasset://sounds/"..note[2]
    sound.PlaybackSpeed=note[3];sound.Volume=note[4];sound.Parent=sf
    chord[i]=sound
end
task.spawn(function() pcall(function() ContentProvider:PreloadAsync(chord) end) end)
sf:GetAttributeChangedSignal("SoundEnabled"):Connect(function()
    if not sf:GetAttribute("SoundEnabled") then
        epoch+=1
        for _,sound in ipairs(chord) do sound:Stop() end
    end
end)
local function successCue()
    if not sf:GetAttribute("SoundEnabled") then return end
    epoch+=1
    local serial=epoch
    local used=false
    sf:SetAttribute("RebirthCueFrames",0)
    sf:SetAttribute("RebirthCueSource","Attempting native synthesis")
    local function fallback()
        if used or serial~=epoch or not sf.Parent or not sf:GetAttribute("SoundEnabled") then return end
        used=true
        sf:SetAttribute("RebirthCueSource","Original arrangement of bundled Studio sounds")
        for i,sound in ipairs(chord) do
            local function note()
                if serial~=epoch or not sf.Parent or not sf:GetAttribute("SoundEnabled") then return end
                sound:Stop();sound.TimePosition=0;sound:Play()
            end
            if notes[i][1]==0 then note() else task.delay(notes[i][1],note) end
        end
    end
    if not RebirthAudio.play(sf,fallback) then fallback() end
end
sf:GetAttributeChangedSignal("RebirthCueFrames"):Connect(function()
    if (sf:GetAttribute("RebirthCueFrames") or 0)>0 then sf:SetAttribute("RebirthCueSource","Native generated waveform") end
end)
mountRebirth({
    root=root,sf=sf,deck=deck,slot=rebirth,color=C,frame=frame,label=label,button=button,box=box,scale=scale,
    tween=tween,reduced=reduced,short=shortRebirth,exact=bindExact,wallet=wal,
    paper=shopSurface.facetPaper,ticket=ticketArt,requestLayout=layout,preference=function() return pref end,
    wholeTix=function() return tickets end,count=function() return rebirth.count end,
    snapshot=snapshotRebirth,commit=commitRebirth,
    gamepadActive=function() return UIS:GetLastInputType()==Enum.UserInputType.Gamepad1 end,
    select=function(o) GuiService.SelectedObject=o end,
    close=function() if selected==7 then change(7) end end,
    cue=function(id) shopSurface.u1Sound(id) end,
    rewardCue=successCue,
})
setWholeTix(tickets)
sf:SetAttribute("RebirthCount",0)
sf:SetAttribute("RebirthMockOnly",true)
__REBIRTH_QA__
end
