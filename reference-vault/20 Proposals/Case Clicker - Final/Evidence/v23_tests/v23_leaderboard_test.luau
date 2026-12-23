-- Regression against the exact two sources extracted from the built place, no network or Studio profile access.
local sources=require("./place_sources")
local ranks=assert(loadstring(sources["ServerScriptService/Services/GlobalRankService"]))()
assert(loadstring(sources["StarterPlayer/StarterPlayerScripts/GlobalRankFaces"]))
local max=9007199254740991
local function profile()
	return {loaded=true,wallet={balance=10000,tickets=8,fraction=999999999},rebirth={count=3},inventory={
		a={value=5000,quantity=2}, b={value=4000,quantity=3,locked=true,equipped=true},
	}}
end
local p=profile()
local s=ranks.stats(p)
assert(s.Cash==10000 and s.RAP==22000 and s.Tix==8 and s.Rebirths==3)
p.inventory={a={value=max,quantity=1}};assert(ranks.stats(p).RAP==max)
p.inventory.b={value=1,quantity=1};assert(ranks.stats(p)==nil)
p.inventory={a={value=123456789,quantity=math.floor(max/123456789)+1}};assert(ranks.stats(p)==nil)
p=profile();p.loaded=false;assert(ranks.stats(p)==nil)
p=profile();p.wallet.tickets=7.8;assert(ranks.stats(p)==nil)
p=profile();p.wallet.tickets=0;p.wallet.fraction=999999999;assert(ranks.stats(p).Tix==0)
local writes={};local sent={}
local function put(k,id,val) table.insert(writes,{k,id,val});return true end
local function yes() return true end
local function no() return false end
assert(ranks.flush(-1,s,sent,put,yes)==0)
assert(ranks.flush(0,s,sent,put,yes)==0)
assert(ranks.flush(12,s,sent,put,no)==0)
assert(#writes==0)
assert(ranks.flush(12,s,sent,no,yes)==0 and next(sent)==nil)
assert(ranks.flush(12,s,sent,put,yes)==4 and #writes==4 and writes[1][2]=="12")
assert(ranks.flush(12,s,sent,put,yes)==0 and #writes==4)
s.RAP=42;assert(ranks.flush(12,s,sent,put,yes)==1 and writes[5][1]=="RAP" and writes[5][3]==42)
local people={}
for i=1,100 do people[i]={s={Cash=100-i},name="Player"..i} end
local top=ranks.sortLocal(people,"Cash")
assert(#top==50 and top[1].uid==1 and top[50].uid==50)
local bad=pcall(function() assert(ranks.flush(-3,s,{},put,yes)==4) end)
assert(not bad,"negative user mutation control should fail")
print("PASS leaderboard mapping, whole and fractional Tix, locked/equipped RAP, max-safe and overflow, negative IDs, no budget/failed-operation retry, write coalescence, top 50, failing control")

-- Exercise the actual server entry point in a service harness (not network proof).
local function runtime(studio)
	local now=0;local denyUntil=-1;local delayNext=0;local delayStarted=false
	local queue={};local created,putCalls,reads,lookups={},{},{},{}
	local active={[12]=profile()}
	local members={{UserId=12,Name="RealOwner"},{UserId=-2,Name="StudioSynthetic"}}
	active[-2]=profile()
	active[12].lockToken="serverA";active[12].lockGen=1;active[12].lockExpiresAt=999999
	local repl={};local folders={}
	local dss={}
	local function putLater(sec,fun)
		table.insert(queue,{when=now+sec,fn=fun})
	end
	local tasks={}
	function tasks.spawn(fn,...)
		local args={...}
		local co=coroutine.create(function() fn(table.unpack(args)) end)
		local function resumeCo()
			local ok,delay=coroutine.resume(co);assert(ok,delay)
			if coroutine.status(co)~="dead" then putLater(delay,resumeCo) end
		end
		resumeCo()
	end
	function tasks.wait(delta) return coroutine.yield(delta) end
	function dss:GetOrderedDataStore(key)
		table.insert(created,key)
		return {UpdateAsync=function(_,id,transform)
			local delay=delayNext;delayNext=0
			if delay>0 then delayStarted=true;tasks.wait(delay) end
			local value=transform()
			if value~=nil then assert(tonumber(id)>0);table.insert(putCalls,{key,id,value}) end
			return value
		end,
		GetSortedAsync=function(_,asc,count)
			assert(not asc and count==50);table.insert(reads,key)
			return {GetCurrentPage=function() return {{key="12",value=22000},{key="22",value=1500}} end}
		end}
	end
	function dss:GetRequestBudgetForRequestType(_) return now<denyUntil and 0 or 9 end
	local fakeGame={PlaceId=studio and 0 or 1234}
	function fakeGame:GetService(name)
		if name=="DataStoreService" then assert(not studio);return dss end
		if name=="HttpService" then return {JSONEncode=function(_,arr) return tostring(#arr).." results" end} end
		if name=="UserService" then return {GetUserInfosByUserIdsAsync=function(_,uids)
			table.insert(lookups,#uids);return {{Id=22,Username="OffServer"}}
		end} end
		error("unexpected "..name)
	end
	local fac={new=function(cls)
		assert(cls=="Folder")
		local instance={attrs={}}
		function instance:SetAttribute(k,v) self.attrs[k]=v end
		table.insert(folders,instance);return instance
	end}
	local fn=assert(loadstring(sources["ServerScriptService/Services/GlobalRankService"]))
	setfenv(fn,setmetatable({os={clock=function() return now end,time=function() return math.floor(now) end},task=tasks,game=fakeGame,Instance=fac,
		Enum={DataStoreRequestType={OrderedRead=4,OrderedWrite=1,OrderedList=2,GetSortedAsync=3}}},{__index=getfenv()}))
	local ranksService=fn()
	local stop=ranksService.start({rep=repl,isStudio=studio,players={GetPlayers=function() return members end},getProfile=function(uid)return active[uid] end})
	local function advance(seconds)
		for tick=1,math.ceil(seconds/.05) do now+=.05;local old=queue;queue={}
			for _,j in ipairs(old) do if j.when<=now+.00000001 then j.fn() else table.insert(queue,j) end end
		end
	end
	advance(65)
	local folder=folders[1];assert(folder and folder.Parent==repl)
	if studio then assert(#created==0 and #putCalls==0 and #reads==0 and #lookups==0)
	else
		assert(#created==4 and #putCalls==4 and #reads>=4 and #reads<=6 and #lookups==1)
		for _,v in ipairs(putCalls) do assert(v[2]=="12") end
	end
	for _,k in ipairs({"Cash","RAP","Rebirths","Tix"}) do
		assert(folder.attrs[k]=="2 results")
		assert(folder.attrs[k.."State"]==(studio and "Studio session" or "Global"))
	end
	stop(-2,active[-2])
	if studio then stop(12,active[12]);assert(#putCalls==0);return end
	local p=active[12]
	-- Periodic update is in flight when a changed, newer final snapshot departs through BindToClose/PlayerRemoving.
	p.wallet.balance=11900;delayNext=.80
	for _=1,1500 do if delayStarted then break end;advance(.05) end
	assert(delayStarted,"no overlapping rank write exercised")
	p.wallet.balance=11999;active[12]=nil -- unloading detaches before saveAsync
	local finalComplete=false
	tasks.spawn(function() stop(12,p);finalComplete=true end)
	advance(2.2)
	assert(finalComplete)
	assert(putCalls[#putCalls][1]=="CC_FinalRank_v1_Cash" and putCalls[#putCalls][3]==11999)
	-- Transient budget exhaustion recovers BEFORE releasing the same profile, even with no prior periodic sample.
	local arriving=profile();arriving.lockToken="serverA";arriving.lockGen=3;arriving.lockExpiresAt=999999
	denyUntil=now+.3;local count=#putCalls;local done=false
	tasks.spawn(function() stop(33,arriving);done=true end)
	advance(1)
	assert(done and #putCalls==count+4 and putCalls[count+1][2]=="33")
	-- If a newer session acquires the uid before a delayed transform can run, neither it nor later writes may touch it.
	delayNext=.7
	local old=profile();old.lockToken="old";old.lockGen=1;old.lockExpiresAt=999999
	local fresh=profile();fresh.lockToken="new";fresh.lockGen=2;fresh.lockExpiresAt=999999
	active[55]=old;count=#putCalls
	tasks.spawn(function() stop(55,old) end);advance(.15);active[55]=fresh;advance(2)
	assert(#putCalls==count)
	-- A durable save must not be held indefinitely waiting for projection budget.
	count=#putCalls;denyUntil=now+99;done=false
	tasks.spawn(function() stop(44,arriving);done=true end);advance(2.15)
	assert(done and #putCalls==count)
	denyUntil=-1;advance(1);assert(#putCalls==count)

end
runtime(true); runtime(false)
print("PASS actual service startup/ticks: isolated Studio, four ordered stores, top-50 descending page size, coalesced writes, native account names, offline user lookup, no negative-ID writes, leave cleanup")

