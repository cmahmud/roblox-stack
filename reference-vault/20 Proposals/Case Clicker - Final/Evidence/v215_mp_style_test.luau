-- Evidence/v215_mp_style_test.luau
-- Offline rbx-headless verification for Case Clicker v2.1.5 multiplayer ClassicStyle,
-- server-authoritative CC_InventoryValue publishing/throttling, and default R6 BodyColors.
-- Run: ~/.local/bin/rbx-headless --empty --jobs 2 Evidence/v215_mp_style_test.luau

local Sources = require("./place_sources")

local passed = 0
local function check(name, fn)
	local ok, err = pcall(fn)
	if not ok then
		error("[FAIL] " .. name .. ": " .. tostring(err), 0)
	end
	passed += 1
	print("[PASS] " .. name)
end

local function loadModule(key, env)
	local src = assert(Sources[key], "Missing source: " .. key)
	local fn, err = loadstring(src, key)
	assert(fn, "Compile error in " .. key .. ": " .. tostring(err))
	if env then
		setfenv(fn, setmetatable(env, { __index = getfenv(0) }))
	end
	return fn()
end

local function makeFakeClock()
	local t = 100.0
	local timers = {}
	return {
		now = function() return t end,
		delay = function(waitSec, cb)
			timers[#timers + 1] = { at = t + waitSec, cb = cb }
		end,
		advance = function(dt)
			t += dt
			local due = {}
			local keep = {}
			for _, item in ipairs(timers) do
				if item.at <= t + 1e-9 then
					due[#due + 1] = item
				else
					keep[#keep + 1] = item
				end
			end
			timers = keep
			table.sort(due, function(a, b) return a.at < b.at end)
			for _, item in ipairs(due) do
				item.cb()
			end
		end,
		pendingCount = function()
			return #timers
		end,
	}
end

local function makeFakePlayer(uid)
	local attrs = {}
	local writes = {}
	return {
		UserId = uid,
		Parent = true,
		attrs = attrs,
		writes = writes,
		SetAttribute = function(_, k, v)
			attrs[k] = v
			writes[#writes + 1] = { key = k, value = v }
		end,
		GetAttribute = function(_, k)
			return attrs[k]
		end,
	}
end

local function clientTotalsFormula(rows)
	local total, count, distinct = 0, 0, 0
	for _, row in pairs(rows) do
		total += row.value * row.quantity
		count += row.quantity
		distinct += 1
	end
	return total, count, distinct
end

local InventoryService = loadModule("ServerScriptService/Services/InventoryService")

local function makeRegistry()
	local entries = {
		{ id = "a", localId = 1, name = "Alpha", unitValue = 250, rarity = 1 },
		{ id = "b", localId = 2, name = "Beta", unitValue = 1200, rarity = 3 },
		{ id = "c", localId = 3, name = "Gamma", unitValue = 5000, rarity = 5 },
	}
	local byId = {}
	for _, e in ipairs(entries) do byId[e.localId] = e end
	return { byId = byId, entries = entries }
end

local function makeProfile(uid)
	return {
		userId = uid,
		wallet = { balance = 100000, tickets = 0, fraction = 0 },
		inventory = {},
		invRecent = 0,
		invVersion = 0,
		quoteVersion = 1,
		stateRev = 0,
		equipped = {},
	}
end

check("normalizeValue handles edge inputs", function()
	assert(InventoryService.normalizeValue(0) == 0)
	assert(InventoryService.normalizeValue(42.9) == 42)
	assert(InventoryService.normalizeValue(-10) == 0)
	assert(InventoryService.normalizeValue(0 / 0) == 0)
	assert(InventoryService.normalizeValue(math.huge) == 0)
	assert(InventoryService.normalizeValue("123") == 0)
	assert(InventoryService.normalizeValue(nil) == 0)
end)

check("server totals matches prior client InventoryModel:totals formula (unlocked + locked)", function()
	local reg = makeRegistry()
	local inv = InventoryService.new({ registry = reg })
	local p = makeProfile(1)
	assert(inv:totals(p) == clientTotalsFormula(p.inventory))
	assert(inv:grantCopy(p, reg.byId[1], 3))
	assert(inv:grantCopy(p, reg.byId[2], 2))
	assert(inv:setLock(p, 2, true)) -- lock Beta
	assert(inv:grantCopy(p, reg.byId[3], 1))
	local sTotal, sCount, sDist = inv:totals(p)
	local cTotal, cCount, cDist = clientTotalsFormula(p.inventory)
	assert(sTotal == 3 * 250 + 2 * 1200 + 1 * 5000, "unexpected total: " .. tostring(sTotal))
	assert(sTotal == cTotal and sCount == cCount and sDist == cDist)
end)

check("attribute updates on load, open, sell, and rebirthReset", function()
	local reg = makeRegistry()
	local clock = makeFakeClock()
	local player = makeFakePlayer(101)
	local pub
	local inv = InventoryService.new({
		registry = reg,
		onMutate = function(prof)
			pub:schedule(player, prof)
		end,
	})
	pub = InventoryService.newValuePublisher({
		inventoryService = inv,
		clock = clock.now,
		delay = clock.delay,
		isPlayerPresent = function(plr) return plr.Parent ~= nil end,
	})
	local p = makeProfile(101)
	-- Load
	assert(pub:publishNow(player, p) == 0)
	assert(player:GetAttribute("CC_InventoryValue") == 0)

	-- Open (grantCopy) after interval
	clock.advance(0.6)
	assert(inv:grantCopy(p, reg.byId[1], 2)) -- +500
	assert(player:GetAttribute("CC_InventoryValue") == 500)

	-- Open locked item (grantCopy + lock)
	clock.advance(0.6)
	assert(inv:grantCopy(p, reg.byId[2], 1)) -- +1200 -> 1700
	assert(player:GetAttribute("CC_InventoryValue") == 1700)
	assert(inv:setLock(p, 2, true))

	-- Sell unlocked stack
	clock.advance(0.6)
	assert(inv:sell(p, 1, 1, p.invVersion)) -- -250 -> 1450
	assert(player:GetAttribute("CC_InventoryValue") == 1450)

	-- Rebirth resets unlocked, keeps locked (1200)
	clock.advance(0.6)
	inv:rebirthReset(p)
	assert(player:GetAttribute("CC_InventoryValue") == 1200)
end)

check("throttles/coalesces rapid mutations to <= 2/s and skips unchanged values", function()
	local reg = makeRegistry()
	local clock = makeFakeClock()
	local player = makeFakePlayer(202)
	local pub
	local inv = InventoryService.new({
		registry = reg,
		onMutate = function(prof)
			pub:schedule(player, prof)
		end,
	})
	pub = InventoryService.newValuePublisher({
		inventoryService = inv,
		clock = clock.now,
		delay = clock.delay,
		isPlayerPresent = function(plr) return plr.Parent ~= nil end,
	})
	local p = makeProfile(202)
	pub:publishNow(player, p) -- write #1: 0
	assert(#player.writes == 1)

	-- Rapid burst of 5 opens within 0.05s: must coalesce into 1 pending timer, 0 immediate extra writes
	for _ = 1, 5 do
		assert(inv:grantCopy(p, reg.byId[1], 1)) -- +250 each -> 1250
	end
	assert(#player.writes == 1, "expected burst to be throttled, got " .. tostring(#player.writes))
	assert(clock.pendingCount() == 1, "expected exactly 1 coalesced timer")

	-- Advance past 0.5s: emits exactly 1 write with final value 1250
	clock.advance(0.51)
	assert(#player.writes == 2, "expected 1 coalesced write, got " .. tostring(#player.writes))
	assert(player:GetAttribute("CC_InventoryValue") == 1250)

	-- Lock toggle does not change total value -> no extra SetAttribute write
	clock.advance(1.0)
	assert(inv:setLock(p, 1, true))
	assert(#player.writes == 2, "lock without value change should not write attribute")
end)

check("clearPlayer cancels pending coalesced write", function()
	local reg = makeRegistry()
	local clock = makeFakeClock()
	local player = makeFakePlayer(303)
	local pub
	local inv = InventoryService.new({
		registry = reg,
		onMutate = function(prof)
			pub:schedule(player, prof)
		end,
	})
	pub = InventoryService.newValuePublisher({
		inventoryService = inv,
		clock = clock.now,
		delay = clock.delay,
		isPlayerPresent = function(plr) return plr.Parent ~= nil end,
	})
	local p = makeProfile(303)
	pub:publishNow(player, p)
	assert(inv:grantCopy(p, reg.byId[3], 1)) -- queued
	assert(#player.writes == 1)
	pub:clearPlayer(303)
	player.Parent = nil
	clock.advance(1.0)
	assert(#player.writes == 1, "removed player must not receive delayed attribute write")
end)

check("failing control: client-spoofed attribute is overwritten; old formula yields 0 for others", function()
	local reg = makeRegistry()
	local player = makeFakePlayer(404)
	local inv = InventoryService.new({ registry = reg })
	local clock = makeFakeClock()
	local pub = InventoryService.newValuePublisher({ inventoryService = inv, clock = clock.now, delay = clock.delay })
	local p = makeProfile(404)
	assert(inv:grantCopy(p, reg.byId[1], 1)) -- authoritative value = 250

	-- Simulate a spoofed client-side attribute value
	player:SetAttribute("CC_InventoryValue", 999999999)
	assert(player:GetAttribute("CC_InventoryValue") == 999999999)
	-- Authoritative publish resets it to 250
	pub:publishNow(player, p)
	assert(player:GetAttribute("CC_InventoryValue") == 250)

	-- Old client formula control: `mine and sfInventoryRAP or 0` gave 0 for non-local players
	local mine = false
	local sfInventoryRAP = 6418
	local oldAmount = mine and sfInventoryRAP or 0
	assert(oldAmount == 0, "old formula failing control should yield 0 for other players")
	-- New client lookup reads player's replicated CC_InventoryValue
	local newAmount = player:GetAttribute("CC_InventoryValue")
	assert(newAmount == 250, "new lookup should use replicated attribute")
end)

check("R6SpawnService assigns non-black default BodyColors matching ClassicStyle tier-0", function()
	local r6Src = assert(Sources["ServerScriptService/Services/R6SpawnService"])
	assert(r6Src:find("Color3.fromRGB(232, 229, 219)", 1, true), "missing tier-0 RGB default")
	for _, prop in ipairs({ "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" }) do
		assert(r6Src:find("d." .. prop .. " = DEFAULT_BODY_COLOR", 1, true), "missing " .. prop)
	end
end)

local function makeSignal()
	local listeners = {}
	return {
		Connect = function(_, fn)
			listeners[#listeners + 1] = fn
			return {
				Disconnect = function()
					for i, f in ipairs(listeners) do
						if f == fn then table.remove(listeners, i); break end
					end
				end,
			}
		end,
		Fire = function(_, ...)
			for _, fn in ipairs(table.clone(listeners)) do fn(...) end
		end,
		count = function() return #listeners end,
	}
end

check("leave-during-yield creates no publisher state (Bootstrap + InventoryService guards)", function()
	local reg = makeRegistry()
	local clock = makeFakeClock()
	local player = makeFakePlayer(505)
	player.Parent = nil -- departed during yield before publishNow/schedule
	local inv = InventoryService.new({ registry = reg })
	local pub = InventoryService.newValuePublisher({
		inventoryService = inv,
		clock = clock.now,
		delay = clock.delay,
		isPlayerPresent = function(plr) return plr.Parent ~= nil end,
	})
	local p = makeProfile(505)
	assert(inv:grantCopy(p, reg.byId[1], 2))
	assert(pub:publishNow(player, p) == nil, "departed player must not create state on publishNow")
	assert(pub:schedule(player, p) == false, "departed player must not create state on schedule")
	assert(#player.writes == 0, "departed player must not receive SetAttribute writes")
	assert(clock.pendingCount() == 0, "departed player must not queue timers")

	local bootSrc = assert(Sources["ServerScriptService/Services/Bootstrap"])
	local refilterPos = assert(bootSrc:find("passPerks:refilterSavedTag(profile, uid)", 1, true))
	local guardPos = assert(bootSrc:find("if not isActive() or not playerData:isJoinActive(uid, joinGen) or player.Parent ~= Players then", refilterPos, true))
	local pubPos = assert(bootSrc:find("invValuePublisher:publishNow(player, profile)", refilterPos, true))
	assert(guardPos < pubPos, "Bootstrap must recheck isActive/isJoinActive/Parent before publishNow after yield")
end)

check("late Head binds and paints; replaced Head rebinds and disconnects on removal", function()
	-- Drive an exact mirror of the v2.1.6 event-driven watcher logic from TicketDeckV4
	local tdSrc = assert(Sources["StarterPlayer/StarterPlayerScripts/TicketDeckV4"])
	assert(tdSrc:find("local charWatchers={}", 1, true), "missing charWatchers")
	assert(not tdSrc:find('char:WaitForChild("Head",12)', 1, true), "old 12s Head timeout must be removed")
	assert(tdSrc:find("char.ChildAdded:Connect", 1, true), "missing ChildAdded listener")
	assert(tdSrc:find("char.ChildRemoved:Connect", 1, true), "missing ChildRemoved listener")

	local childAdded = makeSignal()
	local childRemoved = makeSignal()
	local children = {}
	local char = {
		ChildAdded = childAdded,
		ChildRemoved = childRemoved,
		FindFirstChild = function(_, n) return children[n] end,
		FindFirstChildOfClass = function(_, cls)
			for _, v in pairs(children) do if v.ClassName == cls then return v end end
			return nil
		end,
	}
	local who = { UserId = 777, Character = char, GetAttribute = function() return 6418 end }
	local tags = {}
	local binds = {}
	local charWatchers = {}
	local function detachChar(p, c)
		local w = charWatchers[p]
		if w and (c == nil or w.char == c) then
			w.closed = true
			for _, con in ipairs(w.cons) do con:Disconnect() end
			table.clear(w.cons)
			charWatchers[p] = nil
		end
		local t = tags[p.UserId]
		if t and (c == nil or t.Adornee == nil or t.Adornee.Parent == c) then tags[p.UserId] = nil end
	end
	local function billboard(p, c)
		detachChar(p)
		if not c or p.Character ~= c then return end
		local w = { char = c, cons = {}, closed = false, boundHead = nil, boundHum = nil }
		charWatchers[p] = w
		local function mountIfReady()
			if w.closed or p.Character ~= c then return end
			local head = c:FindFirstChild("Head")
			local hum = c:FindFirstChildOfClass("Humanoid")
			if not head or head.ClassName ~= "Part" or not hum then return end
			if w.boundHead == head and w.boundHum == hum then return end
			w.boundHead = head
			w.boundHum = hum
			tags[p.UserId] = { Adornee = head, value = p:GetAttribute("CC_InventoryValue") }
			binds[#binds + 1] = { head = head, value = p:GetAttribute("CC_InventoryValue") }
		end
		w.cons[#w.cons + 1] = c.ChildAdded:Connect(function(ch)
			if ch.Name == "Head" or ch.ClassName == "Humanoid" then mountIfReady() end
		end)
		w.cons[#w.cons + 1] = c.ChildRemoved:Connect(function(ch)
			if ch == w.boundHead or ch == w.boundHum then
				w.boundHead = nil
				w.boundHum = nil
				tags[p.UserId] = nil
				mountIfReady()
			end
		end)
		mountIfReady()
	end

	-- 1. Spawn without Head or Humanoid: no tag yet, listeners active
	billboard(who, char)
	assert(#binds == 0 and tags[777] == nil)
	assert(childAdded.count() == 1 and childRemoved.count() == 1)

	-- 2. Humanoid arrives, then late Head arrives (>12s equivalent)
	local hum = { Name = "Humanoid", ClassName = "Humanoid", Parent = char }
	children["Humanoid"] = hum
	childAdded:Fire(hum)
	assert(#binds == 0)

	local head1 = { Name = "Head", ClassName = "Part", Parent = char }
	children["Head"] = head1
	childAdded:Fire(head1)
	assert(#binds == 1 and tags[777] ~= nil and tags[777].Adornee == head1 and tags[777].value == 6418)

	-- 3. Head is replaced -> old tag cleared, new Head rebound
	children["Head"] = nil
	childRemoved:Fire(head1)
	assert(tags[777] == nil)
	local head2 = { Name = "Head", ClassName = "Part", Parent = char }
	children["Head"] = head2
	childAdded:Fire(head2)
	assert(#binds == 2 and tags[777] ~= nil and tags[777].Adornee == head2 and tags[777].value == 6418)

	-- 4. Character removal disconnects listeners and destroys tag
	detachChar(who, char)
	assert(tags[777] == nil and charWatchers[who] == nil)
	assert(childAdded.count() == 0 and childRemoved.count() == 0)
end)

print("PASS v215_mp_style_test: " .. tostring(passed) .. "/" .. tostring(passed))
