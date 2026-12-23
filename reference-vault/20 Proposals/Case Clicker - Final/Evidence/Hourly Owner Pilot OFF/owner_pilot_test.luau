local S=require("./place_sources")
local B=S["ServerScriptService/Services/Bootstrap"]
local E=assert(loadstring(S["ServerScriptService/Services/EntitlementService"]))()
assert(B:find("local SKIP_TIMED_OWNER_PILOT = false",1,true))
assert(B:find("local SKIP_TIMED_OFFER_APPROVED = false",1,true))
assert(B:find("local SKIP_OFFER_APPROVED = false",1,true))
assert(B:find("local SKIP_TIMED_PILOT_OWNER = 876031042",1,true))
local first=assert(B:find("local SKIP_PRODUCT_ID",1,true))
local last=assert(B:find("local function skipCurrent",first,true))
-- Exercise exact predicate (not a reconstruction) for both rehearsal branches.
local rule=assert(B:match("(offerPlayer=function%(pl%) return not pilot or pl.UserId==SKIP_TIMED_PILOT_OWNER end),"))
local acquire=assert(loadstring("return function(pilot) "..B:sub(first,last-1).." return ({"..rule.."}).offerPlayer end"))()
local owner={UserId=876031042}
local visitor={UserId=222}
local permit=acquire(true)
assert(permit(owner) and not permit(visitor) and not permit({Name="p1lr",UserId=333}))
local choices,verified,policy=0,0,false
local function service(offers)
 return E.newSkipUnlock({configured=true,offerApproved=offers,timed=true,productId=3749185044,fixedPrice=50,offerPlayer=permit,
  active=function()return true end,clock=function()return 1 end,unix=function()return 100000 end,
  spawn=function(f)f()end,delay=function()end,changed=function()end,
  player=function(id)return id==owner.UserId and owner or visitor end,
  read=function() return nil end,
  update=function(uid,f) return f(nil) end,
  policy=function() return {ArePaidRandomItemsRestricted=policy} end,
  version=function()return "case-l0" end,legacy=function()return false end,makeId=function() return "valid-prompt" end,
  isOnSale=function(id) verified+=1;return id==3749185044 end,
  prompt=function(pl,id)assert(pl==owner and id==3749185044);choices+=1 end})
end
local a=service(false);a.join(owner);a.join(visitor)
assert(not a.offerFor(owner) and not a.offerFor(visitor) and not a.status(owner).priceId)
assert(not a.request(owner,"case-l0",50).ok and choices==0 and verified==0)
local b=service(true);b.join(owner);b.join(visitor)
assert(b.offerFor(owner) and b.status(owner).priceId==3749185044)
assert(not b.offerFor(visitor) and not b.status(visitor).priceId and not b.status(visitor).enabled)
assert(not b.request(owner,"case-l0",50).ok and choices==0) -- no odds
b.disclosed(owner,"case-l0");b.disclosed(visitor,"case-l0")
assert(not b.request(visitor,"case-l0",50).ok and choices==0 and verified==0)
policy=true;assert(not b.request(owner,"case-l0",50).ok and choices==0 and verified==0)
policy=false;assert(not b.request(owner,"case-l0",49).ok and choices==0 and verified==0)
assert(b.request(owner,"case-l0",50).ok and choices==1 and verified==1)
assert(not pcall(function() assert(permit(visitor)) end))
print("PASS exact OFF source and isolated owner-only permission: UUID, prior odds, all pricing, policy and session checks; nonowner never reaches checkout")
