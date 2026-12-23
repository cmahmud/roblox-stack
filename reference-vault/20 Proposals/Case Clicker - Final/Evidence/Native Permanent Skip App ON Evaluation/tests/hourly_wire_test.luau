local source=require("./place_sources")["ServerScriptService/Services/Bootstrap"]
local begin=assert(source:find("local promptByPlayer",1,true))
local finish=assert(source:find("local CLICK_PUSH_INTERVAL",begin,true))
local fixture=assert(loadstring("return function(_rf,skipCurrent,permanentSkip,timedSkip,MarketplaceService,Players,SKIP_PRODUCT_ID,SKIP_TIMED_PRODUCT_ID,Enum,nativeSkip) local okMP=true; "..source:sub(begin,finish-1).."return _rf.RequestSkipPurchase.OnServerInvoke end"))()
local SKU=assert(tonumber(source:match("local SKIP_TIMED_PRODUCT_ID = (%d+)")))
local expect=SKU>0 and SKU or 3749185044
local pl={UserId=42};local eligible,route=pl,true
local permStatus,timeStatus={known=true,waiting=false},{known=true,waiting=false}
local storeCalls,closeCalls,promptCalls=0,0,0
local rf={RequestSkipPurchase={}}
local listeners={}
local market={PromptProductPurchaseFinished={Connect=function(_,f)listeners[#listeners+1]=f end}}
local permanent={configured=false,enabled=false,status=function()return permStatus end}
local timed={configured=true,enabled=false,status=function()return timeStatus end,receipt=function(info) assert(info.ProductId==expect);storeCalls+=1;return info.PurchaseId=="valid" end,
 promptClosed=function(p) assert(p==pl);closeCalls+=1 end,
 request=function(p,v,n)
	assert(p==pl and v=="known" and n==50)
	promptCalls+=1
	assert(not rf.RequestSkipPurchase.OnServerInvoke(p,v,"timed",n).ok,"native UI cannot open another prompt while first is in flight")
	return {ok=true}
 end}
local Players={GetPlayerByUserId=function(self,uid) return uid==pl.UserId and eligible or nil end}
local chosen={ProductPurchaseDecision={PurchaseGranted="grant",NotProcessedYet="wait"}}
permanent.offerFor=function()return permanent.enabled end
timed.offerFor=function(p)return p==pl and timed.enabled end
local function wire()
	return fixture(rf,function(p)return route and p==eligible end,permanent,timed,market,Players,0,expect,chosen,{active=false,prompts={}})
end
local function r(id,sku) return {ProductId=sku or expect,PlayerId=pl.UserId,PurchaseId=id} end
local f=wire()
assert(not f(pl,"known","timed",50).ok and #listeners==0 and promptCalls==0,"off-sale but receipt-registered must never open checkout")
assert(market.ProcessReceipt(r("valid"))=="grant" and storeCalls==1)
assert(market.ProcessReceipt(r("unknown",777))=="wait" and storeCalls==1)
assert(market.ProcessReceipt(r("pending"))=="wait" and storeCalls==2)
timed.enabled=true;f=wire();assert(#listeners==1)
assert(not f(pl,"known","unexpected",50).ok and not f(pl,"known","permanent",50).ok)
route=false;assert(not f(pl,"known","timed",50).ok);route=true
permanent.configured=true;permStatus.waiting=true;assert(not f(pl,"known","timed",50).ok);permStatus.waiting=false
assert(f(pl,"known","timed",50).ok and promptCalls==1)
listeners[1](pl.UserId,expect+1,true);listeners[1](pl.UserId+1,expect,false);assert(closeCalls==0)
listeners[1](pl.UserId,expect,false);listeners[1](pl.UserId,expect,true);assert(closeCalls==2 and storeCalls==2,"both signal values report a closed prompt, not a charge")
assert(source:find("and (if timed then info.PriceInRobux==SKIP_TIMED_FIXED_PRICE else info.PriceInRobux>0)",1,true))
print("PASS exact in-game RF, no-storefront disabled checkout, in-flight guard, ProductId routing and non-authoritative close event")
