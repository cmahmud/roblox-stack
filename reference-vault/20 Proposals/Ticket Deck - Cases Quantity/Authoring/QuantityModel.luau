-- Cases quantity preview • local, mock-only. No service access or wallet mutation.
local Qty = {}
local MAX_SAFE = 9007199254740991
local SAFE_TEXT = "9007199254740991"

local function whole(n)
    return type(n) == "number" and n >= 0 and n <= MAX_SAFE and n % 1 == 0
end

-- A TextBox may temporarily be empty or invalid while the user types. Return
-- nil, never coerce to a permitted count or consume a draw on that input.
function Qty.parse(raw)
    if type(raw) == "string" then
        if raw == "" or raw:find("[^0-9]") then return nil end
        local digits = raw:match("^0*(%d+)$")
        if #digits > #SAFE_TEXT or (#digits == #SAFE_TEXT and digits > SAFE_TEXT) then return nil end
        raw = tonumber(digits)
    end
    if not whole(raw) or raw == 0 then return nil end
    return raw
end

local function maxMultiplier(unit)
    return unit == 0 and MAX_SAFE or math.floor(MAX_SAFE / unit)
end

-- Price, level, balance, and highest possible unit RAP are safe integers.
-- q.cap is MAX (0 if no legal affordable opening). q.cost is available even
-- for representable invalid requests above cap, so the sheet can show why.
-- q.remaining is a hypothetical mock quote, not a wallet operation.
function Qty.quote(price, level, balance, highestUnit, requested)
    local count = Qty.parse(requested)
    if (not whole(price) or price == 0) or not whole(level) or level == 0 or not whole(balance) or not whole(highestUnit) then
        return {count=count, cap=0, accepted=false, reason="precision"}
    end
    local priceBound, payoutBound = maxMultiplier(price), maxMultiplier(highestUnit)
    local affordable = math.floor(balance / price)
    local cap = math.min(level, affordable, priceBound, payoutBound)
    local cost = count and count <= priceBound and count * price or nil
    local shortfall = cost and math.max(0, cost - balance) or nil
    local reason
    if not count then reason = "quantity"
    elseif count > level then reason = "limit"
    elseif not cost or count > payoutBound then reason = "precision"
    elseif shortfall > 0 then reason = "shortfall" end
    local accepted = reason == nil
    return {
        count=count, cap=cap, cost=cost, accepted=accepted, reason=reason,
        shortfall=shortfall, remaining=accepted and balance - cost or nil,
    }
end

function Qty.debit(q)
    return type(q) == "table" and q.accepted and q.remaining or nil
end

function Qty.credit(balance,payout)
    if not whole(balance) or not whole(payout) or balance > MAX_SAFE - payout then return nil end
    return balance + payout
end

return table.freeze(Qty)
