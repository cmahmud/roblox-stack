#!/usr/bin/env python3
"""Offline CDATA-only patcher: Case Clicker Final v2.0.1 -> v2.0.2 (stateless baseline reconciler).

Fixes v2.0.1 AppearanceReconciler review findings:
  P2: Stale detach return could keep A in incremental _appliedIds after
      equip -> unequip -> re-equip during a yield, causing setsEqual to exit
      early while the character lost A.
  P2: A pre-existing avatar accessory A could be recorded as game-applied when
      the player equipped earned A, then unequip stripped the player's own A.

Planner decision (stateless target model, NO _appliedIds history):
  * On each CharacterAdded (and first sight of a character/humanoid), capture
    a BASELINE: clone the spawned humanoid's HumanoidDescription accessory IDs
    before any game application. (StarterPlayer.LoadCharacterAppearance is false
    per C1, so baseline is whatever the spawned humanoid has.)
  * TARGET = baseline accessory fields U profile.equipped (deduped per field by
    AssetType; profile.equipped capped by maxEquipped).
  * Each reconcile pass builds a fresh description from the stored baseline clone
    with target accessories, applies it, then READS the humanoid's actual applied
    description and compares its accessory ID set with TARGET. Converged only if
    equal; otherwise retries with bounded backoff and existing generation/char guards.
  * Unequipping an earned item whose ID is also in the baseline leaves it worn.
"""
import argparse
import hashlib
import os
import re
import xml.etree.ElementTree as ET

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v2.0.1 - verified before baseline reconcile.rbxlx")
EXPECTED_BACKUP_SHA = "cf451e3dab8219cc30332077d9c0d041c6cea7c3742b595ca76cd84a4b20ecb3"
CANONICAL_PATH = os.path.join(ROOT, "Studio Test Build", "Case Clicker - Final.rbxlx")
PLACE_SOURCES_PATH = os.path.join(ROOT, "Evidence", "place_sources.luau")


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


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
-- Server-authoritative R6 accessory equip/unequip (v2.0.2).
--
-- Transactions (equip / unequip / unequipByAssetId / sanitizeProfile) are pure,
-- synchronous profile mutations with NO ApplyDescription calls and NO yielding.
-- Character appearance is derived state managed per player by a stateless
-- AppearanceReconciler (stateless; no incremental applied-ID history):
--   * On each CharacterAdded (and first sight of a character/humanoid), captures
--     a BASELINE clone of the spawned humanoid's HumanoidDescription accessory IDs
--     before any game application. (With StarterPlayer.LoadCharacterAppearance=false
--     per C1, the baseline is whatever the spawned clean R6 humanoid has.)
--   * TARGET = baseline accessory fields U profile.equipped (deduped per field by
--     AssetType; profile.equipped capped by maxEquipped).
--   * Each reconcile pass builds a fresh description from the stored baseline clone
--     with target accessories, calls ApplyDescription, then READS the humanoid's
--     actual applied description and compares its accessory ID set with TARGET.
--     Converged only if equal; otherwise retries with bounded exponential backoff.
--   * Never computes removals from history. Unequipping an earned item whose ID is
--     also in the baseline leaves it worn because it belongs to the baseline.
--   * On persistent failure for newly-desired assets, isolates offending ID(s)
--     and invokes onPersistentFailure so Bootstrap can unequip via server single-flight
--     and emit a stream notice ("That item couldn't be worn right now").
local EquipService = {}
EquipService.__index = EquipService

local DEFAULT_RETRY_DELAYS = table.freeze({ 1, 2, 4, 8 })
local DEFAULT_MAX_ATTEMPTS = 5
local PERSISTENT_FAIL_NOTICE = "That item couldn't be worn right now"
local DEFAULT_ACCESSORY_FIELDS = table.freeze({
	"BackAccessory",
	"FaceAccessory",
	"FrontAccessory",
	"HairAccessory",
	"HatAccessory",
	"NeckAccessory",
	"ShouldersAccessory",
	"WaistAccessory",
})

EquipService.PERSISTENT_FAIL_NOTICE = PERSISTENT_FAIL_NOTICE

local function collectAccessoryFields(allow)
	local seen = {}
	local out = {}
	if allow and type(allow.FIELDS) == "table" then
		for _, field in pairs(allow.FIELDS) do
			if type(field) == "string" and field ~= "" and not seen[field] then
				seen[field] = true
				out[#out + 1] = field
			end
		end
	end
	if #out == 0 then
		for _, field in ipairs(DEFAULT_ACCESSORY_FIELDS) do
			out[#out + 1] = field
		end
	else
		table.sort(out)
	end
	return out
end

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

local function cloneDesc(desc)
	if not desc then return nil end
	if type(desc) == "userdata" and desc.Clone then
		local ok, cloned = pcall(function() return desc:Clone() end)
		if ok and cloned then
			return cloned
		end
		return nil
	end
	if type(desc) == "table" then
		local copy = {}
		for k, v in pairs(desc) do
			copy[k] = v
		end
		return copy
	end
	return desc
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

local function readAccessoryFields(desc, fields)
	local byField = {}
	local idSet = {}
	for _, field in ipairs(fields) do
		local okRead, csv = pcall(function() return desc[field] end)
		if not okRead then
			return nil, nil, "bad_field_" .. tostring(field)
		end
		local list = {}
		local seen = {}
		for _, id in ipairs(splitCsv(csv)) do
			if not seen[id] then
				seen[id] = true
				list[#list + 1] = id
				idSet[id] = true
			end
		end
		byField[field] = list
	end
	return byField, idSet, nil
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
-- AppearanceReconciler: stateless baseline-plus-target derived-state reconciler.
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
		_accessoryFields = collectAccessoryFields(allow),
		_maxEquipped = o.maxEquipped or allow.MAX_EQUIPPED or 8,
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
		_baselineDesc = nil,
		_baselineFields = nil,
		_baselineSet = nil,
		_baselineChar = nil,
		_baselineHum = nil,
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

function AppearanceReconciler:_clearBaseline()
	if self._baselineDesc then
		destroyDesc(self._baselineDesc)
		self._baselineDesc = nil
	end
	self._baselineFields = nil
	self._baselineSet = nil
	self._baselineChar = nil
	self._baselineHum = nil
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

function AppearanceReconciler:_captureBaseline(hum, char, token)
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
	local byField, idSet, rErr = readAccessoryFields(desc, self._accessoryFields)
	if rErr or not byField or not idSet then
		destroyDesc(desc)
		return "error", rErr or "bad_baseline_fields"
	end
	self:_clearBaseline()
	self._baselineDesc = desc
	self._baselineFields = byField
	self._baselineSet = idSet
	self._baselineChar = char
	self._baselineHum = hum
	return "ok", nil
end

function AppearanceReconciler:_buildTarget(desiredSet)
	local fieldLists = {}
	local fieldSeen = {}
	local targetSet = {}
	for _, field in ipairs(self._accessoryFields) do
		local list = {}
		local seen = {}
		for _, id in ipairs(self._baselineFields[field] or {}) do
			if not seen[id] then
				seen[id] = true
				list[#list + 1] = id
				targetSet[id] = true
			end
		end
		fieldLists[field] = list
		fieldSeen[field] = seen
	end

	local sortedDesired = {}
	for aid in pairs(desiredSet) do
		sortedDesired[#sortedDesired + 1] = aid
	end
	table.sort(sortedDesired)

	local pendingAdds = {}
	local addedCount = 0
	for _, aid in ipairs(sortedDesired) do
		if addedCount >= self._maxEquipped then
			break
		end
		local info = self._EquipAllowlist.get(aid)
		if info then
			addedCount += 1
			local field = info.descriptionField
			local list = fieldLists[field]
			local seen = fieldSeen[field]
			if list and seen and not seen[info.assetIdStr] then
				seen[info.assetIdStr] = true
				list[#list + 1] = info.assetIdStr
			end
			targetSet[info.assetIdStr] = true
			if not self._baselineSet[info.assetIdStr] then
				pendingAdds[#pendingAdds + 1] = info.assetIdStr
			end
		end
	end
	return fieldLists, targetSet, pendingAdds
end

function AppearanceReconciler:_buildDescFromBaseline(fieldLists)
	local nextDesc = cloneDesc(self._baselineDesc)
	if not nextDesc then
		return nil, "clone_baseline_failed"
	end
	for _, field in ipairs(self._accessoryFields) do
		local csv = joinCsv(fieldLists[field] or {})
		local okWrite, wErr = pcall(function() nextDesc[field] = csv end)
		if not okWrite then
			destroyDesc(nextDesc)
			return nil, tostring(wErr)
		end
	end
	return nextDesc, nil
end

function AppearanceReconciler:_readActualSet(hum, char, token)
	local desc, gErr = self._getDescription(hum)
	if self._destroyed then
		destroyDesc(desc)
		return "destroyed", nil, nil
	end
	if self._token ~= token or self._dirty or self:_isStaleCharacter(char, hum) then
		destroyDesc(desc)
		return "stale", nil, nil
	end
	if not desc then
		return "error", nil, gErr or "get_description_failed"
	end
	local _, idSet, rErr = readAccessoryFields(desc, self._accessoryFields)
	destroyDesc(desc)
	if rErr or not idSet then
		return "error", nil, rErr or "read_actual_failed"
	end
	return "ok", idSet, nil
end

function AppearanceReconciler:_applyAndVerify(hum, char, token, fieldLists, targetSet)
	local nextDesc, bErr = self:_buildDescFromBaseline(fieldLists)
	if not nextDesc then
		return "error", bErr or "build_desc_failed"
	end
	local aOk, aErr = self._applyDescription(hum, nextDesc)
	destroyDesc(nextDesc)
	if self._destroyed then
		return "destroyed", nil
	end
	if self._token ~= token or self._dirty or self:_isStaleCharacter(char, hum) then
		return "stale", nil
	end
	if not aOk then
		return "error", aErr or "apply_failed"
	end
	local rStatus, actualSet, rErr = self:_readActualSet(hum, char, token)
	if rStatus ~= "ok" then
		return rStatus, rErr
	end
	if setsEqual(actualSet, targetSet) then
		return "ok", nil
	end
	return "error", "not_converged"
end

function AppearanceReconciler:_isolateFailingAdds(hum, char, token, pendingAdds)
	local failing = {}
	local goodSet = {}
	for _, aid in ipairs(pendingAdds) do
		local probeDesired = {}
		for g in pairs(goodSet) do
			probeDesired[g] = true
		end
		probeDesired[aid] = true
		local probeFields, probeTarget = self:_buildTarget(probeDesired)
		local status = self:_applyAndVerify(hum, char, token, probeFields, probeTarget)
		if status == "destroyed" or status == "stale" then
			return status, failing
		elseif status == "error" then
			failing[#failing + 1] = aid
		else
			goodSet[aid] = true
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
			self:_clearBaseline()
			self._failedOnChar = {}
			self._char = char
			self._hum = hum
		end
		if not hum or hErr ~= nil then
			self._running = false
			return
		end

		if self._baselineChar ~= char or self._baselineHum ~= hum or not self._baselineDesc then
			local bStatus = self:_captureBaseline(hum, char, token)
			if bStatus == "destroyed" then
				self._running = false
				return
			elseif bStatus == "stale" then
				if self:_isStaleCharacter(char, hum) then
					self:_clearBaseline()
					self._char = nil
					self._hum = nil
				end
			else
				if bStatus ~= "ok" then
					self._attemptCount += 1
					if self._attemptCount < self._maxAttempts then
						self._running = false
						self:_scheduleRetry()
						return
					end
					self._attemptCount = 0
					self._running = false
					return
				end
			end
		end

		if self._baselineChar == char and self._baselineHum == hum and self._baselineDesc and not self._dirty and self._token == token then
			local desiredList = self._getDesiredIds() or {}
			local desiredSet = {}
			for _, aid in ipairs(desiredList) do
				local info = self._EquipAllowlist.get(aid)
				if info and not self._failedOnChar[info.assetIdStr] then
					desiredSet[info.assetIdStr] = true
				end
			end

			local fieldLists, targetSet, pendingAdds = self:_buildTarget(desiredSet)
			local rStatus, actualSet = self:_readActualSet(hum, char, token)
			if rStatus == "destroyed" then
				self._running = false
				return
			elseif rStatus == "stale" then
				if self:_isStaleCharacter(char, hum) then
					self:_clearBaseline()
					self._char = nil
					self._hum = nil
				end
			elseif rStatus == "ok" and setsEqual(actualSet, targetSet) then
				self._attemptCount = 0
				if not self._dirty and self._token == token then
					self._running = false
					return
				end
			else
				local status, err
				if rStatus ~= "ok" then
					status, err = "error", "read_actual_failed"
				else
					status, err = self:_applyAndVerify(hum, char, token, fieldLists, targetSet)
				end
				if status == "destroyed" then
					self._running = false
					return
				elseif status == "stale" then
					if self:_isStaleCharacter(char, hum) then
						self:_clearBaseline()
						self._char = nil
						self._hum = nil
					end
				elseif status == "ok" then
					self._attemptCount = 0
					if not self._dirty and self._token == token then
						self._running = false
						return
					end
				else
					self._attemptCount += 1
					if self._attemptCount < self._maxAttempts then
						self._running = false
						self:_scheduleRetry()
						return
					end
					self._attemptCount = 0
					if #pendingAdds == 0 then
						-- Detach-only or baseline-only mismatch: never unequip baseline items.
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
								self:_clearBaseline()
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
			self:_clearBaseline()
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
				self:_clearBaseline()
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

function AppearanceReconciler:destroy()
	if self._destroyed then return end
	self._destroyed = true
	self._token += 1
	self:_cancelRetry()
	self:unbindCharacterEvents()
	self:_clearBaseline()
	self._char = nil
	self._hum = nil
	self._failedOnChar = {}
end

EquipService.AppearanceReconciler = table.freeze(AppearanceReconciler)

return table.freeze(EquipService)
'''


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lint-only", action="store_true")
    args = ap.parse_args()

    if args.lint_only:
        xml_text = open(CANONICAL_PATH, "r", encoding="utf-8").read()
        assert not lint_no_runservice_child_lookup(xml_text)
        assert not lint_label_font_keys(xml_text)
        assert "CCLocalEarnedSwordpack" not in get_script_source(xml_text, "TicketDeckV4")
        eq_src = get_script_source(xml_text, "EquipService")
        assert "_appliedIds" not in eq_src, "_appliedIds must be completely removed"
        print("Lint OK: v2.0.2 stateless baseline reconciler")
        return

    assert os.path.exists(BACKUP_PATH), f"Backup missing: {BACKUP_PATH}"
    backup_sha = sha256_file(BACKUP_PATH)
    assert backup_sha == EXPECTED_BACKUP_SHA, f"Backup SHA mismatch: {backup_sha}"
    print(f"Verified backup SHA: {backup_sha}")

    xml_text = open(BACKUP_PATH, "r", encoding="utf-8").read()

    xml_text, o_len, n_len = replace_script_cdata(xml_text, "EquipService", lambda _: EQUIP_SERVICE_SRC, "EquipService")
    print(f"Patched CDATA: EquipService ({o_len} -> {n_len} bytes)")

    post_rs = lint_no_runservice_child_lookup(xml_text)
    assert not post_rs, f"RunService violations: {post_rs}"
    post_font = lint_label_font_keys(xml_text)
    assert not post_font, f"Font key violations: {post_font}"
    td_src = get_script_source(xml_text, "TicketDeckV4")
    assert "CCLocalEarnedSwordpack" not in td_src, "Old client-local Swordpack attach still present!"
    eq_src = get_script_source(xml_text, "EquipService")
    assert "_appliedIds" not in eq_src, "_appliedIds must be completely removed"
    print("Post-fix lint OK: 0 RunService child lookups, 0 invalid font keys, 0 CCLocalEarnedSwordpack, 0 _appliedIds")

    ET.fromstring(xml_text)
    tmp_path = CANONICAL_PATH + ".tmp"
    with open(tmp_path, "w", encoding="utf-8") as f:
        f.write(xml_text)
    os.replace(tmp_path, CANONICAL_PATH)

    new_sha = sha256_file(CANONICAL_PATH)
    n_scripts = extract_sources(CANONICAL_PATH, PLACE_SOURCES_PATH)
    print(f"Wrote canonical v2.0.2 SHA: {new_sha}")
    print(f"Extracted {n_scripts} scripts to {PLACE_SOURCES_PATH}")


if __name__ == "__main__":
    main()
