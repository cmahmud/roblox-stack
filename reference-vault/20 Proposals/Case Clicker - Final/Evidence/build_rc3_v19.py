#!/usr/bin/env python3
"""Offline CDATA-only patcher: Case Clicker Final v1.8 -> v1.9 (RC3 persistence).

Changes:
  1. New ModuleScript ServerScriptService/Services/DataStoreAdapter:
     - DataStoreAdapter.newReal(opts): real DataStoreService adapter (UpdateAsync, SetAsync,
       GetAsync, GetRequestBudgetForRequestType).
     - DataStoreAdapter.newMemory(opts): deterministic in-memory fake adapter with deep-copy
       isolation, shared backing store option, fault injection hooks, and budget override.
  2. ReplicatedStorage/Shared/Protocol:
     - Add STACK_LIMIT_EXCEEDED code/message.
     - Add persistence config constants (DATASTORE_NAME, TEST_DATASTORE_NAME, lock lease,
       autosave interval, save size limit, max inventory stacks, USE_DATASTORE_DEFAULT).
  3. ServerScriptService/Services/InventoryService:
     - Enforce distinct inventory stack cap (MAX_INVENTORY_STACKS) on new rows with
       STACK_LIMIT_EXCEEDED error.
  4. ServerScriptService/Services/PlayerDataService:
     - Schema v1 persistence with exact fields (wallet exact fixed-point, rebirth, upgrades,
       permanent Multi-Open, Q3 state, inventory stacks, equipped, settings, bounded
       processedRequestIds window, receiptLedger, stats, meta {schemaVersion, savedAt,
       sessionLock {jobId, placeId, acquiredAt, expiresAt}}).
     - UpdateAsync session locking (300s lease, renewed on autosave), stale/expired lock
       takeover, conflict retry with exponential backoff + jitter, fail-closed kick.
     - Load retries with exponential backoff; NEVER create/reset data on load failure.
     - New player defaults only when key is truly nil (10,000 Case-Bux, 0 Tix, empty inv).
     - Dirty tracking, autosave (~90s staggered), PlayerRemoving flush+release, BindToClose
       parallel flush within budget, GetRequestBudgetForRequestType throttling.
     - Migration framework with backup to "<key>_bak_v<N>" before migrating; reject future
       schema versions (kick, no overwrite).
     - Duplicate protection across save/load (recentById rebuilt from processedRequestIds).
     - Size guard (~3.5 MB) with compaction fallback and refuse-on-overflow.
     - Structured server logs (no PII beyond UserId).
  5. ServerScriptService/Services/Bootstrap:
     - USE_DATASTORE true by default in hosted places; Studio probes DataStore API access
       with pcall and falls back to in-memory + one-time "Saving is off in this test session"
       notice (Studio only, never hosted).
     - Uses loadAsync (kick on fail), unloadAndSaveAsync on PlayerRemoving, staggered autosave
       tick, and BindToClose parallel flush.
  6. StarterPlayer/StarterPlayerScripts/TicketDeckV4:
     - Show one-time msg.notice via existing ReconnectToast banner (no Retry button) when
       supplied by server (Studio saving-off notice only).
"""
import argparse
import hashlib
import os
import xml.etree.ElementTree as ET

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v1.8 - verified before RC3.rbxlx")
EXPECTED_BACKUP_SHA = "02e916e890d0e9c368d2d93da70b22f3063a48dc37c37cfec949a732896c3dfd"
CANONICAL_PATH = os.path.join(ROOT, "Studio Test Build", "Case Clicker - Final.rbxlx")
PLACE_SOURCES_PATH = os.path.join(ROOT, "Evidence", "place_sources.luau")


DATASTORE_ADAPTER_SRC = r"""-- ServerScriptService/Services/DataStoreAdapter.luau
-- Abstraction over Roblox DataStoreService so PlayerDataService can run identically
-- against real DataStoreService in hosted/Studio-API places and against an in-memory
-- fake store in headless tests or Studio without API access.
local DataStoreAdapter = {}

local function deepCopy(val, seen)
	if type(val) ~= "table" then
		return val
	end
	if seen and seen[val] then
		return seen[val]
	end
	local copy = {}
	local map = seen or {}
	map[val] = copy
	for k, v in next, val do
		copy[deepCopy(k, map)] = deepCopy(v, map)
	end
	return copy
end

function DataStoreAdapter.newReal(opts)
	local o = opts or {}
	local dss = assert(o.dataStoreService, "DataStoreAdapter.newReal requires dataStoreService")
	local storeName = assert(o.storeName, "DataStoreAdapter.newReal requires storeName")
	local store = o.store or dss:GetDataStore(storeName)
	local updateEnum = o.updateRequestType
	if not updateEnum then
		local okE, e = pcall(function()
			return Enum.DataStoreRequestType.UpdateAsync
		end)
		if okE then
			updateEnum = e
		end
	end

	local adapter = {
		isMemory = false,
		storeName = storeName,
		_store = store,
		_dss = dss,
		_updateEnum = updateEnum,
	}

	function adapter:getAsync(key)
		return self._store:GetAsync(key)
	end

	function adapter:setAsync(key, value)
		return self._store:SetAsync(key, value)
	end

	function adapter:updateAsync(key, transformFn)
		return self._store:UpdateAsync(key, transformFn)
	end

	function adapter:getUpdateBudget()
		if not self._updateEnum or type(self._dss.GetRequestBudgetForRequestType) ~= "function" then
			return math.huge
		end
		local ok, budget = pcall(function()
			return self._dss:GetRequestBudgetForRequestType(self._updateEnum)
		end)
		if ok and type(budget) == "number" then
			return budget
		end
		return math.huge
	end

	return adapter
end

function DataStoreAdapter.newMemory(opts)
	local o = opts or {}
	local backing = o.backing or {}
	local calls = {
		get = 0,
		set = 0,
		update = 0,
		budget = 0,
	}
	local adapter = {
		isMemory = true,
		storeName = o.storeName or "CC_Memory_v1",
		_data = backing,
		_calls = calls,
		_budget = (o.budget ~= nil) and o.budget or 100,
		failGetCount = o.failGetCount or 0,
		failSetCount = o.failSetCount or 0,
		failUpdateCount = o.failUpdateCount or 0,
		alwaysFailGet = o.alwaysFailGet == true,
		alwaysFailSet = o.alwaysFailSet == true,
		alwaysFailUpdate = o.alwaysFailUpdate == true,
		failBackupWrite = o.failBackupWrite == true,
		onBeforeUpdate = o.onBeforeUpdate,
		onAfterUpdate = o.onAfterUpdate,
		failErrorMessage = o.failErrorMessage or "Simulated DataStore failure",
	}

	function adapter:getAsync(key)
		calls.get += 1
		if self.alwaysFailGet then
			error(self.failErrorMessage)
		end
		if self.failGetCount > 0 then
			self.failGetCount -= 1
			error(self.failErrorMessage)
		end
		return deepCopy(self._data[key])
	end

	function adapter:setAsync(key, value)
		calls.set += 1
		if self.failBackupWrite and type(key) == "string" and key:find("_bak_v", 1, true) then
			error("Simulated backup write failure")
		end
		if self.alwaysFailSet then
			error(self.failErrorMessage)
		end
		if self.failSetCount > 0 then
			self.failSetCount -= 1
			error(self.failErrorMessage)
		end
		self._data[key] = deepCopy(value)
		return true
	end

	function adapter:updateAsync(key, transformFn)
		calls.update += 1
		if self.alwaysFailUpdate then
			error(self.failErrorMessage)
		end
		if self.failUpdateCount > 0 then
			self.failUpdateCount -= 1
			error(self.failErrorMessage)
		end
		if self.onBeforeUpdate then
			self.onBeforeUpdate(key, deepCopy(self._data[key]), self)
		end
		local current = deepCopy(self._data[key])
		local newVal = transformFn(current)
		if newVal == nil then
			return nil
		end
		if self._budget > 0 and self._budget < math.huge then
			self._budget -= 1
		end
		self._data[key] = deepCopy(newVal)
		if self.onAfterUpdate then
			self.onAfterUpdate(key, deepCopy(newVal), self)
		end
		return deepCopy(newVal)
	end

	function adapter:getUpdateBudget()
		calls.budget += 1
		return self._budget
	end

	function adapter:setBudget(n)
		self._budget = n
	end

	function adapter:rawPeek(key)
		return deepCopy(self._data[key])
	end

	function adapter:rawSeed(key, value)
		self._data[key] = deepCopy(value)
	end

	function adapter:rawDump()
		return deepCopy(self._data)
	end

	function adapter:getCallCounts()
		return {
			get = calls.get,
			set = calls.set,
			update = calls.update,
			budget = calls.budget,
		}
	end

	return adapter
end

return table.freeze(DataStoreAdapter)
"""


PLAYER_DATA_SERVICE_SRC = r"""-- ServerScriptService/Services/PlayerDataService.luau
-- RC3 Schema v1 profile store with pluggable DataStoreAdapter (real DataStoreService
-- or in-memory fake for headless tests / Studio without API access).
local PlayerDataService = {}
PlayerDataService.__index = PlayerDataService

PlayerDataService.USE_DATASTORE = true
PlayerDataService.SCHEMA_VERSION = 1
PlayerDataService.DATASTORE_NAME = "CC_Player_v1"
PlayerDataService.TEST_DATASTORE_NAME = "CC_Player_Test_v1"
PlayerDataService.KEY_PREFIX = "u_"
PlayerDataService.LOCK_LEASE_SECONDS = 300
PlayerDataService.AUTOSAVE_INTERVAL_SECONDS = 90
PlayerDataService.AUTOSAVE_JITTER_SECONDS = 30
PlayerDataService.LOCK_RENEW_WINDOW_SECONDS = 120
PlayerDataService.SAVE_MAX_BYTES = 3500000
PlayerDataService.COMPACT_REQUEST_LIMIT = 20
PlayerDataService.COMPACT_RECEIPT_LIMIT = 20
PlayerDataService.MAX_INVENTORY_STACKS = 1949
PlayerDataService.LOAD_MAX_ATTEMPTS = 5
PlayerDataService.SAVE_MAX_ATTEMPTS = 3
PlayerDataService.LOCK_RETRY_BACKOFF_BASE = 1.0
PlayerDataService.SAVE_RETRY_BACKOFF_BASE = 0.5
PlayerDataService.BIND_TO_CLOSE_TIMEOUT = 27
PlayerDataService.STUDIO_BIND_TO_CLOSE_TIMEOUT = 5
PlayerDataService.IN_FLIGHT_WAIT_SECONDS = 5
PlayerDataService.MIN_AUTOSAVE_BUDGET = 2
PlayerDataService.FRACTION_SCALE = 1000000000

PlayerDataService.KICK_LOAD_FAILED = "Couldn't load your data, please rejoin."
PlayerDataService.KICK_LOCK_CONFLICT = "Your data is currently open in another server. Please rejoin shortly."
PlayerDataService.KICK_FUTURE_VERSION = "Your save data is from a newer version of the game. Please rejoin later."
PlayerDataService.STUDIO_SAVING_OFF_NOTICE = "Saving is off in this test session"

local function shallowCopy(t)
	local out = {}
	if type(t) == "table" then
		for k, v in next, t do
			out[k] = v
		end
	end
	return out
end

local function isArray(t)
	if type(t) ~= "table" then return false end
	local count = 0
	for k in next, t do
		if type(k) ~= "number" or k < 1 or k % 1 ~= 0 then
			return false
		end
		count += 1
	end
	return count == #t
end

local function jsonEscapeString(s)
	local out = s:gsub('[\\"\0-\31]', function(c)
		if c == "\\" then return "\\\\" end
		if c == '"' then return '\\"' end
		if c == "\b" then return "\\b" end
		if c == "\f" then return "\\f" end
		if c == "\n" then return "\\n" end
		if c == "\r" then return "\\r" end
		if c == "\t" then return "\\t" end
		return string.format("\\u%04x", string.byte(c))
	end)
	return '"' .. out .. '"'
end

local function fallbackJsonEncode(val)
	local tv = type(val)
	if tv == "nil" then
		return "null"
	elseif tv == "boolean" then
		return val and "true" or "false"
	elseif tv == "number" then
		if val ~= val or val == math.huge or val == -math.huge then
			return "null"
		end
		return tostring(val)
	elseif tv == "string" then
		return jsonEscapeString(val)
	elseif tv == "table" then
		if isArray(val) then
			local parts = {}
			for i = 1, #val do
				parts[i] = fallbackJsonEncode(val[i])
			end
			return "[" .. table.concat(parts, ",") .. "]"
		else
			local parts = {}
			for k, v in next, val do
				local ks = tostring(k)
				parts[#parts + 1] = jsonEscapeString(ks) .. ":" .. fallbackJsonEncode(v)
			end
			return "{" .. table.concat(parts, ",") .. "}"
		end
	end
	return "null"
end

local function parseWholeDecimal(raw, defaultVal)
	if type(raw) == "number" then
		if raw == raw and math.abs(raw) ~= math.huge then
			return math.max(0, math.floor(raw))
		end
		return defaultVal
	elseif type(raw) == "string" then
		local clean = raw:match("^%s*(%d+)%s*$")
		if clean then
			local n = tonumber(clean)
			if n and n == n and math.abs(n) ~= math.huge then
				return math.floor(n)
			end
		end
	end
	return defaultVal
end

local function formatLogFields(event, fields)
	local parts = { "event=" .. tostring(event) }
	if type(fields) == "table" then
		local keys = {}
		for k in next, fields do
			keys[#keys + 1] = tostring(k)
		end
		table.sort(keys)
		for _, k in ipairs(keys) do
			local v = fields[k]
			if v ~= nil then
				parts[#parts + 1] = k .. "=" .. tostring(v)
			end
		end
	end
	return "[PlayerData] " .. table.concat(parts, " ")
end

local function defaultLogger(level, event, fields)
	local line = formatLogFields(event, fields)
	if level == "error" or level == "warn" then
		warn(line)
	else
		print(line)
	end
end

local function extractSchemaVersion(record)
	if type(record) ~= "table" then
		return 0
	end
	if type(record.meta) == "table" and type(record.meta.schemaVersion) == "number" then
		return record.meta.schemaVersion
	end
	if type(record.v) == "number" then
		return record.v
	end
	return 0
end

local function extractSessionLock(record)
	if type(record) ~= "table" then
		return nil
	end
	if type(record.meta) == "table" and type(record.meta.sessionLock) == "table" then
		return record.meta.sessionLock
	end
	if type(record.lock) == "table" then
		return record.lock
	end
	return nil
end

local function builtInMigration0To1(data)
	local out = shallowCopy(data)
	local w = type(data.wallet) == "table" and data.wallet or {}
	local balance = w.balance
	if balance == nil then balance = data.balance or 10000 end
	local tickets = w.tickets
	if tickets == nil then tickets = data.tickets or 0 end
	local fraction = w.fraction
	if fraction == nil then fraction = data.fraction or 0 end

	local r = type(data.rebirth) == "table" and data.rebirth or {}
	local rebirthCount = r.count
	if rebirthCount == nil then rebirthCount = data.rebirthCount or 0 end

	local up = type(data.upgrades) == "table" and shallowCopy(data.upgrades) or {}
	if up.click == nil then up.click = 0 end
	if up.luck == nil then up.luck = 0 end
	if up.speed == nil then up.speed = 0 end
	if up.slots == nil then up.slots = 0 end
	if up.multi == nil then up.multi = 1 end

	local q3 = type(data.q3) == "table" and shallowCopy(data.q3) or {}
	if q3.qualified == nil then q3.qualified = false end
	if type(q3.discoveries) ~= "table" then q3.discoveries = {} end
	if type(q3.rarities) ~= "table" then q3.rarities = {} end
	if type(q3.charges) ~= "number" then q3.charges = 0 end

	local inv = type(data.inventory) == "table" and shallowCopy(data.inventory) or {}
	local equipped = type(data.equipped) == "table" and shallowCopy(data.equipped) or {}
	local settings = type(data.settings) == "table" and shallowCopy(data.settings) or {}

	local reqs = type(data.processedRequestIds) == "table" and shallowCopy(data.processedRequestIds)
		or (type(data.recentRequests) == "table" and shallowCopy(data.recentRequests) or {})
	local receipts = type(data.receiptLedger) == "table" and shallowCopy(data.receiptLedger) or {}
	local stats = type(data.stats) == "table" and shallowCopy(data.stats) or {
		totalClicks = 0,
		totalOpens = 0,
		totalSales = 0,
		receiptCounter = tonumber(data.receiptCounter) or 0,
		lastReceipt = data.lastReceipt,
	}

	out.v = 1
	out.meta = {
		schemaVersion = 1,
		savedAt = tonumber(data.updatedAt) or 0,
		sessionLock = extractSessionLock(data),
	}
	out.wallet = {
		balance = tostring(parseWholeDecimal(balance, 10000)),
		tickets = tostring(parseWholeDecimal(tickets, 0)),
		fraction = math.clamp(parseWholeDecimal(fraction, 0), 0, PlayerDataService.FRACTION_SCALE - 1),
	}
	out.rebirth = { count = parseWholeDecimal(rebirthCount, 0) }
	out.upgrades = up
	out.q3 = q3
	out.inventory = inv
	out.equipped = equipped
	out.settings = settings
	out.processedRequestIds = reqs
	out.receiptLedger = receipts
	out.stats = stats
	return out
end

function PlayerDataService.new(deps)
	local d = deps or {}
	local migrations = {
		[0] = builtInMigration0To1,
	}
	if type(d.migrations) == "table" then
		for ver, fn in next, d.migrations do
			migrations[ver] = fn
		end
	end
	local useDS = (d.useDataStore ~= nil) and (d.useDataStore == true) or PlayerDataService.USE_DATASTORE
	local dsName = d.dataStoreName
	if not dsName then
		if d.useTestDataStore then
			dsName = (d.Protocol and d.Protocol.TEST_DATASTORE_NAME) or PlayerDataService.TEST_DATASTORE_NAME
		else
			dsName = (d.Protocol and d.Protocol.DATASTORE_NAME) or PlayerDataService.DATASTORE_NAME
		end
	end

	return setmetatable({
		_profiles = {},
		_loadErrors = {},
		_Protocol = d.Protocol,
		_Q3Credits = d.Q3Credits,
		_SettingsSchema = d.SettingsSchema,
		_UpgradeCatalog = d.UpgradeCatalog,
		_registry = d.registry,
		_clock = d.clock or os.time,
		_sleep = d.sleep,
		_spawn = d.spawn,
		_random = d.random or math.random,
		_jsonEncode = d.jsonEncode or fallbackJsonEncode,
		_logger = d.logger or defaultLogger,
		_logs = d.logs,
		_adapter = d.adapter,
		_useDataStore = useDS,
		_dataStoreName = dsName,
		_jobId = (d.jobId ~= nil) and tostring(d.jobId) or "",
		_placeId = (d.placeId ~= nil) and tonumber(d.placeId) or 0,
		_isStudio = d.isStudio == true,
		_highestUnit = d.highestUnit or 0,
		_lockLeaseSeconds = d.lockLeaseSeconds or (d.Protocol and d.Protocol.LOCK_LEASE_SECONDS) or PlayerDataService.LOCK_LEASE_SECONDS,
		_autosaveInterval = d.autosaveInterval or (d.Protocol and d.Protocol.AUTOSAVE_INTERVAL_SECONDS) or PlayerDataService.AUTOSAVE_INTERVAL_SECONDS,
		_autosaveJitter = (d.autosaveJitter ~= nil) and d.autosaveJitter or PlayerDataService.AUTOSAVE_JITTER_SECONDS,
		_lockRenewWindow = d.lockRenewWindow or PlayerDataService.LOCK_RENEW_WINDOW_SECONDS,
		_saveMaxBytes = d.saveMaxBytes or (d.Protocol and d.Protocol.SAVE_MAX_BYTES) or PlayerDataService.SAVE_MAX_BYTES,
		_loadMaxAttempts = d.loadMaxAttempts or PlayerDataService.LOAD_MAX_ATTEMPTS,
		_saveMaxAttempts = d.saveMaxAttempts or PlayerDataService.SAVE_MAX_ATTEMPTS,
		_loadBackoffBase = d.loadBackoffBase or PlayerDataService.LOCK_RETRY_BACKOFF_BASE,
		_saveBackoffBase = d.saveBackoffBase or PlayerDataService.SAVE_RETRY_BACKOFF_BASE,
		_minAutosaveBudget = d.minAutosaveBudget or PlayerDataService.MIN_AUTOSAVE_BUDGET,
		_schemaVersion = d.schemaVersion or PlayerDataService.SCHEMA_VERSION,
		_migrations = migrations,
		_savingOffNotice = d.savingOffNotice,
	}, PlayerDataService)
end

function PlayerDataService:keyForUser(userId)
	return PlayerDataService.KEY_PREFIX .. tostring(userId)
end

function PlayerDataService:backupKeyForUser(userId, version)
	return self:keyForUser(userId) .. "_bak_v" .. tostring(version)
end

function PlayerDataService:registerMigration(fromVersion, fn)
	assert(type(fromVersion) == "number", "fromVersion must be a number")
	assert(type(fn) == "function", "migration fn must be a function")
	self._migrations[fromVersion] = fn
end

function PlayerDataService:log(level, event, fields)
	if self._logs then
		self._logs[#self._logs + 1] = {
			level = level,
			event = event,
			fields = shallowCopy(fields),
			ts = self._clock(),
		}
	end
	if self._logger then
		self._logger(level, event, fields)
	end
end

function PlayerDataService:_backoffDelay(base, attempt)
	local raw = base * (2 ^ math.max(0, attempt - 1))
	local jitter = 0.75 + (self._random() * 0.5)
	return raw * jitter
end

function PlayerDataService:_wait(seconds)
	if seconds <= 0 then return end
	if self._sleep then
		self._sleep(seconds)
	end
end

function PlayerDataService:createProfile(userId, opts)
	local o = opts or {}
	local now = self._clock()
	local startingBux = (self._Protocol and self._Protocol.STARTING_CASE_BUX) or 10000
	local startingTix = (self._Protocol and self._Protocol.STARTING_TIX) or 0
	local defaultLevels = self._UpgradeCatalog and self._UpgradeCatalog.defaultLevels()
		or { click = 0, luck = 0, speed = 0, slots = 0, multi = 1 }
	local q3 = self._Q3Credits and self._Q3Credits.newState()
		or { mode = "q3", qualified = false, discoveries = {}, discoveryCount = 0, rarities = {}, rarityCount = 0, charges = 0 }
	local settingsObj = self._SettingsSchema and self._SettingsSchema.new({ skipOwned = o.skipOwned == true }) or nil

	return {
		v = self._schemaVersion,
		userId = userId,
		loaded = true,
		loadFailed = false,
		readOnly = false,
		dirty = false,
		updatedAt = now,
		lastSavedAt = now,
		lastSavedStateRev = 0,
		saveSeq = 0,
		lockAcquiredAt = now,
		lockExpiresAt = now + self._lockLeaseSeconds,
		nextAutosaveAt = now + self._autosaveInterval + (self._random() * self._autosaveJitter),
		wallet = {
			balance = startingBux,
			tickets = startingTix,
			fraction = 0,
		},
		rebirth = {
			count = 0,
		},
		upgrades = defaultLevels,
		q3 = q3,
		inventory = {},
		invRecent = 0,
		invVersion = 0,
		quoteVersion = 1,
		stateRev = 0,
		equipped = {},
		settingsObj = settingsObj,
		skipOwned = o.skipOwned == true,
		lastReceipt = nil,
		receiptCounter = 0,
		stats = {
			totalClicks = 0,
			totalOpens = 0,
			totalSales = 0,
		},
		receiptLedger = {},
		recentRequests = {}, -- ring buffer of { id, code, response, ts }
		recentById = {},     -- fast lookup map id -> entry
		inFlight = false,
		rateBuckets = {},
		lastOpenAt = -1e9,
	}
end

function PlayerDataService:isDirty(profile)
	if not profile then return false end
	if profile.dirty == true then return true end
	return (profile.stateRev or 0) ~= (profile.lastSavedStateRev or 0)
end

function PlayerDataService:markDirty(profile)
	if profile then
		profile.dirty = true
	end
end

function PlayerDataService:load(userId, opts)
	local existing = self._profiles[userId]
	if existing then return existing end
	local profile = self:createProfile(userId, opts)
	self._profiles[userId] = profile
	return profile
end

function PlayerDataService:_buildSessionLock(now)
	return {
		jobId = self._jobId,
		placeId = self._placeId,
		acquiredAt = now,
		expiresAt = now + self._lockLeaseSeconds,
	}
end

function PlayerDataService:_isLockedByOther(lock, now)
	if type(lock) ~= "table" then
		return false
	end
	local expiresAt = tonumber(lock.expiresAt) or 0
	if now >= expiresAt then
		return false
	end
	local otherJob = tostring(lock.jobId or "")
	return otherJob ~= self._jobId
end

function PlayerDataService:_backupAndMigrate(userId, key, rawRecord)
	local ver = extractSchemaVersion(rawRecord)
	if ver > self._schemaVersion then
		self:log("error", "load_future_version", {
			userId = userId,
			key = key,
			schemaVersion = ver,
			expectedVersion = self._schemaVersion,
		})
		return nil, "FUTURE_VERSION"
	end
	if ver == self._schemaVersion then
		return rawRecord, nil
	end
	-- Always back up raw record BEFORE mutating/migrating.
	local backupKey = self:backupKeyForUser(userId, ver)
	local okBak, errBak = pcall(function()
		return self._adapter:setAsync(backupKey, rawRecord)
	end)
	if not okBak then
		self:log("error", "load_migration_backup_fail", {
			userId = userId,
			key = key,
			backupKey = backupKey,
			schemaVersion = ver,
			reason = tostring(errBak),
		})
		return nil, "MIGRATION_BACKUP_FAILED"
	end
	self:log("info", "load_migration_backup", {
		userId = userId,
		key = key,
		backupKey = backupKey,
		schemaVersion = ver,
	})
	local current = rawRecord
	while ver < self._schemaVersion do
		local upgrader = self._migrations[ver]
		if type(upgrader) ~= "function" then
			self:log("error", "load_migration_missing", {
				userId = userId,
				key = key,
				schemaVersion = ver,
			})
			return nil, "MIGRATION_MISSING"
		end
		local okUp, migrated = pcall(upgrader, current)
		if not okUp or type(migrated) ~= "table" then
			self:log("error", "load_migration_fail", {
				userId = userId,
				key = key,
				schemaVersion = ver,
				reason = tostring(migrated),
			})
			return nil, "MIGRATION_FAILED"
		end
		current = migrated
		ver = extractSchemaVersion(current)
	end
	self:log("info", "load_migrated", {
		userId = userId,
		key = key,
		schemaVersion = ver,
	})
	return current, nil
end

function PlayerDataService:deserializeProfile(userId, record, opts)
	local o = opts or {}
	local now = self._clock()
	local profile = self:createProfile(userId, o)
	if type(record) ~= "table" then
		return profile
	end

	profile.v = extractSchemaVersion(record)
	profile.updatedAt = tonumber(record.updatedAt) or now
	profile.lastSavedAt = (type(record.meta) == "table" and tonumber(record.meta.savedAt)) or profile.updatedAt
	profile.saveSeq = parseWholeDecimal(record.saveSeq, 0)

	local lock = extractSessionLock(record)
	if type(lock) == "table" then
		profile.lockAcquiredAt = tonumber(lock.acquiredAt) or now
		profile.lockExpiresAt = tonumber(lock.expiresAt) or (now + self._lockLeaseSeconds)
	end

	local w = type(record.wallet) == "table" and record.wallet or {}
	profile.wallet.balance = parseWholeDecimal(w.balance, profile.wallet.balance)
	profile.wallet.tickets = parseWholeDecimal(w.tickets, profile.wallet.tickets)
	profile.wallet.fraction = math.clamp(parseWholeDecimal(w.fraction, 0), 0, PlayerDataService.FRACTION_SCALE - 1)

	local r = type(record.rebirth) == "table" and record.rebirth or {}
	profile.rebirth.count = parseWholeDecimal(r.count, 0)

	if type(record.upgrades) == "table" then
		for k, v in next, record.upgrades do
			if type(k) == "string" and type(v) == "number" then
				profile.upgrades[k] = math.floor(v)
			end
		end
	end

	if type(record.q3) == "table" then
		local q3 = profile.q3
		q3.qualified = record.q3.qualified == true
		q3.discoveries = {}
		q3.discoveryCount = 0
		if type(record.q3.discoveries) == "table" then
			for _, id in ipairs(record.q3.discoveries) do
				if id ~= nil and not q3.discoveries[id] then
					q3.discoveries[id] = true
					q3.discoveryCount += 1
				end
			end
		end
		q3.rarities = {}
		q3.rarityCount = 0
		if type(record.q3.rarities) == "table" then
			for _, rar in ipairs(record.q3.rarities) do
				if rar ~= nil and not q3.rarities[rar] then
					q3.rarities[rar] = true
					q3.rarityCount += 1
				end
			end
		end
		q3.charges = parseWholeDecimal(record.q3.charges, 0)
	end

	profile.inventory = {}
	local maxRecent = 0
	if type(record.inventory) == "table" then
		for keyStr, row in next, record.inventory do
			local localId = tonumber(keyStr) or keyStr
			if type(row) == "table" then
				local qty = parseWholeDecimal(row.q ~= nil and row.q or row.quantity, 0)
				if qty > 0 then
					local regEntry = self._registry and self._registry.byId and self._registry.byId[localId] or nil
					local rec = parseWholeDecimal(row.r ~= nil and row.r or row.recent, 0)
					if rec > maxRecent then maxRecent = rec end
					profile.inventory[localId] = {
						id = localId,
						catalogueId = (regEntry and regEntry.id) or row.cid or tostring(localId),
						assetId = (regEntry and regEntry.assetId) or row.aid,
						name = (regEntry and regEntry.name) or row.n or tostring(localId),
						art = (regEntry and regEntry.art) or row.art,
						rarity = (regEntry and regEntry.rarity) or row.rar or 1,
						value = (regEntry and (regEntry.unitValue or regEntry[3])) or parseWholeDecimal(row.v, 0),
						quantity = qty,
						locked = (row.l == true) or (row.locked == true),
						equipped = (row.e == true) or (row.equipped == true),
						recent = rec,
					}
				end
			end
		end
	end
	profile.invRecent = maxRecent

	profile.equipped = {}
	if type(record.equipped) == "table" then
		for i, assetId in ipairs(record.equipped) do
			if type(assetId) == "string" then
				profile.equipped[i] = assetId
			end
		end
	end

	if profile.settingsObj and type(record.settings) == "table" then
		for k, v in next, record.settings do
			-- Auto-Sell intentionally never persists armed across rejoins.
			if k ~= "autoSell" then
				pcall(function()
					profile.settingsObj:set(k, v)
				end)
			end
		end
		-- Ensure autoSell stays disarmed on rejoin.
		pcall(function()
			profile.settingsObj:set("autoSell", false)
		end)
	end

	local stats = type(record.stats) == "table" and record.stats or {}
	profile.stats = {
		totalClicks = parseWholeDecimal(stats.totalClicks, 0),
		totalOpens = parseWholeDecimal(stats.totalOpens, 0),
		totalSales = parseWholeDecimal(stats.totalSales, 0),
	}
	profile.receiptCounter = parseWholeDecimal(stats.receiptCounter or record.receiptCounter, 0)
	if type(stats.lastReceipt) == "table" then
		profile.lastReceipt = shallowCopy(stats.lastReceipt)
	elseif type(record.lastReceipt) == "table" then
		profile.lastReceipt = shallowCopy(record.lastReceipt)
	end

	local receiptLimit = (self._Protocol and self._Protocol.RECEIPT_LEDGER_LIMIT) or 100
	profile.receiptLedger = {}
	if type(record.receiptLedger) == "table" then
		for i = 1, math.min(#record.receiptLedger, receiptLimit) do
			profile.receiptLedger[i] = record.receiptLedger[i]
		end
	end

	-- Restore bounded processedRequestIds window so replays after rejoin are ignored.
	local reqLimit = (self._Protocol and self._Protocol.RECENT_REQUEST_LIMIT) or 50
	profile.recentRequests = {}
	profile.recentById = {}
	local rawReqs = type(record.processedRequestIds) == "table" and record.processedRequestIds
		or (type(record.recentRequests) == "table" and record.recentRequests or {})
	local startIdx = math.max(1, #rawReqs - reqLimit + 1)
	for i = startIdx, #rawReqs do
		local entry = rawReqs[i]
		if type(entry) == "string" and entry ~= "" then
			if not profile.recentById[entry] then
				local norm = { id = entry, code = "OK", ts = profile.updatedAt }
				profile.recentRequests[#profile.recentRequests + 1] = norm
				profile.recentById[entry] = norm
			end
		elseif type(entry) == "table" and type(entry.id) == "string" and entry.id ~= "" then
			if not profile.recentById[entry.id] then
				local norm = {
					id = entry.id,
					code = entry.code or "OK",
					response = { ok = true, code = entry.code or "OK" },
					ts = tonumber(entry.ts) or profile.updatedAt,
				}
				profile.recentRequests[#profile.recentRequests + 1] = norm
				profile.recentById[entry.id] = norm
			end
		end
	end

	profile.dirty = false
	profile.lastSavedStateRev = profile.stateRev or 0
	profile.nextAutosaveAt = now + self._autosaveInterval + (self._random() * self._autosaveJitter)
	return profile
end

function PlayerDataService:loadAsync(userId, opts)
	local existing = self._profiles[userId]
	if existing and existing.loaded then
		return existing, nil
	end
	if not self._adapter then
		return self:load(userId, opts), nil
	end

	local key = self:keyForUser(userId)
	self:log("info", "load_start", { userId = userId, key = key, jobId = self._jobId })

	local lastReason = "LOAD_FAILED"
	local lastMessage = PlayerDataService.KICK_LOAD_FAILED
	local loadedRecord = nil
	local isNewPlayer = false

	for attempt = 1, self._loadMaxAttempts do
		local now = self._clock()
		local abortReason = nil
		local tookOverExpired = false
		local sawNew = false
		local rawForMigration = nil
		local sawLockConflict = false
		local conflictJob = nil

		local ok, result = pcall(function()
			return self._adapter:updateAsync(key, function(old)
				if old == nil then
					sawNew = true
					local fresh = self:serializeForSave(self:createProfile(userId, opts), {
						now = now,
						saveSeq = 1,
						sessionLock = self:_buildSessionLock(now),
					})
					return fresh
				end
				if type(old) ~= "table" then
					abortReason = "CORRUPT_DATA"
					return nil
				end
				local oldV = extractSchemaVersion(old)
				if oldV > self._schemaVersion then
					abortReason = "FUTURE_VERSION"
					return nil
				end
				local existingLock = extractSessionLock(old)
				if self:_isLockedByOther(existingLock, now) then
					sawLockConflict = true
					conflictJob = existingLock and existingLock.jobId or "?"
					abortReason = "LOCK_CONFLICT"
					return nil
				end
				if type(existingLock) == "table" and tostring(existingLock.jobId or "") ~= self._jobId and now >= (tonumber(existingLock.expiresAt) or 0) then
					tookOverExpired = true
				end
				if oldV < self._schemaVersion then
					rawForMigration = old
					abortReason = "NEEDS_MIGRATION"
					return nil
				end
				local updated = shallowCopy(old)
				updated.v = self._schemaVersion
				updated.meta = shallowCopy(type(old.meta) == "table" and old.meta or {})
				updated.meta.schemaVersion = self._schemaVersion
				updated.meta.savedAt = now
				updated.meta.sessionLock = self:_buildSessionLock(now)
				return updated
			end)
		end)

		if ok and abortReason == "NEEDS_MIGRATION" and rawForMigration ~= nil then
			local migrated, migErr = self:_backupAndMigrate(userId, key, rawForMigration)
			if not migrated then
				lastReason = migErr or "MIGRATION_FAILED"
				lastMessage = PlayerDataService.KICK_LOAD_FAILED
				break
			end
			-- Commit migrated record while claiming the session lock (never overwrite if another live session took it).
			local migAbort = nil
			local okCommit, committed = pcall(function()
				return self._adapter:updateAsync(key, function(old)
					local curLock = extractSessionLock(old)
					if self:_isLockedByOther(curLock, now) then
						migAbort = "LOCK_CONFLICT"
						return nil
					end
					migrated.v = self._schemaVersion
					migrated.meta = shallowCopy(type(migrated.meta) == "table" and migrated.meta or {})
					migrated.meta.schemaVersion = self._schemaVersion
					migrated.meta.savedAt = now
					migrated.meta.sessionLock = self:_buildSessionLock(now)
					return migrated
				end)
			end)
			if okCommit and committed ~= nil and migAbort == nil then
				loadedRecord = committed
				break
			end
			lastReason = migAbort or "MIGRATION_COMMIT_FAILED"
			lastMessage = (migAbort == "LOCK_CONFLICT") and PlayerDataService.KICK_LOCK_CONFLICT or PlayerDataService.KICK_LOAD_FAILED
			if attempt < self._loadMaxAttempts then
				self:_wait(self:_backoffDelay(self._loadBackoffBase, attempt))
			end
		elseif ok and result ~= nil and abortReason == nil then
			loadedRecord = result
			isNewPlayer = sawNew
			if tookOverExpired then
				self:log("warn", "load_lock_takeover", { userId = userId, key = key, attempt = attempt })
			end
			break
		elseif ok and abortReason == "FUTURE_VERSION" then
			lastReason = "FUTURE_VERSION"
			lastMessage = PlayerDataService.KICK_FUTURE_VERSION
			self:log("error", "load_future_version", { userId = userId, key = key, attempt = attempt })
			break
		elseif ok and abortReason == "CORRUPT_DATA" then
			lastReason = "CORRUPT_DATA"
			lastMessage = PlayerDataService.KICK_LOAD_FAILED
			self:log("error", "load_fail", { userId = userId, key = key, reason = "CORRUPT_DATA", attempt = attempt })
			break
		elseif ok and abortReason == "LOCK_CONFLICT" then
			lastReason = "LOCK_CONFLICT"
			lastMessage = PlayerDataService.KICK_LOCK_CONFLICT
			self:log("warn", "load_lock_conflict", {
				userId = userId,
				key = key,
				attempt = attempt,
				holderJobId = conflictJob,
			})
			if attempt < self._loadMaxAttempts then
				self:_wait(self:_backoffDelay(self._loadBackoffBase, attempt))
			end
		else
			lastReason = "DATASTORE_ERROR"
			lastMessage = PlayerDataService.KICK_LOAD_FAILED
			self:log("warn", "load_retry", {
				userId = userId,
				key = key,
				attempt = attempt,
				reason = tostring(result),
			})
			if attempt < self._loadMaxAttempts then
				self:_wait(self:_backoffDelay(self._loadBackoffBase, attempt))
			end
		end
	end

	if not loadedRecord then
		-- Fail closed: NEVER create or reset player data on load failure.
		self._loadErrors[userId] = {
			code = lastReason,
			message = lastMessage,
			at = self._clock(),
		}
		self:log("error", "load_fail", { userId = userId, key = key, reason = lastReason })
		return nil, { code = lastReason, message = lastMessage }
	end

	self._loadErrors[userId] = nil
	local profile = self:deserializeProfile(userId, loadedRecord, opts)
	self._profiles[userId] = profile
	self:log("info", isNewPlayer and "load_new" or "load_ok", {
		userId = userId,
		key = key,
		schemaVersion = profile.v,
		saveSeq = profile.saveSeq,
	})
	return profile, nil
end

function PlayerDataService:get(userId)
	return self._profiles[userId]
end

function PlayerDataService:getLoadError(userId)
	return self._loadErrors[userId]
end

function PlayerDataService:unload(userId)
	local profile = self._profiles[userId]
	self._profiles[userId] = nil
	return profile
end

function PlayerDataService:_encodeAndCheckSize(profile, opts)
	local payload = self:serializeForSave(profile, opts)
	local encoded = self._jsonEncode(payload)
	local byteLen = #encoded
	if byteLen <= self._saveMaxBytes then
		return payload, byteLen, false, nil
	end
	-- Attempt compaction before refusing.
	local compactPayload = self:serializeForSave(profile, {
		now = opts.now,
		saveSeq = opts.saveSeq,
		sessionLock = opts.sessionLock,
		compact = true,
	})
	local compactEncoded = self._jsonEncode(compactPayload)
	local compactLen = #compactEncoded
	self:log("warn", "save_size_compact", {
		userId = profile.userId,
		bytes = byteLen,
		compactBytes = compactLen,
		limit = self._saveMaxBytes,
	})
	if compactLen <= self._saveMaxBytes then
		return compactPayload, compactLen, true, nil
	end
	self:log("error", "save_size_exceeded", {
		userId = profile.userId,
		bytes = compactLen,
		limit = self._saveMaxBytes,
	})
	return nil, compactLen, true, "SIZE_EXCEEDED"
end

function PlayerDataService:saveAsync(userId, opts)
	local o = opts or {}
	local profile = self._profiles[userId]
	if not profile or not profile.loaded or profile.loadFailed or profile.readOnly then
		self:log("warn", "save_skipped_unloaded", { userId = userId })
		return false, "NOT_LOADED"
	end
	if not self._adapter then
		profile.dirty = false
		profile.lastSavedStateRev = profile.stateRev or 0
		return true, "MEMORY_NO_ADAPTER"
	end

	local now = self._clock()
	local releaseLock = o.releaseLock == true
	local leaseExpiring = (now >= ((profile.lockExpiresAt or 0) - self._lockRenewWindow))
	if not releaseLock and not o.force and not self:isDirty(profile) and not leaseExpiring then
		return true, "CLEAN"
	end

	-- Budget-aware throttling for non-urgent autosaves.
	if o.isAutosave then
		local budget = self._adapter:getUpdateBudget()
		if type(budget) == "number" and budget < self._minAutosaveBudget then
			self:log("warn", "save_budget_defer", {
				userId = userId,
				budget = budget,
				minBudget = self._minAutosaveBudget,
			})
			return false, "BUDGET_LOW"
		end
	end

	-- Wait briefly for any in-flight mutation before releasing lock on leave/shutdown.
	if releaseLock and profile.inFlight then
		local deadline = now + PlayerDataService.IN_FLIGHT_WAIT_SECONDS
		while profile.inFlight and self._clock() < deadline do
			self:_wait(0.05)
		end
	end

	local nextSeq = (profile.saveSeq or 0) + 1
	local nextLock = nil
	if not releaseLock then
		nextLock = self:_buildSessionLock(now)
	end
	local key = self:keyForUser(userId)

	local payload, byteLen, _, sizeErr = self:_encodeAndCheckSize(profile, {
		now = now,
		saveSeq = nextSeq,
		sessionLock = nextLock,
	})
	if sizeErr then
		return false, sizeErr
	end

	local lastReason = "SAVE_FAILED"
	for attempt = 1, self._saveMaxAttempts do
		local lockLost = false
		local ok, res = pcall(function()
			return self._adapter:updateAsync(key, function(old)
				if old ~= nil then
					local existingLock = extractSessionLock(old)
					if self:_isLockedByOther(existingLock, self._clock()) then
						lockLost = true
						return nil
					end
				end
				return payload
			end)
		end)

		if ok and lockLost then
			self:log("error", "save_lock_lost", { userId = userId, key = key, attempt = attempt })
			return false, "LOCK_LOST"
		elseif ok and res ~= nil then
			profile.saveSeq = nextSeq
			profile.dirty = false
			profile.lastSavedStateRev = profile.stateRev or 0
			profile.lastSavedAt = now
			profile.updatedAt = now
			if not releaseLock then
				profile.lockAcquiredAt = now
				profile.lockExpiresAt = now + self._lockLeaseSeconds
			else
				profile.lockExpiresAt = 0
			end
			self:log("info", "save_ok", {
				userId = userId,
				key = key,
				saveSeq = nextSeq,
				bytes = byteLen,
				releaseLock = releaseLock,
			})
			return true, "OK"
		else
			lastReason = tostring(res)
			self:log("warn", "save_retry", {
				userId = userId,
				key = key,
				attempt = attempt,
				reason = lastReason,
			})
			if attempt < self._saveMaxAttempts then
				self:_wait(self:_backoffDelay(self._saveBackoffBase, attempt))
			end
		end
	end

	self:log("error", "save_fail", { userId = userId, key = key, reason = lastReason })
	return false, lastReason
end

function PlayerDataService:unloadAndSaveAsync(userId, opts)
	local profile = self._profiles[userId]
	local ok, reason = false, "NOT_LOADED"
	if profile and profile.loaded and not profile.loadFailed then
		ok, reason = self:saveAsync(userId, {
			releaseLock = true,
			force = true,
			isAutosave = false,
		})
	end
	self._profiles[userId] = nil
	return ok, reason
end

function PlayerDataService:autosaveTick(now)
	local t = now or self._clock()
	local saved, skipped, failed = 0, 0, 0
	local userIds = {}
	for uid in pairs(self._profiles) do
		userIds[#userIds + 1] = uid
	end
	table.sort(userIds)
	for _, uid in ipairs(userIds) do
		local profile = self._profiles[uid]
		if profile and profile.loaded and not profile.loadFailed and t >= (profile.nextAutosaveAt or 0) then
			profile.nextAutosaveAt = t + self._autosaveInterval
			local ok, reason = self:saveAsync(uid, { isAutosave = true, releaseLock = false })
			if ok and reason == "OK" then
				saved += 1
			elseif ok then
				skipped += 1
			else
				failed += 1
			end
		end
	end
	return { saved = saved, skipped = skipped, failed = failed }
end

function PlayerDataService:flushAllAsync(opts)
	local o = opts or {}
	local timeoutSec = o.timeoutSec or (self._isStudio and PlayerDataService.STUDIO_BIND_TO_CLOSE_TIMEOUT or PlayerDataService.BIND_TO_CLOSE_TIMEOUT)
	local userIds = {}
	for uid, profile in pairs(self._profiles) do
		if profile and profile.loaded and not profile.loadFailed then
			userIds[#userIds + 1] = uid
		end
	end
	table.sort(userIds)
	local total = #userIds
	local done, saved, failed = 0, 0, 0
	self:log("info", "bind_to_close_start", { total = total, timeoutSec = timeoutSec })

	if total == 0 then
		self:log("info", "bind_to_close_done", { total = 0, saved = 0, failed = 0, timedOut = false })
		return { total = 0, saved = 0, failed = 0, timedOut = false }
	end

	local function runOne(uid)
		local ok = self:saveAsync(uid, { releaseLock = true, force = true, isAutosave = false })
		if ok then
			saved += 1
		else
			failed += 1
		end
		done += 1
	end

	if self._spawn then
		for _, uid in ipairs(userIds) do
			self._spawn(runOne, uid)
		end
		local deadline = self._clock() + timeoutSec
		while done < total and self._clock() < deadline do
			self:_wait(0.05)
		end
	else
		for _, uid in ipairs(userIds) do
			runOne(uid)
		end
	end

	local timedOut = done < total
	self:log("info", "bind_to_close_done", {
		total = total,
		saved = saved,
		failed = failed,
		timedOut = timedOut,
	})
	return { total = total, saved = saved, failed = failed, timedOut = timedOut }
end

function PlayerDataService:touchQuoteVersion(profile)
	profile.quoteVersion += 1
	profile.updatedAt = self._clock()
	profile.dirty = true
	return profile.quoteVersion
end

function PlayerDataService:findRequest(profile, requestId)
	return profile.recentById[requestId]
end

function PlayerDataService:recordRequest(profile, requestId, response)
	local limit = (self._Protocol and self._Protocol.RECENT_REQUEST_LIMIT) or 50
	if profile.recentById[requestId] then return end
	local entry = {
		id = requestId,
		code = response and response.code or "OK",
		response = response,
		ts = self._clock(),
	}
	profile.recentRequests[#profile.recentRequests + 1] = entry
	profile.recentById[requestId] = entry
	while #profile.recentRequests > limit do
		local oldest = table.remove(profile.recentRequests, 1)
		if oldest then
			profile.recentById[oldest.id] = nil
		end
	end
	profile.dirty = true
end

function PlayerDataService:serializeForSave(profile, opts)
	local o = opts or {}
	local now = o.now or profile.updatedAt or self._clock()
	local saveSeq = (o.saveSeq ~= nil) and o.saveSeq or (profile.saveSeq or 0)
	local lock = (o.sessionLock ~= nil) and o.sessionLock or nil
	if o.sessionLock == nil and o.now == nil then
		-- Preserve existing lock info if caller didn't explicitly clear or set it.
		lock = (profile.lockExpiresAt and profile.lockExpiresAt > 0) and {
			jobId = self._jobId,
			placeId = self._placeId,
			acquiredAt = profile.lockAcquiredAt or now,
			expiresAt = profile.lockExpiresAt,
		} or nil
	end

	local inv = {}
	for localId, row in pairs(profile.inventory) do
		inv[tostring(localId)] = {
			q = row.quantity,
			l = row.locked == true,
			e = row.equipped == true,
			r = row.recent,
		}
	end
	local discoveries = {}
	for id in pairs(profile.q3.discoveries) do
		discoveries[#discoveries + 1] = id
	end
	table.sort(discoveries, function(a, b) return tostring(a) < tostring(b) end)
	local rarities = {}
	for r in pairs(profile.q3.rarities) do
		rarities[#rarities + 1] = r
	end
	table.sort(rarities, function(a, b) return tostring(a) < tostring(b) end)
	local s = profile.settingsObj and profile.settingsObj:snapshot() or {}

	local reqLimit = o.compact and PlayerDataService.COMPACT_REQUEST_LIMIT
		or ((self._Protocol and self._Protocol.RECENT_REQUEST_LIMIT) or 50)
	local reqLog = {}
	local reqStart = math.max(1, #profile.recentRequests - reqLimit + 1)
	for i = reqStart, #profile.recentRequests do
		local e = profile.recentRequests[i]
		reqLog[#reqLog + 1] = { id = e.id, code = e.code, ts = e.ts }
	end

	local receiptLimit = o.compact and PlayerDataService.COMPACT_RECEIPT_LIMIT
		or ((self._Protocol and self._Protocol.RECEIPT_LEDGER_LIMIT) or 100)
	local receiptLog = {}
	local ledger = profile.receiptLedger or {}
	local rcStart = math.max(1, #ledger - receiptLimit + 1)
	for i = rcStart, #ledger do
		receiptLog[#receiptLog + 1] = ledger[i]
	end

	local stats = profile.stats or {}
	return {
		v = self._schemaVersion,
		meta = {
			schemaVersion = self._schemaVersion,
			savedAt = now,
			sessionLock = lock,
		},
		updatedAt = now,
		saveSeq = saveSeq,
		wallet = {
			balance = tostring(profile.wallet.balance),
			tickets = tostring(profile.wallet.tickets),
			fraction = profile.wallet.fraction,
		},
		rebirth = { count = profile.rebirth.count },
		upgrades = table.clone(profile.upgrades),
		q3 = {
			qualified = profile.q3.qualified == true,
			discoveries = discoveries,
			rarities = rarities,
			charges = profile.q3.charges,
		},
		inventory = inv,
		equipped = table.clone(profile.equipped),
		settings = {
			skipAnimation = s.skipAnimation == true,
			saleConfirm = s.saleConfirm ~= false,
			tradeRequests = s.tradeRequests ~= false,
			uiScale = s.uiScale or 100,
			hudTransparency = s.hudTransparency or 20,
			overheadRap = s.overheadRap ~= false,
			walletPosition = s.walletPosition or "Top center",
			masterVolume = s.masterVolume or 100,
			ambienceVolume = s.ambienceVolume or 100,
			uiVolume = s.uiVolume or 100,
			radiosVolume = s.radiosVolume or 100,
			graphicsPreset = s.graphicsPreset or "Auto",
			shadows = s.shadows ~= false,
			particles = s.particles ~= false,
			environmentEffects = s.environmentEffects ~= false,
			reducedMotion = s.reducedMotion == true,
			autoSellRarities = s.autoSellRarities or {},
			autoSellMaxRap = s.autoSellMaxRap or 0,
		},
		processedRequestIds = reqLog,
		receiptLedger = receiptLog,
		stats = {
			totalClicks = stats.totalClicks or 0,
			totalOpens = stats.totalOpens or 0,
			totalSales = stats.totalSales or 0,
			receiptCounter = profile.receiptCounter or 0,
			lastReceipt = profile.lastReceipt and shallowCopy(profile.lastReceipt) or nil,
		},
	}
end

function PlayerDataService:snapshot(profile)
	local inv = {}
	for localId, row in pairs(profile.inventory) do
		inv[localId] = {
			id = row.id,
			catalogueId = row.catalogueId,
			assetId = row.assetId,
			name = row.name,
			rarity = row.rarity,
			value = row.value,
			quantity = row.quantity,
			locked = row.locked,
			equipped = row.equipped,
			recent = row.recent,
		}
	end
	local processedIds = {}
	for i, e in ipairs(profile.recentRequests) do
		processedIds[i] = e.id
	end
	local snap = {
		wallet = {
			balance = profile.wallet.balance,
			tickets = profile.wallet.tickets,
			fraction = profile.wallet.fraction,
		},
		rebirth = { count = profile.rebirth.count },
		upgrades = table.clone(profile.upgrades),
		q3 = {
			qualified = profile.q3.qualified,
			discoveryCount = profile.q3.discoveryCount,
			rarityCount = profile.q3.rarityCount,
			charges = profile.q3.charges,
		},
		inventory = inv,
		invVersion = profile.invVersion,
		quoteVersion = profile.quoteVersion,
		stateRev = profile.stateRev or 0,
		equipped = table.clone(profile.equipped),
		settings = profile.settingsObj and profile.settingsObj:snapshot() or {},
		lastReceipt = profile.lastReceipt and table.clone(profile.lastReceipt) or nil,
		processedRequestIds = processedIds,
		highestUnit = self._highestUnit,
	}
	if self._isStudio and self._savingOffNotice then
		snap.notice = self._savingOffNotice
	end
	return snap
end

return table.freeze(PlayerDataService)
"""


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def replace_exact(src, old, new, label, count=1):
    found = src.count(old)
    assert found == count, f"[{label}] expected {count} match(es), found {found}\nOLD:\n{old[:400]}"
    return src.replace(old, new)


def replace_script_cdata(xml_text, name_marker, patch_fn, label):
    anchor = xml_text.find(f'<string name="Name">{name_marker}</string>')
    assert anchor != -1, f"{label} item not found"
    item_start = xml_text.rfind("<Item ", 0, anchor)
    src_open = '<ProtectedString name="Source"><![CDATA['
    s0 = xml_text.find(src_open, item_start, anchor)
    if s0 == -1:
        s0 = xml_text.find(src_open, anchor)
    assert s0 != -1, f"{label} Source CDATA opening tag not found"
    s0 += len(src_open)
    s1 = xml_text.find("]]></ProtectedString>", s0)
    assert s1 != -1, f"{label} Source CDATA closing tag not found"
    old_src = xml_text[s0:s1]
    new_src = patch_fn(old_src)
    assert "]]>" not in new_src, f"{label} patched source contains forbidden CDATA terminator"
    return xml_text[:s0] + new_src + xml_text[s1:], len(old_src), len(new_src)


def insert_module_before(xml_text, sibling_name, new_name, referent, new_src):
    assert f'<string name="Name">{new_name}</string>' not in xml_text, f"{new_name} already exists"
    assert "]]>" not in new_src, f"{new_name} source contains forbidden CDATA terminator"
    anchor = xml_text.find(f'<string name="Name">{sibling_name}</string>')
    assert anchor != -1, f"Sibling {sibling_name} not found"
    item_start = xml_text.rfind("<Item ", 0, anchor)
    assert item_start != -1, f"Sibling {sibling_name} <Item> start not found"
    # Detect indentation
    line_start = xml_text.rfind("\n", 0, item_start) + 1
    indent = xml_text[line_start:item_start]
    block = (
        f'{indent}<Item class="ModuleScript" referent="{referent}">\n'
        f'{indent}\t<Properties>\n'
        f'{indent}\t\t<ProtectedString name="Source"><![CDATA[{new_src}]]></ProtectedString>\n'
        f'{indent}\t\t<string name="Name">{new_name}</string>\n'
        f'{indent}\t</Properties>\n'
        f'{indent}</Item>\n'
    )
    return xml_text[:line_start] + block + xml_text[line_start:]


def extract_sources(rbxlx_path, out_path):
    tree = ET.parse(rbxlx_path)
    root = tree.getroot()
    found = {}

    def walk(elem, prefix=""):
        cls = elem.attrib.get("class", "")
        props = elem.find("Properties")
        name = ""
        src = None
        if props is not None:
            for c in props:
                if c.attrib.get("name") == "Name":
                    name = c.text or ""
                elif c.attrib.get("name") == "Source":
                    src = c.text or ""
        cur = f"{prefix}/{name}" if name else prefix
        if cls in ("Script", "LocalScript", "ModuleScript") and src is not None:
            if (
                cur.startswith("/ReplicatedStorage/Shared/")
                or cur.startswith("/ServerScriptService/Config/")
                or cur.startswith("/ServerScriptService/Services/")
            ):
                found[cur.lstrip("/")] = src
        for c in elem.findall("Item"):
            walk(c, cur)

    for c in root.findall("Item"):
        walk(c, "")

    lines = [
        "-- Auto-generated from Studio Test Build/Case Clicker - Final.rbxlx",
        "-- Do not hand-edit. Regenerate via Evidence/build_rc3_v19.py",
        "return {",
    ]
    for path_key in sorted(found.keys()):
        src = found[path_key]
        eq = "=="
        while f"]{eq}]" in src or f"[{eq}[" in src:
            eq += "="
        lines.append(f'\t["{path_key}"] = [{eq}[\n{src}\n]{eq}],')
    lines.append("}\n")
    with open(out_path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    return len(found)


def patch_protocol(src):
    src = replace_exact(
        src,
        'Protocol.RECENT_REQUEST_LIMIT = 50\nProtocol.RECEIPT_LEDGER_LIMIT = 100',
        (
            'Protocol.RECENT_REQUEST_LIMIT = 50\n'
            'Protocol.RECEIPT_LEDGER_LIMIT = 100\n'
            'Protocol.DATASTORE_NAME = "CC_Player_v1"\n'
            'Protocol.TEST_DATASTORE_NAME = "CC_Player_Test_v1"\n'
            'Protocol.USE_DATASTORE_DEFAULT = true\n'
            'Protocol.LOCK_LEASE_SECONDS = 300\n'
            'Protocol.AUTOSAVE_INTERVAL_SECONDS = 90\n'
            'Protocol.SAVE_MAX_BYTES = 3500000\n'
            'Protocol.MAX_INVENTORY_STACKS = 1949'
        ),
        "Protocol.persistence_consts",
    )
    src = replace_exact(
        src,
        '\tCAPACITY_EXCEEDED = "CAPACITY_EXCEEDED",\n',
        '\tCAPACITY_EXCEEDED = "CAPACITY_EXCEEDED",\n\tSTACK_LIMIT_EXCEEDED = "STACK_LIMIT_EXCEEDED",\n',
        "Protocol.codes_stack_limit",
    )
    src = replace_exact(
        src,
        '\tCAPACITY_EXCEEDED = "Inventory value limit reached.",\n',
        '\tCAPACITY_EXCEEDED = "Inventory value limit reached.",\n\tSTACK_LIMIT_EXCEEDED = "Inventory stack limit reached.",\n',
        "Protocol.messages_stack_limit",
    )
    return src


def patch_inventory(src):
    src = replace_exact(
        src,
        '\t\t_onMutate = d.onMutate,\n\t}, InventoryService)',
        '\t\t_onMutate = d.onMutate,\n\t\t_maxStacks = d.maxStacks or (d.Protocol and d.Protocol.MAX_INVENTORY_STACKS) or 1949,\n\t}, InventoryService)',
        "InventoryService.maxStacks",
    )
    src = replace_exact(
        src,
        '\tlocal row = profile.inventory[id]\n\tif row and (row.catalogueId ~= entry.id or row.value ~= value or row.quantity > MAX_SAFE - count) then\n\t\treturn false, "CAPACITY_EXCEEDED"\n\tend',
        (
            '\tlocal row = profile.inventory[id]\n'
            '\tif not row then\n'
            '\t\tlocal _, _, distinct = self:totals(profile)\n'
            '\t\tif distinct >= self._maxStacks then\n'
            '\t\t\treturn false, "STACK_LIMIT_EXCEEDED"\n'
            '\t\tend\n'
            '\tend\n'
            '\tif row and (row.catalogueId ~= entry.id or row.value ~= value or row.quantity > MAX_SAFE - count) then\n'
            '\t\treturn false, "CAPACITY_EXCEEDED"\n'
            '\tend'
        ),
        "InventoryService.stack_cap_check",
    )
    return src


def patch_bootstrap(src):
    src = replace_exact(
        src,
        'local Services = script.Parent\nlocal PlayerDataService = require(Services:WaitForChild("PlayerDataService"))',
        'local Services = script.Parent\nlocal DataStoreAdapter = require(Services:WaitForChild("DataStoreAdapter"))\nlocal PlayerDataService = require(Services:WaitForChild("PlayerDataService"))',
        "Bootstrap.require_adapter",
    )
    src = replace_exact(
        src,
        (
            'local registry = PoolRegistry.get()\n'
            'local playerData = PlayerDataService.new({\n'
            '\tProtocol = Protocol,\n'
            '\tQ3Credits = Q3Credits,\n'
            '\tSettingsSchema = SettingsSchema,\n'
            '\tUpgradeCatalog = UpgradeCatalog,\n'
            '\thighestUnit = registry.highestUnit,\n'
            '})'
        ),
        (
            'local registry = PoolRegistry.get()\n'
            'local isStudio = false\n'
            'do\n'
            '\tlocal okS, r = pcall(function() return RunService:IsStudio() end)\n'
            '\tif okS then isStudio = (r == true) end\n'
            'end\n'
            'local okHS, HttpService = pcall(function() return game:GetService("HttpService") end)\n'
            'local jsonEncode = (okHS and HttpService) and function(v) return HttpService:JSONEncode(v) end or nil\n'
            'local jobId = ""\n'
            'local placeId = 0\n'
            'do\n'
            '\tlocal okJ, j = pcall(function() return game.JobId end)\n'
            '\tif okJ and type(j) == "string" then jobId = j end\n'
            '\tlocal okP, p = pcall(function() return game.PlaceId end)\n'
            '\tif okP and type(p) == "number" then placeId = p end\n'
            'end\n'
            'local dataStoreName = Protocol.DATASTORE_NAME or PlayerDataService.DATASTORE_NAME\n'
            'local useDataStore = (Protocol.USE_DATASTORE_DEFAULT ~= false) and PlayerDataService.USE_DATASTORE\n'
            'local storeAdapter = nil\n'
            'local savingOffNotice = nil\n'
            'if useDataStore then\n'
            '\tlocal okDSS, DataStoreService = pcall(function() return game:GetService("DataStoreService") end)\n'
            '\tif okDSS and DataStoreService then\n'
            '\t\tif isStudio then\n'
            '\t\t\tlocal okStore, probeStore = pcall(function() return DataStoreService:GetDataStore(dataStoreName) end)\n'
            '\t\t\tlocal okProbe = okStore and probeStore and pcall(function() return probeStore:GetAsync("__cc_api_probe__") end)\n'
            '\t\t\tif okProbe then\n'
            '\t\t\t\tstoreAdapter = DataStoreAdapter.newReal({\n'
            '\t\t\t\t\tdataStoreService = DataStoreService,\n'
            '\t\t\t\t\tstoreName = dataStoreName,\n'
            '\t\t\t\t\tstore = probeStore,\n'
            '\t\t\t\t})\n'
            '\t\t\telse\n'
            '\t\t\t\tstoreAdapter = DataStoreAdapter.newMemory({ storeName = "CC_Studio_Memory_v1" })\n'
            '\t\t\t\tsavingOffNotice = PlayerDataService.STUDIO_SAVING_OFF_NOTICE\n'
            '\t\t\tend\n'
            '\t\telse\n'
            '\t\t\tstoreAdapter = DataStoreAdapter.newReal({\n'
            '\t\t\t\tdataStoreService = DataStoreService,\n'
            '\t\t\t\tstoreName = dataStoreName,\n'
            '\t\t\t})\n'
            '\t\tend\n'
            '\telseif isStudio then\n'
            '\t\tstoreAdapter = DataStoreAdapter.newMemory({ storeName = "CC_Studio_Memory_v1" })\n'
            '\t\tsavingOffNotice = PlayerDataService.STUDIO_SAVING_OFF_NOTICE\n'
            '\tend\n'
            'end\n'
            'local playerData = PlayerDataService.new({\n'
            '\tProtocol = Protocol,\n'
            '\tQ3Credits = Q3Credits,\n'
            '\tSettingsSchema = SettingsSchema,\n'
            '\tUpgradeCatalog = UpgradeCatalog,\n'
            '\tregistry = registry,\n'
            '\tadapter = storeAdapter,\n'
            '\tuseDataStore = useDataStore,\n'
            '\tdataStoreName = dataStoreName,\n'
            '\tjsonEncode = jsonEncode,\n'
            '\tjobId = jobId,\n'
            '\tplaceId = placeId,\n'
            '\tisStudio = isStudio,\n'
            '\tsavingOffNotice = savingOffNotice,\n'
            '\tsleep = task.wait,\n'
            '\tspawn = task.spawn,\n'
            '\thighestUnit = registry.highestUnit,\n'
            '})\n'
            'if isStudio and savingOffNotice then\n'
            '\tplayerData:log("warn", "studio_memory_fallback", { notice = savingOffNotice })\n'
            'end'
        ),
        "Bootstrap.init_persistence",
    )
    src = replace_exact(
        src,
        (
            'RunService.Heartbeat:Connect(function()\n'
            '\tlocal now = os.clock()\n'
            '\tfor uid, entry in pairs(pendingClicks) do\n'
            '\t\tif entry.dirty then\n'
            '\t\t\tflushClick(uid, now)\n'
            '\t\tend\n'
            '\tend\n'
            'end)'
        ),
        (
            'local nextAutosaveSweepAt = os.clock() + 5\n'
            'RunService.Heartbeat:Connect(function()\n'
            '\tlocal now = os.clock()\n'
            '\tfor uid, entry in pairs(pendingClicks) do\n'
            '\t\tif entry.dirty then\n'
            '\t\t\tflushClick(uid, now)\n'
            '\t\tend\n'
            '\tend\n'
            '\tif now >= nextAutosaveSweepAt then\n'
            '\t\tnextAutosaveSweepAt = now + 5\n'
            '\t\tplayerData:autosaveTick(os.time())\n'
            '\tend\n'
            'end)'
        ),
        "Bootstrap.autosave_heartbeat",
    )
    src = replace_exact(
        src,
        (
            'local function onPlayerAdded(player)\n'
            '\tlocal uid = player.UserId\n'
            '\tlocal skipOwned = entitlements:hasSkipPass(uid)\n'
            '\tlocal profile = playerData:load(uid, { skipOwned = skipOwned })\n'
            '\tif isActive() then\n'
            '\t\tpendingClicks[uid] = nil\n'
            '\t\tstreamRev[uid] = 0\n'
            '\t\tlastSnapshotReqAt[uid] = nil\n'
            '\t\tpendingSnapshotQueued[uid] = nil\n'
            '\t\tpendingSnapshotPlayer[uid] = nil\n'
            '\t\tsendStreamDirect(player, playerData:snapshot(profile), "snapshot")\n'
            '\tend\n'
            'end\n'
            '\n'
            'local function onPlayerRemoving(player)\n'
            '\tlocal uid = player.UserId\n'
            '\tpendingClicks[uid] = nil\n'
            '\tlastClickPushAt[uid] = nil\n'
            '\tlastClickErrAt[uid] = nil\n'
            '\tstreamRev[uid] = nil\n'
            '\tlastSnapshotReqAt[uid] = nil\n'
            '\tpendingSnapshotQueued[uid] = nil\n'
            '\tpendingSnapshotPlayer[uid] = nil\n'
            '\tplayerData:unload(uid)\n'
            'end'
        ),
        (
            'local function onPlayerAdded(player)\n'
            '\tlocal uid = player.UserId\n'
            '\tlocal skipOwned = entitlements:hasSkipPass(uid)\n'
            '\tlocal profile, loadErr = playerData:loadAsync(uid, { skipOwned = skipOwned })\n'
            '\tif not profile then\n'
            '\t\tlocal msg = (loadErr and loadErr.message) or PlayerDataService.KICK_LOAD_FAILED\n'
            '\t\tpcall(function() player:Kick(msg) end)\n'
            '\t\treturn\n'
            '\tend\n'
            '\tif isActive() then\n'
            '\t\tpendingClicks[uid] = nil\n'
            '\t\tstreamRev[uid] = 0\n'
            '\t\tlastSnapshotReqAt[uid] = nil\n'
            '\t\tpendingSnapshotQueued[uid] = nil\n'
            '\t\tpendingSnapshotPlayer[uid] = nil\n'
            '\t\tsendStreamDirect(player, playerData:snapshot(profile), "snapshot")\n'
            '\tend\n'
            'end\n'
            '\n'
            'local function onPlayerRemoving(player)\n'
            '\tlocal uid = player.UserId\n'
            '\tpendingClicks[uid] = nil\n'
            '\tlastClickPushAt[uid] = nil\n'
            '\tlastClickErrAt[uid] = nil\n'
            '\tstreamRev[uid] = nil\n'
            '\tlastSnapshotReqAt[uid] = nil\n'
            '\tpendingSnapshotQueued[uid] = nil\n'
            '\tpendingSnapshotPlayer[uid] = nil\n'
            '\tplayerData:unloadAndSaveAsync(uid)\n'
            'end\n'
            '\n'
            'pcall(function()\n'
            '\tgame:BindToClose(function()\n'
            '\t\tplayerData:flushAllAsync({\n'
            '\t\t\ttimeoutSec = isStudio and PlayerDataService.STUDIO_BIND_TO_CLOSE_TIMEOUT or PlayerDataService.BIND_TO_CLOSE_TIMEOUT,\n'
            '\t\t})\n'
            '\tend)\n'
            'end)'
        ),
        "Bootstrap.player_lifecycle_bind_to_close",
    )
    return src


def patch_ticket_deck(src):
    src = replace_exact(
        src,
        '\tif type(msg.ack)=="table" then\n\t\thandleStreamAck(msg.ack)\n\tend\nend\n\nNetRE.StateDelta.OnClientEvent:Connect(applyStreamMessage)',
        (
            '\tif type(msg.notice)=="string" and msg.notice~="" and reconnectUiHook and not sf:GetAttribute("SavingNoticeShown") then\n'
            '\t\tsf:SetAttribute("SavingNoticeShown",true)\n'
            '\t\treconnectUiHook(true,false,msg.notice)\n'
            '\t\ttask.delay(8,function()\n'
            '\t\t\tif reconnectUiHook and not resyncLocked then reconnectUiHook(false,false,"") end\n'
            '\t\tend)\n'
            '\tend\n'
            '\tif type(msg.ack)=="table" then\n\t\thandleStreamAck(msg.ack)\n\tend\nend\n\nNetRE.StateDelta.OnClientEvent:Connect(applyStreamMessage)'
        ),
        "TicketDeckV4.studio_saving_notice",
    )
    return src


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", default=CANONICAL_PATH, help="Output rbxlx path")
    parser.add_argument("--sources", default=PLACE_SOURCES_PATH, help="Output place_sources.luau path")
    args = parser.parse_args()

    assert os.path.isfile(BACKUP_PATH), f"Backup missing: {BACKUP_PATH}"
    backup_sha = sha256_file(BACKUP_PATH)
    assert backup_sha == EXPECTED_BACKUP_SHA, f"Backup SHA mismatch: {backup_sha}"
    print(f"Verified backup SHA: {backup_sha}")

    with open(BACKUP_PATH, "r", encoding="utf-8") as f:
        xml_text = f.read()

    xml_text = insert_module_before(
        xml_text,
        "PlayerDataService",
        "DataStoreAdapter",
        "RBXRC3A000000000000000000000001",
        DATASTORE_ADAPTER_SRC,
    )
    print(f"Inserted ModuleScript: DataStoreAdapter ({len(DATASTORE_ADAPTER_SRC)} bytes)")

    xml_text, p_old, p_new = replace_script_cdata(
        xml_text, "Protocol", patch_protocol, "Protocol"
    )
    print(f"Patched CDATA: Protocol ({p_old} -> {p_new} bytes)")

    xml_text, inv_old, inv_new = replace_script_cdata(
        xml_text, "InventoryService", patch_inventory, "InventoryService"
    )
    print(f"Patched CDATA: InventoryService ({inv_old} -> {inv_new} bytes)")

    xml_text, pds_old, pds_new = replace_script_cdata(
        xml_text, "PlayerDataService", lambda _: PLAYER_DATA_SERVICE_SRC, "PlayerDataService"
    )
    print(f"Patched CDATA: PlayerDataService ({pds_old} -> {pds_new} bytes)")

    xml_text, bs_old, bs_new = replace_script_cdata(
        xml_text, "Bootstrap", patch_bootstrap, "Bootstrap"
    )
    print(f"Patched CDATA: Bootstrap ({bs_old} -> {bs_new} bytes)")

    xml_text, td_old, td_new = replace_script_cdata(
        xml_text, "TicketDeckV4", patch_ticket_deck, "TicketDeckV4"
    )
    print(f"Patched CDATA: TicketDeckV4 ({td_old} -> {td_new} bytes)")

    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    with open(args.out, "w", encoding="utf-8") as f:
        f.write(xml_text)

    out_sha = sha256_file(args.out)
    print(f"Wrote {args.out} ({len(xml_text)} bytes, SHA {out_sha})")

    n_src = extract_sources(args.out, args.sources)
    print(f"Extracted {n_src} module sources -> {args.sources}")


if __name__ == "__main__":
    main()
