local sources=require("./place_sources")
local con=sources["StarterPlayer/StarterPlayerScripts/TicketDeckV4"]
assert(loadstring(con),"full Client compiles")
local a=assert(con:find("-- Native, read-only per-item disclosure.",1,true))
local b=assert(con:find("local clientCustomTag = {",a,true))
local source=con:sub(a,b-1)
local function replace(old,new)
	local i,j=source:find(old,1,true);assert(i,old)
	assert(not source:find(old,j+1,true),"non-unique test anchor")
	source=source:sub(1,i-1)..new..source:sub(j+1)
end
replace('local m=game:GetService("MarketplaceService")','local m=marketFixture')
replace('offer.button.Activated:Connect(function()','attachFixture(offer.button,function()')
replace('local ok,serverNow=pcall(function() return workspace:GetServerTimeNow() end)','local ok,serverNow=true,clockFixture()')
local bind=assert(loadstring("return function(NetRE,clientEntitlements,lp,RemotesFolder,task,marketFixture,attachFixture,clockFixture,RS)\n"..source.."\nend"))()
local function m(path)return assert(loadstring(sources[path]))()end
local mods={}
for i=1,8 do mods[i]=m(("ServerScriptService/Config/RewardPools/Data%02d"):format(i)) end
local reg=m("ServerScriptService/Config/PoolRegistry").build(m("ServerScriptService/Config/CaseConfig"),mods)
local loot=m("ServerScriptService/Config/LootRng")
local pg=Instance.new("Folder");pg.Parent=workspace
local player={FindFirstChildOfClass=function(_,name)assert(name=="PlayerGui");return pg end}
local anchor=Instance.new("TextButton");anchor.Parent=pg
local luck=0;local oddsRequests,quotes,prompts=0,0,0
local callbacks,net={},{}
local nativePrompts=0
local prices={[2129963654]=999,[452]=50}
local market={GetProductInfoAsync=function(self,id,k)
	assert(k==(if id==2129963654 then Enum.InfoType.GamePass else Enum.InfoType.Product));quotes+=1
	return prices[id] and {PriceInRobux=prices[id],IsForSale=true} or {IsForSale=false}
end}
local odds={IsA=function(_,n)return n=="RemoteFunction"end}
function odds:InvokeServer(c,p)
	oddsRequests+=1;return loot.skipOddsPage(c,luck,p,reg)
end
local state={skipUnlock={enabled=false,eligible=false,ready=false,owned=false,priceId=0,timed={enabled=false,eligible=false,ready=false,owned=false,priceId=0}}}
local purchase={IsA=function(_,n)return n=="RemoteFunction"end}
function purchase:InvokeServer(version,key,...)
	if key=="permanent" then assert(select("#",...)==1 and (...)==999 and version==loot.skipOddsVersion(luck));nativePrompts+=1;return {ok=true} end
	assert(select("#",...)==1 and (...)==50,"client must never send a product ID")
	assert(key=="timed" and version==loot.skipOddsVersion(luck))
	prompts+=1
	state.skipUnlock.timed.waiting=true;net.SkipRefresh(nil)
	return {ok=true,message="prompt fixture only"}
end
local remotes={FindFirstChild=function(self,n)
	if n=="SkipOdds" then return odds end
	assert(n=="RequestSkipPurchase");return purchase
end}
local wall=100000
local function nowTime()return wall end
local studioMode=false
bind(net,state,player,remotes,task,market,function(button,cb)callbacks[button]=cb end,nowTime,{IsStudio=function() return studioMode end})
assert(not net.SkipOddsVisible(),"hosted, both SKUs disabled")
net.SkipDetails(anchor,1,1,true);task.wait(.1)
assert(not pg:FindFirstChild("CaseOddsDisclosure") and oddsRequests==0 and quotes==0 and prompts==0)
studioMode=true
assert(net.SkipOddsVisible(),"disabled detached Studio still has read-only real odds")
local function paint()
	net.SkipDetails(anchor,1,1,true);task.wait(.1)
	local gui=assert(pg:FindFirstChild("CaseOddsDisclosure"));return gui,gui.CaseOdds
end
local g,h=paint()
assert(h.Explanation.Text:find("adds 60 minutes",1,true) and h.Explanation.Text:find("clock runs offline",1,true))
assert(h.Meaning.Text:find("100%",1,true))
assert(#h.FinalOutcomes:GetChildren()==48 and oddsRequests==1)
assert(h.Unlock.Text=="Permanent · unavailable" and h.UnlockTimed.Text=="1 hour · unavailable")
assert(not h.Unlock.Interactable and not h.UnlockTimed.Interactable);callbacks[h.UnlockTimed]();task.wait(.1)
assert(quotes==0 and prompts==0,"disabled fixture prices or invokes shop")
anchor:Destroy();assert(g.Parent==pg,"modal survives underlying Shop repaint")
anchor=Instance.new("TextButton");anchor.Parent=pg
luck=100;net.SkipRefresh(100);task.wait(.1);assert(h.Case.Text=="Common Case · Luck 100")
net.SkipDetails(anchor,7,999,false);task.wait(.1)
local readOnly=pg:FindFirstChild("CaseOddsDisclosure")
assert(readOnly.CaseOdds.Meaning.Text:find("Independent draws ×999",1,true) and not readOnly.CaseOdds.Unlock.Visible and not readOnly.CaseOdds.UnlockTimed.Visible)
assert(quotes==0 and prompts==0)
readOnly:Destroy()
g:Destroy()
studioMode=false
state.skipUnlock={oddsAvailable=true,enabled=true,eligible=true,ready=true,owned=false,priceId=2129963654,fixedPrice=999,quoteKind="gamePass",timed={enabled=true,eligible=true,ready=true,owned=false,priceId=452,fixedPrice=50}}
g,h=paint()
assert(h.Unlock.Interactable and h.UnlockTimed.Interactable and quotes==2,"both verified prices should be tappable")
assert(h.Unlock.Text=="Permanent · 999 R$" and h.UnlockTimed.Text=="1 hour · 50 R$")
prices[452]=51;callbacks[h.UnlockTimed]();task.wait(.1)
assert(prompts==0 and h.UnlockTimed.Text=="1 hour · unavailable","changed native price must be reviewed; no charge")
prices[452]=50;g:Destroy();g,h=paint()
callbacks[h.UnlockTimed]();task.wait(.1)
assert(prompts==1 and not h.Unlock.Interactable and not h.UnlockTimed.Interactable and h.OfferState.Text:find("Waiting for Roblox",1,true))
callbacks[h.UnlockTimed]();task.wait(.1);assert(prompts==1,"durable pending must disable repeated checkout")
state.skipUnlock.timed.waiting=false;state.skipUnlock.timed.owned=true;state.skipUnlock.timed.expiresAt=math.floor(nowTime())+3673
net.SkipRefresh(luck);task.wait(2.2)
assert(h.UnlockTimed.Interactable and h.UnlockTimed.Text=="Add 1 hour · 50 R$")
local left=assert(h.OfferState.Text:match("01:01:(%d+) left"))
wall+=1;task.wait(1.1);assert(assert(tonumber(h.OfferState.Text:match("01:01:(%d+) left")))<tonumber(left),"countdown should visibly tick")
state.skipUnlock.timed.eligible=false;net.SkipRefresh(nil);task.wait(.1)
assert(h.OfferState.Text:find("Skip unavailable",1,true) and not h.UnlockTimed.Interactable,"do not advertise use where paid random gating disallows it")
state.skipUnlock.timed.eligible=true;net.SkipRefresh(nil);task.wait(.1)
state.skipUnlock.timed.expiresAt=math.floor(nowTime())-1;task.wait(1.1)
assert(h.OfferState.Text=="No active Skip unlock" and h.UnlockTimed.Text=="1 hour · 50 R$","expired timer is removed, independent of stale owned status")
prices[2129963654]=998;callbacks[h.Unlock]();task.wait(.1)
assert(nativePrompts==0 and h.Unlock.Text=="Permanent · unavailable")
prices[2129963654]=999;g:Destroy();g,h=paint()
callbacks[h.Unlock]();task.wait(.1);assert(nativePrompts==1)
state.realPasses={skip=true};g:Destroy()
local q=quotes;g,h=paint()
assert(h.OfferState.Text=="Skip is already permanently unlocked." and h.Unlock.Text=="Permanent · owned" and h.UnlockTimed.Text=="1 hour not needed")
assert(not h.Unlock.Interactable and not h.UnlockTimed.Interactable and quotes==q,"legacy purchase is never charged again")
g:Destroy()
print("Timed client fixture: real odds; no product display/request when disabled; separate native-price plans; re-quote on change; pending blocks retry; extend-active timer; expiry; no re-purchase by a permanent owner.")
