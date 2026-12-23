-- Inventory I2: local visual fixtures only; replay starts from the same set.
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

-- Local art variants, not a catalog fetch or an item generator for live use.
-- One pigment per collection (HSV degrees, saturation %, value %).
local colors = {
    {"Eclipse",244,22,94}, {"Spruce",153,72,63}, {"Cherry",348,83,97},
    {"Dusk",268,70,88}, {"Mariner",212,91,87}, {"Saffron",39,95,99},
    {"Beryl",143,54,90}, {"Foxfire",14,87,96}, {"Opal",186,25,100},
    {"Plum",309,70,67}, {"Arcade",332,88,98}, {"Honey",47,83,96},
    {"Lagoon",179,74,79}, {"Sage",109,29,72}, {"Orchid",284,56,93},
    {"Timber",5,56,65}, {"Glass",201,50,99}, {"Pine",134,69,55},
    {"Rust",19,79,69}, {"Bloom",334,51,99}, {"Wisp",86,49,99},
    {"Fable",254,76,96}, {"Cinder",5,92,87}, {"Rill",192,95,89},
    {"Snow",213,10,98}, {"Echo",226,41,78}, {"Maple",26,91,95},
    {"Spear",169,67,63}, {"Indigo",230,84,78}, {"Moss",79,71,70},
    {"Vesper",278,78,65}, {"Kelpie",168,82,93}, {"Glade",120,53,91},
    {"Pearl",32,14,99}, {"Reef",8,66,100}, {"Ivy",145,94,71},
    {"Lapis",223,79,99}, {"Aster",295,65,87}, {"Pebble",21,32,73},
    {"Lime",77,93,97}, {"Dawn",344,40,97}, {"Onyx",217,33,39},
    {"Violet",273,90,89}, {"Dune",49,42,86}, {"Lake",199,82,82},
}
local styles={"Cap","Shades","Headphones","Crown","Visor","Mantle","Lantern"}
local samplePrices={25,80,175,450,1400,2800,7200,38500}
-- Hand-picked edges. Avoid multiplying two stress values into a rounded double.
local stressRows={
    [36]={987_654_321_098,35},
    [109]={1,1_800_000_000_000_000},
    [132]={999_999,555},
    [181]={4,999_999},
    [219]={1_000_000,95},
    [244]={1,1_000_000},
    [301]={5,999_999_999},
    [331]={10_111_222,9_999_900},
}
local function buildFixtures(stress)
    local rows=table.create(#fixtures+#colors*#styles)
    for id,f in ipairs(fixtures) do
        rows[id]={
            id=id, name=f[1], art=f[2], rarity=f[3], quantity=f[4], value=f[5],
            locked=f[6]==true, equipped=f[7]==true, recent=id,
        }
    end
    for i,pigment in ipairs(colors) do
        for j=1,#styles do
            local id=#fixtures+(i-1)*#styles+j
            local art=(j+2)%#styles+1
            local rarity=(i*3+j*5-1)%8+1
            local quantity=id%5==0 and 1 or (id*31)%63+2
            local value=samplePrices[rarity]+(id*17)%41*5
            local edge=stress and stressRows[id]
            if edge then quantity,value=edge[1],edge[2] end
            rows[id]={
                id=id, name=pigment[1].." "..styles[art], art=art, rarity=rarity,
                quantity=quantity, value=value, locked=id%17==0, equipped=false,
                hue=pigment[2]/360, sat=pigment[3]/100, bright=pigment[4]/100,
                -- The seven newest I1 samples and a silver showcase lead the grid.
                recent=id==22 and 14.5 or 22-id,
            }
        end
    end
    local total=0
    for _,row in ipairs(rows) do
        row.search=string.lower(row.name)
        total+=row.quantity*row.value
    end
    -- All per-stack and aggregate mock quotes must remain exact integers.
    assert(total<=9_007_199_254_740_991, "Sample inventory exceeds exact RAP range")
    return rows
end

function InventoryModel.new(stress)
    return setmetatable({
        rows=buildFixtures(stress==true), selected=nil, picked={},
        _version=0, _quotes=setmetatable({}, {__mode="k"}),
    },InventoryModel)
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
    return row.recent
end

function InventoryModel:visible(query, sort, filter)
    -- Literal terms in any order. Deduplicate repeated words, and exit early:
    -- no display name is longer than two words of 10 characters each.
    local terms,result={},{}
    local used={}
    for term in string.gmatch(string.lower(query or ""),"%S+") do
        if #term>21 then return result end
        if not used[term] then
            used[term]=true
            table.insert(terms,term)
        end
    end
    for _,row in pairs(self.rows) do
        if matches(row,filter) then
            local found=true
            for _,term in ipairs(terms) do
                if not string.find(row.search,term,1,true) then found=false;break end
            end
            if found then table.insert(result,row) end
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
