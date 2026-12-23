-- U2: client-side mock receipts only. No grants, odds commitments, wallet
-- writes, inventory changes, remotes or saved progression. The public handle
-- stays mounted while each action atomically publishes a new frozen snapshot.
local Batch = {}
local snapshots = setmetatable({}, {__mode = "k"})
local handleType = table.freeze({
    __index = function(handle, key)
        local current = snapshots[handle]
        if current then return current[key] end
    end,
})

local function whole(n)
    return type(n) == "number" and n >= 0 and n < math.huge and n % 1 == 0
end

function Batch.roll(receipt, count, pool, weights, rng)
    assert(whole(receipt) and whole(count) and count > 0, "Invalid mock receipt")
    assert(#pool == #weights and #pool > 0, "Invalid mock reward table")
    local limits, tickets = {}, 0
    for i = 1, #pool do
        assert(whole(weights[i]) and whole(pool[i][3]), "Invalid mock weight or value")
        tickets += weights[i]
        limits[i] = tickets
    end
    assert(tickets > 0, "Empty mock reward table")
    -- Independent draws with replacement. A group is created at first sight;
    -- the ribbon's anchor is always groups[1]. Never allocate a tile per draw.
    local groups, byId, total = {}, {}, 0
    for _ = 1, count do
        local ticket = rng:NextInteger(1, tickets)
        local id = 1
        while ticket > limits[id] do id += 1 end
        local group = byId[id]
        if not group then
            group = {id=id, count=0, unit=pool[id][3], sold=0, paid=0, equipped=false}
            byId[id] = group
            groups[#groups+1] = group
        end
        group.count += 1
        total += group.unit
    end
    for _, group in ipairs(groups) do table.freeze(group) end
    local handle = table.freeze(setmetatable({}, handleType))
    snapshots[handle] = table.freeze({
        receipt=receipt, count=count, total=total, groups=table.freeze(groups),
        version=0, sold=0, payout=0, kept=false,
    })
    return handle
end

function Batch.snapshot(handle)
    return snapshots[handle]
end

local function current(handle, receipt, version)
    local s = snapshots[handle]
    if s and not s.kept and s.receipt == receipt and s.version == version and s.sold < s.count then
        return s
    end
end

local function commit(handle, previous, groups, sold, payout, kept)
    snapshots[handle] = table.freeze({
        receipt=previous.receipt, count=previous.count, total=previous.total,
        groups=groups, sold=sold, payout=payout, kept=kept,
        version=previous.version + 1,
    })
end

-- Explicit index: sell exactly one copy of that item. Nil: sell every
-- unsold copy. Return this transaction's delta, not the accumulated payout.
function Batch.sell(handle, receipt, version, which)
    local s = current(handle, receipt, version)
    if not s or (which ~= nil and not s.groups[which]) then return 0, 0 end
    local groups = table.clone(s.groups)
    local delta, sold = 0, 0
    for i, old in ipairs(groups) do
        if (which == nil or which == i) and old.sold < old.count then
            local amount = which == nil and old.count - old.sold or 1
            local group = table.clone(old)
            group.sold += amount
            group.paid += amount * old.unit
            if group.sold == group.count then group.equipped = false end
            delta += amount * old.unit
            sold += amount
            groups[i] = table.freeze(group)
        end
    end
    if sold > 0 then
        commit(handle, s, table.freeze(groups), s.sold + sold, s.payout + delta, false)
    end
    return delta, sold
end

function Batch.equip(handle, receipt, version, which)
    local s = current(handle, receipt, version)
    local old = s and s.groups[which]
    if not old or old.sold >= old.count then return false end
    local groups = table.clone(s.groups)
    local group = table.clone(old)
    group.equipped = not old.equipped
    groups[which] = table.freeze(group)
    commit(handle, s, table.freeze(groups), s.sold, s.payout, false)
    return true
end

function Batch.keep(handle, receipt, version)
    local s = current(handle, receipt, version)
    if not s then return false end
    commit(handle, s, s.groups, s.sold, s.payout, true)
    return true
end

return table.freeze(Batch)
