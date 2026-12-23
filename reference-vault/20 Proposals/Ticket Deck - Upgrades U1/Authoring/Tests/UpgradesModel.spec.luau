-- Run with the same module mounted as Model. No game state, files or HTTP.
local n, purchases = 0, 0
local function check(condition, label)
    n += 1
    assert(condition, label or ("assertion " .. n))
end
local function fixture(cash, tickets)
    local w = {["Case-Bux"]=cash, Tix=tickets, skip=false, writes=0}
    local data = Model.new({
        get=function(k) return w[k] end,
        set=function(k, amount)
            w[k]=amount
            w.writes += 1
            if w.onWrite then w.onWrite() end
        end,
        skip=function() return w.skip end,
    })
    return data,w
end
local function success(m,w,id)
    local q = m:quote(id)
    local other = q.currency == "Tix" and "Case-Bux" or "Tix"
    local balance, writes = w[other], w.writes
    check(q.reason==nil and q.next~="" and q.cost>0, id)
    local ok, updated = m:buy(id)
    check(ok and updated.current==q.next and updated.level==q.level+1, id)
    check(w[other]==balance and w[q.currency]==q.balance-q.cost and w.writes==writes+1, id)
    check(updated.balance==w[q.currency], id)
    purchases += 1
    return updated
end
local function reject(m,w,id,reason)
    local b,t,writes,level=w["Case-Bux"],w.Tix,w.writes,m:quote(id).level
    local ok, quote=m:buy(id)
    check(not ok and quote.reason==reason and quote.level==level, id)
    check(b==w["Case-Bux"] and t==w.Tix and w.writes==writes, id)
end

local m,w = fixture(10000,36)
check(#m.items==5)
for i,id in ipairs({"click","luck","speed","slots","multi"}) do
    local item=m.items[i]
    local q=m:quote(id)
    check(item.id==id and q.level==0)
    check(item.permanent==(id=="multi") and q.permanent==item.permanent)
    check(item.currency==(id=="multi" and "Tix" or "Case-Bux"))
    local exact, exactW=fixture(q.cost, q.cost)
    success(exact,exactW,id)
    check(exactW[q.currency]==0)
    local short, shortW=fixture(q.cost-1, q.cost-1)
    check(short:quote(id).shortfall==1)
    reject(short,shortW,id,"insufficient")
    local empty, emptyW=fixture(0,0)
    reject(empty,emptyW,id,"insufficient")
    local stale, staleW=fixture(10000,36)
    check(stale:quote(id).reason==nil)
    staleW[q.currency]=0
    reject(stale,staleW,id,"insufficient")
end

check(m:quote("click").value==10)
check(m:quote("multi").value==1)
check(m:quote("speed").note=="Skip Animation bypasses speed.")
for _,i in ipairs(m.items) do success(m,w,i.id) end
check(m:quote("click").value==15 and m:quote("speed").value==2.7)
check(m:quote("slots").value==30 and m:quote("slots").cost==0 and m:quote("slots").next=="")
check(w["Case-Bux"]==4750 and w.Tix==26)
for _=1,10 do reject(m,w,"slots","max") end
w.skip=true
check(m:quote("speed").note=="No benefit with Skip Animation on.")
check(m:quote("multi").value==2)
check(success(m,w,"multi").value==3)
check(w.Tix==11 and w["Case-Bux"]==4750 and m:quote("multi").shortfall==9)
reject(m,w,"multi","insufficient")
w.skip=false
check(m:quote("multi").value==3 and m:quote("speed").value==2.7)
-- Detached boundary simulation, not a Rebirth feature. Copy only permanent
-- fields to fresh demo state. Keep existing Tix. No real data or grants.
local renewed, freshW=fixture(0,w.Tix)
for _,item in ipairs(m.items) do
    if item.permanent then renewed.levels[item.id]=m:quote(item.id).level end
end
check(renewed:quote("multi").value==3 and freshW.Tix==11)
for _,id in ipairs({"click","speed","luck","slots"}) do check(renewed:quote(id).level==0) end

local stress,sw=fixture(1e12,1e12)
for _,id in ipairs({"slots","speed","luck"}) do
    local q=stress:quote(id)
    while not q.reason do q=success(stress,sw,id) end
    check(q.reason=="max" and q.level>0 and q.value>0)
    reject(stress,sw,id,"max")
end
for i=1,4096 do
    sw.skip=i%2==1
    local multi=success(stress,sw,"multi")
    check(multi.value==i+1 and multi.reason==nil and multi.cost==10+5*i)
    check(success(stress,sw,"click").value==10+5*i)
end
local guarded,gw=fixture(10000,36)
gw.onWrite=function() check(not guarded:buy("multi")) end
success(guarded,gw,"multi")
check(gw.Tix==26)
for _,bad in ipairs({-1,0/0,math.huge,"NaN",false}) do
    local broken,bw=fixture(bad,bad)
    check(broken:quote("multi").reason=="insufficient" and not broken:buy("click") and bw.writes==0)
end
check(not pcall(function() return guarded:buy("unknown") end))
check(not pcall(function() Model.items[5].currency="Case-Bux" end))
print("U1 model: "..n.." assertions; "..purchases.." successful mock buys")
