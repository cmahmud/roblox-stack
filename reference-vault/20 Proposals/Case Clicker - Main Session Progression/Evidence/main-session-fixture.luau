local MAX=9007199254740991
local frameCallback=nil
local clock={}
function clock:Connect(cb)
 frameCallback=cb
 return {Disconnect=function()frameCallback=nil end}
end
local game={GetService=function(_,n) assert(n=="RunService");return {RenderStepped=clock} end}
local rebirth={arith={checkedProduct=function(a,b)return a*b end,checkedSum=function(a,b)return a+b end}}

local Catalogue=(function()
local Catalogue={}
local fixtures = {
    {"Harbor Cap",       1,1,18,       35},
    {"Marshlight Mask",   2,2,11,       55},
    {"Coral Headphones", 3,3, 5,       80},
    {"Solar Crown",      4,4, 4,      150},
    {"Glacier Forkhorns",  5,5, 3,      375},
    {"Brasswing Mantle", 6,6, 2,      750,true},
    {"Quaykeeper Tablet",   7,7, 1,    1_250},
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
    {"Blackglass Signal",7,8,1,25000,true},
}
local references={
{id="roblox:1365767",robloxAssetId=1365767,name="Valkyrie Helm",creator="Roblox",category="Avatar accessory",status="Limited",playable=false,permission="research-only",nativeType=8,nativeKind='HatAccessory',permitRig=false},
{id="roblox:628771505",robloxAssetId=628771505,name="Black Iron Horns",creator="Roblox",category="Avatar accessory",status="Limited U",playable=false,permission="research-only",nativeType=8,nativeKind='HatAccessory',permitRig=false},
{id="roblox:172309919",robloxAssetId=172309919,name="Workclock Headphones",creator="Roblox",category="Avatar accessory",status="Off-sale",playable=false,permission="research-only",nativeType=8,nativeKind='HatAccessory',permitRig=false},
{id="roblox:10468797",robloxAssetId=10468797,name="Ban Hammer",creator="Roblox",category="Gear",status="Historical gear",playable=false,permission="research-only",nativeType=19,nativeKind=nil,permitRig=false},
{id="roblox:1029025",robloxAssetId=1029025,name="Classic ROBLOX Fedora",creator="Roblox",category="Avatar accessory",status="Classic hat",playable=false,permission="research-only",nativeType=8,nativeKind='HatAccessory',permitRig=false},
{id="roblox:10476359",robloxAssetId=10476359,name="Paper Hat",creator="Roblox",category="Avatar accessory",status="Official preview sample",playable=false,permission="research-only",nativeType=8,nativeKind='HatAccessory',permitRig=true},
{id="roblox:11884330",robloxAssetId=11884330,name="Nerd Glasses",creator="Roblox",category="Avatar accessory",status="Official preview sample",playable=false,permission="research-only",nativeType=42,nativeKind='FaceAccessory',permitRig=true},
{id="roblox:1285307",name="Sparkle Time Fedora",creator="Roblox",category="Hat",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=1285307,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:21070012",name="Dominus Empyreus",creator="Roblox",category="Hat",status="Limited U",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=21070012,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:31101391",name="Dominus Infernus",creator="Roblox",category="Hat",status="Limited U",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=31101391,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:20573078",name="Shaggy",creator="Roblox",category="Hair",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=20573078,nativeType=41,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:1028606",name="Red Baseball Cap",creator="Roblox",category="Hat",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=1028606,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:1230406650",name="Goldlika: Genius",creator="Roblox",category="Neck",status="Limited U",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="Off Sale",robloxAssetId=1230406650,nativeType=43,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:628803591",name="Wanwood Round Shades",creator="Roblox",category="Face accessory",status="Limited U",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="Off Sale",robloxAssetId=628803591,nativeType=42,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:10855907451",name="TH Monogram Backpack",creator="Roblox",category="Back",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=10855907451,nativeType=46,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:2528067691",name="Catrina Dia de Muertos Mask",creator="Roblox",category="Face accessory",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=2528067691,nativeType=42,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:107334338147739",name="The Requiem",creator="Roblox",category="Back",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=107334338147739,nativeType=46,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:103851361938518",name="Tereggcotta Flower Pot",creator="Roblox",category="Waist",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=103851361938518,nativeType=47,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:99742784495587",name="Tortegga",creator="Roblox",category="Shoulder",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=99742784495587,nativeType=44,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:112278583934553",name="Holo Vestiges",creator="Roblox",category="Shoulder",status="Limited U",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=112278583934553,nativeType=44,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:103271384871218",name="Plus-Enhanced Wrenchpack",creator="Roblox",category="Back",status="Off-sale",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="Off Sale",robloxAssetId=103271384871218,nativeType=46,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:93251876472765",name="Plus Days-igner Shades",creator="Roblox",category="Face accessory",status="Off-sale",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="Off Sale",robloxAssetId=93251876472765,nativeType=42,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:109199573202904",name="WASD Necklace",creator="Roblox",category="Neck",status="Off-sale",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="Off Sale",robloxAssetId=109199573202904,nativeType=43,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:417457461",name="ROBLOX 'R' Baseball Cap",creator="Roblox",category="Hat",status="Catalogue item",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="Free",robloxAssetId=417457461,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:6590454426",name="Paw Lapel Pin",creator="Roblox",category="Front",status="Off-sale",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="Off Sale",robloxAssetId=6590454426,nativeType=45,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:1213426586",name="Frozen Hair for Cold People",creator="Roblox",category="Hair",status="Off-sale",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="Off Sale",robloxAssetId=1213426586,nativeType=41,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:98253569",name="Plad's ROBLOX Tablet",creator="Roblox",category="Gear",status="Limited U",permission="research-only",recordScope="A1 archive",observedDate="2026-12-18",availabilityNote="Off Sale",robloxAssetId=98253569,nativeType=19,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:97886188",name="TheGamer101's ROBLOX Tablet",creator="Roblox",category="Gear",status="Limited U",permission="research-only",recordScope="A1 archive",observedDate="2026-12-18",availabilityNote="catalogue reports purchasable",robloxAssetId=97886188,nativeType=19,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:99254437",name="Scython's ROBLOX Tablet",creator="Roblox",category="Gear",status="Limited U",permission="research-only",recordScope="A1 archive",observedDate="2026-12-18",availabilityNote="catalogue reports purchasable",robloxAssetId=99254437,nativeType=19,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:264611665",name="Black Iron Domino Crown of Interns",creator="Roblox",category="Hat",status="Historic program",permission="research-only",recordScope="A1 archive",observedDate="2026-12-18",availabilityNote="Off Sale",robloxAssetId=264611665,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:1235488",name="Clockwork's Headphones",creator="Roblox",category="Hat",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-18",availabilityNote="catalogue reports purchasable",robloxAssetId=1235488,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:1323384",name="The Ice Crown",creator="Roblox",category="Hat",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-18",availabilityNote="catalogue reports purchasable",robloxAssetId=1323384,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:193659065",name="Golden Antlers",creator="Roblox",category="Hat",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-18",availabilityNote="catalogue reports purchasable",robloxAssetId=193659065,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:1055296",name="Teapot Turret",creator="Roblox",category="Hat",status="Off-sale",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Off sale",robloxAssetId=1055296,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:89171071",name="Boss White Hat",creator="Roblox",category="Hat",status="Off-sale",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Off sale",robloxAssetId=89171071,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:48545806",name="Dominus Frigidus",creator="Roblox",category="Hat",status="Limited U",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Off sale; resale observed",robloxAssetId=48545806,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:1031429",name="Domino Crown",creator="Roblox",category="Hat",status="Limited",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Off sale; resale observed",robloxAssetId=1031429,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:382881117",name="Tix Wings",creator="Roblox",category="Back",status="Off-sale",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Off sale",robloxAssetId=382881117,nativeType=46,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:6845619373",name="Sparks' Winner Wings",creator="Roblox",category="Back",status="Historic program",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Off sale",robloxAssetId=6845619373,nativeType=46,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:169602388",name="Intern Racing Chair 2014",creator="Roblox",category="Gear",status="Historic gear",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Catalogue reports purchasable",robloxAssetId=169602388,nativeType=19,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:72082328",name="Red Sparkle Time Fedora",creator="Roblox",category="Hat",status="Limited U",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Off sale; resale observed",robloxAssetId=72082328,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:5731050224",name="Gold Crown of O’s",creator="Roblox",category="Hat",status="Historic program",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Off sale",robloxAssetId=5731050224,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:383223827",name="Eggmin Bunny Ears",creator="Roblox",category="Hat",status="Off-sale",permission="research-only",recordScope="A5 targeted",observedDate="2026-12-18",availabilityNote="Off sale; no resale reported",robloxAssetId=383223827,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
}
local ids,keywords={},{}
local originals={}
local categories={"Caps","Face accessories","Headphones","Crowns","Visors","Wings and mantles","Gear"}
for i,f in ipairs(fixtures) do
 local a=table.freeze({id="original:"..string.lower(f[1]):gsub("[^%w]+","-"),name=f[1],category=i==5 and "Horns" or i==7 and "Cosmetic gear" or categories[f[2]],creator="Case Clicker prototype",rarity=f[3],inGameRap=f[5],art=f[2],role=({[2]="mask",[5]="horns",[7]="tablet"})[i],permission="original-local",availability="Local",playable=true,status="Original",thumbnail="Native viewport",model="Local geometry",equipment="Viewport only"})
 originals[i]=a;ids[a.id]=a
 keywords[a.id]=string.lower(a.name.." "..a.category.." "..a.creator)
end
for _,a in ipairs(references) do
 assert(not ids[a.id]);ids[a.id]=table.freeze(a)
 local archiveName=a.status=="Classic hat" and " Limited" or ""
 keywords[a.id]=string.lower(a.name.." "..a.category.." "..a.creator.." "..a.status..archiveName.." "..a.robloxAssetId)
end
Catalogue.stock=table.freeze(fixtures)
Catalogue.originals=table.freeze(originals)
Catalogue.research=table.freeze(references)
function Catalogue.find(id) return ids[id] end
function Catalogue.isPlayable(a)
 return type(a)=="table" and ids[a.id]==a and a.playable==true and a.permission=="original-local" and not a.robloxAssetId
end
function Catalogue.casePool()
 local p={}
 for i=1,7 do
  local a=originals[i]
  assert(Catalogue.isPlayable(a) and a.rarity==i and a.art==i)
  p[i]=table.freeze({a.name,a.rarity,a.inGameRap,id=a.id,art=a.art})
 end
 return table.freeze(p)
end
function Catalogue.query(raw,rarity)
 local result={}
 local needle=string.lower(raw or ""):sub(1,80)
 for _,group in ipairs({originals,references}) do
  for _,a in ipairs(group) do
   if (not rarity or rarity==0 or a.rarity==rarity or (rarity==9 and not a.playable))
       and string.find(keywords[a.id],needle,1,true) then
    result[#result+1]=a
   end
  end
 end
 return result
end
return table.freeze(Catalogue)

end)()

local InventoryModel=(function()
-- Inventory I2: local visual fixtures only; replay starts from the same set.
-- Each row is one stack. Its lock and equip preview apply to that stack.
local InventoryModel = {}
InventoryModel.__index = InventoryModel

-- A new local play session has no stock. Art/catalogue definitions are not ownership.
function InventoryModel.new()
    return setmetatable({
        rows={}, selected=nil, picked={}, _recent=0,
        _version=0, _quotes=setmetatable({}, {__mode="k"}),
    },InventoryModel)
end

function InventoryModel:capacityFor(unit)
    local total=self:totals()
    if type(unit)~="number" or unit<1 or unit>MAX or unit%1~=0 or total<0 or total>MAX then return 0 end
    return math.floor((MAX-total)/unit)
end

function InventoryModel:grantOriginal(poolIndex,entry,count)
    local a=type(poolIndex)=="number" and Catalogue.originals[poolIndex]
    if not a or a.rarity~=poolIndex or a.art~=poolIndex or not Catalogue.isPlayable(a) or type(entry)~="table"
        or entry.id~=a.id or entry[3]~=a.inGameRap or entry[2]~=a.rarity
        or type(count)~="number" or not (count>=1 and count%1==0 and count<=self:capacityFor(a.inGameRap)) then return false end
    local row=self.rows[poolIndex]
    if row and (row.catalogueId~=a.id or row.value~=a.inGameRap or row.quantity>MAX-count) then return false end
    self._recent+=1
    if row then
        row.quantity+=count
        row.recent=self._recent
    else
        self.rows[poolIndex]={id=poolIndex, catalogueId=a.id, name=a.name, art=a.art, role=a.role, rarity=a.rarity,
            value=a.inGameRap, quantity=count, locked=false, equipped=false, recent=self._recent, search=a.name:lower()}
    end
    self._version+=1
    return true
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

-- Inventory I4. A set of rarities is a union. Each item property further
-- narrows it; changing lock state replaces the mutually exclusive choice.
InventoryModel.filters=table.freeze({"Equipped","Locked","Unlocked","Duplicates",1,2,3,4,5,6,7,8})
function InventoryModel.toggleFilter(set,key)
    if key=="All" then table.clear(set);return end
    if not table.find(InventoryModel.filters,key) then return end
    if key=="Locked" then set.Unlocked=nil elseif key=="Unlocked" then set.Locked=nil end
    set[key]=not set[key] or nil
end

function InventoryModel.describeFilters(set)
    local out,first={},nil
    for _,key in ipairs(InventoryModel.filters) do
        if set[key] then
            first=first or key
            out[#out+1]=tostring(key)
        end
    end
    return #out==0 and "All" or table.concat(out,"+"),#out,first
end

local function matches(row, filter, byRarity)
    if type(filter)=="table" then
        return (not byRarity or filter[row.rarity])
            and (not filter.Equipped or row.equipped)
            and (not filter.Duplicates or row.quantity>1)
            and (not filter.Locked or row.locked)
            and (not filter.Unlocked or not row.locked)
    end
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
    local byRarity=false
    if type(filter)=="table" then
        for i=1,8 do
            if filter[i] then byRarity=true;break end
        end
    end
    for _,row in pairs(self.rows) do
        if matches(row,filter,byRarity) then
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
-- Count copies, including protected stacks. Sale eligibility is computed
-- independently by quote(); a selection must not be presented as a payout.
function InventoryModel:selectionTotals()
    local quantity,total,stacks,sellable,payout=0,0,0,0,0
    for id in pairs(self.picked) do
        local row=self.rows[id]
        if row then
            stacks+=1
            quantity+=row.quantity
            total+=row.quantity*row.value
            if not row.locked then
                sellable+=row.quantity
                payout+=row.quantity*row.value
            end
        end
    end
    return quantity,total,stacks,sellable,payout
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
-- Rebirth uses this same row table, including the player's existing locks
-- and equip previews. Exact math handles the aggregate, even at a carry.
function InventoryModel:rebirthSnapshot()
    local rap,unlockedStacks,lockedStacks,lockedEquipped=0,0,0,0
    local arithmetic=rebirth.arith
    for _,row in pairs(self.rows) do
        if row.locked then
            lockedStacks+=1
            if row.equipped then lockedEquipped+=1 end
        else
            local stack=arithmetic.checkedProduct(row.quantity,row.value)
            rap=stack and arithmetic.checkedSum(rap,stack)
            if rap==nil then return nil end
            unlockedStacks+=1
        end
    end
    return table.freeze({rap=rap,version=self._version,unlockedStacks=unlockedStacks,
        lockedStacks=lockedStacks,lockedEquipped=lockedEquipped})
end

function InventoryModel:rebirthReset(expected)
    -- Verify current inventory against the receipt. Keep each actual locked
    -- row intact: not a regrant, recreation, unequip or different RAP value.
    if not expected or self._version~=expected.version then return false end
    local seen=self:rebirthSnapshot()
    if not seen or seen.rap~=expected.rap or seen.unlockedStacks~=expected.unlockedStacks
        or seen.lockedStacks~=expected.lockedStacks or seen.lockedEquipped~=expected.lockedEquipped then return false end
    for id,row in pairs(self.rows) do
        if not row.locked then self.rows[id]=nil end
    end
    self.selected=nil;table.clear(self.picked);table.clear(self._quotes)
    self._version+=1
    return true
end

return InventoryModel

end)()

local OpeningMotion=(function()
-- Ticket Deck / Cases opening: deterministic, presentation only.
local RunService = game:GetService("RunService")
local Motion = {}

-- Times are seconds from confirmed preview. Lid = hinge start; reel = start of belt;
-- lock = winning artwork reaches the fixed pointer; finish = reward handoff.
-- pitch/gain tint local bundled cues only. Mass affects the 3D recoil transform.
local profiles = {
	Common    = {a=.12,b=.23,lid=.28,reel=.64,lock=2.35,finish=2.64,pitch=1.12,mass=.36,mode="paired-catch",heat=.22},
	Uncommon  = {a=.10,b=.29,lid=.32,reel=.69,lock=2.44,finish=2.76,pitch=1.22,mass=.32,mode="offset-catch",heat=.30},
	Rare      = {a=.14,b=.20,lid=.26,reel=.62,lock=2.42,finish=2.75,pitch=1.01,mass=.59,mode="linked-clamps",heat=.40},
	Epic      = {a=.16,b=.30,lid=.34,reel=.75,lock=2.55,finish=2.91,pitch=1.18,mass=.48,mode="rotary-release",heat=.52},
	Legendary = {a=.15,b=.35,lid=.40,reel=.86,lock=2.62,finish=3.04,pitch=.84,mass=.81,mode="heavy-bolt",heat=.62},
	Mythical  = {a=.11,b=.31,lid=.34,reel=.76,lock=2.62,finish=3.03,pitch=1.09,mass=.29,mode="sliding-sleeve",heat=.72},
	Ultimate  = {a=.16,b=.39,lid=.45,reel=.94,lock=2.80,finish=3.23,pitch=.76,mass=1,mode="bilateral-dogs",heat=.77},
}
local order = {"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate"}
local openingSeconds = 8
for _,p in pairs(profiles) do
 local ratio=openingSeconds/p.finish
 for _,phase in ipairs({"a","b","lid","reel","lock"}) do p[phase]*=ratio end
 p.finish=openingSeconds
end
local reducedEnd = .20
local minTickInterval = 1/9
local tickGate = .035
local function limit(x) return math.clamp(x,0,1) end
local function ease(x) return x*x*(3-2*x) end
local function smooth(a,b,t) return ease(limit((t-a)/(b-a))) end

local function forTier(tier)
	if typeof(tier) == "number" then return profiles[order[tier]] or profiles.Common end
	return profiles[tier] or profiles.Common
end
function Motion.Profile(tier) return table.clone(forTier(tier)) end
function Motion.Duration(tier,reduced) return if reduced then reducedEnd else forTier(tier).finish end

-- Normalized sample fields: latchA/latchB, latch, lid, lift, reel, landing, settle,
-- light, spark, reward are [0,1]; shake is signed [-1,1]. The reel endpoints are
-- exactly 0 and 1; multiply by current-layout start/end Δ to keep the winner pinned.
-- light is a warm in-case rig intensity, spark only a short masked dust plume.
-- No shader, full-screen flash or camera motion should be attached to either value.
-- "mode" is per-tier creative intent (pivot rig interpretation is a renderer choice).
function Motion.Sample(tier,elapsed,reduced)
	local p=forTier(tier)
	local t=math.max(0,elapsed)
	if reduced then
		local reward=smooth(.085,reducedEnd,t)
		-- Direct still-open pose on alternate static frame; no mechanical transform
		-- interpolation, lift, scroll, brightening, or transient particles.
		return {elapsed=t,latchA=1,latchB=1,latch=1,lid=1,lift=1,reel=1,reelFrame=1,
			landing=1,settle=1,light=0,spark=0,reward=reward,shake=0,mode=p.mode,
			phase=if t>=reducedEnd then "done" else "reduced",reduced=true}
	end
	local a=smooth(p.a,p.a+.065,t)
	local b=smooth(p.b,p.b+.075,t)
	local rawLid=limit((t-p.lid)/(p.reel-p.lid))
	local lid=if p.mode=="heavy-bolt" or p.mode=="bilateral-dogs"
		then ease(rawLid) else 1-(1-rawLid)^2
	local lift=smooth(p.lid+.045,p.reel+.085,t)
	local v=limit((t-p.reel)/(p.lock-p.reel))
	-- Match speeds at the join. Short eased take-up, then a long brake with a
	-- moving final ticket rather than a cubic's near-stationary last third.
	local accel,power=.119,2.18
	local junction=power*accel/(2*(1-accel)+power*accel)
	local reel=if v<accel then junction*(v/accel)^2 else
		1-(1-junction)*(1-(v-accel)/(1-accel))^power
	local landing=smooth(p.lock-.21,p.lock,t)
	local settle=smooth(p.lock,p.finish,t)
	-- Steel catches turn under the key light; a softer warm fill rises as the
	-- lid clears and dies before the reel is fully out. No camera or world FX.
	local key=smooth(p.b-.02,p.b+.06,t)*(1-smooth(p.b+.06,p.b+.17,t))
	local bloom=smooth(p.lid+.015,p.lid+.16,t)*(1-smooth(p.reel-.035,p.reel+.085,t))
	local light=limit(.085*key+(.15+.44*p.heat)*bloom)
	local dust=limit((.53+.53*p.heat)*smooth(p.lid+.04,p.lid+.115,t)*(1-smooth(p.reel-.115,p.reel+.035,t)))
	local n=t-p.b
	local shake=if n<=0 or n>.25 then 0 else p.mass*math.sin(n*38)*math.exp(-n*18)
	return {elapsed=t,latchA=a,latchB=b,latch=(a+b)*.5,lid=lid,lift=lift,reel=reel,reelFrame=v,
		landing=landing,settle=settle,light=light,spark=dust,reward=smooth(p.lock+.035,p.finish,t),
		shake=shake,mode=p.mode,phase=if t>=p.finish then "done" elseif t>=p.lock then
			"settle" elseif t>=p.reel then "reel" elseif t>=p.lid then "hinge" else "latch",reduced=false}
end

-- Begin({tier=string|1..7,reduced=bool,ticks=number,callbacks={
--   frame(frame), sound(cue,pitch,gain), complete(reason), hush()
-- }}) -> controller with :Reduce(), :Cancel(), :LastFrame(), :IsActive()
-- Any orientation/wallet/layout rebuild may reapply controller:LastFrame() to
-- a replacement renderer; never restart the clock, result, or sound sequence.
-- "ticks" = number of center distances crossed from starting item to winner
-- (16 default). No negative drift, no wrap and no fake near-miss.
function Motion.Begin(config)
	local p=forTier(config.tier)
	local cb=config.callbacks
	local ticks=math.clamp(math.floor(config.ticks or 16),1,64)
	local speed=math.clamp(config.speed or 1,1,1.15)
	local reduced=config.reduced==true
	local life=true
	local conn
	local elapsed=0
	local emitted={}
	local lastTick=-math.huge
	local tickIndex=0
	local lastFrame
	local controller={}
	local function slot(t,id,pitch,gain)
		if elapsed<t or emitted[id] or not life then return end
		emitted[id]=true
		-- Do not play late hinge cues over an already-visible later phase after a
		-- large frame hitch. Actual terminal reward remains correct regardless.
		if elapsed-t<.19 and cb.sound then cb.sound(id,pitch,gain) end
	end
	local function disconnect()
		if conn then conn:Disconnect();conn=nil end
	end
	local function stepFrame(t)
		lastFrame=Motion.Sample(config.tier,t,reduced)
		cb.frame(lastFrame)
		return lastFrame
	end
	local function finish(reason,alreadyFramed)
		if not life then return end
		life=false
		disconnect()
		if reason~="natural" and cb.hush then cb.hush() end
		if not alreadyFramed then stepFrame(Motion.Duration(config.tier,reduced)) end
		cb.complete(reason)
	end
	function controller:Cancel()
		if not life then return end
		life=false
		disconnect()
		if cb.hush then cb.hush() end
	end
	function controller:Reduce()
		if not life or reduced then return end
		reduced=true
		elapsed=0
		if cb.hush then cb.hush() end
		stepFrame(0)
	end
	function controller:LastFrame() return lastFrame end
	function controller:IsActive() return life end
	local function step(dt)
		if not life then return end
		elapsed+=math.max(0,dt)*(reduced and 1 or speed)
		local f=stepFrame(elapsed)
		if not life then return end
		if not reduced then
			slot(p.a,"catchA",p.pitch*1.16,.24)
			slot(p.b,"catchB",p.pitch*.88,.32)
			slot(p.lid+.05,"hinge",p.pitch*.84,.21+p.mass*.14)
			-- The ribbon takes weight just as the lid reaches its stop.
			slot(p.reel-.042,"feed",1.35-p.mass*.32,.16+.115*p.heat)
			local n=math.min(ticks-1,math.floor(f.reel*ticks+.00001))
			if n>tickIndex then
				tickIndex=n -- never replay skipped ticks after a hitch or rAF pause
				if elapsed-lastTick>=minTickInterval*speed and elapsed<p.lock-tickGate and cb.sound then
					lastTick=elapsed
					cb.sound("tick",(1.49-.37*f.reel)*(1+.015*(n%2)),.143+.061*f.reel)
				end
			end
			-- Resolve at exactly the fixed index. The extra upper partial is
			-- reserved for the three brass tiers, never a longer celebration.
			local root=if p.mode=="heavy-bolt" then .90 elseif p.mode=="sliding-sleeve" then 1.15 elseif p.mode=="bilateral-dogs" then 1.0 else 1+.08*p.heat
			slot(p.lock,"seat",root,.37+.06*p.heat)
			if p.heat>=.62 then
				slot(p.lock+.078,"chord",root*(p.mode=="sliding-sleeve" and 1.20 or 1.25),.19)
				if p.mode=="bilateral-dogs" then slot(p.lock+.24,"crown",root*2,.15) end
			end
			slot(p.lock+.151,"accent",root*(p.heat>=.52 and 1.50 or 1.335),.24+.09*p.heat)
		end
		if f.phase=="done" then finish("natural",true) end
	end
	stepFrame(0)
	if life then conn=(config.clockSignal or RunService.RenderStepped):Connect(step) end
	return controller
end

-- A local cut-up of three bundled, non-spatial samples. The first 20–55ms
-- of the two percussion files are mostly silence. Trim those at the source;
-- no external assets, SoundService mix changes, loops or upload dependencies.
local click="rbxasset://sounds/volume_slider.ogg"
local body="rbxasset://sounds/action_jump_land.mp3"
local pin="rbxasset://sounds/action_jump.mp3"
function Motion.MakeAudio(parent, mutedGetter)
	local api={}
	local destroyed=false
	local generation=0
	local pools={}
	local samples={}
	local function bank(key,asset,n,seek)
		local pack={next=1,voices={},seek=seek}
		for i=1,n do
			local v=Instance.new("Sound")
			v.Name="Cases_"..key..i;v.SoundId=asset;v.Volume=0;v.Parent=parent
			table.insert(pack.voices,v)
		end
		pools[key]=pack
		table.insert(samples,pack.voices[1])
	end
	bank("Steel",pin,3,.057)
	bank("Oak",body,2,.018)
	bank("Bell",click,4,0)
	if ContentProvider then
		task.spawn(function() pcall(function() ContentProvider:PreloadAsync(samples) end) end)
	end
	local function hit(key,rate,gain)
		local pool=pools[key]
		local voice=pool.voices[pool.next]
		pool.next=pool.next%#pool.voices+1
		voice:Stop()
		voice.PlaybackSpeed=math.clamp(rate,.60,2.18)
		voice.Volume=math.clamp(gain,0,.92)
		voice.TimePosition=pool.seek
		voice:Play()
	end
	function api:Stop()
		generation+=1
		for _,pool in pairs(pools) do
			for _,voice in ipairs(pool.voices) do voice:Stop() end
		end
	end
	function api:Play(cue,pitch,gain)
		if destroyed then return end
		if mutedGetter and mutedGetter() then self:Stop();return end
		if cue=="catchA" then
			hit("Steel",pitch*1.40,gain*2.22)
			hit("Bell",pitch*1.04,gain*.36)
		elseif cue=="catchB" then
			hit("Oak",pitch*1.63,gain*1.79)
			hit("Steel",pitch*1.39,gain*2.04)
		elseif cue=="hinge" then
			hit("Oak",pitch,gain*2.3)
		elseif cue=="feed" then
			hit("Steel",pitch*1.25,gain*2.6)
			hit("Bell",pitch*.75,gain*.32)
		elseif cue=="tick" then
			-- Keep the pulse dry. High register and no pitched stock menu
			-- beeps on each ticket; the brass interval belongs to the winner.
			hit("Steel",pitch*1.36,gain*2.83)
		elseif cue=="seat" then
			hit("Oak",1.34,gain*1.83)
			hit("Bell",pitch,gain*.59)
		elseif cue=="chord" or cue=="accent" or cue=="crown" then
			hit("Bell",pitch,gain*.63)
		elseif cue=="instant" then
			hit("Steel",1.88,gain*.84)
			hit("Bell",pitch,gain*.76)
		elseif cue=="kept" then
			hit("Steel",pitch*1.4,gain*2.08)
			hit("Bell",pitch*.90,gain*.38)
		elseif cue=="sold" then
			-- A two-part cash drawer and high coin reply. No queued sound can
			-- escape a close, a new preview, or a mute/unmute in between.
			hit("Oak",1.8,gain*1.58)
			hit("Bell",pitch*1.335,gain*.52)
			local id=generation
			task.delay(.079,function()
				if destroyed or generation~=id or (mutedGetter and mutedGetter()) then return end
				hit("Bell",pitch*2,gain*.50)
			end)
		end
	end
	function api:Loaded()
		if destroyed then return false end
		for _,voice in ipairs(samples) do if not voice.IsLoaded then return false end end
		return true
	end
	function api:Destroy()
		if destroyed then return end
		self:Stop()
		destroyed=true
		for _,pool in pairs(pools) do
			for _,voice in ipairs(pool.voices) do voice:Destroy() end
		end
		table.clear(pools);table.clear(samples)
	end
	return api
end

return Motion

end)()

local Stack=(function()
-- U3: pure, local preview math. One weighted choice per receipt, no per-copy loop.
local Stack = {}
local MAX_SAFE = 9007199254740991
local function whole(n)
    return type(n) == "number" and n >= 0 and n <= MAX_SAFE and n % 1 == 0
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

local Model=(function()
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
        description="Shorten the opening animation.", price=1000, step=1000, base=80, gain=-1, limit=3},
    {id="slots", title="Trading Slots", currency="Case-Bux",
        description="Offer more items per trade.", price=2500, step=1250, base=25, gain=5, limit=1},
    {id="multi", title="Multi-Open", currency="Tix", permanent=true,
        description="Higher level raises your opening limit.", price=10, step=5, base=1, gain=1},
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
        reason=(id=="luck" or id=="slots") and "unavailable" or capped and "max" or (shortfall > 0 and "insufficient" or nil),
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

function Model:resetStandard()
    for _,item in ipairs(catalog) do
        if not item.permanent then self.levels[item.id]=0 end
    end
end

return table.freeze(Model)

end)()

local data=InventoryModel.new()
local reportCount=0
local attrs={}
local sf={}
function sf:SetAttribute(k,v) attrs[k]=v end
function sf:GetAttribute(k)return attrs[k] end
local surface={active=true}
local inventorySurface={rebirthData=function() return data end,rebirthChanged=function() reportCount+=1 end}
local shopSurface={}
rebirth.active=false
local settings={}
local balance,tickets=0,0
local upgrade={}
upgrade.model=Model.new({get=function(c)return c=="Case-Bux" and balance or tickets end,
 set=function(c,n)if c=="Case-Bux" then balance=n else tickets=n end end,fmt=tostring,skip=function() return false end})
local function box(w,h)return {X={Offset=w},Y={Offset=h}} end
local UDim2={fromOffset=box}
local vv={Value=0}
local wal={Size=box(160,28)}
local credit={Size=box(72,21)}
local cashPaper={Size=box(118,28)}
local creditEpoch=0
local function tween(o,props)for k,v in pairs(props) do o[k]=v end end
local function compact(v)return tostring(v)end
local function play() end
local reducedOn=false
local function reduced() return reducedOn end
local task={delay=function() end,defer=function(f)f()end}
local function check(a,b,why)assert(a==b,why or tostring(a).." ~= "..tostring(b))end
local pool=Catalogue.casePool()
local odds={}
for i=1,7 do odds[i]={1,0,0,0,0,0,0} end
local costs={25,75,150,350,750,1500,3500}
local highestUnit=0
for _,p in ipairs(pool) do highestUnit=math.max(highestUnit,p[3]) end
local stackRng={calls=0,NextInteger=function(self,a,b)assert(b>=a);self.calls+=1;return a end}
local state,index="Quantity",1
local receipt,itemIndex,quantity=0,3,1
local currentStack=nil
local function stackCount() return upgrade.model:quote("multi").value end
local instant=false
local active=function(n)return surface.active and state==n end
local ticket={[19]=3}
local winner=19
local stampReceipt,resultVersion=0,1
local saleErrorReceipt,autoPreviewText
local quantityDraft={tier=1,from=0}
local cadence,latest,applyFrame
local animation,award,start
local audio={Stop=function()end}
local function soundMotion() end
local function instantCue() end
local function halt() if animation then animation:Cancel() end;animation=nil;latest=nil end
local function event() end
local function rebuild() end
local function showReward() end
local function awaitingModel() return false end
local function prepareWithoutView() error("unexpected") end
local function refreshQuantity() end
local function openQuantity() end
local oddsOpen=false
local confirmation=true
local function saleConfirmEnabled()return confirmation end
local function setSaleConfirmEnabled(v)confirmation=v end
local inv={active=true}
local offer,pop,skipFuture
local doneSale
local function dropPopup()pop=nil end
local function resetSelection() end
local function paint() end
local lastStatus
local function report(v)lastStatus=v end
local function notice() end
local function sound() end
local function tag() end

local function minted()
	-- Larger Studio display fixtures are read-only: +10 is not exact above the safe integer limit.
	if balance>=MAX then return end
	local add=math.min(upgrade.model and upgrade.model:quote("click").value or 10,MAX-balance)
	if add==0 then return end
	balance+=add;sf:SetAttribute("Balance",balance)
	if balance>=1e12 then tween(vv,{Value=balance},0) else tween(vv,{Value=balance},.24) end
	creditEpoch+=1;local epoch=creditEpoch
	credit.Text="+"..compact(add)
	credit.TextTransparency=0;credit.TextStrokeTransparency=.15;credit.Visible=true
	-- Top-center feedback travels away from CoreUI. Never send it into a modal.
	if surface.active or inventorySurface.active or shopSurface.active or upgrade.active or rebirth.active or settings.active then credit.Visible=false end
	local top=sf:GetAttribute("ResolvedWallet")=="Top center"
	local x=math.floor((cashPaper.Size.X.Offset-credit.Size.X.Offset)/2)
	local y=top and wal.Size.Y.Offset or -21
	-- Preserve the +10 feedback without letting it cross the timer on short phones.
	local badge=shopSurface.luckStrip
	if badge and badge.Visible then
		local bx,by=badge.Position.X.Offset-wal.Position.X.Offset,badge.Position.Y.Offset-wal.Position.Y.Offset
		local bottom=by+badge.Size.Y.Offset
		if x+72>bx-2 and x<bx+badge.Size.X.Offset+2 and y+(top and 34 or 21)>by-2 and y-(top and 0 or 13)<bottom+2 then
			if top and wal.Position.Y.Offset+bottom+38<deck.Position.Y.Offset then
				y=bottom+3
			else
				local cw=math.min(72,badge.Position.X.Offset-6)
				credit.Size=UDim2.fromOffset(cw,21)
				x=bx-cw-4
			end
		end
	end
	credit.Position=UDim2.fromOffset(x,y)
	if not reduced() then tween(credit,{Position=UDim2.fromOffset(x,y+(top and 13 or -13)),TextTransparency=1,TextStrokeTransparency=1},.43) end
	task.delay(reduced() and .18 or .44,function() if epoch==creditEpoch then credit.Visible=false end end)
	play(s1)
end

local function openingQuote(count)
    local q=Qty.quote(costs[index],stackCount(),balance,highestUnit,count)
    local inventory=inventorySurface.rebirthData and inventorySurface.rebirthData()
    local capacity=inventory and inventory:capacityFor(highestUnit) or 0
    q.cap=math.min(q.cap,capacity)
    if q.accepted and q.count>capacity then q.accepted=false;q.reason="inventory";q.remaining=nil end
    return q,inventory
end
local function setCaseBux(value)
    balance=value
    sf:SetAttribute("Balance",value)
    tween(vv,{Value=value},(instant or value>=1e12) and 0 or .16)
end
local function quote() return currentStack and currentStack.total or 0 end

local function nextSample(requested,from)
	-- Re-quote at the action, never trust stale TextBox or prior-wallet state.
	if from and from~=0 and from~=receipt then return false end
	local q,inventory=openingQuote(requested)
	local remaining=Qty.debit(q)
	if remaining==nil or receipt>=MAX or not inventory then return false end
	local sample=Stack.roll(receipt+1,q.count,pool,odds[index],stackRng)
	-- Commit the stock before showing any reveal frame. Closing cannot take back a paid reward.
	if not inventory:grantOriginal(sample.id,pool[sample.id],sample.count) then return false end
	currentStack=sample;receipt=sample.receipt;itemIndex=sample.id;quantity=sample.count
	ticket[winner]=itemIndex
	setCaseBux(remaining)
	if inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
	sf:SetAttribute("MockReopenFrom",from or 0)
	sf:SetAttribute("MockOpeningCost",q.cost)
	sf:SetAttribute("MockOutcome",pool[itemIndex][1])
	sf:SetAttribute("MockCatalogueId",pool[itemIndex].id)
	sf:SetAttribute("MockUnitValue",currentStack.unit)
	sf:SetAttribute("MockQuantity",quantity)
	autoPreviewText=nil
	sf:SetAttribute("MockValue",quote())
	sf:SetAttribute("MockPayout",0);sf:SetAttribute("MockDisposition","")
	sf:SetAttribute("CaseCompletion",instant and "instant" or "")
	return true
end

award=function(disposition,k,source,quoted,noAsk)
	-- One resolved action per displayed receipt. Stock was granted at opening, not here.
	-- This is local Case-Bux only; no Roblox ownership, transfer or server operation.
	local sale=disposition=="Quicksold"
	local confirmed=sale and state=="Confirm"
	if sale and not confirmed and saleConfirmEnabled() then return end
	if not active(confirmed and "Confirm" or "Reward") or source~=resultVersion then return end
	if receipt~=k or stampReceipt==k or itemIndex~=ticket[winner] or quote()~=quoted then return end
	if not currentStack or currentStack.receipt~=k or currentStack.id~=itemIndex or currentStack.count~=quantity then return end
	if sale then
		local credit=Qty.credit(balance,quoted)
		local inventory=inventorySurface.rebirthData()
		local saleQuote=inventory:quote({itemIndex},quantity)
		-- Only the confirmed, unprotected stock from this receipt can be cashed out.
		if not credit or saleQuote.quantity~=quantity or saleQuote.total~=quoted or not inventory:sell(saleQuote) then
			saleErrorReceipt=k;state="Reward";event();showReward()
			return
		end
		saleErrorReceipt=nil
		stampReceipt=k
		setCaseBux(credit)
		inventorySurface.rebirthChanged()
	end
	stampReceipt=k
	if confirmed and noAsk then setSaleConfirmEnabled(false) end
	local nextState=sale and "Sold" or "Kept"
	state=nextState
	halt()
	sf:SetAttribute("MockDisposition",disposition.." #"..k)
	sf:SetAttribute("MockPayout",sale and quoted or 0)
	soundMotion(sale and "sold" or "kept",disposition=="Equipped" and 1.27 or 1,sale and .43 or .32)
	event();showReward(not instant)
	if sale then return end -- Remain SOLD until explicit repeat or dismissal.
	task.delay(disposition=="Equipped" and 1.10 or .70,function()
		if not active(nextState) or receipt~=k or stampReceipt~=k then return end
		state="Select";oddsOpen=false;rebuild()
	end)
end
start=function(count,from)
	local picked=active("Quantity") and quantityDraft
	local repeating=(active("Sold") or active("Reward")) and from==receipt
	if not picked and not repeating then return end
	if picked and (picked.tier~=index or picked.from~=(from or 0)) then return end
	if not instant and awaitingModel(index) then prepareWithoutView(index);return end
	if not openingQuote(count).accepted then
		if picked and refreshQuantity then refreshQuantity()
		elseif repeating then openQuantity(state,count,from) end
		return
	end
	halt()
	if not nextSample(count,from) then return end
	quantityDraft=nil;refreshQuantity=nil;oddsOpen=false
	if instant then
		state="Reward";rebuild();instantCue()
		return
	end
	state="Opening";rebuild()
	local id=receipt
	local reduceQueued=false
	animation=OpeningMotion.Begin({tier=index,reduced=reduced(),ticks=winner-6,speed=upgrade.model and OpeningMotion.Duration(index,false)/upgrade.model:quote("speed").value or 1,callbacks={
		frame=function(f)
			if not active("Opening") or receipt~=id then return end
			latest=f
			if sf:GetAttribute("CasePhase")~=f.phase then sf:SetAttribute("CasePhase",f.phase) end
			if applyFrame then applyFrame(f) end
			if not f.reduced and reduced() and not reduceQueued then reduceQueued=true;task.defer(function()
				if active("Opening") and receipt==id and animation then animation:Reduce() end
			end) end
		end,
		sound=soundMotion,
		hush=function() audio:Stop() end,
		complete=function(why)
			if not active("Opening") or receipt~=id then return end
			animation=nil;state="Reward";sf:SetAttribute("CaseCompletion",why)
			applyFrame=nil;event();showReward()
		end
	}})
end
	doneSale=function(q)
		if not inv.active or not q or q~=offer then return end
		offer=nil
		local wasConfirmed=pop=="Confirm"
		local trusted=wasConfirmed and skipFuture
		local credit=Qty.credit(balance,q.total)
		local ok,amount=false,nil
		if credit then
			ok,amount=data:sell(q)
			if ok then setCaseBux(credit) end
		end
		if wasConfirmed then dropPopup() end
		if ok and trusted then setSaleConfirmEnabled(false) end
		resetSelection();paint(false,ok and q.ids or nil)
		if not ok then
			report("Declined");notice("Not sold. Check the selection.",false);sound("hinge")
			return
		end
		local credit="SOLD   +"..compact(amount).." CASE-BUX"
		if q.locked>0 then credit=credit.."   ·   "..compact(q.locked).." locked" end
		tag("LastPayout",amount);tag("LastSoldQuantity",q.quantity)
		tag("LastSkippedLocks",q.locked);report("Sold")
		notice(credit,true);sound("sold")
	end
check(data:totals(),0);check(balance,0);check(tickets,0)
assert(not data:grantOriginal(1,{id="roblox:10476359",[2]=1,[3]=35},1))
assert(not data:grantOriginal(1,pool[1],0))
assert(not data:grantOriginal(1,pool[1],math.huge))
assert(not data:grantOriginal(1,pool[1],0/0))
start(1,nil);check(balance,0);check(data:totals(),0);check(stackRng.calls,0)
minted();minted();check(balance,20);start(1,nil);check(data:totals(),0);check(stackRng.calls,0)
minted();check(balance,30)
start(1,nil);check(balance,5);check(state,"Opening");check(receipt,1);check(stackRng.calls,1);check(data:get(1).quantity,1)
assert(data:get(1).catalogueId:match("^original:") and not data:get(1).robloxAssetId)
start(1,nil);check(stackRng.calls,1);check(data:get(1).quantity,1)
assert(frameCallback and animation)
frameCallback(7.99);check(state,"Opening")
frameCallback(.01001);check(state,"Reward");assert(not frameCallback)
award("Kept",1,1,quote());check(state,"Kept");check(data:get(1).quantity,1);check(balance,5)
award("Kept",1,1,quote());check(data:get(1).quantity,1)
minted();minted();check(balance,25)
state="Quantity";quantityDraft={tier=1,from=0}
start(1,nil);check(receipt,2);check(balance,0);check(data:get(1).quantity,2)
halt();state="Closed";surface.active=false
check(data:get(1).quantity,2);check(balance,0)
surface.active=true
state="Reward";resultVersion=2
award("Quicksold",2,2,quote());check(data:get(1).quantity,2);check(balance,0)
state="Confirm"
local unit=pool[1][3]
assert(data:lock({1},true)==1)
award("Quicksold",2,2,quote());check(data:get(1).quantity,2);check(balance,0);check(state,"Reward")
assert(data:lock({1},false)==1)
state="Confirm";award("Quicksold",2,2,quote());check(data:get(1).quantity,1);check(balance,unit);check(state,"Sold")
award("Quicksold",2,2,quote());check(data:get(1).quantity,1);check(balance,unit)
offer=data:quote({1},1);local q=offer
doneSale(q);check(lastStatus,"Sold");check(balance,2*unit);check(data:totals(),0)
doneSale(q);check(balance,2*unit)
-- Stale and wallet-overflow paths leave stock unchanged.
assert(data:grantOriginal(1,pool[1],2));offer=data:quote({1},1);local stale=offer
assert(data:lock({1},true)==1);doneSale(stale);check(lastStatus,"Declined");check(data:get(1).quantity,2)
assert(data:lock({1},false)==1);balance=MAX
offer=data:quote({1},1);doneSale(offer);check(lastStatus,"Declined");check(balance,MAX);check(data:get(1).quantity,2)
check(data:capacityFor(unit),math.floor((MAX-2*unit)/unit))
assert(not data:grantOriginal(1,pool[1],data:capacityFor(unit)+1))
for tier=1,7 do
 check(OpeningMotion.Duration(tier,false),8);check(OpeningMotion.Duration(tier,true),.2)
 local profile=OpeningMotion.Profile(tier)
 assert(profile.a<profile.reel and profile.reel<profile.lock and profile.lock<8)
 local settled
 OpeningMotion.Begin({tier=tier,reduced=false,callbacks={frame=function()end,complete=function()settled=true end}})
 frameCallback(7.999);assert(not settled);frameCallback(.00101);assert(settled and not frameCallback)
end
check(upgrade.model:quote("speed").value,8)
assert(upgrade.model:buy("speed"));check(upgrade.model:quote("speed").value,7.9)
assert(not upgrade.model:buy("luck") and not upgrade.model:buy("slots"))
local reducedOK
OpeningMotion.Begin({tier=1,reduced=true,callbacks={frame=function()end,complete=function()reducedOK=true end}})
frameCallback(.199);assert(not reducedOK);frameCallback(.00101);assert(reducedOK)
local zero=InventoryModel.new()
check(zero:totals(),0)
print("PASS extracted production click, start, award, inventory sale and opening clock. Empty/zero start, click funding, reject insufficient before draw, one original grant, close retains it, lock/duplicate/overflow protected, inventory credited exactly, all seven 8-second profiles, reduced motion 0.2, speed upgrade 7.9, unavailable upgrades fail closed.")
