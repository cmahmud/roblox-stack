local S=require("./place_sources")
local function module(k) return assert(loadstring(assert(S[k]),"="..k))() end
local A=module("ServerScriptService/Services/EntitlementService")
local P=module("ReplicatedStorage/Shared/Protocol")
local R=module("ServerScriptService/Services/NetRouter")
local pid, uid=7001,4321 -- sandbox adapters only; never referenced by the deployed source.
local t, store, policy, outage, clockJobs, prompts, updates, changes, version=0,{},false,false,{},0,0,0,"v1:l0"
local player={UserId=uid}
local lookup=player
local function mk(opts)
 opts=opts or {}
 return A.newSkipUnlock({
  configured=opts.enabled~=false,offerApproved=opts.offer~=false,productId=opts.id or pid,
  active=function(pl) return pl==lookup end,clock=function() return t end,
  spawn=function(f) f() end,delay=function(_,f) table.insert(clockJobs,f) end,
  read=function(id) if outage then error("store down") end return store[id] end,
  update=function(id,fn)
   updates+=1
   if outage then error("bad save") end
   local v=fn(store[id]);if v then store[id]=v end;return v
  end,
  player=function(id) return id==uid and lookup or nil end,
  policy=function()
   if policy=="err" then error("no response") end
   return {ArePaidRandomItemsRestricted=policy}
  end,
  makeId=function() return "intent"..updates end,legacy=function() return false end,
  prompt=function() prompts+=1;if opts.promptError then error("unknown result") end end,
  isOnSale=function(id) assert(id==pid);return opts.onSale~=false end,changed=function() changes+=1 end,
  version=function() return version end,
 })
end
local function expectDenied(r) assert(not r.ok);end
local disabled=mk({enabled=false,id=0})
disabled.join(player)
expectDenied(disabled.request(player,version))
assert(disabled.canUse(player,true) and not disabled.canUse(player,false))
assert(not disabled.receipt({ProductId=pid,PlayerId=uid,PurchaseId="X"}))
assert(prompts+updates==0 and next(store)==nil)
local enabled=mk()
enabled.join(player)
assert(enabled.status(player).eligible and enabled.status(player).ready)
expectDenied(enabled.request(player,version)) -- disclosure not served
enabled.disclosed(player,version)
expectDenied(enabled.request(player,"old"))
for _,bad in ipairs({true,"false","err",0}) do policy=bad;expectDenied(enabled.request(player,version)) end
assert(prompts+updates==0)
policy=false
outage=true;expectDenied(enabled.request(player,version));outage=false
assert(prompts==0)
assert(enabled.request(player,version).ok and prompts==1 and store[uid].intent)
assert(enabled.status(player).awaitingReview)
expectDenied(enabled.request(player,version))
enabled.leave(player);lookup={UserId=uid};player=lookup
local other=mk();other.join(player);other.disclosed(player,version)
expectDenied(other.request(player,version)) -- unresolved intent persists across sessions
assert(prompts==1 and not other.status(player).owned)
assert(not other.receipt({ProductId=pid+1,PlayerId=uid,PurchaseId="X"}))
local receipt={ProductId=pid,PlayerId=uid,PurchaseId="first"}
outage=true;assert(not other.receipt(receipt));outage=false
assert(other.receipt(receipt) and other.receipt(receipt))
assert(store[uid].purchaseId=="first" and other.status(player).owned and other.canUse(player,false))
assert(not other.receipt({ProductId=pid,PlayerId=uid,PurchaseId="distinct-payment"}))
assert(store[uid].purchaseId=="first" and prompts==1)
assert(other.canOpen(player))
local before=changes
assert(#clockJobs>=2);clockJobs[#clockJobs]()
assert(changes==before)
version="v1:l1";assert(not other.canOpen(player));other.disclosed(player,version);assert(other.canOpen(player))
t+=31;assert(not other.canOpen(player) and not other.canUse(player,true))
other.leave(player);local rejoined=mk({offer=false});rejoined.join(player)
assert(rejoined.status(player).owned and not rejoined.status(player).enabled)
expectDenied(rejoined.request(player,version))
assert(rejoined.receipt(receipt))
policy=true;t+=31
local restricted=mk();restricted.join(player);assert(restricted.status(player).owned and not restricted.canUse(player,true))
local up={loaded=true,rateBuckets={},recentRequests={},recentById={},userId=uid}
local outcomeCount=0
local function open(_,p,case,qty,req)
 outcomeCount+=1;p.lastReceipt={id=outcomeCount,qty=qty,caseId=case}
 return true,nil,{receipt=table.clone(p.lastReceipt),lastReceipt=table.clone(p.lastReceipt)}
end
local pd={get=function() return up end,findRequest=function(_,p,r) return p.recentById[r] end,recordRequest=function(_,p,r,s) p.recentById[r]={response=s} end}
local eco={openCase=open,openAgain=function(self,p,req) return open(self,p,p.lastReceipt.caseId,p.lastReceipt.qty,req) end}
local permit=false
local actualRouter=R.new({Protocol=P,PlayerDataService=pd,EconomyService=eco,InventoryService={},UpgradeService={},RebirthService={},EquipService={},SkipUnlock={configured=true,canOpen=function() return permit end},EntitlementService={hasSkipPass=function() return permit end}})
local a={requestId="normal-fallback-1",caseId=1,qty=1,skip=true}
local x=actualRouter:handle(uid,"OpenCase",a,{player=player})
assert(x.ok and x.data.receipt.skipFallback and not x.data.receipt.skipApplied and outcomeCount==1)
assert(actualRouter:handle(uid,"OpenCase",a,{player=player}).code==P.Codes.DUPLICATE_IGNORED and outcomeCount==1)
local y=actualRouter:handle(uid,"OpenAgain",{requestId="ordinary-open-again"},{player=player})
assert(y.ok and not y.data.receipt.skipFallback and not y.data.receipt.skipApplied and outcomeCount==2)
permit=true
local z=actualRouter:handle(uid,"OpenAgain",{requestId="eligible-open-again",skip=true},{player=player})
assert(z.ok and z.data.receipt.skipApplied and outcomeCount==3)
assert(not pcall(function() assert(x.data.receipt.skipApplied==true) end))
local boot=S["ServerScriptService/Services/Bootstrap"]
assert(boot:find("local SKIP_PRODUCT_ID = 0",1,true) and boot:find("local SKIP_HOSTED_VERIFIED = false",1,true) and boot:find("local SKIP_OFFER_APPROVED = false",1,true))
assert(boot:find("if timedSkip.enabled then",1,true) and boot:find("if pl then timedSkip.promptClosed(pl) end",1,true))
print("PASS actual-source disabled stage, fail-closed eligibility, version handshake, dealer errors, exact receipt replay, durable intent/rejoin, no false cancellation, and single-charge regular fallback")
