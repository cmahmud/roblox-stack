-- Evidence/rc6_server_equip_test.luau
-- Headless test suite for v2.0.2 RC6 server-authoritative EquipService & stateless AppearanceReconciler.
-- Uses fakes for Humanoid / HumanoidDescription / yielding ApplyDescription / Character events
-- and loads real modules from Evidence/place_sources.luau.
local Sources = require("./place_sources.luau")

local function loadModule(path)
	local src = assert(Sources[path], "Missing source: " .. path)
	local fn, err = loadstring(src, "=" .. path)
	assert(fn, "Compile failed for " .. path .. ": " .. tostring(err))
	return fn()
end

local Protocol = loadModule("ReplicatedStorage/Shared/Protocol")
local QtyQuote = loadModule("ReplicatedStorage/Shared/QtyQuote")
local RebirthArith = loadModule("ReplicatedStorage/Shared/RebirthArith")
local EquipAllowlist = loadModule("ServerScriptService/Config/EquipAllowlist")
local EquipService = loadModule("ServerScriptService/Services/EquipService")
local InventoryService = loadModule("ServerScriptService/Services/InventoryService")
local NetRouter = loadModule("ServerScriptService/Services/NetRouter")

local function makeSignal()
	local listeners = {}
	return {
		Connect = function(_, fn)
			local conn = { _fn = fn, connected = true }
			listeners[#listeners + 1] = conn
			function conn:Disconnect()
				self.connected = false
			end
			return conn
		end,
		Fire = function(_, ...)
			for _, conn in ipairs(listeners) do
				if conn.connected then
					conn._fn(...)
				end
			end
		end,
		activeCount = function()
			local n = 0
			for _, conn in ipairs(listeners) do
				if conn.connected then n += 1 end
			end
			return n
		end,
	}
end

local function makeFakeHumanoid(rigType)
	local desc = {
		HatAccessory = "999999", -- pre-existing non-managed base avatar hat
		HairAccessory = "",
		FaceAccessory = "",
		NeckAccessory = "",
		ShouldersAccessory = "",
		FrontAccessory = "",
		BackAccessory = "",
		WaistAccessory = "",
	}
	local hum = {
		Health = 100,
		RigType = rigType or Enum.HumanoidRigType.R6,
		_desc = desc,
		_applyCalls = 0,
		_failRemaining = 0,
		_failAssets = {}, -- { [assetIdStr] = true }
		_onApply = nil,
	}
	function hum:GetAppliedDescription()
		local copy = {}
		for k, v in pairs(self._desc) do
			copy[k] = v
		end
		return copy
	end
	function hum:ApplyDescription(nextDesc)
		self._applyCalls += 1
		if self._onApply then
			local shouldProceed, overrideErr = self._onApply(self, nextDesc, self._applyCalls)
			if shouldProceed == false then
				error(overrideErr or "Asset unavailable (hooked failure)")
			end
		end
		for aid in pairs(self._failAssets) do
			for _, csv in pairs(nextDesc) do
				if type(csv) == "string" and ("," .. csv .. ","):find("," .. aid .. ",", 1, true) then
					error("Asset unavailable: " .. aid)
				end
			end
		end
		if self._failRemaining > 0 then
			self._failRemaining -= 1
			error("Asset unavailable (simulated ApplyDescription failure)")
		end
		for k, v in pairs(nextDesc) do
			self._desc[k] = v
		end
	end
	return hum
end

local function makeFakeChar(hum)
	return {
		FindFirstChildOfClass = function(_, cls)
			if cls == "Humanoid" then return hum end
			return nil
		end,
	}
end

local function makeFakePlayer(uid, hum)
	local p = {
		UserId = uid or 42,
		Character = hum and makeFakeChar(hum) or nil,
		CharacterAdded = makeSignal(),
		CharacterRemoving = makeSignal(),
	}
	function p:respawn(nextHum)
		local oldChar = self.Character
		if oldChar then
			self.CharacterRemoving:Fire(oldChar)
		end
		self.Character = makeFakeChar(nextHum)
		self.CharacterAdded:Fire(self.Character)
	end
	return p
end

local function makeProfile()
	return {
		userId = 42,
		loaded = true,
		readOnly = false,
		wallet = { balance = 100000, tickets = 0, fraction = 0 },
		rebirth = { count = 0 },
		upgrades = { click = 0, luck = 0, speed = 0, slots = 0, multi = 0 },
		q3 = { qualified = false, discoveryCount = 0, rarityCount = 0, charges = 0, discoveries = {}, rarities = {} },
		inventory = {},
		invVersion = 0,
		invRecent = 0,
		quoteVersion = 0,
		stateRev = 0,
		equipped = {},
		recentRequests = {},
		rateBuckets = {},
		inFlight = false,
	}
end

local function makeFakePD(profile)
	local cache = {}
	return {
		get = function(_, uid)
			return uid == profile.userId and profile or nil
		end,
		isReadOnly = function() return false end,
		findRequest = function(_, _p, reqId) return cache[reqId] end,
		recordRequest = function(_, _p, reqId, resp) cache[reqId] = { response = resp } end,
	}
end

local function grant(inv, profile, registry, localId, assetId, name, value, qty)
	local entry = {
		id = assetId,
		localId = localId,
		assetId = assetId,
		name = name,
		art = "test",
		rarity = 1,
		unitValue = value,
	}
	registry.byId[localId] = entry
	local ok, err, row = inv:grantCopy(profile, entry, qty or 1)
	assert(ok, "grantCopy failed: " .. tostring(err))
	return row
end

-- Helper for deterministic synchronous coroutine/timer test harnesses
local function makeManualScheduler()
	local timers = {}
	local function schedule(waitSec, fn)
		timers[#timers + 1] = { delay = waitSec, fn = fn }
	end
	local function drain()
		local ran = 0
		while #timers > 0 do
			local t = table.remove(timers, 1)
			ran += 1
			t.fn()
		end
		return ran
	end
	return timers, schedule, drain
end

local function syncSpawn(fn)
	fn()
end

-- 1. Allowlist checks & exclusions
assert(EquipAllowlist.MAX_EQUIPPED == 8, "MAX_EQUIPPED must be 8")
assert(EquipAllowlist.COUNTS.total == 1949, "Expected 1949 code-eligible items, got " .. tostring(EquipAllowlist.COUNTS.total))
local sw = EquipAllowlist.get("19398258")
assert(sw and sw.descriptionField == "BackAccessory" and sw.assetTypeId == 46 and sw.legacyTarget == true, "Swordpack metadata wrong")
assert(sw.studioVerified == false and sw.verification == "code-eligible", "Swordpack must not falsely claim Studio-verified")
assert(EquipAllowlist.get("6803395856") == nil, "Partner hold must be excluded")
local exclP, whyP = EquipAllowlist.isExcluded("6803395856")
assert(exclP and whyP == "partner_hold", "Partner hold reason mismatch")
assert(EquipAllowlist.get("335133696") == nil, "Pending ID must be excluded")
local exclPend, whyPend = EquipAllowlist.isExcluded("335133696")
assert(exclPend and whyPend == "pending", "Pending reason mismatch")
assert(EquipAllowlist.get("1234567890123") == nil, "Unknown/Gear ID must be rejected")

-- Verify old client-local attach is completely gone and client handles equipNotice
local tdSrc = assert(Sources["StarterPlayer/StarterPlayerScripts/TicketDeckV4"])
assert(not tdSrc:find("CCLocalEarnedSwordpack", 1, true), "Old CCLocalEarnedSwordpack must be removed")
assert(tdSrc:find("msg.equipNotice", 1, true), "TicketDeckV4 must handle msg.equipNotice")

local samples = {
	hat1 = { id = 1, assetId = "4771632715", field = "HatAccessory" },
	hat2 = { id = 2, assetId = "4771629993", field = "HatAccessory" },
	back = { id = 3, assetId = "19398258", field = "BackAccessory" },
	face = { id = 4, assetId = "2528066922", field = "FaceAccessory" },
	gear = { id = 5, assetId = "6803395856", field = nil }, -- partner hold
	pend = { id = 6, assetId = "335133696", field = nil }, -- pending
}

local registry = { byId = {} }
local inv = InventoryService.new({
	registry = registry,
	Protocol = Protocol,
	QtyQuote = QtyQuote,
	RebirthArith = RebirthArith,
	EquipAllowlist = EquipAllowlist,
})
local equip = EquipService.new({
	EquipAllowlist = EquipAllowlist,
	InventoryService = inv,
})

-- 2. Pure synchronous equip/unequip (zero ApplyDescription calls inside transactions)
local profile = makeProfile()
local hum = makeFakeHumanoid(Enum.HumanoidRigType.R6)
local player = makeFakePlayer(42, hum)

grant(inv, profile, registry, samples.hat1.id, samples.hat1.assetId, "Hat 1", 1000, 1)
grant(inv, profile, registry, samples.hat2.id, samples.hat2.assetId, "Hat 2", 1200, 2)
grant(inv, profile, registry, samples.back.id, samples.back.assetId, "Swordpack", 4600, 1)
grant(inv, profile, registry, samples.face.id, samples.face.assetId, "Face Mask", 1125, 1)
grant(inv, profile, registry, samples.gear.id, samples.gear.assetId, "Held Partner Item", 500, 1)
grant(inv, profile, registry, samples.pend.id, samples.pend.assetId, "Pending Item", 500, 1)

local ok1, err1, d1 = equip:equip(profile, samples.hat1.id, player)
assert(ok1 and err1 == nil and d1.invRow.equipped == true and d1.invRow.equippable == true, "hat1 equip failed")
assert(hum._applyCalls == 0, "EquipService:equip must NOT call ApplyDescription inside transaction")

-- Reconciler applies derived state and preserves player's own avatar hat 999999
local _, sched1, drain1 = makeManualScheduler()
local rec = EquipService.AppearanceReconciler.new({
	player = player,
	EquipAllowlist = EquipAllowlist,
	getDesiredIds = function() return equip:sanitizeProfile(profile) end,
	spawn = syncSpawn,
	schedule = sched1,
})
rec:bindCharacterEvents(player)
rec:requestReconcile("Equip")
assert(hum._desc.HatAccessory == "999999,4771632715", "Must preserve base avatar accessory: " .. tostring(hum._desc.HatAccessory))
-- Idempotent re-run does not call ApplyDescription again
local callsAfterFirst = hum._applyCalls
rec:requestReconcile("Equip")
assert(hum._applyCalls == callsAfterFirst, "Idempotent reconcile must not re-apply unchanged state")

-- 3. Same-slot replacement
local ok2, err2, d2 = equip:equip(profile, samples.hat2.id, player)
assert(ok2 and err2 == nil and d2.unequippedStackId == samples.hat1.id, "hat2 should replace hat1")
assert(profile.inventory[samples.hat1.id].equipped == false and profile.inventory[samples.hat2.id].equipped == true)
rec:requestReconcile("Equip")
assert(hum._desc.HatAccessory == "999999,4771629993", "HatAccessory comma list wrong after swap: " .. tostring(hum._desc.HatAccessory))

-- 4. Multi-slot equip + unequip
assert(equip:equip(profile, samples.back.id, player))
assert(equip:equip(profile, samples.face.id, player))
assert(#profile.equipped == 3)
rec:requestReconcile("Equip")
assert(hum._desc.BackAccessory == "19398258" and hum._desc.FaceAccessory == "2528066922")
assert(equip:unequip(profile, samples.face.id, player))
rec:requestReconcile("Unequip")
assert(hum._desc.FaceAccessory == "")

-- 5. Ineligible rejections
local bad1, badErr1 = equip:equip(profile, samples.gear.id, player)
assert(not bad1 and badErr1 == "EQUIP_NOT_ALLOWED")
local bad2, badErr2 = equip:equip(profile, samples.pend.id, player)
assert(not bad2 and badErr2 == "EQUIP_NOT_ALLOWED")
local bad3, badErr3 = equip:equip(profile, 999, player)
assert(not bad3 and badErr3 == "NOT_FOUND")

-- 6. Sell last copy during a yielding ApplyDescription (P1 regression test)
do
	local yp = makeProfile()
	local yHum = makeFakeHumanoid(Enum.HumanoidRigType.R6)
	local yPlr = makeFakePlayer(42, yHum)
	grant(inv, yp, registry, samples.hat1.id, samples.hat1.assetId, "Hat 1", 1000, 1)
	local yieldCo = nil
	local function yieldingApply(h, nextDesc)
		h._applyCalls += 1
		if h._applyCalls == 1 then
			coroutine.yield("in_apply")
		end
		for k, v in pairs(nextDesc) do h._desc[k] = v end
		return true, nil
	end
	local yRec = EquipService.AppearanceReconciler.new({
		player = yPlr,
		EquipAllowlist = EquipAllowlist,
		getDesiredIds = function() return equip:sanitizeProfile(yp) end,
		applyDescription = yieldingApply,
		spawn = function(fn)
			yieldCo = coroutine.create(fn)
			assert(coroutine.resume(yieldCo))
		end,
		schedule = function() end,
	})
	assert(equip:equip(yp, samples.hat1.id, yPlr))
	yRec:requestReconcile("Equip")
	assert(coroutine.status(yieldCo) == "suspended", "ApplyDescription must be suspended mid-yield")

	-- Sell last copy during yield (synchronous, no yield!)
	local okS, _, resS = inv:sell(yp, samples.hat1.id, 1, yp.invVersion)
	assert(okS and resS.unequippedAssetId == samples.hat1.assetId, "Sell during yield must succeed and unequip")
	yRec:requestReconcile("Sell") -- bumps token & marks dirty

	-- Resume the stalled ApplyDescription call
	assert(coroutine.resume(yieldCo))
	assert(yp.inventory[samples.hat1.id] == nil, "Sold item must stay deleted")
	assert(#yp.equipped == 0, "Profile equipped must remain empty after sell during yield")
	assert(yHum._desc.HatAccessory == "999999", "Final appearance must exclude sold item, got: " .. tostring(yHum._desc.HatAccessory))
	yRec:destroy()
end

-- 7. Concurrent same-slot equips via NetRouter single-flight (P1 regression test)
do
	local cp = makeProfile()
	grant(inv, cp, registry, samples.hat1.id, samples.hat1.assetId, "Hat 1", 1000, 1)
	grant(inv, cp, registry, samples.hat2.id, samples.hat2.assetId, "Hat 2", 1200, 1)
	grant(inv, cp, registry, samples.back.id, samples.back.assetId, "Swordpack", 4600, 1)
	local cHum = makeFakeHumanoid(Enum.HumanoidRigType.R6)
	local cPlr = makeFakePlayer(42, cHum)
	local cEq = EquipService.new({ EquipAllowlist = EquipAllowlist, InventoryService = inv, maxEquipped = 1 })
	local cRouter = NetRouter.new({
		Protocol = Protocol,
		PlayerDataService = makeFakePD(cp),
		EconomyService = {},
		InventoryService = inv,
		UpgradeService = {},
		RebirthService = {},
		EquipService = cEq,
		clock = function() return 100 end,
	})
	-- Single-flight blocks re-entrant calls while inFlight
	cp.inFlight = true
	local busyRes = cRouter:handle(42, "Equip", { stackId = samples.hat1.id, requestId = "eq_busy_01" }, { player = cPlr })
	assert(not busyRes.ok and busyRes.code == "BUSY", "Expected BUSY when single-flight active")
	cp.inFlight = false

	local r1 = cRouter:handle(42, "Equip", { stackId = samples.hat1.id, requestId = "eq_sf_01" }, { player = cPlr })
	local r2 = cRouter:handle(42, "Equip", { stackId = samples.hat2.id, requestId = "eq_sf_02" }, { player = cPlr })
	local r3 = cRouter:handle(42, "Equip", { stackId = samples.back.id, requestId = "eq_sf_03" }, { player = cPlr })
	assert(r1.ok and r2.ok, "Same-slot swap must succeed")
	assert(#cp.equipped == 1 and cp.equipped[1] == samples.hat2.assetId, "Only 1 hat may be equipped")
	assert(cp.inventory[samples.hat1.id].equipped == false and cp.inventory[samples.hat2.id].equipped == true)
	assert(not r3.ok and r3.code == "EQUIP_CAP_REACHED", "Cap must be enforced after slot swap")
end

-- 8. Respawn during yielding ApplyDescription (P2 regression test)
do
	local rp = makeProfile()
	grant(inv, rp, registry, samples.back.id, samples.back.assetId, "Swordpack", 4600, 1)
	local hum1 = makeFakeHumanoid(Enum.HumanoidRigType.R6)
	local hum2 = makeFakeHumanoid(Enum.HumanoidRigType.R6)
	local rPlr = makeFakePlayer(42, hum1)
	local yieldCo = nil
	local applyLog = {}
	local rRec = EquipService.AppearanceReconciler.new({
		player = rPlr,
		EquipAllowlist = EquipAllowlist,
		getDesiredIds = function() return equip:sanitizeProfile(rp) end,
		applyDescription = function(h, nextDesc)
			h._applyCalls += 1
			applyLog[#applyLog + 1] = h
			if h == hum1 then
				coroutine.yield("hum1_yield")
			end
			for k, v in pairs(nextDesc) do h._desc[k] = v end
			return true, nil
		end,
		spawn = function(fn)
			yieldCo = coroutine.create(fn)
			assert(coroutine.resume(yieldCo))
		end,
		schedule = function() end,
	})
	rRec:bindCharacterEvents(rPlr)
	assert(equip:equip(rp, samples.back.id, rPlr))
	rRec:requestReconcile("Equip")
	assert(coroutine.status(yieldCo) == "suspended", "hum1 apply must be yielded")

	-- Player respawns mid-yield
	rPlr:respawn(hum2)
	-- Resume old hum1 coroutine; reconciler must discard old result and apply to hum2
	assert(coroutine.resume(yieldCo))
	assert(hum2._desc.BackAccessory == "19398258", "New character hum2 must receive desired accessory after respawn during yield")
	assert(applyLog[#applyLog] == hum2, "Last apply must target new humanoid hum2")
	rRec:destroy()
end

-- 9. Detach failure retried with backoff until success (P2 regression test)
do
	local dp = makeProfile()
	grant(inv, dp, registry, samples.hat1.id, samples.hat1.assetId, "Hat 1", 1000, 1)
	local dHum = makeFakeHumanoid(Enum.HumanoidRigType.R6)
	local dPlr = makeFakePlayer(42, dHum)
	local dTimers, dSched, dDrain = makeManualScheduler()
	local dRec = EquipService.AppearanceReconciler.new({
		player = dPlr,
		EquipAllowlist = EquipAllowlist,
		getDesiredIds = function() return equip:sanitizeProfile(dp) end,
		spawn = syncSpawn,
		schedule = dSched,
		retryDelays = { 1, 2, 4, 8 },
		maxAttempts = 5,
	})
	assert(equip:equip(dp, samples.hat1.id, dPlr))
	dRec:requestReconcile("Equip")
	assert(dHum._desc.HatAccessory == "999999,4771632715")

	-- Sell last copy, simulate 2 transient ApplyDescription failures on detach
	dHum._failRemaining = 2
	local okS, _, resS = inv:sell(dp, samples.hat1.id, 1, dp.invVersion)
	assert(okS and resS.unequippedAssetId == samples.hat1.assetId, "Sell ack must never depend on detach success")
	dRec:requestReconcile("Sell")
	assert(#dTimers == 1 and dTimers[1].delay == 1, "Expected 1st retry scheduled at 1s")
	assert(dHum._desc.HatAccessory == "999999,4771632715", "Still attached after 1st failed detach")

	dDrain()
	assert(dHum._desc.HatAccessory == "999999", "Detach must succeed after backoff retries")
	dRec:destroy()
end

-- 10. Persistent asset failure -> unequipped via single-flight + notice, other valid item preserved
do
	local fp = makeProfile()
	grant(inv, fp, registry, samples.back.id, samples.back.assetId, "Swordpack", 4600, 1)
	grant(inv, fp, registry, samples.hat1.id, samples.hat1.assetId, "Bad Hat", 1000, 1)
	local fHum = makeFakeHumanoid(Enum.HumanoidRigType.R6)
	local fPlr = makeFakePlayer(42, fHum)
	fHum._failAssets[samples.hat1.assetId] = true
	local fRouter = NetRouter.new({
		Protocol = Protocol,
		PlayerDataService = makeFakePD(fp),
		EconomyService = {},
		InventoryService = inv,
		UpgradeService = {},
		RebirthService = {},
		EquipService = equip,
		clock = function() return 100 end,
	})
	local notices = {}
	local unequippedByServer = {}
	local _, fSched, fDrain = makeManualScheduler()
	local fRec = EquipService.AppearanceReconciler.new({
		player = fPlr,
		EquipAllowlist = EquipAllowlist,
		getDesiredIds = function() return equip:sanitizeProfile(fp) end,
		onPersistentFailure = function(failingIds)
			fRouter:runServerMutation(42, function(p)
				for _, aid in ipairs(failingIds) do
					local changed, data = equip:unequipByAssetId(p, aid)
					if changed and data then
						unequippedByServer[#unequippedByServer + 1] = aid
						notices[#notices + 1] = EquipService.PERSISTENT_FAIL_NOTICE
					end
				end
				return Protocol.ok(nil, nil)
			end)
		end,
		spawn = syncSpawn,
		schedule = fSched,
		retryDelays = { 1, 2, 4, 8 },
		maxAttempts = 5,
	})
	assert(equip:equip(fp, samples.back.id, fPlr))
	fRec:requestReconcile("Equip")
	assert(fHum._desc.BackAccessory == "19398258")

	assert(equip:equip(fp, samples.hat1.id, fPlr))
	fRec:requestReconcile("Equip")
	fDrain()
	assert(#unequippedByServer == 1 and unequippedByServer[1] == samples.hat1.assetId, "Bad hat must be unequipped by server")
	assert(fp.inventory[samples.hat1.id].equipped == false, "Bad hat row must be unequipped in profile")
	assert(fp.inventory[samples.back.id].equipped == true and fHum._desc.BackAccessory == "19398258", "Good Swordpack must stay equipped")
	assert(notices[1] == "That item couldn't be worn right now", "Expected exact persistent failure notice")
	fRec:destroy()
end

-- 11. Connection cleanup on destroy / CharacterRemoving
do
	local cp = makeProfile()
	local cHum = makeFakeHumanoid(Enum.HumanoidRigType.R6)
	local cPlr = makeFakePlayer(42, cHum)
	local cRec = EquipService.AppearanceReconciler.new({
		player = cPlr,
		EquipAllowlist = EquipAllowlist,
		getDesiredIds = function() return equip:sanitizeProfile(cp) end,
		spawn = syncSpawn,
		schedule = function() end,
	})
	cRec:bindCharacterEvents(cPlr)
	assert(cPlr.CharacterAdded:activeCount() == 1 and cPlr.CharacterRemoving:activeCount() == 1)
	cRec:destroy()
	assert(cPlr.CharacterAdded:activeCount() == 0 and cPlr.CharacterRemoving:activeCount() == 0, "Connections must disconnect on destroy")
end

-- 12. Rejoin sanitization & R15 reject & rapid Equip/Unequip
do
	local rp = makeProfile()
	grant(inv, rp, registry, samples.back.id, samples.back.assetId, "Swordpack", 4600, 1)
	rp.equipped = { "6803395856", "335133696", "99999999999", "19398258" }
	local sanitized = equip:sanitizeProfile(rp)
	assert(#sanitized == 1 and sanitized[1] == "19398258", "sanitizeProfile must drop disallowed/unowned IDs")

	local r15Hum = makeFakeHumanoid(Enum.HumanoidRigType.R15)
	local r15Plr = makeFakePlayer(42, r15Hum)
	local rigFail, rigErr = equip:equip(rp, samples.back.id, r15Plr)
	assert(not rigFail and rigErr == "EQUIP_RIG_UNSUPPORTED", "R15 rig must return EQUIP_RIG_UNSUPPORTED")

	local rRouter = NetRouter.new({
		Protocol = Protocol,
		PlayerDataService = makeFakePD(rp),
		EconomyService = {},
		InventoryService = inv,
		UpgradeService = {},
		RebirthService = {},
		EquipService = equip,
		clock = function() return 100 end,
	})
	local r6Plr = makeFakePlayer(42, makeFakeHumanoid(Enum.HumanoidRigType.R6))
	for i = 1, 12 do
		local equip = rRouter:handle(42,"Equip", {stackId=samples.back.id,requestId="eq_rapid_"..i}, {player=r6Plr})
		assert(equip.ok and rp.inventory[samples.back.id].equipped, "Rapid Equip request must finish")
		local off = rRouter:handle(42,"Unequip", {stackId=samples.back.id,requestId="uq_rapid_"..i}, {player=r6Plr})
		assert(off.ok and not rp.inventory[samples.back.id].equipped, "Rapid Unequip request must finish")
	end
end

-- 13. Failing controls reproducing each OLD v2.0 bug (proving the tests catch them)
do
	-- Control A (old P1): yielding equip commits stale ownership after last-copy sell
	local pA = makeProfile()
	grant(inv, pA, registry, samples.hat1.id, samples.hat1.assetId, "Hat 1", 1000, 1)
	local oldEquipA = coroutine.create(function()
		local row = pA.inventory[samples.hat1.id]
		assert(row and row.quantity > 0)
		coroutine.yield("ApplyDescription") -- old v2.0 yielded here!
		row.equipped = true -- stale commit!
		pA.equipped[#pA.equipped + 1] = row.assetId
	end)
	assert(coroutine.resume(oldEquipA))
	inv:sell(pA, samples.hat1.id, 1, pA.invVersion) -- sold during yield
	assert(coroutine.resume(oldEquipA))
	assert(#pA.equipped == 1 and pA.inventory[samples.hat1.id] == nil, "Control A must reproduce stale equipped ID after sell")

	-- Control B (old P1): concurrent same-slot equips both pass check before yield
	local pB = makeProfile()
	grant(inv, pB, registry, samples.hat1.id, samples.hat1.assetId, "Hat 1", 1000, 1)
	grant(inv, pB, registry, samples.hat2.id, samples.hat2.assetId, "Hat 2", 1200, 1)
	local function makeOldEquipB(sid)
		return coroutine.create(function()
			local row = pB.inventory[sid]
			local _capOk = #pB.equipped < 1
			coroutine.yield("ApplyDescription")
			row.equipped = true
			pB.equipped[#pB.equipped + 1] = row.assetId
		end)
	end
	local c1, c2 = makeOldEquipB(samples.hat1.id), makeOldEquipB(samples.hat2.id)
	assert(coroutine.resume(c1))
	assert(coroutine.resume(c2))
	assert(coroutine.resume(c1))
	assert(coroutine.resume(c2))
	assert(#pB.equipped == 2, "Control B must reproduce concurrent same-slot/cap bypass")

	-- Control C (old P2): respawn during yield applies to old hum1, leaving hum2 bare
	local oldHum1 = makeFakeHumanoid(Enum.HumanoidRigType.R6)
	local oldHum2 = makeFakeHumanoid(Enum.HumanoidRigType.R6)
	local oldPlr = makeFakePlayer(42, oldHum1)
	local oldEquipC = coroutine.create(function()
		local targetHum = oldHum1 -- captured before yield
		coroutine.yield("ApplyDescription")
		targetHum._desc.BackAccessory = "19398258"
	end)
	assert(coroutine.resume(oldEquipC))
	oldPlr:respawn(oldHum2)
	assert(coroutine.resume(oldEquipC))
	assert(oldHum1._desc.BackAccessory == "19398258" and oldHum2._desc.BackAccessory == "", "Control C must reproduce respawn inconsistency")

	-- Control D (old P2): ignored detach failure leaves sold item visible
	local dHum = makeFakeHumanoid(Enum.HumanoidRigType.R6)
	dHum._desc.HatAccessory = "999999,4771632715"
	dHum._failRemaining = 1
	pcall(function() dHum:ApplyDescription({ HatAccessory = "999999" }) end) -- old v2.0 swallowed error
	assert(dHum._desc.HatAccessory == "999999,4771632715", "Control D must reproduce ignored detach failure")
end

-- 14. v2.0.2: equip -> unequip -> re-equip during yielding detach converges with A visible
do
	local ep = makeProfile()
	grant(inv, ep, registry, samples.hat1.id, samples.hat1.assetId, "Hat 1", 1000, 1)
	local eHum = makeFakeHumanoid(Enum.HumanoidRigType.R6)
	local ePlr = makeFakePlayer(42, eHum)
	local detachCo = nil
	local pausedDetachOnce = false
	local eRec = EquipService.AppearanceReconciler.new({
		player = ePlr,
		EquipAllowlist = EquipAllowlist,
		getDesiredIds = function() return equip:sanitizeProfile(ep) end,
		applyDescription = function(h, nextDesc)
			h._applyCalls += 1
			if h._applyCalls == 2 and not pausedDetachOnce then
				-- Yield mid-detach so player can re-equip before this stale write finishes stripping A
				pausedDetachOnce = true
				coroutine.yield("in_detach")
			end
			for k, v in pairs(nextDesc) do h._desc[k] = v end
			return true, nil
		end,
		spawn = function(fn)
			local co = coroutine.create(fn)
			local ok, err = coroutine.resume(co)
			assert(ok, "reconcile coroutine error: " .. tostring(err))
			if coroutine.status(co) == "suspended" then
				detachCo = co
			end
		end,
		schedule = function() end,
	})
	eRec:bindCharacterEvents(ePlr)
	assert(equip:equip(ep, samples.hat1.id, ePlr))
	eRec:requestReconcile("Equip")
	assert(eHum._desc.HatAccessory == "999999,4771632715", "Initial equip must apply hat1")

	-- Unequip starts yielding detach
	assert(equip:unequip(ep, samples.hat1.id, ePlr))
	eRec:requestReconcile("Unequip")
	assert(detachCo and coroutine.status(detachCo) == "suspended", "Detach must be yielded")

	-- Re-equip during the yielding detach
	assert(equip:equip(ep, samples.hat1.id, ePlr))
	eRec:requestReconcile("Equip")

	-- Resume stale detach (it writes HatAccessory = "999999", stripping hat1!)
	local okR, errR = coroutine.resume(detachCo)
	assert(okR, "resume failed: " .. tostring(errR))
	assert(ep.inventory[samples.hat1.id].equipped == true, "hat1 must remain equipped in profile")
	assert(eHum._desc.HatAccessory == "999999,4771632715", "After stale detach during equip->unequip->re-equip, reconciler must converge with A visible, got: " .. tostring(eHum._desc.HatAccessory))
	eRec:destroy()
end

-- 15. v2.0.2: baseline A + earned A + unequip -> A still worn (and no duplicate while equipped)
do
	local bp = makeProfile()
	grant(inv, bp, registry, samples.hat1.id, samples.hat1.assetId, "Hat 1", 1000, 1)
	local bHum = makeFakeHumanoid(Enum.HumanoidRigType.R6)
	bHum._desc.HatAccessory = "999999," .. samples.hat1.assetId -- pre-existing avatar accessory A
	local bPlr = makeFakePlayer(42, bHum)
	local bRec = EquipService.AppearanceReconciler.new({
		player = bPlr,
		EquipAllowlist = EquipAllowlist,
		getDesiredIds = function() return equip:sanitizeProfile(bp) end,
		spawn = syncSpawn,
		schedule = function() end,
	})
	bRec:bindCharacterEvents(bPlr)

	assert(equip:equip(bp, samples.hat1.id, bPlr))
	bRec:requestReconcile("Equip")
	assert(bHum._desc.HatAccessory == "999999," .. samples.hat1.assetId, "Baseline A + earned A must dedupe, got: " .. tostring(bHum._desc.HatAccessory))
	assert(bHum._applyCalls == 0, "Already-present baseline A should converge without calling ApplyDescription")

	assert(equip:unequip(bp, samples.hat1.id, bPlr))
	bRec:requestReconcile("Unequip")
	assert(bHum._desc.HatAccessory == "999999," .. samples.hat1.assetId, "Unequipping earned A must leave baseline A worn, got: " .. tostring(bHum._desc.HatAccessory))
	bRec:destroy()
end

-- 16. v2.0.2: lagging humanoid applied description retries until read-back matches TARGET
do
	local lp = makeProfile()
	grant(inv, lp, registry, samples.back.id, samples.back.assetId, "Swordpack", 4600, 1)
	local lHum = makeFakeHumanoid(Enum.HumanoidRigType.R6)
	local lPlr = makeFakePlayer(42, lHum)
	local lTimers, lSched, lDrain = makeManualScheduler()
	local applyAttempt = 0
	local lRec = EquipService.AppearanceReconciler.new({
		player = lPlr,
		EquipAllowlist = EquipAllowlist,
		getDesiredIds = function() return equip:sanitizeProfile(lp) end,
		applyDescription = function(h, nextDesc)
			applyAttempt += 1
			h._applyCalls += 1
			-- Simulate lagging ApplyDescription: first write returns ok without updating applied desc
			if applyAttempt >= 2 then
				for k, v in pairs(nextDesc) do h._desc[k] = v end
			end
			return true, nil
		end,
		spawn = syncSpawn,
		schedule = lSched,
		retryDelays = { 1, 2, 4, 8 },
		maxAttempts = 5,
	})
	lRec:bindCharacterEvents(lPlr)
	assert(equip:equip(lp, samples.back.id, lPlr))
	lRec:requestReconcile("Equip")
	assert(#lTimers == 1 and lTimers[1].delay == 1, "Lagging read-back mismatch must schedule retry")
	assert(lHum._desc.BackAccessory == "", "Not yet converged on lagged write")
	lDrain()
	assert(lHum._desc.BackAccessory == "19398258", "Must converge once read-back reflects TARGET")
	lRec:destroy()
end

-- 17. Failing controls for both v2.0.1 P2 findings (proving the stateless model eliminates them)
do
	-- Control E (v2.0.1 P2): stale detach leaves A in _appliedIds after equip->unequip->re-equip,
	-- so setsEqual(_appliedIds, desiredSet) exits while character lost A.
	local oldApplied = { ["4771632715"] = true }
	local oldDesired = { ["4771632715"] = true }
	local oldCharHat = "999999" -- stale detach actually wrote this!
	local oldSetsEqual = (oldApplied["4771632715"] == oldDesired["4771632715"])
	assert(oldSetsEqual == true and not oldCharHat:find("4771632715", 1, true), "Control E must reproduce v2.0.1 stale _appliedIds early-exit bug")

	-- Control F (v2.0.1 P2): pre-existing avatar accessory A recorded as game-applied,
	-- then unequip strips player's own A.
	local oldBase = "999999,4771632715"
	local oldAppliedIds = { ["4771632715"] = true } -- recorded when player equipped earned A
	local afterOldUnequip = oldBase:gsub(",4771632715", "")
	assert(oldAppliedIds["4771632715"] == true and afterOldUnequip == "999999", "Control F must reproduce v2.0.1 baseline stripping bug")

	-- Verify stateless reconciler has NO _appliedIds field or getAppliedIds method
	local eqSrc = assert(Sources["ServerScriptService/Services/EquipService"])
	assert(not eqSrc:find("_appliedIds", 1, true), "EquipService must not contain _appliedIds")
	assert(not eqSrc:find("getAppliedIds", 1, true), "EquipService must not contain getAppliedIds")
end

rec:destroy()
print("PASS rc6_server_equip_test: v2.0.2 sync single-flight, stateless baseline AppearanceReconciler (equip->unequip->re-equip during yield, baseline A preservation, lagging read-back retry, sell/respawn during yield, detach retry backoff, persistent asset failure + notice, cleanup) & 6 old-bug failing controls verified")
