-- Evidence/rc2a_bootstrap_test.luau
-- Drives the ACTUAL ServerScriptService/Services/Bootstrap script source
-- extracted from Case Clicker - Final.rbxlx against a fake player, fake remotes,
-- fake RunService.Heartbeat, and deterministic virtual clock.
local Sources = require("./place_sources")

local function makeSignal()
	local listeners = {}
	return {
		Connect = function(_, fn)
			listeners[#listeners + 1] = fn
			return {
				Disconnect = function()
					for i, f in ipairs(listeners) do
						if f == fn then
							table.remove(listeners, i)
							break
						end
					end
				end,
			}
		end,
		Fire = function(_, ...)
			for _, fn in ipairs(table.clone(listeners)) do
				fn(...)
			end
		end,
	}
end

local function makeFakeInstance(className, name)
	local children = {}
	local inst
	inst = {
		ClassName = className,
		Name = name or className,
		Parent = nil,
		OnServerEvent = (className == "RemoteEvent") and makeSignal() or nil,
		OnServerInvoke = nil,
		_fired = (className == "RemoteEvent") and {} or nil,
		FindFirstChild = function(_, childName)
			return children[childName]
		end,
		WaitForChild = function(_, childName)
			return assert(children[childName], "Missing child " .. tostring(childName) .. " under " .. tostring(inst.Name))
		end,
		FireClient = function(_, player, payload)
			inst._fired[#inst._fired + 1] = { player = player, payload = payload }
		end,
	}
	return setmetatable(inst, {
		__index = function(t, k)
			local c = rawget(t, "_children") and rawget(t, "_children")[k]
			return c
		end,
		__newindex = function(t, k, v)
			if k == "Parent" then
				local old = rawget(t, "Parent")
				if old and old._children then
					old._children[t.Name] = nil
				end
				rawset(t, "Parent", v)
				if v then
					if not v._children then v._children = {} end
					v._children[t.Name] = t
				end
			else
				rawset(t, k, v)
			end
		end,
	})
end

-- Helper to attach a child tree with matching path keys for fake require().
local function makeNode(name, path)
	local node = {
		Name = name,
		_path = path,
		_children = {},
	}
	function node:FindFirstChild(childName)
		return self._children[childName]
	end
	function node:WaitForChild(childName)
		return assert(self._children[childName], "Missing node " .. tostring(childName) .. " in " .. tostring(self._path))
	end
	return setmetatable(node, {
		__index = function(t, k)
			return t._children[k]
		end,
	})
end

local function ensureNodePath(root, fullPath)
	local cur = root
	local acc = root.Name
	for seg in string.gmatch(fullPath, "[^/]+") do
		acc = (acc == "" and seg) or (acc .. "/" .. seg)
		if not cur._children[seg] then
			cur._children[seg] = makeNode(seg, acc)
		end
		cur = cur._children[seg]
	end
	return cur
end

local function buildHarness(mode)
	mode=mode or {}
	local now=mode.initialTime or 10.0
	local dsTouches=0
	local backing=mode.backing or {}
	local sidecarFail=mode.failSidecar or false
	local sidecarDelay=0
	local lookups,nonces=0,0
	local attributes = {}
	local playersList = {}
	local heartbeat = makeSignal()
	local playerAdded = makeSignal()
	local playerRemoving = makeSignal()

	local rs = makeNode("ReplicatedStorage", "ReplicatedStorage")
	rs.Name = "ReplicatedStorage"
	rs._path = ""
	function rs:GetAttribute(k) return attributes[k] end
	function rs:SetAttribute(k, v) attributes[k] = v end

	local sss = makeNode("ServerScriptService", "ServerScriptService")
	sss.Name = "ServerScriptService"
	sss._path = ""

	-- Register all extracted non-Bootstrap module paths into fake tree.
	for path in pairs(Sources) do
		if path:sub(1, 18) == "ReplicatedStorage/" then
			ensureNodePath(rs, path:sub(19))
		elseif path:sub(1, 20) == "ServerScriptService/" then
			ensureNodePath(sss, path:sub(21))
		end
	end

	-- Fix _path on children to match Sources keys.
	local function fixPaths(node, prefix)
		for name, child in pairs(node._children) do
			local p = prefix .. "/" .. name
			child._path = p
			child.Parent = node
			fixPaths(child, p)
		end
	end
	fixPaths(rs, "ReplicatedStorage")
	fixPaths(sss, "ServerScriptService")

	local loadedCache = {}
	local bootNode = sss._children.Services._children.Bootstrap
	bootNode.Parent = sss._children.Services
	local fakeEnv
	local function fakeRequire(node)
		local p = assert(node and node._path, "fakeRequire expected fake node")
		if loadedCache[p] ~= nil then return loadedCache[p] end
		local src = assert(Sources[p], "Missing extracted source for " .. p)
		local fn, err = loadstring(src, "=" .. p)
		assert(fn, "Compile error in " .. p .. ": " .. tostring(err))
		local modEnv = setmetatable({ script = node }, { __index = fakeEnv })
		setfenv(fn, modEnv)
		local res = fn()
		loadedCache[p] = res
		return res
	end

	local fakePlayers = {
		PlayerAdded = playerAdded,
		PlayerRemoving = playerRemoving,
		GetPlayers = function() return playersList end,
        GetPlayerByUserId = function(_, id)
            for _, p in ipairs(playersList) do if p.UserId==id then return p end end
        end,
	}
	local fakeRunService = {
		Heartbeat = heartbeat,
		IsStudio = function() return not mode.hosted end,
	}
	local fakeGame = {
        GameId=mode.gameId or 10791834547, PlaceId=mode.placeId or 119592737653995,
        CreatorType=mode.creatorType or Enum.CreatorType.User, CreatorId=mode.creatorId or 876031042,
        PrivateServerOwnerId=mode.vip or 0, PrivateServerId=mode.server or "",
        JobId=mode.jobId or "headless-test",
		GetService = function(_, name)
			if name == "HttpService" then
                return {GenerateGUID=function() nonces+=1;return (mode.jobId or "headless-test").."-nonce-"..nonces end,JSONEncode=function() return "{}" end}
            end
            if name == "DataStoreService" then
                dsTouches += 1
                return {GetDataStore=function(_,name)
                    local byName=backing[name] or {};backing[name]=byName
                    return {
                        GetAsync=function(_,k) return byName[k] end,
                        SetAsync=function(_,k,v) byName[k]=v end,
                        UpdateAsync=function(_,k,fn)
                            if name=="CCLaunchAdminGrantsV1" then
                                if sidecarDelay>0 then now+=sidecarDelay;sidecarDelay=0 end
                                if sidecarFail then error("fixture DataStore unavailable") end
                            end
                            local nextValue=fn(byName[k])
                            if nextValue~=nil then byName[k]=nextValue end
                            return nextValue
                        end,
                    }
                end}
            end
            if name == "PolicyService" then return {GetPolicyInfoForPlayerAsync=function() return {ArePaidRandomItemsRestricted=false} end} end
            if name=="MarketplaceService" then
                return {
                    PromptProductPurchaseFinished=makeSignal(),
                    UserOwnsGamePassAsync=function(_,uid,id)
                        lookups+=1
                        return mode.owns and mode.owns[uid] and mode.owns[uid][id]==true or false
                    end,
                }
            end
            if name=="TextService" then
                return {FilterStringAsync=function(_,s) return {GetNonChatStringForBroadcastAsync=function() return s end} end}
            end
            if name == "Players" then return fakePlayers end
			if name == "ReplicatedStorage" then return rs end
			if name == "ServerScriptService" then return sss end
			if name == "RunService" then return fakeRunService end
			error("Unexpected GetService: " .. tostring(name))
		end,
	}
	local fakeInstance = {
		new = function(cls)
			return makeFakeInstance(cls, cls)
		end,
	}
	local fakeOs = setmetatable({
		clock = function() return now end,
        time = function() return 1760000000+math.floor(now) end,
	}, { __index = os })
	local timers = {}
	local fakeTask = {
		spawn = function(fn, ...) return fn(...) end,
		defer = function(fn, ...) return fn(...) end,
		delay = function(sec, fn)
			timers[#timers + 1] = { at = now + (sec or 0), fn = fn, done = false }
		end,
	}

	fakeEnv = setmetatable({
		script = bootNode,
		game = fakeGame,
		require = fakeRequire,
		Instance = fakeInstance,
		os = fakeOs,
		task = fakeTask,
	}, { __index = getfenv() })

	local bootSrc = assert(Sources["ServerScriptService/Services/Bootstrap"], "Missing Bootstrap source")
	local bootFn, bootErr = loadstring(bootSrc, "=ServerScriptService/Services/Bootstrap")
	assert(bootFn, "Compile error in Bootstrap: " .. tostring(bootErr))
	setfenv(bootFn, fakeEnv)
	bootFn()

	local remotes = assert(rs._children["Remotes"], "Bootstrap must create ReplicatedStorage/Remotes")
	local function getRemote(name)
		return assert(remotes._children[name], "Missing remote " .. name)
	end

	return {
		rs = rs,
		dsTouches = function() return dsTouches end,
        setFailSidecar=function(b) sidecarFail=b end,
        delaySidecar=function(dt) sidecarDelay=dt end,
        ownershipCalls=function() return lookups end,
		attributes = attributes,
		playersList = playersList,
		playerAdded = playerAdded,
		playerRemoving = playerRemoving,
		heartbeat = heartbeat,
		getRemote = getRemote,
		now = function() return now end,
		jumpClock = function(dt) now+=dt end,
		advance = function(dt)
			now += dt
			local due = {}
			for i = #timers, 1, -1 do
				local t = timers[i]
				if not t.done and t.at <= now + 1e-9 then
					t.done = true
					due[#due + 1] = t.fn
					table.remove(timers, i)
				end
			end
			for _, fn in ipairs(due) do fn() end
			heartbeat:Fire(dt)
		end,
		joinPlayer = function(userId)
			local p=makeFakeInstance("Player","Player"..tostring(userId))
            p.UserId=userId;p.Parent=fakePlayers
            p.FindFirstChild=function(self,n) return self._children and self._children[n] end
			local gui=makeFakeInstance("PlayerGui","PlayerGui")
            p.gui=gui
            gui.FindFirstChild=function(self,n) return self._children and self._children[n] end
            p.SetAttribute=function(self,k,v) self[k]=v end
            p.GetAttribute=function(self,k) return self[k] end
            p.WaitForChild=function(self,name) assert(name=="PlayerGui");return self.gui end
            p.Kick=function(self,msg) self.kicked=msg end
            playersList[#playersList + 1] = p
			playerAdded:Fire(p)
			return p
		end,
		leavePlayer = function(p)
			for i, pl in ipairs(playersList) do
				if pl == p then
					table.remove(playersList, i)
					break
				end
			end
			p.Parent = nil
			playerRemoving:Fire(p)
		end,
		deltaEvents = function()
			return getRemote("StateDelta")._fired
		end,
		snapshotEvents = function()
			assert(remotes._children["StateSnapshot"] == nil, "Obsolete StateSnapshot remote must not exist")
			return {}
		end,
		clearFired = function()
			table.clear(getRemote("StateDelta")._fired)
		end,
	}
end



local aID,bID,cID=876031042,555,556
local shared={}
local h=buildHarness({hosted=true,backing=shared,owns={[cID]={ [2129963654]=true }}})
local owner=h.joinPlayer(aID)
local target=h.joinPlayer(bID)
local purchaser=h.joinPlayer(cID)
assert(not owner.kicked and not target.kicked and h.dsTouches()==3)
local admin=assert(owner:FindFirstChild("CCOwnerAdmin"))
owner.gui=makeFakeInstance("PlayerGui","RespawnedPlayerGui")
assert(owner:FindFirstChild("CCOwnerAdmin")==admin and admin.Parent==owner)
assert(not owner.gui:FindFirstChild("CCOwnerAdmin"))

assert(not target:FindFirstChild("CCOwnerAdmin"))
assert(not owner.gui:FindFirstChild("CCPrivateOwnerQAEntry") and not owner.gui:FindFirstChild("CCPrivateOwnerQA"))
assert(not admin.OnServerInvoke(target,"list"))
local function adminCall(...)
    h.advance(.2);return admin.OnServerInvoke(owner,...)
end
local function prepare(id,key,value,minutes)
    local ok,review=adminCall("prepare",id,key,value,type(minutes)=="number" and string.format("%.0f",minutes) or minutes)
    assert(ok,review)
    return review
end
local function commit(preview)
    local ok,result=adminCall("commit",preview.token)
    assert(ok,result)
end
local function read(id)
    local ok,result=adminCall("read",id)
    assert(ok,result);return result
end
local function change(id,key,value,minutes)
    commit(prepare(id,key,value,minutes))
end
local function latest()
    return assert(h.deltaEvents()[#h.deltaEvents()])
end
local function assertDelta(to,key,value)
    local e=latest()
    assert(e.player==to and e.payload.msgType=="delta" and e.payload[key]==value)
    assert(e.payload.lastReceipt==nil and e.payload.inventory==nil)
    return e.payload
end
local function hasNotice(to,expected,minutes)
    local x=0
    for _,e in ipairs(h.deltaEvents()) do
        if e.payload.adminPerkNotice then
            assert(e.player==to and e.payload.adminPerkNotice.perk==expected and e.payload.adminPerkNotice.minutes==minutes)
            x+=1
        end
    end
    assert(x==1)
end
assert(not adminCall("prepare",bID,"charges",89))
assert(not adminCall("prepare",bID,"speed",51))
assert(not adminCall("prepare",bID,"perk:undefined",true))
assert(not adminCall("prepare",bID,"perk:skip",1))
for _,minutes in ipairs({"0","-1","1.7","1e3","1E3","+1"," 1","1 ","9007199254740991","9999999999999999999999999999999999999",1441,math.huge,0/0}) do
    assert(not adminCall("prepare",bID,"perk:skip",true,minutes))
end
assert(not adminCall("prepare",bID,"perk:tag",true)) -- VIP prerequisite
assert(not adminCall("prepare",cID,"perk:skip",true)) -- actual ownership cannot become a test grant
change(bID,"balance",234567)
assertDelta(target,"balance",234567)
assert(read(bID).fields.balance==234567 and read(aID).fields.balance==10000)
change(bID,"charges",88)
assertDelta(target,"charges",88)
change(bID,"fraction",333)
assert(assertDelta(target,"fraction",333).tickets==0)
change(bID,"multi",7)
assert(assertDelta(target,"kind","multi").newLevel==7)
local originalOwnershipChecks=h.ownershipCalls()
h.clearFired()
local grant=prepare(bID,"perk:skip",true)
commit(grant)
local x=assertDelta(target,"adminPerkNotice",latest().payload.adminPerkNotice)
assert(x.entitlements.skip and x.entitlements.testPerks.skip and not x.entitlements.realPasses.skip)
assert(not x.entitlements.onSale.skip)
assert(not adminCall("commit",grant.token))
assert(not adminCall("prepare",bID,"perk:skip",true))
hasNotice(target,"skip",30)
assert(read(bID).remaining.skip>1797 and read(bID).remaining.skip<=1800)
assert(not read(bID).passes.skip)
assert(h.getRemote("SkipOdds").OnServerInvoke(target,1,1).ok)
h.getRemote("OpenCase").OnServerEvent:Fire(target,{requestId="test-admin-open-1",caseId=1,qty=1,skip=true})
local open=latest().payload
assert(open.ack and open.ack.ok and open.ack.receipt.skipApplied)
local retained=read(bID).fields.balance
assert(retained<234567)
h.clearFired()
change(bID,"perk:skip",false)
local revoke=latest().payload
assert(revoke.entitlements.skip==false and revoke.adminPerkNotice==nil)
assert(read(cID).passes.skip and not read(cID).testPerks.skip)
h.getRemote("OpenCase").OnServerEvent:Fire(target,{requestId="test-admin-open-2",caseId=1,qty=1,skip=true})
assert(latest().payload.ack.ok and latest().payload.ack.receipt.skipFallback and not latest().payload.ack.receipt.skipApplied)
assert(read(bID).fields.balance==retained-2500)
retained-=2500
assert(h.ownershipCalls()==originalOwnershipChecks) -- grants/revokes never ask marketplace
change(bID,"perk:vip",true)
h.clearFired()
change(bID,"perk:tag",true,1440)
assert(assertDelta(target,"adminPerkNotice",latest().payload.adminPerkNotice).entitlements.canCustomTag)
hasNotice(target,"tag",1440)
h.getRemote("SetCustomTag").OnServerEvent:Fire(target,{text="Local",color="FFCC63",requestId="test-admin-tag-1"})
assert(assertDelta(target,"msgType","delta").customTag.text=="Local")
change(bID,"perk:vip",false)
assert(not latest().payload.entitlements.canCustomTag and latest().payload.customTag.text=="")
change(bID,"perk:radio",true)
assert(latest().payload.entitlements.radio)
change(bID,"perk:radio",false)
assert(not latest().payload.entitlements.radio and latest().payload.radio.playing==false)
change(bID,"perk:skip",true)
change(bID,"perk:vip",true)
local stale=prepare(bID,"balance",12345)
h.leavePlayer(target)
target=h.joinPlayer(bID)
assert(not adminCall("commit",stale.token))
local rejoin=read(bID)
assert(rejoin.fields.balance==retained and rejoin.fields.multi==7 and rejoin.fields.fraction==333)
assert(not rejoin.passes.skip and rejoin.testPerks.skip and rejoin.testPerks.vip)
assert(rejoin.remaining.skip>1770 and rejoin.remaining.skip<=1800)
assert(not latest().payload.adminPerkNotice)
h.leavePlayer(target)
local ledger=assert(shared.CCLaunchAdminGrantsV1)
ledger[tostring(bID)].generation=134 -- sidecar independent of play-session ordinal
local searched
for name,store in pairs(shared) do
	if name~="CCLaunchAdminGrantsV1" then
		for key,val in pairs(store) do
			if tostring(key):find(tostring(bID),1,true) and val.saveSeq then searched=val end
		end
	end
end
assert(searched and searched.meta and not searched.meta.sessionLock)
local saveSeq=searched.saveSeq
searched.meta.sessionLock={jobId="crashed",token="crashed",gen=8,serverJobId="old",placeId=119592737653995,acquiredAt=0,expiresAt=1}
ledger[tostring(bID)].saveSeq=saveSeq
ledger[tostring(bID)].lockGen=8
local second=buildHarness({hosted=true,backing=shared,jobId="another-regular-private-test",initialTime=h.now()+31})
local visitor=second.joinPlayer(bID)
assert(not visitor.kicked and not visitor:FindFirstChild("CCOwnerAdmin"))
local state=second.deltaEvents()[#second.deltaEvents()]
assert(state.player==visitor and state.payload.entitlements.testPerks.skip and not state.payload.entitlements.realPasses.skip)
assert(not state.payload.adminPerkNotice and ledger[tostring(bID)].generation==135 and ledger[tostring(bID)].saveSeq==saveSeq and ledger[tostring(bID)].lockGen==9)
second.leavePlayer(visitor)
h.jumpClock(32)
target=h.joinPlayer(bID)
assert(read(bID).testPerks.skip and read(bID).remaining.skip<1775)
assert(ledger[tostring(bID)].saveSeq>saveSeq and ledger[tostring(bID)].lockGen==1)
change(bID,"perk:skip",false)
change(bID,"perk:vip",false)
change(bID,"perk:tag",false)
-- A failed sidecar UPDATE must not change effective status or send a success notice.
h.clearFired()
local failed=prepare(bID,"perk:skip",true,12)
h.setFailSidecar(true)
assert(not adminCall("commit",failed.token))
h.setFailSidecar(false)
h.advance(2.1)
assert(not read(bID).testPerks.skip)
for _,e in ipairs(h.deltaEvents()) do assert(not e.payload.adminPerkNotice) end
assert(latest().payload.customTag.text=="")
assert(not h.getRemote("StateDelta")._fired[1].payload.entitlements.realPasses.skip)
-- Revoke and grant again before the first timer wakes. Old timer must be a no-op.
change(bID,"perk:skip",true,1)
h.advance(48)
change(bID,"perk:skip",false)
change(bID,"perk:skip",true,2)
h.clearFired()
h.advance(15)
assert(read(bID).testPerks.skip and read(bID).remaining.skip>95)
for _,e in ipairs(h.deltaEvents()) do assert(not (e.payload.entitlements and not e.payload.entitlements.skip)) end
-- When the server scheduler is late, the next actual action must still fail at the
-- deadline. Duration is measured from confirmed commit, and expiry has no notice.
local exactRemain=read(bID).remaining.skip
h.jumpClock(exactRemain)
h.getRemote("OpenCase").OnServerEvent:Fire(target,{requestId="test-admin-open-expired",caseId=1,qty=1,skip=true})
assert(latest().payload.ack.ok and latest().payload.ack.receipt.skipFallback and not latest().payload.ack.receipt.skipApplied)
h.clearFired();h.advance(1.1)
assert(latest().player==target and latest().payload.entitlements.skip==false and not latest().payload.adminPerkNotice)
assert(not read(bID).testPerks.skip and not read(bID).remaining.skip)
change(bID,"perk:radio",true,1)
change(bID,"perk:vip",true,1)
change(bID,"perk:tag",true,1)
h.getRemote("SetCustomTag").OnServerEvent:Fire(target,{text="Ephemeral",color="FFCC63",requestId="test-admin-tag-expiry"})
assert(latest().payload.customTag.text=="Ephemeral")
h.clearFired();h.advance(61)
assert(latest().payload.entitlements.radio==false and latest().payload.radio.playing==false)
assert(latest().payload.entitlements.vip==false and latest().payload.entitlements.canCustomTag==false)
assert(latest().payload.customTag.text=="" and not latest().payload.adminPerkNotice)
local slow=prepare(bID,"balance",33333)
h.advance(21)
assert(not adminCall("commit",slow.token))
for _,mode in ipairs({
    {hosted=true,server="reserved"}, {hosted=true,server="VIP",vip=aID},
    {hosted=true,gameId=10791243107,placeId=133744165255328}, {hosted=true,gameId=10791243107,placeId=119592737653995}, {hosted=true,gameId=10791834547,placeId=133744165255328}, {hosted=true,placeId=123}, {hosted=true,gameId=123}, {hosted=true,creatorId=123},
    {hosted=true,creatorType=Enum.CreatorType.Group}, {hosted=false},
}) do
    local stub=buildHarness(mode)
    assert(not stub.joinPlayer(aID):FindFirstChild("CCOwnerAdmin"))
end
-- Simulate a DataStore callback resuming after this host's ordinary lease expired,
-- before a replacement server has updated the sidecar fence.
local expiryMemory={}
local expiredLease=buildHarness({hosted=true,backing=expiryMemory})
local expiryOwner=expiredLease.joinPlayer(aID)
expiredLease.joinPlayer(bID)
local expiryRemote=assert(expiryOwner:FindFirstChild("CCOwnerAdmin"))
local ok,quote=expiryRemote.OnServerInvoke(expiryOwner,"prepare",bID,"perk:skip",true,"2")
assert(ok,quote)
expiredLease.advance(.2)
expiredLease.delaySidecar(100000)
assert(not expiryRemote.OnServerInvoke(expiryOwner,"commit",quote.token))
assert(not expiryMemory.CCLaunchAdminGrantsV1[tostring(bID)].perks.skip)
for _,e in ipairs(expiredLease.deltaEvents()) do assert(not e.payload.adminPerkNotice) end
assert(not pcall(function() assert(buildHarness({hosted=true,placeId=123}).joinPlayer(aID):FindFirstChild("CCOwnerAdmin")) end))
local hud=Sources["StarterPlayer/StarterPlayerScripts/TicketDeckV4"]
assert(hud:find('lp:FindFirstChild("CCOwnerAdmin")',1,true))
local stream=hud:sub((assert(hud:find("local function applyStreamMessage(msg)",1,true))))
local notice=assert(stream:find("showAdminPerkNotice(msg.adminPerkNotice)",1,true))
assert(stream:find("duplicate/older delta",1,true)<notice and stream:find('if isSnapshot then',1,true)<notice)
local repeatUI=hud:sub((assert(hud:find("surface.repeatCase=function",1,true))))
local stop=assert(repeatUI:find("if not instant then",1,true))
assert(repeatUI:find('instant=clientEntitlements.skip==true and settings.model:get("skipAnimation")==true',1,true)<stop)
local perksSource=Sources["ServerScriptService/Services/PassPerksService"]
local makePerks=assert(loadstring(perksSource))()
local staleSession=false
local tagService=makePerks.new({
    EntitlementService={hasCustomTag=function() return true end,hasRealCustomTag=function() return false end},
    isTagSessionCurrent=function() return not staleSession end,
    textService={FilterStringAsync=function()
        staleSession=true -- filter yields, and the player subsequently leaves/rejoins
        return {GetNonChatStringForBroadcastAsync=function() return "test" end}
    end},
})
local profile={}
local ok,err=tagService:setCustomTag(profile,555,"temp","FFCC63")
assert(not ok and err=="STALE_QUOTE" and not profile.customTag and not tagService._sessionTags[555])
print("PASS v2.3.5 actual Bootstrap/RemoteFunction: exact owner/host/target gates, stale+replay denial, durable cross-server/offline timeout, failed storage, obsolete timer safety, durable selected edits, no grants to real ownership, per-recipient notice exactly once, Custom Tag session/VIP gate, Radio stop, session reset, failing control")

-- Long-duration regression on exact Bootstrap source, not a separate mock implementation.
local boot=Sources["ServerScriptService/Services/Bootstrap"]
local function cut(src,a,b)
    local i=assert(src:find(a,1,true)); local j=assert(src:find(b,i+#a,true))
    return src:sub(i,j-1)
end
local legal=cut(boot,"local function validOrdinal(x,minimum)","local function publishPerks")
local checker=assert(loadstring([[
local Protocol={MAX_SAFE=9007199254740991}
local perks={skip=true,tag=true,vip=true,radio=true}
]]..legal.." return {parsePerkMinutes,safePerkDeadline,decodeLedger}"))()
local utc=1760000000
local maxInteger=9007199254740991
local maxMinutes=math.floor((maxInteger-utc)/60)
local maxText=string.format("%.0f",maxMinutes)
assert(checker[1](maxText,utc)==maxMinutes)
assert(checker[2](maxMinutes,utc)==utc+60*maxMinutes)
assert(not checker[1](string.format("%.0f",maxMinutes+1),utc))
assert(not checker[1]("3e7",utc) and not checker[1](30,utc))
local function record(deadline)
    return {v=1,generation=1,saveSeq=1,lockGen=1,fence="fence",perks={skip=deadline}}
end
assert(checker[3](record(maxInteger),utc).skip==maxInteger)
assert(not checker[3](record(maxInteger+1),utc))
assert(not checker[3](record(math.huge),utc))
assert(not checker[3](record(0/0),utc))
assert(not checker[3](record(utc-1.2),utc))
assert(not next(checker[3](record(utc-1),utc)))
-- Failing control: the previous persisted day limit would reject this record.
assert(not pcall(function() assert(record(utc+21*86400).perks.skip<=utc+86405) end))

local many={}
local longServer=buildHarness({hosted=true,backing=many,jobId="large-grants-1"})
local author=longServer.joinPlayer(aID)
local recipient=longServer.joinPlayer(bID)
local remote=assert(author:FindFirstChild("CCOwnerAdmin"))
local function longCall(...)
    longServer.advance(.2)
    return remote.OnServerInvoke(author,...)
end
local big=string.format("%.0f",math.floor((maxInteger-(1760000000+longServer.now()+5))/60))
local accepted,bigReview=longCall("prepare",bID,"perk:skip",true,big)
assert(accepted and bigReview.summary:find(big,1,true))
assert(longCall("commit",bigReview.token))
local okWeeks,weeks=longCall("prepare",bID,"perk:vip",true,"30240")
assert(okWeeks and longCall("commit",weeks.token))
local openDurable=many.CCLaunchAdminGrantsV1[tostring(bID)].perks
local exact=openDurable.skip
local delta=longServer.deltaEvents()[#longServer.deltaEvents()].payload
assert(delta.adminPerkNotice.minutes==30240 and delta.adminPerkNotice.perk=="vip")
assert(exact>maxInteger-400 and exact<=maxInteger)
longServer.leavePlayer(recipient)
local longSecond=buildHarness({hosted=true,backing=many,jobId="large-grants-2",initialTime=longServer.now()+172800})
local nextRecipient=longSecond.joinPlayer(bID)
local restored=longSecond.deltaEvents()[#longSecond.deltaEvents()]
assert(restored.player==nextRecipient and restored.payload.entitlements.testPerks.skip and restored.payload.entitlements.testPerks.vip)
assert(not restored.payload.adminPerkNotice)
assert(many.CCLaunchAdminGrantsV1[tostring(bID)].perks.skip==exact)
assert(many.CCLaunchAdminGrantsV1[tostring(bID)].perks.vip==openDurable.vip)
assert(boot:find("task.delay(math.min(ADMIN_PERK_RECHECK_SECONDS,expire)",1,true)==nil)
assert(boot:find("task.delay(math.min(remaining,ADMIN_PERK_RECHECK_SECONDS),expire)",1,true))
assert(boot:find("task.delay(math.min(ADMIN_PERK_RECHECK_SECONDS,math.max(0,deadline-os.time())),expire)",1,true))

-- Run the exact client toast and exact countdown arithmetic with minimal UI fixtures.
local labelNode={}
local clientCode=cut(hud,"local showAdminPerkNotice","local function releaseAllLocks()")
local testToast=assert(loadstring(clientCode.." return showAdminPerkNotice"))
local lib={
    root={}, C=function() return "" end,frame=function() return {} end,
    label=function() return labelNode end,
    Instance={new=function() return {} end},task={delay=function() end},
}
setfenv(testToast,setmetatable(lib,{__index=getfenv()}))
local send=testToast()
send({perk="skip",minutes=maxMinutes})
assert(labelNode.Text:find(maxText,1,true) and labelNode.Text:find("offline",1,true))
local rowSource=cut(hud,"local seconds=math.max(0,t.seconds-math.floor(os.clock()-t.start))","expired=expired or seconds==0")
local paint=assert(loadstring("return function(t,os) "..rowSource.." end"))()
local hugeRow={seconds=maxInteger-utc,label={},start=0}
paint(hugeRow,{clock=function()return 0 end})
assert(hugeRow.label.Text:find("B d",1,true) and #hugeRow.label.Text<12)
local weekRow={seconds=19*86400,label={},start=0}
paint(weekRow,{clock=function()return 0 end});assert(weekRow.label.Text=="19d")
print("PASS v2.3.6: strict decimal, exact UTC boundary, native client large-number toast and countdown, bounded scheduler wiring, 21-day and near-safe-limit grants reconnect after two offline days")
