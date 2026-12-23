-- Executes the shipped warm queue / receipt veil with deterministic, local timing.
-- Deliberately does not claim renderer or CDN success; those are Studio-only.
local sources=require("./place_sources")
local hud=assert(sources["StarterPlayer/StarterPlayerScripts/TicketDeckV4"])
local boot=assert(sources["ServerScriptService/Services/Bootstrap"])
assert(loadstring(hud))
assert(loadstring(boot))
local function cut(s,a,b)
	local p=assert(s:find(a,1,true))
	local q=assert(s:find(b,p+#a,true))
	return s:sub(p,q-1)
end
local function module(code,env)
	local f,e=loadstring(code);assert(f,e)
	setfenv(f,setmetatable(env,{__index=getfenv()}));return f()
end
local wires={}
local registry={rows={},tiers={{},{}},odds={{1,0},{0,1}}}
for i=1,160 do
	registry.rows[i]={assetId=tostring(i)}
	local t=(i<=80 and registry.tiers[1] or registry.tiers[2])
	t[#t+1]=i;t[#t+1]=i -- weighted tickets/hints must not duplicate
end
module(cut(boot,"-- v2.3.1: bounded display-only","local isStudio"),{registry=registry,ReplicatedStorage={SetAttribute=function(_,k,v)wires[k]=v end}})
for c=1,2 do
	local seen={}
	for id in string.gmatch(wires["CaseArtHints"..c],"%d+") do
		local n=tonumber(id);assert((n<=80)==(c==1) and not seen[id]);seen[id]=true
	end
	local n=0;for _ in pairs(seen) do n+=1 end;assert(n==24)
end
local co,clock={},0
local taskStub={
	spawn=function(f) local t=coroutine.create(f);table.insert(co,t);assert(coroutine.resume(t)) end,
	wait=function() return coroutine.yield() end,
}
local function tick()
	clock+=.05
	local live=table.clone(co);table.clear(co)
	for _,t in live do if coroutine.status(t)~="dead" then local ok,e=coroutine.resume(t);assert(ok,e);if coroutine.status(t)~="dead" then table.insert(co,t) end end end
end
local calls,freed,created={},{},{}
local provider={PreloadAsync=function(_,probes,cb)
	local ids={}
	for _,p in ipairs(probes) do ids[#ids+1]=p.Image end
	calls[#calls+1]=ids
	coroutine.yield()
	for _,p in ipairs(probes) do p.IsLoaded=true;cb(p.Image,"ok") end
end}
local warm=module(cut(hud,"local caseThumbWarm=(function()","local left,right,center=").."return caseThumbWarm",{
	game={GetService=function()return provider end},task=taskStub,
	Instance={new=function()local p={Destroy=function(self)freed[self]=true end};created[p]=true;return p end},
	Enum={AssetFetchStatus={Success="ok"}},RepS={GetAttribute=function(_,k)return wires[k] end},
	collectibleUri=function(e)return e.assetId end,pool={},
})
warm.select(1);assert(#calls==1 and #calls[1]==4)
warm.select(2);warm.select(2)
-- Stale picker fetch is blocked, but the committed winner may fetch immediately.
warm.begin({assetId="winner"},{{assetId="winner"},{assetId="strip"}},nil,4)
assert(#calls==2 and calls[2][1]=="winner" and calls[2][2]=="strip" and #calls[2]==2)
for _=1,30 do tick() end
assert(#calls==2,"a cancelled picker queue continued after its in-flight group")
warm.select(2);for _=1,30 do tick() end
local picked=0
for i=3,#calls do
	assert(#calls[i]<=4)
	for _,id in ipairs(calls[i]) do assert(tonumber(id)>80);picked+=1 end
end
assert(picked==24)
for p in pairs(created) do assert(freed[p],"a preload probe leaked") end
for _,h in {150,205,300,378,550} do
	local n=warm.visibleCount(h)
	assert(n>=2 and n<=12)
end
local timingBody=cut(hud,"local function makeCaseArtTiming(", "local caseArtTiming=makeCaseArtTiming")
local timingNew=module(timingBody.."return makeCaseArtTiming",{})
local attrs={}
local screen={GetAttribute=function(_,k)return attrs[k] end,SetAttribute=function(_,k,v)attrs[k]=v end}
local timing=timingNew(screen,function()return clock end)
local cover
local pic={
	Name="NativeCopyThumbnail",Image="x",IsLoaded=false,IsA=function()return true end,
	Parent={GetAttribute=function()return "pending" end}
}
local imageArea={Parent={},GetDescendants=function()return {pic} end,FindFirstChild=function()return cover and cover.Parent and cover or nil end}
local env={receipt=10,sf=screen,task=taskStub,caseArtTiming=timing,os={clock=function()return clock end},
	frame=function(parent)cover={Parent=parent,Destroy=function(self)self.Parent=nil end};return cover end,
	C=function()return {} end,label=function()return {} end,scale=function()end}
local display=module(cut(hud,"local function revealPictures(","-- Reusable, bounded row pool:").."return revealPictures",env)
local function receipt(id,mode,click)
	env.receipt=id
	timing.dispatched("test"..id,click or clock)
	timing.accepted(id,"test"..id,mode)
end
receipt(10,"skip",clock-.08);display(imageArea,true)
assert(cover and cover.Parent==imageArea and attrs.CaseArtRevealState=="pending" and attrs.CaseArtVeilAtReveal)
assert(attrs.CaseClickToRewardMs==80 and attrs.CaseAckToRewardMs==0)
for i=1,21 do tick() end
assert(attrs.CaseArtRevealState=="pending" and attrs.CaseArtVeilEnd=="timeout" and not cover.Parent)
assert(attrs.CaseSkipVeilMs>=1000 and attrs.CaseSkipVeilMs<=1070)
for i=1,4 do tick() end
pic.IsLoaded=true;tick()
assert(attrs.CaseArtRevealState=="ready" and attrs.CaseArtLoadedAfterRevealMs>=1250)
assert(attrs.CaseArtVeilMs==attrs.CaseSkipVeilMs and attrs.CaseArtVeilEnd=="timeout")
receipt(11,"normal",clock-.10)
timing.opening(11);tick();timing.reel(11)
assert(attrs.CaseClickToOpeningMs==100 and attrs.CaseClickToReelMs==150 and attrs.CaseAckToReelMs==50)
timing.reelEnded(11);tick();timing.ended(11);display(imageArea,true)
assert(attrs.CaseArtRevealState=="ready" and attrs.CaseEndToRewardMs==0 and attrs.CaseReelEndToRewardMs==50 and attrs.CaseArtVeilMs==0)
assert(attrs.CaseArtVeilAtReveal==false and attrs.CaseSkipVeilMs==nil)
pic.IsLoaded=false;receipt(12,"normal");cover=nil
display(imageArea,false)
assert(not cover and attrs.CaseArtPendingAtReveal and attrs.CaseArtVeilAtReveal==false,"batch added a blanket cover or lost its per-row timing")
receipt(13,"skip")
pic.Parent.GetAttribute=function()return "unavailable" end
display(imageArea,true);tick()
assert(attrs.CaseArtRevealState=="unavailable" and attrs.CaseArtReceiptId==13,
	"stale art observer overrode the next receipt")
assert(attrs.CaseArtVeilEnd=="not-needed")
pic.Parent.GetAttribute=function()return "pending" end
receipt(14,"normal");display(imageArea,true)
tick();tick()
display(imageArea,true) -- viewport/layout remount does not restart the 1s budget
for i=1,19 do tick() end
assert(attrs.CaseArtVeilEnd=="timeout" and not cover.Parent and attrs.CaseArtVeilMs<=1080)
receipt(15,"normal",clock-.03)
timing.ended(15);display(nil,true)
assert(attrs.CaseAckToRewardMs==0 and attrs.CaseClickToRewardMs==30 and attrs.CaseArtRevealState=="unavailable")
assert(attrs.CaseArtVeilAtReveal==false and attrs.CaseArtPendingAtReveal==false)
local mSource=cut(hud,"local OpeningMotion=(function()","local RarityBackdrop=(function()")
local function motion(src,signal)
	local closing="return Motion\n\nend)()"
	local stop=assert(src:find(closing,1,true))+#closing-1
	return module(src:sub(1,stop).."\nreturn OpeningMotion",{
		game={GetService=function()return {RenderStepped=signal}end},
	})
end
local function checkMotion(src)
	local m=motion(src)
	for tier=1,7 do
		for _,duration in ipairs({3,8}) do
			local first
			for n=1,20 do
				local frame=m.Sample(tier,n/60,false,duration)
				if math.round(frame.reel*m.ReelTravel(duration)*64)>=1 then first=n/60;break end
			end
			assert(first and first+.10<.3,"a cold reel did not move within the click-to-reel budget")
			local at=function(p)return m.Sample(tier,duration*p,false,duration).reel end
			assert(at(.45)-at(.35) > at(.83)-at(.73),"midpoint braking was lost")
			assert(m.Sample(tier,duration,false,duration).phase=="done" and at(1)==1)
		end
	end
end
checkMotion(mSource)
local delayed=assert(mSource:gsub("local reel=reelDistance%(t,p.lock%)","local reel=reelDistance(t-p.reel,p.lock-p.reel)",1))
local ok,err=pcall(checkMotion,delayed)
assert(not ok and tostring(err):find("cold reel did not move",1,true),"known legacy pre-reel hold passed")
local repeatCtor=module(cut(hud,"local function makeCaseRepeat(","local repeatOpen=makeCaseRepeat").."return makeCaseRepeat",{})
local staged={};local loop=repeatCtor(function(f)staged[#staged+1]=f end)
local times={}
local function work(c,t)
	times[#times+1]=t
	if c.id==1 then
		assert(loop:submit({id=1,clickedAt=32},work))
		assert(loop:submit({id=1,clickedAt=57},work))
	end
	return {id=c.id+1}
end
assert(loop:submit({id=1,clickedAt=21},work));for _,f in ipairs(staged) do f() end
assert(#times==3 and times[1]==21 and times[2]==32 and times[3]==57 and #loop.pressTimes==0)
local activeState="Quantity"
local began,ended,released=false,false,false
local guardedEnds=0
local startEnv={
	batchActions={size=function()return 0 end},
	os={clock=function()return clock end},q3ReopenBlocked=function()return false end,
	active=function(k)return activeState==k end,quantityDraft={tier=1,from=0},index=1,instant=false,
	awaitingModel=function()return false end,openingQuote=function()return {accepted=true}end,
	openInFlight=false,halt=function()end,receipt=41,nextSample=function(n,from,click)
		assert(n==1 and from==0 and click==clock);return true
	end,
	OpeningMotion={Duration=function()return 3 end,Begin=function(opts)
		began=true;opts.callbacks.complete("natural");return {}
	end},
	reduced=function()return false end,openingDuration=8,state="Quantity",
	rebuild=function()activeState="Opening"end,showReward=function()released=true end,sf=screen,
	caseArt={ready=function()error("cold art must not be queried for opening readiness")end},
	caseArtTiming={opening=function(id)assert(id==41)end,ended=function(id)assert(id==41);ended=true end},
	event=function()guardedEnds+=1 end,task={wait=function()error("opening must not wait for artwork")end},
	winner=102,
}
module(cut(hud,"start=function(count,from)","surface.receiptActionsBusy").."return start",startEnv)(1,0)
assert(began and ended and released and startEnv.state=="Reward" and guardedEnds==1)
assert(hud:find('shift~=math.round(5.5*chip) and active("Opening")',1,true),"no actual first reel pixel sample")
assert(hud:find('local pic=caseArt.resultArt(hero,e)',1,true),"no lazy background art")
print("PASS v232_art: paced preloads intact, cold motion never gated, 14 early-moving reels and preserved brake, legacy-hold negative control, actual receipt/repeat metrics, immediate reward, picture-only veil timeout and late thumbnail swap")
