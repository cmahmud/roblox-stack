local S=require("./place_sources")
local s=S["ServerScriptService/Services/Bootstrap"]
local shot=s:sub(assert(s:find("function skipUnlock.status(pl)",1,true)),assert(s:find("function skipUnlock.canUse",1,true))-1)
local runtime=assert(loadstring("return function(skipUnlock,permanentSkip,timedSkip,skipPolicyProvider,entitlements) "..shot.." return skipUnlock end"))()
local permanent, timed={},{}
local function svc(v) local instance={enabled=false};instance.status=function() local t=table.clone(v);t.enabled=instance.enabled;return t end;return instance end
local p,t=svc(permanent),svc(timed)
local allowLegacy=false;local e=runtime({configured=true},p,t,p,{_effective=function()return allowLegacy end})
assert(not e.status({}).oddsAvailable)
p.enabled=true;assert(e.status({}).oddsAvailable);p.enabled=false
t.enabled=true;assert(e.status({}).oddsAvailable);t.enabled=false
permanent.owned=true;assert(e.status({}).oddsAvailable);permanent.owned=false
timed.owned=true;assert(e.status({}).oddsAvailable);timed.owned=false
assert(not e.status({}).oddsAvailable)
allowLegacy=true;assert(e.status({UserId=77}).oddsAvailable);allowLegacy=false
local begin=assert(s:find("_rf.SkipOdds.OnServerInvoke=function",1,true))
local last=assert(s:find("local promptByPlayer",begin,true))
local code=s:sub(begin,last-1)
local api=assert(loadstring("return function(_rf,isStudio,skipUnlock,skipCurrent,oddsCalls,LootRng,registry,clock) local os={clock=clock};"..code.." return _rf.SkipOdds.OnServerInvoke end"))()
local loads=0
local reg={skipOddsPage=function() loads+=1;return {ok=true,oddsVersion="l0"} end}
e.disclosed=function()end
local function handler(studio) return api({SkipOdds={}},studio,e,function() return {upgrades={luck=0}} end,{},reg,{},function() return 1 end) end
assert(not handler(false)({},1,1).ok and loads==0)
assert(handler(true)({},1,1).ok and loads==1)
timed.owned=true;assert(handler(false)({},1,1).ok and loads==2)
for _,string in ipairs({"local SKIP_PRODUCT_ID = 0","local SKIP_TIMED_PRODUCT_ID = 3749185044","local SKIP_HOSTED_VERIFIED = false","local SKIP_TIMED_HOSTED_VERIFIED = true","local SKIP_OFFER_APPROVED = false","local SKIP_TIMED_OFFER_APPROVED = false"}) do assert(s:find(string,1,true)) end
local h=S["StarterPlayer/StarterPlayerScripts/TicketDeckV4"]
assert(h:find("if not NetRE.SkipOddsVisible() then return end",1,true))
assert(h:find('if state=="Reward" and NetRE.SkipOddsVisible() then',1,true))
assert(h:find('if NetRE.SkipOddsVisible() then\n\t\tkey(host,"CaseOddsDetails"',1,true))
assert(h:find('if NetRE.SkipOddsVisible() then\n\t\tkey(paper,"CaseOddsDetails"',1,true))
assert(h:find('if canShowOdds then\n                action(p,"SkipUnlockDetails"',1,true))
print("PASS actual hosted odds guard, disabled stage no request/view, Studio read-only, retained valid access and no commerce flag drift")
