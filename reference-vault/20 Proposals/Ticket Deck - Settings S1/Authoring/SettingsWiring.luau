-- Settings S1 adapter. The existing game stores remain authoritative:
-- Shop owns the local pass, Cases owns the mock receipt, and wallets are not touched here.
do
local Fx=(function()
__SETTINGS_EFFECTS__
end)()
settings.effects=Fx.mount(sf)
__SETTINGS_VIEW__
local view
local names={
    skipAnimation="SkipAnimation", skipOwned="SkipOwned", saleConfirm="SaleConfirm",
    tradeRequests="TradeRequests", autoSell="AutoSell", autoSellMaxRap="AutoSellMaxRap",
    uiScale="UIScale",hudTransparency="HUDTransparency",overheadRap="OverheadRAP",walletPosition="WalletPosition",
    masterVolume="MasterVolume",ambienceVolume="AmbienceVolume",uiVolume="UIVolume",radiosVolume="RadiosVolume",
    graphicsPreset="GraphicsPreset",shadows="Shadows",particles="Particles",
    environmentEffects="EnvironmentEffects",reducedMotion="ReducedMotion",
}
local presets={
    Auto={true,true,true},Low={false,false,false},
    Medium={true,true,false},High={true,true,true},
}
local physical={"shadows","particles","environmentEffects"}
local physicalSet={shadows=true,particles=true,environmentEffects=true}
function settings.apply(changed)
    local q=settings.model:snapshot()
    local function affected(key) return changed==nil or changed[key] end
    for key,attr in pairs(names) do
        if affected(key) then sf:SetAttribute("Settings"..attr,q[key]) end
    end
    if affected("autoSellRarities") then
        local tiers={}
        for i=1,8 do if q.autoSellRarities[i] then tiers[#tiers+1]=tostring(i) end end
        sf:SetAttribute("SettingsAutoSellRarities",table.concat(tiers,","))
    end
    if affected("skipAnimation") then sf:SetAttribute("SkipAnimation",q.skipAnimation) end
    if affected("saleConfirm") then sf:SetAttribute("ConfirmSales",q.saleConfirm) end
    if affected("uiScale") then pref=q.uiScale end
    if affected("walletPosition") then
        walletTop=q.walletPosition=="Top center"
        sf:SetAttribute("WalletPlacement",q.walletPosition)
    end
    if affected("reducedMotion") then sf:SetAttribute("ReducedMotion",q.reducedMotion) end
    if affected("overheadRap") then
        for _,tag in ipairs(pg:GetChildren()) do
            if tag:IsA("BillboardGui") and string.sub(tag.Name,1,10)=="TicketTag_" then
                local rap=tag:FindFirstChild("RAP")
                if rap and rap:IsA("TextLabel") then rap.Visible=q.overheadRap end
            end
        end
    end
    if affected("masterVolume") or affected("uiVolume") then
        if q.masterVolume>0 then settings.lastMaster=q.masterVolume end
        sf:SetAttribute("SoundEnabled",q.masterVolume>0 and q.uiVolume>0)
    end
    settings.effects.apply(q,changed)
    if affected("uiScale") or affected("walletPosition") or affected("hudTransparency") or affected("reducedMotion") then layout() end
    if view and settings.active then view.Refresh() end
end
local function merge(a,b)
    for k,v in pairs(b) do a[k]=v end
end
function settings.set(key,value)
    local ok,why,changed=settings.model:set(key,value)
    if not ok then sf:SetAttribute("SettingsLastDenied",why or "invalid");return false,why end
    local updates=table.clone(changed)
    if key=="graphicsPreset" and presets[value] then
        for i,k in ipairs(physical) do
            local _,_,derived=settings.model:set(k,presets[value][i])
            merge(updates,derived)
        end
    elseif physicalSet[key] and updates[key] then
        local _,_,derived=settings.model:set("graphicsPreset","Custom")
        merge(updates,derived)
    end
    if next(updates) then
        sf:SetAttribute("SettingsLastChanged",key)
        settings.apply(updates)
    end
    return true,nil,updates
end
function settings.reset(category)
    local ok,why,changed=settings.model:reset(category)
    if not ok then return false,why end
    sf:SetAttribute("SettingsLastReset",category)
    if next(changed) then settings.apply(changed) end
    return true,nil,changed
end
function settings.setSkipOwned(owned)
    local ok,why,changed=settings.model:setSkipOwned(owned)
    if ok and next(changed) then settings.apply(changed) end
    return ok,why
end
local function previewTrade()
    local incoming=settings.model:get("tradeRequests")
    sf:SetAttribute("SettingsIncomingTradeResult",incoming and "Would receive" or "Would suppress")
    return incoming
end
local function previewRule(row)
    local ok,reason=settings.model:shouldAutoSell(row)
    sf:SetAttribute("SettingsAutoSellExample",reason)
    return ok,reason
end
view=mountSettings({
    root=root,sf=sf,frame=frame,label=label,button=button,box=box,scale=scale,tween=tween,
    paper=shopSurface.facetPaper,reduced=reduced,preference=function() return pref end,
    snapshot=function() return settings.model:snapshot() end,update=settings.set,reset=settings.reset,
    close=function() if selected==9 then change(9) end end,
    cue=function(which) shopSurface.u1Sound(which or "tap") end,
    preview=previewRule,previewTrade=previewTrade,previewAudio=settings.effects.preview,
    toggleWallet=toggleWallet,
})
-- The settings panel itself stays fixed as you drag HUD scale; the HUD
-- changes immediately around it and the drag target doesn't move under a finger.
local function panelRect(w,h)
    local portrait=h>w
    local landscapePhone=not portrait and (UIS.TouchEnabled or h<422)
    local m=w<440 and 8 or 16
    local width=math.floor(math.min(w-m*2,620))
    if landscapePhone and w>=530 then width=math.min(width,w-176) end
    local top=h<260 and 6 or 48
    local reserve=portrait and math.clamp(math.floor(h*.24),138,243)+146 or (landscapePhone and 198 or 111)
    local bottom=h-reserve
    local narrow=bottom-top<312
    if narrow then bottom=h-7 end
    local height=math.floor(math.min(490,bottom-top))
    local y=top+math.floor((bottom-top-height)*.47)
    return math.floor((w-width)/2),y,width,height,narrow
end
settings.reflow=function()
    if not settings.active then return end
    local w,h=math.floor(root.AbsoluteSize.X),math.floor(root.AbsoluteSize.Y)
    if w<260 or h<210 then return end
    local x,y,pw,ph,narrow=panelRect(w,h)
    settings.narrow=narrow;settings.panelY=y
    deck.Visible=not narrow
    view.Layout(x,y,pw,ph)
end
settings.walletFits=function(y)
    wal.Visible=settings.walletBottom>0 and y>=settings.walletBottom
end
settings.show=function()
    settings.active=true
    settings.reflow()
    view.Open()
end
settings.hide=function()
    settings.active=false;settings.narrow=false;settings.panelY=nil
    view.Close()
end
settings.back=function() return view.Back() end
-- Shop may have already rendered its initial report before the adapter was installed.
settings.setSkipOwned(sf:GetAttribute("ShopS1SkipOwned")==true)
settings.apply(nil)
sf:SetAttribute("SettingsMockOnly",true)
sf:SetAttribute("SettingsGraphicsScope","Case Clicker visual effects only")
__SETTINGS_QA__
end
