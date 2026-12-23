local Sources=require("./place_sources")
local Ent=assert(loadstring(Sources["ServerScriptService/Services/EntitlementService"]))()
local unix,mono,policy=1_000_000,10,false
local productId,uid=2468,123456
local serverWrites,prompts,store,calls=0,0,{},{}
local active={UserId=uid}
local blocked=false
local afterWrite=nil
local storeFailure=false
local function spawn(conf)
 conf=conf or {}
 return Ent.newSkipUnlock({
  productId=conf.id or productId,timed=true,fixedPrice=50,configured=conf.configured~=false,offerApproved=conf.approved~=false,
  active=function(pl) return pl==active end, clock=function() return mono end, unix=function() return unix end,
  spawn=function(fn) fn() end, delay=function(secs,fn) table.insert(calls,{secs,fn}) end,
  changed=function() end, player=function(id) return id==uid and active or nil end,
  policy=function() if policy=="error" then error("network") end return {ArePaidRandomItemsRestricted=policy} end,
  read=function(id) return store[id] end,
  update=function(id, transform)
   serverWrites+=1
   local updated=transform(store[id])
   if storeFailure then error("write failed") end
   if updated then store[id]=updated end
   if afterWrite then local hook=afterWrite;afterWrite=nil;hook() end
   return updated
  end,
  version=function() return "odds-v1:l0" end, legacy=function() return blocked end,
  makeId=function() return "intent-"..serverWrites end, isOnSale=function() return true end,
  prompt=function() prompts+=1 end,
 })
end
local function receipt(id,sku) return {ProductId=sku or productId,PlayerId=uid,PurchaseId=id} end
local function no(result) assert(not result.ok) end
local function disclose(mode)mode.disclosed(active,"odds-v1:l0")end
local Boot=Sources["ServerScriptService/Services/Bootstrap"]
for _,txt in ipairs({
 "local SKIP_PRODUCT_ID = 0","local SKIP_TIMED_PRODUCT_ID = 3749185044","local SKIP_TIMED_HOSTED_VERIFIED = true",
 "local SKIP_TIMED_OFFER_APPROVED = false","CCLaunchSkipTimedV1","CCLaunchSkipUnlockV1",
 'if kind~=nil and kind~="permanent" and kind~="timed"', 'if not selected.offerFor(pl)',
 'if not skipCurrent(pl) or promptByPlayer[pl]', '(not a.known or a.waiting)','(not b.known or (selected~=timedSkip and b.waiting))',
}) do assert(Boot:find(txt,1,true),txt) end
local disabled=spawn({configured=false,id=0})
disabled.join(active);disclose(disabled)
no(disabled.request(active,"odds-v1:l0",50))
assert(not disabled.receipt(receipt("one")) and prompts==0 and serverWrites==0 and next(store)==nil)
local s=spawn()
s.join(active)
no(s.request(active,"odds-v1:l0",50))
disclose(s);blocked=true;no(s.request(active,"odds-v1:l0",50));blocked=false
policy=true;no(s.request(active,"odds-v1:l0",50))
policy=nil;no(s.request(active,"odds-v1:l0",50))
policy="error";no(s.request(active,"odds-v1:l0",50))
policy=false
assert(s.request(active,"odds-v1:l0",50).ok and prompts==1)
assert(s.status(active).waiting and not s.status(active).owned)
no(s.request(active,"odds-v1:l0",50))
assert(not s.receipt(receipt("one",productId+1)))
s.leave(active);active=nil
unix+=12
assert(s.receipt(receipt("one"))) -- same native receipt processed without a connected Player
local first=unix+3600;assert(store[uid].expiresAt==first and store[uid].receiptCount==1)
unix+=500;mono+=500;active={UserId=uid}
local second=spawn()
second.join(active);disclose(second)
assert(second.status(active).owned and second.status(active).expiresAt==first and second.canOpen(active))
assert(second.request(active,"odds-v1:l0",50).ok and prompts==2) -- extend, do not treat current timing as permanent ownership
assert(second.receipt(receipt("one")) and store[uid].expiresAt==first and store[uid].intent) -- old replay cannot clear the newer attempt
storeFailure=true
assert(not second.receipt(receipt("two")) and store[uid].expiresAt==first)
storeFailure=false
assert(second.receipt(receipt("two")))
local secondEnd=first+3600
assert(store[uid].expiresAt==secondEnd and store[uid].receiptCount==2 and store[uid].intent and second.status(active).promptOpen)
unix+=120;assert(second.receipt(receipt("two")) and store[uid].expiresAt==secondEnd)
mono+=31;policy="error"
assert(not second.canUse(active,false)) -- authorization may expire while durable credit remains
assert(store[uid].expiresAt==secondEnd)
second.leave(active);active={UserId=uid}
local stopped=spawn({approved=false})
stopped.join(active);disclose(stopped)
no(stopped.request(active,"odds-v1:l0",50))
assert(stopped.status(active).owned and not stopped.status(active).eligible and not stopped.canUse(active,false))
assert(stopped.receipt(receipt("three")) and store[uid].expiresAt==secondEnd+3600) -- genuine late distinct receipt without app intent, no lost paid seconds
local third=store[uid].expiresAt
unix=third;mono+=31
assert(not stopped.status(active).owned and not stopped.canUse(active,false)) -- equality expires
unix+=19
assert(stopped.receipt(receipt("four")) and store[uid].expiresAt==unix+3600) -- now, not the stale prior expiry
local fresh=store[uid].expiresAt
assert(stopped.receipt(receipt("one")) and store[uid].expiresAt==fresh and store[uid].receiptCount==4)
assert(not pcall(function() assert(store[uid].expiresAt==fresh+3600) end))
policy=false
stopped.leave(active);active={UserId=uid}
local allowed=spawn({approved=false})
allowed.join(active);disclose(allowed)
assert(allowed.canUse(active,false) and allowed.canOpen(active)) -- off-sale doesn't remove prior perk
no(allowed.request(active,"odds-v1:l0",50))
afterWrite=function() assert(allowed.receipt(receipt("six"))) end
assert(allowed.receipt(receipt("five")))
assert(store[uid].receiptCount==6 and store[uid].expiresAt==fresh+7200)
assert(allowed.status(active).expiresAt==fresh+7200,"late reply must not shorten the current session")
print("PASS timed exact 3,600-second credit from max(now, expiry); concurrent/pending guards off; replay no credit or cleanup; disconnect, rejoin, expiry, charge-write failure, policy failure, late distinct receipt, rollback and known failing control")
