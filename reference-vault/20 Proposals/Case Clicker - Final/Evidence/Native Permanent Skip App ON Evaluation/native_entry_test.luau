local S=require("./place_sources")
local source=S["ServerScriptService/Services/Bootstrap"]
local Ent=assert(loadstring(S["ServerScriptService/Services/EntitlementService"]))()
local Loot=assert(loadstring(S["ServerScriptService/Config/LootRng"]))()
local Cfg=assert(loadstring(S["ServerScriptService/Config/CaseConfig"]))()
local Reg=assert(loadstring(S["ServerScriptService/Config/PoolRegistry"]))()
local mods={}
for i=1,8 do mods[i]=assert(loadstring(S[("ServerScriptService/Config/RewardPools/Data%02d"):format(i)]))() end
local registry=Reg.build(Cfg,mods)
local function slice(a,b)
 local i=assert(source:find(a,1,true));return source:sub(i,assert(source:find(b,i,true))-1)
end
local setup=slice("local SKIP_PRODUCT_ID","entitlements = EntitlementService.new(")
local wire=slice("local oddsCalls","local CLICK_PUSH_INTERVAL")
local closure=slice('if okMP and MarketplaceService then\n\tpcall(function()\n\t\tMarketplaceService.PromptGamePassPurchaseFinished', '\nfor _, player in ipairs(Players:GetPlayers()) do')
local flag=assert(setup:match("local SKIP_NATIVE_OFFER_APPROVED = (%a+)"))
assert(flag=="false" or flag=="true")
assert(setup:find("local SKIP_TIMED_OFFER_APPROVED = true",1,true) and setup:find("local SKIP_OFFER_APPROVED = false",1,true))
local function assemble(edited)
 return assert(loadstring("return function(game,placeId,isStudio,playerData,isActive,Players,Instance,task,os,EntitlementService,MarketplaceService,Enum,entitlements,generateGuid,pushEntitlements,LootRng,registry,_rf,warn,PassConfig) local okMP=true\n"..edited.."\n"..wire.."\n"..closure.."\nreturn skipUnlock end"))()
end
local function test(boot,expected,world,root,studio,useWrongMap)
 local uid,nativeId,timedId=715,2129963654,3749185044
 local pl={UserId=uid}
 local players={GetPlayerByUserId=function(_,n)if n==uid then return pl end end};pl.Parent=players
 local unix,now=20000000,10
 local profile={loaded=true,readOnly=false,lockExpiresAt=unix+300,joinGen=1,upgrades={luck=0}}
 local pd={get=function(_,n)return n==uid and profile end,isJoinActive=function(_,n,g)return n==uid and g==1 end}
 local enum={InfoType={Product="Product",GamePass="GamePass"},ProductPurchaseDecision={NotProcessedYet="delay",PurchaseGranted="grant"}}
 local rf={SkipOdds={},RequestSkipPurchase={}}
 local prompt,quote,ownedCheck,productPrompt,productQuote=0,0,0,0,0
 local policy,price,onSale,target,owned,cacheChanged=false,999,true,nativeId,false,false
 local onQuote=nil
 local store,events={},{ }
 local market={PromptGamePassPurchaseFinished={Connect=function(_,f)events.native=f end},PromptProductPurchaseFinished={Connect=function(_,f)events.timed=f end}}
 function market:GetProductInfoAsync(id,kind)
  if kind=="GamePass" then
   assert(id==nativeId);quote+=1
   if onQuote then local f=onQuote;onQuote=nil;f() end
   return {PriceInRobux=price,IsForSale=onSale,TargetId=target}
  end
  assert(kind=="Product" and id==timedId)
  productQuote+=1;return {PriceInRobux=50,IsForSale=true}
 end
 function market:UserOwnsGamePassAsync(n,id)assert(n==uid and id==nativeId);ownedCheck+=1;return owned end
 function market:PromptGamePassPurchase(who,id) assert(who==pl and id==nativeId);prompt+=1 end
 function market:PromptProductPurchase(who,id) assert(who==pl and id==timedId);productPrompt+=1 end
 local ent={_rawOwned=function(_,n,key)return n==uid and key=="skip" and cacheChanged end,_effective=function()return cacheChanged end,getEntitlements=function()return {} end,
  handlePurchaseFinished=function(_,n,id,wasPurchased)
   if n==uid and id==nativeId and wasPurchased==true then
    cacheChanged=market:UserOwnsGamePassAsync(n,id)==true
   end
  end}
 local game={GameId=world,GetService=function(_,name)
  if name=="PolicyService" then return {GetPolicyInfoForPlayerAsync=function(_,who) assert(who==pl)
   if policy=="error" then error("policy unavailable") end
   return {ArePaidRandomItemsRestricted=policy}
  end} end
  if name=="DataStoreService" then return {GetDataStore=function(_,k)
   assert(k=="CCLaunchSkipTimedV1")
   return {GetAsync=function(_,u)return store[u]end,UpdateAsync=function(_,u,f) local v=f(store[u]);if v then store[u]=v end;return v end}
  end} end
  error(name)
 end}
 local passConfig={getPassId=function(w,k) assert(w==world and k=="skip");return useWrongMap and 99 or nativeId end}
 local host=boot(game,root,studio,pd,function()return true end,players,{new=function()return {}end},{spawn=function(f)f()end,delay=function()end},{time=function()return unix end,clock=function()return now end},Ent,market,enum,ent,function()return "intent" end,function()end,Loot,registry,rf,function()end,passConfig)
 host.join(pl)
 local view=host.status(pl)
 local function getOdds()return rf.SkipOdds.OnServerInvoke(pl,1,1)end
 local function request(v,p,which)return rf.RequestSkipPurchase.OnServerInvoke(pl,v,which or "permanent",p)end
 local function current()return host.status(pl)end
 if not expected then
  assert(not view.enabled and view.priceId==nil and view.quoteKind==nil)
  local odds=getOdds()
  assert(not request(odds.oddsVersion or "none",999).ok and prompt==0 and quote==0 and ownedCheck==0)
  return
 end
 assert(view.enabled and view.eligible and view.ready and view.priceId==nativeId and view.fixedPrice==999 and view.quoteKind=="gamePass")
 assert(not request(Loot.skipOddsVersion(0),999).ok and prompt==0 and ownedCheck==0,"review exact case odds before price or ownership")
 local page=getOdds();assert(page.ok and #page.items==24)
 assert(not request(page.oddsVersion,998).ok and ownedCheck==0)
 owned=true;assert(not request(page.oddsVersion,999).ok and prompt==0 and quote==0,"server native ownership check prevents duplicate")
 owned=nil;assert(not request(page.oddsVersion,999).ok and prompt==0 and quote==0)
 owned=false
 for _,bad in ipairs({true,"false","error",0}) do policy=bad;assert(not request(page.oddsVersion,999).ok and prompt==0 and quote==0,"bad or missing policy cannot charge") end
 policy=false
 price=998;assert(not request(page.oddsVersion,999).ok and prompt==0)
 price=999;onSale=false;assert(not request(page.oddsVersion,999).ok and prompt==0)
 onSale=true;target=timedId;assert(not request(page.oddsVersion,999).ok and prompt==0)
 target=nativeId;onQuote=function()profile.upgrades.luck=1 end
 assert(not request(page.oddsVersion,999).ok and prompt==0)
 page=getOdds()
 assert(request(page.oddsVersion,999).ok and prompt==1 and current().waiting,"native prompt only after real gamepass ownership policy and fixed quote")
 assert(not request(page.oddsVersion,999).ok and not request(page.oddsVersion,50,"timed").ok and prompt==1 and productPrompt==0)
 events.native(pl,timedId,false);assert(current().waiting)
 events.native(pl,nativeId,false);assert(not current().waiting and not cacheChanged)
 assert(request(page.oddsVersion,999).ok and prompt==2)
 events.native(pl,nativeId,true);assert(not current().waiting and not cacheChanged,"a client-facing close value is not native ownership")
 assert(request(page.oddsVersion,999).ok and prompt==3)
 owned=true
 events.native(pl,nativeId,true);assert(cacheChanged and not current().waiting)
 assert(not request(page.oddsVersion,999).ok and prompt==3)
 assert(market.ProcessReceipt({ProductId=nativeId,PlayerId=uid,PurchaseId="proof"})=="delay","native ID must never route to developer receipt grants")
 owned=false;cacheChanged=false
 assert(request(page.oddsVersion,50,"timed").ok and productPrompt==1 and productQuote==1)
 assert(not request(page.oddsVersion,999).ok and prompt==3,"timed pending checkout blocks duplicate native prompt")
 assert(market.ProcessReceipt({ProductId=timedId,PlayerId=uid,PurchaseId="hour"})=="grant" and current().timed.expiresAt==unix+3600)
end
local actual=assemble(setup)
test(actual,flag=="true",10791834547,119592737653995,false,false)
test(actual,false,10791834547,119592737653995,true,false)
test(actual,false,10791243107,133744165255328,false,false)
test(actual,false,10791834547,119592737653995,false,true)
local enabled=assemble((setup:gsub("local SKIP_NATIVE_OFFER_APPROVED = false","local SKIP_NATIVE_OFFER_APPROVED = true",1)))
test(enabled,true,10791834547,119592737653995,false,false)
local broken,n=wire:gsub('policy.ArePaidRandomItemsRestricted~=false','false',1);assert(n==1)
local original=wire;wire=broken
local ok,msg=pcall(test,assemble((setup:gsub("local SKIP_NATIVE_OFFER_APPROVED = false","local SKIP_NATIVE_OFFER_APPROVED = true",1))),true,10791834547,119592737653995,false,false)
wire=original
assert(not ok and msg:find("bad or missing policy cannot charge",1,true),"negative control removing the authoritative restriction must fail the real remote test")
print("PASS native gamepass checkout at 999 only: actual remotes, initial and fresh odds eligibility, product type, real ownership, wrong launch world/Studio/map, latch, no developer receipt, unchanged hourly, and missing-policy negative control")
