-- Evidence/rc3_persistence_test.luau
-- RC3 persistence test suite against REAL extracted place_sources modules
-- and the in-memory DataStoreAdapter fake.
local Sources = require("./place_sources")

local function loadMod(path)
	local src = assert(Sources[path], "Missing source: " .. tostring(path))
	local fn, err = loadstring(src, "=" .. path)
	assert(fn, "Compile error in " .. path .. ": " .. tostring(err))
	return fn()
end

local DataStoreAdapter = loadMod("ServerScriptService/Services/DataStoreAdapter")
local PlayerDataService = loadMod("ServerScriptService/Services/PlayerDataService")
local Protocol = loadMod("ReplicatedStorage/Shared/Protocol")
local RebirthArith = loadMod("ReplicatedStorage/Shared/RebirthArith")
local QtyQuote = loadMod("ReplicatedStorage/Shared/QtyQuote")
local ClickFormula = loadMod("ReplicatedStorage/Shared/ClickFormula")
local UpgradeCatalog = loadMod("ReplicatedStorage/Shared/UpgradeCatalog")
local SettingsSchema = loadMod("ReplicatedStorage/Shared/SettingsSchema")

local CaseConfig = loadMod("ServerScriptService/Config/CaseConfig")
local shards = {}
for i = 1, 8 do
	shards[i] = loadMod(string.format("ServerScriptService/Config/RewardPools/Data%02d", i))
end
local PoolRegistry = loadMod("ServerScriptService/Config/PoolRegistry")
local LootRng = loadMod("ServerScriptService/Config/LootRng")
local Q3Credits = loadMod("ServerScriptService/Config/Q3Credits")
local EquipAllowlist = loadMod("ServerScriptService/Config/EquipAllowlist")
local InventoryService = loadMod("ServerScriptService/Services/InventoryService")
local UpgradeService = loadMod("ServerScriptService/Services/UpgradeService")
local RebirthService = loadMod("ServerScriptService/Services/RebirthService")
local EconomyService = loadMod("ServerScriptService/Services/EconomyService")
local EquipService = loadMod("ServerScriptService/Services/EquipService")
local NetRouter = loadMod("ServerScriptService/Services/NetRouter")

local function assertEq(actual, expected, msg)
	if actual ~= expected then
		error(string.format("ASSERT EQ FAILED: %s (expected %s, got %s)", tostring(msg), tostring(expected), tostring(actual)), 2)
	end
end

local function assertTrue(cond, msg)
	if not cond then
		error("ASSERT TRUE FAILED: " .. tostring(msg), 2)
	end
end

local function hasLogEvent(logs, eventName)
	for _, entry in ipairs(logs) do
		if entry.event == eventName then
			return entry
		end
	end
	return nil
end

local registry = PoolRegistry.build(CaseConfig, shards)

local function makeStack(opts)
	local o = opts or {}
	local now = o.now or 1766200000
	local backing = o.backing or {}
	local logs = o.logs or {}
	local sleeps = {}
	local adapter = o.adapter or DataStoreAdapter.newMemory({
		backing = backing,
		storeName = "CC_Player_Test_v1",
		budget = (o.budget ~= nil) and o.budget or 500,
	})
	local pds = PlayerDataService.new({
		Protocol = Protocol,
		Q3Credits = Q3Credits,
		SettingsSchema = SettingsSchema,
		UpgradeCatalog = UpgradeCatalog,
		registry = registry,
		adapter = adapter,
		studioNegativeAdapter = o.studioNegativeAdapter,
		useDataStore = true,
		dataStoreName = "CC_Player_Test_v1",
		jobId = o.jobId or "job-A",
		placeId = o.placeId or 123456,
		isStudio = o.isStudio == true,
		savingOffNotice = o.savingOffNotice,
		clock = o.clock or function() return now end,
		sleep = o.sleep or function(dt)
			sleeps[#sleeps + 1] = dt
			now += dt
		end,
		unloadWaitSeconds = o.unloadWaitSeconds,
		unloadWaitPollSeconds = o.unloadWaitPollSeconds,
		random = function() return 0.5 end,
		logger = function() end, -- silence noise during assertions; captured in logs
		logs = logs,
		saveMaxBytes = o.saveMaxBytes,
		loadMaxAttempts = o.loadMaxAttempts or 3,
		saveMaxAttempts = o.saveMaxAttempts or 3,
		loadBackoffBase = o.loadBackoffBase or 0.1,
		saveBackoffBase = o.saveBackoffBase or 0.1,
		minAutosaveBudget = o.minAutosaveBudget or 2,
		highestUnit = registry.highestUnit,
	})
	local inv = InventoryService.new({
		registry = registry,
		Protocol = Protocol,
		QtyQuote = QtyQuote,
		RebirthArith = RebirthArith,
		maxStacks = o.maxStacks or Protocol.MAX_INVENTORY_STACKS,
	})
	local upg = UpgradeService.new({
		UpgradeCatalog = UpgradeCatalog,
		RebirthArith = RebirthArith,
	})
	local reb = RebirthService.new({
		Protocol = Protocol,
		RebirthArith = RebirthArith,
		InventoryService = inv,
		UpgradeService = upg,
		Q3Credits = Q3Credits,
		PlayerDataService = pds,
	})
	local econ = EconomyService.new({
		registry = registry,
		LootRng = LootRng,
		QtyQuote = QtyQuote,
		ClickFormula = ClickFormula,
		Q3Credits = Q3Credits,
		InventoryService = inv,
		rng = Random.new(20261219),
		clock = function() return now end,
	})
	local eq = EquipService.new({
		EquipAllowlist = EquipAllowlist,
		InventoryService = inv,
	})
	local router = NetRouter.new({
		Protocol = Protocol,
		PlayerDataService = pds,
		EconomyService = econ,
		InventoryService = inv,
		UpgradeService = upg,
		RebirthService = reb,
		EquipService = eq,
		clock = function() return now end,
	})
	return {
		pds = pds,
		adapter = adapter,
		backing = backing,
		logs = logs,
		sleeps = sleeps,
		inv = inv,
		router = router,
		getNow = function() return now end,
		advance = function(dt) now += dt end,
	}
end

-- Find one valid registry entry for inventory tests.
local sampleEntry = nil
for _, e in pairs(registry.byId) do
	sampleEntry = e
	break
end
assertTrue(sampleEntry ~= nil, "registry has at least one entry")

-- 1. First join defaults
do
	local s = makeStack()
	local profile, err = s.pds:loadAsync(101)
	assertTrue(err == nil, "first join err nil")
	assertTrue(profile ~= nil, "first join profile created")
	assertEq(profile.wallet.balance, 10000, "default Case-Bux")
	assertEq(profile.wallet.tickets, 0, "default Tix")
	assertEq(profile.wallet.fraction, 0, "default fraction")
	assertEq(next(profile.inventory), nil, "default inventory empty")
	assertEq(profile.upgrades.multi, 1, "default Multi-Open 1")
	assertEq(profile.v, 1, "schema v1")
	local raw = s.adapter:rawPeek("u_101")
	assertTrue(raw ~= nil, "raw record written")
	assertEq(raw.meta.schemaVersion, 1, "meta.schemaVersion")
	assertEq(raw.meta.sessionLock.jobId, profile.lockToken, "lock jobId equals unique session token")
	assertEq(raw.meta.sessionLock.token, profile.lockToken, "lock token stored")
	assertEq(raw.meta.sessionLock.gen, 1, "lock gen starts at 1")
	assertEq(raw.meta.sessionLock.serverJobId, "job-A", "lock serverJobId recorded")
	assertTrue(raw.meta.sessionLock.jobId ~= "job-A", "session token is distinct from server JobId")
	assertEq(raw.meta.sessionLock.placeId, 123456, "lock placeId")
	assertEq(raw.meta.sessionLock.expiresAt, raw.meta.sessionLock.acquiredAt + 300, "lock lease 300s")
	assertTrue(hasLogEvent(s.logs, "load_new") ~= nil, "load_new logged")
end

-- 2. Save/load round trip of every field incl. exact fractional Tix
do
	local backing = {}
	local s1 = makeStack({ backing = backing, jobId = "job-1" })
	local p = assert(s1.pds:loadAsync(202))
	p.wallet.balance = 1234567890123
	p.wallet.tickets = 42
	p.wallet.fraction = 987654321
	p.rebirth.count = 7
	p.upgrades.click = 5
	p.upgrades.luck = 12
	p.upgrades.speed = 3
	p.upgrades.slots = 1
	p.upgrades.multi = 9
	p.q3.qualified = true
	p.q3.discoveries[sampleEntry.localId] = true
	p.q3.discoveryCount = 1
	p.q3.rarities[3] = true
	p.q3.rarityCount = 1
	p.q3.charges = 60
	assertTrue(s1.inv:grantCopy(p, sampleEntry, 4), "grant sample copy")
	p.inventory[sampleEntry.localId].locked = true
	p.inventory[sampleEntry.localId].equipped = true
	p.equipped = { "12345" }
	p.settingsObj:set("uiScale", 115)
	p.settingsObj:set("saleConfirm", false)
	p.settingsObj:set("reducedMotion", true)
	p.settingsObj:set("autoSellMaxRap", 500)
	p.settingsObj:set("autoSellRarities", { [1] = true, [2] = true })
	p.settingsObj:set("autoSell", true) -- must NOT persist armed
	p.stats.totalClicks = 55
	p.stats.totalOpens = 14
	p.stats.totalSales = 3
	p.receiptCounter = 14
	p.lastReceipt = { requestId = "open_202_xyz", stackId = sampleEntry.localId, quantity = 4 }
	p.receiptLedger = { "dp_001", "dp_002" }
	s1.pds:recordRequest(p, "req_roundtrip_01", { ok = true, code = "OK" })
	p.stateRev += 1

	local saved, saveErr = s1.pds:unloadAndSaveAsync(202)
	assertTrue(saved and saveErr == "OK", "round trip save ok")
	local rawAfterLeave = s1.adapter:rawPeek("u_202")
	assertEq(rawAfterLeave.meta.sessionLock, nil, "lock released on leave")
	assertEq(rawAfterLeave.wallet.balance, "1234567890123", "exact string balance")
	assertEq(rawAfterLeave.wallet.tickets, "42", "exact string tickets")
	assertEq(rawAfterLeave.wallet.fraction, 987654321, "exact fraction")

	local s2 = makeStack({ backing = backing, jobId = "job-2" })
	local p2, err2 = s2.pds:loadAsync(202)
	assertTrue(err2 == nil and p2 ~= nil, "round trip reload ok")
	assertEq(p2.wallet.balance, 1234567890123, "reloaded balance")
	assertEq(p2.wallet.tickets, 42, "reloaded tickets")
	assertEq(p2.wallet.fraction, 987654321, "reloaded fraction")
	assertEq(p2.rebirth.count, 7, "reloaded rebirth")
	assertEq(p2.upgrades.click, 5, "reloaded click upg")
	assertEq(p2.upgrades.luck, 12, "reloaded luck upg")
	assertEq(p2.upgrades.speed, 3, "reloaded speed upg")
	assertEq(p2.upgrades.slots, 1, "reloaded slots upg")
	assertEq(p2.upgrades.multi, 9, "reloaded multi upg")
	assertEq(p2.q3.qualified, true, "reloaded q3 qualified")
	assertEq(p2.q3.charges, 60, "reloaded q3 charges")
	assertEq(p2.q3.discoveryCount, 1, "reloaded q3 discoveryCount")
	assertEq(p2.q3.rarityCount, 1, "reloaded q3 rarityCount")
	local row = p2.inventory[sampleEntry.localId]
	assertTrue(row ~= nil, "reloaded inventory row exists")
	assertEq(row.quantity, 4, "reloaded qty")
	assertEq(row.locked, true, "reloaded locked")
	assertEq(row.equipped, true, "reloaded equipped")
	assertEq(p2.equipped[1], "12345", "reloaded equipped assetId")
	assertEq(p2.settingsObj:get("uiScale"), 115, "reloaded uiScale")
	assertEq(p2.settingsObj:get("saleConfirm"), false, "reloaded saleConfirm")
	assertEq(p2.settingsObj:get("reducedMotion"), true, "reloaded reducedMotion")
	assertEq(p2.settingsObj:get("autoSell"), false, "autoSell disarmed on rejoin")
	assertEq(p2.settingsObj:get("autoSellMaxRap"), 500, "reloaded autoSellMaxRap")
	assertEq(p2.stats.totalClicks, 55, "reloaded totalClicks")
	assertEq(p2.stats.totalOpens, 14, "reloaded totalOpens")
	assertEq(p2.stats.totalSales, 3, "reloaded totalSales")
	assertEq(p2.receiptCounter, 14, "reloaded receiptCounter")
	assertEq(p2.lastReceipt.requestId, "open_202_xyz", "reloaded lastReceipt")
	assertEq(#p2.receiptLedger, 2, "reloaded receiptLedger")
	assertTrue(s2.pds:findRequest(p2, "req_roundtrip_01") ~= nil, "reloaded processedRequestIds map")
end

-- 3. Load failure -> kick, NO reset (plus failing control: old reset-on-failure)
do
	local backing = {}
	local sSeed = makeStack({ backing = backing, jobId = "job-seed" })
	local pSeed = assert(sSeed.pds:loadAsync(303))
	pSeed.wallet.balance = 999999
	pSeed.stateRev += 1
	assertTrue(sSeed.pds:unloadAndSaveAsync(303))

	-- RC3: fail closed
	local failingAdapter = DataStoreAdapter.newMemory({
		backing = backing,
		alwaysFailUpdate = true,
		failErrorMessage = "503 DataStore outage",
	})
	local sFail = makeStack({ backing = backing, adapter = failingAdapter, jobId = "job-fail" })
	local pFail, errFail = sFail.pds:loadAsync(303)
	assertEq(pFail, nil, "load failure returns nil profile")
	assertTrue(errFail ~= nil and errFail.code == "DATASTORE_ERROR", "error code DATASTORE_ERROR")
	assertEq(errFail.message, PlayerDataService.KICK_LOAD_FAILED, "clear kick message")
	assertEq(sFail.pds:get(303), nil, "no profile cached on load failure")
	assertEq(failingAdapter:rawPeek("u_303").wallet.balance, "999999", "existing data NOT overwritten on load failure")
	assertTrue(#sFail.sleeps == 2, "retried with backoff before failing")
	assertTrue(hasLogEvent(sFail.logs, "load_fail") ~= nil, "load_fail logged")

	-- Failing control: old reset-on-failure behavior overwrites player wealth with 10,000
	local oldControlAdapter = DataStoreAdapter.newMemory({ backing = backing })
	local controlProfile = sFail.pds:createProfile(303)
	assertEq(controlProfile.wallet.balance, 10000, "failing control resets balance to 10000 (proving why fail-closed matters)")
	assertTrue(controlProfile.wallet.balance ~= tonumber(oldControlAdapter:rawPeek("u_303").wallet.balance), "failing control diverges from stored wealth")
end

-- 4. Lock held by live session -> wait/retry/kick
do
	local backing = {}
	local sA = makeStack({ backing = backing, jobId = "server-A", now = 1000 })
	assertTrue(sA.pds:loadAsync(404) ~= nil, "server A acquires lock")

	local sB = makeStack({ backing = backing, jobId = "server-B", now = 1010, loadMaxAttempts = 3, loadBackoffBase = 0.2 })
	local pB, errB = sB.pds:loadAsync(404)
	assertEq(pB, nil, "server B blocked by live lock")
	assertEq(errB.code, "LOCK_CONFLICT", "LOCK_CONFLICT error")
	assertEq(errB.message, PlayerDataService.KICK_LOCK_CONFLICT, "clear lock kick message")
	assertTrue(hasLogEvent(sB.logs, "load_lock_conflict") ~= nil, "lock conflict logged")
	assertEq(sA.adapter:rawPeek("u_404").meta.sessionLock.serverJobId, "server-A", "server A still holds lock")
end

-- 5. Expired lock takeover
do
	local backing = {}
	local sA = makeStack({ backing = backing, jobId = "server-A", now = 2000 })
	local pA = assert(sA.pds:loadAsync(505))
	pA.wallet.balance = 55555
	pA.stateRev += 1
	assertTrue(sA.pds:saveAsync(505, { releaseLock = false })) -- crashed without releasing lock

	-- Advance past 300s lease
	local sB = makeStack({ backing = backing, jobId = "server-B", now = 2305 })
	local pB, errB = sB.pds:loadAsync(505)
	assertTrue(errB == nil and pB ~= nil, "server B takes over expired lock")
	assertEq(pB.wallet.balance, 55555, "preserved server A saved data")
	assertEq(sB.adapter:rawPeek("u_505").meta.sessionLock.serverJobId, "server-B", "lock owned by server B")
	assertEq(sB.adapter:rawPeek("u_505").meta.sessionLock.jobId, pB.lockToken, "lock jobId equals server B token")
	assertEq(sB.adapter:rawPeek("u_505").meta.sessionLock.gen, 2, "lock gen bumped on takeover")
	assertTrue(hasLogEvent(sB.logs, "load_lock_takeover") ~= nil, "lock takeover logged")
end

-- 6. Concurrent sessions can't both write
do
	local backing = {}
	local sA = makeStack({ backing = backing, jobId = "server-A", now = 3000 })
	local pA = assert(sA.pds:loadAsync(606))
	pA.wallet.balance = 11111
	pA.stateRev += 1

	-- Server B steals after lease expires
	local sB = makeStack({ backing = backing, jobId = "server-B", now = 3400 })
	local pB = assert(sB.pds:loadAsync(606))
	pB.wallet.balance = 88888
	pB.stateRev += 1
	assertTrue(sB.pds:saveAsync(606, { force = true }))

	-- Stale Server A attempts to save — must be rejected with LOCK_LOST
	local okA, reasonA = sA.pds:saveAsync(606, { force = true })
	assertEq(okA, false, "stale session save rejected")
	assertEq(reasonA, "LOCK_LOST", "LOCK_LOST reason")
	assertEq(sB.adapter:rawPeek("u_606").wallet.balance, "88888", "server B write preserved")
	assertTrue(hasLogEvent(sA.logs, "save_lock_lost") ~= nil, "save_lock_lost logged")
end

-- 7. BindToClose flush
do
	local backing = {}
	local s = makeStack({ backing = backing, jobId = "server-BTC", now = 4000 })
	local p1 = assert(s.pds:loadAsync(701))
	local p2 = assert(s.pds:loadAsync(702))
	p1.wallet.balance = 20001
	p1.stateRev += 1
	p2.wallet.balance = 20002
	p2.stateRev += 1
	local res = s.pds:flushAllAsync({ timeoutSec = 27 })
	assertEq(res.total, 2, "flush total 2")
	assertEq(res.saved, 2, "flush saved 2")
	assertEq(res.failed, 0, "flush failed 0")
	assertEq(res.timedOut, false, "flush did not time out")
	assertEq(s.adapter:rawPeek("u_701").wallet.balance, "20001", "u_701 flushed")
	assertEq(s.adapter:rawPeek("u_702").wallet.balance, "20002", "u_702 flushed")
	assertEq(s.adapter:rawPeek("u_701").meta.sessionLock, nil, "u_701 lock released")
	assertEq(s.adapter:rawPeek("u_702").meta.sessionLock, nil, "u_702 lock released")
end

-- 8. Migration v0 -> v1 with backup (and backup failure aborts cleanly)
do
	local backing = {}
	local legacyV0 = {
		balance = 77777,
		tickets = 12,
		fraction = 500000000,
		rebirthCount = 2,
		upgrades = { click = 4 },
		recentRequests = { { id = "old_req_1", code = "OK", ts = 100 } },
	}
	backing["u_808"] = legacyV0
	local s = makeStack({ backing = backing, jobId = "server-MIG", now = 5000 })
	local p, err = s.pds:loadAsync(808)
	assertTrue(err == nil and p ~= nil, "v0->v1 migration succeeded")
	assertEq(p.v, 1, "upgraded to v1")
	assertEq(p.wallet.balance, 77777, "migrated balance")
	assertEq(p.wallet.tickets, 12, "migrated tickets")
	assertEq(p.wallet.fraction, 500000000, "migrated fraction")
	assertEq(p.rebirth.count, 2, "migrated rebirth count")
	assertEq(p.upgrades.click, 4, "migrated click upgrade")
	assertEq(p.upgrades.multi, 1, "defaulted multi upgrade")
	assertTrue(s.pds:findRequest(p, "old_req_1") ~= nil, "migrated requestId preserved")
	local bak = s.adapter:rawPeek("u_808_bak_v0")
	assertTrue(bak ~= nil, "backup key u_808_bak_v0 written before migrating")
	assertEq(bak.balance, 77777, "backup holds original raw v0 record")
	assertTrue(hasLogEvent(s.logs, "load_migration_backup") ~= nil, "backup logged")
	assertTrue(hasLogEvent(s.logs, "load_migrated") ~= nil, "migration logged")

	-- Backup failure aborts migration without overwriting primary key
	local bakFailBacking = { u_809 = { balance = 88888 } }
	local bakFailAdapter = DataStoreAdapter.newMemory({ backing = bakFailBacking, failBackupWrite = true })
	local sBakFail = makeStack({ backing = bakFailBacking, adapter = bakFailAdapter, jobId = "server-MIG2" })
	local pBF, errBF = sBakFail.pds:loadAsync(809)
	assertEq(pBF, nil, "backup failure aborts load")
	assertEq(errBF.code, "MIGRATION_BACKUP_FAILED", "MIGRATION_BACKUP_FAILED code")
	assertEq(bakFailAdapter:rawPeek("u_809").balance, 88888, "raw v0 untouched on backup fail")
end

-- 9. Future version rejected (no overwrite)
do
	local backing = {
		u_909 = {
			v = 99,
			meta = { schemaVersion = 99, savedAt = 1000 },
			wallet = { balance = "500000", tickets = "1", fraction = 0 },
		},
	}
	local s = makeStack({ backing = backing, jobId = "server-FUT" })
	local p, err = s.pds:loadAsync(909)
	assertEq(p, nil, "future version rejected")
	assertEq(err.code, "FUTURE_VERSION", "FUTURE_VERSION code")
	assertEq(err.message, PlayerDataService.KICK_FUTURE_VERSION, "clear future version message")
	assertEq(s.adapter:rawPeek("u_909").v, 99, "future version record NOT overwritten")
	assertTrue(hasLogEvent(s.logs, "load_future_version") ~= nil, "future version logged")
end

-- 10. Replayed requestId after rejoin ignored (no duplicate debit/grant/sale)
do
	local backing = {}
	local s1 = makeStack({ backing = backing, jobId = "server-R1", now = 6000 })
	local p1 = assert(s1.pds:loadAsync(1010))
	p1.wallet.balance = 50000
	local openReq = { caseId = 1, qty = 1, requestId = "open_replay_1010" }
	local r1 = s1.router:handle(1010, "OpenCase", openReq)
	assertTrue(r1.ok, "initial OpenCase succeeds")
	local balAfterOpen = p1.wallet.balance
	assertTrue(balAfterOpen < 50000, "balance debited once")
	assertTrue(s1.pds:unloadAndSaveAsync(1010))

	-- Rejoin on a fresh server instance and replay same requestId
	local s2 = makeStack({ backing = backing, jobId = "server-R2", now = 6010 })
	local p2 = assert(s2.pds:loadAsync(1010))
	assertEq(p2.wallet.balance, balAfterOpen, "balance matches after rejoin")
	local r2 = s2.router:handle(1010, "OpenCase", openReq)
	assertTrue(r2.ok and r2.code == Protocol.Codes.DUPLICATE_IGNORED, "replayed requestId ignored after rejoin")
	assertEq(p2.wallet.balance, balAfterOpen, "no duplicate debit on replay")
end

-- 11. Size guard (compaction + refuse on overflow)
do
	local backing = {}
	local s = makeStack({ backing = backing, jobId = "server-SZ", saveMaxBytes = 2000 })
	local p = assert(s.pds:loadAsync(1111))
	for i = 1, 50 do
		s.pds:recordRequest(p, "req_size_guard_padding_" .. string.format("%04d", i), { ok = true })
	end
	local okSave, reason = s.pds:saveAsync(1111, { force = true })
	assertTrue(okSave or reason == "SIZE_EXCEEDED", "size guard either compacted or refused cleanly")
	assertTrue(hasLogEvent(s.logs, "save_size_compact") ~= nil, "compaction attempted and logged")

	-- Strictly impossible limit -> refuses save and preserves prior good record
	local sTiny = makeStack({ backing = backing, jobId = "server-SZ", saveMaxBytes = 120 })
	local pTiny = assert(sTiny.pds:loadAsync(1111))
	pTiny.wallet.balance = 999999
	pTiny.stateRev += 1
	local okTiny, reasonTiny = sTiny.pds:saveAsync(1111, { force = true })
	assertEq(okTiny, false, "oversized save refused")
	assertEq(reasonTiny, "SIZE_EXCEEDED", "SIZE_EXCEEDED code")
	assertTrue(hasLogEvent(sTiny.logs, "save_size_exceeded") ~= nil, "save_size_exceeded logged")
end

-- 12. Inventory stack cap
do
	local s = makeStack({ maxStacks = 1 })
	local p = assert(s.pds:loadAsync(1212))
	local entryA, entryB = nil, nil
	for _, e in pairs(registry.byId) do
		if not entryA then entryA = e
		elseif e.localId ~= entryA.localId then entryB = e; break end
	end
	assertTrue(s.inv:grantCopy(p, entryA, 1), "first stack allowed")
	assertTrue(s.inv:grantCopy(p, entryA, 2), "incrementing existing stack allowed")
	local okB, errB = s.inv:grantCopy(p, entryB, 1)
	assertEq(okB, false, "second distinct stack rejected at cap")
	assertEq(errB, "STACK_LIMIT_EXCEEDED", "STACK_LIMIT_EXCEEDED code")
	assertEq(Protocol.Messages.STACK_LIMIT_EXCEEDED, "Inventory stack limit reached.", "clear stack limit message")
end

-- 13. Budget-aware autosave throttling & dirty tracking
do
	local backing = {}
	local s = makeStack({ backing = backing, jobId = "server-BUD", now = 7000, budget = 1, minAutosaveBudget = 2 })
	local p = assert(s.pds:loadAsync(1313))
	-- Clean profile -> autosave skipped
	p.nextAutosaveAt = 7000
	local tickClean = s.pds:autosaveTick(7000)
	assertEq(tickClean.saved, 0, "clean profile not saved")
	assertEq(tickClean.skipped, 1, "clean profile skipped")

	-- Dirty profile with low budget -> deferred
	p.wallet.balance = 33333
	p.stateRev += 1
	p.nextAutosaveAt = 7010
	local tickLow = s.pds:autosaveTick(7010)
	assertEq(tickLow.failed, 1, "low budget autosave deferred")
	assertTrue(hasLogEvent(s.logs, "save_budget_defer") ~= nil, "save_budget_defer logged")

	-- Restore budget -> autosave succeeds and clears dirty flag
	s.adapter:setBudget(20)
	p.nextAutosaveAt = 7020
	local tickOk = s.pds:autosaveTick(7020)
	assertEq(tickOk.saved, 1, "dirty profile saved when budget available")
	assertEq(s.pds:isDirty(p), false, "dirty cleared after autosave")
end

-- 14. Studio saving-off notice gating (Studio only, never hosted)
do
	local sStudio = makeStack({ isStudio = true, savingOffNotice = PlayerDataService.STUDIO_SAVING_OFF_NOTICE })
	local pStudio = assert(sStudio.pds:loadAsync(1414))
	local snapStudio = sStudio.pds:snapshot(pStudio)
	assertEq(snapStudio.notice, "Saving is off in this test session", "Studio notice present")

	local sHosted = makeStack({ isStudio = false, savingOffNotice = PlayerDataService.STUDIO_SAVING_OFF_NOTICE })
	local pHosted = assert(sHosted.pds:loadAsync(1415))
	local snapHosted = sHosted.pds:snapshot(pHosted)
	assertEq(snapHosted.notice, nil, "Hosted snapshot never sends Studio notice")
end

-- 15. Observability PII check
do
	local s = makeStack()
	assertTrue(s.pds:loadAsync(1515) ~= nil)
	for _, entry in ipairs(s.logs) do
		assertTrue(entry.fields.name == nil and entry.fields.displayName == nil and entry.fields.email == nil, "no PII in structured logs")
		assertTrue(entry.fields.userId == nil and entry.fields.key == nil and entry.fields.jobId == nil, "no identifiers in structured logs")
	end
end

-- 16. [v1.9.1 P1] Stale save after B acquires, saves, and releases (absent lock) + same-JobId tokens + kick
do
	local backing = {}
	local kicked = {}
	local sA = makeStack({ backing = backing, jobId = "shared-job", now = 10000 })
	sA.pds._onLockLost = function(uid, msg) kicked[#kicked + 1] = { uid = uid, msg = msg } end
	local pA = assert(sA.pds:loadAsync(1601))
	pA.wallet.balance = 11111
	pA.stateRev += 1

	-- Lease expires; B acquires on SAME JobId, saves 88888, and RELEASES lock (sessionLock = nil)
	local sB = makeStack({ backing = backing, jobId = "shared-job", now = 10400 })
	local pB = assert(sB.pds:loadAsync(1601))
	assertTrue(pB.lockToken ~= pA.lockToken, "unique per-load session tokens even on same JobId")
	assertEq(pB.lockGen, pA.lockGen + 1, "lockGen incremented on takeover")
	pB.wallet.balance = 88888
	pB.stateRev += 1
	assertTrue(sB.pds:unloadAndSaveAsync(1601))
	assertEq(sB.adapter:rawPeek("u_1601").meta.sessionLock, nil, "B released lock (absent)")

	-- Failing control: old negative-only check permits A when existingLock is nil!
	local oldCheckPermitsStale = (sB.adapter:rawPeek("u_1601").meta.sessionLock == nil)
	assertTrue(oldCheckPermitsStale, "failing control: absent lock would permit old stale write")

	-- Fixed v1.9.1: positive ownership required -> cancel, mark lockLost, stop autosave, kick
	local okA, reasonA = sA.pds:saveAsync(1601, { force = true })
	assertEq(okA, false, "stale A rejected against absent lock")
	assertEq(reasonA, "LOCK_LOST", "LOCK_LOST returned")
	assertEq(sB.adapter:rawPeek("u_1601").wallet.balance, "88888", "B save preserved after release")
	assertEq(pA.lockLost, true, "lockLost marked")
	assertEq(pA.readOnly, true, "readOnly marked")
	assertEq(pA.autosaveStopped, true, "autosave stopped")
	assertEq(#kicked, 1, "onLockLost kick callback invoked")
	assertEq(kicked[1].msg, PlayerDataService.KICK_LOCK_LOST, "clear lock-lost kick message")
	pA.nextAutosaveAt = 10400
	local tickAfter = sA.pds:autosaveTick(10400)
	assertEq(tickAfter.saved, 0, "autosave skips lock-lost profile")
	assertEq(tickAfter.failed, 0, "autosave stopped, not retried")
end

-- 17. [v1.9.1 P1] Strict validation, ALL version fields, quarantine without overwriting original
do
	local cases = {
		{ name = "future v with meta v1", rec = { v = 99, meta = { schemaVersion = 1, savedAt = 1000 }, wallet = { balance = "5", tickets = "0", fraction = 0 }, rebirth = { count = 0 }, upgrades = {}, q3 = { qualified = false, discoveries = {}, rarities = {}, charges = 0 }, inventory = {}, equipped = {}, settings = {} }, want = "CORRUPT_DATA" },
		{ name = "meta future v with v1", rec = { v = 1, meta = { schemaVersion = 99, savedAt = 1000 }, wallet = { balance = "5", tickets = "0", fraction = 0 }, rebirth = { count = 0 }, upgrades = {}, q3 = { qualified = false, discoveries = {}, rarities = {}, charges = 0 }, inventory = {}, equipped = {}, settings = {} }, want = "CORRUPT_DATA" },
		{ name = "string meta version", rec = { v = 1, meta = { schemaVersion = "2" } }, want = "CORRUPT_DATA" },
		{ name = "bad wallet balance", rec = { v = 1, meta = { schemaVersion = 1, savedAt = 1 }, wallet = { balance = "not-a-num", tickets = "0", fraction = 0 }, rebirth = { count = 0 }, upgrades = {}, q3 = { qualified = false, discoveries = {}, rarities = {}, charges = 0 }, inventory = {}, equipped = {}, settings = {} }, want = "CORRUPT_DATA" },
		{ name = "fraction out of range", rec = { v = 1, meta = { schemaVersion = 1, savedAt = 1 }, wallet = { balance = "100", tickets = "0", fraction = 1000000000 }, rebirth = { count = 0 }, upgrades = {}, q3 = { qualified = false, discoveries = {}, rarities = {}, charges = 0 }, inventory = {}, equipped = {}, settings = {} }, want = "CORRUPT_DATA" },
		{ name = "bad inventory qty", rec = { v = 1, meta = { schemaVersion = 1, savedAt = 1 }, wallet = { balance = "100", tickets = "0", fraction = 0 }, rebirth = { count = 0 }, upgrades = {}, q3 = { qualified = false, discoveries = {}, rarities = {}, charges = 0 }, inventory = { ["1"] = { q = -3 } }, equipped = {}, settings = {} }, want = "CORRUPT_DATA" },
		{ name = "non-table upgrades", rec = { v = 1, meta = { schemaVersion = 1, savedAt = 1 }, wallet = { balance = "100", tickets = "0", fraction = 0 }, rebirth = { count = 0 }, upgrades = "oops", q3 = { qualified = false, discoveries = {}, rarities = {}, charges = 0 }, inventory = {}, equipped = {}, settings = {} }, want = "CORRUPT_DATA" },
		{ name = "bad v0 wallet type", rec = { wallet = "corrupt" }, want = "CORRUPT_DATA" },
	}
	-- Failing control: old extractSchemaVersion returned meta.schemaVersion (1) even when v = 99!
	local mismatch = cases[1].rec
	local oldExtract = (type(mismatch.meta) == "table" and type(mismatch.meta.schemaVersion) == "number") and mismatch.meta.schemaVersion or mismatch.v
	assertEq(oldExtract, 1, "failing control: old extractor masked v=99 with meta.schemaVersion=1")

	for i, c in ipairs(cases) do
		local uid = 1700 + i
		local backing = { ["u_" .. uid] = c.rec }
		local s = makeStack({ backing = backing, now = 11000 + i })
		local p, err = s.pds:loadAsync(uid)
		assertEq(p, nil, "rejected: " .. c.name)
		assertEq(err.code, c.want, "error code for " .. c.name)
		assertEq(s.pds:get(uid), nil, "no profile cached for " .. c.name)
		local rawAfter = s.adapter:rawPeek("u_" .. uid)
		assertTrue(rawAfter ~= nil, "original preserved for " .. c.name)
		assertEq(rawAfter.meta and rawAfter.meta.sessionLock, nil, "lock NOT claimed on corrupt record: " .. c.name)
		local qKey = "u_" .. uid .. "_quarantine_v1_" .. (11000 + i)
		assertTrue(s.adapter:rawPeek(qKey) ~= nil, "quarantine copy saved for " .. c.name)
		assertTrue(hasLogEvent(s.logs, "load_corrupt") ~= nil, "sanitized load_corrupt logged for " .. c.name)
	end
end

-- 18. [v1.9.1 P1] Migration computes from CURRENT record inside UpdateAsync (no stale overwrite)
do
	local backing = {
		u_1801 = { balance = 77777, tickets = 2, fraction = 100 },
	}
	local injected = false
	local adapter = DataStoreAdapter.newMemory({
		backing = backing,
		storeName = "CC_Player_Test_v1",
		onBeforeUpdate = function(key, cur, ad)
			-- Simulate Server B committing an update to v0 right after Phase 1 backup read
			-- and BEFORE Phase 3 migration + lock acquisition!
			if key == "u_1801" and not injected and ad:rawPeek("u_1801_bak_v0") ~= nil then
				injected = true
				ad:rawSeed("u_1801", { balance = 99999, tickets = 9, fraction = 250 })
			end
		end,
	})
	-- Failing control: old two-step migration wrote the pre-read stale snapshot (77777).
	assertTrue(backing["u_1801"].balance == 77777, "failing control: stale v0 snapshot starts at 77777")

	local s = makeStack({ backing = backing, adapter = adapter, jobId = "mig-race", now = 12000 })
	local p, err = s.pds:loadAsync(1801)
	assertTrue(err == nil and p ~= nil, "migration under concurrent v0 update succeeded")
	assertEq(p.wallet.balance, 99999, "migrated FRESH intervening balance 99999, not stale 77777")
	assertEq(p.wallet.tickets, 9, "migrated fresh tickets")
	assertEq(p.wallet.fraction, 250, "migrated fresh fraction")
	assertEq(adapter:rawPeek("u_1801_bak_v0").balance, 77777, "backup key kept original raw v0")
	assertEq(adapter:rawPeek("u_1801").meta.sessionLock.jobId, p.lockToken, "lock claimed atomically with migration")
end

-- 19. [v1.9.1 P1] Dirty mutations during yielding save are preserved and saved again
do
	local backing = {}
	local adapter = DataStoreAdapter.newMemory({ backing = backing, storeName = "CC_Player_Test_v1" })
	local s = makeStack({ backing = backing, adapter = adapter, jobId = "dirty-race", now = 13000 })
	local p = assert(s.pds:loadAsync(1901))
	p.wallet.balance = 20000
	p.stateRev += 1

	local mutated = false
	adapter.onBeforeUpdate = function(key)
		if key == "u_1901" and not mutated then
			mutated = true
			-- Player clicks/earns while save is in flight!
			p.wallet.balance = 44444
			p.stateRev += 1
		end
	end

	local ok1, r1 = s.pds:saveAsync(1901, { force = true })
	assertTrue(ok1 and r1 == "OK", "first save succeeded")
	assertEq(adapter:rawPeek("u_1901").wallet.balance, "20000", "first save wrote serialized snapshot")
	-- Failing control: old code set dirty=false and lastSavedStateRev=profile.stateRev (2), losing 44444.
	assertEq(p.lastSavedStateRev, 1, "lastSavedStateRev stays at serialized rev 1, not 2")
	assertEq(s.pds:isDirty(p), true, "dirty kept true after in-flight mutation")
	assertTrue(hasLogEvent(s.logs, "save_dirty_during_save") ~= nil, "save_dirty_during_save logged")

	-- Follow-up autosave persists the new mutation and THEN clears dirty
	local tick = s.pds:autosaveTick(13000)
	assertEq(tick.saved, 1, "follow-up autosave ran immediately")
	assertEq(adapter:rawPeek("u_1901").wallet.balance, "44444", "in-flight mutation persisted")
	assertEq(s.pds:isDirty(p), false, "dirty cleared once current rev == serialized rev")
end

-- 20. [v1.9.1 P1] Hosted init fails closed (no silent unsaved memory mode)
do
	local logs = {}
	local hostedNoAdapter = PlayerDataService.new({
		Protocol = Protocol,
		Q3Credits = Q3Credits,
		SettingsSchema = SettingsSchema,
		UpgradeCatalog = UpgradeCatalog,
		registry = registry,
		adapter = nil,
		useDataStore = true,
		isStudio = false,
		logger = function() end,
		logs = logs,
	})
	local pH, errH = hostedNoAdapter:loadAsync(2001)
	assertEq(pH, nil, "hosted server with nil adapter fails closed")
	assertEq(errH.code, "SERVICE_UNAVAILABLE", "SERVICE_UNAVAILABLE error")
	assertEq(errH.message, PlayerDataService.KICK_SERVICE_UNAVAILABLE, "clear service unavailable message")
	assertEq(hostedNoAdapter:load(2001), nil, "hosted direct load() also refuses unsaved play")
	assertTrue(hasLogEvent(logs, "persistence_unavailable") ~= nil, "persistence_unavailable logged")

	-- Studio-only memory fallback still allowed
	local studioNoAdapter = PlayerDataService.new({
		Protocol = Protocol,
		Q3Credits = Q3Credits,
		SettingsSchema = SettingsSchema,
		UpgradeCatalog = UpgradeCatalog,
		registry = registry,
		adapter = nil,
		useDataStore = true,
		isStudio = true,
		logger = function() end,
	})
	local pS, errS = studioNoAdapter:loadAsync(2002)
	assertTrue(pS ~= nil and errS == nil, "Studio memory fallback allowed")
end

-- 21. [v1.9.1 P2] Departed player during yielding load discards profile & releases own lock only
do
	local backing = {}
	local s = makeStack({ backing = backing, jobId = "depart-test", now = 14000 })
	local joinGen = s.pds:beginJoin(2101)
	s.adapter.delaySeconds = 1
	s.adapter.onDelay = function(dt, key, op)
		if key == "u_2101" and op == "update" then
			s.adapter.onDelay = nil -- only delay load acquire
			s.pds:cancelJoin(2101, joinGen) -- player leaves while load yields!
		end
	end
	local p, err = s.pds:loadAsync(2101, { joinGen = joinGen })
	assertEq(p, nil, "departed player profile discarded")
	assertEq(err.code, "PLAYER_LEFT", "PLAYER_LEFT code")
	assertEq(s.pds:get(2101), nil, "never registered in profiles / autosave")
	assertEq(s.adapter:rawPeek("u_2101").meta.sessionLock, nil, "lock released after delayed departure")
	assertTrue(hasLogEvent(s.logs, "load_discarded_departed") ~= nil, "discarded after delayed departure")
	-- Pre-acquire cancellation when already departed before loop starts
	local joinGenPre = s.pds:beginJoin(2100)
	s.pds:cancelJoin(2100, joinGenPre)
	local pPre, errPre = s.pds:loadAsync(2100, { joinGen = joinGenPre })
	assertEq(pPre, nil, "pre-departed returns nil")
	assertEq(errPre.code, "PLAYER_LEFT", "pre-departed code")
	assertEq(s.adapter:rawPeek("u_2100"), nil, "no DataStore write when already departed")
	assertTrue(hasLogEvent(s.logs, "load_cancelled_departed") ~= nil, "cancelled before acquire")

	-- Also test player leaving AFTER UpdateAsync acquires the lock (positive-ownership orphan release)
	local backing2 = {}
	local s2 = makeStack({ backing = backing2, jobId = "depart-post", now = 14100 })
	local joinGen2 = s2.pds:beginJoin(2102)
	s2.adapter.onAfterUpdate = function(key)
		if key == "u_2102" then
			s2.adapter.onAfterUpdate = nil
			s2.pds:cancelJoin(2102, joinGen2)
		end
	end
	local p2, err2 = s2.pds:loadAsync(2102, { joinGen = joinGen2 })
	assertEq(p2, nil, "post-acquire departed profile discarded")
	assertEq(err2.code, "PLAYER_LEFT", "PLAYER_LEFT code post-acquire")
	assertEq(s2.pds:get(2102), nil, "post-acquire profile never registered")
	assertEq(s2.adapter:rawPeek("u_2102").meta.sessionLock, nil, "orphan lock released via positive ownership")
	assertTrue(hasLogEvent(s2.logs, "load_discarded_departed") ~= nil, "load_discarded_departed logged")

	-- Orphan release must NOT clobber another session's lock
	local s3 = makeStack({ backing = backing2, jobId = "depart-steal", now = 14200 })
	local joinGen3 = s3.pds:beginJoin(2102)
	local stolenToken = "server-B-guid"
	s3.adapter.onAfterUpdate = function(key, val, ad)
		if key == "u_2102" then
			s3.adapter.onAfterUpdate = nil
			local stolen = ad:rawPeek("u_2102")
			stolen.meta.sessionLock = { jobId = stolenToken, token = stolenToken, gen = 99, expiresAt = 99999 }
			ad:rawSeed("u_2102", stolen)
			s3.pds:cancelJoin(2102, joinGen3)
		end
	end
	local p3 = s3.pds:loadAsync(2102, { joinGen = joinGen3 })
	assertEq(p3, nil, "departed profile discarded even when lock stolen")
	assertEq(s3.adapter:rawPeek("u_2102").meta.sessionLock.token, stolenToken, "other session's lock preserved")
end

-- 22. [v1.9.1 P2] Fake adapter models UpdateAsync contention retries, nil cancel, delay, throttling
do
	local ad = DataStoreAdapter.newMemory({
		backing = { counter = 0 },
		throttleCount = 1,
		maxUpdateRetries = 5,
	})
	local okT, errT = pcall(function() return ad:updateAsync("counter", function(v) return (v or 0) + 1 end) end)
	assertEq(okT, false, "throttle error thrown")
	assertTrue(tostring(errT):find("throttled", 1, true) ~= nil, "throttle message present")

	local injected = 0
	ad.onBeforeCommit = function(key, attempt)
		if attempt <= 2 then
			injected += 1
			ad:rawSeed(key, attempt * 10) -- mutate stored value to force retry!
		end
	end
	local seen = {}
	local finalVal = ad:updateAsync("counter", function(v)
		seen[#seen + 1] = v
		return (v or 0) + 1
	end)
	assertEq(#seen, 3, "callback invoked 3 times under contention")
	assertEq(seen[1], 0, "attempt 1 saw 0")
	assertEq(seen[2], 10, "attempt 2 saw mutated 10")
	assertEq(seen[3], 20, "attempt 3 saw mutated 20")
	assertEq(finalVal, 21, "final value computed from latest attempt")
	assertEq(ad:rawPeek("counter"), 21, "stored value matches finalVal")

	ad.onBeforeCommit = nil
	local cancelRes = ad:updateAsync("counter", function() return nil end)
	assertEq(cancelRes, nil, "nil return cancels write")
	assertEq(ad:rawPeek("counter"), 21, "stored value untouched on nil cancel")
end

-- 23. [v1.9.1 P3] Log redaction & error sanitization gate
do
	local backing = {}
	local ad = DataStoreAdapter.newMemory({
		backing = backing,
		failUpdateCount = 1,
		failErrorMessage = "Failed for u_99887766 jobId=secret-job-123 guid=12345678-1234-1234-1234-1234567890ab uid=99887766",
	})
	local s = makeStack({ backing = backing, adapter = ad, jobId = "secret-job-123", now = 15000 })
	local p = assert(s.pds:loadAsync(99887766))
	assertTrue(p ~= nil, "load succeeded on retry after sanitized failure")
	for _, entry in ipairs(s.logs) do
		assertTrue(entry.event ~= "load_start", "no routine load_start log")
		assertTrue(entry.fields.userId == nil, "userId omitted from logs")
		assertTrue(entry.fields.key == nil, "key omitted from logs")
		assertTrue(entry.fields.backupKey == nil, "backupKey omitted from logs")
		assertTrue(entry.fields.jobId == nil, "jobId omitted from logs")
		assertTrue(entry.fields.holderJobId == nil, "holderJobId omitted from logs")
		if entry.fields.reason ~= nil then
			local r = tostring(entry.fields.reason)
			assertTrue(not r:find("99887766", 1, true), "raw userId redacted from error reason")
			assertTrue(not r:find("u_99887766", 1, true), "raw key redacted from error reason")
			assertTrue(not r:find("secret-job-123", 1, true), "raw jobId redacted from error reason")
			assertTrue(not r:find("12345678-1234-1234-1234-1234567890ab", 1, true), "raw GUID redacted from error reason")
		end
	end
end

-- 24. [v1.9.2 P1] Rapid leave/rejoin with delayed release never reuses departing profile
do
	local backing = {}
	local uid = 555123
	local now = 20000
	local pauseUnload = false
	local unloadCo = nil
	local unloadDone = false
	local ad = DataStoreAdapter.newMemory({ backing = backing })
	local sleepFn
	sleepFn = function(dt)
		now += (dt or 0.05)
		if unloadCo and not unloadDone then
			local okRes, tag = coroutine.resume(unloadCo)
			assertTrue(okRes, "delayed unload coroutine resumed cleanly: " .. tostring(tag))
			if coroutine.status(unloadCo) == "dead" then
				unloadDone = true
			end
		end
	end
	local s = makeStack({
		backing = backing,
		adapter = ad,
		clock = function() return now end,
		sleep = sleepFn,
	})

	-- Session 1 loads and mutates balance to 77777.
	local gen1 = s.pds:beginJoin(uid)
	local p1 = assert(s.pds:loadAsync(uid, { joinGen = gen1 }))
	p1.wallet.balance = 77777
	s.pds:markDirty(p1)

	-- Delay session 1's release save mid-UpdateAsync.
	pauseUnload = true
	ad.onTransformAttempt = function(k, _attempt)
		if pauseUnload and k == s.pds:keyForUser(uid) then
			pauseUnload = false
			coroutine.yield("unload_paused")
		end
	end

	unloadCo = coroutine.create(function()
		s.pds:cancelJoin(uid, gen1)
		local okU, reasonU = s.pds:unloadAndSaveAsync(uid, { joinGen = gen1 })
		assertTrue(okU, "session 1 delayed unload succeeded: " .. tostring(reasonU))
	end)
	local okStart, tagStart = coroutine.resume(unloadCo)
	assertTrue(okStart and tagStart == "unload_paused", "session 1 unload paused while unloading")

	-- Departing profile must NOT be visible as active during unload.
	assertEq(s.pds:get(uid), nil, "departing profile hidden during delayed unload")

	-- Rapid rejoin on same server: must wait for session 1's final save + lock release, then load fresh.
	local gen2 = s.pds:beginJoin(uid)
	local p2, err2 = s.pds:loadAsync(uid, { joinGen = gen2 })
	assertTrue(p2 ~= nil, "session 2 loaded fresh after waiting for unload: " .. tostring(err2 and err2.code))
	assertTrue(unloadDone, "session 1 unload finished before session 2 completed load")
	assertTrue(p2 ~= p1, "session 2 did NOT reuse session 1 profile object")
	assertTrue(p2.joinGen == gen2 and p2.lockToken ~= p1.lockToken, "session 2 has distinct joinGen and lockToken")
	assertEq(p2.wallet.balance, 77777, "session 2 loaded latest persisted balance from DataStore")
	assertEq(s.pds:get(uid), p2, "session 1 unload did NOT delete session 2 active profile")

	-- Failing control: calling unload for stale gen1 must NOT remove session 2.
	local staleOk, staleReason = s.pds:unloadAndSaveAsync(uid, { joinGen = gen1 })
	assertEq(staleOk, false, "stale gen1 unload does not run")
	assertEq(staleReason, "NOT_LOADED", "stale gen1 unload returns NOT_LOADED")
	assertEq(s.pds:get(uid), p2, "active session 2 profile preserved after stale unload call")

	-- Bounded wait timeout fails closed instead of reusing unloading profile.
	ad.onTransformAttempt = nil
	local stuckUid = 555124
	local stuckNow = 25000
	local sStuck = makeStack({
		backing = {},
		clock = function() return stuckNow end,
		sleep = function(dt) stuckNow += (dt or 0.05) end,
		unloadWaitSeconds = 0.2,
		unloadWaitPollSeconds = 0.05,
	})
	sStuck.pds._unloading[stuckUid] = { ["1:tok1"] = true }
	local genStuck = sStuck.pds:beginJoin(stuckUid)
	local pStuck, errStuck = sStuck.pds:loadAsync(stuckUid, { joinGen = genStuck })
	assertEq(pStuck, nil, "loadAsync fails closed when unload wait times out")
	assertEq(errStuck.code, "LOCK_CONFLICT", "unload timeout returns LOCK_CONFLICT")
end

-- 25. [v1.9.2 P1] Oversized decimal values rejected before lock + deserializeProfile errors
do
	local function makeBaseRecord(uid)
		return {
			v = 1,
			meta = { schemaVersion = 1, savedAt = 1000 },
			saveSeq = 2,
			updatedAt = 1000,
			wallet = { balance = "5000", tickets = "10", fraction = 0 },
			rebirth = { count = 1 },
			upgrades = { click = 0, luck = 0, speed = 0, slots = 0, multi = 1 },
			q3 = { qualified = false, discoveries = {}, rarities = {}, charges = 0 },
			inventory = {},
			equipped = {},
			settings = {},
		}
	end

	local cases = {
		{ name = "400-digit tickets", mutate = function(r) r.wallet.tickets = string.rep("9", 400) end },
		{ name = "Case-Bux > 2^53 (number)", mutate = function(r) r.wallet.balance = 9007199254740992 end },
		{ name = "Case-Bux > 2^53 (string)", mutate = function(r) r.wallet.balance = "9007199254740993" end },
		{ name = "Case-Bux 1e20", mutate = function(r) r.wallet.balance = 1e20 end },
	}
	for _, tc in ipairs(cases) do
		local backing = {}
		local uid = 777001
		local bad = makeBaseRecord(uid)
		tc.mutate(bad)
		local ad = DataStoreAdapter.newMemory({ backing = backing })
		local s = makeStack({ backing = backing, adapter = ad, now = 30000 })
		local key = s.pds:keyForUser(uid)
		ad:rawSeed(key, bad)
		local beforeSnap = ad:rawPeek(key)

		local p, err = s.pds:loadAsync(uid)
		assertEq(p, nil, tc.name .. ": load rejected")
		assertEq(err.code, "CORRUPT_DATA", tc.name .. ": rejected as CORRUPT_DATA")
		local afterSnap = ad:rawPeek(key)
		assertEq(afterSnap.wallet.tickets, beforeSnap.wallet.tickets, tc.name .. ": tickets untouched")
		assertEq(afterSnap.wallet.balance, beforeSnap.wallet.balance, tc.name .. ": balance untouched")
		assertTrue(afterSnap.meta.sessionLock == nil, tc.name .. ": lock NOT claimed on corrupt record")

		-- Quarantine key created.
		local qFound = false
		for k in pairs(backing) do
			if tostring(k):find(key .. "_quarantine_", 1, true) then
				qFound = true
			end
		end
		assertTrue(qFound, tc.name .. ": corrupt record quarantined")

		-- Failing control: deserializeProfile must error rather than substituting zero.
		local okDeser = pcall(function()
			s.pds:deserializeProfile(uid, bad)
		end)
		assertEq(okDeser, false, tc.name .. ": deserializeProfile errors on invalid value")
	end

	-- Passing boundary control: MAX_SAFE (9007199254740991) is accepted and preserved exactly.
	local okBacking = {}
	local okUid = 777002
	local okRec = makeBaseRecord(okUid)
	okRec.wallet.balance = "9007199254740991"
	okRec.wallet.tickets = "9007199254740991"
	local okAd = DataStoreAdapter.newMemory({ backing = okBacking })
	local sOk = makeStack({ backing = okBacking, adapter = okAd, now = 30000 })
	okAd:rawSeed(sOk.pds:keyForUser(okUid), okRec)
	local pOk = assert(sOk.pds:loadAsync(okUid))
	assertEq(pOk.wallet.balance, 9007199254740991, "MAX_SAFE balance accepted exactly")
	assertEq(pOk.wallet.tickets, 9007199254740991, "MAX_SAFE tickets accepted exactly")
end

-- 26. [v1.9.2 P3] Expanded error redaction covers short key=value, key: value, >=4 digits & GUIDs
do
	local backing = {}
	local ad = DataStoreAdapter.newMemory({
		backing = backing,
		failUpdateCount = 1,
		failErrorMessage = "DataStore 502 userId=1234 token=abc123 uid=42 id=9 key=k7 Session: s_9 JOB: j-99 ref 4321 12345678-1234-1234-1234-1234567890ab",
	})
	local s = makeStack({ backing = backing, adapter = ad, now = 35000 })
	local p = assert(s.pds:loadAsync(4242))
	assertTrue(p ~= nil, "load succeeded after retry")
	local sawRetry = false
	for _, entry in ipairs(s.logs) do
		if entry.event == "load_retry" then
			sawRetry = true
			local r = tostring(entry.fields.reason)
			assertTrue(r:find("502", 1, true) ~= nil, "3-digit HTTP code preserved: " .. r)
			assertTrue(not r:find("1234", 1, true), "userId=1234 redacted: " .. r)
			assertTrue(not r:find("abc123", 1, true), "token=abc123 redacted: " .. r)
			assertTrue(not r:find("uid=42", 1, true), "uid=42 value redacted: " .. r)
			assertTrue(not r:find("id=9", 1, true), "id=9 value redacted: " .. r)
			assertTrue(not r:find("k7", 1, true), "key=k7 value redacted: " .. r)
			assertTrue(not r:find("s_9", 1, true), "Session: s_9 value redacted: " .. r)
			assertTrue(not r:find("j-99", 1, true), "JOB: j-99 value redacted: " .. r)
			assertTrue(not r:find("4321", 1, true), "4-digit run redacted: " .. r)
			assertTrue(not r:find("12345678-1234-1234-1234-1234567890ab", 1, true), "GUID redacted: " .. r)
		end
	end
	assertTrue(sawRetry, "saw sanitized load_retry log entry")
end

print("PASS rc3_persistence_test: defaults, round-trip w/ exact fraction, fail-closed + failing control, live lock conflict, expired takeover, concurrent write guard, BindToClose flush, v0->v1 migration + backup, future version reject, replay dedupe after rejoin, size guard, stack cap, budget throttle, Studio notice, PII/redaction gate, v1.9.1 positive-ownership stale save, strict validation+quarantine, atomic migration race, dirty-rev save race, hosted fail-closed, departed-player orphan release, faithful UpdateAsync contention, v1.9.2 rapid rejoin/generation isolation, strict safe-integer/decimal rejection & expanded error redaction passed")

-- v2.2: live server mutations populate persistent counters, not request attempts.
do
	local s = makeStack()
	local uid = 22001
	local p = assert(s.pds:loadAsync(uid))
	local function act(endpoint, payload)
		s.advance(1)
		return s.router:handle(uid, endpoint, payload)
	end
	assertEq(p.stats.totalClicks, 0, "new click total")
	assertEq(p.stats.totalOpens, 0, "new open total")
	assertTrue(act("Click", { clientSeq = 1 }).ok, "credit first click")
	assertTrue(act("Click", { clientSeq = 2 }).ok, "credit second click")
	assertTrue(not act("Click", { clientSeq = -1 }).ok, "reject invalid click")
	local originalBalance = p.wallet.balance
	p.wallet.balance = Protocol.MAX_SAFE
	assertEq(act("Click", { clientSeq = 3 }).code, "CAPACITY_EXCEEDED", "reject overflowing credit")
	p.wallet.balance = originalBalance
	assertEq(p.stats.totalClicks, 2, "only credited clicks count")
	p.upgrades.multi = 2
	local open = { caseId = 1, qty = 2, requestId = "V22_stats_open_01" }
	local r = act("OpenCase", open)
	assertTrue(r.ok, "open Multi-Open stack")
	assertEq(r.data.receipt.qty, 2, "Multi-Open awards two copies")
	assertEq(p.stats.totalOpens, 1, "Multi-Open counts one opening action")
	assertEq(act("OpenCase", open).code, "DUPLICATE_IGNORED", "replay same opening")
	assertEq(p.stats.totalOpens, 1, "duplicate does not count")
	local again = { requestId = "V22_stats_again_01" }
	assertTrue(act("OpenAgain", again).ok, "repeat last opening")
	assertEq(act("OpenAgain", again).code, "DUPLICATE_IGNORED", "replay OpenAgain")
	assertEq(act("OpenAgain", { requestId = "V22_stats_short_01" }).code, "INSUFFICIENT_FUNDS", "reject unaffordable opening")
	assertEq(p.stats.totalOpens, 2, "only completed distinct opening actions count")
	assertTrue(s.pds:unloadAndSaveAsync(uid), "save accepted action totals")
	local loaded = assert(s.pds:loadAsync(uid))
	assertEq(loaded.stats.totalClicks, 2, "credited clicks round trip")
	assertEq(loaded.stats.totalOpens, 2, "opening actions round trip")

	loaded.stats.totalClicks = Protocol.MAX_SAFE
	loaded.stats.totalOpens = Protocol.MAX_SAFE
	loaded.wallet.balance = 10000
	assertTrue(act("Click", { clientSeq = 4 }).ok, "analytics saturation does not stop clicks")
	assertTrue(act("OpenCase", { caseId = 1, qty = 1, requestId = "V22_stats_saturation" }).ok, "analytics saturation does not stop openings")
	assertEq(loaded.stats.totalClicks, Protocol.MAX_SAFE, "saturate click count at exact safe integer")
	assertEq(loaded.stats.totalOpens, Protocol.MAX_SAFE, "saturate open count at exact safe integer")
	assertTrue(s.pds:unloadAndSaveAsync(uid))
	local saturated = assert(s.pds:loadAsync(uid))
	assertEq(saturated.stats.totalClicks, Protocol.MAX_SAFE, "saturated clicks remain recoverable")
	assertEq(saturated.stats.totalOpens, Protocol.MAX_SAFE, "saturated openings remain recoverable")
end

-- v2.2: all negative user storage operations run only through the Studio process cache.
do
	local primary = DataStoreAdapter.newMemory()
	local synthetic = DataStoreAdapter.newMemory({ budget = math.huge })
	local s = makeStack({ isStudio = true, adapter = primary, studioNegativeAdapter = synthetic })
	local negative = assert(s.pds:loadAsync(-1))
	local negative2 = assert(s.pds:loadAsync(-2))
	assertEq(primary:getCallCounts().update, 0, "negative joins never reach primary adapter")
	assertEq(s.pds:snapshot(negative).notice, PlayerDataService.STUDIO_SAVING_OFF_NOTICE, "negative users see no-saving notice")
	assertEq(s.pds:snapshot(negative2).notice, PlayerDataService.STUDIO_SAVING_OFF_NOTICE, "same notice for other dummy")
	local positive = assert(s.pds:loadAsync(22002))
	assertEq(primary:getCallCounts().update, 1, "positive Studio join uses configured store")
	assertEq(s.pds:snapshot(positive).notice, nil, "no false no-saving notice for positive users")
	assertEq(negative.wallet.balance, 10000, "negative profile starts normally")
	assertEq(positive.wallet.balance, 10000, "positive profile starts normally")
	local first = s.router:handle(-1, "Click", { clientSeq = 1 })
	assertTrue(first.ok, "negative account can earn")
	assertEq(negative2.wallet.balance, 10000, "independent negative account")
	assertTrue(s.router:handle(22002, "Click", { clientSeq = 1 }).ok, "positive account can earn")
	s.advance(120)
	local a = s.pds:autosaveTick()
	assertEq(a.failed, 0, "mixed autosave succeeds through same path")
	assertEq(primary:getCallCounts().budget, 1, "negative autosaves consume no positive-store budget")
	assertEq(primary:getCallCounts().update, 2, "positive autosave uses normal store")
	assertEq(synthetic:rawPeek("u_-1").stats.totalClicks, 1, "autosave stores the authoritative count in memory")
	assertTrue(s.pds:unloadAndSaveAsync(-1), "leave saves and releases in-memory session")
	assertEq(synthetic:rawPeek("u_-1").meta.sessionLock, nil, "leave releases synthetic lock")
	local returned = assert(s.pds:loadAsync(-1))
	assertEq(returned.wallet.balance, first.data.balance, "same negative ID retains wallet in this server")
	assertEq(returned.stats.totalClicks, 1, "same negative ID retains count in this server")
	local flush = s.pds:flushAllAsync()
	assertEq(flush.saved, 3, "shutdown flushes both synthetic users and the positive user")
	assertEq(primary:getCallCounts().update, 3, "only positive user flush reaches primary store")
	assertEq(synthetic:rawPeek("u_-1").meta.sessionLock, nil, "shutdown releases memory lock")
	assertEq(synthetic:rawPeek("u_-2").meta.sessionLock, nil, "shutdown releases second memory lock")
	assertEq(primary:rawPeek("u_22002").meta.sessionLock, nil, "shutdown releases positive lock")
	assertEq(primary:rawPeek("u_-1"), nil, "primary has no first synthetic record")
	assertEq(primary:rawPeek("u_-2"), nil, "primary has no second synthetic record")
	local studioReleases = {}
	local positiveSaves = 0
	for _, log in ipairs(s.logs) do
		if log.event == "save_ok" then
			local fields = log.fields
			if fields.studioTestUser ~= nil then
				assertTrue(fields.studioTestUser == -1 or fields.studioTestUser == -2, "log identifier limited to synthetic IDs")
				assertEq(fields.storage, "memory", "negative save logs report memory")
				if fields.releaseLock then studioReleases[fields.studioTestUser] = true end
			else
				assertEq(fields.storage, nil, "positive save log shape is unchanged")
				assertEq(fields.userId, nil, "positive save log contains no player ID")
				positiveSaves += 1
			end
		end
	end
	assertTrue(studioReleases[-1] and studioReleases[-2], "negative leave/close releases are identifiable")
	assertEq(positiveSaves, 2, "positive autosave and shutdown both logged")
	local restart = makeStack({ isStudio = true, adapter = primary, studioNegativeAdapter = DataStoreAdapter.newMemory() })
	assertEq(assert(restart.pds:loadAsync(-1)).stats.totalClicks, 0, "new Studio server starts clean")
	local hosted = makeStack({ adapter = primary, studioNegativeAdapter = synthetic })
	local p, err = hosted.pds:loadAsync(-9)
	assertEq(p, nil, "negative user fails closed if not in Studio")
	assertEq(err.code, "SERVICE_UNAVAILABLE", "negative hosted identity never routes")
	assertEq(primary:getCallCounts().update, 3, "no negative hosted request hit primary")
end

-- v2.2: internal load recovery must never escape the per-user backend.
do
	local primary = DataStoreAdapter.newMemory()
	local synthetic = DataStoreAdapter.newMemory()
	local s = makeStack({ isStudio = true, adapter = primary, studioNegativeAdapter = synthetic })
	synthetic:rawSeed("u_-3", { v = 0, caseBux = 11223, inventory = {} })
	assertTrue(s.pds:loadAsync(-3) ~= nil, "legacy fixture migrates")
	assertTrue(synthetic:rawPeek("u_-3_bak_v0") ~= nil, "migration backup stays in memory")
	synthetic:rawSeed("u_-4", { v = 1, meta = { schemaVersion = 1 } })
	local corrupt, err = s.pds:loadAsync(-4)
	assertEq(corrupt, nil, "corrupt mock record rejected")
	assertEq(err.code, "CORRUPT_DATA", "corrupt synthetic record status")
	assertTrue(hasLogEvent(s.logs, "load_corrupt_quarantined") ~= nil, "synthetic quarantine written")
	local gen = s.pds:beginJoin(-5)
	synthetic.onAfterUpdate = function(key)
		if key == "u_-5" then
			synthetic.onAfterUpdate = nil
			s.pds:cancelJoin(-5, gen)
		end
	end
	local departed, departureErr = s.pds:loadAsync(-5, { joinGen = gen })
	assertEq(departed, nil, "departed mock player discarded")
	assertEq(departureErr.code, "PLAYER_LEFT", "mock departure status")
	assertEq(synthetic:rawPeek("u_-5").meta.sessionLock, nil, "orphan lock released in memory")
	assertEq(primary:getCallCounts().update, 0, "migration, quarantine and orphan cleanup never contact primary")
end

print("PASS v22_state_tests: committed action counts, safe saturation, Studio-only negative adapter routing, shutdown and recovery")
