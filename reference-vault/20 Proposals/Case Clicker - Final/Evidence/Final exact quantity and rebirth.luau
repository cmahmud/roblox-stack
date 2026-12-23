local rebirth={}
rebirth.arith=(function()
-- Rebirth R1 • local mock. All wealth and whole Tix are nonnegative integers.
-- Input numbers are accepted only in the IEEE-754 safe-integer range. Larger
-- integers must already be decimal strings, never rounded numbers converted back.
-- The remainder is an integer number of billionths of one Tix, not a float Tix.
local Model = {}
local BILLION = 1000000000
local SAFE = 9007199254740991
local SAFE_TEXT = "9007199254740991"

local function trim(s)
    return s:match("^0*(%d+)$")
end

local function digits(v)
    if type(v) == "string" then
        if v == "" or v:find("[^0-9]") then return nil end
        return trim(v)
    elseif type(v) == "number" then
        if v ~= v or v < 0 or v > SAFE or v ~= math.floor(v) then return nil end
        if v == 0 then return "0" end
        return string.format("%.0f", v)
    end
    return nil
end

local function scalar(s)
    if #s < #SAFE_TEXT or (#s == #SAFE_TEXT and s <= SAFE_TEXT) then
        return tonumber(s)
    end
    return s
end

local function compare(a, b)
    if #a ~= #b then return #a < #b and -1 or 1 end
    if a == b then return 0 end
    return a < b and -1 or 1
end

-- Build from least to most significant digit, then join once.
local function add(a,b)
    local out, ia, ib, carry = {}, #a, #b, 0
    while ia > 0 or ib > 0 or carry > 0 do
        local n = carry + (ia > 0 and a:byte(ia)-48 or 0) + (ib > 0 and b:byte(ib)-48 or 0)
        out[#out+1] = string.char(48 + n%10)
        carry = math.floor(n/10)
        ia,ib = ia-1,ib-1
    end
    return string.reverse(table.concat(out))
end

local function minus(a,b)
    local out, ib, borrow = {}, #b, 0
    for ia = #a, 1, -1 do
        local n = a:byte(ia)-48 - (ib > 0 and b:byte(ib)-48 or 0) - borrow
        borrow = n < 0 and 1 or 0
        out[#out+1] = string.char(48+n+10*borrow)
        ib = ib-1
    end
    return trim(string.reverse(table.concat(out)))  -- caller guarantees a>=b
end

local function mul(a,b)
    if a == "0" or b == "0" then return "0" end
    if a == "1" then return b end
    if b == "1" then return a end
    local out = {}
    for k=1,#a+#b do out[k]=0 end
    for i=#a,1,-1 do
        local x,carry = a:byte(i)-48,0
        for j=#b,1,-1 do
            local k=i+j
            local n=out[k]+x*(b:byte(j)-48)+carry
            out[k],carry = n%10,math.floor(n/10)
        end
        out[i]=carry
    end
    for k=1,#out do out[k]=string.char(48+out[k]) end
    return trim(table.concat(out))
end

local function remainder(v)
    local s=digits(v)
    if not s or #s>9 then return nil end
    return tonumber(s)
end

local function wholeAndRemainder(wealth)
    if #wealth<=9 then return "0",tonumber(wealth) end
    return wealth:sub(1,-10),tonumber(wealth:sub(-9))
end

function Model.checkedSum(a,b)
    local x,y=digits(a),digits(b)
    if not x or not y then return nil,"Invalid sum: use nonnegative exact integers." end
    return scalar(add(x,y))
end

function Model.checkedProduct(a,b)
    local x,y=digits(a),digits(b)
    if not x or not y then return nil,"Invalid product: use nonnegative exact integers." end
    return scalar(mul(x,y))
end

function Model.quote(caseBux,availableRap,wholeTix,fraction)
    local cash,rap,old=digits(caseBux),digits(availableRap),digits(wholeTix)
    local rem = remainder(fraction)
    if not cash or not rap or not old or rem == nil then
        return nil,"Invalid rebirth quote: use exact integer wealth and Tix, remainder 0..999999999."
    end
    local wealth=add(cash,rap)
    local projection,projectedFraction=wholeAndRemainder(wealth)
    local eligible=projection~="0"
    local earned,nextFraction="0",rem
    if eligible then
        nextFraction=rem+projectedFraction
        earned=projection
        if nextFraction>=BILLION then
            nextFraction=nextFraction-BILLION
            earned=add(earned,"1")
        end
    end
    return {
        wealth=scalar(wealth), eligible=eligible,
        shortfall=eligible and 0 or BILLION-projectedFraction,
        projectedWhole=scalar(projection), projectedFraction=projectedFraction,
        nextWhole=scalar(add(old,earned)), nextFraction=nextFraction,
        earnedWhole=scalar(earned),
        progress=eligible and 1 or projectedFraction/BILLION,
    }
end

function Model.exactTix(whole,fraction)
    local x,rem=digits(whole),remainder(fraction)
    if not x or rem==nil then return nil,"Invalid Tix balance." end
    if rem==0 then return x end
    local decimal=string.format("%09d",rem):gsub("0+$","")
    return x.."."..decimal
end

function Model.spendTix(whole,fraction,price)
    local x,p,rem=digits(whole),digits(price),remainder(fraction)
    if not x or not p or rem==nil then return nil,"Cost and balance must use exact whole Tix." end
    if compare(x,p)<0 then return nil,"Insufficient whole Tix." end
    return {whole=scalar(minus(x,p)),fraction=rem}
end

return Model

end)()

local Qty=(function()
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

end)()


local a=rebirth.arith
assert(not a.quote(999999999,0,0,0).eligible)
local first=a.quote(1000000000,500000000,0,0)
assert(first.eligible and first.earnedWhole==1 and first.nextFraction==500000000)
local second=a.quote(1500000000,0,first.nextWhole,first.nextFraction)
assert(second.nextWhole==3 and second.nextFraction==0)
assert(a.exactTix(1,500000000)=="1.5")
assert(a.spendTix(1,500000000,2)==nil)
assert(a.spendTix(1,500000000,1).fraction==500000000)
local q=Qty.quote(2500,2,10000,40000,"2")
assert(q.accepted and q.cap==2 and q.cost==5000 and Qty.debit(q)==5000)
assert(Qty.quote(1000000,20,8500000,100000000,"8").cap==8)
assert(Qty.quote(1000000,20,8500000,100000000,"9").reason=="shortfall")
assert(Qty.quote(2500,1,10000,40000,"2").reason=="limit")
assert(Qty.quote(2500,2,10000,40000,"1.5").reason=="quantity")
assert(Qty.credit(9007199254740990,3)==nil)
print("Final embedded quantity/rebirth checks passed")
