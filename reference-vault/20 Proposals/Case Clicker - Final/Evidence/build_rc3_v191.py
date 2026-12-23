#!/usr/bin/env python3
"""Offline CDATA-only patcher: Case Clicker Final v1.9 -> v1.9.1 (RC3 review fixes).

Fixes:
  - P1 Stale saves overwrite newer sessions: unique per-load session token + lockGen;
    positive ownership required on every save/renew/release; absent or mismatched lock
    cancels (return nil), marks lockLost/readOnly, stops autosave, invokes kick hook.
  - P1 Corrupt records reset progress: strict schema/type/range/inventory/version
    validation (checking ALL version fields) before claiming lock or writing; quarantine
    raw record to create-if-absent key only; fail-closed kick, sanitized log.
  - P1 Migration overwrites intervening commits: zero-yield backup-then-migrate pattern
    (create-if-absent backup, then migrate deepCopy(old) purely & idempotently inside the
    same UpdateAsync callback as lock acquisition; validate migrated v1 before commit).
  - P1 Dirty mutations disappear during saves: capture stateRev+dirtyRev at serialization;
    clear dirty only if current revision equals serialized revision; otherwise keep dirty
    and schedule immediate follow-up save.
  - P1 Hosted init can silently disable saving: fail closed when DataStoreService/adapter
    acquisition fails on a hosted server; in-memory mode allowed ONLY in Studio.
  - P2 Departed players acquire orphaned profiles: per-join generation token; discard and
    positive-ownership release any acquired lock if player departed during yielding load.
  - P2 Fake adapter models UpdateAsync faithfully: multi-attempt retry loop with version
    conflict detection, nil cancel, delayed completion, throttling/errors.
  - P3 Logs expose identifiers: omit/redact UserId, keys, jobIds, tokens; sanitize raw
    error strings; no routine join logs with identifiers.
"""
import argparse
import hashlib
import os
import xml.etree.ElementTree as ET

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v1.9 - verified before RC3 fixes.rbxlx")
EXPECTED_BACKUP_SHA = "9633326420b304cdb58ebb4004fd4ab214035231436c3d00f5f225de732d3e81"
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
		if not self._updateEnum then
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
	local versions = o.versions or {}
	local calls = {
		get = 0,
		set = 0,
		update = 0,
		updateAttempts = 0,
		budget = 0,
	}
	local adapter = {
		isMemory = true,
		storeName = o.storeName or "CC_Memory_v1",
		_data = backing,
		_versions = versions,
		_calls = calls,
		_budget = (o.budget ~= nil) and o.budget or 100,
		failGetCount = o.failGetCount or 0,
		failSetCount = o.failSetCount or 0,
		failUpdateCount = o.failUpdateCount or 0,
		throttleCount = o.throttleCount or 0,
		alwaysFailGet = o.alwaysFailGet == true,
		alwaysFailSet = o.alwaysFailSet == true,
		alwaysFailUpdate = o.alwaysFailUpdate == true,
		failBackupWrite = o.failBackupWrite == true,
		maxUpdateRetries = o.maxUpdateRetries or 5,
		delaySeconds = o.delaySeconds or 0,
		onDelay = o.onDelay,
		onBeforeUpdate = o.onBeforeUpdate,
		onTransformAttempt = o.onTransformAttempt,
		onBeforeCommit = o.onBeforeCommit,
		onAfterUpdate = o.onAfterUpdate,
		failErrorMessage = o.failErrorMessage or "Simulated DataStore failure",
		throttleErrorMessage = o.throttleErrorMessage or "502: API Services request was throttled",
	}

	local function maybeDelay(key, op)
		if adapter.delaySeconds and adapter.delaySeconds > 0 and adapter.onDelay then
			adapter.onDelay(adapter.delaySeconds, key, op, adapter)
		end
	end

	function adapter:getAsync(key)
		calls.get += 1
		maybeDelay(key, "get")
		if self.alwaysFailGet then
			error(self.failErrorMessage)
		end
		if self.throttleCount > 0 then
			self.throttleCount -= 1
			error(self.throttleErrorMessage)
		end
		if self.failGetCount > 0 then
			self.failGetCount -= 1
			error(self.failErrorMessage)
		end
		return deepCopy(self._data[key])
	end

	function adapter:setAsync(key, value)
		calls.set += 1
		maybeDelay(key, "set")
		if self.failBackupWrite and type(key) == "string" and key:find("_bak_v", 1, true) then
			error("Simulated backup write failure")
		end
		if self.alwaysFailSet then
			error(self.failErrorMessage)
		end
		if self.throttleCount > 0 then
			self.throttleCount -= 1
			error(self.throttleErrorMessage)
		end
		if self.failSetCount > 0 then
			self.failSetCount -= 1
			error(self.failErrorMessage)
		end
		self._versions[key] = (self._versions[key] or 0) + 1
		self._data[key] = deepCopy(value)
		return true
	end

	function adapter:updateAsync(key, transformFn)
		calls.update += 1
		maybeDelay(key, "update")
		if self.failBackupWrite and type(key) == "string" and key:find("_bak_v", 1, true) then
			error("Simulated backup write failure")
		end
		if self.alwaysFailUpdate then
			error(self.failErrorMessage)
		end
		if self.throttleCount > 0 then
			self.throttleCount -= 1
			error(self.throttleErrorMessage)
		end
		if self.failUpdateCount > 0 then
			self.failUpdateCount -= 1
			error(self.failErrorMessage)
		end
		if self.onBeforeUpdate then
			self.onBeforeUpdate(key, deepCopy(self._data[key]), self)
		end

		local maxAttempts = math.max(1, self.maxUpdateRetries or 5)
		for attempt = 1, maxAttempts do
			calls.updateAttempts += 1
			local baseVersion = self._versions[key] or 0
			local current = deepCopy(self._data[key])
			if self.onTransformAttempt then
				self.onTransformAttempt(key, attempt, deepCopy(current), self)
			end
			local newVal = transformFn(current)
			if newVal == nil then
				-- Returning nil cancels the write per Roblox UpdateAsync semantics.
				return nil
			end
			if self.onBeforeCommit then
				self.onBeforeCommit(key, attempt, deepCopy(newVal), self)
			end
			if (self._versions[key] or 0) == baseVersion then
				if self._budget > 0 and self._budget < math.huge then
					self._budget -= 1
				end
				self._versions[key] = baseVersion + 1
				self._data[key] = deepCopy(newVal)
				if self.onAfterUpdate then
					self.onAfterUpdate(key, deepCopy(newVal), self)
				end
				return deepCopy(newVal)
			end
			-- Stored value mutated between read and commit; retry callback with fresh record.
		end
		error("DataStore UpdateAsync contention retry limit exceeded")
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
		self._versions[key] = (self._versions[key] or 0) + 1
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
			updateAttempts = calls.updateAttempts,
			budget = calls.budget,
		}
	end

	return adapter
end

return table.freeze(DataStoreAdapter)
"""


PLAYER_DATA_SERVICE_SRC = r"""-- ServerScriptService/Services/PlayerDataService.luau
-- RC3 v1.9.1 Schema v1 profile store with pluggable DataStoreAdapter (real DataStoreService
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
PlayerDataService.KICK_CORRUPT_DATA = "Your save data could not be verified. Please contact support or rejoin later."
PlayerDataService.KICK_LOCK_CONFLICT = "Your data is currently open in another server. Please rejoin shortly."
PlayerDataService.KICK_LOCK_LOST = "Your session ended because your data was opened elsewhere. Please rejoin."
PlayerDataService.KICK_FUTURE_VERSION = "Your save data is from a newer version of the game. Please rejoin later."
PlayerDataService.KICK_SERVICE_UNAVAILABLE = "Saving service is temporarily unavailable. Please rejoin shortly."
PlayerDataService.STUDIO_SAVING_OFF_NOTICE = "Saving is off in this test session"

local REDACTED_LOG_KEYS = {
	userId = true,
	key = true,
	backupKey = true,
	quarantineKey = true,
	jobId = true,
	holderJobId = true,
	serverJobId = true,
	token = true,
	sessionToken = true,
	lockToken = true,
}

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

local function shallowCopy(t)
	local out = {}
	if type(t) == "table" then
		for k, v in next, t do
			out[k] = v
		end
	end
	return out
end

local function isFiniteNumber(v)
	return type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge
end

local function isNonNegInt(v)
	return isFiniteNumber(v) and v >= 0 and math.floor(v) == v
end

local function isPosInt(v)
	return isFiniteNumber(v) and v >= 1 and math.floor(v) == v
end

local function isNonNegWholeValue(v)
	if isNonNegInt(v) then
		return true
	end
	if type(v) == "string" then
		return v:match("^%d+$") ~= nil
	end
	return false
end

local function isPosWholeValue(v)
	if isPosInt(v) then
		return true
	end
	if type(v) == "string" then
		local clean = v:match("^%d+$")
		if clean then
			local n = tonumber(clean)
			return n ~= nil and n >= 1
		end
	end
	return false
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
		if not isFiniteNumber(val) then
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
	if isNonNegInt(raw) then
		return raw
	elseif type(raw) == "string" then
		local clean = raw:match("^%s*(%d+)%s*$")
		if clean then
			local n = tonumber(clean)
			if n and isFiniteNumber(n) then
				return math.floor(n)
			end
		end
	end
	return defaultVal
end

local function sanitizeError(raw)
	if raw == nil then
		return "unknown"
	end
	local s = tostring(raw)
	s = s:gsub("[\0-\31]+", " ")
	-- Redact player/backup/quarantine keys, GUIDs, job IDs, and long numeric identifiers.
	s = s:gsub("u_[%w_%-]+", "<key>")
	s = s:gsub("%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x", "<guid>")
	s = s:gsub("[Jj]ob[Ii][Dd]%s*[=:]%s*[%w_%-]+", "job=<redacted>")
	s = s:gsub("https?://%S+", "<url>")
	s = s:gsub("%d%d%d%d%d+", "<id>")
	if #s > 120 then
		s = s:sub(1, 120) .. "..."
	end
	return s
end

local function sanitizeLogFields(fields)
	local clean = {}
	if type(fields) ~= "table" then
		return clean
	end
	for k, v in next, fields do
		local ks = tostring(k)
		if not REDACTED_LOG_KEYS[ks] then
			if ks == "reason" or ks == "err" or ks == "error" then
				clean[ks] = sanitizeError(v)
			else
				clean[ks] = v
			end
		end
	end
	return clean
end

local function formatLogFields(event, fields)
	local safe = sanitizeLogFields(fields)
	local parts = { "event=" .. tostring(event) }
	local keys = {}
	for k in next, safe do
		keys[#keys + 1] = tostring(k)
	end
	table.sort(keys)
	for _, k in ipairs(keys) do
		local v = safe[k]
		if v ~= nil then
			parts[#parts + 1] = k .. "=" .. tostring(v)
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

-- Inspect ALL version fields consistently (record.v, record.meta.schemaVersion, record.schemaVersion).
local function detectSchemaVersion(record)
	if type(record) ~= "table" then
		return nil, "CORRUPT_DATA"
	end
	if record.meta ~= nil and type(record.meta) ~= "table" then
		return nil, "CORRUPT_DATA"
	end
	local candidates = {}
	if record.v ~= nil then
		if not isNonNegInt(record.v) then
			return nil, "CORRUPT_VERSION"
		end
		candidates[#candidates + 1] = record.v
	end
	if type(record.meta) == "table" and record.meta.schemaVersion ~= nil then
		if not isNonNegInt(record.meta.schemaVersion) then
			return nil, "CORRUPT_VERSION"
		end
		candidates[#candidates + 1] = record.meta.schemaVersion
	end
	if record.schemaVersion ~= nil then
		if not isNonNegInt(record.schemaVersion) then
			return nil, "CORRUPT_VERSION"
		end
		candidates[#candidates + 1] = record.schemaVersion
	end
	if #candidates == 0 then
		return 0, nil
	end
	local first = candidates[1]
	for i = 2, #candidates do
		if candidates[i] ~= first then
			return nil, "VERSION_MISMATCH"
		end
	end
	return first, nil
end

local function extractSessionLock(record)
	if type(record) ~= "table" then
		return nil
	end
	if type(record.meta) == "table" and record.meta.sessionLock ~= nil then
		return record.meta.sessionLock
	end
	if record.lock ~= nil then
		return record.lock
	end
	return nil
end

local function validateSessionLockField(lock)
	if lock == nil then
		return true
	end
	if type(lock) ~= "table" then
		return false, "lock_type"
	end
	if lock.jobId ~= nil and type(lock.jobId) ~= "string" then
		return false, "lock_jobId"
	end
	if lock.token ~= nil and type(lock.token) ~= "string" then
		return false, "lock_token"
	end
	if lock.gen ~= nil and not isNonNegInt(lock.gen) then
		return false, "lock_gen"
	end
	if lock.acquiredAt ~= nil and not isFiniteNumber(lock.acquiredAt) then
		return false, "lock_acquiredAt"
	end
	if lock.expiresAt ~= nil and not isFiniteNumber(lock.expiresAt) then
		return false, "lock_expiresAt"
	end
	return true
end

local function validateV0Record(record)
	if type(record) ~= "table" then
		return false, "root_type"
	end
	if record.balance ~= nil and not isNonNegWholeValue(record.balance) then
		return false, "v0_balance"
	end
	if record.tickets ~= nil and not isNonNegWholeValue(record.tickets) then
		return false, "v0_tickets"
	end
	if record.fraction ~= nil and (not isNonNegInt(record.fraction) or record.fraction >= PlayerDataService.FRACTION_SCALE) then
		return false, "v0_fraction"
	end
	if record.rebirthCount ~= nil and not isNonNegWholeValue(record.rebirthCount) then
		return false, "v0_rebirthCount"
	end
	if record.wallet ~= nil and type(record.wallet) ~= "table" then
		return false, "v0_wallet"
	end
	if record.rebirth ~= nil and type(record.rebirth) ~= "table" then
		return false, "v0_rebirth"
	end
	if record.upgrades ~= nil and type(record.upgrades) ~= "table" then
		return false, "v0_upgrades"
	end
	if record.q3 ~= nil and type(record.q3) ~= "table" then
		return false, "v0_q3"
	end
	if record.inventory ~= nil and type(record.inventory) ~= "table" then
		return false, "v0_inventory"
	end
	if record.equipped ~= nil and type(record.equipped) ~= "table" then
		return false, "v0_equipped"
	end
	if record.settings ~= nil and type(record.settings) ~= "table" then
		return false, "v0_settings"
	end
	local okLock, lockErr = validateSessionLockField(extractSessionLock(record))
	if not okLock then
		return false, lockErr
	end
	return true
end

local function validateV1Record(record, expectedVersion)
	if type(record) ~= "table" then
		return false, "root_type"
	end
	local ver, verErr = detectSchemaVersion(record)
	if verErr or ver ~= expectedVersion then
		return false, verErr or "version_mismatch"
	end
	if record.v ~= expectedVersion then
		return false, "missing_v"
	end
	if type(record.meta) ~= "table" or record.meta.schemaVersion ~= expectedVersion then
		return false, "missing_meta_version"
	end
	if record.meta.savedAt ~= nil and not isFiniteNumber(record.meta.savedAt) then
		return false, "meta_savedAt"
	end
	local okLock, lockErr = validateSessionLockField(record.meta.sessionLock)
	if not okLock then
		return false, lockErr
	end
	if record.saveSeq ~= nil and not isNonNegInt(record.saveSeq) then
		return false, "saveSeq"
	end
	if record.updatedAt ~= nil and not isFiniteNumber(record.updatedAt) then
		return false, "updatedAt"
	end

	-- wallet
	if type(record.wallet) ~= "table" then
		return false, "wallet_type"
	end
	if not isNonNegWholeValue(record.wallet.balance) then
		return false, "wallet_balance"
	end
	if not isNonNegWholeValue(record.wallet.tickets) then
		return false, "wallet_tickets"
	end
	if not isNonNegInt(record.wallet.fraction) or record.wallet.fraction >= PlayerDataService.FRACTION_SCALE then
		return false, "wallet_fraction"
	end

	-- rebirth
	if type(record.rebirth) ~= "table" or not isNonNegWholeValue(record.rebirth.count) then
		return false, "rebirth"
	end

	-- upgrades
	if type(record.upgrades) ~= "table" then
		return false, "upgrades_type"
	end
	for k, v in next, record.upgrades do
		if type(k) ~= "string" or not isNonNegInt(v) then
			return false, "upgrade_entry"
		end
	end

	-- q3
	if type(record.q3) ~= "table" then
		return false, "q3_type"
	end
	if type(record.q3.qualified) ~= "boolean" then
		return false, "q3_qualified"
	end
	if not isArray(record.q3.discoveries) then
		return false, "q3_discoveries"
	end
	if not isArray(record.q3.rarities) then
		return false, "q3_rarities"
	end
	if not isNonNegWholeValue(record.q3.charges) then
		return false, "q3_charges"
	end

	-- inventory
	if type(record.inventory) ~= "table" then
		return false, "inventory_type"
	end
	for k, row in next, record.inventory do
		if (type(k) ~= "string" or k == "") and type(k) ~= "number" then
			return false, "inventory_key"
		end
		if type(row) ~= "table" then
			return false, "inventory_row"
		end
		local q = row.q ~= nil and row.q or row.quantity
		if not isPosWholeValue(q) then
			return false, "inventory_qty"
		end
		if row.l ~= nil and type(row.l) ~= "boolean" then
			return false, "inventory_locked"
		end
		if row.locked ~= nil and type(row.locked) ~= "boolean" then
			return false, "inventory_locked"
		end
		if row.e ~= nil and type(row.e) ~= "boolean" then
			return false, "inventory_equipped"
		end
		if row.equipped ~= nil and type(row.equipped) ~= "boolean" then
			return false, "inventory_equipped"
		end
		local rec = row.r ~= nil and row.r or row.recent
		if rec ~= nil and not isNonNegWholeValue(rec) then
			return false, "inventory_recent"
		end
	end

	-- equipped
	if not isArray(record.equipped) then
		return false, "equipped_type"
	end
	for _, assetId in ipairs(record.equipped) do
		if type(assetId) ~= "string" then
			return false, "equipped_entry"
		end
	end

	-- settings
	if type(record.settings) ~= "table" then
		return false, "settings_type"
	end

	-- stats (optional)
	if record.stats ~= nil then
		if type(record.stats) ~= "table" then
			return false, "stats_type"
		end
		for _, field in ipairs({ "totalClicks", "totalOpens", "totalSales", "receiptCounter" }) do
			if record.stats[field] ~= nil and not isNonNegWholeValue(record.stats[field]) then
				return false, "stats_" .. field
			end
		end
		if record.stats.lastReceipt ~= nil and type(record.stats.lastReceipt) ~= "table" then
			return false, "stats_lastReceipt"
		end
	end

	-- processedRequestIds / receiptLedger (optional)
	if record.processedRequestIds ~= nil and type(record.processedRequestIds) ~= "table" then
		return false, "processedRequestIds_type"
	end
	if record.receiptLedger ~= nil and type(record.receiptLedger) ~= "table" then
		return false, "receiptLedger_type"
	end

	return true
end

local function builtInMigration0To1(data)
	local out = deepCopy(data)
	local w = type(out.wallet) == "table" and out.wallet or {}
	local balance = w.balance
	if balance == nil then balance = out.balance ~= nil and out.balance or 10000 end
	local tickets = w.tickets
	if tickets == nil then tickets = out.tickets ~= nil and out.tickets or 0 end
	local fraction = w.fraction
	if fraction == nil then fraction = out.fraction ~= nil and out.fraction or 0 end

	local r = type(out.rebirth) == "table" and out.rebirth or {}
	local rebirthCount = r.count
	if rebirthCount == nil then rebirthCount = out.rebirthCount ~= nil and out.rebirthCount or 0 end

	local up = type(out.upgrades) == "table" and deepCopy(out.upgrades) or {}
	if up.click == nil then up.click = 0 end
	if up.luck == nil then up.luck = 0 end
	if up.speed == nil then up.speed = 0 end
	if up.slots == nil then up.slots = 0 end
	if up.multi == nil then up.multi = 1 end

	local q3 = type(out.q3) == "table" and deepCopy(out.q3) or {}
	if q3.qualified == nil then q3.qualified = false end
	if type(q3.discoveries) ~= "table" then q3.discoveries = {} end
	if type(q3.rarities) ~= "table" then q3.rarities = {} end
	if q3.charges == nil then q3.charges = 0 end

	local inv = type(out.inventory) == "table" and deepCopy(out.inventory) or {}
	local equipped = type(out.equipped) == "table" and deepCopy(out.equipped) or {}
	local settings = type(out.settings) == "table" and deepCopy(out.settings) or {}

	local reqs = type(out.processedRequestIds) == "table" and deepCopy(out.processedRequestIds)
		or (type(out.recentRequests) == "table" and deepCopy(out.recentRequests) or {})
	local receipts = type(out.receiptLedger) == "table" and deepCopy(out.receiptLedger) or {}
	local stats = type(out.stats) == "table" and deepCopy(out.stats) or {
		totalClicks = 0,
		totalOpens = 0,
		totalSales = 0,
		receiptCounter = 0,
		lastReceipt = nil,
	}

	out.v = 1
	out.schemaVersion = nil
	out.meta = shallowCopy(type(out.meta) == "table" and out.meta or {})
	out.meta.schemaVersion = 1
	if out.meta.savedAt == nil then
		out.meta.savedAt = isFiniteNumber(out.updatedAt) and out.updatedAt or 0
	end
	if out.saveSeq == nil then out.saveSeq = 0 end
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
	local isStudio = d.isStudio == true
	local persistenceUnavailable = d.persistenceUnavailable == true
	if (not d.adapter) and (not isStudio) and useDS then
		persistenceUnavailable = true
	end

	local self = setmetatable({
		_profiles = {},
		_loadErrors = {},
		_joinGens = {},
		_activeJoins = {},
		_tokenCounter = 0,
		_Protocol = d.Protocol,
		_Q3Credits = d.Q3Credits,
		_SettingsSchema = d.SettingsSchema,
		_UpgradeCatalog = d.UpgradeCatalog,
		_registry = d.registry,
		_clock = d.clock or os.time,
		_sleep = d.sleep,
		_spawn = d.spawn,
		_random = d.random or math.random,
		_generateGuid = d.generateGuid,
		_onLockLost = d.onLockLost,
		_jsonEncode = d.jsonEncode or fallbackJsonEncode,
		_logger = d.logger or defaultLogger,
		_logs = d.logs,
		_adapter = d.adapter,
		_useDataStore = useDS,
		_dataStoreName = dsName,
		_jobId = (d.jobId ~= nil) and tostring(d.jobId) or "",
		_placeId = (d.placeId ~= nil) and tonumber(d.placeId) or 0,
		_isStudio = isStudio,
		_persistenceUnavailable = persistenceUnavailable,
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

	if persistenceUnavailable then
		self:log("error", "persistence_unavailable", {
			reason = d.persistenceError or "NO_ADAPTER_HOSTED",
		})
	end

	return self
end

function PlayerDataService:keyForUser(userId)
	return PlayerDataService.KEY_PREFIX .. tostring(userId)
end

function PlayerDataService:backupKeyForUser(userId, version)
	return self:keyForUser(userId) .. "_bak_v" .. tostring(version)
end

function PlayerDataService:quarantineKeyForUser(userId, tag)
	return self:keyForUser(userId) .. "_quarantine_" .. tostring(tag)
end

function PlayerDataService:registerMigration(fromVersion, fn)
	assert(type(fromVersion) == "number", "fromVersion must be a number")
	assert(type(fn) == "function", "migration fn must be a function")
	self._migrations[fromVersion] = fn
end

function PlayerDataService:beginJoin(userId)
	local nextGen = (self._joinGens[userId] or 0) + 1
	self._joinGens[userId] = nextGen
	self._activeJoins[userId] = nextGen
	return nextGen
end

function PlayerDataService:cancelJoin(userId, joinGen)
	if joinGen == nil or self._activeJoins[userId] == joinGen then
		self._activeJoins[userId] = nil
	end
end

function PlayerDataService:isJoinActive(userId, joinGen)
	if joinGen == nil then
		return self._activeJoins[userId] ~= nil
	end
	return self._activeJoins[userId] == joinGen
end

function PlayerDataService:log(level, event, fields)
	local safeFields = sanitizeLogFields(fields)
	if self._logs then
		self._logs[#self._logs + 1] = {
			level = level,
			event = event,
			fields = safeFields,
			ts = self._clock(),
		}
	end
	if self._logger then
		self._logger(level, event, safeFields)
	end
end

function PlayerDataService:_newSessionToken()
	self._tokenCounter += 1
	if self._generateGuid then
		local ok, guid = pcall(self._generateGuid)
		if ok and type(guid) == "string" and guid ~= "" then
			return guid
		end
	end
	local r1 = math.floor(self._random() * 0x100000000)
	local r2 = math.floor(self._random() * 0x100000000)
	return string.format("sess-%x-%x-%x-%x", self._clock(), self._tokenCounter, r1, r2)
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
		lockLost = false,
		autosaveStopped = false,
		lockToken = nil,
		lockGen = 0,
		dirty = false,
		dirtyRev = 0,
		lastSavedDirtyRev = 0,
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
	if (profile.stateRev or 0) ~= (profile.lastSavedStateRev or 0) then return true end
	return (profile.dirtyRev or 0) ~= (profile.lastSavedDirtyRev or 0)
end

function PlayerDataService:markDirty(profile)
	if profile then
		profile.dirty = true
		profile.dirtyRev = (profile.dirtyRev or 0) + 1
	end
end

function PlayerDataService:load(userId, opts)
	if not self._isStudio then
		return nil
	end
	local existing = self._profiles[userId]
	if existing then return existing end
	local profile = self:createProfile(userId, opts)
	self._profiles[userId] = profile
	return profile
end

function PlayerDataService:_buildSessionLock(now, lockToken, lockGen)
	return {
		jobId = lockToken,
		token = lockToken,
		gen = lockGen,
		serverJobId = self._jobId,
		placeId = self._placeId,
		acquiredAt = now,
		expiresAt = now + self._lockLeaseSeconds,
	}
end

function PlayerDataService:_isLockedByOther(lock, now, myToken)
	if type(lock) ~= "table" then
		return false
	end
	local expiresAt = tonumber(lock.expiresAt) or 0
	if now >= expiresAt then
		return false
	end
	local otherId = tostring(lock.jobId or "")
	local otherToken = lock.token and tostring(lock.token) or otherId
	if not myToken or myToken == "" then
		return true
	end
	return otherId ~= myToken or otherToken ~= myToken
end

function PlayerDataService:_isOwnedByToken(lock, expectedToken, expectedGen)
	if type(lock) ~= "table" then
		return false
	end
	if type(expectedToken) ~= "string" or expectedToken == "" then
		return false
	end
	if not isPosInt(expectedGen) then
		return false
	end
	return lock.jobId == expectedToken and lock.token == expectedToken and lock.gen == expectedGen
end

function PlayerDataService:_isOwnedBySession(lock, profile)
	if not profile then
		return false
	end
	return self:_isOwnedByToken(lock, profile.lockToken, profile.lockGen)
end

function PlayerDataService:_runMigrationsPure(rawRecord)
	local current = deepCopy(rawRecord)
	local ver, verErr = detectSchemaVersion(current)
	if verErr then
		return nil, verErr
	end
	if ver > self._schemaVersion then
		return nil, "FUTURE_VERSION"
	end
	local steps = 0
	while ver < self._schemaVersion do
		steps += 1
		if steps > 16 then
			return nil, "MIGRATION_LOOP"
		end
		local upgrader = self._migrations[ver]
		if type(upgrader) ~= "function" then
			return nil, "MIGRATION_MISSING"
		end
		local okUp, migrated = pcall(upgrader, deepCopy(current))
		if not okUp or type(migrated) ~= "table" then
			return nil, "MIGRATION_FAILED"
		end
		local nextVer, nextErr = detectSchemaVersion(migrated)
		if nextErr or nextVer == nil or nextVer <= ver then
			return nil, "MIGRATION_FAILED"
		end
		current = migrated
		ver = nextVer
	end
	if ver ~= self._schemaVersion then
		return nil, "FUTURE_VERSION"
	end
	local okValid, validErr = validateV1Record(current, self._schemaVersion)
	if not okValid then
		return nil, "CORRUPT_DATA:" .. tostring(validErr)
	end
	return current, nil
end

function PlayerDataService:_writeBackupIfAbsent(userId, ver, rawRecord)
	local backupKey = self:backupKeyForUser(userId, ver)
	local wrote = false
	local okBak, errBak = pcall(function()
		return self._adapter:updateAsync(backupKey, function(existingBak)
			if existingBak ~= nil then
				return nil -- Preserve existing backup; never overwrite.
			end
			wrote = true
			return deepCopy(rawRecord)
		end)
	end)
	if not okBak then
		self:log("error", "load_migration_backup_fail", {
			schemaVersion = ver,
			reason = errBak,
		})
		return false, "MIGRATION_BACKUP_FAILED"
	end
	self:log("info", "load_migration_backup", {
		schemaVersion = ver,
		created = wrote,
	})
	return true, nil
end

function PlayerDataService:_quarantineCorruptRecord(userId, rawRecord)
	if rawRecord == nil or not self._adapter then
		return
	end
	local qKey = self:quarantineKeyForUser(userId, "v" .. tostring(self._schemaVersion) .. "_" .. tostring(self._clock()))
	local okQ = pcall(function()
		return self._adapter:updateAsync(qKey, function(existing)
			if existing ~= nil then
				return nil -- Never overwrite an existing quarantine snapshot.
			end
			return deepCopy(rawRecord)
		end)
	end)
	if okQ then
		self:log("warn", "load_corrupt_quarantined", { schemaVersion = self._schemaVersion })
	else
		self:log("warn", "load_corrupt_quarantine_fail", { schemaVersion = self._schemaVersion })
	end
end

function PlayerDataService:_releaseOrphanLockAsync(userId, key, lockToken, lockGen)
	if not self._adapter or not lockToken or not isPosInt(lockGen) then
		return false
	end
	local released = false
	local ok = pcall(function()
		return self._adapter:updateAsync(key, function(old)
			if type(old) ~= "table" then
				return nil
			end
			local existingLock = extractSessionLock(old)
			if not self:_isOwnedByToken(existingLock, lockToken, lockGen) then
				return nil -- Positive ownership required; never clear another session's lock.
			end
			local updated = deepCopy(old)
			updated.meta = shallowCopy(type(old.meta) == "table" and old.meta or {})
			updated.meta.sessionLock = nil
			released = true
			return updated
		end)
	end)
	return ok and released
end

function PlayerDataService:deserializeProfile(userId, record, opts)
	local o = opts or {}
	local now = self._clock()
	assert(type(record) == "table", "deserializeProfile requires table record")
	local okValid, validErr = validateV1Record(record, self._schemaVersion)
	assert(okValid, "deserializeProfile invalid record: " .. tostring(validErr))

	local profile = self:createProfile(userId, o)
	profile.v = self._schemaVersion
	profile.updatedAt = isFiniteNumber(record.updatedAt) and record.updatedAt or now
	profile.lastSavedAt = (type(record.meta) == "table" and isFiniteNumber(record.meta.savedAt)) and record.meta.savedAt or profile.updatedAt
	profile.saveSeq = parseWholeDecimal(record.saveSeq, 0)

	local lock = extractSessionLock(record)
	if type(lock) == "table" then
		profile.lockAcquiredAt = isFiniteNumber(lock.acquiredAt) and lock.acquiredAt or now
		profile.lockExpiresAt = isFiniteNumber(lock.expiresAt) and lock.expiresAt or (now + self._lockLeaseSeconds)
		profile.lockToken = lock.token
		profile.lockGen = isPosInt(lock.gen) and lock.gen or 0
	end

	local w = record.wallet
	profile.wallet.balance = parseWholeDecimal(w.balance, 0)
	profile.wallet.tickets = parseWholeDecimal(w.tickets, 0)
	profile.wallet.fraction = math.clamp(parseWholeDecimal(w.fraction, 0), 0, PlayerDataService.FRACTION_SCALE - 1)

	profile.rebirth.count = parseWholeDecimal(record.rebirth.count, 0)

	for k, v in next, record.upgrades do
		profile.upgrades[k] = v
	end

	local q3 = profile.q3
	q3.qualified = record.q3.qualified == true
	q3.discoveries = {}
	q3.discoveryCount = 0
	for _, id in ipairs(record.q3.discoveries) do
		if id ~= nil and not q3.discoveries[id] then
			q3.discoveries[id] = true
			q3.discoveryCount += 1
		end
	end
	q3.rarities = {}
	q3.rarityCount = 0
	for _, rar in ipairs(record.q3.rarities) do
		if rar ~= nil and not q3.rarities[rar] then
			q3.rarities[rar] = true
			q3.rarityCount += 1
		end
	end
	q3.charges = parseWholeDecimal(record.q3.charges, 0)

	profile.inventory = {}
	local maxRecent = 0
	for keyStr, row in next, record.inventory do
		local localId = tonumber(keyStr) or keyStr
		local qty = parseWholeDecimal(row.q ~= nil and row.q or row.quantity, 0)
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
	profile.invRecent = maxRecent

	profile.equipped = {}
	for i, assetId in ipairs(record.equipped) do
		profile.equipped[i] = assetId
	end

	if profile.settingsObj then
		for k, v in next, record.settings do
			-- Auto-Sell intentionally never persists armed across rejoins.
			if k ~= "autoSell" then
				pcall(function()
					profile.settingsObj:set(k, v)
				end)
			end
		end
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
	profile.receiptCounter = parseWholeDecimal(stats.receiptCounter, 0)
	if type(stats.lastReceipt) == "table" then
		profile.lastReceipt = shallowCopy(stats.lastReceipt)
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
	local rawReqs = type(record.processedRequestIds) == "table" and record.processedRequestIds or {}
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
	profile.dirtyRev = 0
	profile.lastSavedDirtyRev = 0
	profile.lastSavedStateRev = profile.stateRev or 0
	profile.nextAutosaveAt = now + self._autosaveInterval + (self._random() * self._autosaveJitter)
	return profile
end

function PlayerDataService:loadAsync(userId, opts)
	local o = opts or {}
	local existing = self._profiles[userId]
	if existing and existing.loaded and not existing.lockLost and not existing.readOnly then
		return existing, nil
	end

	-- Hosted servers MUST fail closed if persistence is unavailable.
	if self._persistenceUnavailable or (not self._adapter and not self._isStudio) then
		self._loadErrors[userId] = {
			code = "SERVICE_UNAVAILABLE",
			message = PlayerDataService.KICK_SERVICE_UNAVAILABLE,
			at = self._clock(),
		}
		self:log("error", "load_fail", { reason = "SERVICE_UNAVAILABLE" })
		return nil, { code = "SERVICE_UNAVAILABLE", message = PlayerDataService.KICK_SERVICE_UNAVAILABLE }
	end

	if not self._adapter then
		-- Studio-only in-memory fallback when no adapter was supplied.
		return self:load(userId, o), nil
	end

	local joinGen = o.joinGen or self:beginJoin(userId)
	local function hasDeparted()
		if not self:isJoinActive(userId, joinGen) then
			return true
		end
		if type(o.isPlayerStillPresent) == "function" and o.isPlayerStillPresent() == false then
			return true
		end
		return false
	end

	local key = self:keyForUser(userId)
	local loadToken = self:_newSessionToken()
	local lastReason = "LOAD_FAILED"
	local lastMessage = PlayerDataService.KICK_LOAD_FAILED
	local loadedRecord = nil
	local acquiredLockGen = 0
	local isNewPlayer = false
	local backupDone = {}

	local maxLoops = self._loadMaxAttempts + 4 -- room for backup-then-migrate phase
	local conflictAttempts = 0

	for loopIdx = 1, maxLoops do
		if hasDeparted() then
			self:log("warn", "load_cancelled_departed", {})
			return nil, { code = "PLAYER_LEFT", message = "Player left during load." }
		end

		local now = self._clock()
		local abortReason = nil
		local tookOverExpired = false
		local sawNew = false
		local sawMigrated = false
		local rawForBackup = nil
		local rawForBackupVer = nil
		local rawForQuarantine = nil
		local attemptLockGen = 0

		local ok, result = pcall(function()
			return self._adapter:updateAsync(key, function(old)
				-- Reset per-invocation flags so UpdateAsync retries are clean and idempotent.
				abortReason = nil
				tookOverExpired = false
				sawNew = false
				sawMigrated = false
				rawForBackup = nil
				rawForBackupVer = nil
				rawForQuarantine = nil
				attemptLockGen = 0

				if old == nil then
					sawNew = true
					attemptLockGen = 1
					local fresh = self:serializeForSave(self:createProfile(userId, o), {
						now = now,
						saveSeq = 1,
						sessionLock = self:_buildSessionLock(now, loadToken, attemptLockGen),
					})
					return fresh
				end

				if type(old) ~= "table" then
					abortReason = "CORRUPT_DATA"
					rawForQuarantine = old
					return nil
				end

				local oldV, verErr = detectSchemaVersion(old)
				if verErr then
					abortReason = "CORRUPT_DATA"
					rawForQuarantine = deepCopy(old)
					return nil
				end

				if oldV > self._schemaVersion then
					abortReason = "FUTURE_VERSION"
					return nil
				end

				-- Check live session lock BEFORE doing any mutation or migration.
				local existingLock = extractSessionLock(old)
				local okLockField = validateSessionLockField(existingLock)
				if not okLockField then
					abortReason = "CORRUPT_DATA"
					rawForQuarantine = deepCopy(old)
					return nil
				end
				if self:_isLockedByOther(existingLock, now, loadToken) then
					abortReason = "LOCK_CONFLICT"
					return nil
				end

				local prevGen = (type(existingLock) == "table" and isNonNegInt(existingLock.gen)) and existingLock.gen or 0
				if type(existingLock) == "table" and self:_isLockedByOther(existingLock, now - (self._lockLeaseSeconds + 1), loadToken) then
					-- Previously held by another session whose lease is now expired.
					if now >= (tonumber(existingLock.expiresAt) or 0) then
						tookOverExpired = true
					end
				end

				if oldV < self._schemaVersion then
					local okV0 = validateV0Record(old)
					if not okV0 then
						abortReason = "CORRUPT_DATA"
						rawForQuarantine = deepCopy(old)
						return nil
					end
					if type(self._migrations[oldV]) ~= "function" then
						abortReason = "MIGRATION_MISSING"
						return nil
					end
					if not backupDone[oldV] then
						-- Phase 1: zero-write read so backup can be written outside callback.
						rawForBackup = deepCopy(old)
						rawForBackupVer = oldV
						abortReason = "BACKUP_REQUIRED"
						return nil
					end
					-- Phase 3: migrate purely & idempotently from the CURRENT record inside UpdateAsync.
					local migrated, migErr = self:_runMigrationsPure(old)
					if not migrated then
						abortReason = migErr or "MIGRATION_FAILED"
						if abortReason:sub(1, 12) == "CORRUPT_DATA" then
							rawForQuarantine = deepCopy(old)
						end
						return nil
					end
					sawMigrated = true
					attemptLockGen = prevGen + 1
					migrated.v = self._schemaVersion
					migrated.meta = shallowCopy(type(migrated.meta) == "table" and migrated.meta or {})
					migrated.meta.schemaVersion = self._schemaVersion
					migrated.meta.savedAt = now
					migrated.meta.sessionLock = self:_buildSessionLock(now, loadToken, attemptLockGen)
					return migrated
				end

				-- Validate current schema record strictly BEFORE claiming lock or writing.
				local okV1 = validateV1Record(old, self._schemaVersion)
				if not okV1 then
					abortReason = "CORRUPT_DATA"
					rawForQuarantine = deepCopy(old)
					return nil
				end

				attemptLockGen = prevGen + 1
				local updated = deepCopy(old)
				updated.v = self._schemaVersion
				updated.meta = shallowCopy(type(old.meta) == "table" and old.meta or {})
				updated.meta.schemaVersion = self._schemaVersion
				updated.meta.savedAt = now
				updated.meta.sessionLock = self:_buildSessionLock(now, loadToken, attemptLockGen)
				return updated
			end)
		end)

		if ok and abortReason == "BACKUP_REQUIRED" and rawForBackup ~= nil then
			local bakOk, bakErr = self:_writeBackupIfAbsent(userId, rawForBackupVer, rawForBackup)
			if not bakOk then
				lastReason = bakErr or "MIGRATION_BACKUP_FAILED"
				lastMessage = PlayerDataService.KICK_LOAD_FAILED
				break
			end
			backupDone[rawForBackupVer] = true
			-- Immediately re-enter loop for atomic Phase 3 migration + lock acquisition.
		elseif ok and result ~= nil and abortReason == nil then
			loadedRecord = result
			acquiredLockGen = attemptLockGen
			isNewPlayer = sawNew
			if sawMigrated then
				self:log("info", "load_migrated", { schemaVersion = self._schemaVersion })
			end
			if tookOverExpired then
				self:log("warn", "load_lock_takeover", { attempt = loopIdx })
			end
			break
		elseif ok and abortReason == "FUTURE_VERSION" then
			lastReason = "FUTURE_VERSION"
			lastMessage = PlayerDataService.KICK_FUTURE_VERSION
			self:log("error", "load_future_version", { attempt = loopIdx })
			break
		elseif ok and (abortReason == "CORRUPT_DATA" or (type(abortReason) == "string" and abortReason:sub(1, 12) == "CORRUPT_DATA")) then
			lastReason = "CORRUPT_DATA"
			lastMessage = PlayerDataService.KICK_CORRUPT_DATA
			self:_quarantineCorruptRecord(userId, rawForQuarantine)
			self:log("error", "load_corrupt", { reason = "CORRUPT_DATA", attempt = loopIdx })
			break
		elseif ok and (abortReason == "MIGRATION_MISSING" or abortReason == "MIGRATION_FAILED") then
			lastReason = abortReason
			lastMessage = PlayerDataService.KICK_LOAD_FAILED
			self:log("error", "load_fail", { reason = abortReason, attempt = loopIdx })
			break
		elseif ok and abortReason == "LOCK_CONFLICT" then
			conflictAttempts += 1
			lastReason = "LOCK_CONFLICT"
			lastMessage = PlayerDataService.KICK_LOCK_CONFLICT
			self:log("warn", "load_lock_conflict", { attempt = conflictAttempts })
			if conflictAttempts >= self._loadMaxAttempts then
				break
			end
			self:_wait(self:_backoffDelay(self._loadBackoffBase, conflictAttempts))
		else
			conflictAttempts += 1
			lastReason = "DATASTORE_ERROR"
			lastMessage = PlayerDataService.KICK_LOAD_FAILED
			self:log("warn", "load_retry", {
				attempt = conflictAttempts,
				reason = result,
			})
			if conflictAttempts >= self._loadMaxAttempts then
				break
			end
			self:_wait(self:_backoffDelay(self._loadBackoffBase, conflictAttempts))
		end
	end

	if not loadedRecord then
		-- Fail closed: NEVER create or reset player data on load failure.
		self._loadErrors[userId] = {
			code = lastReason,
			message = lastMessage,
			at = self._clock(),
		}
		self:log("error", "load_fail", { reason = lastReason })
		return nil, { code = lastReason, message = lastMessage }
	end

	-- P2: if the player departed while UpdateAsync was yielding, discard and release lock.
	if hasDeparted() then
		self:_releaseOrphanLockAsync(userId, key, loadToken, acquiredLockGen)
		self:log("warn", "load_discarded_departed", {})
		return nil, { code = "PLAYER_LEFT", message = "Player left during load." }
	end

	self._loadErrors[userId] = nil
	local profile = self:deserializeProfile(userId, loadedRecord, o)
	profile.lockToken = loadToken
	profile.lockGen = acquiredLockGen
	profile.joinGen = joinGen

	if hasDeparted() then
		self:_releaseOrphanLockAsync(userId, key, loadToken, acquiredLockGen)
		self:log("warn", "load_discarded_departed", {})
		return nil, { code = "PLAYER_LEFT", message = "Player left during load." }
	end

	self._profiles[userId] = profile
	self:log("info", isNewPlayer and "load_new" or "load_ok", {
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

function PlayerDataService:_markLockLost(userId, profile)
	profile.lockLost = true
	profile.readOnly = true
	profile.autosaveStopped = true
	profile.lockExpiresAt = 0
	self:log("error", "save_lock_lost", {})
	if self._onLockLost then
		pcall(self._onLockLost, userId, PlayerDataService.KICK_LOCK_LOST)
	end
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
		bytes = byteLen,
		compactBytes = compactLen,
		limit = self._saveMaxBytes,
	})
	if compactLen <= self._saveMaxBytes then
		return compactPayload, compactLen, true, nil
	end
	self:log("error", "save_size_exceeded", {
		bytes = compactLen,
		limit = self._saveMaxBytes,
	})
	return nil, compactLen, true, "SIZE_EXCEEDED"
end

function PlayerDataService:saveAsync(userId, opts)
	local o = opts or {}
	local profile = self._profiles[userId]
	if not profile or not profile.loaded or profile.loadFailed then
		self:log("warn", "save_skipped_unloaded", {})
		return false, "NOT_LOADED"
	end
	if profile.lockLost or profile.readOnly then
		return false, "LOCK_LOST"
	end
	if not self._adapter then
		if not self._isStudio then
			return false, "SERVICE_UNAVAILABLE"
		end
		profile.dirty = false
		profile.lastSavedStateRev = profile.stateRev or 0
		profile.lastSavedDirtyRev = profile.dirtyRev or 0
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
				budget = budget,
				minBudget = self._minAutosaveBudget,
			})
			return false, "BUDGET_DEFERRED"
		end
	end

	local key = self:keyForUser(userId)
	local nextSeq = (profile.saveSeq or 0) + 1
	local nextLock = nil
	if not releaseLock then
		nextLock = {
			jobId = profile.lockToken,
			token = profile.lockToken,
			gen = profile.lockGen,
			serverJobId = self._jobId,
			placeId = self._placeId,
			acquiredAt = now,
			expiresAt = now + self._lockLeaseSeconds,
		}
	end

	-- Capture revision at serialization time so concurrent mutations are never lost.
	local serializedStateRev = profile.stateRev or 0
	local serializedDirtyRev = profile.dirtyRev or 0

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
				lockLost = false
				-- POSITIVE ownership required: absent, corrupt, or different token/gen => cancel!
				if type(old) ~= "table" then
					lockLost = true
					return nil
				end
				local existingLock = extractSessionLock(old)
				if not self:_isOwnedBySession(existingLock, profile) then
					lockLost = true
					return nil
				end
				return deepCopy(payload)
			end)
		end)

		if ok and lockLost then
			self:_markLockLost(userId, profile)
			return false, "LOCK_LOST"
		elseif ok and res ~= nil then
			profile.saveSeq = nextSeq
			profile.lastSavedStateRev = serializedStateRev
			profile.lastSavedDirtyRev = serializedDirtyRev
			if (profile.stateRev or 0) == serializedStateRev and (profile.dirtyRev or 0) == serializedDirtyRev then
				profile.dirty = false
			else
				profile.dirty = true
				-- Ensure autosave picks up mutations made during this yielding save immediately.
				profile.nextAutosaveAt = now
				self:log("info", "save_dirty_during_save", { saveSeq = nextSeq })
			end
			profile.lastSavedAt = now
			profile.updatedAt = now
			if not releaseLock then
				profile.lockAcquiredAt = now
				profile.lockExpiresAt = now + self._lockLeaseSeconds
			else
				profile.lockExpiresAt = 0
			end
			self:log("info", "save_ok", {
				saveSeq = nextSeq,
				bytes = byteLen,
				releaseLock = releaseLock,
			})
			return true, "OK"
		else
			lastReason = sanitizeError(res)
			self:log("warn", "save_retry", {
				attempt = attempt,
				reason = lastReason,
			})
			if attempt < self._saveMaxAttempts then
				self:_wait(self:_backoffDelay(self._saveBackoffBase, attempt))
			end
		end
	end

	self:log("error", "save_fail", { reason = lastReason })
	return false, lastReason
end

function PlayerDataService:unloadAndSaveAsync(userId, opts)
	local profile = self._profiles[userId]
	local ok, reason = false, "NOT_LOADED"
	if profile and profile.loaded and not profile.loadFailed and not profile.lockLost and not profile.readOnly then
		ok, reason = self:saveAsync(userId, {
			releaseLock = true,
			force = true,
			isAutosave = false,
		})
	elseif profile and (profile.lockLost or profile.readOnly) then
		ok, reason = false, "LOCK_LOST"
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
		if profile and profile.loaded and not profile.loadFailed and not profile.lockLost and not profile.autosaveStopped and not profile.readOnly and t >= (profile.nextAutosaveAt or 0) then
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
		if profile and profile.loaded and not profile.loadFailed and not profile.lockLost and not profile.readOnly then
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
	self:markDirty(profile)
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
	if #profile.recentRequests > limit then
		local evicted = table.remove(profile.recentRequests, 1)
		if evicted then
			profile.recentById[evicted.id] = nil
		end
	end
	self:markDirty(profile)
end

function PlayerDataService:serializeForSave(profile, opts)
	local o = opts or {}
	local now = o.now or self._clock()
	local saveSeq = o.saveSeq or profile.saveSeq or 0
	local lock = o.sessionLock
	if lock == nil and o.includeLock == true and profile.lockToken then
		lock = {
			jobId = profile.lockToken,
			token = profile.lockToken,
			gen = profile.lockGen,
			serverJobId = self._jobId,
			placeId = self._placeId,
			acquiredAt = profile.lockAcquiredAt or now,
			expiresAt = profile.lockExpiresAt,
		}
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
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def replace_exact(src, old, new, label, count=1):
    actual = src.count(old)
    assert actual == count, f"[{label}] expected {count} match(es), got {actual}"
    return src.replace(old, new)


def replace_script_cdata(xml_text, name_marker, patch_fn, label):
    needle = f'<string name="Name">{name_marker}</string>'
    idx = xml_text.find(needle)
    assert idx != -1, f"Script Name marker not found: {name_marker}"
    assert xml_text.find(needle, idx + 1) == -1, f"Multiple Script Name markers: {name_marker}"

    props_start = xml_text.rfind('<Properties>', 0, idx)
    props_end = xml_text.find('</Properties>', idx)
    assert props_start != -1 and props_end != -1, f"Properties block not found for {name_marker}"

    marker = '<ProtectedString name="Source"><![CDATA['
    src_start = xml_text.find(marker, props_start, props_end)
    assert src_start != -1, f"CDATA start not found inside Properties for {name_marker}"
    content_start = src_start + len(marker)
    content_end = xml_text.find(']]></ProtectedString>', content_start, props_end)
    assert content_end != -1, f"CDATA end not found inside Properties for {name_marker}"

    old_src = xml_text[content_start:content_end]
    new_src = patch_fn(old_src)
    assert "]]>" not in new_src, f"CDATA terminator present in patched {label}"
    return (
        xml_text[:content_start] + new_src + xml_text[content_end:],
        len(old_src),
        len(new_src),
    )


def extract_sources(rbxlx_path, out_path):
    tree = ET.parse(rbxlx_path)
    root = tree.getroot()
    modules = {}

    def walk(elem, path_parts):
        cls = elem.attrib.get("class")
        props = elem.find("Properties")
        name = None
        source = None
        if props is not None:
            for ch in props:
                if ch.attrib.get("name") == "Name":
                    name = ch.text
                elif ch.attrib.get("name") == "Source":
                    source = ch.text or ""
        cur_parts = path_parts + ([name] if name else [])
        if cls in ("ModuleScript", "Script", "LocalScript") and name:
            key = "/".join(cur_parts)
            modules[key] = source or ""
        for child in elem:
            if child.tag == "Item":
                walk(child, cur_parts)

    for top in root:
        if top.tag == "Item":
            walk(top, [])

    with open(out_path, "w", encoding="utf-8") as f:
        f.write("-- Auto-generated from Studio Test Build/Case Clicker - Final.rbxlx\n")
        f.write("-- Do not hand-edit. Regenerate via Evidence/build_rc3_v191.py\n")
        f.write("return {\n")
        for key in sorted(modules.keys()):
            src = modules[key]
            eqs = "=" * 2
            while f"]{eqs}]" in src or f"[{eqs}[" in src:
                eqs += "="
            f.write(f'\t["{key}"] = [{eqs}[\n{src}\n]{eqs}],\n')
        f.write("}\n")
    return len(modules)


def patch_bootstrap(src):
    src = replace_exact(
        src,
        (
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
            '})'
        ),
        (
            'local okHS, HttpService = pcall(function() return game:GetService("HttpService") end)\n'
            'local jsonEncode = (okHS and HttpService) and function(v) return HttpService:JSONEncode(v) end or nil\n'
            'local generateGuid = (okHS and HttpService) and function() return HttpService:GenerateGUID(false) end or nil\n'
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
            'local persistenceUnavailable = false\n'
            'local persistenceError = nil\n'
            'if useDataStore then\n'
            '\tlocal okDSS, DataStoreService = pcall(function() return game:GetService("DataStoreService") end)\n'
            '\tif okDSS and DataStoreService then\n'
            '\t\tif isStudio then\n'
            '\t\t\tlocal okStore, probeStore = pcall(function() return DataStoreService:GetDataStore(dataStoreName) end)\n'
            '\t\t\tlocal okProbe = okStore and probeStore and pcall(function() return probeStore:GetAsync("__cc_api_probe__") end)\n'
            '\t\t\tif okProbe then\n'
            '\t\t\t\tlocal okAd, ad = pcall(function()\n'
            '\t\t\t\t\treturn DataStoreAdapter.newReal({\n'
            '\t\t\t\t\t\tdataStoreService = DataStoreService,\n'
            '\t\t\t\t\t\tstoreName = dataStoreName,\n'
            '\t\t\t\t\t\tstore = probeStore,\n'
            '\t\t\t\t\t})\n'
            '\t\t\t\tend)\n'
            '\t\t\t\tif okAd and ad then\n'
            '\t\t\t\t\tstoreAdapter = ad\n'
            '\t\t\t\telse\n'
            '\t\t\t\t\tstoreAdapter = DataStoreAdapter.newMemory({ storeName = "CC_Studio_Memory_v1" })\n'
            '\t\t\t\t\tsavingOffNotice = PlayerDataService.STUDIO_SAVING_OFF_NOTICE\n'
            '\t\t\t\tend\n'
            '\t\t\telse\n'
            '\t\t\t\tstoreAdapter = DataStoreAdapter.newMemory({ storeName = "CC_Studio_Memory_v1" })\n'
            '\t\t\t\tsavingOffNotice = PlayerDataService.STUDIO_SAVING_OFF_NOTICE\n'
            '\t\t\tend\n'
            '\t\telse\n'
            '\t\t\tlocal okAd, ad = pcall(function()\n'
            '\t\t\t\treturn DataStoreAdapter.newReal({\n'
            '\t\t\t\t\tdataStoreService = DataStoreService,\n'
            '\t\t\t\t\tstoreName = dataStoreName,\n'
            '\t\t\t\t})\n'
            '\t\t\tend)\n'
            '\t\t\tif okAd and ad then\n'
            '\t\t\t\tstoreAdapter = ad\n'
            '\t\t\telse\n'
            '\t\t\t\t-- Fail closed on hosted servers; never fall back to unsaved memory.\n'
            '\t\t\t\tpersistenceUnavailable = true\n'
            '\t\t\t\tpersistenceError = "ADAPTER_INIT_FAILED"\n'
            '\t\t\tend\n'
            '\t\tend\n'
            '\telseif isStudio then\n'
            '\t\tstoreAdapter = DataStoreAdapter.newMemory({ storeName = "CC_Studio_Memory_v1" })\n'
            '\t\tsavingOffNotice = PlayerDataService.STUDIO_SAVING_OFF_NOTICE\n'
            '\telse\n'
            '\t\tpersistenceUnavailable = true\n'
            '\t\tpersistenceError = "DATASTORE_SERVICE_UNAVAILABLE"\n'
            '\tend\n'
            'elseif isStudio then\n'
            '\tstoreAdapter = DataStoreAdapter.newMemory({ storeName = "CC_Studio_Memory_v1" })\n'
            '\tsavingOffNotice = PlayerDataService.STUDIO_SAVING_OFF_NOTICE\n'
            'else\n'
            '\t-- Hosted servers cannot run with saving disabled.\n'
            '\tpersistenceUnavailable = true\n'
            '\tpersistenceError = "DATASTORE_DISABLED_HOSTED"\n'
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
            '\tgenerateGuid = generateGuid,\n'
            '\tonLockLost = function(uid, msg)\n'
            '\t\tlocal okP, plr = pcall(function() return Players:GetPlayerByUserId(uid) end)\n'
            '\t\tif okP and plr then\n'
            '\t\t\tpcall(function() plr:Kick(msg) end)\n'
            '\t\tend\n'
            '\tend,\n'
            '\tjobId = jobId,\n'
            '\tplaceId = placeId,\n'
            '\tisStudio = isStudio,\n'
            '\tpersistenceUnavailable = persistenceUnavailable,\n'
            '\tpersistenceError = persistenceError,\n'
            '\tsavingOffNotice = savingOffNotice,\n'
            '\tsleep = task.wait,\n'
            '\tspawn = task.spawn,\n'
            '\thighestUnit = registry.highestUnit,\n'
            '})'
        ),
        "Bootstrap.init_persistence_fail_closed",
    )
    src = replace_exact(
        src,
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
            'end'
        ),
        (
            'local function onPlayerAdded(player)\n'
            '\tlocal uid = player.UserId\n'
            '\tlocal joinGen = playerData:beginJoin(uid)\n'
            '\tlocal skipOwned = entitlements:hasSkipPass(uid)\n'
            '\tlocal profile, loadErr = playerData:loadAsync(uid, {\n'
            '\t\tskipOwned = skipOwned,\n'
            '\t\tjoinGen = joinGen,\n'
            '\t\tisPlayerStillPresent = function()\n'
            '\t\t\treturn player.Parent == Players\n'
            '\t\tend,\n'
            '\t})\n'
            '\tif not profile then\n'
            '\t\tif loadErr and loadErr.code == "PLAYER_LEFT" then\n'
            '\t\t\treturn\n'
            '\t\tend\n'
            '\t\tlocal msg = (loadErr and loadErr.message) or PlayerDataService.KICK_LOAD_FAILED\n'
            '\t\tpcall(function() player:Kick(msg) end)\n'
            '\t\treturn\n'
            '\tend\n'
            '\tif not playerData:isJoinActive(uid, joinGen) or player.Parent ~= Players then\n'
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
            '\tplayerData:cancelJoin(uid)\n'
            '\tpendingClicks[uid] = nil\n'
            '\tlastClickPushAt[uid] = nil\n'
            '\tlastClickErrAt[uid] = nil\n'
            '\tstreamRev[uid] = nil\n'
            '\tlastSnapshotReqAt[uid] = nil\n'
            '\tpendingSnapshotQueued[uid] = nil\n'
            '\tpendingSnapshotPlayer[uid] = nil\n'
            '\tplayerData:unloadAndSaveAsync(uid)\n'
            'end'
        ),
        "Bootstrap.player_lifecycle_join_gen",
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

    xml_text, da_old, da_new = replace_script_cdata(
        xml_text, "DataStoreAdapter", lambda _: DATASTORE_ADAPTER_SRC, "DataStoreAdapter"
    )
    print(f"Patched CDATA: DataStoreAdapter ({da_old} -> {da_new} bytes)")

    xml_text, pds_old, pds_new = replace_script_cdata(
        xml_text, "PlayerDataService", lambda _: PLAYER_DATA_SERVICE_SRC, "PlayerDataService"
    )
    print(f"Patched CDATA: PlayerDataService ({pds_old} -> {pds_new} bytes)")

    xml_text, bs_old, bs_new = replace_script_cdata(
        xml_text, "Bootstrap", patch_bootstrap, "Bootstrap"
    )
    print(f"Patched CDATA: Bootstrap ({bs_old} -> {bs_new} bytes)")

    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    with open(args.out, "w", encoding="utf-8") as f:
        f.write(xml_text)

    out_sha = sha256_file(args.out)
    print(f"Wrote {args.out} ({len(xml_text)} bytes, SHA {out_sha})")

    n_src = extract_sources(args.out, args.sources)
    print(f"Extracted {n_src} module sources -> {args.sources}")


if __name__ == "__main__":
    main()
