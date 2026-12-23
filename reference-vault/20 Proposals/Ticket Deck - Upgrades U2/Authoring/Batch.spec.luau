-- Synthetic test fixture. Values mirror current preview for coverage only.
local pool, prices = {}, {35, 55, 80, 150, 375, 750, 1250}
for id, price in ipairs(prices) do
    pool[id] = {"Sample "..id, id, price}
end
local weights = {{53,23,11,6,4,2,1},{40,29,14,7,5,3,2},{28,29,21,10,6,4,2},
    {20,20,24,17,9,6,4},{14,16,20,23,12,9,6},{11,13,17,21,16,13,9},{9,11,14,17,19,17,13}}
local checks, rolls, draws = 0,0,0
local function expect(ok)
    checks+=1
    assert(ok, "Batch model assertion "..checks)
end
local function roll(k,n,w,rng)
    rolls+=1;draws+=n
    return Batch.roll(k,n,pool,w,rng)
end
local function verify(h)
    local count,sold,paid,total = 0,0,0,0
    local seen = {}
    expect(#h.groups <= #pool and #h.groups <= h.count)
    expect(table.isfrozen(Batch.snapshot(h)) and table.isfrozen(h.groups))
    for _, g in ipairs(h.groups) do
        expect(not seen[g.id] and table.isfrozen(g))
        seen[g.id] = true
        expect(g.count>0 and g.sold>=0 and g.sold<=g.count)
        expect(g.unit==prices[g.id] and g.paid==g.unit*g.sold)
        expect(not g.equipped or g.sold<g.count)
        count+=g.count;sold+=g.sold;paid+=g.paid;total+=g.count*g.unit
    end
    expect(count==h.count and total==h.total and paid==h.payout and sold==h.sold)
    expect(h.sold<=h.count and h.payout<=h.total)
end
-- Prove one draw per case, with replacement, all 100 boundary values per tier.
for tier,w in ipairs(weights) do
    local rng = {calls=0}
    function rng:NextInteger(lo,hi)
        assert(lo==1 and hi==100)
        self.calls+=1
        return self.calls
    end
    local h=roll(tier,100,w,rng)
    expect(rng.calls==100 and #h.groups==#pool)
    for id,g in ipairs(h.groups) do expect(id==g.id and g.count==w[id]) end
    verify(h)
end
-- Consecutive, nonadjacent and all-identical duplicates; first-draw hero.
local fake={calls=0}
local sequence={100,1,53,54,100,54,100}
function fake:NextInteger(_a,_b)
    self.calls+=1;return sequence[self.calls]
end
local h=roll(470,7,weights[1],fake)
expect(fake.calls==7 and #h.groups==3)
expect(h.groups[1].id==7 and h.groups[1].count==3)
expect(h.groups[2].id==1 and h.groups[2].count==2)
expect(h.groups[3].id==2 and h.groups[3].count==2)
expect(h.total==3930 and h.payout==0 and h.sold==0 and not h.kept)
local initial=Batch.snapshot(h)
expect(not pcall(function() h.sold = 99 end))
expect(not pcall(function() h.groups[1].count = 99 end))
expect(not pcall(function() initial.groups[1] = h.groups[2] end))
expect(not pcall(function() initial.receipt = 99 end))
expect(Batch.sell(h,469,0,1)==0)
expect(Batch.sell(h,470,0,8)==0)
expect(not Batch.equip(h,470,0,0))
expect(Batch.snapshot(h)==initial)
expect(Batch.equip(h,470,0,1) and h.groups[1].equipped)
expect(not Batch.equip(h,470,0,1))
expect(Batch.sell(h,470,0)==0)
expect(h.version==1 and not initial.groups[1].equipped)
local payout,sold=Batch.sell(h,470,1,1)
expect(payout==1250 and sold==1 and h.groups[1].equipped)
expect(h.groups[1].paid==1250 and h.groups[1].sold==1 and h.sold==1)
expect(Batch.sell(h,470,1,1)==0 and h.version==2)
expect(Batch.sell(h,470,2,1)==1250)
expect(Batch.sell(h,470,3,1)==1250 and not h.groups[1].equipped)
expect(Batch.sell(h,470,4,1)==0 and not Batch.equip(h,470,4,1))
payout,sold=Batch.sell(h,470,4)
expect(payout==180 and sold==4 and h.payout==3930 and h.version==5)
expect(Batch.sell(h,470,5)==0 and not Batch.keep(h,470,5))
verify(h)
expect(initial.sold==0 and initial.payout==0)
-- Retain all remaining; retired receipt and forged handle cannot be mutated.
local nextH=roll(471,42,{0,0,0,0,0,0,3},Random.new(112))
expect(#nextH.groups==1 and nextH.groups[1].count==42)
expect(Batch.sell(nextH,470,0)==0 and not Batch.keep(nextH,470,0))
expect(Batch.sell(nextH,471,0,1)==1250)
expect(Batch.keep(nextH,471,1) and nextH.kept)
expect(Batch.sell(nextH,471,2)==0 and not Batch.equip(nextH,471,2,1))
expect(Batch.sell(Batch.snapshot(nextH),471,2)==0)
verify(nextH)
-- Fixed random streams, checked against a literal expanded ticket multiset.
for tier,w in ipairs(weights) do
    local tickets={}
    for id,num in ipairs(w) do for _=1,num do table.insert(tickets,id) end end
    local rng,reference=Random.new(117+tier),Random.new(117+tier)
    for i,n in ipairs({1,2,3,4,7,10,30,50,100,1000,100000}) do
        local k=tier*100+i
        local b=roll(k,n,w,rng)
        local counts,order={},{}
        for _=1,n do
            local id=tickets[reference:NextInteger(1,#tickets)]
            if not counts[id] then table.insert(order,id);counts[id]=0 end
            counts[id]+=1
        end
        expect(#b.groups==#order and b.receipt==k)
        for j,id in ipairs(order) do
            expect(b.groups[j].id==id and b.groups[j].count==counts[id])
        end
        verify(b)
        local a,c=Batch.sell(b,k,0,1)
        expect(a==prices[order[1]] and c==1)
        local d,e=Batch.sell(b,k,1)
        expect(d==b.total-a and e==n-1)
        verify(b)
    end
end
-- Rapid rebinding of the same mounted UI slot across unrelated receipts.
local rng=Random.new(221)
for k=1,1000 do
    local b=roll(k,k%33+2,weights[k%7+1],rng)
    expect(Batch.sell(b,k-1,0)==0)
    local quote=b.total
    local payout,sold=Batch.sell(b,k,0)
    expect(payout==quote and sold==b.count and b.version==1)
    expect(Batch.sell(b,k,1)==0)
    verify(b)
end
expect(not pcall(Batch.roll,0,0,pool,weights[1],rng))
expect(not pcall(Batch.roll,0,.5,pool,weights[1],rng))
expect(not pcall(Batch.roll,0,2,pool,{0,0,0,0,0,0,0},rng))
expect(not pcall(Batch.roll,0,2,pool,{1,-1,0,0,0,0,0},rng))
print("U2_BATCH_OK",checks,rolls,draws)
