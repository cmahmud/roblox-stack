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

local function buildHarness()
	local now = 10.0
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
	}
	local fakeRunService = {
		Heartbeat = heartbeat,
		IsStudio = function() return true end,
	}
	local fakeGame = {
		GetService = function(_, name)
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
	}, { __index = os })
	local timers = {}
	local fakeTask = {
		spawn = function(fn, ...) return fn(...) end,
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
		attributes = attributes,
		playersList = playersList,
		playerAdded = playerAdded,
		playerRemoving = playerRemoving,
		heartbeat = heartbeat,
		getRemote = getRemote,
		now = function() return now end,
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
			local p = { UserId = userId, Name = "Player" .. tostring(userId), Parent = fakePlayers }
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

-- ============================================================
-- TEST 1: ServerAuthority defaults ON (RC2b); kill-switch OFF still rejects
-- ============================================================
do
	local h = buildHarness()
	assert(h.rs:GetAttribute("ServerAuthority") == true, "RC2b ServerAuthority must default to true")
	h.rs:SetAttribute("ServerAuthority", false)
	local p = h.joinPlayer(501)
	assert(#h.snapshotEvents() == 0, "Flag OFF must NOT send StateSnapshot")

	assert(h.getRemote("OpenCase").OnServerInvoke == nil, "Events-only v1.7.4 must NOT expose OpenCase RemoteFunction")
	h.getRemote("OpenCase").OnServerEvent:Fire(p, { caseId = 1, qty = 1, requestId = "req_off_001" })
	h.getRemote("Click").OnServerEvent:Fire(p, { clientSeq = 1 })
	h.getRemote("SetSetting").OnServerEvent:Fire(p, { key = "overheadRap", value = false })
	assert(#h.deltaEvents() == 0, "Flag OFF must NOT emit StateDelta")
end

-- ============================================================
-- TEST 2: ServerAuthority flag ON — full handler & coalescing suite
-- ============================================================
do
	local h = buildHarness()
	h.rs:SetAttribute("ServerAuthority", true)
	local p = h.joinPlayer(601)
	assert(#h.deltaEvents() == 1, "Flag ON must send initial snapshot on StateDelta stream")
	local snap = h.deltaEvents()[1].payload
	assert(snap.msgType == "snapshot", "Initial stream message must have msgType='snapshot'")
	assert(snap.stateRev == 1, "Initial stream snapshot must start at stateRev=1")
	assert(#h.snapshotEvents() == 0, "Single state stream must not emit on separate StateSnapshot remote")
	assert(type(snap.processedRequestIds) == "table", "Snapshot must include processedRequestIds window")
	assert(snap.wallet.balance == 10000, "Initial balance must be 10000")
	h.clearFired()

	-- 2a. Accepted click coalescing (<= 10 Hz)
	-- Fire 4 accepted clicks within 0.03s -> only 1 immediate StateDelta push!
	h.getRemote("Click").OnServerEvent:Fire(p, { clientSeq = 1 })
	h.advance(0.01)
	h.getRemote("Click").OnServerEvent:Fire(p, { clientSeq = 2 })
	h.advance(0.01)
	h.getRemote("Click").OnServerEvent:Fire(p, { clientSeq = 3 })
	h.advance(0.01)
	h.getRemote("Click").OnServerEvent:Fire(p, { clientSeq = 4 })
	local deltasAfterBurst = h.deltaEvents()
	assert(#deltasAfterBurst == 1, "4 clicks inside 0.03s must coalesce to 1 immediate push, got " .. #deltasAfterBurst)
	assert(deltasAfterBurst[1].payload.balance == 10019, "First immediate push should be click 1 balance (10019)")

	-- Before 0.10s elapses, Heartbeat must NOT flush yet.
	h.advance(0.05) -- t = 10.08
	assert(#h.deltaEvents() == 1, "Must not push before 0.1s interval")

	-- Crossing 0.10s flushes the latest coalesced balance (10000 + 4*19 = 10076).
	h.advance(0.03) -- t = 10.11
	assert(#h.deltaEvents() == 2, "Heartbeat at >=0.1s must flush dirty click delta")
	assert(h.deltaEvents()[2].payload.balance == 10076, "Flushed delta must contain latest balance 10076, got " .. tostring(h.deltaEvents()[2].payload.balance))

	-- Continuous clicking over 1.0s must never exceed 10 accepted pushes.
	h.clearFired()
	for i = 1, 50 do
		h.getRemote("Click").OnServerEvent:Fire(p, { clientSeq = 100 + i })
		h.advance(0.02) -- 50 * 0.02s = 1.0s
	end
	local acceptedCount = 0
	local rateLimitErrCount = 0
	for _, ev in ipairs(h.deltaEvents()) do
		if ev.payload.error then
			if ev.payload.error.code == "RATE_LIMITED" then
				rateLimitErrCount += 1
			end
		else
			acceptedCount += 1
		end
	end
	assert(acceptedCount <= 10, "Accepted click StateDelta pushes must be <= 10 Hz, got " .. acceptedCount)
	assert(rateLimitErrCount <= 2, "Rate-limited click spam errors must be throttled, got " .. rateLimitErrCount)

	-- 2b. SetSetting pushes StateDelta when flag ON
	h.advance(0.2) -- flush any trailing coalesced click delta from the 1.0s burst above
	h.clearFired()
	h.getRemote("SetSetting").OnServerEvent:Fire(p, { key = "overheadRap", value = false })
	assert(#h.deltaEvents() == 1, "SetSetting must push a StateDelta")
	assert(h.deltaEvents()[1].payload.settings and h.deltaEvents()[1].payload.settings.overheadRap == false, "SetSetting delta must include updated showRap")

	-- 2c. Non-click action flushes pending click delta before emitting its own delta
	-- (and clears pendingClicks so Heartbeat cannot re-emit a stale delta)
	h.advance(2.0)
	h.clearFired()
	h.getRemote("Click").OnServerEvent:Fire(p, { clientSeq = 200 }) -- pushes immediately (balance B1)
	local b1 = h.deltaEvents()[1].payload.balance
	local c1 = h.deltaEvents()[1].payload.charges
	h.advance(0.01)
	h.getRemote("Click").OnServerEvent:Fire(p, { clientSeq = 201 }) -- queued dirty (balance B1 + 19)
	assert(#h.deltaEvents() == 1)
	h.getRemote("OpenCase").OnServerEvent:Fire(p, { caseId = 1, qty = 1, requestId = "req_boot_oc1" })
	assert(#h.deltaEvents() == 3, "OpenCase must flush pending click delta before sending its own delta, got " .. #h.deltaEvents())
	assert(h.deltaEvents()[2].payload.balance == b1 + 19, "Flushed click delta must carry balance B1 + 19")
	assert(h.deltaEvents()[2].payload.stateRev + 1 == h.deltaEvents()[3].payload.stateRev, "Wire stateRev must be strictly contiguous across flush + action")
	local ocAck = h.deltaEvents()[3].payload.ack
	assert(type(ocAck) == "table" and ocAck.ok == true, "OpenCase stream message must carry ok ack")
	assert(ocAck.requestId == "req_boot_oc1", "Stream ack must echo requestId")
	assert(ocAck.endpoint == "OpenCase", "Stream ack must carry endpoint")
	assert(ocAck.receipt ~= nil and ocAck.reelStrip ~= nil, "Stream ack must include receipt and reelStrip")
	local balanceAfterOpen = h.deltaEvents()[3].payload.balance
	assert(balanceAfterOpen == b1 + 19 - 2500)
	local countAfterOpen = #h.deltaEvents()
	h.advance(0.2) -- Heartbeat fires; stale click delta must NOT be pushed!
	assert(#h.deltaEvents() == countAfterOpen, "Stale click delta must be cleared by non-click StateDelta")

	-- 2c2. Regression: two accepted clicks 10 ms apart then SetSetting before next Heartbeat
	-- must flush final click balance & charges to the client (never drop them).
	h.advance(2.0)
	h.clearFired()
	h.getRemote("Click").OnServerEvent:Fire(p, { clientSeq = 210 }) -- immediate push
	assert(#h.deltaEvents() == 1)
	local preBal = h.deltaEvents()[1].payload.balance
	local preCharges = h.deltaEvents()[1].payload.charges
	h.advance(0.01)
	h.getRemote("Click").OnServerEvent:Fire(p, { clientSeq = 211 }) -- queued dirty
	assert(#h.deltaEvents() == 1, "Second click 10 ms later must coalesce")
	h.getRemote("SetSetting").OnServerEvent:Fire(p, { key = "overheadRap", value = true })
	local evs = h.deltaEvents()
	assert(#evs == 3, "SetSetting with pending click must emit flushed click delta then setting delta, got " .. #evs)
	assert(evs[2].payload.balance == preBal + 19, "Flushed click delta must carry final balance " .. tostring(preBal + 19))
	assert(evs[2].payload.charges == preCharges, "Flushed click delta must carry final charges")
	assert(evs[3].payload.settings and evs[3].payload.settings.overheadRap == true, "Setting delta must follow flushed click delta")
	h.advance(0.2)
	assert(#h.deltaEvents() == 3, "Heartbeat after SetSetting must not re-send flushed click delta")

	-- Failing control: simulate old drop behavior (only setting delta sent, no click flush)
	local dropControlOk = pcall(function()
		local simulated = { evs[1], evs[3] }
		assert(#simulated == 3, "Old drop behavior drops flushed click delta")
	end)
	assert(not dropControlOk, "Failing control must detect dropped click delta")

	-- 2c3. RequestSnapshot emits full snapshot on StateDelta and is rate-limited
	h.advance(2.0)
	h.clearFired()
	h.getRemote("RequestSnapshot").OnServerEvent:Fire(p, {})
	assert(#h.deltaEvents() == 1, "RequestSnapshot must emit a snapshot on StateDelta")
	assert(h.deltaEvents()[1].payload.msgType == "snapshot", "RequestSnapshot response must have msgType='snapshot'")
	local snapRev = h.deltaEvents()[1].payload.stateRev
	h.getRemote("RequestSnapshot").OnServerEvent:Fire(p, {})
	assert(#h.deltaEvents() == 1, "Back-to-back RequestSnapshot must be rate-limited")
	h.advance(1.1)
	assert(#h.deltaEvents() == 2, "Deferred RequestSnapshot must fire after cooldown")
	assert(h.deltaEvents()[2].payload.stateRev == snapRev + 1, "Snapshot stateRev must be strictly contiguous")

	-- 2d. PlayerRemoving cleans up pending click state
	h.advance(1.0)
	h.clearFired()
	h.getRemote("Click").OnServerEvent:Fire(p, { clientSeq = 300 }) -- immediate push
	h.advance(0.01)
	h.getRemote("Click").OnServerEvent:Fire(p, { clientSeq = 301 }) -- queued dirty
	h.leavePlayer(p)
	local countOnLeave = #h.deltaEvents()
	h.advance(0.5)
	assert(#h.deltaEvents() == countOnLeave, "Heartbeat must not push to removed player")
end

-- ============================================================
-- TEST 3: Failing control for test harness itself
-- ============================================================
do
	local ok = pcall(function()
		assert(false, "intentional failing control")
	end)
	assert(not ok, "Failing control must fail")
end

print("PASS rc2a_bootstrap_test: Bootstrap remote bindings, flag on/off, coalescing, spam throttle, SetSetting delta & cleanup passed")

-- v2.3: one inventory Sell All request, one authoritative StateDelta/ack.
do
	local h=buildHarness()
	local player=h.joinPlayer(23001)
	local latestInvVersion=0
	local earned=0
	for n=1,3 do
		h.clearFired()
		h.getRemote("OpenCase").OnServerEvent:Fire(player,{caseId=1,qty=1,requestId="wire23_open_"..n})
		local payload=h.deltaEvents()[1].payload
		assert(payload.ack.ok and payload.lastReceipt and payload.invVersion)
		latestInvVersion=payload.invVersion
		earned+=assert(payload.invRow and payload.invRow.value or payload.lastReceipt.totalValue)
		h.advance(1)
	end
	h.clearFired()
	h.getRemote("SellAll").OnServerEvent:Fire(player,{requestId="wire23_sell_all",quoteVersion=latestInvVersion})
	local events=h.deltaEvents()
	assert(#events==1,"One sale must produce exactly one StateDelta")
	local payload=events[1].payload
	assert(payload.msgType=="delta" and payload.ack.ok and payload.ack.endpoint=="SellAll")
	assert(payload.ack.data.payout==earned and payload.ack.data.soldQty==3)
	assert(payload.balance==2500+earned and #payload.removedStackIds>=1)
	h.clearFired()
	h.getRemote("SellAll").OnServerEvent:Fire(player,{requestId="wire23_sell_empty",quoteVersion=payload.invVersion})
	assert(#h.deltaEvents()==1 and h.deltaEvents()[1].payload.ack.data.payout==0)
	print("PASS one SellAll RemoteEvent produced one StateDelta at exactly one full payout; next empty sale paid zero")
end

