-- Execute code taken directly from the candidate, with explicit fake API/clock only.
-- Does not simulate a Roblox subscriber, real account-specific quote, or actual purchase.
local src=require("./place_sources")["StarterPlayer/StarterPlayerScripts/TicketDeckV4"]
assert(loadstring(src))
local function cut(a,b)
    local i=assert(src:find(a,1,true)); local j=assert(src:find(b,i+#a,true))
    return src:sub(i,j-1)
end
local function run(code, env)
    local f,err=loadstring(code); assert(f,err)
    setfenv(f,setmetatable(env,{__index=getfenv()})); return f()
end
local jobs, retries, calls, prices, acquired, player, seenFoot, callback = {},{}, {},{},0,{HasRobloxSubscription=false}
local mp={}
function mp:GetProductInfoAsync(id,kind)
    assert(kind==Enum.InfoType.GamePass); calls[id]=(calls[id] or 0)+1
    local v=prices[id]; if v=="err" then error("simulated unavailable") end
    if type(v)=="table" then return v end
    return {PriceInRobux=v}
end
function mp:PromptRobloxSubscriptionPurchase(p) assert(p==player);acquired+=1 end
local env={
    game={GetService=function(_,n) assert(n=="MarketplaceService");return mp end},
    task={spawn=function(fn) table.insert(jobs,fn) end,
        delay=function(t,fn) table.insert(retries,{t,fn}) end},
    lp=player, clientEntitlements={passIds={skip=11,vip=22}},
    Model={passes={{id="skip"},{id="vip"},{id="double",offSale=true}}},
    state="Browse",tab=1,view={touch=true,hit=48,bodyW=320},used=90,body={},
    interactive=function(_,n,_,_,w,h,fn) assert(n=="GetRobloxPlus" and w<=139 and h>=44);seenFoot=true;callback=fn;return {} end,
    text=function(_,_,caption) assert(caption=="Get Roblox Plus") end,
}
local api=run(cut("local function buildPassQuotes","    local liveTag,paintTag")..[[
 return {bind=bindPrice,open=openPrices,close=quotes.close,visible=canOfferPlus,
     render=function(used) ]]..cut('        if state=="Browse" and tab==1 and canOfferPlus() then',
                                    '        body.Size=rect(view.bodyW,used)')..[[ return used end}
]],env)
local function flush() while #jobs>0 do table.remove(jobs,1)() end end
local a,b={Parent=true},{Parent=true}
local pass={id="skip",kind="pass"}
prices[11]=109;prices[22]=nil
api.open();api.bind(a,pass," R$","Off sale");api.bind(b,pass," Robux","Owned")
assert(a.Text=="— · Off sale" and #jobs==2 and acquired==0);flush()
assert(a.Text=="109 R$ · Off sale" and b.Text=="109 Robux · Owned" and calls[11]==1)
assert(calls[22]==1 and #retries==1 and retries[1][1]==.8)
local t=table.remove(retries,1); t[2]();assert(#retries==1 and retries[1][1]==2)
prices[22]=44;table.remove(retries,1)[2]();assert(calls[22]==3 and #retries==0)
local v={Parent=true};api.bind(v,{id="vip",kind="pass"}," R$","Owned");assert(v.Text=="44 R$ · Owned")
api.close();prices[11]="err";api.open();flush()
assert(a.Text=="— · Off sale" and b.Text=="— · Owned") -- stale price is not called current after failure
prices[11]=111;table.remove(retries,1)[2]();assert(a.Text=="111 R$ · Off sale")
-- Close/reopen while requests are queued: no stale paint, one request per pass in newest opening.
api.close();api.open();api.close();api.open();prices[11]=149;local c=calls[11];flush()
assert(calls[11]==c+1 and a.Text=="149 R$ · Off sale")
prices[11]={PriceInRobux="130"};api.close();api.open();flush();assert(a.Text=="— · Off sale")
prices[11]=0;table.remove(retries,1)[2]();assert(a.Text=="0 R$ · Off sale") -- legitimate quoted zero, not nil
assert(api.visible() and api.render(90)>90 and seenFoot and acquired==0)
callback();callback();assert(acquired==1)
player.HasRobloxSubscription=true;seenFoot=nil;assert(not api.visible() and api.render(90)==90 and not seenFoot)
callback();assert(acquired==1);player.HasRobloxSubscription=nil;assert(not api.visible())
local wiring=cut('        surface.active=true;stage.Visible=true\n        openPrices()', '    surface.reflow=function()')
assert(wiring:find('lp:GetPropertyChangedSignal("HasRobloxSubscription")',1,true))
assert(wiring:find('plusConn=signal:Connect(function()',1,true) and wiring:find('plusConn:Disconnect()',1,true))
assert(not src:find("MembershipType",1,true))
assert(not cut("Model.passes = {","Model.boosts = {"):find("price=",1,true))
local purchase=cut('        if isOnSale and not isOwned and passId then','        local noteText=isOwned')
assert(purchase:find("MP:PromptGamePassPurchase(lp,passId)",1,true))
local before=src:find("local function buildPassQuotes",1,true);assert(before)
-- Known failing control: a hard-coded card/preview price cannot pass the dynamic expectation.
assert(not pcall(function() assert(a.Text=="399 R$ · Off sale") end))
print("Shop PASS: scoped client API, cache/coalescing, retries/backoff, reopen & stale suppression, personalized refresh, missing quote, preserved buying guard, Plus hidden/subscription-change wiring/no automatic prompt, failing control")
