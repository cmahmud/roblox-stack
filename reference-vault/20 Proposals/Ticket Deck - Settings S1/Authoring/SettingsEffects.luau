-- Settings S1: this LocalScript owns only project-local visual/audio effects.
-- No engine quality, saved device settings, network, player music, or assets.
local Effects={}
function Effects.mount(owner)
    local workspaceRef=game:GetService("Workspace")
    local lighting=game:GetService("Lighting")
    local soundService=game:GetService("SoundService")
    local state
    local live=true
    local groups={}
    local soundState,effectState,connections={},{},{}
    local shadowsAtStart=lighting.GlobalShadows
    local counters={ui=0,ambience=0,radios=0,particles=0,environmentEffects=0}
    local function publish()
        if not live then return end
        owner:SetAttribute("SettingsUIRoutedSounds",counters.ui)
        owner:SetAttribute("SettingsAmbienceRoutedSounds",counters.ambience)
        owner:SetAttribute("SettingsRadioRoutedSounds",counters.radios)
        owner:SetAttribute("SettingsManagedParticles",counters.particles)
        owner:SetAttribute("SettingsManagedEnvironment",counters.environmentEffects)
    end
    for _,name in ipairs({"ui","ambience","radios"}) do
        local bus=Instance.new("SoundGroup")
        bus.Name="Case Clicker preview: "..name
        bus.Parent=soundService
        groups[name]=bus
    end
    local purpose={
        ui={"volume_slider.ogg",.22,1.14},
        ambience={"impact_water.mp3",.22,.86},
        radios={"action_jump_land.mp3",.28,1.31},
    }
    local function route(o)
        if not live or not o.Parent or not o:IsA("Sound") or soundState[o] then return end
        local explicit=o:GetAttribute("CaseClickerS1Audio")
        local ch
        if groups[explicit] then ch=explicit
        elseif o:GetAttribute("OtherPlayerRadio")==true or o.Name=="OtherPlayerRadio" then ch="radios"
        elseif o:IsDescendantOf(owner) then ch="ui"
        elseif o:IsDescendantOf(workspaceRef) then ch="ambience"
        else return end
        local old=o.SoundGroup
        -- Preserve authored groups with their own independent mixing logic.
        if old~=nil and old~=groups[ch] then return end
        soundState[o]={old=old,channel=ch}
        o.SoundGroup=groups[ch]
        counters[ch]+=1
        o.Destroying:Once(function()
            soundState[o]=nil;counters[ch]-=1
        end)
    end
    local function regulate(rec)
        if not live or not state or not rec.object.Parent then return end
        local wants=rec.baseline and state[rec.kind]
        rec.target=wants
        if rec.object.Enabled~=wants then rec.object.Enabled=wants end
        if rec.kind=="particles" and not wants and not rec.cleared and rec.object:IsA("ParticleEmitter") then
            rec.cleared=true;rec.object:Clear()
        elseif wants then rec.cleared=false end
    end
    local function watch(o)
        if not live or not o.Parent then return end
        if o:IsA("Sound") then route(o);return end
        if effectState[o] then return end
        local kind
        if o:IsDescendantOf(workspaceRef) then
            if o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") then kind="particles"
            elseif o:IsA("Clouds") then kind="environmentEffects" end
        elseif o:IsDescendantOf(lighting) and o:IsA("PostEffect") then kind="environmentEffects" end
        if not kind then return end
        local rec={object=o,kind=kind,baseline=o.Enabled,target=o.Enabled}
        effectState[o]=rec;counters[kind]+=1
        rec.connection=o:GetPropertyChangedSignal("Enabled"):Connect(function()
            if not live or not o.Parent or o.Enabled==rec.target then return end
            -- Engine scripts remain the owner of which effects should be on.
            -- A settings restriction masks their last observable intent.
            rec.baseline=o.Enabled
            regulate(rec)
        end)
        o.Destroying:Once(function()
            rec.connection:Disconnect();effectState[o]=nil;counters[kind]-=1
        end)
        regulate(rec)
    end
    for _,parent in ipairs({owner,workspaceRef,lighting,soundService}) do
        table.insert(connections,parent.DescendantAdded:Connect(watch))
    end
    -- One bounded initial scan. Newly created effects are handled by events.
    task.defer(function()
        for _,parent in ipairs({owner,lighting,soundService,workspaceRef}) do
            for i,o in ipairs(parent:GetDescendants()) do
                if not live then return end
                watch(o)
                if i%500==0 then task.wait() end
            end
        end
        if live then publish() end
    end)
    local shadowTarget=shadowsAtStart
    table.insert(connections,lighting:GetPropertyChangedSignal("GlobalShadows"):Connect(function()
        if not live or lighting.GlobalShadows==shadowTarget then return end
        shadowsAtStart=lighting.GlobalShadows
        shadowTarget=shadowsAtStart and (not state or state.shadows)
        if lighting.GlobalShadows~=shadowTarget then lighting.GlobalShadows=shadowTarget end
    end))
    local previews={}
    local api={}
    function api.apply(values,changed)
        state=values
        local all=not changed
        if all or changed.masterVolume or changed.uiVolume or changed.ambienceVolume or changed.radiosVolume then
            groups.ui.Volume=values.masterVolume*values.uiVolume/10000
            groups.ambience.Volume=values.masterVolume*values.ambienceVolume/10000
            groups.radios.Volume=values.masterVolume*values.radiosVolume/10000
            owner:SetAttribute("SettingsMasterGain",values.masterVolume/100)
            owner:SetAttribute("SettingsUIGain",groups.ui.Volume)
            owner:SetAttribute("SettingsAmbienceGain",groups.ambience.Volume)
            owner:SetAttribute("SettingsRadiosGain",groups.radios.Volume)
        end
        if all or changed.shadows then
            shadowTarget=shadowsAtStart and values.shadows
            if lighting.GlobalShadows~=shadowTarget then lighting.GlobalShadows=shadowTarget end
        end
        owner:SetAttribute("SettingsEffectiveShadows",lighting.GlobalShadows)
        if all or changed.particles or changed.environmentEffects then
            for _,rec in pairs(effectState) do regulate(rec) end
        end
        publish()
    end
    function api.preview(name)
        if not live or not groups[name] then return false end
        if not previews[name] then
            local cfg=purpose[name]
            local o=Instance.new("Sound")
            o.Name="SettingsS1Preview_"..name
            o:SetAttribute("CaseClickerS1Audio",name)
            o.SoundId="rbxasset://sounds/"..cfg[1]
            o.Volume=cfg[2];o.PlaybackSpeed=cfg[3]
            o.Parent=owner
            previews[name]=o
            route(o)
        end
        local o=previews[name];o:Stop();o.TimePosition=0;o:Play()
        owner:SetAttribute("SettingsAudioPreview",name)
        return true
    end
    owner.Destroying:Once(function()
        live=false
        for _,connection in ipairs(connections) do connection:Disconnect() end
        for object,rec in pairs(soundState) do
            if object.Parent and object.SoundGroup==groups[rec.channel] then object.SoundGroup=rec.old end
        end
        for _,rec in pairs(effectState) do
            rec.connection:Disconnect()
            if rec.object.Parent and rec.object.Enabled==rec.target then rec.object.Enabled=rec.baseline end
        end
        if lighting.GlobalShadows==shadowTarget then lighting.GlobalShadows=shadowsAtStart end
        for _,bus in pairs(groups) do bus:Destroy() end
    end)
    return api
end
return table.freeze(Effects)
