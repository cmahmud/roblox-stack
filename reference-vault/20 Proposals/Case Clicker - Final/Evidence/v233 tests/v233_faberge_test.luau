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


local previousSources=require('./v233_baseline_registry')
local oldRegistry=assert(loadstring(previousSources['ServerScriptService/Config/PoolRegistry']))().build(loadMod("ServerScriptService/Config/CaseConfig"),shards)
local approved={[24830979]=true,[24832618]=true,[24832637]=true,[31149244]=true,[31149956]=true,[76692101]=true,[76692318]=true,[76692582]=true,[102614621]=true,[102618069]=true,[110705006]=true,[152980504]=true,[152980562]=true,[152980754]=true,[152980818]=true,[153563851]=true}
local candidate=registry
registry=oldRegistry
local backing={}
local a=makeStack({backing=backing,jobId='old-version'})
local p=assert(a.pds:loadAsync(97001))
local removed={1081240,1532388,5785985,5786026,5786047,22823649,24830979,24832618,24832637,31149244,31149956,65417509,76692101,76692318,76692582,93716784,102614621,102618069,110705006,115363212,151787490,152980504,152980562,152980754,152980818,153563851,154818967,173780221,244097060,928819079,6803404717,6807139994,8763364938,8785277745,8785294898,10159872338,10159911699,10159934779,10159948454,10161485821,10161498326,10161512424,10161528810,10161543780,10161556185,10370321127,10467139030,10467162863,10467173753,10467314620,10467322128,10487204569,10487228860,10714092124,10714116899,10856293131,10857332979,10927612825,11123556756,11235114092,11394133357,11452955059,11453075278,11530449367,11564129929,11631083376,11814935276,11821652461,11821664799,11821667294,11829528061,12279887415,12716490360}
for i,id in removed do
 local e=oldRegistry.byId[id]
 assert(a.inv:grantCopy(p,e,i))
 p.inventory[id].locked=i%2==0
 p.inventory[id].equipped=i==1
end
p.equipped={tostring(removed[1])}
p.stateRev+=1
assert(a.pds:unloadAndSaveAsync(97001))
registry=candidate
local z=makeStack({backing=backing,jobId='new-version'})
local loaded,why=z.pds:loadAsync(97001);if not loaded then print(why);error("reload") end
local changedCount,drawn={},{}
for _,entry in candidate.rows do
 local id=entry.localId;local old=assert(oldRegistry.byId[id])
 assert(old.localId==id and old.assetId==entry.assetId and old.unitValue==entry.unitValue and old.name==entry.name)
 assert(entry[2]==entry.art and entry.rarity==entry.art)
 if approved[id] then assert(entry.rarity==8 and old.rarity<8);changedCount[id]=true
 else assert(entry.rarity==old.rarity) end
end
for id in approved do assert(changedCount[id]) end
for tier=1,7 do
 assert(#candidate.tiers[tier]==#oldRegistry.tiers[tier])
 for n,idx in candidate.tiers[tier] do
  assert(oldRegistry.tiers[tier][n]==idx and not approved[candidate.rows[idx].localId])
 end
end
assert(#candidate.dropRows==#oldRegistry.dropRows)
for n,e in candidate.dropRows do assert(oldRegistry.dropRows[n].localId==e.localId and not approved[e.localId]) end
local function classify(id,value) assert(value==(if approved[id] then 8 else oldRegistry.byId[id].rarity), 'wrong display rarity') end
for i,id in removed do classify(id,loaded.inventory[id].rarity);assert(loaded.inventory[id].art==loaded.inventory[id].rarity) end
local sabotage=next(approved)
assert(not pcall(classify,sabotage,oldRegistry.byId[sabotage].rarity),'mutant should fail when a retired egg retains its former rarity')
local n=0
for _ in loaded.inventory do n+=1 end
assert(n==#removed)
for i,id in removed do
 local e=oldRegistry.byId[id];local v=assert(loaded.inventory[id])
 assert(v.quantity==i and v.assetId==e.assetId and v.name==e.name and v.value==e.unitValue)
 assert(v.locked==(i%2==0) and v.equipped==(i==1))
end
assert(tostring(loaded.equipped[1])==tostring(removed[1]))
assert(next(assert(z.pds:loadAsync(97002)).inventory)==nil)
print('PASS 16 exact classification changes, all identical slot indices and art candidates, unit values/locks/equips restored, mutant rejected; old-to-new saved-profile retired ID/name/value/quantity, lock and equip retention for '..#removed..' levels, no grants to fresh profile; memory only')
