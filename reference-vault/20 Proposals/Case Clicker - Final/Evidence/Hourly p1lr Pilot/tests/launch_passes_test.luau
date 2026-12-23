local Sources=require("./place_sources")
local cfg=assert(loadstring(Sources["ServerScriptService/Config/PassConfig"]))()
local L,T=10791834547,10791243107
local expected={skip=2129963654,vip=2132591154,radio=2129035517,tag=2132009742}
local offers={vip=true,radio=true,tag=true}
local mapped=0
for _,k in ipairs(cfg.KEYS) do
 local id=expected[k]
 assert(cfg.getPassId(L,k)==id)
 assert(cfg.isOnSale(L,k)==(offers[k]==true and id~=nil))
 local sale,pids=cfg.getPublicMeta(L);assert(sale[k]==(offers[k]==true and id~=nil) and pids[k]==id)
 local old=assert(cfg.getPassId(T,k));assert(old~=id and not cfg.isOnSale(T,k)); assert(cfg.keyForPassId(L,old)==nil)
 if id then mapped+=1; assert(cfg.keyForPassId(T,id)==nil and cfg.keyForPassId(L,id)==k) end
 assert(not cfg.isOnSale(0,k) and not cfg.getPassId(1,k))
end
assert(mapped==4)
local h=Sources["StarterPlayer/StarterPlayerScripts/TicketDeckV4"]
if expected.skip and not offers.skip then
 assert(not h:find("Passes are not available yet",1,true))
 assert(h:find("Requires the Skip Animation pass.",1,true) and not h:find("Skip Animation pass (not available",1,true))
end
local code=h:sub(assert(h:find("local function buildPassQuotes",1,true)),assert(h:find("-- End v2.3.3 quote factory",1,true))-1).." return buildPassQuotes"
local factory=assert(loadstring(code))()
local results,callbacks,sale,price,refreshes={}, {}, false, 399, 0
local q=factory(function() return price,sale end,function(f) f() end,function(_,f) table.insert(callbacks,f) end,function(_,changed) if changed then refreshes+=1 end end)
q.open();q.request(42);assert(q.get(42)==399 and not q.listed(42) and refreshes==0)
q.close();sale=true;q.open();assert(not q.listed(42));q.request(42);assert(q.listed(42) and refreshes==1)
q.close();assert(not q.listed(42));q.open();q.request(42);assert(q.listed(42) and refreshes==2)
q.close();price=nil;q.open();q.request(42);assert(q.get(42)==nil and not q.listed(42))
local hstats=h:sub(assert(h:find("    local function purchasePrerequisite(item)",1,true)),assert(h:find("    local function amount(p,item",1,true))-1).." return passStatus"
local flags={onSale={tag=true,skip=true},passIds={tag=17,skip=20},testPerks={vip=true},realPasses={vip=false}}
local quoted=true
local statFn=assert(loadstring(hstats));setfenv(statFn,setmetatable({clientEntitlements=flags,NetRE={SkipHasOffers=function() return false end},quotes={listed=function() return quoted end}},{__index=getfenv()}));local passState=statFn()
assert(not select(3,passState({kind="pass",id="tag"})));assert(not select(3,passState({kind="pass",id="skip"})));flags.realPasses.vip=true;assert(select(3,passState({kind="pass",id="tag"})))
quoted=false;assert(not select(3,passState({kind="pass",id="tag"})))
local preview=h:sub(assert(h:find('        if isOnSale and not isOwned and passId then',1,true)),assert(h:find('        local noteText=isOwned',1,true))-1)
local bought=0; local serverCfg=true; local purchased=false; local current=true; local item={id="vip"}; local sku={IsForSale=false}
local mp={GetProductInfoAsync=function() return sku end,PromptGamePassPurchase=function() bought+=1 end}
local env=setmetatable({isOnSale=true,isOwned=false,passId=4,text=function() end,action=function(_,n,_,_,_,_,_,_,f) if n=="PreviewBuy" then f() end end,stageW=300,yy=0,x=0,hit=40,
 surface={active=true},state="Preview",product=item,item=item,passStatus=function() return purchased,false,serverCfg end,game={GetService=function() return mp end}}, {__index=getfenv()})
local f=assert(loadstring(preview));setfenv(f,env);f();assert(bought==0)
sku.IsForSale=true;serverCfg=false;f();assert(bought==0);serverCfg=true;purchased=true;f();assert(bought==0);purchased=false;f();assert(bought==1)
env.product={id="radio"};f();assert(bought==1)
assert(not pcall(function() assert(cfg.keyForPassId(L,cfg.getPassId(T,"vip"))=="vip") end))
print("PASS launch-specific native IDs; legacy/unknown IDs denied; sales, known failing control, scoped async metadata, off-sale denial, offer gate, buy click recheck and stale selection")
