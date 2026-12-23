-- U3 local UI fixture. All prices, levels, increments and limits demonstrate
-- interface states, not production progression. No persistence or grants.
local Model = {}
Model.__index = Model

-- Starts with 10 Case-Bux per click (R1). One tap can demonstrate a capped
-- standard upgrade on Slots. Neither Click Power nor Multi-Open has a game cap.
local catalog = {
    {id="click", title="Click Power", currency="Case-Bux",
        description="Earn more per click.", price=500, step=500, base=10, gain=5},
    {id="luck", title="Case Luck", currency="Case-Bux",
        description="Better odds for rare finds.", price=1250, step=1000, base=0, gain=1, limit=5},
    {id="speed", title="Case Opening Speed", currency="Case-Bux",
        description="Shorten the opening animation.", price=1000, step=1000, base=28, gain=-1, limit=3},
    {id="slots", title="Trading Slots", currency="Case-Bux",
        description="Offer more items per trade.", price=2500, step=1250, base=25, gain=5, limit=1},
    {id="multi", title="Multi-Open", currency="Tix", permanent=true,
        description="One roll. One copy per level.", price=10, step=5, base=1, gain=1},
}
local byId = {}
for _, item in ipairs(catalog) do
    item.permanent = item.permanent == true
    byId[item.id] = table.freeze(item)
end
Model.items = table.freeze(catalog)

function Model.new(io)
    local levels = {}
    for _, item in ipairs(catalog) do levels[item.id] = 0 end
    levels.multi = 1 -- initial case; the first Tix upgrade takes this to 2
    return setmetatable({io=io, levels=levels}, Model)
end

local function display(id, n, fmt)
    if id == "click" then return n .. " / click" end
    if id == "luck" then return "+" .. n .. "% luck" end
    if id == "speed" then return string.format("%.1f sec", n / 10) end
    if id == "slots" then return n .. " slots" end
    return (fmt or tostring)(n) .. (n == 1 and " case" or " cases")
end

function Model:quote(id)
    local item = assert(byId[id], "Unknown upgrade")
    local level = self.levels[id]
    local purchases = id == "multi" and level - 1 or level
    local value = item.base + item.gain * purchases
    local capped = item.limit ~= nil and level >= item.limit
    local cost = capped and 0 or (item.price + purchases * item.step)
    local balance = self.io.get(item.currency)
    -- Never treat a malformed demo wallet as a successful purchase.
    if type(balance) ~= "number" or not (balance >= 0 and balance < math.huge) then balance = 0 end
    local shortfall = math.max(0, cost - balance)
    local note
    if id == "speed" then
        note = self.io.skip() and "No benefit with Skip Animation on." or "Skip Animation bypasses speed."
    elseif id == "multi" then
        note = "Survives rebirth · Works with Skip"
    end
    return {
        id=id, level=level, value=id == "speed" and value/10 or value,
        current=display(id, value, self.io.fmt), next=capped and "" or display(id, value+item.gain, self.io.fmt),
        cost=cost, currency=item.currency, balance=balance, shortfall=shortfall,
        reason=capped and "max" or (shortfall > 0 and "insufficient" or nil),
        note=note, permanent=item.permanent,
    }
end

function Model:buy(id)
    -- Always re-quote: a stale card cannot overdraw the mock wallet.
    local q = self:quote(id)
    if q.reason or self.updating then return false, q end
    if id == "multi" and (q.level < 1 or q.level % 1 ~= 0 or q.cost > 9007199254740991
        or q.balance > 9007199254740991 or q.balance % 1 ~= 0) then return false, q end
    self.updating = true
    self.levels[id] = q.level + 1
    self.io.set(q.currency, q.balance - q.cost)
    self.updating = false
    return true, self:quote(id)
end

return table.freeze(Model)
