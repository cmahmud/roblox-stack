-- Ticket Deck / Shop S1. Local preview state only, never connected to game systems.
-- Construct once per PlayerGui session, not once per tab or layout pass.
local ShopModel = {}
ShopModel.__index = ShopModel
ShopModel.tabs = table.freeze({"Gamepasses", "Boosts", "Case-Bux", "Redeem Codes"})
ShopModel.passes = {
    {id="skip", name="Skip Animation", price=1499, regular=1999,
        description="Go straight to the reward. Open again with no reel or animation."},
    {id="unobtainables", name="Unobtainables", price=499, regular=800,
        description="Eligible cases can drop Unobtainables. No guaranteed drop."},
    {id="vip", name="VIP", price=499, regular=800,
        description="[VIP] tag, lounge access, R15 and animation packs."},
    {id="double", name="Double Case-Bux", price=249, regular=400,
        description="Preview double Case-Bux from clicks."},
    {id="radio", name="Radio", price=249, regular=400,
        description="Preview an in-game radio with selectable stations."},
    {id="tag", name="Custom Tag", price=249, regular=400, requires="vip",
        description="Requires VIP. Edit your tag text, color and chroma."},
}
ShopModel.boosts = {
    {id="luck15", name="2x Luck", price=15, seconds=900,
        description="15 minutes. Extra time adds up, not the multiplier."},
    {id="luck30", name="2x Luck", price=25, seconds=1800,
        description="30 minutes. Extra time adds up, not the multiplier."},
}
ShopModel.packs = {
    {id="bux19",  name="Pocket", price=19,  amount=1000},
    {id="bux49",  name="Stack",  price=49,  amount=3000},
    {id="bux99",  name="Pouch",  price=99,  amount=7000},
    {id="bux249", name="Vault",  price=249, amount=20000},
    {id="bux499", name="Reserve",price=499, amount=50000},
}
local byId = {}
for i,group in ipairs({ShopModel.passes, ShopModel.boosts, ShopModel.packs}) do
    for _,item in ipairs(group) do
        item.kind = ({"pass", "boost", "pack"})[i]
        item.section = ShopModel.tabs[i]
        if item.kind=="pack" then
            item.description = "Sample Case-Bux amount. Your balance stays the same."
        end
        assert(not byId[item.id], "Duplicate Shop S1 product id")
        byId[item.id] = table.freeze(item)
    end
    table.freeze(group)
end
ShopModel.byId = table.freeze(byId)
ShopModel.codes = table.freeze({PIER="Pier Pennant", BLOOM="Blossom Trail"})
ShopModel.colors = table.freeze({"FFCC63","FF9298","81E4BE","88D9FF","C39AFF","F5F7FF"})
ShopModel.tagLimit = 12

local function reply(ok,status,message,fields)
    local r = fields or {}
    r.ok,r.status,r.message = ok,status,message
    return table.freeze(r)
end
local function clockNow(now)
    if now==nil then return os.clock() end
    if type(now)~="number" or not (now>=0 and now<math.huge) then return nil end
    return now
end
local function trim(str)
    return str:match("^%s*(.-)%s*$")
end
function ShopModel.new()
    return setmetatable({
        owned={}, used={}, expiresAt=0, nextToken=0,
        tag=table.freeze({text="VIP",color=ShopModel.colors[1],chroma=false}),
    },ShopModel)
end
function ShopModel:owns(id)
    return self.owned[id]==true
end
function ShopModel:remaining(now)
    now=clockNow(now)
    return now and math.max(0,math.ceil(self.expiresAt-now)) or 0
end
function ShopModel.clock(seconds)
    local v=math.max(0,math.ceil(clockNow(seconds or 0) or 0))
    local h,m,s=math.floor(v/3600),math.floor(v/60)%60,v%60
    if h>0 then return string.format("%d:%02d:%02d",h,m,s) end
    return string.format("%02d:%02d",m,s)
end

-- Only one preview may be pending. Match object identity, not a caller's table or number.
local function unavailable(self,product)
    if not product then
        return reply(false,"unknown","Choose a product to preview.")
    elseif product.requires and not self:owns(product.requires) then
        return reply(false,"requires_vip","Custom Tag requires VIP first.",{product=product})
    elseif self:owns(product.id) then
        return reply(false,"owned","Already owned in this preview.",{product=product})
    end
end
local function stale()
    return reply(false,"stale","Open the preview again.")
end
function ShopModel:preview(id,now)
    self.pending=nil
    now=clockNow(now)
    if not now then return reply(false,"invalid_time","Preview unavailable.") end
    local p=byId[id]
    local issue=unavailable(self,p)
    if issue then return issue end
    self.nextToken+=1
    local r={token=self.nextToken,product=p,id=id}
    if p.seconds then
        r.remaining=self:remaining(now)
        r.projected=r.remaining+p.seconds
    end
    self.pending=reply(true,"preview","Preview only. No Robux charged.",r)
    return self.pending
end
function ShopModel:cancel(receipt)
    if not receipt or receipt~=self.pending then return stale() end
    self.pending=nil
    return reply(true,"cancelled","Preview closed.")
end
function ShopModel:confirm(receipt,now)
    if not receipt or receipt~=self.pending then return stale() end
    self.pending=nil
    now=clockNow(now)
    if not now then return reply(false,"invalid_time","Preview unavailable.") end
    local p=receipt.product
    local issue=unavailable(self,p)
    if issue then return issue end
    local r={product=p,id=p.id}
    local message
    if p.kind=="pass" then
        self.owned[p.id]=true
        message=p.name.." marked owned in this preview."
    elseif p.kind=="boost" then
        local previous=self:remaining(now)
        self.expiresAt=math.max(self.expiresAt,now)+p.seconds
        r.remaining=self:remaining(now)
        message=(previous>0 and "2x Luck extended · " or "2x Luck preview · ")..ShopModel.clock(r.remaining)
    else
        message="Pack preview complete. No Case-Bux added."
    end
    return reply(true,"done",message,r)
end

-- Text never enters chat, live player labels or rich text. A free sample may be
-- inspected without either pass, but applying the local sample requires both.
function ShopModel:previewTag(text,hex,chroma)
    if type(text)~="string" or #text>64 then
        return reply(false,"invalid_tag","Use 1–12 letters, digits, spaces, - or _.")
    end
    text=trim(text):gsub(" +"," ")
    if #text==0 or #text>ShopModel.tagLimit or not text:match("^[A-Za-z0-9 _%-]+$") then
        return reply(false,"invalid_tag","Use 1–12 letters, digits, spaces, - or _.")
    end
    if type(hex)~="string" or not hex:match("^#?%x%x%x%x%x%x$") then
        return reply(false,"invalid_color","Choose a tag color.")
    end
    local tag={text=text,color=hex:gsub("^#",""):upper(),chroma=chroma==true}
    return reply(true,"preview","Local sample only.",tag)
end
function ShopModel:applyTag(text,hex,chroma)
    if not self:owns("vip") then return reply(false,"requires_vip","Custom Tag requires VIP first.") end
    if not self:owns("tag") then return reply(false,"requires_tag","Preview Custom Tag first.") end
    local r=self:previewTag(text,hex,chroma)
    if not r.ok then return r end
    self.tag=table.freeze({text=r.text,color=r.color,chroma=r.chroma})
    return reply(true,"saved","Tag preview updated.",table.clone(self.tag))
end
function ShopModel:checkCode(input)
    if type(input)~="string" or #input>64 then return reply(false,"invalid","Unknown preview code.") end
    local code=trim(input):upper()
    if code=="" then return reply(false,"empty","Enter a demo code.") end
    local reward=ShopModel.codes[code]
    if not reward then return reply(false,"invalid","Unknown preview code. Try PIER.") end
    local r={code=code,reward=reward}
    if self.used[code] then return reply(false,"used","Already tried this code.",r) end
    return reply(true,"valid",reward.." · cosmetic preview",r)
end
function ShopModel:redeem(input)
    local r=self:checkCode(input)
    if not r.ok then return r end
    self.used[r.code]=true
    return reply(true,"redeemed",r.reward.." previewed!",{code=r.code,reward=r.reward})
end
return table.freeze(ShopModel)
