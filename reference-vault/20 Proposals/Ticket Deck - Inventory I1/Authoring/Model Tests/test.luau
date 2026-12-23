local InventoryModel=(function()
-- Inventory I1: local visual fixtures only; replay starts from the same set.
-- Each row is one stack. Its lock and equip preview apply to that stack.
local InventoryModel = {}
InventoryModel.__index = InventoryModel

-- Name, local art silhouette, rarity, quantity, value each, locked, equipped.
-- First set deliberately agrees with the original seven mock Case results.
local fixtures = {
    {"Harbor Cap",       1,1,18,       35},
    {"Bayside Shades",   2,2,11,       55},
    {"Coral Headphones", 3,3, 5,       80},
    {"Solar Crown",      4,4, 4,      150},
    {"Frostband Visor",  5,5, 3,      375},
    {"Brasswing Mantle", 6,6, 2,      750,true},
    {"Signal Lantern",   7,7, 1,    1_250},
    {"Willow Cap",       1,2,24,      120},
    {"Quarry Shades",    2,1, 9,       45},
    {"Tide Headphones",  3,4, 3,    2_700},
    {"Ember Crown",      4,7, 1,  837_500,true},
    {"Gullwing Visor",   5,3, 6,      840},
    {"Cobalt Mantle",    6,5, 2,   35_900},
    {"Vale Lantern",     7,6, 1,  131_500},
    {"Port Cap",         1,1,14,       25},
    {"Pier Shades",      2,4, 5,    1_500},
    {"Mist Headphones",  3,2, 8,      325,false,true},
    {"Gale Crown",       4,6, 1,  182_500,true},
    {"Drift Visor",      5,3, 5,    1_025},
    {"Twilight Mantle",  6,7, 1,1_425_000},
    {"Aurora Lantern",   7,5, 3,   27_500},
}

function InventoryModel.new()
    local self = setmetatable({
        rows = {}, selected = nil, picked = {},
        _version = 0, _quotes = setmetatable({}, {__mode = "k"}),
    }, InventoryModel)
    for id, f in ipairs(fixtures) do
        self.rows[id] = {
            id=id, name=f[1], art=f[2], rarity=f[3], quantity=f[4], value=f[5],
            locked=f[6] == true, equipped=f[7] == true,
        }
    end
    return self
end

function InventoryModel:get(id)
    return self.rows[id]
end

function InventoryModel:totals()
    local total, count, distinct = 0, 0, 0
    for _, row in pairs(self.rows) do
        total += row.value * row.quantity
        count += row.quantity
        distinct += 1
    end
    return total, count, distinct
end

local function matches(row, filter)
    if filter == nil or filter == "All" then return true end
    if filter == "Equipped" then return row.equipped end
    if filter == "Duplicates" then return row.quantity > 1 end
    if filter == "Locked" then return row.locked end
    if filter == "Unlocked" then return not row.locked end
    return row.rarity == filter
end
local function rank(row, sort)
    if sort == "Quantity" then return row.quantity end
    if sort == "Value" or sort == "Lowest" then return row.value end
    if sort == "RAP" then return row.value * row.quantity end
    if sort == "Name" then return row.name end
    return row.id
end

function InventoryModel:visible(query, sort, filter)
    local needle = string.lower(query or ""):match("^%s*(.-)%s*$")
    local result = {}
    for _, row in pairs(self.rows) do
        if matches(row, filter) and string.find(string.lower(row.name), needle, 1, true) then
            table.insert(result, row)
        end
    end
    table.sort(result, function(a,b)
        local x, y = rank(a,sort), rank(b,sort)
        if x == y then return a.id > b.id end
        if sort == "Name" or sort == "Lowest" then return x < y end
        return x > y
    end)
    return result
end

function InventoryModel:select(id)
    if id ~= nil and not self.rows[id] then return false end
    self.selected = id
    return true
end
function InventoryModel:pick(id)
    if not self.rows[id] then return false end
    self.picked[id] = not self.picked[id] or nil
    return self.picked[id] == true
end
function InventoryModel:picks()
    local ids = {}
    for id in pairs(self.picked) do
        if self.rows[id] then table.insert(ids, id) end
    end
    table.sort(ids)
    return ids
end
function InventoryModel:clear()
    table.clear(self.picked)
end
function InventoryModel:pickAll(visibleRows)
    for _, row in ipairs(visibleRows) do
        if self.rows[row.id] then self.picked[row.id] = true end
    end
end

function InventoryModel:lock(ids, locked)
    local changed = 0
    if type(locked) ~= "boolean" then return changed end
    for _, id in ipairs(ids) do
        local row = self.rows[id]
        if row and row.locked ~= locked then
            row.locked = locked
            changed += 1
        end
    end
    if changed > 0 then self._version += 1 end
    return changed
end

function InventoryModel:equip(id)
    local row = self.rows[id]
    if not row then return false end
    row.equipped = not row.equipped
    return row.equipped
end

function InventoryModel:unequipAll()
    local changed = 0
    for _, row in pairs(self.rows) do
        if row.equipped then
            row.equipped = false
            changed += 1
        end
    end
    return changed
end

-- Quotes freeze the exact visible decision. A delayed modal can never
-- apply to a different selection or expand after an unlock. Never charge.
function InventoryModel:quote(ids, singleCount)
    local quoted, amounts, seen = {}, {}, {}
    local total, quantity, locked = 0, 0, 0
    if singleCount ~= nil and (#ids ~= 1 or type(singleCount) ~= "number"
        or singleCount < 1 or singleCount % 1 ~= 0) then
        ids = {}
    end
    for _, id in ipairs(ids) do
        local row = self.rows[id]
        if row and not seen[id] then
            seen[id] = true
            if row.locked then
                locked += 1
            elseif singleCount == nil or singleCount <= row.quantity then
                local count = singleCount or row.quantity
                amounts[id] = count
                table.insert(quoted, id)
                total += count * row.value
                quantity += count
            end
        end
    end
    local q = table.freeze({
        ids=table.freeze(quoted), quantity=quantity, total=total, locked=locked,
    })
    self._quotes[q] = {version=self._version, amounts=amounts}
    return q
end

function InventoryModel:sell(q)
    local pending = self._quotes[q]
    if not pending then return false, "Invalid quote" end
    self._quotes[q] = nil
    if pending.version ~= self._version then return false, "Selection changed" end
    if q.quantity == 0 then return false, "No unlocked items" end
    -- Validate the entire batch before mutating any row. Confirmation
    -- preferences bypass only the prompt, never these checks.
    local total = 0
    for _, id in ipairs(q.ids) do
        local row, count = self.rows[id], pending.amounts[id]
        if not row or row.locked or count > row.quantity then
            return false, "Selection changed"
        end
        total += count * row.value
    end
    if total ~= q.total then return false, "Selection changed" end
    for _, id in ipairs(q.ids) do
        local row = self.rows[id]
        row.quantity -= pending.amounts[id]
        self.picked[id] = nil
        if row.quantity == 0 then
            self.rows[id] = nil
            if self.selected == id then self.selected = nil end
        end
    end
    self._version += 1
    return true, total
end
return InventoryModel

end)()
local m=InventoryModel.new()
local initial, quantity, kinds=m:totals()
assert(initial>1e6 and kinds==21 and quantity>kinds)
print("Initial RAP, quantities, distinct stacks", initial,quantity,kinds)
assert(m:visible()[1].name=="Aurora Lantern")
assert(#m:visible("  LaNTeRn  ")==3)
for _, pattern in ipairs({"%","[",".","*","^","$","+","]"}) do assert(#m:visible(pattern)==0) end
assert(#m:visible("","Recent","Locked")==3 and #m:visible("",nil,"Unlocked")==18)
assert(#m:visible("",nil,"Equipped")==1)
for r=1,7 do assert(#m:visible("",nil,r)==3) end
local dup=m:visible("","Recent","Duplicates")
for _,row in ipairs(dup) do assert(row.quantity>1) end
assert(#dup==16)
for _,key in ipairs({"Name","Value","Lowest","RAP","Quantity","Recent"}) do
    local rows=m:visible("",key)
    for i=2,#rows do
        local a,b = rows[i-1],rows[i]
        if key=="Name" then assert(a.name < b.name)
        elseif key=="Value" then assert(a.value >= b.value)
        elseif key=="Lowest" then assert(a.value <= b.value)
        elseif key=="Quantity" then assert(a.quantity >= b.quantity)
        elseif key=="RAP" then assert(a.quantity*a.value >= b.quantity*b.value)
        else assert(a.id>b.id) end
    end
end
assert(m:select(7) and m:pick(1) and m.selected==7)
m:pickAll(m:visible("Lantern"))
assert(#m:picks()==4 and m.picked[1] and m.picked[7] and m.picked[14] and m.picked[21])
assert(not m:pick(7) and m.selected==7)
m:clear();assert(#m:picks()==0 and m.selected==7)
assert(m:equip(6));assert(#m:visible("",nil,"Equipped")==2)
assert(m:unequipAll()==2 and m:unequipAll()==0)
assert(m:equip(1) and not m:equip(1))
assert(not m:select(55) and not m:pick(55) and not m:equip(55))
print("PASS: 7 rarities, 6 sort modes, literal search, filters, independent inspect and picks, equip previews")
local a=m:quote({1},1)
assert(a.quantity==1 and a.total==35)
assert(not pcall(function()a.ids[1]=2 end) and not pcall(function()a.total=2 end))
assert(not m:sell(table.clone(a)))
assert(not InventoryModel.new():sell(a))
local ok,amount=m:sell(a)
assert(ok and amount==35 and m:get(1).quantity==17 and m:totals()==initial-35)
assert(not m:sell(a))
for _,count in ipairs({-1,0,0.5,18,math.huge,"2"}) do assert(not m:sell(m:quote({1},count))) end
assert(not m:sell(m:quote({1,2},1)))
local b=m:quote({1,2})
assert(m:lock({2},true)==1 and not m:sell(b))
assert(m:get(1).quantity==17 and m:get(2).quantity==11)
assert(m:lock({2},false)==1 and not m:sell(b))
local c=m:quote({6,11,18,18})
assert(c.quantity==0 and c.locked==3 and not m:sell(c))
assert(m:get(6).locked and m:get(11).locked and m:get(18).locked)
local d=m:quote({1,2,2,6,11,1,11})
assert(d.quantity==28 and #d.ids==2 and d.locked==2 and d.total==17*35+11*55)
local stale=m:quote({7})
m:select(1);m:pick(1);m:pick(6)
ok,amount=m:sell(d);assert(ok and amount==d.total)
assert(m.selected==nil and not m.picked[1] and m.picked[6])
assert(not m:sell(stale))
assert(m:get(1)==nil and m:get(2)==nil)
print("PASS: single/whole stack, mixed bulk lock exclusion, tamper, stale, foreign, duplicate and replay protections")
m:pickAll(m:visible())
local all=m:quote(m:picks())
assert(all.locked==3 and m:sell(all))
local total,left,stacks=m:totals()
assert(stacks==3 and left==4 and #m:picks()==3 and total==2*750+837500+182500)
assert(not m:sell(m:quote(m:picks())))
m:lock(m:picks(),false);assert(m:sell(m:quote(m:picks())))
assert(m:totals()==0 and #m:visible()==0 and #m:picks()==0)
assert(InventoryModel.new():totals()==initial)
print("PASS: empty inventory, fresh session restores original fixtures")
-- Reproducible model-based sequence: never consume a locked row, always conserve quantity and RAP.
local seed=53141
local function draw(n)
    seed=(seed*16807)%2147483647
    return 1+seed%n
end
local sales, skips=0,0
for session=1,50 do
    local z=InventoryModel.new()
    for step=1,100 do
        local ids={draw(21),draw(21),draw(21)}
        if draw(2)==1 then z:lock({ids[1]},draw(2)==1) end
        local before,units=z:totals()
        local locked={}
        for _,r in ipairs(z:visible("",nil,"Locked")) do locked[r.id]=r.quantity end
        local q=if draw(2)==1 then z:quote(ids) else z:quote({ids[1]},1)
        if draw(5)==1 then z:lock({ids[2]},true) end
        local success,amount=z:sell(q)
        if success then sales+=1 else skips+=1 end
        local after,count=z:totals()
        assert(before-after==(success and amount or 0) and units-count==(success and q.quantity or 0))
        for id,n in pairs(locked) do assert(z:get(id).quantity==n and z:get(id).locked) end
        assert(not z:sell(q))
    end
end
print("PASS: randomized 5000 iterations, applied, ignored",sales,skips)
