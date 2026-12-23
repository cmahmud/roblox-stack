-- Inventory I2. No instances, external data, animation or gameplay backend required.
local n = 336
local rarityCounts={42,43,42,42,43,42,42,40}
local function checkKinds(m)
    local names, pigments, ranks={},{},{}
    for id=1,n do
        local row=m:get(id)
        assert(row and row.id==id and not names[row.name] and not ranks[row.recent])
        names[row.name],ranks[row.recent]=true,true
        assert(#row.name<=18 and #m:visible(row.name)==1)
        for token in row.name:gmatch("%S+") do assert(#token<=10) end
        assert(row.art>=1 and row.art<=7 and row.rarity>=1 and row.rarity<=8)
        assert(row.quantity>=1 and row.value>=1 and row.quantity%1==0 and row.value%1==0)
        if row.hue then
            local key=string.format("%d/%f/%f/%f",row.art,row.hue,row.sat,row.bright)
            assert(not pigments[key]);pigments[key]=true
            for _,v in {row.hue,row.sat,row.bright} do assert(v>0 and v<=1) end
        else assert(id<=21) end
    end
    for i,qty in ipairs(rarityCounts) do
        local rare=m:visible("",nil,i)
        assert(#rare==qty)
        for _,row in ipairs(rare) do assert(row.rarity==i) end
    end
    local recent=m:visible()
    for k,id in {21,20,19,18,17,16,15,22,14,13} do assert(recent[k].id==id) end
    assert(recent[n].id==336 and recent[8].name=="Eclipse Crown" and recent[8].rarity==8)
    assert(#m:visible("  LaNTeRn  ")==48 and #m:visible("laNTern   aur")==1 and #m:visible("    ")==n)
    assert(#m:visible("Lantern  Lantern")==48)
    for _,q in {"%","[",".","*","^","$","+","]","?","A[",".. ",string.rep("x",10000)} do
        assert(#m:visible(q)==0)
    end
    assert(#m:visible("",nil,"Locked")==21 and #m:visible("",nil,"Unlocked")==315)
    assert(#m:visible("",nil,"Equipped")==1)
    for _,key in {"Name","Value","Lowest","RAP","Quantity","Recent"} do
        local rows=m:visible("",key)
        for i=2,#rows do
            local a,b=rows[i-1],rows[i]
            if key=="Name" then assert(a.name < b.name)
            elseif key=="Value" then assert(a.value>=b.value)
            elseif key=="Lowest" then assert(a.value<=b.value)
            elseif key=="Quantity" then assert(a.quantity>=b.quantity)
            elseif key=="RAP" then assert(a.quantity*a.value>=b.quantity*b.value)
            else assert(a.recent>b.recent) end
        end
    end
end

for _,stress in {false,true} do
    local m=InventoryModel.new(stress)
    local initial,count,kinds=m:totals()
    assert(kinds==n and initial==(stress and 1935684823151511 or 58403260) and count==(stress and 987666440557 or 8506))
    assert(initial<=9007199254740991 and count<=9007199254740991)
    print(if stress then "Stress fixture" else "Default fixture", "RAP, copies, distinct", initial,count,kinds)
    checkKinds(m)
    local dup=m:visible("","Recent","Duplicates")
    for _,row in ipairs(dup) do assert(row.quantity>1) end
    assert(#dup==(stress and 266 or 268))
    assert(m:select(7) and m:pick(1) and m.selected==7)
    m:pickAll(m:visible("Lantern"))
    assert(#m:picks()==49 and m.picked[1] and m.picked[7] and m.picked[14] and m.picked[21])
    assert(not m:pick(7) and m.selected==7)
    m:clear();assert(#m:picks()==0 and m.selected==7)
    assert(m:equip(6));assert(#m:visible("",nil,"Equipped")==2)
    assert(m:unequipAll()==2 and m:unequipAll()==0)
    assert(m:equip(1) and not m:equip(1))
    assert(not m:select(n+1) and not m:pick(n+1) and not m:equip(n+1))

    local a=m:quote({1},1)
    assert(a.quantity==1 and a.total==35)
    assert(not pcall(function()a.ids[1]=2 end) and not pcall(function()a.total=2 end))
    assert(not m:sell(table.clone(a)) and not InventoryModel.new():sell(a))
    local ok,amount=m:sell(a)
    assert(ok and amount==35 and m:get(1).quantity==17 and m:totals()==initial-35)
    assert(not m:sell(a))
    for _,bad in {-1,0,0.5,18,math.huge,-math.huge,0/0,"2",true,{}} do
        assert(not m:sell(m:quote({1},bad)))
    end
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
    if stress then
        assert(m:visible("","Value")[1].id==109 and m:visible("","Quantity")[1].id==36)
        local max=987654321098
        assert(m:get(36).quantity==max and m:get(109).value==1800000000000000)
        assert(not m:sell(m:quote({36},max+1)))
        local q=m:quote({36},max-1)
        assert(q.total==(max-1)*35 and q.quantity==max-1)
        assert(m:sell(q) and m:get(36).quantity==1 and not m:sell(q))
        assert(m:sell(m:quote({36},1)) and not m:get(36))
    end
    m:pickAll(m:visible())
    local all=m:quote(m:picks())
    assert(all.locked==21 and m:sell(all))
    local total,left,stacks=m:totals()
    assert(stacks==21 and left==481 and #m:picks()==21 and total==2484330)
    assert(not m:sell(m:quote(m:picks())))
    m:lock(m:picks(),false);assert(m:sell(m:quote(m:picks())))
    assert(m:totals()==0 and #m:visible()==0 and #m:picks()==0)
    assert(InventoryModel.new(stress):totals()==initial)
end
print("PASS: 336 names, eight rarity filters, six sorts, literal term search, selection, equip, tamper, stale/foreign/replay, duplicate/locked, giant partial and aggregate, reset")
local seed=53141
local function draw(n)
    seed=(seed*16807)%2147483647
    return 1+seed%n
end
local sales, skips=0,0
for session=1,50 do
    local z=InventoryModel.new(session%2==0)
    for step=1,100 do
        local ids={draw(n),draw(n),draw(n)}
        if draw(2)==1 then z:lock({ids[1]},draw(2)==1) end
        local before,units=z:totals()
        local locked={}
        for id,r in pairs(z.rows) do if r.locked then locked[id]=r.quantity end end
        local q=if draw(2)==1 then z:quote(ids) else z:quote({ids[1]},draw(55))
        if draw(5)==1 then z:lock({ids[2]},true) end
        local success,amount=z:sell(q)
        if success then sales+=1 else skips+=1 end
        local after,count=z:totals()
        assert(before-after==(success and amount or 0) and units-count==(success and q.quantity or 0))
        for id,n in pairs(locked) do assert(z:get(id).quantity==n and z:get(id).locked) end
        assert(not z:sell(q))
    end
end
print("PASS: seeded mixed numerical stress and ordinary fixtures, 5000 sale attempts, applied, ignored",sales,skips)
