-- Global rankings are a projection of verified player profiles, never an authority on balances.
local Ranks = {}
local STATS = {"Cash", "RAP", "Rebirths", "Tix"}
local LIMIT = 9007199254740991
local PREFIX = "CC_FinalRank_v1_"
local function whole(v)
	return type(v) == "number" and v >= 0 and v <= LIMIT and v % 1 == 0
end
function Ranks.stats(p)
	if not (p and p.loaded and p.wallet and p.rebirth and p.inventory) then return nil end
	local cash, rebirth, tickets = p.wallet.balance, p.rebirth.count, p.wallet.tickets
	if not (whole(cash) and whole(rebirth) and whole(tickets)) then return nil end
	-- The authoritative wallet holds whole Tix and a separate billionths remainder. Never sum them in a double.
	local rap = 0
	for _, row in pairs(p.inventory) do
		local v, q = row.value, row.quantity
		if not whole(v) or not whole(q) or (v > 0 and q > math.floor((LIMIT-rap) / v)) then return nil end
		local amount = v*q
		if not whole(amount) or amount > LIMIT-rap then return nil end
		rap += amount -- includes locked and equipped stacks, identical to overhead VALUE
	end
	return {Cash=cash, RAP=rap, Rebirths=rebirth, Tix=tickets}
end
function Ranks.validUser(uid)
	return whole(uid) and uid > 0
end
function Ranks.sortLocal(entries, stat)
	local rows = {}
	for uid, entry in pairs(entries) do
		if entry.s and entry.s[stat] then
			table.insert(rows,{uid=uid, username=entry.name, value=entry.s[stat]})
		end
	end
	table.sort(rows,function(a,b) return a.value > b.value or (a.value == b.value and a.uid < b.uid) end)
	while #rows > 50 do table.remove(rows) end
	return rows
end
-- Independent of Studio and the UI so the actual writer can also be regression tested.
function Ranks.flush(uid, values, sent, put, budget)
	if not Ranks.validUser(uid) or not values then return 0 end
	local writes=0
	for _,stat in ipairs(STATS) do
		local n=values[stat]
		if whole(n) and sent[stat] ~= n and budget() then
			if not put(stat,tostring(uid),n) then break end
			sent[stat]=n
			writes+=1
		end
	end
	return writes
end
function Ranks.start(ctx)
	local remoteFolder=Instance.new("Folder")
	remoteFolder.Name="CCGlobalRanks"
	remoteFolder.Parent=ctx.rep
	local clock=os.clock
	local simulate=ctx.isStudio or game.PlaceId==0
	local localProfiles={}
	local known={} -- username cache, bounded and refreshed
	local stores={}
	local nextList={}
	local last={}
	local cloud=not simulate
	local dss = nil
	if cloud then dss=game:GetService("DataStoreService") end
	local http=game:GetService("HttpService")
	local nextNames=0
	local nameTokens=0
	local namePeriod=-100
	for i,s in ipairs(STATS) do
		if cloud then stores[s]=dss:GetOrderedDataStore(PREFIX..s) end
		nextList[s]=clock()+(i-1)*3
		remoteFolder:SetAttribute(s.."State","Loading")
	end
	local function budget(enum)
		local ok,n=pcall(function() return dss:GetRequestBudgetForRequestType(enum) end)
		return ok and type(n)=="number" and n or 0
	end
	local function budgetWrite()
		return budget(Enum.DataStoreRequestType.OrderedRead)>0 and budget(Enum.DataStoreRequestType.OrderedWrite)>0
	end
	local function send(stat,rows,state)
		-- Preserve exact large number text across Roblox JSON serialization. Headshots are native URIs on each client.
		local data={}
		for i,row in ipairs(rows) do
			local k=known[row.uid]
			data[i]={id=tostring(row.uid),n=row.username or (k and k.name) or ("Player #"..tostring(row.uid)),v=string.format("%.0f",row.value)}
		end
		local json=http:JSONEncode(data)
		if last[stat]~=json then
			last[stat]=json
			remoteFolder:SetAttribute(stat,json)
		end
		remoteFolder:SetAttribute(stat.."State",state)
	end
	local function allowed(uid,e,release)
		local p=e.profile
		if not p or not p.loaded or p.loadFailed or p.lockLost or p.readOnly or type(p.lockToken)~="string"
			or p.lockToken~=e.token or p.lockGen~=e.gen or (p.lockExpiresAt or 0)<=os.time() then return false end
		local current=ctx.getProfile(uid)
		if release then
			return e.finalizing==release and release.active and clock()<release.deadline and (not current or current==p)
		end
		return not e.finalizing and not p.unloading and current==p
	end
	local function flushEntry(uid,e,release)
		if not cloud or e.writing or not Ranks.validUser(uid) or not allowed(uid,e,release) then return end
		e.writing=true
		local function put(stat,key,n)
			if not allowed(uid,e,release) then return false end
			-- The callback rechecks cancellation and profile identity even if the engine retries after a contention.
			local ok,written=pcall(function()
				return stores[stat]:UpdateAsync(key,function()
					return allowed(uid,e,release) and n or nil
				end)
			end)
			return ok and written==n
		end
		local ok,err=pcall(Ranks.flush,uid,e.s,e.sent,put,budgetWrite)
		e.writing=false
		if not ok then warn("[Case Clicker] leaderboard write deferred:",err) end
	end
	local lastWriter=0
	local function serviceWrites()
		if not cloud or not budgetWrite() then return end
		local ids={}
		for uid,e in pairs(localProfiles) do
			if e.s and not e.writing and not e.finalizing and (e.retryAt or 0)<=clock() then
				for _,stat in ipairs(STATS) do
					if e.s[stat]~=e.sent[stat] then table.insert(ids,uid); break end
				end
			end
		end
		table.sort(ids)
		if #ids==0 then return end
		local start=1
		for i,uid in ipairs(ids) do if uid>lastWriter then start=i; break end end
		for j=0,math.min(3,#ids)-1 do
			local uid=ids[(start+j-1)%#ids+1]
			local e=localProfiles[uid]
			if e then e.retryAt=clock()+12; flushEntry(uid,e) end
			lastWriter=uid
			if not budgetWrite() then break end
		end
	end
	local function refreshPlayers()
		local now=clock()
		local seen={}
		for _,plr in ipairs(ctx.players:GetPlayers()) do
			local uid=plr.UserId
			seen[uid]=true
			local p=ctx.getProfile(uid)
			if p and p.loaded and (simulate or Ranks.validUser(uid)) then
				local e=localProfiles[uid]
				if not e or e.profile~=p then e={sent={},name=plr.Name,nextAt=0,profile=p,token=p.lockToken,gen=p.lockGen};localProfiles[uid]=e end
				if not e.finalizing and now>=e.nextAt then
					e.nextAt=now+(simulate and 5 or 60)
					e.s=Ranks.stats(p)
					-- Writes are serviced below, serially, rather than spawning four requests per player.
				end
				known[uid]={name=plr.Name,untilAt=now+1800}
			end
		end
		if simulate then for uid in pairs(localProfiles) do if not seen[uid] then localProfiles[uid]=nil end end end
	end
	local function names(rows)
		local now=clock()
		if now<nextNames then return end
		if now-namePeriod>=60 then namePeriod=now;nameTokens=200 end
		local ids={}
		for _,row in ipairs(rows) do
			local seen=known[row.uid]
			if not seen or seen.untilAt<now then
				if #ids>=nameTokens then break end
				table.insert(ids,row.uid)
			end
		end
		if #ids==0 then return end
		nameTokens-=#ids
		local ok,infos=pcall(function() return game:GetService("UserService"):GetUserInfosByUserIdsAsync(ids) end)
		if not ok then nextNames=now+60; return end
		for _,v in ipairs(infos) do
			if Ranks.validUser(v.Id) and type(v.Username)=="string" then
				known[v.Id]={name=v.Username,untilAt=now+1800}
			end
		end
	end
	local function refresh(stat)
		local now=clock()
		nextList[stat]=now+(simulate and 5 or 61)
		if simulate then
			send(stat,Ranks.sortLocal(localProfiles,stat),"Studio session")
			return
		end
		-- OrderedList reports zero for this budget on some engine versions. The legacy bucket, when reported,
		-- is checked as well. A conservative independent cadence is four calls per >=61 s against a base of five.
		local canMeasure,available=pcall(function() return dss:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.GetSortedAsync) end)
		if budget(Enum.DataStoreRequestType.OrderedList)<1 and canMeasure and available<=0 then
			-- The legacy meter is still usable on engines exposing the deprecated buckets.
			remoteFolder:SetAttribute(stat.."State","Awaiting refresh")
			return
		end
		local ok,page=pcall(function() return stores[stat]:GetSortedAsync(false,50):GetCurrentPage() end)
		if not ok then
			nextList[stat]=now+120
			remoteFolder:SetAttribute(stat.."State","Refresh delayed")
			return
		end
		local rows={}
		for _,v in ipairs(page) do
			local uid=tonumber(v.key)
			if Ranks.validUser(uid) and whole(v.value) then table.insert(rows,{uid=uid,value=v.value}) end
		end
		names(rows)
		send(stat,rows,"Global")
	end
	local function tick()
		refreshPlayers()
		serviceWrites()
		for _,s in ipairs(STATS) do if clock()>=nextList[s] then refresh(s) end end
		local now=clock()
		for uid,entry in pairs(known) do if entry.untilAt<now-60 then known[uid]=nil end end
	end
	task.spawn(function()
		while remoteFolder.Parent do
			local ok,err=pcall(tick)
			if not ok then warn("[Case Clicker] rankings delayed:",err) end
			task.wait(2)
		end
	end)
	return function(uid,p)
		if not cloud or not Ranks.validUser(uid) or not p or not p.loaded or p.readOnly or p.lockLost then return end
		local current=ctx.getProfile(uid)
		if current and current~=p then return end
		local e=localProfiles[uid]
		if not e or e.profile~=p then
			e={sent={},profile=p,token=p.lockToken,gen=p.lockGen}
			localProfiles[uid]=e
		end
		if e.finalizing then
			-- A concurrent shutdown and removal can request the same release; neither should pass the writer.
			while e.finalizing.active and clock()<e.finalizing.deadline do task.wait(.05) end
			return
		end
		local data=Ranks.stats(p)
		if not data then return end
		local function synced()
			for _,stat in ipairs(STATS) do if e.sent[stat]~=data[stat] then return false end end
			return true
		end
		local release={active=true,deadline=clock()+2}
		e.finalizing=release
		local done=false
		-- Bound waiting for rankings, NOT the critical profile save. Long-running platform updates
		-- recheck the same token inside their retryable transform and may not launch any later writes.
		task.spawn(function()
			while allowed(uid,e,release) do
				if not e.writing then
					e.s=data
					if synced() then break end
					if budgetWrite() then flushEntry(uid,e,release) end
					if synced() then break end
				end
				task.wait(.10)
			end
			done=true
		end)
		while not done and clock()<release.deadline do task.wait(.05) end
		release.active=false
		if not synced() then warn("[Case Clicker] final rankings deferred until next eligible session:",uid) end
		if localProfiles[uid]==e then localProfiles[uid]=nil end
	end
end
return Ranks

