local wallet={["Case-Bux"]=MAX,Tix=36}
local writes=0
local skip=false
local model=Model.new({
    get=function(c) return wallet[c] end,
    set=function(c,v)
        eq(c,"Tix","Tix-only")
        writes+=1
        wallet[c]=v
    end,
    skip=function() return skip end
})
for _,item in ipairs(Model.items) do
    if item.id=="multi" then
        eq(item.currency,"Tix","Tix-only")
        eq(item.permanent,true,"permanence")
        eq(item.limit,nil,"no predetermined cap")
    end
end
for n=1,10000 do
    local q=model:quote("multi")
    eq(q.level,n,"visible level");eq(q.value,n,"copies")
    eq(q.currency,"Tix","Tix-only")
    eq(q.permanent,true)
    expect(string.find(string.lower(q.note),"rebirth"),"permanence label")
    if n<=3 then eq(q.cost,({10,15,20})[n],"preview-only Tix fixture") end
    if n==3 then
        eq(wallet.Tix,11)
        eq(q.reason,"insufficient")
        expect(not model:buy("multi"),"disallow overspend")
        eq(model:quote("multi").level,3)
        eq(wallet.Tix,11)
    end
    if n>=3 then wallet.Tix=q.cost end
    local before=wallet.Tix
    local ok,nextq=model:buy("multi")
    expect(ok,"Tix success")
    eq(nextq.level,n+1,"exactly +1")
    eq(nextq.value,n+1,"copies +1")
    eq(wallet.Tix,before-q.cost)
    eq(wallet["Case-Bux"],MAX)
    eq(writes,n)
    skip=not skip
end
for _,n in ipairs({100000,1000000,1000000000,1000000000000}) do
    model.levels.multi=n
    local q=model:quote("multi")
    eq(q.level,n);eq(q.value,n);wallet.Tix=q.cost
    local ok,a=model:buy("multi")
    expect(ok);eq(a.level,n+1);eq(a.value,n+1)
end
for _,v in ipairs({{0,"0"},{1,"1"},{999,"999"},{1000,"1,000"},{999999,"999,999"},{1000000,"1M"},{999999999,"999.99M"},{1000000000,"1B"},{1250000000,"1.25B"},{3500000000,"3.5B"},{1000000000000,"1T"},{1e15,"1QD"},{1e18,"1QN"},{1e21,"1SX"},{1e24,"1SP"},{MAX,"9QD"},{-1000,"-1,000"},{math.huge,"—"},{0/0,"—"}}) do eq(compact(v[1]),v[2],"format "..tostring(v[1])) end
local draws,receipts,quotes=0,0,0
local r={ticket=0}
function r:NextInteger(lo,hi)
    eq(lo,1);eq(hi,100)
    draws+=1
    return self.ticket
end
for tier=1,7 do
    local p=costs[tier]
    local maxSafe=math.floor(MAX/math.max(1250,p))
    for _,n in ipairs({1,2,3,100,1000,999999,1000000,1000000000,1000000000000,maxSafe}) do
        local price=p*n
        for _,balance in ipairs({0,price-1,price,price+1,MAX}) do
            local cost,afford=Stack.quote(p,n,balance,1250)
            quotes+=1
            eq(cost,price,"combined price");eq(afford,balance>=price,"affordability")
        end
        local seen=table.create(7,0)
        for ticketNo=1,100 do
            r.ticket=ticketNo
            local i,nextTicket=1,ticketNo
            while nextTicket>odds[tier][i] do nextTicket-=odds[tier][i];i+=1 end
            receipts+=1
            local before=draws
            local receipt=Stack.roll(receipts,n,pool,odds[tier],r)
            eq(draws-before,1,"one weighted draw")
            eq(receipt.receipt,receipts,"receipt")
            eq(receipt.id,i,"ticket at boundary")
            eq(receipt.count,n,"copies");eq(receipt.unit,pool[i][3],"unit RAP")
            eq(receipt.total,pool[i][3]*n,"stack RAP");expect(table.isfrozen(receipt),"frozen receipt")
            seen[i]+=1
        end
        for i=1,7 do eq(seen[i],odds[tier][i],"weights") end
    end
    for _,n in ipairs({-1,0,1.25,0/0,math.huge,maxSafe+1,MAX,1e32}) do
        local cost,affordable=Stack.quote(p,n,MAX,1250)
        quotes+=1
        eq(cost,nil,"bad level or overflow "..tostring(n).." tier "..tier);eq(affordable,false)
    end
    for _,b in ipairs({0/0,math.huge,-1,"500",false}) do
        local _,ok=Stack.quote(p,1,b,1250)
        quotes+=1
        eq(ok,false,"bad balance")
    end
end
local fakePool={{"a",1,1},{"b",2,7},{"c",3,33}}
for i=1,100 do
    r.ticket=i
    eq(Stack.roll(1,100,fakePool,{0,100,0},r).id,2,"zero weight never chosen")
end
eq(draws,receipts+100)
print("PASS: checks="..checks.." weighted="..receipts.." RNG="..draws.." prices="..quotes.." Tix upgrades="..writes.." + formatting & arithmetic boundary")

