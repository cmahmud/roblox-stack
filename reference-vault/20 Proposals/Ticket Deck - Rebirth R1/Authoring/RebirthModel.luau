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
