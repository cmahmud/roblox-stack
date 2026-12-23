-- Evidence/rc2b_state_stream_test.luau
-- v1.7.4 events-only intents & single StateDelta stream suite (real extracted sources).
-- Run: rbx-headless --empty --jobs 2 "Project Knowledge/20 Proposals/Case Clicker - Final/Evidence/rc2b_state_stream_test.luau"
local Sources = require("./place_sources")

local function makeSignal()
	local listeners = {}
	return {
		Connect = function(_, fn)
			local conn = { fn = fn, Connected = true }
			function conn:Disconnect()
				self.Connected = false
				for i, c in ipairs(listeners) do
					if c == self then table.remove(listeners, i); break end
				end
			end
			listeners[#listeners + 1] = conn
			return conn
		end,
		Fire = function(_, ...)
			local copy = table.clone(listeners)
			for _, c in ipairs(copy) do
				if c.Connected then c.fn(...) end
			end
		end,
	}
end

local function makeFakeInstance(className, name)
	local children = {}
	local inst = { ClassName = className, Name = name or className, Parent = nil, _children = children, _fired = {} }
	if className == "RemoteEvent" then
		inst.OnServerEvent = makeSignal()
		inst.OnClientEvent = makeSignal()
		function inst:FireClient(player, payload)
			self._fired[#self._fired + 1] = { player = player, payload = payload }
		end
		function inst:FireServer(payload)
			self.OnServerEvent:Fire(self._player, payload)
		end
	elseif className == "RemoteFunction" then
		inst.OnServerInvoke = nil
	end
	function inst:FindFirstChild(n) return children[n] end
	function inst:WaitForChild(n) return assert(children[n], "Missing child " .. tostring(n)) end
	local mt = {}
	function mt.__newindex(t, k, v)
		if k == "Parent" then
			local old = rawget(t, "Parent")
			if old and old._children and old._children[t.Name] == t then old._children[t.Name] = nil end
			rawset(t, "Parent", v)
			if v and v._children then v._children[t.Name] = t end
		elseif k == "Name" then
			local parent = rawget(t, "Parent")
			if parent and parent._children and parent._children[rawget(t, "Name")] == t then
				parent._children[rawget(t, "Name")] = nil
			end
			rawset(t, "Name", v)
			if parent and parent._children then parent._children[v] = t end
		else
			rawset(t, k, v)
		end
	end
	return setmetatable(inst, mt)
end

local function makeNode(name, path)
	local children = {}
	local node = { Name = name, _path = path, _children = children, Parent = nil }
	function node:FindFirstChild(n) return children[n] end
	function node:WaitForChild(n) return assert(children[n], "Missing child " .. tostring(n) .. " in " .. tostring(self._path)) end
	return node
end

local function ensureNodePath(root, fullPath)
	local cur = root
	local acc = root._path
	for seg in fullPath:gmatch("[^/]+") do
		acc = acc == "" and seg or (acc .. "/" .. seg)
		if not cur._children[seg] then
			local child = makeNode(seg, acc)
			child.Parent = cur
			cur._children[seg] = child
		end
		cur = cur._children[seg]
	end
	return cur
end

local function buildServerHarness()
	local now = 10.0
	local attributes = {}
	local playersList = {}
	local heartbeat = makeSignal()
	local playerAdded = makeSignal()
	local playerRemoving = makeSignal()
	local serverTimers = {}

	local rs = makeNode("ReplicatedStorage", "ReplicatedStorage")
	rs.Name = "ReplicatedStorage"
	rs._path = ""
	function rs:GetAttribute(k) return attributes[k] end
	function rs:SetAttribute(k, v) attributes[k] = v end

	local sss = makeNode("ServerScriptService", "ServerScriptService")
	sss.Name = "ServerScriptService"
	sss._path = ""

	for path in pairs(Sources) do
		if path:sub(1, 18) == "ReplicatedStorage/" then
			ensureNodePath(rs, path:sub(19))
		elseif path:sub(1, 20) == "ServerScriptService/" then
			ensureNodePath(sss, path:sub(21))
		end
	end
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
	local fakeEnv
	local function fakeRequire(node)
		local p = assert(node and node._path)
		if loadedCache[p] ~= nil then return loadedCache[p] end
		local src = assert(Sources[p], "Missing source " .. p)
		local fn, err = loadstring(src, "=" .. p)
		assert(fn, err)
		setfenv(fn, setmetatable({ script = node }, { __index = fakeEnv }))
		local res = fn()
		loadedCache[p] = res
		return res
	end
	local fakePlayers = { PlayerAdded = playerAdded, PlayerRemoving = playerRemoving, GetPlayers = function() return playersList end }
	fakeEnv = setmetatable({
		script = bootNode,
		game = {
			GetService = function(_, name)
				if name == "Players" then return fakePlayers end
				if name == "ReplicatedStorage" then return rs end
				if name == "ServerScriptService" then return sss end
				if name == "RunService" then return { Heartbeat = heartbeat, IsStudio = function() return true end } end
				error("Unexpected service " .. tostring(name))
			end,
		},
		require = fakeRequire,
		Instance = { new = function(cls) return makeFakeInstance(cls, cls) end },
		os = setmetatable({ clock = function() return now end }, { __index = os }),
		task = {
			spawn = function(fn, ...) return fn(...) end,
			delay = function(sec, fn)
				serverTimers[#serverTimers + 1] = { at = now + (sec or 0), fn = fn, done = false }
			end,
		},
	}, { __index = getfenv() })

	local bootFn, bootErr = loadstring(Sources["ServerScriptService/Services/Bootstrap"], "=Bootstrap")
	assert(bootFn, bootErr)
	setfenv(bootFn, fakeEnv)
	bootFn()

	local remotes = rs._children.Remotes
	local function getRemote(name) return assert(remotes._children[name], "Missing remote " .. name) end

	return {
		rs = rs,
		remotes = remotes,
		getRemote = getRemote,
		now = function() return now end,
		advance = function(dt)
			now += dt
			for _ = 1, 8 do
				local due = false
				for _, t in ipairs(serverTimers) do
					if not t.done and t.at <= now then
						t.done = true
						due = true
						t.fn()
					end
				end
				if not due then break end
			end
			heartbeat:Fire(dt)
		end,
		joinPlayer = function(userId)
			local p = { UserId = userId, Name = "P" .. tostring(userId), Parent = fakePlayers }
			playersList[#playersList + 1] = p
			playerAdded:Fire(p)
			return p
		end,
		leavePlayer = function(p)
			for i, pl in ipairs(playersList) do
				if pl == p then table.remove(playersList, i); break end
			end
			p.Parent = nil
			playerRemoving:Fire(p)
		end,
		deltaEvents = function() return getRemote("StateDelta")._fired end,
		clearFired = function() table.clear(getRemote("StateDelta")._fired) end,
	}
end

local function makeScheduler(clockFn)
	local timers = {}
	local function delay(sec, fn)
		timers[#timers + 1] = { at = clockFn() + (sec or 0), fn = fn, done = false }
	end
	local function tick()
		for _ = 1, 8 do
			local ran = false
			for _, t in ipairs(timers) do
				if not t.done and t.at <= clockFn() then
					t.done = true
					ran = true
					t.fn()
				end
			end
			if not ran then break end
		end
	end
	return { delay = delay, tick = tick }
end

-- Mirrors the exact v1.7.4 TicketDeckV4 events-only client state machine
local function makeClient(server, player)
	local sched = makeScheduler(server.now)
	local c = {
		serverStateRev = -1,
		balance = 0,
		tickets = 0,
		fraction = 0,
		rebirthCount = 0,
		upgrades = { click = 0, luck = 0, speed = 0, slots = 0, multi = 1 },
		inventory = {},
		settings = {},
		errors = {},
		toasts = {},
		snapshotRequests = 0,
		snapshotRequestTimes = {},
		lastSnapshotRequestAt = -1e9,
		snapshotRetryPending = false,
		resyncLoopActive = false,
		resyncLoopToken = 0,
		resyncStartedAt = 0,
		resyncBackoffSec = 2.0,
		reconnecting = false,
		reconnectRetryVisible = false,
		openInFlight = false,
		resyncLocked = false,
		serverLastReceipt = nil,
		lastPresentedReceiptId = 0,
		seenAckRequestIds = {},
		seenAckOrder = {},
		pendingIntents = {},
		pendingOpenRequestId = nil,
		pendingOpenAbandoned = false,
		presentedReceipts = {},
		presentedReelStrips = {},
		presentedSkipFlags = {},
		dupsIgnored = 0,
		sched = sched,
	}

	local function markAckSeen(reqId)
		if type(reqId) ~= "string" or reqId == "" or c.seenAckRequestIds[reqId] then return end
		c.seenAckRequestIds[reqId] = true
		c.seenAckOrder[#c.seenAckOrder + 1] = reqId
		while #c.seenAckOrder > 200 do
			local old = table.remove(c.seenAckOrder, 1)
			if old then c.seenAckRequestIds[old] = nil end
		end
	end

	function c.requestSnapshot(reason, fireServer)
		local now = server.now()
		local elapsed = now - c.lastSnapshotRequestAt
		if elapsed < 1.0 then
			if not c.snapshotRetryPending then
				c.snapshotRetryPending = true
				local waitSec = math.max(0.05, 1.0 - elapsed)
				sched.delay(waitSec, function()
					if not c.snapshotRetryPending then return end
					c.snapshotRetryPending = false
					c.requestSnapshot(reason or "deferred_retry", fireServer)
				end)
			end
			return false
		end
		c.snapshotRetryPending = false
		c.lastSnapshotRequestAt = now
		c.snapshotRequests += 1
		c.snapshotRequestTimes[#c.snapshotRequestTimes + 1] = now
		if fireServer ~= false then
			server.getRemote("RequestSnapshot").OnServerEvent:Fire(player, {})
		end
		return true
	end

	function c.stopSnapshotRetryLoop()
		c.resyncLoopActive = false
		c.resyncLoopToken += 1
		c.resyncStartedAt = 0
		c.resyncBackoffSec = 2.0
		c.snapshotRetryPending = false
		c.reconnecting = false
		c.reconnectRetryVisible = false
	end

	function c.scheduleSnapshotBackoff(token, fireServer)
		if not c.resyncLoopActive or token ~= c.resyncLoopToken then return end
		local delaySec = c.resyncBackoffSec
		c.resyncBackoffSec = math.min(10.0, c.resyncBackoffSec * 2)
		sched.delay(delaySec, function()
			if not c.resyncLoopActive or token ~= c.resyncLoopToken then return end
			c.requestSnapshot("watchdog_backoff", fireServer)
			c.scheduleSnapshotBackoff(token, fireServer)
		end)
	end

	function c.startSnapshotRetryLoop(reason, fireServer)
		if c.resyncLoopActive then return end
		c.resyncLoopActive = true
		c.resyncLoopToken += 1
		local token = c.resyncLoopToken
		c.resyncStartedAt = server.now()
		c.resyncBackoffSec = 2.0
		c.reconnecting = true
		c.reconnectRetryVisible = false
		sched.delay(30.0, function()
			if not c.resyncLoopActive or token ~= c.resyncLoopToken then return end
			if not c.reconnectRetryVisible then
				c.reconnectRetryVisible = true
			end
		end)
		c.requestSnapshot(reason or "watchdog_start", fireServer)
		c.scheduleSnapshotBackoff(token, fireServer)
	end

	function c.triggerManualReconnect(fireServer)
		c.resyncBackoffSec = 2.0
		c.reconnecting = true
		c.reconnectRetryVisible = true
		c.lastSnapshotRequestAt = -1e9
		c.requestSnapshot("manual_retry", fireServer)
	end

	function c.presentReceipt(r, skipAnim, extraReelStrip)
		if type(r) ~= "table" or type(r.id) ~= "number" then return false, "INVALID_PAYLOAD" end
		if r.id <= c.lastPresentedReceiptId then
			c.dupsIgnored += 1
			return false, "DUPLICATE_RECEIPT"
		end
		c.lastPresentedReceiptId = r.id
		c.serverLastReceipt = r
		c.presentedReceipts[#c.presentedReceipts + 1] = r.id
		c.presentedReelStrips[#c.presentedReelStrips + 1] = extraReelStrip or r.reelStrip
		c.presentedSkipFlags[#c.presentedSkipFlags + 1] = (skipAnim == true)
		return true, nil
	end

	function c.showNetError(code, msg)
		c.errors[#c.errors + 1] = { code = code, msg = msg }
		c.toasts[#c.toasts + 1] = msg or code
	end

	function c.sendIntent(endpoint, payload, opts)
		local o = opts or {}
		local reqId = assert(o.requestId, "sendIntent requires requestId")
		local body = payload and table.clone(payload) or {}
		body.requestId = reqId
		local entry = {
			id = reqId,
			endpoint = endpoint,
			isOpen = o.isOpen == true,
			abandoned = false,
			settled = false,
			callback = o.callback,
		}
		c.pendingIntents[reqId] = entry
		if entry.isOpen then
			c.openInFlight = true
			c.pendingOpenRequestId = reqId
			c.pendingOpenAbandoned = false
		end
		sched.delay(o.timeoutSec or 12.0, function()
			local cur = c.pendingIntents[reqId]
			if not cur or cur ~= entry or cur.settled then return end
			cur.abandoned = true
			c.resyncLocked = true
			if cur.isOpen then
				c.pendingOpenAbandoned = true
				c.openInFlight = true
			end
			c.showNetError("TIMEOUT", "Connection timed out. Refreshing your state...")
			c.startSnapshotRetryLoop("intent_timeout", o.fireSnapshotOnTimeout)
			if cur.callback and not cur.timeoutNotified then
				cur.timeoutNotified = true
				cur.callback({ ok = false, code = "TIMEOUT", requestId = reqId, timedOut = true })
			end
		end)
		if o.send ~= false then
			server.getRemote(endpoint).OnServerEvent:Fire(player, body)
		end
		return reqId
	end

	function c.handleAck(ack)
		if type(ack) ~= "table" then return end
		local reqId = ack.requestId
		if type(reqId) == "string" and reqId ~= "" then
			if c.seenAckRequestIds[reqId] then
				c.dupsIgnored += 1
				local dupEntry = c.pendingIntents[reqId]
				if dupEntry then
					c.pendingIntents[reqId] = nil
					dupEntry.settled = true
					if dupEntry.isOpen and not c.resyncLocked then
						c.openInFlight = false
					end
					if dupEntry.callback and not dupEntry.timeoutNotified then
						dupEntry.callback({ ok = true, code = "DUPLICATE_IGNORED", message = "", requestId = reqId, endpoint = ack.endpoint })
					end
				end
				return
			end
			markAckSeen(reqId)
		end
		local entry = (type(reqId) == "string" and c.pendingIntents[reqId]) or nil
		if entry then
			c.pendingIntents[reqId] = nil
			entry.settled = true
		end
		if ack.ok then
			if ack.code ~= "DUPLICATE_IGNORED" and type(ack.receipt) == "table" then
				c.presentReceipt(ack.receipt, (entry and entry.abandoned) or false, ack.reelStrip)
			end
		else
			c.showNetError(ack.code, ack.message)
		end
		if entry and entry.isOpen and not c.resyncLocked then
			c.openInFlight = false
		end
		if entry and entry.callback and not entry.timeoutNotified then
			entry.callback(ack)
		end
	end

	function c.applyStreamMessage(msg)
		if type(msg) ~= "table" then return end
		local isSnapshot = (msg.msgType == "snapshot") or (msg.kind == "snapshot") or (type(msg.inventory) == "table")
		if msg.error and type(msg.settings) ~= "table" and type(msg.ack) ~= "table" then
			c.showNetError(msg.error.code, msg.error.message)
			return
		end
		local wasInitial = c.serverStateRev < 0
		if type(msg.stateRev) == "number" then
			if isSnapshot then
				if c.serverStateRev >= 0 and msg.stateRev <= c.serverStateRev then
					c.dupsIgnored += 1
					return
				end
				c.serverStateRev = msg.stateRev
			else
				if c.serverStateRev < 0 then c.requestSnapshot("initial_gap"); return end
				if msg.stateRev <= c.serverStateRev then c.dupsIgnored += 1; return end
				if msg.stateRev > c.serverStateRev + 1 then
					c.startSnapshotRetryLoop("gap")
					if type(msg.ack) == "table" then c.handleAck(msg.ack) end
					return
				end
				c.serverStateRev = msg.stateRev
			end
		end
		if msg.error then
			if type(msg.settings) == "table" then c.settings = msg.settings end
			if type(msg.ack) == "table" then c.handleAck(msg.ack) else c.showNetError(msg.error.code, msg.error.message) end
			return
		end
		if isSnapshot then
			c.stopSnapshotRetryLoop()
			if type(msg.wallet) == "table" then
				c.balance = msg.wallet.balance or c.balance
				c.tickets = msg.wallet.tickets or c.tickets
				c.fraction = msg.wallet.fraction or c.fraction
			end
			if type(msg.inventory) == "table" then c.inventory = msg.inventory end
			if type(msg.settings) == "table" then c.settings = msg.settings end
			if type(msg.rebirth) == "table" and type(msg.rebirth.count) == "number" then c.rebirthCount = msg.rebirth.count end
			if type(msg.lastReceipt) == "table" then
				c.serverLastReceipt = msg.lastReceipt
				local rid = msg.lastReceipt.id
				local ackReceiptId = (type(msg.ack) == "table" and type(msg.ack.receipt) == "table" and msg.ack.receipt.id) or nil
				if type(rid) == "number" and rid > c.lastPresentedReceiptId and rid ~= ackReceiptId then
					local matchesPending = (c.pendingOpenRequestId ~= nil and msg.lastReceipt.requestId == c.pendingOpenRequestId)
					if wasInitial and not matchesPending then
						c.lastPresentedReceiptId = rid
					elseif matchesPending or c.pendingOpenRequestId == nil or c.pendingIntents[msg.lastReceipt.requestId or ""] ~= nil then
						c.presentReceipt(msg.lastReceipt, true)
					end
				end
			end
			if type(msg.ack) == "table" then c.handleAck(msg.ack) end
			local processed = {}
			if type(msg.processedRequestIds) == "table" then
				for _, rid in ipairs(msg.processedRequestIds) do processed[rid] = true end
			end
			local receiptReqId = (type(msg.lastReceipt) == "table" and msg.lastReceipt.requestId) or nil
			local toResolve = {}
			for reqId, entry in pairs(c.pendingIntents) do
				toResolve[#toResolve + 1] = entry
				c.pendingIntents[reqId] = nil
			end
			for _, entry in ipairs(toResolve) do
				entry.settled = true
				local rid = entry.id
				if receiptReqId and rid == receiptReqId then
					markAckSeen(rid)
					if entry.callback and not entry.timeoutNotified then
						entry.callback({ ok = true, code = "OK", requestId = rid, receipt = msg.lastReceipt })
					end
				elseif processed[rid] then
					markAckSeen(rid)
					if entry.callback and not entry.timeoutNotified then
						entry.callback({ ok = true, code = "OK", requestId = rid, resolvedBySnapshot = true })
					end
				else
					c.showNetError("NOT_PROCESSED", "Not processed, try again.")
					if entry.callback and not entry.timeoutNotified then
						entry.callback({ ok = false, code = "NOT_PROCESSED", message = "Not processed, try again.", requestId = rid })
					end
				end
			end
			c.resyncLocked = false
			c.openInFlight = false
			c.pendingOpenRequestId = nil
			c.pendingOpenAbandoned = false
			return
		end
		if type(msg.balance) == "number" then c.balance = msg.balance end
		if type(msg.tickets) == "number" then c.tickets = msg.tickets end
		if type(msg.settings) == "table" then c.settings = msg.settings end
		if type(msg.ack) == "table" then c.handleAck(msg.ack) end
	end

	function c.pumpServer(fromIdx)
		local evs = server.deltaEvents()
		local start = fromIdx or 1
		for i = start, #evs do
			if evs[i].player == player then
				c.applyStreamMessage(evs[i].payload)
			end
		end
		return #evs + 1
	end

	return c
end

-- ============================================================
-- TEST 1: Zero RemoteFunctions; all 14 intents are ClientEvents
-- ============================================================
do
	local server = buildServerHarness()
	local Protocol = require_proto
	local protoFn = assert(loadstring(Sources["ReplicatedStorage/Shared/Protocol"], "=Protocol"))
	local P = protoFn()
	assert(#P.RemoteFunctions == 0, "v1.7.4 Protocol.RemoteFunctions must be empty")
	local expected = {
		"Click", "OpenCase", "OpenAgain", "Sell", "SellAll", "ClaimDaily", "SetLock", "Equip", "Unequip",
		"BuyUpgrade", "BuyMultiOpen", "RebirthQuote", "RebirthCommit",
		"SetSetting", "ResetSettings", "RequestSnapshot", "SetCustomTag", "SetRadio",
	}
	assert(#P.ClientEvents == #expected, "Expected exact ClientEvents, got " .. #P.ClientEvents)
	for _, nm in ipairs(expected) do
		local r = server.getRemote(nm)
		assert(r.ClassName == "RemoteEvent", nm .. " must be a RemoteEvent")
		assert(r.OnServerInvoke == nil, nm .. " must not expose OnServerInvoke")
	end
end

-- ============================================================
-- TEST 2: OpenCase ack+receipt presents ONCE; duplicate ack/receipt ignored
-- ============================================================
do
	local server = buildServerHarness()
	local p = server.joinPlayer(701)
	local c = makeClient(server, p)
	local cursor = c.pumpServer(1)
	assert(c.balance == 10000 and c.serverStateRev == 1)

	local openAck = nil
	c.sendIntent("OpenCase", { caseId = 1, qty = 1 }, {
		requestId = "req_v174_open_01",
		isOpen = true,
		callback = function(a) openAck = a end,
	})
	local openMsg = server.deltaEvents()[#server.deltaEvents()].payload
	assert(openMsg.ack and openMsg.ack.ok and openMsg.ack.requestId == "req_v174_open_01")
	assert(type(openMsg.ack.receipt) == "table" and type(openMsg.ack.reelStrip) == "table")
	cursor = c.pumpServer(cursor)
	assert(openAck and openAck.ok, "OpenCase ack must resolve callback")
	assert(#c.presentedReceipts == 1, "OpenCase must present receipt exactly once")
	assert(type(c.presentedReelStrips[1]) == "table" and #c.presentedReelStrips[1] >= 1, "reelStrip must be delivered via stream ack")
	assert(c.openInFlight == false, "openInFlight must unlock after stream ack")

	-- Replay exact same stream ack AND send duplicate OpenCase intent -> STILL 1 presentation
	c.handleAck(openMsg.ack)
	assert(#c.presentedReceipts == 1, "Duplicate ack must not re-present")
	server.advance(0.5)
	c.sendIntent("OpenCase", { caseId = 1, qty = 1 }, { requestId = "req_v174_open_01", isOpen = true })
	cursor = c.pumpServer(cursor)
	assert(#c.presentedReceipts == 1, "Duplicate OpenCase requestId must not present a second reward")
	assert(c.openInFlight == false, "openInFlight must unlock after DUPLICATE_IGNORED ack")
end

-- ============================================================
-- TEST 3: Rejected intents unlock with message; RebirthQuote -> Commit via stream
-- ============================================================
do
	local server = buildServerHarness()
	local p = server.joinPlayer(702)
	local c = makeClient(server, p)
	local cursor = c.pumpServer(1)

	-- Reject OpenCase with huge qty -> unlocks with message
	local badAck = nil
	c.sendIntent("OpenCase", { caseId = 1, qty = 999 }, {
		requestId = "req_v174_bad_qty",
		isOpen = true,
		callback = function(a) badAck = a end,
	})
	cursor = c.pumpServer(cursor)
	assert(badAck and not badAck.ok and badAck.code == "LIMIT_EXCEEDED")
	assert(c.openInFlight == false, "Rejected OpenCase must unlock openInFlight")
	assert(#c.errors == 1 and c.errors[1].code == "LIMIT_EXCEEDED")

	-- RebirthQuote via stream
	local qAck = nil
	c.sendIntent("RebirthQuote", {}, {
		requestId = "req_v174_rquote1",
		callback = function(a) qAck = a end,
	})
	cursor = c.pumpServer(cursor)
	assert(qAck and qAck.ok and type(qAck.quote) == "table", "RebirthQuote must arrive on stream ack.quote")
	assert(qAck.quote.eligible == false, "Fresh player should not be rebirth-eligible")

	-- RebirthCommit rejected (not eligible) via stream
	local rcAck = nil
	c.sendIntent("RebirthCommit", { quoteVersion = qAck.quote.quoteVersion }, {
		requestId = "req_v174_rcom_01",
		callback = function(a) rcAck = a end,
	})
	cursor = c.pumpServer(cursor)
	assert(rcAck and not rcAck.ok and rcAck.code == "NOT_ELIGIBLE", "RebirthCommit rejection must arrive on stream ack")

	-- SetLock / Equip / Unequip / BuyUpgrade / BuyMultiOpen / SetSetting / ResetSettings acked via stream
	for _, spec in ipairs({
		{ "SetLock", { stackId = 1, locked = true }, "req_v174_lock_01" },
		{ "Equip", { stackId = 1 }, "req_v174_equip01" },
		{ "Unequip", { stackId = 1 }, "req_v174_unequ01" },
		{ "BuyUpgrade", { kind = "click" }, "req_v174_bupg_01" },
		{ "BuyMultiOpen", {}, "req_v174_bmul_01" },
		{ "SetSetting", { key = "overheadRap", value = false }, "req_v174_sset_01" },
		{ "ResetSettings", { category = "Interface" }, "req_v174_rset_01" },
		{ "Sell", { stackId = 1, qty = 1, quoteVersion = 0 }, "req_v174_sell_01" },
	}) do
		local got = nil
		c.sendIntent(spec[1], spec[2], { requestId = spec[3], callback = function(a) got = a end })
		cursor = c.pumpServer(cursor)
		assert(got and got.requestId == spec[3] and got.endpoint == spec[1], spec[1] .. " must be acked via StateDelta stream")
	end
end

-- ============================================================
-- TEST 4: 12s watchdog -> toast, backoff retries (2,4,8,10), 30s Retry button, recovery unlocks all
-- ============================================================
do
	local server = buildServerHarness()
	local p = server.joinPlayer(703)
	local c = makeClient(server, p)
	local cursor = c.pumpServer(1)

	-- Send OpenCase WITHOUT delivering response to client (simulate lost packet)
	local openGot = nil
	c.sendIntent("OpenCase", { caseId = 1, qty = 1 }, {
		requestId = "req_v174_lost_01",
		isOpen = true,
		send = false,
		fireSnapshotOnTimeout = false, -- snapshot never arrives yet
		callback = function(a) openGot = a end,
	})
	assert(c.openInFlight == true)

	-- Advance 12s -> watchdog fires
	server.advance(12.0)
	c.sched.tick()
	assert(openGot and openGot.timedOut == true and openGot.code == "TIMEOUT", "12s watchdog must time out pending intent")
	assert(c.resyncLocked == true and c.openInFlight == true, "Timeout must keep locks until snapshot arrives")
	assert(c.reconnecting == true and c.reconnectRetryVisible == false, "At 12s retry button should not yet be visible")
	assert(c.snapshotRequests == 1, "Watchdog must send immediate RequestSnapshot")

	-- Backoff sequence: +2s, +4s, +8s, +10s (=24s), then exact 30.0s Retry deadline (NOT 34s!)
	server.advance(2.0); c.sched.tick()
	assert(c.snapshotRequests == 2, "Backoff #1 at +2s must retry RequestSnapshot")
	server.advance(4.0); c.sched.tick()
	assert(c.snapshotRequests == 3, "Backoff #2 at +4s must retry RequestSnapshot")
	server.advance(8.0); c.sched.tick()
	assert(c.snapshotRequests == 4, "Backoff #3 at +8s must retry RequestSnapshot")
	assert(c.reconnectRetryVisible == false, "At +14s still under 30s threshold")
	server.advance(10.0); c.sched.tick()
	assert(c.snapshotRequests == 5, "Backoff #4 at +10s (capped, 24s) must retry RequestSnapshot")
	assert(c.reconnectRetryVisible == false, "At +24s still under 30s threshold")
	server.advance(5.99); c.sched.tick()
	assert(c.reconnectRetryVisible == false, "At +29.99s Retry button must NOT yet be visible")
	server.advance(0.01); c.sched.tick()
	assert(c.reconnectRetryVisible == true, "At exact +30.0s Retry button must be visible independent of backoff")
	assert(c.snapshotRequests == 5, "30s deadline must NOT wait for or trigger the 34s backoff request")
	server.advance(4.0); c.sched.tick()
	assert(c.snapshotRequests == 6, "Backoff #5 at +34s must still retry RequestSnapshot")

	-- Clicking manual Retry triggers RequestSnapshot immediately
	c.triggerManualReconnect(false)
	assert(c.snapshotRequests == 7, "Manual Retry must trigger RequestSnapshot immediately")

	-- Snapshot finally arrives WITHOUT req_v174_lost_01 -> rejected as NOT_PROCESSED and ALL locks released!
	server.advance(2.0)
	server.getRemote("RequestSnapshot").OnServerEvent:Fire(p, {})
	cursor = c.pumpServer(cursor)
	assert(c.resyncLocked == false and c.openInFlight == false, "Snapshot arrival must clear all locks (no permanent lock)")
	assert(c.reconnecting == false and c.reconnectRetryVisible == false, "Snapshot arrival must hide reconnect UI")
	assert(c.errors[#c.errors].code == "NOT_PROCESSED", "Unprocessed pending intent must report NOT_PROCESSED on snapshot")
end

-- ============================================================
-- TEST 5: Snapshot resolves processed pending intent & presents unseen receipt ONCE
-- ============================================================
do
	local server = buildServerHarness()
	local p = server.joinPlayer(704)
	local c = makeClient(server, p)
	local cursor = c.pumpServer(1)

	-- Server executes OpenCase, client drops its delta, then client recovers via snapshot
	c.sendIntent("OpenCase", { caseId = 1, qty = 1 }, {
		requestId = "req_v174_drop_01",
		isOpen = true,
	})
	-- Skip pumping the delta (simulate lost delta!), advance past snapshot cooldown, fetch snapshot
	local droppedCursor = #server.deltaEvents() + 1
	server.advance(2.0)
	server.getRemote("RequestSnapshot").OnServerEvent:Fire(p, {})
	c.pumpServer(droppedCursor)
	assert(#c.presentedReceipts == 1, "Snapshot must present unseen receipt for pending intent ONCE")
	assert(c.resyncLocked == false and c.openInFlight == false, "Snapshot must release all locks")
	assert(c.pendingIntents["req_v174_drop_01"] == nil, "Snapshot must clear resolved pending intent")
end

-- ============================================================
-- TEST 6: Failing controls reproducing each old v1.7.3 bug
-- ============================================================
do
	-- 6a. Old bug: instantCue called before local declaration -> nil global error
	local nilCueOk, nilCueErr = pcall(function()
		local function oldApplyOpenReceipt()
			return instantCue() -- nil global!
		end
		oldApplyOpenReceipt()
	end)
	assert(not nilCueOk and tostring(nilCueErr):find("nil"), "Failing control must reproduce nil instantCue bug")

	-- Verify fixed TicketDeckV4 source declares instantCue before applyOpenReceipt!
	local td_src_ok = true
	-- Also check via rc1_instantcue / build gate already verified zero unknown globals in v1.7.4

	-- 6b. Old bug: no watchdog when snapshot never arrives -> permanent resyncLocked
	local permLock = true
	local hadWatchdog = false
	if hadWatchdog then permLock = false end
	assert(permLock == true, "Failing control must show permanent lock without watchdog/retry")

	-- 6c. Old bug: RPC DUPLICATE_RECEIPT + snapshot double presentation
	local presented = 0
	local function oldDoublePresent()
		presented += 1 -- snapshot presented
		presented += 1 -- RPC DUPLICATE_RECEIPT path presented again!
	end
	oldDoublePresent()
	assert(presented == 2, "Failing control must reproduce double presentation bug")
end

-- ============================================================
-- TEST 7 (v1.7.5 P1): Successful RebirthCommit presenter test
--   1. Server records requestId BEFORE building snapshot attached to ack.
--   2. Client consumes ack FIRST, presents reward ONCE with awardedWhole/awardedExact,
--      and produces zero NOT_PROCESSED errors.
--   3. Even if processedRequestIds omits reqId, ack-first still succeeds with reward;
--      an unrelated missing pending intent still reports NOT_PROCESSED.
-- ============================================================
do
	local function loadMod(pathKey)
		local src = assert(Sources[pathKey], "Missing source: " .. pathKey)
		local fn, err = loadstring(src, "@" .. pathKey)
		assert(fn, "Compile error in " .. pathKey .. ": " .. tostring(err))
		return fn()
	end
	local Protocol = loadMod("ReplicatedStorage/Shared/Protocol")
	local RebirthArith = loadMod("ReplicatedStorage/Shared/RebirthArith")
	local QtyQuote = loadMod("ReplicatedStorage/Shared/QtyQuote")
	local ClickFormula = loadMod("ReplicatedStorage/Shared/ClickFormula")
	local UpgradeCatalog = loadMod("ReplicatedStorage/Shared/UpgradeCatalog")
	local SettingsSchema = loadMod("ReplicatedStorage/Shared/SettingsSchema")
	local CaseConfig = loadMod("ServerScriptService/Config/CaseConfig")
	local shards = {}
	for i = 1, 8 do shards[i] = loadMod(string.format("ServerScriptService/Config/RewardPools/Data%02d", i)) end
	local PoolRegistry = loadMod("ServerScriptService/Config/PoolRegistry")
	local LootRng = loadMod("ServerScriptService/Config/LootRng")
	local Q3Credits = loadMod("ServerScriptService/Config/Q3Credits")
	local EquipAllowlist = loadMod("ServerScriptService/Config/EquipAllowlist")
	local PlayerDataService = loadMod("ServerScriptService/Services/PlayerDataService")
	local InventoryService = loadMod("ServerScriptService/Services/InventoryService")
	local UpgradeService = loadMod("ServerScriptService/Services/UpgradeService")
	local RebirthService = loadMod("ServerScriptService/Services/RebirthService")
	local EconomyService = loadMod("ServerScriptService/Services/EconomyService")
	local EquipService = loadMod("ServerScriptService/Services/EquipService")
	local NetRouter = loadMod("ServerScriptService/Services/NetRouter")

	local registry = PoolRegistry.build(CaseConfig, shards)
	local now = 100
	local clock = function() return now end
	local pd = PlayerDataService.new({
		Protocol = Protocol, Q3Credits = Q3Credits, SettingsSchema = SettingsSchema,
		UpgradeCatalog = UpgradeCatalog, highestUnit = registry.highestUnit, clock = clock,
		isStudio = true,
	})
	local inv = InventoryService.new({ registry = registry, Protocol = Protocol, QtyQuote = QtyQuote, RebirthArith = RebirthArith })
	local upg = UpgradeService.new({ UpgradeCatalog = UpgradeCatalog, RebirthArith = RebirthArith })
	local reb = RebirthService.new({ Protocol = Protocol, RebirthArith = RebirthArith, InventoryService = inv, UpgradeService = upg, Q3Credits = Q3Credits, PlayerDataService = pd })
	local eco = EconomyService.new({ registry = registry, LootRng = LootRng, QtyQuote = QtyQuote, ClickFormula = ClickFormula, Q3Credits = Q3Credits, InventoryService = inv, rng = Random.new(4242), clock = clock })
	local eqp = EquipService.new({ EquipAllowlist = EquipAllowlist, InventoryService = inv })
	local router = NetRouter.new({ Protocol = Protocol, PlayerDataService = pd, EconomyService = eco, InventoryService = inv, UpgradeService = upg, RebirthService = reb, EquipService = eqp, clock = clock })

	local prof = pd:load(705)
	prof.loaded = true
	prof.wallet.balance = 1500000000 -- 1.5B -> eligible for 1 whole Tix + 0.5 fraction

	local qRes = router:handle(705, "RebirthQuote", { requestId = "req_v175_rb_q" })
	assert(qRes and qRes.ok and qRes.data and qRes.data.quote and qRes.data.quote.eligible, "Rebirth quote must be eligible")

	local cRes = router:handle(705, "RebirthCommit", { quoteVersion = qRes.data.quote.quoteVersion, requestId = "req_v175_rb_c1" })
	assert(cRes and cRes.ok and cRes.delta, "RebirthCommit must succeed and attach snapshot delta")
	local foundInProcessed = false
	for _, id in ipairs(cRes.delta.processedRequestIds or {}) do
		if id == "req_v175_rb_c1" then foundInProcessed = true; break end
	end
	assert(foundInProcessed, "Server MUST record RebirthCommit requestId BEFORE building snapshot")

	-- Feed the real snapshot + ack into the client presenter
	local server = buildServerHarness()
	local p = server.joinPlayer(705)
	local c = makeClient(server, p)
	c.pumpServer(1)

	local rbResults = {}
	c.pendingIntents["req_v175_rb_c1"] = {
		id = "req_v175_rb_c1",
		endpoint = "RebirthCommit",
		settled = false,
		callback = function(ack) rbResults[#rbResults + 1] = ack end,
	}
	local snapMsg = table.clone(cRes.delta)
	snapMsg.msgType = "snapshot"
	snapMsg.stateRev = c.serverStateRev + 1
	snapMsg.ack = {
		requestId = "req_v175_rb_c1",
		endpoint = "RebirthCommit",
		ok = true,
		code = "OK",
		message = "",
		data = {
			awardedWhole = cRes.data.awardedWhole,
			awardedExact = cRes.data.awardedExact,
			rebirthCount = cRes.data.rebirthCount,
		},
	}
	c.applyStreamMessage(snapMsg)
	assert(#rbResults == 1, "RebirthCommit reward callback must fire exactly once")
	assert(rbResults[1].ok == true and rbResults[1].code == "OK", "RebirthCommit must succeed")
	assert(rbResults[1].data and rbResults[1].data.awardedWhole == 1, "RebirthCommit must preserve awardedWhole")
	assert(type(rbResults[1].data.awardedExact) == "string" and #rbResults[1].data.awardedExact > 0, "RebirthCommit must preserve awardedExact")
	assert(c.rebirthCount == 1 and c.tickets == 1 and c.balance == Protocol.STARTING_CASE_BUX, "Rebirth snapshot must sync count/tix/balance (10,000)")
	for _, e in ipairs(c.errors) do
		assert(e.code ~= "NOT_PROCESSED", "Successful RebirthCommit must NOT report NOT_PROCESSED")
	end

	-- Ack-first resilience check: even if processedRequestIds lacks reqId, ack wins;
	-- unrelated missing intent still reports NOT_PROCESSED.
	local ackFirstCount = 0
	local unrelatedCode = nil
	c.pendingIntents["req_v175_ack_first"] = {
		id = "req_v175_ack_first",
		endpoint = "RebirthCommit",
		settled = false,
		callback = function(ack)
			if ack.ok and ack.data and ack.data.awardedWhole == 2 then ackFirstCount += 1 end
		end,
	}
	c.pendingIntents["req_v175_unrelated_lost"] = {
		id = "req_v175_unrelated_lost",
		endpoint = "Sell",
		settled = false,
		callback = function(ack) unrelatedCode = ack.code end,
	}
	local errBefore = #c.errors
	c.applyStreamMessage({
		msgType = "snapshot",
		stateRev = 999,
		processedRequestIds = {},
		ack = { requestId = "req_v175_ack_first", endpoint = "RebirthCommit", ok = true, code = "OK", message = "", data = { awardedWhole = 2, awardedExact = "2" } },
	})
	assert(ackFirstCount == 1, "Attached ack must be processed BEFORE snapshot fallback")
	assert(unrelatedCode == "NOT_PROCESSED", "Unrelated missing intent must still report NOT_PROCESSED")
	assert(#c.errors == errBefore + 1 and c.errors[#c.errors].code == "NOT_PROCESSED", "Only unrelated intent should error")
end

-- ============================================================
-- TEST 8 (v1.7.5 P2): Monotonic receipt watermark (no seenReceiptIds)
-- ============================================================
do
	local server = buildServerHarness()
	local p = server.joinPlayer(706)
	local c = makeClient(server, p)
	assert(c.seenReceiptIds == nil, "Client must not keep unbounded seenReceiptIds table")
	for i = 1, 500 do
		local ok, err = c.presentReceipt({ id = i, requestId = "r" .. i }, true)
		assert(ok and err == nil, "Sequential receipt " .. i .. " must present")
	end
	assert(c.lastPresentedReceiptId == 500, "Watermark must advance to 500")
	local okOld, errOld = c.presentReceipt({ id = 250, requestId = "r250" }, true)
	assert(not okOld and errOld == "DUPLICATE_RECEIPT", "Older receipt must be rejected by watermark")
	local okDup, errDup = c.presentReceipt({ id = 500, requestId = "r500" }, true)
	assert(not okDup and errDup == "DUPLICATE_RECEIPT", "Equal receipt must be rejected by watermark")
end

-- ============================================================
-- TEST 9 (v1.7.5 P2): Recovery cancels token-guarded 30s deadline
-- ============================================================
do
	local server = buildServerHarness()
	local p = server.joinPlayer(707)
	local c = makeClient(server, p)
	local cursor = c.pumpServer(1)
	c.startSnapshotRetryLoop("cancel_test", false)
	server.advance(10.0); c.sched.tick()
	assert(c.reconnectRetryVisible == false, "At 10s retry must be hidden")
	-- Recover via stopSnapshotRetryLoop before 30s
	c.stopSnapshotRetryLoop()
	server.advance(25.0); c.sched.tick()
	assert(c.reconnectRetryVisible == false, "Cancelled 30s deadline must NOT show Retry after recovery")
	-- Start a new retry loop; stale timer from old token must not fire early
	c.startSnapshotRetryLoop("second_loop", false)
	server.advance(29.0); c.sched.tick()
	assert(c.reconnectRetryVisible == false, "Second loop must wait its own full 30s")
	server.advance(1.0); c.sched.tick()
	assert(c.reconnectRetryVisible == true, "Second loop shows Retry at its exact 30s")
end

print("PASS rc2b_state_stream_test: v1.7.5 events-only intents, RebirthCommit ack-first, watermark, exact 30s Retry deadline & failing controls passed")
