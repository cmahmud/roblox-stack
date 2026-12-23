-- U3: pure, local preview math. One weighted choice per receipt, no per-copy loop.
local Stack = {}
local MAX_SAFE = 9007199254740991
local function whole(n)
    return type(n) == "number" and n >= 0 and n <= MAX_SAFE and n % 1 == 0
end

-- Safety boundary for exact Luau integers, not a progression cap. Reject any
-- inexact potential payout BEFORE consuming a draw, even on low-cost cases.
function Stack.quote(price, count, balance, highestUnit)
    if not whole(price) or not whole(count) or count < 1 then return nil, false end
    local total = price * count
    if total > MAX_SAFE or (highestUnit ~= nil and
        (not whole(highestUnit) or highestUnit * count > MAX_SAFE)) then
        return nil, false
    end
    return total, whole(balance) and total <= balance
end

function Stack.roll(receipt, count, pool, weights, rng)
    assert(whole(receipt) and whole(count) and count > 0, "Invalid mock receipt")
    assert(#pool == #weights and #pool > 0, "Invalid mock reward table")
    local tickets = 0
    for id, entry in ipairs(pool) do
        assert(whole(weights[id]) and whole(entry[3]) and entry[3] * count <= MAX_SAFE, "Invalid mock stack")
        tickets += weights[id]
    end
    assert(tickets > 0 and tickets <= 2147483647, "Invalid mock weights")
    local draw = rng:NextInteger(1, tickets)
    for id, weight in ipairs(weights) do
        draw -= weight
        if draw <= 0 then
            local unit = pool[id][3]
            return table.freeze({receipt=receipt, id=id, count=count, unit=unit, total=unit * count})
        end
    end
    error("Invalid mock draw")
end

return table.freeze(Stack)
