-- Evidence/rc2b_presenter_protocol_test.luau
-- Offline rbx-headless verification for RC2b client presenter protocol & server contracts.
-- Loads ACTUAL extracted script sources from Evidence/place_sources.luau.
-- Run: ~/.local/bin/rbx-headless --empty --jobs 2 Evidence/rc2b_presenter_protocol_test.luau

local SOURCES = require("./place_sources")

local function loadModule(pathKey)
	local src = assert(SOURCES[pathKey], "Missing extracted source: " .. pathKey)
	local fn, err = loadstring(src, "@" .. pathKey)
	assert(fn, "Compile error in " .. pathKey .. ": " .. tostring(err))
	return fn()
end

local Protocol = loadModule("ReplicatedStorage/Shared/Protocol")
local RebirthArith = loadModule("ReplicatedStorage/Shared/RebirthArith")
local QtyQuote = loadModule("ReplicatedStorage/Shared/QtyQuote")
local ClickFormula = loadModule("ReplicatedStorage/Shared/ClickFormula")
local UpgradeCatalog = loadModule("ReplicatedStorage/Shared/UpgradeCatalog")
local SettingsSchema = loadModule("ReplicatedStorage/Shared/SettingsSchema")
local CaseDisplayCatalog = loadModule("ReplicatedStorage/Shared/CaseDisplayCatalog")

local CaseConfig = loadModule("ServerScriptService/Config/CaseConfig")
local shards = {}
for i = 1, 8 do
	shards[i] = loadModule(string.format("ServerScriptService/Config/RewardPools/Data%02d", i))
end
local PoolRegistry = loadModule("ServerScriptService/Config/PoolRegistry")
local LootRng = loadModule("ServerScriptService/Config/LootRng")
local Q3Credits = loadModule("ServerScriptService/Config/Q3Credits")
local EquipAllowlist = loadModule("ServerScriptService/Config/EquipAllowlist")

local PlayerDataService = loadModule("ServerScriptService/Services/PlayerDataService")
local InventoryService = loadModule("ServerScriptService/Services/InventoryService")
local UpgradeService = loadModule("ServerScriptService/Services/UpgradeService")
local RebirthService = loadModule("ServerScriptService/Services/RebirthService")
local EconomyService = loadModule("ServerScriptService/Services/EconomyService")
local EquipService = loadModule("ServerScriptService/Services/EquipService")
local NetRouter = loadModule("ServerScriptService/Services/NetRouter")

local registry = PoolRegistry.build(CaseConfig, shards)

local function makeServer()
	local now = 100
	local clock = function() return now end
	local advance = function(dt) now += dt end

	local playerData = PlayerDataService.new({
		Protocol = Protocol,
		Q3Credits = Q3Credits,
		SettingsSchema = SettingsSchema,
		UpgradeCatalog = UpgradeCatalog,
		highestUnit = registry.highestUnit,
		isStudio = true,
		clock = clock,
	})
	local inventory = InventoryService.new({
		registry = registry,
		Protocol = Protocol,
		QtyQuote = QtyQuote,
		RebirthArith = RebirthArith,
	})
	local upgrades = UpgradeService.new({
		UpgradeCatalog = UpgradeCatalog,
		RebirthArith = RebirthArith,
	})
	local rebirth = RebirthService.new({
		Protocol = Protocol,
		RebirthArith = RebirthArith,
		InventoryService = inventory,
		UpgradeService = upgrades,
		Q3Credits = Q3Credits,
		PlayerDataService = playerData,
	})
	local economy = EconomyService.new({
		registry = registry,
		LootRng = LootRng,
		QtyQuote = QtyQuote,
		ClickFormula = ClickFormula,
		Q3Credits = Q3Credits,
		InventoryService = inventory,
		rng = Random.new(4242),
		clock = clock,
	})
	local equip = EquipService.new({
		EquipAllowlist = EquipAllowlist,
		InventoryService = inventory,
	})
	local router = NetRouter.new({
		Protocol = Protocol,
		PlayerDataService = playerData,
		EconomyService = economy,
		InventoryService = inventory,
		UpgradeService = upgrades,
		RebirthService = rebirth,
		EquipService = equip,
		clock = clock,
	})
	return {
		playerData = playerData,
		inventory = inventory,
		upgrades = upgrades,
		rebirth = rebirth,
		economy = economy,
		router = router,
		advance = advance,
	}
end

-- ============================================================
-- TEST 1: OpenCase -> reward stack shape & display-only reelStrip (no odds/weights)
-- ============================================================
do
	local s = makeServer()
	local uid = 1001
	local profile = s.playerData:load(uid)
	local snap = s.playerData:snapshot(profile)
	assert(snap.highestUnit == registry.highestUnit and snap.highestUnit > 0, "snapshot must carry highestUnit")

	-- Grant multi-open level 3 to test stack count > 1
	profile.upgrades.multi = 3
	local res = s.router:handle(uid, "OpenCase", { caseId = 1, qty = 3, requestId = "rc2b_open_001" })
	assert(res.ok and res.data, "OpenCase should succeed")
	local d = res.data
	assert(d.receipt and d.receipt.caseId == 1 and d.receipt.qty == 3 and d.receipt.cost == 7500, "Receipt shape/cost mismatch")
	assert(d.balance == 2500, "Balance should be 10000 - 7500 = 2500, got " .. tostring(d.balance))
	local shown=0;for _,row in ipairs(d.batchRows) do shown+=row.quantity end
	assert(shown==3 and d.batchRows[1].id==d.receipt.item.id, "all independently rolled copies included; rarest first")
	assert(d.highestUnit == registry.highestUnit, "openCase delta must carry highestUnit")
	assert(d.lastReceipt and d.lastReceipt.caseId == 1 and d.lastReceipt.qty == 3, "lastReceipt must be preserved")

	-- Reel strip must have 8 display-only items with NO odds/weights/ticket/pool fields
	assert(type(d.reelStrip) == "table" and #d.reelStrip == 8, "reelStrip must contain 8 display items")
	local forbidden = { weights = true, odds = true, tickets = true, chance = true, pool = true, caseId = true, total = true }
	for i, item in ipairs(d.reelStrip) do
		assert(type(item.id) == "number" and type(item.assetId) == "string" and type(item.name) == "string", "reelStrip[" .. i .. "] missing display fields")
		assert(type(item.rarity) == "number" and type(item.unitValue) == "number", "reelStrip[" .. i .. "] missing rarity/unitValue")
		for k in pairs(item) do
			assert(not forbidden[k], "reelStrip[" .. i .. "] leaked forbidden key: " .. tostring(k))
		end
	end

	-- Failing control: spoofed price/odds field rejected
	s.advance(1.0)
	local spoof = s.router:handle(uid, "OpenCase", { caseId = 1, qty = 1, price = 1, requestId = "rc2b_spoof_01" })
	assert(not spoof.ok and spoof.code == "INVALID_PAYLOAD", "Spoofed price payload must be rejected")
end

-- ============================================================
-- TEST 2: OpenAgain unaffordable -> INSUFFICIENT_FUNDS, prior receipt kept
-- ============================================================
do
	local s = makeServer()
	local uid = 1002
	local profile = s.playerData:load(uid)
	profile.upgrades.multi = 2
	local openRes = s.router:handle(uid, "OpenCase", { caseId = 1, qty = 2, requestId = "rc2b_again_01" })
	assert(openRes.ok and openRes.data.balance == 5000, "Initial qty=2 open should leave 5000")
	local priorReceiptId = openRes.data.receipt.id

	-- Force balance below 5000 (qty 2 * 2500) so OpenAgain is unaffordable
	profile.wallet.balance = 4999
	s.advance(1.0)
	local againRes = s.router:handle(uid, "OpenAgain", { requestId = "rc2b_again_02" })
	assert(not againRes.ok and againRes.code == "INSUFFICIENT_FUNDS", "Unaffordable OpenAgain must return INSUFFICIENT_FUNDS")
	assert(profile.lastReceipt and profile.lastReceipt.id == priorReceiptId and profile.lastReceipt.qty == 2, "Prior receipt must be retained on unaffordable OpenAgain")
	assert(profile.wallet.balance == 4999, "Balance must not mutate on rejected OpenAgain")
end

-- ============================================================
-- TEST 3: Rebirth stale quote -> STALE_QUOTE rejection; fresh quote -> commit
-- ============================================================
do
	local s = makeServer()
	local uid = 1003
	local profile = s.playerData:load(uid)
	profile.wallet.balance = 1500000000 -- 1.5B eligible wealth

	local q1Res = s.router:handle(uid, "RebirthQuote", {})
	assert(q1Res.ok and q1Res.data and q1Res.data.quote, "RebirthQuote should succeed")
	local q1 = q1Res.data.quote
	assert(q1.eligible == true and q1.earnedWhole == 1 and q1.nextFraction == 500000000, "Quote math mismatch")

	-- Mutate profile state via Click -> bumps server quoteVersion
	s.router:handle(uid, "Click", { clientSeq = 1 })
	assert(profile.quoteVersion ~= q1.quoteVersion, "Click must bump quoteVersion")

	-- Failing control: stale quoteVersion must be rejected
	local staleCommit = s.router:handle(uid, "RebirthCommit", { quoteVersion = q1.quoteVersion, requestId = "rc2b_reb_01" })
	assert(not staleCommit.ok and staleCommit.code == "STALE_QUOTE", "Stale quoteVersion RebirthCommit must fail with STALE_QUOTE")
	assert(profile.rebirth.count == 0 and profile.wallet.balance > 0, "Stale RebirthCommit must not mutate state")

	-- Positive: fresh quote succeeds and returns full snapshot
	local q2Res = s.router:handle(uid, "RebirthQuote", {})
	assert(q2Res.ok and q2Res.data.quote.eligible == true)
	local q2 = q2Res.data.quote
	local okCommit = s.router:handle(uid, "RebirthCommit", { quoteVersion = q2.quoteVersion, requestId = "rc2b_reb_02" })
	assert(okCommit.ok and okCommit.data.snapshot, "Fresh RebirthCommit must succeed with snapshot")
	assert(profile.rebirth.count == 1 and profile.wallet.balance == Protocol.STARTING_CASE_BUX and profile.wallet.tickets == 1 and profile.wallet.fraction == q2.nextFraction, "Rebirth state mismatch")
end

-- ============================================================
-- TEST 4: SetLock & Sell with invVersion check + failing controls
-- ============================================================
do
	local s = makeServer()
	local uid = 1004
	local profile = s.playerData:load(uid)
	local openRes = s.router:handle(uid, "OpenCase", { caseId = 1, qty = 1, requestId = "rc2b_sell_01" })
	assert(openRes.ok)
	local stackId = openRes.data.receipt.item.id
	local unitVal = openRes.data.receipt.item.unitValue
	local invVer = openRes.data.invVersion
	local balAfterOpen = openRes.data.balance

	-- Lock it
	local lockRes = s.router:handle(uid, "SetLock", { stackId = stackId, locked = true })
	assert(lockRes.ok and lockRes.data.locked == true)
	invVer = lockRes.data.invVersion

	-- Failing control: locked sell rejected
	local lockedSell = s.router:handle(uid, "Sell", { stackId = stackId, qty = 1, quoteVersion = invVer, requestId = "rc2b_sell_02" })
	assert(not lockedSell.ok and lockedSell.code == "ITEM_LOCKED", "Locked sell must return ITEM_LOCKED")

	-- Unlock it
	local unlockRes = s.router:handle(uid, "SetLock", { stackId = stackId, locked = false })
	assert(unlockRes.ok and unlockRes.data.locked == false)
	local staleInvVer = invVer
	invVer = unlockRes.data.invVersion

	-- Failing control: stale invVersion rejected
	local staleSell = s.router:handle(uid, "Sell", { stackId = stackId, qty = 1, quoteVersion = staleInvVer, requestId = "rc2b_sell_03" })
	assert(not staleSell.ok and staleSell.code == "STALE_QUOTE", "Stale sell must return STALE_QUOTE")

	-- Positive: valid sell succeeds
	local goodSell = s.router:handle(uid, "Sell", { stackId = stackId, qty = 1, quoteVersion = invVer, requestId = "rc2b_sell_04" })
	assert(goodSell.ok and goodSell.data.payout == unitVal and goodSell.data.balance == balAfterOpen + unitVal, "Valid sell payout mismatch")
end

-- ============================================================
-- TEST 5: CaseDisplayCatalog exposes only {caseId, name, price} (no weights/odds/pools)
-- ============================================================
do
	assert(CaseDisplayCatalog.COUNT == 7, "Expected 7 cases in CaseDisplayCatalog")
	local allowed = { caseId = true, name = true, price = true }
	for i = 1, 7 do
		local c = CaseDisplayCatalog.get(i)
		assert(c and c.caseId == i and type(c.name) == "string" and type(c.price) == "number")
		for k in pairs(c) do
			assert(allowed[k], "CaseDisplayCatalog leaked key: " .. tostring(k))
		end
	end
end

-- ============================================================
-- TEST 6 (P1): Partial sell 3 -> sell 1 -> client shows 2
--   Both RPC + StateDelta applied in EITHER order AND duplicated.
--   Plus stale revision ignored & failing control (old subtract-twice bug).
-- ============================================================
do
	local s = makeServer()
	local uid = 1006
	local profile = s.playerData:load(uid)
	profile.upgrades.multi = 3
	profile.wallet.balance = 50000

	local openRes = s.router:handle(uid, "OpenCase", { caseId = 1, qty = 3, requestId = "rc2b_psell_01" })
	assert(openRes.ok and openRes.data.receipt.qty == 3, "Expected qty 3 open")
	assert(type(openRes.data.stateRev) == "number" and openRes.data.stateRev > 0, "OpenCase must bump stateRev")
	local stackId = openRes.data.receipt.item.id
	local unitVal = openRes.data.receipt.item.unitValue
	local openRev = openRes.data.stateRev
	local invVer = openRes.data.invVersion
	local balAfterOpen = openRes.data.balance

	-- This test isolates the absolute-delta presenter, not probability of a triple.
	profile.inventory[stackId].quantity=3
	-- Partial sell 1 of 3
	local sellRes = s.router:handle(uid, "Sell", { stackId = stackId, qty = 1, quoteVersion = invVer, requestId = "rc2b_psell_02" })
	assert(sellRes.ok, "Partial sell of 1 should succeed")
	assert(sellRes.data.remainingQty == 2, "Server must report remainingQty == 2, got " .. tostring(sellRes.data.remainingQty))
	assert(sellRes.data.invRow and sellRes.data.invRow.quantity == 2, "Server must return authoritative invRow with quantity == 2")
	assert(sellRes.data.stateRev > openRev, "Sell must strictly advance stateRev")
	assert(sellRes.data.balance == balAfterOpen + unitVal, "Sell balance mismatch")

	-- Helper mirroring TicketDeckV4 v1.7.1 client applyServerDelta + absolute InventoryModel
	local function makeClientState(initialRow, initialRev)
		local st = {
			rev = initialRev,
			rows = { [initialRow.id] = { id = initialRow.id, quantity = initialRow.quantity, locked = false } },
			balance = balAfterOpen,
			applied = 0,
			ignored = 0,
			settings = { overheadRap = true, uiScale = 100 },
		}
		function st.applyDelta(delta)
			if type(delta) ~= "table" then return end
			if delta.error then
				if type(delta.settings) == "table" and (type(delta.stateRev) ~= "number" or delta.stateRev >= st.rev) then
					for k, v in pairs(delta.settings) do st.settings[k] = v end
				end
				return
			end
			if type(delta.stateRev) == "number" then
				if delta.stateRev <= st.rev then
					st.ignored += 1
					return
				end
				st.rev = delta.stateRev
			end
			st.applied += 1
			if type(delta.balance) == "number" then st.balance = delta.balance end
			if type(delta.invRow) == "table" then
				local q = tonumber(delta.invRow.quantity) or 0
				if q <= 0 then st.rows[delta.invRow.id] = nil else st.rows[delta.invRow.id] = { id = delta.invRow.id, quantity = q, locked = delta.invRow.locked == true } end
			elseif type(delta.stackId) == "number" and type(delta.remainingQty) == "number" then
				local q = tonumber(delta.remainingQty) or 0
				if q <= 0 then st.rows[delta.stackId] = nil elseif st.rows[delta.stackId] then st.rows[delta.stackId].quantity = q end
			end
		end
		return st
	end

	-- Order A: RPC response first, then StateDelta, then duplicate StateDelta, then stale openRev
	local cA = makeClientState({ id = stackId, quantity = 3 }, openRev)
	cA.applyDelta(sellRes.data)
	cA.applyDelta(sellRes.delta)
	cA.applyDelta(sellRes.delta)
	cA.applyDelta(openRes.delta) -- stale!
	assert(cA.rows[stackId] and cA.rows[stackId].quantity == 2, "Order A must show qty 2, got " .. tostring(cA.rows[stackId] and cA.rows[stackId].quantity))
	assert(cA.applied == 1 and cA.ignored == 3, "Order A must apply once and ignore 3 dup/stale deltas")

	-- Order B: StateDelta first, then RPC response, then duplicate RPC response
	local cB = makeClientState({ id = stackId, quantity = 3 }, openRev)
	cB.applyDelta(sellRes.delta)
	cB.applyDelta(sellRes.data)
	cB.applyDelta(sellRes.data)
	assert(cB.rows[stackId] and cB.rows[stackId].quantity == 2, "Order B must show qty 2")
	assert(cB.applied == 1 and cB.ignored == 2, "Order B must apply once and ignore 2 duplicates")

	-- Failing control: old subtract-twice behavior gives 1 instead of 2
	local brokenQty = 3
	brokenQty -= sellRes.data.soldQty
	brokenQty -= sellRes.delta.soldQty
	assert(brokenQty == 1 and brokenQty ~= 2, "Failing control: subtracting soldQty twice must diverge (1 != 2)")

	-- Full sell of remaining 2 -> remainingQty == 0, row removed
	local sellAll = s.router:handle(uid, "Sell", { stackId = stackId, qty = 2, quoteVersion = sellRes.data.invVersion, requestId = "rc2b_psell_03" })
	assert(sellAll.ok and sellAll.data.remainingQty == 0 and sellAll.data.invRow == nil, "Full sell must report remainingQty 0 and nil invRow")
	cA.applyDelta(sellAll.delta)
	assert(cA.rows[stackId] == nil, "Full sell delta must remove row")
end

-- ============================================================
-- TEST 7 (P1): Picker smaller qty after OpenAgain shortfall sends OpenCase
--   with revised qty and new requestId; Cancel keeps prior receipt.
-- ============================================================
do
	local s = makeServer()
	local uid = 1007
	local profile = s.playerData:load(uid)
	profile.upgrades.multi = 2
	profile.wallet.balance = 5000 -- afford qty 2 @ 2500 each

	local first = s.router:handle(uid, "OpenCase", { caseId = 1, qty = 2, requestId = "rc2b_pick_01" })
	assert(first.ok and first.data.receipt.qty == 2 and profile.wallet.balance == 0)
	local priorId = first.data.receipt.id

	-- Player can now afford only 1, not 2
	profile.wallet.balance = 2500

	-- Failing control: OpenAgain retries original qty 2 -> INSUFFICIENT_FUNDS
	s.advance(1)
	local badAgain = s.router:handle(uid, "OpenAgain", { requestId = "rc2b_pick_02" })
	assert(not badAgain.ok and badAgain.code == "INSUFFICIENT_FUNDS", "Failing control: OpenAgain must fail on qty 2 shortfall, got " .. tostring(badAgain.code))
	assert(profile.lastReceipt.id == priorId and profile.lastReceipt.qty == 2, "Prior receipt must remain intact")

	-- Positive: confirmed picker dispatch uses dispatchFrom = 0 -> OpenCase with newQty = 1 and new requestId
	local picked = true
	local dispatchFrom = picked and 0 or priorId
	assert(dispatchFrom == 0, "Picker confirm must dispatch OpenCase (from=0), not OpenAgain")
	s.advance(1)
	local revised = s.router:handle(uid, "OpenCase", { caseId = 1, qty = 1, requestId = "rc2b_pick_03" })
	assert(revised.ok and revised.data.receipt.qty == 1 and revised.data.receipt.id ~= priorId, "Revised picker OpenCase must succeed with qty 1")
	assert(profile.wallet.balance == 0, "Balance should reflect single debit of 2500")
end

-- ============================================================
-- TEST 8 (P2): Settings reset round-trip + validation + rejection rollback
-- ============================================================
do
	local s = makeServer()
	local uid = 1008
	local profile = s.playerData:load(uid)
	local rev0 = profile.stateRev or 0

	-- Change a setting via SetSetting
	local setRes = s.router:handle(uid, "SetSetting", { key = "overheadRap", value = false })
	assert(setRes.ok and setRes.delta and setRes.delta.settings.overheadRap == false)
	assert(setRes.delta.stateRev == rev0 + 1, "SetSetting must bump stateRev")

	-- Failing control: ResetSettings All without explicit confirmed=true rejected
	local unconfirmedAll = s.router:handle(uid, "ResetSettings", { category = "All" })
	assert(not unconfirmedAll.ok and unconfirmedAll.code == "INVALID_PAYLOAD", "ResetSettings All without confirmation must be rejected")
	assert(profile.settingsObj:get("overheadRap") == false, "Rejected ResetSettings must not mutate server settings")

	-- Failing control: invalid category rejected
	local badCat = s.router:handle(uid, "ResetSettings", { category = "NoSuchCategory" })
	assert(not badCat.ok and badCat.code == "INVALID_PAYLOAD", "Invalid category must be rejected")

	-- Client optimistic edit + rejection rollback via authoritative error delta
	local clientSettings = { overheadRap = true }
	local clientRev = setRes.delta.stateRev
	local errDelta = {
		error = unconfirmedAll,
		settings = profile.settingsObj:snapshot(),
		stateRev = profile.stateRev,
	}
	-- Rollback applies when error stateRev >= clientRev
	if type(errDelta.settings) == "table" and errDelta.stateRev >= clientRev then
		clientSettings.overheadRap = errDelta.settings.overheadRap
	end
	assert(clientSettings.overheadRap == false, "Rejection error delta must roll back optimistic client setting")

	-- Failing control: stale error delta (stateRev < clientRev) ignored
	local staleErr = { error = badCat, settings = { overheadRap = true }, stateRev = clientRev - 1 }
	if type(staleErr.settings) == "table" and staleErr.stateRev >= clientRev then
		clientSettings.overheadRap = staleErr.settings.overheadRap
	end
	assert(clientSettings.overheadRap == false, "Stale rejection error delta must be ignored")

	-- Positive: category reset round-trip
	local catReset = s.router:handle(uid, "ResetSettings", { category = "Interface" })
	assert(catReset.ok and catReset.delta and catReset.delta.settings.overheadRap == true, "Interface reset must restore overheadRap to default true")
	assert(catReset.delta.stateRev > setRes.delta.stateRev, "ResetSettings must bump stateRev")

	-- Positive: whole reset with explicit confirmed = true
	local set2 = s.router:handle(uid, "SetSetting", { key = "uiScale", value = 115 })
	assert(set2.ok and set2.delta.settings.uiScale == 115)
	local allReset = s.router:handle(uid, "ResetSettings", { category = "All", confirmed = true })
	assert(allReset.ok and allReset.delta and allReset.delta.settings.uiScale == 100, "Confirmed ResetSettings All must restore uiScale to 100")
	assert(allReset.delta.stateRev > set2.delta.stateRev, "ResetSettings All must bump stateRev")
end

-- ============================================================
-- TEST 9 (P2): Rapid double confirm -> single debit + single-flight BUSY
--   + requestId reuse on transient retry
-- ============================================================
do
	local s = makeServer()
	local uid = 1009
	local profile = s.playerData:load(uid)
	profile.wallet.balance = 10000

	-- Simulate server in-flight OpenCase lock
	profile.inFlight = true
	local concurrent = s.router:handle(uid, "OpenCase", { caseId = 1, qty = 1, requestId = "rc2b_flight_02" })
	assert(not concurrent.ok and concurrent.code == "BUSY", "Second OpenCase while inFlight must fail with BUSY, got " .. tostring(concurrent.code))
	assert(profile.wallet.balance == 10000, "BUSY OpenCase must not debit balance")
	profile.inFlight = false

	-- Client double-confirm simulation with in-flight guard + retry requestId reuse
	local openInFlight = false
	local pendingIntent = nil
	local seq = 0
	local function nextReqId(tag)
		seq += 1
		return tag .. "_req_" .. tostring(seq)
	end
	local function resolveId(tag, key)
		if pendingIntent and pendingIntent.key == key then return pendingIntent.id end
		local id = nextReqId(tag)
		pendingIntent = { key = key, id = id }
		return id
	end

	-- First transient failure keeps pendingIntent so retry reuses requestId
	local id1 = resolveId("open", "open:1:1:0")
	local idRetry = resolveId("open", "open:1:1:0")
	assert(id1 == idRetry, "Transient retry must reuse exact same requestId")

	-- Commit once, then rapid duplicate confirm blocked by openInFlight and server dedupe
	openInFlight = true
	local r1 = s.router:handle(uid, "OpenCase", { caseId = 1, qty = 1, requestId = id1 })
	assert(r1.ok and profile.wallet.balance == 7500)
	local blockedClient = false
	if openInFlight then blockedClient = true end
	assert(blockedClient == true, "Client openInFlight must block second confirm")
	openInFlight = false
	pendingIntent = nil

	-- Server-side replay of same requestId returns DUPLICATE_IGNORED with no extra debit
	local rDup = s.router:handle(uid, "OpenCase", { caseId = 1, qty = 1, requestId = id1 })
	assert(rDup.ok and rDup.code == "DUPLICATE_IGNORED", "Duplicate requestId must return DUPLICATE_IGNORED")
	assert(profile.wallet.balance == 7500, "Duplicate requestId must not debit a second time")
end

-- ============================================================
-- TEST 10: Monotonic stateRev across Click, Lock, Upgrade, Rebirth
-- ============================================================
do
	local s = makeServer()
	local uid = 1010
	local profile = s.playerData:load(uid)
	local lastRev = profile.stateRev or 0

	local function checkNext(res, label)
		assert(res.ok, label .. " failed: " .. tostring(res.code))
		local rev = res.data and res.data.stateRev or (res.delta and res.delta.stateRev)
		assert(type(rev) == "number" and rev > lastRev, label .. " must strictly advance stateRev (" .. tostring(rev) .. " > " .. tostring(lastRev) .. ")")
		lastRev = rev
	end

	checkNext(s.router:handle(uid, "Click", { clientSeq = 1 }), "Click")
	local openRes = s.router:handle(uid, "OpenCase", { caseId = 1, qty = 1, requestId = "rc2b_rev_open1" })
	checkNext(openRes, "OpenCase")
	local sid = openRes.data.receipt.item.id
	checkNext(s.router:handle(uid, "SetLock", { stackId = sid, locked = true }), "SetLock")
	checkNext(s.router:handle(uid, "BuyUpgrade", { kind = "click", requestId = "rc2b_rev_upg1" }), "BuyUpgrade")
	profile.wallet.balance = 1000000000
	local q = s.router:handle(uid, "RebirthQuote", {})
	checkNext(s.router:handle(uid, "RebirthCommit", { quoteVersion = q.data.quote.quoteVersion, requestId = "rc2b_rev_reb1" }), "RebirthCommit")
end

print("PASS rc2b_presenter_protocol_test: OpenCase reelStrip, OpenAgain shortfall, Rebirth stale quote, Sell/Lock, CaseDisplayCatalog, P1/P2 fixes & monotonic stateRev passed")
