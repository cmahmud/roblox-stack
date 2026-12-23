#!/usr/bin/env python3
"""Offline CDATA-only patcher: Case Clicker Final v1.9.5 -> v2.0 RC6 (server-authoritative Equip).

Generates ServerScriptService/Config/EquipAllowlist directly from the place's
RewardPools/Data01..08 cross-checked against L7CatalogueData01..09, the 63
partnerImageHold IDs in CCLiveCatalogueL9, and pending ID 335133696.

Replaces the client-only Swordpack torso attach with server-authoritative
EquipService using Humanoid:GetAppliedDescription() + ApplyDescription on R6.
"""
import argparse
import hashlib
import os
import re
import xml.etree.ElementTree as ET
from collections import Counter

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v1.9.5 - verified before RC6 server equip.rbxlx")
EXPECTED_BACKUP_SHA = "707f64417dd3951005f84b893d28985decf75d3e02e20c4e0c088f4dc4aec7ec"
CANONICAL_PATH = os.path.join(ROOT, "Studio Test Build", "Case Clicker - Final.rbxlx")
PLACE_SOURCES_PATH = os.path.join(ROOT, "Evidence", "place_sources.luau")

SUPPORTED_TYPES = {
    8: ("HatAccessory", "Hat"),
    41: ("HairAccessory", "Hair"),
    42: ("FaceAccessory", "Face"),
    43: ("NeckAccessory", "Neck"),
    44: ("ShouldersAccessory", "Shoulder"),
    45: ("FrontAccessory", "Front"),
    46: ("BackAccessory", "Back"),
    47: ("WaistAccessory", "Waist"),
}
PENDING_IDS = ("335133696",)
MAX_EQUIPPED = 8  # 1 per supported rigid accessory slot type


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
        eq = "=" * 2
        while f"]{eq}]" in src:
            eq += "="
        lines.append(f'\t["{path}"] = [{eq}[\n{src}\n]{eq}],')
    lines.append("}")
    tmp = out_path + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    os.replace(tmp, out_path)
    return len(entries)


def lint_no_runservice_child_lookup(xml_text):
    root = ET.fromstring(xml_text)
    alias_re = re.compile(r'local\s+([A-Za-z_][A-Za-z0-9_]*)\s*=\s*game:GetService\(\s*["\']RunService["\']\s*\)')
    bad_methods = r'(?:WaitForChild|FindFirstChild|FindFirstChildWhichIsA|FindFirstChildOfClass|GetChildren|GetDescendants)'
    violations = []
    for item in root.iter("Item"):
        props = item.find("Properties")
        if props is None:
            continue
        name_el = props.find("./string[@name='Name']")
        src_el = props.find("./ProtectedString[@name='Source']")
        if name_el is None or src_el is None:
            continue
        src = src_el.text or ""
        aliases = set(alias_re.findall(src))
        if not aliases:
            continue
        call_re = re.compile(r'\b(' + '|'.join(re.escape(a) for a in aliases) + r')\s*:\s*' + bad_methods + r'\s*\(')
        for lineno, line in enumerate(src.splitlines(), 1):
            if line.lstrip().startswith("--"):
                continue
            for m in call_re.finditer(line):
                violations.append((name_el.text, lineno, m.group(0), line.strip()))
    return violations


def lint_label_font_keys(xml_text):
    root = ET.fromstring(xml_text)
    violations = []
    fonts_re = re.compile(r'local\s+fonts\s*=\s*\{([^}]+)\}')
    label_re = re.compile(r'\blabel\s*\([^,]+,[^,]+,[^,]+,\s*["\']([^"\']+)["\']')
    for item in root.iter("Item"):
        props = item.find("Properties")
        if props is None:
            continue
        name_el = props.find("./string[@name='Name']")
        src_el = props.find("./ProtectedString[@name='Source']")
        if name_el is None or src_el is None:
            continue
        src = src_el.text or ""
        fm = fonts_re.search(src)
        if not fm:
            continue
        valid_keys = set(re.findall(r'\b([A-Za-z_][A-Za-z0-9_]*)\s*=', fm.group(1)))
        for lineno, line in enumerate(src.splitlines(), 1):
            if line.lstrip().startswith("--"):
                continue
            for m in label_re.finditer(line):
                fk = m.group(1)
                if fk not in valid_keys:
                    violations.append((name_el.text, lineno, fk, line.strip()))
    return violations


def generate_equip_allowlist(xml_text):
    l9_src = get_script_source(xml_text, "CCLiveCatalogueL9")
    m = re.search(r'partnerImageHold\s*=\s*table\.freeze\(\{([^}]+)\}\)', l9_src)
    assert m, "partnerImageHold not found in CCLiveCatalogueL9"
    partner_holds = sorted(set(re.findall(r'"(\d+)"', m.group(1))), key=int)
    assert len(partner_holds) == 63, f"Expected 63 partner holds, got {len(partner_holds)}"
    hold_set = set(partner_holds)
    pending_set = set(PENDING_IDS)

    cat_re = re.compile(r'^\s*\{"(\d+)","((?:\\.|[^"\\])*)",(\d+),', re.M)
    cat_types = {}
    cat_excluded = Counter()
    for i in range(1, 10):
        csrc = get_script_source(xml_text, f"L7CatalogueData0{i}")
        for cm in cat_re.finditer(csrc):
            aid, _, atype = cm.group(1), cm.group(2), int(cm.group(3))
            cat_types[aid] = atype
            if atype not in SUPPORTED_TYPES:
                cat_excluded[atype] += 1

    pool_re = re.compile(r'\{"(\d+)","((?:\\.|[^"\\])*)",(\d+),(\d+),(\d+)\}')
    eligible = []
    counts = Counter()
    excluded_in_pool = Counter()
    for i in range(1, 9):
        psrc = get_script_source(xml_text, f"Data0{i}")
        for pm in pool_re.finditer(psrc):
            aid, name, atype = pm.group(1), pm.group(2), int(pm.group(3))
            assert cat_types.get(aid) == atype, f"AssetTypeId mismatch for {aid}: pool={atype} cat={cat_types.get(aid)}"
            if aid in hold_set:
                excluded_in_pool["partner_hold"] += 1
                continue
            if aid in pending_set:
                excluded_in_pool["pending"] += 1
                continue
            if atype not in SUPPORTED_TYPES:
                excluded_in_pool[f"type_{atype}"] += 1
                continue
            eligible.append((aid, atype))
            counts[atype] += 1

    eligible.sort(key=lambda x: int(x[0]))
    assert eligible, "Empty allowlist!"
    assert not any(aid in hold_set or aid in pending_set for aid, _ in eligible)

    # Emit compact server-only Lua module
    lines = [
        "-- ServerScriptService/Config/EquipAllowlist.luau",
        "-- GENERATED by Evidence/build_rc6_v20.py from RewardPools/Data01..08 + L7CatalogueData01..09.",
        "-- Server-only allowlist of code-eligible rigid accessories supported by HumanoidDescription.",
        "-- Excludes: Gear (19), Classic face (18), layered clothing (67/68/72),",
        "-- 63 partner holds, pending ID 335133696, and any ID flagged unavailable.",
        "-- Verification status: code-eligible is NOT Studio visual-fit verified.",
        "-- Only Swordpack (19398258) is tracked as the prior v1.2 earned-equip baseline target",
        "-- pending RC6 server-path Studio signoff.",
        "local EquipAllowlist = {}",
        "",
        f"EquipAllowlist.MAX_EQUIPPED = {MAX_EQUIPPED} -- max 1 per supported rigid accessory slot type",
        "",
        "local FIELD_BY_TYPE = table.freeze({",
    ]
    for t in sorted(SUPPORTED_TYPES):
        field, slot = SUPPORTED_TYPES[t]
        lines.append(f'\t[{t}] = "{field}", -- {slot}')
    lines.append("})")
    lines.append("")
    lines.append("local SLOT_BY_TYPE = table.freeze({")
    for t in sorted(SUPPORTED_TYPES):
        _, slot = SUPPORTED_TYPES[t]
        lines.append(f'\t[{t}] = "{slot}",')
    lines.append("})")
    lines.append("")
    lines.append("local PARTNER_HOLDS = table.freeze({")
    for i in range(0, len(partner_holds), 6):
        chunk = ", ".join(f'["{aid}"] = true' for aid in partner_holds[i:i+6])
        lines.append(f"\t{chunk},")
    lines.append("})")
    lines.append("")
    lines.append("local PENDING_IDS = table.freeze({")
    for aid in PENDING_IDS:
        lines.append(f'\t["{aid}"] = true,')
    lines.append("})")
    lines.append("")
    lines.append("local UNAVAILABLE_IDS = table.freeze({})")
    lines.append("")
    lines.append("local STUDIO_VERIFIED = table.freeze({")
    lines.append('\t-- Add IDs here ONLY after live official Studio R6 fit verification.')
    lines.append('\t-- ["19398258"] = true, -- Swordpack: prior v1.2 target; RC6 server fit pending Studio check')
    lines.append("})")
    lines.append("")
    lines.append("local LEGACY_TARGETS = table.freeze({")
    lines.append('\t["19398258"] = true, -- Swordpack (BackAccessory, AssetTypeId 46)')
    lines.append("})")
    lines.append("")
    lines.append("local COUNTS = table.freeze({")
    lines.append(f"\ttotal = {len(eligible)},")
    for t in sorted(SUPPORTED_TYPES):
        _, slot = SUPPORTED_TYPES[t]
        lines.append(f"\t[{t}] = {counts[t]}, -- {slot}")
    lines.append(f"\texcludedPartnerHolds = {len(partner_holds)},")
    lines.append(f"\texcludedPending = {len(PENDING_IDS)},")
    lines.append(f"\texcludedCatalogueNonAccessory = {sum(cat_excluded.values())},")
    lines.append("})")
    lines.append("")
    lines.append("-- Compact map: [assetIdStr] = assetTypeId")
    lines.append("local ASSET_TYPES = table.freeze({")
    for i in range(0, len(eligible), 8):
        chunk = ", ".join(f'["{aid}"]={atype}' for aid, atype in eligible[i:i+8])
        lines.append(f"\t{chunk},")
    lines.append("})")
    lines.append("")
    lines.append("local cache = {}")
    lines.append("")
    lines.append("local function normalizeId(assetId)")
    lines.append('\tif type(assetId) == "number" then')
    lines.append('\t\tif assetId ~= assetId or assetId % 1 ~= 0 or assetId < 1 then return nil end')
    lines.append('\t\tassetId = string.format("%.0f", assetId)')
    lines.append("\tend")
    lines.append('\tif type(assetId) ~= "string" or not assetId:match("^%d+$") then return nil end')
    lines.append("\treturn assetId")
    lines.append("end")
    lines.append("")
    lines.append("EquipAllowlist.FIELDS = FIELD_BY_TYPE")
    lines.append("EquipAllowlist.SLOTS = SLOT_BY_TYPE")
    lines.append("EquipAllowlist.PARTNER_HOLDS = PARTNER_HOLDS")
    lines.append("EquipAllowlist.PENDING_IDS = PENDING_IDS")
    lines.append("EquipAllowlist.UNAVAILABLE_IDS = UNAVAILABLE_IDS")
    lines.append("EquipAllowlist.STUDIO_VERIFIED = STUDIO_VERIFIED")
    lines.append("EquipAllowlist.LEGACY_TARGETS = LEGACY_TARGETS")
    lines.append("EquipAllowlist.COUNTS = COUNTS")
    lines.append("")
    lines.append("function EquipAllowlist.isExcluded(assetId)")
    lines.append("\tlocal key = normalizeId(assetId)")
    lines.append('\tif not key then return true, "invalid_id" end')
    lines.append('\tif PARTNER_HOLDS[key] then return true, "partner_hold" end')
    lines.append('\tif PENDING_IDS[key] then return true, "pending" end')
    lines.append('\tif UNAVAILABLE_IDS[key] then return true, "unavailable" end')
    lines.append("\treturn false, nil")
    lines.append("end")
    lines.append("")
    lines.append("function EquipAllowlist.get(assetId)")
    lines.append("\tlocal key = normalizeId(assetId)")
    lines.append("\tif not key then return nil end")
    lines.append("\tif PARTNER_HOLDS[key] or PENDING_IDS[key] or UNAVAILABLE_IDS[key] then return nil end")
    lines.append("\tlocal assetTypeId = ASSET_TYPES[key]")
    lines.append("\tif not assetTypeId then return nil end")
    lines.append("\tlocal field = FIELD_BY_TYPE[assetTypeId]")
    lines.append("\tif not field then return nil end")
    lines.append("\tlocal hit = cache[key]")
    lines.append("\tif hit then return hit end")
    lines.append("\tlocal entry = table.freeze({")
    lines.append("\t\tassetId = tonumber(key),")
    lines.append("\t\tassetIdStr = key,")
    lines.append("\t\tassetTypeId = assetTypeId,")
    lines.append("\t\tdescriptionField = field,")
    lines.append("\t\tslot = SLOT_BY_TYPE[assetTypeId],")
    lines.append("\t\tr6 = true,")
    lines.append("\t\tr15 = false,")
    lines.append("\t\tstudioVerified = STUDIO_VERIFIED[key] == true,")
    lines.append('\t\tverification = STUDIO_VERIFIED[key] == true and "Studio-verified" or "code-eligible",')
    lines.append("\t\tlegacyTarget = LEGACY_TARGETS[key] == true,")
    lines.append("\t})")
    lines.append("\tcache[key] = entry")
    lines.append("\treturn entry")
    lines.append("end")
    lines.append("")
    lines.append("return table.freeze(EquipAllowlist)")
    lua_src = "\n".join(lines) + "\n"
    return lua_src, dict(counts), len(eligible), dict(cat_excluded), dict(excluded_in_pool)


EQUIP_SERVICE_SRC = """-- ServerScriptService/Services/EquipService.luau
-- Server-authoritative R6 accessory equip/unequip via HumanoidDescription.
-- Enforces EquipAllowlist, max 1 equipped item per accessory slot type,
-- MAX_EQUIPPED cap, atomic state updates (no state change on ApplyDescription failure),
-- detach on sell/rebirth, and re-apply on respawn (CharacterAdded) and rejoin.
local EquipService = {}
EquipService.__index = EquipService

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
	if not player then return nil, "no_player" end
	local char = explicitChar or player.Character
	if not char then return nil, "no_character" end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return nil, "no_character" end
	if hum.Health ~= nil and hum.Health <= 0 then return nil, "no_character" end
	if Enum and Enum.HumanoidRigType and hum.RigType ~= nil and hum.RigType ~= Enum.HumanoidRigType.R6 then
		return nil, "rig_unsupported"
	end
	return hum, nil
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

function EquipService.new(deps)
	local d = deps or {}
	local allow = assert(d.EquipAllowlist, "EquipService requires EquipAllowlist")
	return setmetatable({
		_EquipAllowlist = allow,
		_InventoryService = assert(d.InventoryService, "EquipService requires InventoryService"),
		_maxEquipped = d.maxEquipped or allow.MAX_EQUIPPED or 8,
		_getHumanoid = d.getHumanoid or defaultGetHumanoid,
		_getDescription = d.getDescription or defaultGetDescription,
		_applyDescription = d.applyDescription or defaultApplyDescription,
		_requireCharacter = d.requireCharacter == true,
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
	for _, row in pairs(profile.inventory) do
		if row.assetId == assetIdStr and row.quantity and row.quantity >= 1 then
			return row
		end
	end
	return nil
end

function EquipService:_resolveHumanoid(player, explicitChar)
	if player == nil and not self._requireCharacter then
		return nil, nil -- pure headless unit test without player/character
	end
	local hum, err = self._getHumanoid(player, explicitChar)
	if not hum then
		return nil, err or "no_character"
	end
	return hum, nil
end

function EquipService:_applyFieldChanges(humanoid, changes)
	local desc, dErr = self._getDescription(humanoid)
	if not desc then
		return false, tostring(dErr or "get_description_failed")
	end
	for field, spec in pairs(changes) do
		local list = splitCsv(desc[field])
		if spec.remove and next(spec.remove) then
			list = withoutIds(list, spec.remove)
		end
		if spec.add and not containsId(list, spec.add) then
			list[#list + 1] = spec.add
		end
		desc[field] = joinCsv(list)
	end
	local ok, aErr = self._applyDescription(humanoid, desc)
	destroyDesc(desc)
	if not ok then
		return false, tostring(aErr or "apply_failed")
	end
	return true, nil
end

function EquipService:equip(profile, stackId, player)
	local row = self._InventoryService:get(profile, stackId)
	if not row or row.quantity < 1 then
		return false, "NOT_FOUND"
	end
	local allowed = self._EquipAllowlist.get(row.assetId)
	if not allowed then
		return false, "EQUIP_NOT_ALLOWED", "This item cannot be worn."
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

	local hum, hErr = self:_resolveHumanoid(player)
	if hErr == "rig_unsupported" then
		return false, "EQUIP_RIG_UNSUPPORTED", "Wear requires an R6 character."
	elseif hErr then
		return false, "EQUIP_NO_CHARACTER", "Character is not ready yet."
	end

	if hum then
		local removeSet = {}
		if oldInfo then removeSet[oldInfo.assetIdStr] = true end
		-- Also ensure no duplicate copy of this same asset ID remains
		removeSet[allowed.assetIdStr] = true
		local changes = {
			[allowed.descriptionField] = {
				remove = removeSet,
				add = allowed.assetIdStr,
			},
		}
		local ok, aErr = self:_applyFieldChanges(hum, changes)
		if not ok then
			return false, "EQUIP_APPLY_FAILED", "Couldn't apply this accessory right now."
		end
	end

	-- Atomic state commit ONLY after ApplyDescription succeeds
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

function EquipService:unequip(profile, stackId, player)
	local hum, hErr = self:_resolveHumanoid(player)
	if stackId == nil then
		if hum then
			local changes = {}
			for _, aid in ipairs(profile.equipped) do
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
			if next(changes) then
				local ok = self:_applyFieldChanges(hum, changes)
				if not ok then
					return false, "EQUIP_APPLY_FAILED", "Couldn't remove accessories right now."
				end
			end
		end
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
	if hum and info and (row.equipped or containsId(profile.equipped, info.assetIdStr)) then
		local ok = self:_applyFieldChanges(hum, {
			[info.descriptionField] = { remove = { [info.assetIdStr] = true } },
		})
		if not ok then
			return false, "EQUIP_APPLY_FAILED", "Couldn't remove this accessory right now."
		end
	end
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

-- Post-commit character cleanup after Sell (last copy) or Rebirth reset.
-- Never mutates economy state; best-effort ApplyDescription removal.
function EquipService:detachFromCharacter(player, assetIds, explicitChar)
	if type(assetIds) ~= "table" or #assetIds == 0 then
		return true, 0
	end
	local hum = self:_resolveHumanoid(player, explicitChar)
	if not hum then
		return false, 0
	end
	local changes = {}
	local count = 0
	for _, aid in ipairs(assetIds) do
		local info = self._EquipAllowlist.get(aid)
		if info then
			local entry = changes[info.descriptionField]
			if not entry then
				entry = { remove = {} }
				changes[info.descriptionField] = entry
			end
			entry.remove[info.assetIdStr] = true
			count += 1
		end
	end
	if count == 0 then return true, 0 end
	local ok = self:_applyFieldChanges(hum, changes)
	return ok, count
end

-- Re-apply persisted equipped set on respawn (CharacterAdded) or rejoin.
-- Sanitizes stale/disallowed/unowned entries and enforces 1 per slot + MAX_EQUIPPED.
function EquipService:reapplyProfile(profile, player, explicitChar)
	if not profile then return false, "no_profile" end
	local validIds = {}
	local usedSlots = {}
	local validSet = {}
	for _, rawId in ipairs(profile.equipped or {}) do
		local info = self._EquipAllowlist.get(rawId)
		local row = info and self:_findRowByAssetId(profile, info.assetIdStr) or nil
		if info and row and not usedSlots[info.descriptionField] and #validIds < self._maxEquipped then
			usedSlots[info.descriptionField] = info.assetIdStr
			validIds[#validIds + 1] = info.assetIdStr
			validSet[info.assetIdStr] = true
		end
	end
	-- Keep inventory row flags in sync with sanitized equipped set
	for _, row in pairs(profile.inventory) do
		if row.equipped and (not row.assetId or not validSet[row.assetId]) then
			row.equipped = false
		elseif row.assetId and validSet[row.assetId] then
			row.equipped = true
		end
	end
	profile.equipped = validIds
	if #validIds == 0 then
		return true, nil, 0
	end
	local hum, hErr = self:_resolveHumanoid(player, explicitChar)
	if not hum then
		return false, hErr or "no_character", 0
	end
	local changes = {}
	for _, aid in ipairs(validIds) do
		local info = self._EquipAllowlist.get(aid)
		changes[info.descriptionField] = {
			remove = { [info.assetIdStr] = true },
			add = info.assetIdStr,
		}
	end
	local ok, aErr = self:_applyFieldChanges(hum, changes)
	if not ok then
		return false, aErr or "apply_failed", 0
	end
	return true, nil, #validIds
end

return table.freeze(EquipService)
"""


def patch_protocol(src):
    src = replace_once(
        src,
        '\tEQUIP_NOT_ALLOWED = "EQUIP_NOT_ALLOWED",',
        '''\tEQUIP_NOT_ALLOWED = "EQUIP_NOT_ALLOWED",
\tEQUIP_APPLY_FAILED = "EQUIP_APPLY_FAILED",
\tEQUIP_NO_CHARACTER = "EQUIP_NO_CHARACTER",
\tEQUIP_RIG_UNSUPPORTED = "EQUIP_RIG_UNSUPPORTED",
\tEQUIP_CAP_REACHED = "EQUIP_CAP_REACHED",''',
        "Protocol.Codes equip codes",
    )
    src = replace_once(
        src,
        '\tEQUIP_NOT_ALLOWED = "This item cannot be equipped yet.",',
        '''\tEQUIP_NOT_ALLOWED = "This item cannot be worn.",
\tEQUIP_APPLY_FAILED = "Couldn't apply this accessory right now.",
\tEQUIP_NO_CHARACTER = "Character is not ready yet.",
\tEQUIP_RIG_UNSUPPORTED = "Wear requires an R6 character.",
\tEQUIP_CAP_REACHED = "Maximum accessories equipped.",''',
        "Protocol.Messages equip messages",
    )
    src = replace_once(
        src,
        '\tRequestSnapshot = table.freeze({ minInterval = 1.0 }),',
        '''\tRequestSnapshot = table.freeze({ minInterval = 1.0 }),
\tEquip = table.freeze({ burst = 4, refillPerSec = 2 }),''',
        "Protocol.RateLimits.Equip",
    )
    return src


def patch_inventory_service(src):
    src = replace_once(
        src,
        '\t\t_onMutate = d.onMutate,\n\t\t_maxStacks = d.maxStacks or (d.Protocol and d.Protocol.MAX_INVENTORY_STACKS) or 1949,',
        '\t\t_EquipAllowlist = d.EquipAllowlist,\n\t\t_onMutate = d.onMutate,\n\t\t_maxStacks = d.maxStacks or (d.Protocol and d.Protocol.MAX_INVENTORY_STACKS) or 1949,',
        "InventoryService EquipAllowlist dep",
    )
    src = replace_once(
        src,
        '\t\t\tlocked = row.locked,\n\t\t\tequipped = row.equipped,\n\t\t\trecent = row.recent,\n\t\t},\n\t}\nend\n\nfunction InventoryService:quoteSell',
        '\t\t\tlocked = row.locked,\n\t\t\tequipped = row.equipped,\n\t\t\tequippable = self._EquipAllowlist ~= nil and self._EquipAllowlist.get(row.assetId) ~= nil,\n\t\t\trecent = row.recent,\n\t\t},\n\t}\nend\n\nfunction InventoryService:quoteSell',
        "InventoryService setLock equippable",
    )
    src = replace_once(
        src,
        '\t\t\tlocked = remainingRow.locked,\n\t\t\tequipped = remainingRow.equipped,\n\t\t\trecent = remainingRow.recent,\n\t\t} or nil,',
        '\t\t\tlocked = remainingRow.locked,\n\t\t\tequipped = remainingRow.equipped,\n\t\t\tequippable = self._EquipAllowlist ~= nil and self._EquipAllowlist.get(remainingRow.assetId) ~= nil,\n\t\t\trecent = remainingRow.recent,\n\t\t} or nil,',
        "InventoryService sell equippable",
    )
    src = replace_once(
        src,
        '''\tif next(removedEquipped) then
\t\tlocal keepEquipped = {}
\t\tfor _, assetId in ipairs(profile.equipped) do
\t\t\tif not removedEquipped[assetId] then
\t\t\t\tkeepEquipped[#keepEquipped + 1] = assetId
\t\t\tend
\t\tend
\t\tprofile.equipped = keepEquipped
\tend
\ttouch(self, profile)
end''',
        '''\tlocal removedList = {}
\tif next(removedEquipped) then
\t\tlocal keepEquipped = {}
\t\tfor _, assetId in ipairs(profile.equipped) do
\t\t\tif not removedEquipped[assetId] then
\t\t\t\tkeepEquipped[#keepEquipped + 1] = assetId
\t\t\tend
\t\tend
\t\tprofile.equipped = keepEquipped
\t\tfor assetId in pairs(removedEquipped) do
\t\t\tremovedList[#removedList + 1] = assetId
\t\tend
\tend
\ttouch(self, profile)
\treturn removedList
end''',
        "InventoryService rebirthReset returns removedList",
    )
    return src


def patch_economy_service(src):
    src = replace_once(
        src,
        '\t\t_InventoryService = assert(d.InventoryService, "EconomyService requires InventoryService"),',
        '\t\t_InventoryService = assert(d.InventoryService, "EconomyService requires InventoryService"),\n\t\t_EquipAllowlist = d.EquipAllowlist,',
        "EconomyService EquipAllowlist dep",
    )
    src = replace_once(
        src,
        '''\tlocal invRow = grantedRow and {
\t\tid = grantedRow.id,
\t\tcatalogueId = grantedRow.catalogueId,
\t\tassetId = grantedRow.assetId,
\t\tname = grantedRow.name,
\t\trarity = grantedRow.rarity,
\t\tvalue = grantedRow.value,
\t\tquantity = grantedRow.quantity,
\t\tlocked = grantedRow.locked,
\t\tequipped = grantedRow.equipped,
\t\trecent = grantedRow.recent,
\t} or nil''',
        '''\tlocal isEquippable = grantedRow ~= nil and self._EquipAllowlist ~= nil and self._EquipAllowlist.get(grantedRow.assetId) ~= nil
\tlocal invRow = grantedRow and {
\t\tid = grantedRow.id,
\t\tcatalogueId = grantedRow.catalogueId,
\t\tassetId = grantedRow.assetId,
\t\tname = grantedRow.name,
\t\trarity = grantedRow.rarity,
\t\tvalue = grantedRow.value,
\t\tquantity = grantedRow.quantity,
\t\tlocked = grantedRow.locked,
\t\tequipped = grantedRow.equipped,
\t\tequippable = isEquippable,
\t\trecent = grantedRow.recent,
\t} or nil''',
        "EconomyService invRow equippable",
    )
    return src


def patch_rebirth_service(src):
    src = replace_once(
        src,
        '\tself._InventoryService:rebirthReset(profile)',
        '\tlocal unequippedAssetIds = self._InventoryService:rebirthReset(profile)',
        "RebirthService capture unequippedAssetIds",
    )
    src = replace_once(
        src,
        '\t\tstateRev = profile.stateRev or 0,\n\t\tsnapshot = snapshot,\n\t}',
        '\t\tstateRev = profile.stateRev or 0,\n\t\tunequippedAssetIds = unequippedAssetIds,\n\t\tsnapshot = snapshot,\n\t}',
        "RebirthService return unequippedAssetIds",
    )
    return src


def patch_player_data_service(src):
    src = replace_once(
        src,
        '\t\t_Protocol = d.Protocol,\n\t\t_Q3Credits = d.Q3Credits,',
        '\t\t_Protocol = d.Protocol,\n\t\t_EquipAllowlist = d.EquipAllowlist,\n\t\t_Q3Credits = d.Q3Credits,',
        "PlayerDataService EquipAllowlist dep",
    )
    src = replace_once(
        src,
        '\t\t\tlocked = row.locked,\n\t\t\tequipped = row.equipped,\n\t\t\trecent = row.recent,\n\t\t}',
        '\t\t\tlocked = row.locked,\n\t\t\tequipped = row.equipped,\n\t\t\tequippable = self._EquipAllowlist ~= nil and self._EquipAllowlist.get(row.assetId) ~= nil,\n\t\t\trecent = row.recent,\n\t\t}',
        "PlayerDataService snapshot equippable",
    )
    return src


def patch_net_router(src):
    src = replace_once(
        src,
        'function NetRouter:handle(userId, endpoint, payload, overrideRng)',
        'function NetRouter:handle(userId, endpoint, payload, overrideRng, ctx)',
        "NetRouter:handle ctx arg",
    )
    src = replace_once(
        src,
        '''\telseif endpoint == "Equip" then
\t\tif type(payload) ~= "table" or not hasOnlyKeys(payload, { stackId = true, requestId = true }) then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tif not isFiniteInt(payload.stackId) or payload.stackId < 1 then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tlocal rl = P.RateLimits.Default
\t\tif not checkTokenBucket(profile, "Equip", rl.burst, rl.refillPerSec, now) then
\t\t\treturn P.err(C.RATE_LIMITED)
\t\tend
\t\tlocal ok, errCode, data = self._EquipService:equip(profile, payload.stackId)
\t\treturn toResult(self, ok, errCode, data, data)

\telseif endpoint == "Unequip" then
\t\tif type(payload) ~= "table" or not hasOnlyKeys(payload, { stackId = true, requestId = true }) then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tif payload.stackId ~= nil and (not isFiniteInt(payload.stackId) or payload.stackId < 1) then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tlocal rl = P.RateLimits.Default
\t\tif not checkTokenBucket(profile, "Unequip", rl.burst, rl.refillPerSec, now) then
\t\t\treturn P.err(C.RATE_LIMITED)
\t\tend
\t\tlocal ok, errCode, data = self._EquipService:unequip(profile, payload.stackId)
\t\treturn toResult(self, ok, errCode, data, data)''',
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
        "NetRouter Equip/Unequip rate limit & player ctx",
    )
    return src


def patch_bootstrap(src):
    src = replace_once(
        src,
        '''\tregistry = registry,
\tLootRng = LootRng,
\tQtyQuote = QtyQuote,
\tClickFormula = ClickFormula,
\tQ3Credits = Q3Credits,
\tInventoryService = inventory,
})''',
        '''\tregistry = registry,
\tLootRng = LootRng,
\tQtyQuote = QtyQuote,
\tClickFormula = ClickFormula,
\tQ3Credits = Q3Credits,
\tInventoryService = inventory,
\tEquipAllowlist = EquipAllowlist,
})''',
        "Bootstrap EconomyService EquipAllowlist",
    )
    src = replace_once(
        src,
        '''\tQtyQuote = QtyQuote,
\tRebirthArith = RebirthArith,
})''',
        '''\tQtyQuote = QtyQuote,
\tRebirthArith = RebirthArith,
\tEquipAllowlist = EquipAllowlist,
})''',
        "Bootstrap InventoryService EquipAllowlist",
    )
    src = replace_once(
        src,
        '''\tProtocol = Protocol,
\tQ3Credits = Q3Credits,''',
        '''\tProtocol = Protocol,
\tEquipAllowlist = EquipAllowlist,
\tQ3Credits = Q3Credits,''',
        "Bootstrap PlayerDataService EquipAllowlist",
    )
    src = replace_once(
        src,
        'local playerJoinGen = {}',
        'local playerJoinGen = {}\nlocal playerCharConns = {}',
        "Bootstrap playerCharConns",
    )
    src = replace_once(
        src,
        '''\t\tsendStreamDirect(player, playerData:snapshot(profile), "snapshot")
\tend
end''',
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
\t\tend
\tend
end''',
        "Bootstrap CharacterAdded & rejoin reapply",
    )
    src = replace_once(
        src,
        '\tplayerJoinGen[player] = nil\n\tplayerData:cancelJoin(uid, leavingGen)',
        '\tplayerJoinGen[player] = nil\n\tif playerCharConns[player] then\n\t\tplayerCharConns[player]:Disconnect()\n\t\tplayerCharConns[player] = nil\n\tend\n\tplayerData:cancelJoin(uid, leavingGen)',
        "Bootstrap cleanup playerCharConns",
    )
    src = replace_once(
        src,
        '\t\tlocal res = router:handle(uid, name, payload)',
        '\t\tlocal res = router:handle(uid, name, payload, nil, { player = player })',
        "Bootstrap pass player ctx to router",
    )
    src = replace_once(
        src,
        '''\t\telseif name == "RebirthCommit" then
\t\t\tlocal kind = (res and res.ok and res.delta) and "snapshot" or "delta"
\t\t\tsendAckStream(player, name, res, reqId, kind)
\t\telse
\t\t\tsendAckStream(player, name, res, reqId, "delta")
\t\tend''',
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
        "Bootstrap detach on Sell/RebirthCommit",
    )
    return src


SERVER_EARNED_WEAR_LUA = """\tinv.earnedWear=(function()
\t\t-- RC6: server-authoritative EquipService presenter (events-only + StateDelta ack).
\t\tlocal M={}
\t\tlocal inFlight={}
\t\tlocal function setWearState(code)
\t\t\tif sf:GetAttribute("InventoryWearState")~=code then sf:SetAttribute("InventoryWearState",code) end
\t\tend
\t\tlocal function reportWear(code,message,ok)
\t\t\tsetWearState(code)
\t\t\tif inv.earnedWearNotice then inv.earnedWearNotice(message,ok) end
\t\tend
\t\tfunction M.supported(row)
\t\t\treturn row~=nil and row.quantity~=nil and row.quantity>0 and row.equippable==true
\t\tend
\t\tfunction M.loading(row)
\t\t\treturn row~=nil and inFlight[row.id]==true
\t\tend
\t\tfunction M.reconcile()
\t\t\t-- Server handles detach/re-apply on sell, rebirth, respawn, and rejoin.
\t\t\tfor id in pairs(inFlight) do
\t\t\t\tif not data:get(id) then inFlight[id]=nil end
\t\t\tend
\t\tend
\t\tfunction M.toggle(row)
\t\t\tif not row then return end
\t\t\tif not M.supported(row) then
\t\t\t\treportWear("unavailable","Can't wear this item.",false)
\t\t\t\treturn
\t\t\tend
\t\t\tlocal id=row.id
\t\t\tif inFlight[id] then return end
\t\t\tlocal endpoint=row.equipped and "Unequip" or "Equip"
\t\t\tlocal reqId=newRequestId("equip")
\t\t\tinFlight[id]=true
\t\t\treportWear("loading",nil,true)
\t\t\tawaitIntent(endpoint,{stackId=id,requestId=reqId},{
\t\t\t\trequestId=reqId,
\t\t\t\tcallback=function(ack)
\t\t\t\t\tinFlight[id]=nil
\t\t\t\t\tif ack and ack.ok then
\t\t\t\t\t\tlocal nowRow=data:get(id)
\t\t\t\t\t\tlocal worn=nowRow and nowRow.equipped==true
\t\t\t\t\t\treportWear(worn and "equipped" or "removed",worn and "Equipped." or "Unequipped.",true)
\t\t\t\t\telse
\t\t\t\t\t\tlocal msg=(ack and type(ack.message)=="string" and ack.message~="") and ack.message or "Couldn't update wear."
\t\t\t\t\t\treportWear("unavailable",msg,false)
\t\t\t\t\tend
\t\t\t\tend,
\t\t\t})
\t\tend
\t\treturn M
\tend)()"""


def patch_ticket_deck_v4(src):
    # 1. Replace client-only Swordpack earnedWear block with server-authoritative adapter
    start_marker = '\tinv.earnedWear=(function()\n\t\tlocal id=19398258'
    end_marker = '\t\treturn M\n\tend)()\n\tlocal catalogueView'
    s_idx = src.find(start_marker)
    assert s_idx != -1, "TicketDeckV4 earnedWear start not found"
    e_idx = src.find(end_marker, s_idx)
    assert e_idx != -1, "TicketDeckV4 earnedWear end not found"
    src = src[:s_idx] + SERVER_EARNED_WEAR_LUA + '\n\tlocal catalogueView' + src[e_idx + len(end_marker):]

    # 2. Copy equippable in InventoryModel:applyServerRow (both existing and new branches)
    src = replace_once(
        src,
        '''        existing.locked=raw.locked==true
        existing.equipped=raw.equipped==true
        existing.recent=tonumber(raw.recent) or 0''',
        '''        existing.locked=raw.locked==true
        existing.equipped=raw.equipped==true
        if raw.equippable~=nil then existing.equippable=raw.equippable==true end
        existing.recent=tonumber(raw.recent) or 0''',
        "TicketDeckV4 applyServerRow existing equippable",
    )
    src = replace_once(
        src,
        '''            locked=raw.locked==true,
            equipped=raw.equipped==true,
            recent=tonumber(raw.recent) or 0,''',
        '''            locked=raw.locked==true,
            equipped=raw.equipped==true,
            equippable=raw.equippable==true,
            recent=tonumber(raw.recent) or 0,''',
        "TicketDeckV4 applyServerRow new equippable",
    )

    # 3. Also apply msg.unequippedRow on slot-replacement deltas
    src = replace_once(
        src,
        '''\tif type(msg.invRow)=="table" and inventorySurface.rebirthData then
\t\tlocal invData=inventorySurface.rebirthData()
\t\tif invData and invData.applyServerRow then
\t\t\tinvData:applyServerRow(msg.invRow)
\t\t\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\t\tend''',
        '''\tif type(msg.invRow)=="table" and inventorySurface.rebirthData then
\t\tlocal invData=inventorySurface.rebirthData()
\t\tif invData and invData.applyServerRow then
\t\t\tif type(msg.unequippedRow)=="table" then invData:applyServerRow(msg.unequippedRow) end
\t\t\tinvData:applyServerRow(msg.invRow)
\t\t\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\t\tend''',
        "TicketDeckV4 applyStreamMessage unequippedRow",
    )

    # 4. Update Inventory footer label "Local wear" -> "Server wear"
    assert src.count('"Local wear"') == 2, f"Expected 2 'Local wear', got {src.count('\"Local wear\"')}"
    src = src.replace('"Local wear"', '"Server wear"')

    # 5. Reward window: show Equip/Unequip button next to Keep for eligible unsold reward
    src = replace_once(
        src,
        '''\t\t\taction("Keep","KEEP",rightStart,half,C("CFBBF6"),onColor,function()
\t\t\t\tif ready() then award("Kept",k,token,value) end
\t\t\tend,keySize)''',
        '''\t\t\tlocal invData=inventorySurface.rebirthData and inventorySurface.rebirthData() or nil
\t\t\tlocal rewardRow=invData and currentStack and invData:get(currentStack.id) or nil
\t\t\tlocal canEquipReward=not sold and rewardRow~=nil and rewardRow.equippable==true and inventorySurface.earnedWear~=nil
\t\t\tif canEquipReward then
\t\t\t\tlocal eqW=math.floor((half-gap)/2)
\t\t\t\tlocal keepW=half-gap-eqW
\t\t\t\tlocal eqLoading=inventorySurface.earnedWear.loading(rewardRow)
\t\t\t\tlocal eqLabel=eqLoading and "..." or (rewardRow.equipped and "UNEQUIP" or "EQUIP")
\t\t\t\tlocal eqBg=rewardRow.equipped and C("C8F7D9") or C("84E4A0")
\t\t\t\taction("RewardEquip",eqLabel,rightStart,eqW,eqBg,onColor,function()
\t\t\t\t\tif not ready() or not inventorySurface.earnedWear then return end
\t\t\t\t\tinventorySurface.earnedWear.toggle(rewardRow)
\t\t\t\t\tif valid("Reward") then showReward(false) end
\t\t\t\tend,math.min(keySize,20))
\t\t\t\taction("Keep","KEEP",rightStart+eqW+gap,keepW,C("CFBBF6"),onColor,function()
\t\t\t\t\tif ready() then award("Kept",k,token,value) end
\t\t\t\tend,math.min(keySize,20))
\t\t\telse
\t\t\t\taction("Keep","KEEP",rightStart,half,C("CFBBF6"),onColor,function()
\t\t\t\t\tif ready() then award("Kept",k,token,value) end
\t\t\t\tend,keySize)
\t\t\tend''',
        "TicketDeckV4 reward window Equip/Unequip button",
    )

    # 6. Refresh active Reward window when equip delta arrives
    src = replace_once(
        src,
        '''\tinv.earnedWearNotice=function(message,ok)
\t\tif not inv.active then return end
\t\tpaint(false);report()
\t\tif message then notice(message,ok);sound(ok and "kept" or "tick") end
\tend''',
        '''\tinv.earnedWearNotice=function(message,ok)
\t\tif inv.active then
\t\t\tpaint(false);report()
\t\t\tif message then notice(message,ok);sound(ok and "kept" or "tick") end
\t\tend
\t\tif active("Reward") and showReward then
\t\t\tshowReward(false)
\t\tend
\tend''',
        "TicketDeckV4 earnedWearNotice refresh Reward",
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
        print("Lint OK: RC6")
        return

    assert os.path.exists(BACKUP_PATH), f"Backup missing: {BACKUP_PATH}"
    backup_sha = sha256_file(BACKUP_PATH)
    assert backup_sha == EXPECTED_BACKUP_SHA, f"Backup SHA mismatch: {backup_sha}"
    print(f"Verified backup SHA: {backup_sha}")

    xml_text = open(BACKUP_PATH, "r", encoding="utf-8").read()

    allow_src, counts, total, cat_excluded, pool_excluded = generate_equip_allowlist(xml_text)
    print(f"Generated EquipAllowlist: {total} code-eligible items (counts={sorted(counts.items())})")
    print(f"  Catalogue non-accessory excluded: {sorted(cat_excluded.items())} (total {sum(cat_excluded.values())})")
    print(f"  Pool excluded: {pool_excluded}")

    patches = [
        ("Protocol", patch_protocol),
        ("EquipAllowlist", lambda _: allow_src),
        ("EquipService", lambda _: EQUIP_SERVICE_SRC),
        ("InventoryService", patch_inventory_service),
        ("EconomyService", patch_economy_service),
        ("RebirthService", patch_rebirth_service),
        ("PlayerDataService", patch_player_data_service),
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
    print(f"Wrote canonical v2.0 RC6 SHA: {new_sha}")
    print(f"Extracted {n_scripts} scripts to {PLACE_SOURCES_PATH}")


if __name__ == "__main__":
    main()
