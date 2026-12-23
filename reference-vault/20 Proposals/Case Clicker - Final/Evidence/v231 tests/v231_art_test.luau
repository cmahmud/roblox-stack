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
local attrs={CaseArtReceiptId=10,CaseArtRevealMode="skip",CaseArtRevealState="pending"}
local cover
local s={GetAttribute=function(_,k)return attrs[k] end,SetAttribute=function(_,k,v)attrs[k]=v end}
local pic={Name="NativeCopyThumbnail",Image="x",IsLoaded=false,IsA=function()return true end,Parent={GetAttribute=function()return "pending" end}}
local host={Parent={},FindFirstChild=function()return nil end}
local panel={Parent=host,GetDescendants=function()return {pic} end}
local env={receipt=10,sf=s,task=taskStub,caseThumbWarm=warm,os={clock=function()return clock end},
	edge=function(parent)cover={Parent=parent,Destroy=function(self)self.Parent=nil end};return cover end,
	C=function()return {} end,readout=function()return {} end,Enum={Font={SourceSansSemibold="font"}}}
local display=module(cut(hud,"local function revealPictures(","-- Reusable, bounded row pool:").."return revealPictures",env)
display(host,panel,0,0,100,100,nil)
assert(cover and cover.Parent and attrs.CaseArtRevealState=="pending")
tick();tick();tick();pic.IsLoaded=true;tick()
assert(attrs.CaseArtRevealState=="ready" and attrs.CaseSkipVeilMs==200 and not cover.Parent)
attrs.CaseArtRevealState="pending";warm.veilStarted=nil;attrs.CaseSkipVeilMs=nil
display(host,panel,0,0,100,100,nil)
assert(attrs.CaseArtRevealState=="ready" and attrs.CaseSkipVeilMs==0,"warm Skip should report no veil")
attrs.CaseArtRevealState="pending";warm.veilStarted=nil;attrs.CaseSkipVeilMs=nil
pic.IsLoaded=false;pic.Parent.GetAttribute=function()return "unavailable" end
display(host,panel,0,0,100,100,nil);assert(attrs.CaseArtRevealState=="unavailable","failed media reported ready")
assert(hud:find('local pic=caseArt.resultArt(hero,e)',1,true))
assert(hud:find('while active("Opening") and receipt==id and not caseArt.ready()',1,true))
print("PASS v231_art: eligible unique picker hints, cancel/throttle, winner precedence, bounded cleanup, real IsLoaded measurement and missing-media disclosure")
