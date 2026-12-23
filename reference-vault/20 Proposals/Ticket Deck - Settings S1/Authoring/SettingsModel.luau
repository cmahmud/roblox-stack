-- Settings S1: session-only preferences and a non-mutating Auto-Sell preview.
-- No services, inventory writes, purchases, wallet writes or persistence.
local Settings = {}
Settings.__index = Settings
local SAFE = 9007199254740991
local SAFE_TEXT = "9007199254740991"
local EMPTY = table.freeze({})
local PRESETS = table.freeze({Auto=true, Low=true, Medium=true, High=true, Custom=true})
local WALLET = table.freeze({["Top center"]=true, Docked=true})
local categories = table.freeze({
    General=table.freeze({"skipAnimation","saleConfirm","tradeRequests","autoSell","autoSellRarities","autoSellMaxRap"}),
    Interface=table.freeze({"uiScale","hudTransparency","overheadRap","walletPosition"}),
    Audio=table.freeze({"masterVolume","ambienceVolume","uiVolume","radiosVolume"}),
    Performance=table.freeze({"graphicsPreset","shadows","particles","environmentEffects","reducedMotion"}),
})
local categoryOrder={"General","Interface","Audio","Performance"}
local defaults=table.freeze({
    skipAnimation=false, saleConfirm=true, tradeRequests=true,
    autoSell=false, autoSellRarities=EMPTY, autoSellMaxRap=0,
    uiScale=100, hudTransparency=20, overheadRap=true, walletPosition="Top center",
    masterVolume=100, ambienceVolume=100, uiVolume=100, radiosVolume=100,
    graphicsPreset="Auto", shadows=true, particles=true, environmentEffects=true, reducedMotion=false,
})
Settings.categories=categories
Settings.defaults=defaults

local function whole(n,min,max)
    return type(n)=="number" and n>=min and n<=max and n%1==0
end

-- Parse exact base-10 threshold input. Don't let tonumber coerce exponents,
-- signs, rounding, boolean values, or oversized integers.
function Settings.parseRap(raw)
    if type(raw)=="string" then
        if raw=="" or raw:find("[^0-9]") then return nil end
        local d=raw:match("^0*(%d+)$")
        if #d>#SAFE_TEXT or (#d==#SAFE_TEXT and d>SAFE_TEXT) then return nil end
        raw=tonumber(d)
    end
    return whole(raw,0,SAFE) and raw or nil
end

local function normalize(key,v)
    local original=defaults[key]
    if original==nil then return nil,"unknown-setting" end
    if type(original)=="boolean" then
        if type(v)=="boolean" then return v end
        return nil,"expected-boolean"
    end
    if key=="autoSellRarities" then
        if type(v)~="table" then return nil,"invalid-rarities" end
        local safeSet={}
        -- next bypasses __iter/__pairs; never keep caller-owned mutable tables.
        for rarity,checked in next,v do
            if not whole(rarity,1,8) or checked~=true then return nil,"invalid-rarities" end
            safeSet[rarity]=true
        end
        return table.freeze(safeSet)
    elseif key=="autoSellMaxRap" then
        local rap=Settings.parseRap(v)
        if rap~=nil then return rap end
        return nil,"invalid-rap"
    elseif key=="walletPosition" or key=="graphicsPreset" then
        local allowed=key=="walletPosition" and WALLET or PRESETS
        if type(v)=="string" and allowed[v] then return v end
        return nil,"invalid-option"
    else
        local lo,hi=0,100
        if key=="uiScale" then lo,hi=90,115
        elseif key=="hudTransparency" then hi=60 end
        if whole(v,lo,hi) then return v end
        return nil,"out-of-range"
    end
end

local function equal(a,b)
    if type(a)~="table" or type(b)~="table" then return a==b end
    for rarity=1,8 do if a[rarity]~=b[rarity] then return false end end
    return true
end

local function autoSellReady(state)
    if state.autoSellMaxRap<=0 then return false,"choose-max-rap" end
    if next(state.autoSellRarities)==nil then return false,"choose-rarities" end
    return true
end

function Settings.new(options)
    local opts=type(options)=="table" and options or EMPTY
    local self=setmetatable({_state=table.clone(defaults),_skipOwned=opts.skipOwned==true},Settings)
    if type(opts.initial)=="table" then
        for _,category in ipairs(categoryOrder) do
            for _,key in ipairs(categories[category]) do
                -- A seed can preview controls but cannot turn on Auto-Sell.
                if key~="autoSell" and opts.initial[key]~=nil then self:set(key, opts.initial[key]) end
            end
        end
    end
    return self
end

function Settings:get(key)
    if key=="skipOwned" then return self._skipOwned end
    return self._state[key]
end

function Settings:snapshot()
    local result=table.clone(self._state)
    result.skipOwned=self._skipOwned
    return table.freeze(result)
end

-- true,nil,changedKeys on success; false,reason on invalid input. Changes to
-- the filters disarm Auto-Sell even when the new rule would still be valid.
-- A widened allowlist/threshold never silently inherits prior consent.
function Settings:set(key,value)
    local valid,why=normalize(key,value)
    if valid==nil then return false,why end
    local s=self._state
    if key=="skipAnimation" and valid and not self._skipOwned then return false,"gamepass-required" end
    if key=="autoSell" and valid then
        local ready,reason=autoSellReady(s)
        if not ready then return false,reason end
    end
    local changed={}
    if not equal(s[key],valid) then
        s[key]=valid
        changed[key]=true
        if s.autoSell and (key=="autoSellRarities" or key=="autoSellMaxRap") then
            s.autoSell=false
            changed.autoSell=true
        end
    end
    return true,nil,table.freeze(changed)
end

function Settings:setSkipOwned(value)
    if type(value)~="boolean" then return false,"expected-boolean" end
    local changed={}
    if value~=self._skipOwned then self._skipOwned=value; changed.skipOwned=true end
    if not value and self._state.skipAnimation then
        self._state.skipAnimation=false
        changed.skipAnimation=true
    end
    return true,nil,table.freeze(changed)
end

function Settings:reset(category)
    if category~="All" and not categories[category] then return false,"unknown-category" end
    local changed={}
    local function resetOne(c)
        for _,k in ipairs(categories[c]) do
            if not equal(self._state[k],defaults[k]) then
                self._state[k]=defaults[k]
                changed[k]=true
            end
        end
    end
    if category=="All" then
        for _,c in ipairs(categoryOrder) do resetOne(c) end
    else
        resetOne(category)
    end
    -- Entitlement itself is independent of preferences and is not reset.
    return true,nil,table.freeze(changed)
end

function Settings:resetAll() return self:reset("All") end

function Settings:shouldAutoSell(row)
    local s=self._state
    if not s.autoSell then return false,"disabled" end
    if not autoSellReady(s) then return false,"invalid-rule" end
    if type(row)~="table" or not whole(row.rarity,1,8) or not whole(row.unitRap,0,SAFE)
        or type(row.locked)~="boolean" or type(row.protected)~="boolean" then
        return false,"invalid-accessory"
    end
    if row.locked or row.protected then return false,"protected-accessory" end
    if not s.autoSellRarities[row.rarity] then return false,"rarity" end
    if row.unitRap>s.autoSellMaxRap then return false,"rap" end
    return true,"would-sell"
end

return table.freeze(Settings)
