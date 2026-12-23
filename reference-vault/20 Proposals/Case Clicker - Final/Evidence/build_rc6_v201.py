#!/usr/bin/env python3
"""Offline CDATA-only patcher: Case Clicker Final v2.0 -> v2.0.1 (equip reconcile).

Fixes review findings:
  P1: Equip/Unequip no longer yield on ApplyDescription inside transactions.
      Both are pure synchronous profile mutations inside NetRouter's per-player
      single-flight (same path as Sell/RebirthCommit).
  P2: Respawn/concurrent-change races eliminated by a per-player
      AppearanceReconciler with monotonic generation token + character/humanoid
      checks before and after ApplyDescription.
  P2: Failed detach on last-copy Sell / Rebirth never blocks or fakes acks;
      AppearanceReconciler retries with capped exponential backoff and isolates
      persistent asset failures by unequipping via server-initiated single-flight
      with equipNotice "That item couldn't be worn right now".
"""
import argparse
import hashlib
import os
import re
import xml.etree.ElementTree as ET

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v2.0 - verified before equip reconcile.rbxlx")
EXPECTED_BACKUP_SHA = "00a2cd93d3742525aba3413050dcd7bbca3afe0baeeb2c02b5fc6c783d2ae6cc"
CANONICAL_PATH = os.path.join(ROOT, "Studio Test Build", "Case Clicker - Final.rbxlx")
PLACE_SOURCES_PATH = os.path.join(ROOT, "Evidence", "place_sources.luau")


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def replace_once(text, old, new, label):
    count = text.count(old)
    assert count == 1, f"{label}: expected 1 match, found {count}"
    return text.replace(old, new, 1)


def get_script_source(xml_text, script_name):
    root = ET.fromstring(xml_text)
    matches = []
    for item in root.iter("Item"):
        props = item.find("Properties")
        if props is None:
            continue
        name_el = props.find("./string[@name='Name']")
        src_el = props.find("./ProtectedString[@name='Source']")
        if name_el is not None and name_el.text == script_name and src_el is not None:
            matches.append(src_el.text or "")
    assert len(matches) == 1, f"get_script_source({script_name}): found {len(matches)}"
    return matches[0]


def replace_script_cdata(xml_text, script_name, transform_fn, label):
    root = ET.fromstring(xml_text)
    matches = []
    for item in root.iter("Item"):
        props = item.find("Properties")
        if props is None:
            continue
        name_el = props.find("./string[@name='Name']")
        if name_el is not None and name_el.text == script_name:
            src_el = props.find("./ProtectedString[@name='Source']")
            if src_el is not None:
                matches.append((item.attrib.get("referent"), src_el.text or ""))
    assert len(matches) == 1, f"{label}: expected 1 script named {script_name}, found {len(matches)}"
    referent, old_src = matches[0]

    new_src = transform_fn(old_src)
    assert "]]>" not in new_src, f"{label}: new source contains ']]>'"

    ref_marker = f'referent="{referent}"'
    ref_idx = xml_text.find(ref_marker)
    assert ref_idx != -1, f"{label}: referent {referent} not found in raw XML"
    ps_open = '<ProtectedString name="Source"><![CDATA['
    ps_start = xml_text.find(ps_open, ref_idx)
    assert ps_start != -1, f"{label}: ProtectedString CDATA start not found"
    cdata_start = ps_start + len(ps_open)
    cdata_end = xml_text.find("]]></ProtectedString>", cdata_start)
    assert cdata_end != -1, f"{label}: ProtectedString CDATA end not found"

    raw_old = xml_text[cdata_start:cdata_end]
    assert raw_old == old_src, f"{label}: raw CDATA mismatch against parsed XML"

    updated = xml_text[:cdata_start] + new_src + xml_text[cdata_end:]
    return updated, len(old_src), len(new_src)


def extract_sources(rbxlx_path, out_path):
    root = ET.fromstring(open(rbxlx_path, "r", encoding="utf-8").read())
    entries = []

    def walk(node, path_parts):
        cls = node.attrib.get("class")
        props = node.find("Properties")
        name = None
        src = None
        if props is not None:
            name_el = props.find("./string[@name='Name']")
            if name_el is not None:
                name = name_el.text or ""
            src_el = props.find("./ProtectedString[@name='Source']")
            if src_el is not None:
                src = src_el.text or ""
        cur = path_parts + ([name] if name and cls != "DataModel" else [])
        if cls in ("ModuleScript", "Script", "LocalScript") and src is not None:
            entries.append(("/".join(cur), src))
        for child in node.findall("Item"):
            walk(child, cur)

    walk(root, [])
    entries.sort(key=lambda pair: pair[0])

    lines = ["return {"]
    for path, src in entries:
        eq = "=="
        while f"]{eq}]" in src or f"[{eq}[" in src:
            eq += "="
        lines.append(f'\t["{path}"] = [{eq}[')
        lines.append(src)
        lines.append(f"]{eq}],")
    lines.append("}")
    with open(out_path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    return len(entries)


def lint_no_runservice_child_lookup(xml_text):
    hits = []
    root = ET.fromstring(xml_text)
    for item in root.iter("Item"):
        props = item.find("Properties")
        if props is None:
            continue
        name_el = props.find("./string[@name='Name']")
        src_el = props.find("./ProtectedString[@name='Source']")
        if name_el is None or src_el is None:
            continue
        src = src_el.text or ""
        if re.search(r"RunService\s*:\s*(?:WaitForChild|FindFirstChild)\s*\(", src):
            hits.append(name_el.text)
    return hits


def lint_label_font_keys(xml_text):
    hits = []
    td = get_script_source(xml_text, "TicketDeckV4")
    for m in re.finditer(r'\blabel\s*\([^)]*,\s*"([A-Za-z0-9_]+)"\s*\)', td):
        key = m.group(1)
        if key not in ("bold", "medium", "regular", "mono", "black", "heavy", "semibold"):
            hits.append(key)
    return hits


EQUIP_SERVICE_SRC = r'''-- ServerScriptService/Services/EquipService.luau
-- Server-authoritative R6 accessory equip/unequip (v2.0.1).
--
-- Transactions (equip / unequip / unequipByAssetId / sanitizeProfile) are pure,
-- synchronous profile mutations with NO ApplyDescription calls and NO yielding.
-- Character appearance is derived state managed per player by AppearanceReconciler:
--   * Idempotent and generation-guarded (character + humanoid + monotonic token).
--   * Preserves the player's own avatar accessories by subtracting only IDs previously
--     added by the game (note: if the player's own avatar happens to wear the exact
--     same asset ID as a game-equipped item, removing that game item removes that ID
--     from the flat HumanoidDescription CSV).
--   * Retries transient ApplyDescription failures with capped exponential backoff.
--   * On persistent failure for a newly-desired asset, isolates the offending ID(s)
--     and invokes onPersistentFailure so Bootstrap can unequip via server single-flight
--     and emit a stream notice ("That item couldn't be worn right now").
local EquipService = {}
EquipService.__index = EquipService

local DEFAULT_RETRY_DELAYS = table.freeze({ 1, 2, 4, 8 })
local DEFAULT_MAX_ATTEMPTS = 5
local PERSISTENT_FAIL_NOTICE = "That item couldn't be worn right now"

EquipService.PERSISTENT_FAIL_NOTICE = PERSISTENT_FAIL_NOTICE

local function splitCsv(csv)
	local out = {}
	if type(csv) ~= "string" or csv == "" then
		return out
	end
	for part in string.gmatch(csv, "[^,]+") do
		local trimmed = part:match("^%s*(.-)%s*$")
		if trimmed and trimmed ~= "" then
			out[#out + 1] = trimmed
		end
	end
	return out
end

local function joinCsv(list)
	return table.concat(list, ",")
end

local function withoutIds(list, removeSet)
	local out = {}
	for _, id in ipairs(list) do
		if not removeSet[id] then
			out[#out + 1] = id
		end
	end
	return out
end

local function containsId(list, target)
	for _, id in ipairs(list) do
		if id == target then return true end
	end
	return false
end

local function cloneArray(src)
	local out = {}
	for i, v in ipairs(src) do
		out[i] = v
	end
	return out
end

local function setsEqual(a, b)
	for k in pairs(a) do
		if not b[k] then return false end
	end
	for k in pairs(b) do
		if not a[k] then return false end
	end
	return true
end

local function serializeInvRow(self, row)
	return {
		id = row.id,
		catalogueId = row.catalogueId,
		assetId = row.assetId,
		name = row.name,
		rarity = row.rarity,
		value = row.value,
		quantity = row.quantity,
		locked = row.locked,
		equipped = row.equipped,
		equippable = self._EquipAllowlist.get(row.assetId) ~= nil,
		recent = row.recent,
	}
end

local function defaultGetHumanoid(player, explicitChar)
	if not player then return nil, "no_player", nil end
	local char = explicitChar or player.Character
	if not char then return nil, "no_character", nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return nil, "no_character", char end
	if hum.Health ~= nil and hum.Health <= 0 then return nil, "no_character", char end
	if Enum and Enum.HumanoidRigType and hum.RigType ~= nil and hum.RigType ~= Enum.HumanoidRigType.R6 then
		return nil, "rig_unsupported", char
	end
	return hum, nil, char
end

local function defaultGetDescription(humanoid)
	local ok, desc = pcall(function()
		return humanoid:GetAppliedDescription()
	end)
	if not ok or not desc then
		return nil, desc or "get_description_failed"
	end
	if type(desc) == "userdata" and desc.Clone then
		local okC, cloned = pcall(function() return desc:Clone() end)
		if okC and cloned then
			pcall(function() desc:Destroy() end)
			return cloned, nil
		end
	end
	return desc, nil
end

local function defaultApplyDescription(humanoid, desc)
	local ok, err = pcall(function()
		humanoid:ApplyDescription(desc)
	end)
	if ok then return true, nil end
	return false, tostring(err)
end

local function destroyDesc(desc)
	if desc and type(desc) == "userdata" and desc.Destroy then
		pcall(function() desc:Destroy() end)
	end
end

local function applyChangesToDesc(desc, changes)
	local changedAny = false
	for field, entry in pairs(changes) do
		local okRead, current = pcall(function() return desc[field] end)
		if not okRead then
			return false, "bad_field_" .. tostring(field)
		end
		local list = splitCsv(current)
		if entry.remove then
			list = withoutIds(list, entry.remove)
		end
		if entry.add and entry.add ~= "" then
			if not containsId(list, entry.add) then
				list[#list + 1] = entry.add
			end
		end
		local nextCsv = joinCsv(list)
		if nextCsv ~= (current or "") then
			local okWrite, wErr = pcall(function() desc[field] = nextCsv end)
			if not okWrite then
				return false, tostring(wErr)
			end
			changedAny = true
		end
	end
	return true, nil, changedAny
end

function EquipService.new(deps)
	local d = deps or {}
	local allow = assert(d.EquipAllowlist, "EquipService requires EquipAllowlist")
	return setmetatable({
		_EquipAllowlist = allow,
		_InventoryService = assert(d.InventoryService, "EquipService requires InventoryService"),
		_maxEquipped = d.maxEquipped or allow.MAX_EQUIPPED or 8,
		_getHumanoid = d.getHumanoid or defaultGetHumanoid,
	}, EquipService)
end

function EquipService:_findEquippedRowBySlot(profile, field, excludeStackId)
	for id, row in pairs(profile.inventory) do
		if id ~= excludeStackId and row.equipped and row.assetId then
			local info = self._EquipAllowlist.get(row.assetId)
			if info and info.descriptionField == field then
				return id, row, info
			end
		end
	end
	return nil, nil, nil
end

function EquipService:_findRowByAssetId(profile, assetIdStr)
	for id, row in pairs(profile.inventory) do
		if row.assetId == assetIdStr and row.quantity and row.quantity > 0 then
			return id, row
		end
	end
	return nil, nil
end

-- Synchronous, non-yielding rig check when a character is currently spawned.
-- If character is absent or respawning, returns nil so pure profile mutations proceed
-- and AppearanceReconciler applies the set on CharacterAdded.
function EquipService:_checkLiveRig(player)
	if not player then return nil end
	local _, hErr = self._getHumanoid(player, player.Character)
	if hErr == "rig_unsupported" then
		return "EQUIP_RIG_UNSUPPORTED"
	end
	return nil
end

-- Pure, synchronous profile mutation. No ApplyDescription, no yielding.
function EquipService:equip(profile, stackId, player)
	if not profile then
		return false, "NOT_LOADED"
	end
	local row = self._InventoryService:get(profile, stackId)
	if not row or not row.quantity or row.quantity <= 0 then
		return false, "NOT_FOUND"
	end
	local allowed = self._EquipAllowlist.get(row.assetId)
	if not allowed then
		return false, "EQUIP_NOT_ALLOWED", "This item cannot be worn."
	end
	if self:_checkLiveRig(player) == "EQUIP_RIG_UNSUPPORTED" then
		return false, "EQUIP_RIG_UNSUPPORTED", "Wear requires an R6 character."
	end
	if row.equipped and containsId(profile.equipped, allowed.assetIdStr) then
		return true, nil, {
			stackId = stackId,
			assetId = allowed.assetIdStr,
			equipped = cloneArray(profile.equipped),
			invVersion = profile.invVersion,
			stateRev = profile.stateRev or 0,
			invRow = serializeInvRow(self, row),
		}
	end

	local oldStackId, oldRow, oldInfo = self:_findEquippedRowBySlot(profile, allowed.descriptionField, stackId)
	if not oldRow and #profile.equipped >= self._maxEquipped then
		return false, "EQUIP_CAP_REACHED", "Maximum accessories equipped."
	end

	if oldRow then
		oldRow.equipped = false
		for i = #profile.equipped, 1, -1 do
			if profile.equipped[i] == oldInfo.assetIdStr then
				table.remove(profile.equipped, i)
			end
		end
	end
	row.equipped = true
	if not containsId(profile.equipped, allowed.assetIdStr) then
		profile.equipped[#profile.equipped + 1] = allowed.assetIdStr
	end
	profile.invVersion += 1
	profile.stateRev = (profile.stateRev or 0) + 1

	local payload = {
		stackId = stackId,
		assetId = allowed.assetIdStr,
		equipped = cloneArray(profile.equipped),
		invVersion = profile.invVersion,
		stateRev = profile.stateRev,
		invRow = serializeInvRow(self, row),
	}
	if oldRow then
		payload.unequippedStackId = oldStackId
		payload.unequippedAssetId = oldInfo.assetIdStr
		payload.unequippedRow = serializeInvRow(self, oldRow)
	end
	return true, nil, payload
end

-- Pure, synchronous profile mutation. No ApplyDescription, no yielding.
function EquipService:unequip(profile, stackId, _player)
	if not profile then
		return false, "NOT_LOADED"
	end
	if stackId == nil then
		for _, r in pairs(profile.inventory) do
			r.equipped = false
		end
		profile.equipped = {}
		profile.invVersion += 1
		profile.stateRev = (profile.stateRev or 0) + 1
		return true, nil, { equipped = {}, invVersion = profile.invVersion, stateRev = profile.stateRev }
	end

	local row = self._InventoryService:get(profile, stackId)
	if not row then
		return false, "NOT_FOUND"
	end
	local info = row.assetId and self._EquipAllowlist.get(row.assetId) or nil
	row.equipped = false
	local removeKey = info and info.assetIdStr or row.assetId
	if removeKey then
		for i = #profile.equipped, 1, -1 do
			if profile.equipped[i] == removeKey then
				table.remove(profile.equipped, i)
			end
		end
	end
	profile.invVersion += 1
	profile.stateRev = (profile.stateRev or 0) + 1
	return true, nil, {
		stackId = stackId,
		assetId = removeKey,
		equipped = cloneArray(profile.equipped),
		invVersion = profile.invVersion,
		stateRev = profile.stateRev,
		invRow = serializeInvRow(self, row),
	}
end

-- Server-initiated pure synchronous unequip by assetId (used after persistent
-- reconciler failure inside NetRouter:runServerMutation).
function EquipService:unequipByAssetId(profile, assetId)
	if not profile or assetId == nil then
		return false, nil
	end
	local info = self._EquipAllowlist.get(assetId)
	local key = info and info.assetIdStr or tostring(assetId)
	local changed = false
	local updatedRow = nil
	for _, row in pairs(profile.inventory) do
		if row.assetId == key and row.equipped then
			row.equipped = false
			updatedRow = serializeInvRow(self, row)
			changed = true
		end
	end
	for i = #profile.equipped, 1, -1 do
		if profile.equipped[i] == key then
			table.remove(profile.equipped, i)
			changed = true
		end
	end
	if not changed then
		return false, nil
	end
	profile.invVersion += 1
	profile.stateRev = (profile.stateRev or 0) + 1
	return true, {
		assetId = key,
		invRow = updatedRow,
		equipped = cloneArray(profile.equipped),
		invVersion = profile.invVersion,
		stateRev = profile.stateRev,
	}
end

-- Synchronous sanitization of profile.equipped against allowlist, ownership,
-- 1-per-slot rule, and MAX_EQUIPPED. Never yields or touches HumanoidDescription.
function EquipService:sanitizeProfile(profile)
	if not profile then return {} end
	local validIds = {}
	local usedSlots = {}
	local validSet = {}
	for _, rawId in ipairs(profile.equipped or {}) do
		local info = self._EquipAllowlist.get(rawId)
		local row = info and select(2, self:_findRowByAssetId(profile, info.assetIdStr)) or nil
		if info and row and not usedSlots[info.descriptionField] and #validIds < self._maxEquipped then
			usedSlots[info.descriptionField] = info.assetIdStr
			validIds[#validIds + 1] = info.assetIdStr
			validSet[info.assetIdStr] = true
		end
	end
	for _, row in pairs(profile.inventory) do
		if row.equipped and (not row.assetId or not validSet[row.assetId]) then
			row.equipped = false
		elseif row.assetId and validSet[row.assetId] then
			row.equipped = true
		end
	end
	profile.equipped = validIds
	return cloneArray(validIds)
end

-- ============================================================================
-- AppearanceReconciler: per-player derived-state reconciler.
-- ============================================================================
local AppearanceReconciler = {}
AppearanceReconciler.__index = AppearanceReconciler

local function defaultSpawn(fn)
	return task.spawn(fn)
end

local function defaultSchedule(waitSec, fn)
	return task.delay(waitSec, fn)
end

function AppearanceReconciler.new(opts)
	local o = opts or {}
	local allow = assert(o.EquipAllowlist, "AppearanceReconciler requires EquipAllowlist")
	local delays = o.retryDelays or DEFAULT_RETRY_DELAYS
	local maxAttempts = o.maxAttempts or (#delays + 1)
	if maxAttempts < 1 then maxAttempts = 1 end
	return setmetatable({
		_player = o.player,
		_EquipAllowlist = allow,
		_getDesiredIds = assert(o.getDesiredIds, "AppearanceReconciler requires getDesiredIds"),
		_onPersistentFailure = o.onPersistentFailure,
		_getHumanoid = o.getHumanoid or defaultGetHumanoid,
		_getDescription = o.getDescription or defaultGetDescription,
		_applyDescription = o.applyDescription or defaultApplyDescription,
		_spawn = o.spawn or defaultSpawn,
		_schedule = o.schedule or defaultSchedule,
		_retryDelays = delays,
		_maxAttempts = maxAttempts,
		_token = 0,
		_retryToken = 0,
		_retryScheduled = false,
		_attemptCount = 0,
		_running = false,
		_dirty = false,
		_destroyed = false,
		_char = nil,
		_hum = nil,
		_appliedIds = {},
		_failedOnChar = {},
		_charAddedConn = nil,
		_charRemovingConn = nil,
	}, AppearanceReconciler)
end

function AppearanceReconciler:_isStaleCharacter(char, hum)
	local curHum, hErr, curChar = self._getHumanoid(self._player, self._player and self._player.Character or nil)
	if curChar ~= char or curHum ~= hum or hErr ~= nil then
		return true
	end
	return false
end

function AppearanceReconciler:_cancelRetry()
	self._retryToken += 1
	self._retryScheduled = false
end

function AppearanceReconciler:_scheduleRetry()
	if self._destroyed or self._retryScheduled then return end
	local delayIdx = math.min(self._attemptCount, #self._retryDelays)
	local waitSec = self._retryDelays[delayIdx] or self._retryDelays[#self._retryDelays] or 1
	self._retryToken += 1
	local myRetryToken = self._retryToken
	self._retryScheduled = true
	self._schedule(waitSec, function()
		if self._destroyed or self._retryToken ~= myRetryToken then return end
		self._retryScheduled = false
		self:requestReconcile("retry")
	end)
end

function AppearanceReconciler:_computeChanges(desiredSet)
	local changes = {}
	local pendingAdds = {}
	for aid in pairs(self._appliedIds) do
		if not desiredSet[aid] then
			local info = self._EquipAllowlist.get(aid)
			if info then
				local entry = changes[info.descriptionField]
				if not entry then
					entry = { remove = {} }
					changes[info.descriptionField] = entry
				end
				entry.remove[info.assetIdStr] = true
			end
		end
	end
	for aid in pairs(desiredSet) do
		local info = self._EquipAllowlist.get(aid)
		if info then
			local entry = changes[info.descriptionField]
			if not entry then
				entry = { remove = {} }
				changes[info.descriptionField] = entry
			end
			entry.remove[info.assetIdStr] = true
			entry.add = info.assetIdStr
			if not self._appliedIds[aid] then
				pendingAdds[#pendingAdds + 1] = info.assetIdStr
			end
		end
	end
	table.sort(pendingAdds)
	return changes, pendingAdds
end

function AppearanceReconciler:_applyOnce(hum, char, token, changes)
	local desc, gErr = self._getDescription(hum)
	if self._destroyed then
		destroyDesc(desc)
		return "destroyed", nil
	end
	if self._token ~= token or self._dirty or self:_isStaleCharacter(char, hum) then
		destroyDesc(desc)
		return "stale", nil
	end
	if not desc then
		return "error", gErr or "get_description_failed"
	end
	local cOk, cErr, changedAny = applyChangesToDesc(desc, changes)
	if not cOk then
		destroyDesc(desc)
		return "error", cErr or "apply_changes_failed"
	end
	if not changedAny then
		destroyDesc(desc)
		return "ok", nil
	end
	local sentAdds = {}
	for _, entry in pairs(changes) do
		if entry.add and entry.add ~= "" then
			sentAdds[#sentAdds + 1] = entry.add
		end
	end
	local aOk, aErr = self._applyDescription(hum, desc)
	destroyDesc(desc)
	if self._destroyed then
		return "destroyed", nil
	end
	if self._token ~= token or self._dirty or self:_isStaleCharacter(char, hum) then
		if not self:_isStaleCharacter(char, hum) then
			-- Same character/humanoid: the stale ApplyDescription may have written
			-- these IDs before returning, so mark them for removal on the next pass.
			for _, aid in ipairs(sentAdds) do
				self._appliedIds[aid] = true
			end
		end
		return "stale", nil
	end
	if not aOk then
		return "error", aErr or "apply_failed"
	end
	return "ok", nil
end

function AppearanceReconciler:_isolateFailingAdds(hum, char, token, pendingAdds)
	local failing = {}
	for _, aid in ipairs(pendingAdds) do
		local info = self._EquipAllowlist.get(aid)
		if info then
			local probeChanges = {
				[info.descriptionField] = {
					remove = { [info.assetIdStr] = true },
					add = info.assetIdStr,
				},
			}
			local status = self:_applyOnce(hum, char, token, probeChanges)
			if status == "destroyed" or status == "stale" then
				return status, failing
			elseif status == "error" then
				failing[#failing + 1] = info.assetIdStr
			else
				self._appliedIds[info.assetIdStr] = true
			end
		end
	end
	return "done", failing
end

function AppearanceReconciler:_run()
	if self._destroyed or self._running then return end
	self._running = true
	while not self._destroyed do
		local token = self._token
		self._dirty = false

		local hum, hErr, char = self._getHumanoid(self._player, self._player and self._player.Character or nil)
		if char ~= self._char or hum ~= self._hum then
			self._appliedIds = {}
			self._failedOnChar = {}
			self._char = char
			self._hum = hum
		end
		if not hum or hErr ~= nil then
			self._running = false
			return
		end

		local desiredList = self._getDesiredIds() or {}
		local desiredSet = {}
		for _, aid in ipairs(desiredList) do
			local info = self._EquipAllowlist.get(aid)
			if info and not self._failedOnChar[info.assetIdStr] then
				desiredSet[info.assetIdStr] = true
			end
		end

		if setsEqual(self._appliedIds, desiredSet) then
			self._attemptCount = 0
			if not self._dirty and self._token == token then
				self._running = false
				return
			end
		else
			local changes, pendingAdds = self:_computeChanges(desiredSet)
			if not next(changes) then
				self._appliedIds = desiredSet
				self._attemptCount = 0
				if not self._dirty and self._token == token then
					self._running = false
					return
				end
			else
				local status, err = self:_applyOnce(hum, char, token, changes)
				if status == "destroyed" then
					self._running = false
					return
				elseif status == "stale" then
					-- Discard stale result and loop against current character & desired set
					if self:_isStaleCharacter(char, hum) then
						self._appliedIds = {}
						self._char = nil
						self._hum = nil
					end
				elseif status == "ok" then
					self._appliedIds = desiredSet
					self._attemptCount = 0
					if not self._dirty and self._token == token then
						self._running = false
						return
					end
				else
					-- status == "error"
					self._attemptCount += 1
					if self._attemptCount < self._maxAttempts then
						self._running = false
						self:_scheduleRetry()
						return
					end
					-- Persistent failure reached max attempts
					self._attemptCount = 0
					if #pendingAdds == 0 then
						-- Detach-only failure: do not silently drop or mark detached;
						-- wait for next trigger or character change.
						self._running = false
						return
					end
					local failingIds
					if #pendingAdds == 1 then
						failingIds = pendingAdds
					else
						local isoStatus, isoFail = self:_isolateFailingAdds(hum, char, token, pendingAdds)
						if isoStatus == "destroyed" then
							self._running = false
							return
						elseif isoStatus == "stale" then
							if self:_isStaleCharacter(char, hum) then
								self._appliedIds = {}
								self._char = nil
								self._hum = nil
							end
							failingIds = nil
						else
							failingIds = isoFail
						end
					end
					if failingIds and #failingIds > 0 then
						for _, aid in ipairs(failingIds) do
							self._failedOnChar[aid] = true
						end
						if self._onPersistentFailure then
							self._onPersistentFailure(failingIds, err)
						end
						-- Loop again to apply any remaining valid desired items
					elseif failingIds then
						-- All pending adds succeeded individually; ensure desired state matches
					end
				end
			end
		end
	end
	self._running = false
end

function AppearanceReconciler:requestReconcile(reason)
	if self._destroyed then return end
	self._token += 1
	self:_cancelRetry()
	if reason ~= "retry" then
		self._attemptCount = 0
		if reason == "Equip" or reason == "initial" or reason == "character_added" then
			self._failedOnChar = {}
		end
	end
	if self._running then
		self._dirty = true
		return
	end
	self._spawn(function()
		self:_run()
	end)
end

function AppearanceReconciler:bindCharacterEvents(player)
	self:unbindCharacterEvents()
	if self._destroyed or not player then return end
	self._player = player
	if player.CharacterAdded then
		self._charAddedConn = player.CharacterAdded:Connect(function(char)
			if self._destroyed then return end
			self._appliedIds = {}
			self._failedOnChar = {}
			self._char = char
			self._hum = nil
			self:requestReconcile("character_added")
		end)
	end
	if player.CharacterRemoving then
		self._charRemovingConn = player.CharacterRemoving:Connect(function(char)
			if self._destroyed then return end
			if self._char == char or self._char == nil then
				self._token += 1
				self:_cancelRetry()
				self._appliedIds = {}
				self._char = nil
				self._hum = nil
			end
		end)
	end
end

function AppearanceReconciler:unbindCharacterEvents()
	if self._charAddedConn then
		pcall(function() self._charAddedConn:Disconnect() end)
		self._charAddedConn = nil
	end
	if self._charRemovingConn then
		pcall(function() self._charRemovingConn:Disconnect() end)
		self._charRemovingConn = nil
	end
end

function AppearanceReconciler:getAppliedIds()
	local copy = {}
	for k, v in pairs(self._appliedIds) do
		if v then copy[k] = true end
	end
	return copy
end

function AppearanceReconciler:destroy()
	if self._destroyed then return end
	self._destroyed = true
	self._token += 1
	self:_cancelRetry()
	self:unbindCharacterEvents()
	self._char = nil
	self._hum = nil
	self._appliedIds = {}
	self._failedOnChar = {}
end

EquipService.AppearanceReconciler = table.freeze(AppearanceReconciler)

return table.freeze(EquipService)
'''


def patch_net_router(src):
    src = replace_once(
        src,
        '''\telseif endpoint == "Equip" then
\t\tif type(payload) ~= "table" or not hasOnlyKeys(payload, { stackId = true, requestId = true }) then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tif not isFiniteInt(payload.stackId) or payload.stackId < 1 then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tlocal rl = P.RateLimits.Equip or P.RateLimits.Default
\t\tif not checkTokenBucket(profile, "Equip", rl.burst, rl.refillPerSec, now) then
\t\t\treturn P.err(C.RATE_LIMITED)
\t\tend
\t\tlocal ok, errCode, data = self._EquipService:equip(profile, payload.stackId, ctx and ctx.player or nil)
\t\treturn toResult(self, ok, errCode, data, data)

\telseif endpoint == "Unequip" then
\t\tif type(payload) ~= "table" or not hasOnlyKeys(payload, { stackId = true, requestId = true }) then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tif payload.stackId ~= nil and (not isFiniteInt(payload.stackId) or payload.stackId < 1) then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tlocal rl = P.RateLimits.Equip or P.RateLimits.Default
\t\tif not checkTokenBucket(profile, "Unequip", rl.burst, rl.refillPerSec, now) then
\t\t\treturn P.err(C.RATE_LIMITED)
\t\tend
\t\tlocal ok, errCode, data = self._EquipService:unequip(profile, payload.stackId, ctx and ctx.player or nil)
\t\treturn toResult(self, ok, errCode, data, data)''',
        '''\telseif endpoint == "Equip" then
\t\tif type(payload) ~= "table" or not hasOnlyKeys(payload, { stackId = true, requestId = true }) then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tif not isFiniteInt(payload.stackId) or payload.stackId < 1 then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tif payload.requestId ~= nil and not isValidRequestId(payload.requestId, P.REQUEST_ID_MIN, P.REQUEST_ID_MAX) then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tlocal rl = P.RateLimits.Equip or P.RateLimits.Default
\t\tif not checkTokenBucket(profile, "Equip", rl.burst, rl.refillPerSec, now) then
\t\t\treturn P.err(C.RATE_LIMITED)
\t\tend
\t\treturn withSingleFlight(self, profile, payload.requestId, function()
\t\t\tlocal ok, errCode, data = self._EquipService:equip(profile, payload.stackId, ctx and ctx.player or nil)
\t\t\treturn toResult(self, ok, errCode, data, data)
\t\tend)

\telseif endpoint == "Unequip" then
\t\tif type(payload) ~= "table" or not hasOnlyKeys(payload, { stackId = true, requestId = true }) then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tif payload.stackId ~= nil and (not isFiniteInt(payload.stackId) or payload.stackId < 1) then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tif payload.requestId ~= nil and not isValidRequestId(payload.requestId, P.REQUEST_ID_MIN, P.REQUEST_ID_MAX) then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tlocal rl = P.RateLimits.Equip or P.RateLimits.Default
\t\tif not checkTokenBucket(profile, "Unequip", rl.burst, rl.refillPerSec, now) then
\t\t\treturn P.err(C.RATE_LIMITED)
\t\tend
\t\treturn withSingleFlight(self, profile, payload.requestId, function()
\t\t\tlocal ok, errCode, data = self._EquipService:unequip(profile, payload.stackId, ctx and ctx.player or nil)
\t\t\treturn toResult(self, ok, errCode, data, data)
\t\tend)''',
        "NetRouter single-flight Equip/Unequip",
    )
    src = replace_once(
        src,
        "return table.freeze(NetRouter)",
        '''-- Run a server-initiated profile mutation inside the same per-player single-flight.
function NetRouter:runServerMutation(userId, fn)
	local profile, guardErr = guardProfile(self, userId)
	if not profile then return guardErr end
	return withSingleFlight(self, profile, nil, function()
		return fn(profile)
	end)
end

return table.freeze(NetRouter)''',
        "NetRouter runServerMutation",
    )
    return src


def patch_bootstrap(src):
    src = replace_once(
        src,
        "local playerJoinGen = {}\nlocal playerCharConns = {}",
        '''local playerJoinGen = {}
local playerReconcilers = {}

local function destroyReconciler(player)
	local r = playerReconcilers[player]
	if r then
		playerReconcilers[player] = nil
		r:destroy()
	end
end

local function createReconciler(player, uid)
	destroyReconciler(player)
	local r = EquipService.AppearanceReconciler.new({
		player = player,
		EquipAllowlist = EquipAllowlist,
		getDesiredIds = function()
			local p = playerData:get(uid)
			if not p or not p.loaded then return {} end
			return equip:sanitizeProfile(p)
		end,
		onPersistentFailure = function(failingIds)
			if not isActive() or player.Parent ~= Players then return end
			local pNow = playerData:get(uid)
			if not pNow or not pNow.loaded then return end
			router:runServerMutation(uid, function(p)
				for _, aid in ipairs(failingIds) do
					local changed, data = equip:unequipByAssetId(p, aid)
					if changed and data then
						data.equipNotice = EquipService.PERSISTENT_FAIL_NOTICE
						sendStream(player, data, "delta")
					end
				end
				return Protocol.ok(nil, nil)
			end)
		end,
	})
	playerReconcilers[player] = r
	r:bindCharacterEvents(player)
	return r
end''',
        "Bootstrap reconciler helpers",
    )
    src = replace_once(
        src,
        '''\t\tsendStreamDirect(player, playerData:snapshot(profile), "snapshot")
\t\tif playerCharConns[player] then
\t\t\tplayerCharConns[player]:Disconnect()
\t\t\tplayerCharConns[player] = nil
\t\tend
\t\tif player.CharacterAdded then
\t\t\tplayerCharConns[player] = player.CharacterAdded:Connect(function(char)
\t\t\t\ttask.defer(function()
\t\t\t\t\tif not isActive() or player.Parent ~= Players then return end
\t\t\t\t\tlocal p = playerData:get(uid)
\t\t\t\t\tif p and p.loaded then
\t\t\t\t\t\tpcall(equip.reapplyProfile, equip, p, player, char)
\t\t\t\t\tend
\t\t\t\tend)
\t\t\tend)
\t\tend
\t\tif player.Character then
\t\t\ttask.defer(function()
\t\t\t\tif not isActive() or player.Parent ~= Players then return end
\t\t\t\tlocal p = playerData:get(uid)
\t\t\t\tif p and p.loaded then
\t\t\t\t\tpcall(equip.reapplyProfile, equip, p, player, player.Character)
\t\t\t\tend
\t\t\tend)
\t\tend''',
        '''\t\tequip:sanitizeProfile(profile)
\t\tsendStreamDirect(player, playerData:snapshot(profile), "snapshot")
\t\tlocal reconciler = createReconciler(player, uid)
\t\tif player.Character then
\t\t\treconciler:requestReconcile("initial")
\t\tend''',
        "Bootstrap onPlayerAdded reconciler",
    )
    src = replace_once(
        src,
        '''\tif playerCharConns[player] then
\t\tplayerCharConns[player]:Disconnect()
\t\tplayerCharConns[player] = nil
\tend''',
        '''\tdestroyReconciler(player)''',
        "Bootstrap onPlayerRemoving destroyReconciler",
    )
    src = replace_once(
        src,
        '''\t\telseif name == "Sell" then
\t\t\tif res and res.ok and res.data and res.data.unequippedAssetId then
\t\t\t\tpcall(equip.detachFromCharacter, equip, player, { res.data.unequippedAssetId })
\t\t\tend
\t\t\tsendAckStream(player, name, res, reqId, "delta")
\t\telseif name == "RebirthCommit" then
\t\t\tif res and res.ok and res.data and type(res.data.unequippedAssetIds) == "table" and #res.data.unequippedAssetIds > 0 then
\t\t\t\tpcall(equip.detachFromCharacter, equip, player, res.data.unequippedAssetIds)
\t\t\tend
\t\t\tlocal kind = (res and res.ok and res.delta) and "snapshot" or "delta"
\t\t\tsendAckStream(player, name, res, reqId, kind)
\t\telse
\t\t\tsendAckStream(player, name, res, reqId, "delta")
\t\tend''',
        '''\t\telseif name == "Equip" or name == "Unequip" then
\t\t\tsendAckStream(player, name, res, reqId, "delta")
\t\t\tif res and res.ok then
\t\t\t\tlocal r = playerReconcilers[player]
\t\t\t\tif r then r:requestReconcile(name) end
\t\t\tend
\t\telseif name == "Sell" then
\t\t\tsendAckStream(player, name, res, reqId, "delta")
\t\t\tif res and res.ok and res.data and res.data.unequippedAssetId then
\t\t\t\tlocal r = playerReconcilers[player]
\t\t\t\tif r then r:requestReconcile("Sell") end
\t\t\tend
\t\telseif name == "RebirthCommit" then
\t\t\tlocal kind = (res and res.ok and res.delta) and "snapshot" or "delta"
\t\t\tsendAckStream(player, name, res, reqId, kind)
\t\t\tif res and res.ok and res.data and type(res.data.unequippedAssetIds) == "table" and #res.data.unequippedAssetIds > 0 then
\t\t\t\tlocal r = playerReconcilers[player]
\t\t\t\tif r then r:requestReconcile("RebirthCommit") end
\t\t\tend
\t\telse
\t\t\tsendAckStream(player, name, res, reqId, "delta")
\t\tend''',
        "Bootstrap trigger reconciler after immediate ack",
    )
    return src


def patch_ticket_deck_v4(src):
    src = replace_once(
        src,
        '''\tif type(msg.ack)=="table" then
\t\thandleStreamAck(msg.ack)
\tend
end

NetRE.StateDelta.OnClientEvent:Connect(applyStreamMessage)''',
        '''\tif type(msg.equipNotice)=="string" and msg.equipNotice~="" then
\t\tsf:SetAttribute("InventoryWearState","unavailable")
\t\tif inventorySurface.earnedWearNotice and inventorySurface.active then
\t\t\tinventorySurface.earnedWearNotice(msg.equipNotice,false)
\t\telse
\t\t\tshowNetError("EQUIP_APPLY_FAILED",msg.equipNotice)
\t\tend
\tend
\tif type(msg.ack)=="table" then
\t\thandleStreamAck(msg.ack)
\tend
end

NetRE.StateDelta.OnClientEvent:Connect(applyStreamMessage)''',
        "TicketDeckV4 handle msg.equipNotice",
    )
    return src


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lint-only", action="store_true")
    args = ap.parse_args()

    if args.lint_only:
        xml_text = open(CANONICAL_PATH, "r", encoding="utf-8").read()
        assert not lint_no_runservice_child_lookup(xml_text)
        assert not lint_label_font_keys(xml_text)
        assert "CCLocalEarnedSwordpack" not in get_script_source(xml_text, "TicketDeckV4")
        print("Lint OK: v2.0.1 equip reconcile")
        return

    assert os.path.exists(BACKUP_PATH), f"Backup missing: {BACKUP_PATH}"
    backup_sha = sha256_file(BACKUP_PATH)
    assert backup_sha == EXPECTED_BACKUP_SHA, f"Backup SHA mismatch: {backup_sha}"
    print(f"Verified backup SHA: {backup_sha}")

    xml_text = open(BACKUP_PATH, "r", encoding="utf-8").read()

    patches = [
        ("EquipService", lambda _: EQUIP_SERVICE_SRC),
        ("NetRouter", patch_net_router),
        ("Bootstrap", patch_bootstrap),
        ("TicketDeckV4", patch_ticket_deck_v4),
    ]
    for name, fn in patches:
        xml_text, o_len, n_len = replace_script_cdata(xml_text, name, fn, name)
        print(f"Patched CDATA: {name} ({o_len} -> {n_len} bytes)")

    post_rs = lint_no_runservice_child_lookup(xml_text)
    assert not post_rs, f"RunService violations: {post_rs}"
    post_font = lint_label_font_keys(xml_text)
    assert not post_font, f"Font key violations: {post_font}"
    td_src = get_script_source(xml_text, "TicketDeckV4")
    assert "CCLocalEarnedSwordpack" not in td_src, "Old client-local Swordpack attach still present!"
    print("Post-fix lint OK: 0 RunService child lookups, 0 invalid font keys, 0 CCLocalEarnedSwordpack")

    ET.fromstring(xml_text)
    tmp_path = CANONICAL_PATH + ".tmp"
    with open(tmp_path, "w", encoding="utf-8") as f:
        f.write(xml_text)
    os.replace(tmp_path, CANONICAL_PATH)

    new_sha = sha256_file(CANONICAL_PATH)
    n_scripts = extract_sources(CANONICAL_PATH, PLACE_SOURCES_PATH)
    print(f"Wrote canonical v2.0.1 SHA: {new_sha}")
    print(f"Extracted {n_scripts} scripts to {PLACE_SOURCES_PATH}")


if __name__ == "__main__":
    main()
