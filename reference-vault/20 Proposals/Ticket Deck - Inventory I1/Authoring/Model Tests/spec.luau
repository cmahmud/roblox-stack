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
