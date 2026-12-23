local S=require("./place_sources")
local source=S["ServerScriptService/Services/Bootstrap"]
local Ent=assert(loadstring(S["ServerScriptService/Services/EntitlementService"]))()
local Loot=assert(loadstring(S["ServerScriptService/Config/LootRng"]))()
local Cfg=assert(loadstring(S["ServerScriptService/Config/CaseConfig"]))()
local Reg=assert(loadstring(S["ServerScriptService/Config/PoolRegistry"]))()
local modules={}
for i=1,8 do modules[i]=assert(loadstring(S[("ServerScriptService/Config/RewardPools/Data%02d"):format(i)]))() end
local registry=Reg.build(Cfg,modules)
local function slice(a,b)
 local i=assert(source:find(a,1,true));return source:sub(i,assert(source:find(b,i,true))-1)
end
local setup=slice("local SKIP_PRODUCT_ID","entitlements = EntitlementService.new(")
local wire=slice("local oddsCalls","local CLICK_PUSH_INTERVAL")
local function assemble(asSetup) return assert(loadstring(
 "return function(game,placeId,isStudio,playerData,isActive,Players,Instance,task,os,EntitlementService,MarketplaceService,Enum,entitlements,generateGuid,pushEntitlements,LootRng,registry,_rf,warn) local okMP=true\n"
 ..asSetup.."\n"..wire.."\nreturn skipUnlock end"
))() end
local run=assemble(setup)
assert(source:find("local SKIP_TIMED_OWNER_PILOT = true",1,true))
assert(source:find("local SKIP_TIMED_OFFER_APPROVED = false",1,true))
assert(source:find("local SKIP_OFFER_APPROVED = false",1,true))
local function test(gameId,placeId,studio,entitled)
 local ownerId,sku=876031042,3749185044
 local UNIX,NOW=2200000,100
 local ownership=entitled
 local account={UserId=ownerId,Name="p1lr"}
 local visitor={UserId=123,Name="p1lr"}
 local records={[ownerId]={loaded=true,readOnly=false,lockExpiresAt=UNIX+120,joinGen=1,upgrades={luck=0}},[123]={loaded=true,readOnly=false,lockExpiresAt=UNIX+120,joinGen=1,upgrades={luck=0}}}
 local policy,price,forSale,checkCount,promptCount=false,50,true,0,0
 local sidecar={}
 local players={GetPlayerByUserId=function(_,uid) if uid==ownerId then return account elseif uid==123 then return visitor end end}
 account.Parent=players;visitor.Parent=players
 local data={get=function(_,u)return records[u] end,isJoinActive=function(_,u,g)return records[u] and records[u].joinGen==g end}
 local signal={}
 local market={
  GetProductInfoAsync=function(_,id,kind) assert(id==sku and kind=="Product");checkCount+=1;return {PriceInRobux=price,IsForSale=forSale} end,
  PromptProductPurchase=function(_,pl,id) assert(pl==account and id==sku);promptCount+=1 end,
  PromptProductPurchaseFinished={Connect=function(_,callback) signal.closed=callback end},
 }
 local store={GetAsync=function(_,key)return sidecar[key] end,UpdateAsync=function(_,key,fn)
  local v=fn(sidecar[key]);if v~=nil then sidecar[key]=v end;return v
 end}
 local game={GameId=gameId,GetService=function(_,name)
  if name=="PolicyService" then
   return {GetPolicyInfoForPlayerAsync=function()
    if policy=="error" then error("could not verify policy") end
    return {ArePaidRandomItemsRestricted=policy}
   end}
  end
  if name=="DataStoreService" then
   return {GetDataStore=function(_,k)assert(k=="CCLaunchSkipTimedV1");return store end}
  end
  error(name)
 end}
 local enum={InfoType={Product="Product"},ProductPurchaseDecision={NotProcessedYet="delay",PurchaseGranted="grant"}}
 local rf={SkipOdds={},RequestSkipPurchase={}}
 local env={_rawOwned=function(_,id,key) return ownership and id==ownerId and key=="skip" end,_effective=function(_,id,key) return ownership and id==ownerId and key=="skip" end,getEntitlements=function()return {} end}
 local adapter=run(game,placeId,studio,data,function()return true end,players,{new=function() return {} end},{spawn=function(f)f()end,delay=function()end},{time=function()return UNIX end,clock=function()return NOW end},Ent,market,enum,env,function()return "intent-"..tostring(promptCount+1) end,function()end,Loot,registry,rf,function()end)
 adapter.join(account);adapter.join(visitor)
 local function query(pl) return rf.SkipOdds.OnServerInvoke(pl,1,1) end
 local function buy(pl,v,p,kind) return rf.RequestSkipPurchase.OnServerInvoke(pl,v,kind or "timed",p) end
 if gameId~=10791834547 or placeId~=119592737653995 or studio then
  assert(not adapter.status(account).timed.enabled and market.ProcessReceipt==nil)
  assert(not buy(account,Loot.skipOddsVersion(0),50).ok and checkCount==0 and promptCount==0)
  return
 end
 assert(adapter.status(account).timed.enabled and adapter.status(account).timed.priceId==sku)
 assert(not adapter.status(visitor).timed.enabled and not adapter.status(visitor).timed.priceId and not query(visitor).ok,"visitor must not see or reach owner checkout")
 assert(not buy(visitor,Loot.skipOddsVersion(0),50).ok and checkCount==0)
 assert(not buy(account,Loot.skipOddsVersion(0),50).ok and checkCount==0,"real odds page was not requested")
 local actual=query(account);assert(actual.ok and #actual.items==24,"the player must see real case probabilities")
 if entitled then
  assert(not buy(account,actual.oddsVersion,50).ok and checkCount==0 and promptCount==0,"native permanent ownership must not double-charge")
  return
 end
 assert(not buy(account,actual.oddsVersion,50,"permanent").ok and checkCount==0)
 for _,invalid in ipairs({true,"false","error",0}) do
  policy=invalid;assert(not buy(account,actual.oddsVersion,50).ok and checkCount==0,"reject ambiguous/denied policy")
 end
 policy=false;assert(not buy(account,actual.oddsVersion,499).ok and checkCount==0)
 price=49;assert(not buy(account,actual.oddsVersion,50).ok and checkCount==1 and promptCount==0)
 price=50;forSale=false;assert(not buy(account,actual.oddsVersion,50).ok and checkCount==2 and promptCount==0)
 forSale=true
 records[ownerId].upgrades.luck=1;assert(not buy(account,actual.oddsVersion,50).ok and checkCount==2)
 local updated=query(account)
 records[ownerId].lockExpiresAt=UNIX
 assert(not buy(account,updated.oddsVersion,50).ok and promptCount==0)
 records[ownerId].lockExpiresAt=UNIX+120
 assert(buy(account,updated.oddsVersion,50).ok and promptCount==1 and checkCount==3 and not adapter.status(account).timed.owned)
 signal.closed(ownerId,sku,false)
 assert(not buy(account,updated.oddsVersion,50).ok and promptCount==1 and not adapter.status(account).timed.owned)
 assert(market.ProcessReceipt({PlayerId=ownerId,ProductId=sku,PurchaseId="proof-only"})=="grant")
 assert(adapter.status(account).timed.owned and adapter.status(account).timed.expiresAt==UNIX+3600)
 assert(market.ProcessReceipt({PlayerId=ownerId,ProductId=sku,PurchaseId="proof-only"})=="grant")
 assert(adapter.status(account).timed.expiresAt==UNIX+3600)
 assert(market.ProcessReceipt({PlayerId=ownerId,ProductId=0,PurchaseId="other-sku"})=="delay")
end
test(10791834547,119592737653995,false,false)
test(10791834547,119592737653995,false,true)
test(10791243107,133744165255328,false,false)
test(10791834547,119592737653995,true,false)
local mutated,n=setup:gsub("return not pilot or pl.UserId==SKIP_TIMED_PILOT_OWNER","return true",1)
assert(n==1);run=assemble(mutated)
local ok,msg=pcall(test,10791834547,119592737653995,false,false)
assert(not ok and msg:find("visitor must not see or reach owner checkout",1,true),"unrestricted owner predicate mutation must fail the actual checkout test")
print("PASS exact p1lr-only live-mode RemoteFunctions with real case odds, old pass protection, policy/price/lease barriers, sandbox isolation, native prompt simulation, and idempotent test receipt")
