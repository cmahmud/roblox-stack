-- Actual v2.3.1 ranking and persistence sources. All Roblox stores below are strict, local doubles.
local Sources=require("./place_sources")
local function module(path,context)
	local fn=assert(loadstring(Sources[path],path))
	if context then setfenv(fn,setmetatable(context,{__index=getfenv()})) end
	return fn()
end
local ranksPath="ServerScriptService/Services/GlobalRankService"
local services="ServerScriptService/Services/"
local shared="ReplicatedStorage/Shared/"
local function scenario(studio)
	local t=0
	local timers={}
	local function later(d,f) table.insert(timers,{at=t+d,run=f}) end
	local tasks={}
	function tasks.spawn(f)
		local co=coroutine.create(f)
		local function run()
			local ok,dt=coroutine.resume(co);assert(ok,dt)
			if coroutine.status(co)~="dead" then later(dt,run) end
		end
		run()
	end
	function tasks.wait(dt) return coroutine.yield(dt) end
	local function advance(seconds)
		for _=1,math.ceil(seconds/.05) do
			t+=.05
			local now=timers;timers={}
			for _,a in ipairs(now) do if a.at<=t+.0000001 then a.run() else table.insert(timers,a) end end
		end
	end
	local actual,version={},{}
	local calls,storeNames,lists,writes,reads={},{},{},{},{}
	local active={}
	local readBudget,writeBudget=9,9
	local nextWriteFails=false
	local nextDelay=0
	local memOpen=true
	local leases={}
	local memCalls=0
	local nonce=0
	local postCommitDelay=0
	local postCommitStarted=false
	local orderedStarted=false
	local store={}
	function store:GetAsync(key,options)
		assert(not studio and options.UseCache==false)
		local info=version[key]
		table.insert(reads,info and info.Version or false)
		return actual[key],info
	end
	function store:UpdateAsync(key,fn)
		if self.fail then error("durable save outage") end
		local rec=fn(actual[key])
		if rec==nil then return nil end
		local ver={Version="commit:"..tostring(#calls+1),UpdatedTime=math.floor(t*1000)}
		version[key]=ver;actual[key]=rec
		table.insert(calls,{rec=rec,info=ver})
		return rec,ver
	end
	local dss={}
	function dss:GetDataStore(key)
		assert(not studio and key=="ProfileFixture")
		return store
	end
	function dss:GetRequestBudgetForRequestType(kind)
		if kind==1 then return readBudget end
		if kind==2 then return writeBudget end
		return 9
	end
	function dss:GetOrderedDataStore(k)
		assert(not studio)
		table.insert(storeNames,k)
		return {
			GetSortedAsync=function(_,asc,count)
				assert(not asc and count==50);table.insert(lists,k)
				return {GetCurrentPage=function()return {} end}
			end,
			UpdateAsync=function(_,key,transform)
				assert(tonumber(key)>0)
				if nextWriteFails then nextWriteFails=false;error("injected ordered throttle") end
				local wait=nextDelay;nextDelay=0
				if wait>0 then orderedStarted=true;tasks.wait(wait) end
				local value=transform()
				if value~=nil then
					assert(#calls>0)
					table.insert(writes,{key=key,stat=k,value=value,commit=version["u_"..key].Version})
					if postCommitDelay>0 then
						local d=postCommitDelay;postCommitDelay=0;postCommitStarted=true;tasks.wait(d)
					end
				end
				return value
			end,
		}
	end
	local fakeGame={PlaceId=studio and 0 or 123}
	function fakeGame:GetService(n)
		if n=="DataStoreService" then assert(not studio); return dss end
		if n=="MemoryStoreService" then
			assert(not studio)
			return {GetHashMap=function(_,name)
				assert(name=="CC_FinalRank_projection_leases_v1")
				return {UpdateAsync=function(_,key,f,ttl)
					memCalls+=1
					assert(memOpen,"injected MemoryStore transient outage")
					local old=leases[key]
					local value=f(old and old.expires>t and old.value or nil)
					if value~=nil then leases[key]={value=value,expires=t+ttl} end
					return value
				end}
			end}
		end
		if n=="HttpService" then return {JSONEncode=function(_,x)return tostring(#x) end,GenerateGUID=function()
			nonce+=1;return ("token:"..tostring(nonce))
		end} end
		error("unexpected service "..n)
	end
	local fac={new=function(n)
		assert(n=="Folder" or n=="DataStoreGetOptions")
		return {SetAttribute=function()end}
	end}
	local R=module(ranksPath,{game=fakeGame,Instance=fac,task=tasks,
		os={clock=function()return t end,time=function()return 1766200000+math.floor(t) end},
		Enum={DataStoreRequestType={StandardRead=1,OrderedWrite=2,OrderedRead=3,OrderedList=4,GetSortedAsync=5}}})
	local max=9007199254740991
	local stats=R.stats({loaded=true,wallet={balance=17,tickets=9,fraction=999999999},inventory={{value=max,quantity=1,locked=true}},rebirth={count=4}})
	assert(stats.Cash==17 and stats.RAP==max and stats.Tix==9 and stats.Rebirths==4)
	assert(R.stats({loaded=true,wallet={balance=17,tickets=9},inventory={{value=max,quantity=1},{value=1,quantity=1}},rebirth={count=0}})==nil)
	local localTop={}
	for i=1,100 do localTop[i]={name="Player"..i,s={Cash=100-i}} end
	local rows=R.sortLocal(localTop,"Cash")
	assert(#rows==50 and rows[1].uid==1 and rows[50].uid==50)
	local reg={byId={[10]={id="paper",assetId="10",unitValue=1500,name="paper",rarity=1}},highestUnit=1500}
	local ranking
	local P=module(services.."PlayerDataService")
	local A=module(services.."DataStoreAdapter")
	local Protocol=module(shared.."Protocol")
	local deps={Protocol=Protocol,Q3Credits=module("ServerScriptService/Config/Q3Credits"),
		SettingsSchema=module(shared.."SettingsSchema"),UpgradeCatalog=module(shared.."UpgradeCatalog"),
		registry=reg,
		adapter=studio and A.newMemory({budget=9}) or A.newReal({store=store,storeName="ProfileFixture",dataStoreService=dss,updateRequestType=9}),
		isStudio=studio,jobId="test-ranks-A",placeId=studio and 0 or 123,
		clock=function()return 1766200000+math.floor(t) end,sleep=function()end,logger=function()end,
		saveMaxAttempts=1,loadMaxAttempts=1,highestUnit=1500,jsonEncode=function()return "{}" end}
	local pds=P.new(deps)
	ranking=R.start({rep={},isStudio=studio,dataStoreName="ProfileFixture",catalogue=reg.byId,
		getProfile=function(uid) return pds:get(uid) end,players={GetPlayers=function()return {} end}})
	local queued={}
	pds.afterRankCommit=function(uid,key,seq,info,p,released)
		-- This runs only once the store mutation and lock transition have actually applied.
		assert(actual[key] and actual[key].saveSeq==seq and version[key].Version==info.Version)
		if released then assert(actual[key].meta.sessionLock==nil) end
		table.insert(queued,{seq=seq,version=info.Version,released=released})
		assert(ranking.committed(uid,key,seq,info,p,released))
	end
	assert(not ranking.committed(-2,"u_-2",0,{Version="x",UpdatedTime=0},{lockToken="x",lockGen=1},true))
	assert(not ranking.committed(12,"u_12",0,nil,{lockToken="x",lockGen=1},true))
	if studio then
		advance(75)
		assert(#writes==0 and #reads==0 and #storeNames==0 and #queued==0)
		return
	end
	-- Real durable player service, local versioned adapter. No leaderboard publish before the successful commit.
	local p=assert(pds:loadAsync(12))
	assert(#queued==1 and #writes==0 and #storeNames==4)
	advance(1.2);assert(#writes==4 and #reads==1)
	local firstVer=queued[1].version
	p.wallet.balance=19000
	store.fail=true
	assert(not pds:saveAsync(12,{force=true}))
	advance(3);assert(#queued==1 and #writes==4)
	-- Detached final commit retries after budget recovers, even if the matching player never returns.
	store.fail=false
	readBudget=0;writeBudget=0
	p.wallet.fraction=999999999;p.wallet.tickets=7
	p.inventory[10]={quantity=2,value=1500,locked=true,recent=5}
	assert(pds:unloadAndSaveAsync(12))
	assert(pds:get(12)==nil and #queued==2 and queued[2].released and queued[2].version~=firstVer)
	advance(3);assert(#writes==4 and #reads==1)
	readBudget=9;writeBudget=9;nextWriteFails=true
	advance(7)
	assert(nextWriteFails==false and #writes>=7 and #reads>=3)
	local latest={}
	for _,v in ipairs(writes) do latest[v.stat]=v.value end
	assert(latest.CC_FinalRank_v1_Cash==19000 and latest.CC_FinalRank_v1_RAP==3000 and latest.CC_FinalRank_v1_Tix==7)
	local after=#writes
	advance(75);assert(#writes==after and #lists>=8)
	-- A newer commit can revert the value the previously-complete cache knew; do not skip repair
	-- if an earlier projection has already written a newer value but not yet acknowledged.
	local back=assert(pds:loadAsync(12));advance(2)
	back.wallet.balance=19999;assert(pds:saveAsync(12,{force=true}));postCommitDelay=.65
	for _=1,50 do if postCommitStarted then break end;advance(.05) end
	assert(postCommitStarted)
	back.wallet.balance=19000;assert(pds:saveAsync(12,{force=true}));advance(4)
	local latestCash
	for _,v in ipairs(writes) do if v.stat=="CC_FinalRank_v1_Cash" then latestCash=v.value end end
	assert(latestCash==19000,"in-flight rank must not poison older committed cache")
	assert(pds:unloadAndSaveAsync(12));advance(2);after=#writes
	-- Late final version was superseded in a different server; never publish its stale ranking.
	local q=assert(pds:loadAsync(12))
	q.wallet.balance=25000
	assert(pds:unloadAndSaveAsync(12))
	local oldRec=actual.u_12;local oldInfo=version.u_12
	local newer={};for k,v in pairs(oldRec) do newer[k]=v end;newer.saveSeq+=1
	actual.u_12=newer;version.u_12={Version="newer-remote",UpdatedTime=oldInfo.UpdatedTime+1000}
	advance(4);assert(#writes==after)
	-- Failing control: publish before a durable save versus intentionally nonexistent version.
	assert(ranking.committed(20,"u_20",1,{Version="not-stored",UpdatedTime=0},{lockToken="x",lockGen=1},true))
	advance(2)
	assert(not pcall(function()assert(#writes>after,"unconfirmed rank must not publish")end))
	assert(#writes==after)
	-- Two genuine service instances share the global stores, but no process-local queue or lock state.
	local rankB=R.start({rep={},isStudio=false,dataStoreName="ProfileFixture",catalogue=reg.byId,
		getProfile=function()return nil end,players={GetPlayers=function()return {} end}})
	local function pending(which,uid,seq,cash)
		local key="u_"..tostring(uid)
		local fakeLock={lockToken="producer:"..seq,lockGen=seq}
		local rec={saveSeq=seq,wallet={balance=cash,tickets=0},rebirth={count=0},inventory={},meta={}}
		assert(store:UpdateAsync(key,function() return rec end))
		assert(which.committed(uid,key,seq,version[key],fakeLock,true))
	end
	local function cashFor(uid)
		local result={}
		for _,w in ipairs(writes) do
			if w.key==tostring(uid) and w.stat=="CC_FinalRank_v1_Cash" then table.insert(result,w.value) end
		end
		return result
	end
	nextDelay=4;orderedStarted=false
	pending(ranking,30,5,333)
	for _=1,40 do if orderedStarted then break end;advance(.05) end
	assert(orderedStarted and leases["30"] and leases["30"].value~="")
	pending(rankB,30,6,777)
	advance(2)
	assert(#cashFor(30)==0,"second server bypassed an overlapping first-server projection")
	advance(10)
	local ordered=cashFor(30);assert(#ordered==2 and ordered[1]==333 and ordered[2]==777,"older projection replaced a newer global score")
	-- MemoryStore failure never bypasses serialization. A recovered lease service retries without a join.
	memOpen=false
	pending(ranking,31,1,950);advance(3)
	assert(#cashFor(31)==0)
	memOpen=true;advance(8);assert(cashFor(31)[1]==950)
	-- TTL expiry: the old platform call hasn't run its transform yet. After newer owner acquires a
	-- fresh lease, the old callback must refuse its write, and a late release cannot clear the new lease.
	nextDelay=85;orderedStarted=false
	pending(ranking,32,1,100)
	for _=1,40 do if orderedStarted then break end;advance(.05) end
	assert(orderedStarted)
	local priorLease=leases["32"].value
	advance(74)
	postCommitDelay=16
	pending(rankB,32,2,995)
	advance(12)
	local cash=cashFor(32)
	assert(#cash==1 and cash[1]==995)
	assert(leases["32"].value~="" and leases["32"].value~=priorLease,"late release erased successor's lease")
	advance(12)
	assert(#cashFor(32)==1)
end
scenario(true);scenario(false)
print("PASS durable save ordering, detached retries, MemoryStore recovery, interleaved two-server lease, TTL/late callback and owner-checked release, max-safe RAP/Tix and Studio isolation")

