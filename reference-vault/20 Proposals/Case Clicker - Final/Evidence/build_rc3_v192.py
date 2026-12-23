#!/usr/bin/env python3
"""Offline CDATA-only patcher: Case Clicker Final v1.9.1 -> v1.9.2 (RC3 final review fixes).

Fixes:
  - P1 Rapid rejoin reuses a departing profile: key in-memory profiles by
    (userId, joinGen:lockToken); never reuse an unloading profile; new joins
    wait (bounded) for the old unload's final save + lock release to finish,
    then load fresh from the DataStore; old unload removes only its own entry.
  - P1 Oversized decimal values silently reset: strict safe-integer / digit-length
    validation (MAX_SAFE = 9007199254740991) for every numeric/decimal field
    BEFORE claiming the lock; out-of-range records are treated as corrupt
    (quarantine, no write, kick); deserialization errors instead of defaulting.
  - P3 Error redaction misses short identifiers: redact any key=value / key: value
    for keys matching (user|uid|id|token|key|session|job) case-insensitive, plus
    any digit run >= 4 and GUID patterns.
"""
import argparse
import hashlib
import os
import xml.etree.ElementTree as ET

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v1.9.1 - verified before final RC3 fixes.rbxlx")
EXPECTED_BACKUP_SHA = "154b53bbf2adfb36c0d870a5a4457db9791152e166144a157379a5b75b0e66f5"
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
        while f"]{eq}]" in src:
            eq += "="
        lines.append(f'\t["{path}"] = [{eq}[\n{src}\n]{eq}],')
    lines.append("}\n")
    with open(out_path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    return len(entries)


def patch_player_data_service(src):
    # Header version note
    src = replace_once(
        src,
        "-- RC3 v1.9.1 Schema v1 profile store with pluggable DataStoreAdapter (real DataStoreService",
        "-- RC3 v1.9.2 Schema v1 profile store with pluggable DataStoreAdapter (real DataStoreService",
        "PDS.header",
    )

    # Constants: safe integer / decimal limits + bounded unload wait
    src = replace_once(
        src,
        "PlayerDataService.FRACTION_SCALE = 1000000000",
        (
            "PlayerDataService.FRACTION_SCALE = 1000000000\n"
            "PlayerDataService.MAX_SAFE = 9007199254740991\n"
            "PlayerDataService.UNLOAD_WAIT_SECONDS = 5\n"
            "PlayerDataService.UNLOAD_WAIT_POLL_SECONDS = 0.05"
        ),
        "PDS.constants",
    )

    # Strict numeric / decimal helpers (P1 oversized decimals)
    src = replace_once(
        src,
        (
            "local function isNonNegInt(v)\n"
            "\treturn isFiniteNumber(v) and v >= 0 and math.floor(v) == v\n"
            "end\n"
            "\n"
            "local function isPosInt(v)\n"
            "\treturn isFiniteNumber(v) and v >= 1 and math.floor(v) == v\n"
            "end\n"
            "\n"
            "local function isNonNegWholeValue(v)\n"
            "\tif isNonNegInt(v) then\n"
            "\t\treturn true\n"
            "\tend\n"
            "\tif type(v) == \"string\" then\n"
            "\t\treturn v:match(\"^%d+$\") ~= nil\n"
            "\tend\n"
            "\treturn false\n"
            "end\n"
            "\n"
            "local function isPosWholeValue(v)\n"
            "\tif isPosInt(v) then\n"
            "\t\treturn true\n"
            "\tend\n"
            "\tif type(v) == \"string\" then\n"
            "\t\tlocal clean = v:match(\"^%d+$\")\n"
            "\t\tif clean then\n"
            "\t\t\tlocal n = tonumber(clean)\n"
            "\t\t\treturn n ~= nil and n >= 1\n"
            "\t\tend\n"
            "\tend\n"
            "\treturn false\n"
            "end"
        ),
        (
            "local MAX_SAFE = 9007199254740991\n"
            "local MAX_SAFE_STR = \"9007199254740991\"\n"
            "local MAX_SAFE_DIGITS = #MAX_SAFE_STR\n"
            "local MAX_RAW_DECIMAL_LEN = 32\n"
            "\n"
            "local function isNonNegInt(v)\n"
            "\treturn isFiniteNumber(v) and v >= 0 and v <= MAX_SAFE and math.floor(v) == v\n"
            "end\n"
            "\n"
            "local function isPosInt(v)\n"
            "\treturn isFiniteNumber(v) and v >= 1 and v <= MAX_SAFE and math.floor(v) == v\n"
            "end\n"
            "\n"
            "local function parseStrictWholeDecimal(v, minVal, maxVal)\n"
            "\tlocal lo = minVal or 0\n"
            "\tlocal hi = maxVal or MAX_SAFE\n"
            "\tif type(v) == \"number\" then\n"
            "\t\tif not isFiniteNumber(v) or math.floor(v) ~= v or v < lo or v > hi then\n"
            "\t\t\treturn nil\n"
            "\t\tend\n"
            "\t\treturn v\n"
            "\tend\n"
            "\tif type(v) == \"string\" then\n"
            "\t\tif #v == 0 or #v > MAX_RAW_DECIMAL_LEN or not v:match(\"^%d+$\") then\n"
            "\t\t\treturn nil\n"
            "\t\tend\n"
            "\t\tlocal stripped = v:gsub(\"^0+\", \"\")\n"
            "\t\tif stripped == \"\" then\n"
            "\t\t\tstripped = \"0\"\n"
            "\t\tend\n"
            "\t\tif #stripped > MAX_SAFE_DIGITS then\n"
            "\t\t\treturn nil\n"
            "\t\tend\n"
            "\t\tif #stripped == MAX_SAFE_DIGITS and stripped > MAX_SAFE_STR then\n"
            "\t\t\treturn nil\n"
            "\t\tend\n"
            "\t\tlocal n = tonumber(stripped)\n"
            "\t\tif not n or not isFiniteNumber(n) or math.floor(n) ~= n or n < lo or n > hi then\n"
            "\t\t\treturn nil\n"
            "\t\tend\n"
            "\t\treturn n\n"
            "\tend\n"
            "\treturn nil\n"
            "end\n"
            "\n"
            "local function isNonNegWholeValue(v)\n"
            "\treturn parseStrictWholeDecimal(v, 0, MAX_SAFE) ~= nil\n"
            "end\n"
            "\n"
            "local function isPosWholeValue(v)\n"
            "\treturn parseStrictWholeDecimal(v, 1, MAX_SAFE) ~= nil\n"
            "end\n"
            "\n"
            "local function requireWholeDecimal(raw, fieldName, minVal, maxVal)\n"
            "\tlocal n = parseStrictWholeDecimal(raw, minVal, maxVal)\n"
            "\tassert(n ~= nil, \"deserializeProfile invalid numeric field: \" .. tostring(fieldName))\n"
            "\treturn n\n"
            "end"
        ),
        "PDS.strict_numeric_helpers",
    )

    # Remove superseded permissive parseWholeDecimal helper (no default-on-invalid fallback)
    src = replace_once(
        src,
        (
            "local function parseWholeDecimal(raw, defaultVal)\n"
            "\tif isNonNegInt(raw) then\n"
            "\t\treturn raw\n"
            "\telseif type(raw) == \"string\" then\n"
            "\t\tlocal clean = raw:match(\"^%s*(%d+)%s*$\")\n"
            "\t\tif clean then\n"
            "\t\t\tlocal n = tonumber(clean)\n"
            "\t\t\tif n and isFiniteNumber(n) then\n"
            "\t\t\t\treturn math.floor(n)\n"
            "\t\t\tend\n"
            "\t\tend\n"
            "\tend\n"
            "\treturn defaultVal\n"
            "end\n"
            "\n"
        ),
        "",
        "PDS.remove_permissive_parseWholeDecimal",
    )

    # P3: broader error redaction
    src = replace_once(
        src,
        (
            "local function sanitizeError(raw)\n"
            "\tif raw == nil then\n"
            "\t\treturn \"unknown\"\n"
            "\tend\n"
            "\tlocal s = tostring(raw)\n"
            "\ts = s:gsub(\"[\\0-\\31]+\", \" \")\n"
            "\t-- Redact player/backup/quarantine keys, GUIDs, job IDs, and long numeric identifiers.\n"
            "\ts = s:gsub(\"u_[%w_%-]+\", \"<key>\")\n"
            "\ts = s:gsub(\"%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x\", \"<guid>\")\n"
            "\ts = s:gsub(\"[Jj]ob[Ii][Dd]%s*[=:]%s*[%w_%-]+\", \"job=<redacted>\")\n"
            "\ts = s:gsub(\"https?://%S+\", \"<url>\")\n"
            "\ts = s:gsub(\"%d%d%d%d%d+\", \"<id>\")\n"
            "\tif #s > 120 then\n"
            "\t\ts = s:sub(1, 120) .. \"...\"\n"
            "\tend\n"
            "\treturn s\n"
            "end"
        ),
        (
            "local REDACT_KEY_SUBSTRINGS = { \"user\", \"uid\", \"id\", \"token\", \"key\", \"session\", \"job\" }\n"
            "\n"
            "local function shouldRedactKeyName(keyName)\n"
            "\tlocal lower = string.lower(tostring(keyName))\n"
            "\tfor _, pat in ipairs(REDACT_KEY_SUBSTRINGS) do\n"
            "\t\tif lower:find(pat, 1, true) ~= nil then\n"
            "\t\t\treturn true\n"
            "\t\tend\n"
            "\tend\n"
            "\treturn false\n"
            "end\n"
            "\n"
            "local function sanitizeError(raw)\n"
            "\tif raw == nil then\n"
            "\t\treturn \"unknown\"\n"
            "\tend\n"
            "\tlocal s = tostring(raw)\n"
            "\ts = s:gsub(\"[\\0-\\31]+\", \" \")\n"
            "\t-- Redact URLs, player/backup/quarantine keys, and GUIDs first.\n"
            "\ts = s:gsub(\"https?://%S+\", \"<url>\")\n"
            "\ts = s:gsub(\"u_[%w_%-]+\", \"<key>\")\n"
            "\ts = s:gsub(\"%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x\", \"<guid>\")\n"
            "\t-- Redact any key=value / key: value for identifier-like keys (case-insensitive).\n"
            "\ts = s:gsub(\"([%a_][%w_]*)(%s*[=:]%s*)([\\\"']?)([^%s,;}\\\"']+)([\\\"']?)\", function(k, sep, q1, v, q2)\n"
            "\t\tif shouldRedactKeyName(k) then\n"
            "\t\t\treturn k .. sep .. \"<redacted>\"\n"
            "\t\tend\n"
            "\t\treturn k .. sep .. q1 .. v .. q2\n"
            "\tend)\n"
            "\t-- Redact any remaining digit run >= 4.\n"
            "\ts = s:gsub(\"%d%d%d%d+\", \"<id>\")\n"
            "\tif #s > 120 then\n"
            "\t\ts = s:sub(1, 120) .. \"...\"\n"
            "\tend\n"
            "\treturn s\n"
            "end"
        ),
        "PDS.sanitizeError",
    )

    # Strict validateV0Record nested checks
    src = replace_once(
        src,
        (
            "\tif record.wallet ~= nil and type(record.wallet) ~= \"table\" then\n"
            "\t\treturn false, \"v0_wallet\"\n"
            "\tend\n"
            "\tif record.rebirth ~= nil and type(record.rebirth) ~= \"table\" then\n"
            "\t\treturn false, \"v0_rebirth\"\n"
            "\tend"
        ),
        (
            "\tif record.wallet ~= nil then\n"
            "\t\tif type(record.wallet) ~= \"table\" then\n"
            "\t\t\treturn false, \"v0_wallet\"\n"
            "\t\tend\n"
            "\t\tif record.wallet.balance ~= nil and not isNonNegWholeValue(record.wallet.balance) then\n"
            "\t\t\treturn false, \"v0_wallet_balance\"\n"
            "\t\tend\n"
            "\t\tif record.wallet.tickets ~= nil and not isNonNegWholeValue(record.wallet.tickets) then\n"
            "\t\t\treturn false, \"v0_wallet_tickets\"\n"
            "\t\tend\n"
            "\t\tif record.wallet.fraction ~= nil and (not isNonNegInt(record.wallet.fraction) or record.wallet.fraction >= PlayerDataService.FRACTION_SCALE) then\n"
            "\t\t\treturn false, \"v0_wallet_fraction\"\n"
            "\t\tend\n"
            "\tend\n"
            "\tif record.rebirth ~= nil then\n"
            "\t\tif type(record.rebirth) ~= \"table\" then\n"
            "\t\t\treturn false, \"v0_rebirth\"\n"
            "\t\tend\n"
            "\t\tif record.rebirth.count ~= nil and not isNonNegWholeValue(record.rebirth.count) then\n"
            "\t\t\treturn false, \"v0_rebirth_count\"\n"
            "\t\tend\n"
            "\tend"
        ),
        "PDS.validateV0Record_nested",
    )

    # Validate optional inventory row value field in validateV1Record
    src = replace_once(
        src,
        (
            "\t\tlocal rec = row.r ~= nil and row.r or row.recent\n"
            "\t\tif rec ~= nil and not isNonNegWholeValue(rec) then\n"
            "\t\t\treturn false, \"inventory_recent\"\n"
            "\t\tend"
        ),
        (
            "\t\tlocal rec = row.r ~= nil and row.r or row.recent\n"
            "\t\tif rec ~= nil and not isNonNegWholeValue(rec) then\n"
            "\t\t\treturn false, \"inventory_recent\"\n"
            "\t\tend\n"
            "\t\tif row.v ~= nil and not isNonNegWholeValue(row.v) then\n"
            "\t\t\treturn false, \"inventory_value\"\n"
            "\t\tend"
        ),
        "PDS.validateV1Record_row_value",
    )

    # builtInMigration0To1: never substitute defaults for present-but-invalid numeric fields
    src = replace_once(
        src,
        (
            "\tout.wallet = {\n"
            "\t\tbalance = tostring(parseWholeDecimal(balance, 10000)),\n"
            "\t\ttickets = tostring(parseWholeDecimal(tickets, 0)),\n"
            "\t\tfraction = math.clamp(parseWholeDecimal(fraction, 0), 0, PlayerDataService.FRACTION_SCALE - 1),\n"
            "\t}\n"
            "\tout.rebirth = { count = parseWholeDecimal(rebirthCount, 0) }"
        ),
        (
            "\tlocal mBalance = assert(parseStrictWholeDecimal(balance, 0, MAX_SAFE), \"migration0To1 invalid balance\")\n"
            "\tlocal mTickets = assert(parseStrictWholeDecimal(tickets, 0, MAX_SAFE), \"migration0To1 invalid tickets\")\n"
            "\tlocal mFraction = assert(parseStrictWholeDecimal(fraction, 0, PlayerDataService.FRACTION_SCALE - 1), \"migration0To1 invalid fraction\")\n"
            "\tlocal mRebirth = assert(parseStrictWholeDecimal(rebirthCount, 0, MAX_SAFE), \"migration0To1 invalid rebirth\")\n"
            "\tout.wallet = {\n"
            "\t\tbalance = tostring(mBalance),\n"
            "\t\ttickets = tostring(mTickets),\n"
            "\t\tfraction = mFraction,\n"
            "\t}\n"
            "\tout.rebirth = { count = mRebirth }"
        ),
        "PDS.builtInMigration0To1_strict",
    )

    # Profile keying state in constructor (P1 rapid rejoin)
    src = replace_once(
        src,
        (
            "\t\t_profiles = {},\n"
            "\t\t_loadErrors = {},\n"
            "\t\t_joinGens = {},\n"
            "\t\t_activeJoins = {},"
        ),
        (
            "\t\t_profiles = {},\n"
            "\t\t_activeGen = {},\n"
            "\t\t_unloading = {},\n"
            "\t\t_loadErrors = {},\n"
            "\t\t_joinGens = {},\n"
            "\t\t_activeJoins = {},\n"
            "\t\t_unloadWaitSeconds = d.unloadWaitSeconds or PlayerDataService.UNLOAD_WAIT_SECONDS,\n"
            "\t\t_unloadWaitPollSeconds = d.unloadWaitPollSeconds or PlayerDataService.UNLOAD_WAIT_POLL_SECONDS,"
        ),
        "PDS.constructor_profile_keying",
    )

    # Profile entry helpers right after isJoinActive
    src = replace_once(
        src,
        (
            "function PlayerDataService:isJoinActive(userId, joinGen)\n"
            "\tif joinGen == nil then\n"
            "\t\treturn self._activeJoins[userId] ~= nil\n"
            "\tend\n"
            "\treturn self._activeJoins[userId] == joinGen\n"
            "end"
        ),
        (
            "function PlayerDataService:isJoinActive(userId, joinGen)\n"
            "\tif joinGen == nil then\n"
            "\t\treturn self._activeJoins[userId] ~= nil\n"
            "\tend\n"
            "\treturn self._activeJoins[userId] == joinGen\n"
            "end\n"
            "\n"
            "function PlayerDataService:_profileEntryKey(joinGen, lockToken)\n"
            "\treturn tostring(joinGen or 0) .. \":\" .. tostring(lockToken or \"local\")\n"
            "end\n"
            "\n"
            "function PlayerDataService:_getActiveProfile(userId)\n"
            "\tlocal bucket = self._profiles[userId]\n"
            "\tlocal activeKey = self._activeGen[userId]\n"
            "\tif not bucket or not activeKey then\n"
            "\t\treturn nil\n"
            "\tend\n"
            "\tlocal profile = bucket[activeKey]\n"
            "\tif not profile or profile.unloading then\n"
            "\t\treturn nil\n"
            "\tend\n"
            "\tlocal unloadingBucket = self._unloading[userId]\n"
            "\tif unloadingBucket and unloadingBucket[activeKey] then\n"
            "\t\treturn nil\n"
            "\tend\n"
            "\treturn profile\n"
            "end\n"
            "\n"
            "function PlayerDataService:_setActiveProfile(userId, profile)\n"
            "\tlocal bucket = self._profiles[userId]\n"
            "\tif not bucket then\n"
            "\t\tbucket = {}\n"
            "\t\tself._profiles[userId] = bucket\n"
            "\tend\n"
            "\tlocal entryKey = self:_profileEntryKey(profile.joinGen, profile.lockToken)\n"
            "\tprofile._entryKey = entryKey\n"
            "\tprofile.unloading = false\n"
            "\tbucket[entryKey] = profile\n"
            "\tself._activeGen[userId] = entryKey\n"
            "\treturn entryKey\n"
            "end\n"
            "\n"
            "function PlayerDataService:_findProfileEntry(userId, opts)\n"
            "\tlocal bucket = self._profiles[userId]\n"
            "\tif not bucket then\n"
            "\t\treturn nil, nil\n"
            "\tend\n"
            "\tlocal o = opts or {}\n"
            "\tif o.profile then\n"
            "\t\tlocal ek = o.profile._entryKey\n"
            "\t\tif ek and bucket[ek] == o.profile then\n"
            "\t\t\treturn ek, o.profile\n"
            "\t\tend\n"
            "\t\tfor k, p in pairs(bucket) do\n"
            "\t\t\tif p == o.profile then\n"
            "\t\t\t\treturn k, p\n"
            "\t\t\tend\n"
            "\t\tend\n"
            "\t\treturn nil, nil\n"
            "\tend\n"
            "\tif o.joinGen ~= nil or o.lockToken ~= nil then\n"
            "\t\tfor k, p in pairs(bucket) do\n"
            "\t\t\tlocal genOk = (o.joinGen == nil) or (p.joinGen == o.joinGen)\n"
            "\t\t\tlocal tokOk = (o.lockToken == nil) or (p.lockToken == o.lockToken)\n"
            "\t\t\tif genOk and tokOk then\n"
            "\t\t\t\treturn k, p\n"
            "\t\t\tend\n"
            "\t\tend\n"
            "\t\treturn nil, nil\n"
            "\tend\n"
            "\tlocal activeKey = self._activeGen[userId]\n"
            "\tif activeKey and bucket[activeKey] then\n"
            "\t\treturn activeKey, bucket[activeKey]\n"
            "\tend\n"
            "\treturn nil, nil\n"
            "end\n"
            "\n"
            "function PlayerDataService:_removeProfileEntry(userId, entryKey)\n"
            "\tif not entryKey then\n"
            "\t\treturn\n"
            "\tend\n"
            "\tlocal bucket = self._profiles[userId]\n"
            "\tif bucket then\n"
            "\t\tbucket[entryKey] = nil\n"
            "\t\tif next(bucket) == nil then\n"
            "\t\t\tself._profiles[userId] = nil\n"
            "\t\tend\n"
            "\tend\n"
            "\tlocal unloadingBucket = self._unloading[userId]\n"
            "\tif unloadingBucket then\n"
            "\t\tunloadingBucket[entryKey] = nil\n"
            "\t\tif next(unloadingBucket) == nil then\n"
            "\t\t\tself._unloading[userId] = nil\n"
            "\t\tend\n"
            "\tend\n"
            "\tif self._activeGen[userId] == entryKey then\n"
            "\t\tself._activeGen[userId] = nil\n"
            "\tend\n"
            "end\n"
            "\n"
            "function PlayerDataService:_hasUnloading(userId)\n"
            "\tlocal unloadingBucket = self._unloading[userId]\n"
            "\treturn unloadingBucket ~= nil and next(unloadingBucket) ~= nil\n"
            "end\n"
            "\n"
            "function PlayerDataService:_waitForUnloadingAsync(userId, timeoutSec, hasDeparted)\n"
            "\tif not self:_hasUnloading(userId) then\n"
            "\t\treturn true, nil\n"
            "\tend\n"
            "\tlocal waitBudget = timeoutSec or self._unloadWaitSeconds\n"
            "\tlocal poll = self._unloadWaitPollSeconds\n"
            "\tif poll <= 0 then poll = 0.05 end\n"
            "\tlocal deadline = self._clock() + waitBudget\n"
            "\tlocal maxSteps = math.max(10, math.ceil(waitBudget / poll) + 2)\n"
            "\tlocal steps = 0\n"
            "\twhile self:_hasUnloading(userId) do\n"
            "\t\tif hasDeparted and hasDeparted() then\n"
            "\t\t\treturn false, \"PLAYER_LEFT\"\n"
            "\t\tend\n"
            "\t\tif self._clock() >= deadline or steps >= maxSteps then\n"
            "\t\t\treturn false, \"UNLOAD_TIMEOUT\"\n"
            "\t\tend\n"
            "\t\tsteps += 1\n"
            "\t\tself:_wait(poll)\n"
            "\tend\n"
            "\treturn true, nil\n"
            "end"
        ),
        "PDS.profile_key_helpers",
    )

    # Studio-only load() uses keyed storage
    src = replace_once(
        src,
        (
            "function PlayerDataService:load(userId, opts)\n"
            "\tif not self._isStudio then\n"
            "\t\treturn nil\n"
            "\tend\n"
            "\tlocal existing = self._profiles[userId]\n"
            "\tif existing then return existing end\n"
            "\tlocal profile = self:createProfile(userId, opts)\n"
            "\tself._profiles[userId] = profile\n"
            "\treturn profile\n"
            "end"
        ),
        (
            "function PlayerDataService:load(userId, opts)\n"
            "\tif not self._isStudio then\n"
            "\t\treturn nil\n"
            "\tend\n"
            "\tlocal existing = self:_getActiveProfile(userId)\n"
            "\tif existing then return existing end\n"
            "\tlocal profile = self:createProfile(userId, opts)\n"
            "\tprofile.joinGen = (opts and opts.joinGen) or self._activeJoins[userId] or self:beginJoin(userId)\n"
            "\tprofile.lockToken = profile.lockToken or \"local\"\n"
            "\tself:_setActiveProfile(userId, profile)\n"
            "\treturn profile\n"
            "end"
        ),
        "PDS.load_studio_keyed",
    )

    # deserializeProfile: never substitute defaults for present-but-invalid numeric fields
    src = replace_once(
        src,
        "\tprofile.saveSeq = parseWholeDecimal(record.saveSeq, 0)",
        "\tprofile.saveSeq = (record.saveSeq ~= nil) and requireWholeDecimal(record.saveSeq, \"saveSeq\", 0, MAX_SAFE) or 0",
        "PDS.deserialize_saveSeq",
    )
    src = replace_once(
        src,
        (
            "\tlocal w = record.wallet\n"
            "\tprofile.wallet.balance = parseWholeDecimal(w.balance, 0)\n"
            "\tprofile.wallet.tickets = parseWholeDecimal(w.tickets, 0)\n"
            "\tprofile.wallet.fraction = math.clamp(parseWholeDecimal(w.fraction, 0), 0, PlayerDataService.FRACTION_SCALE - 1)\n"
            "\n"
            "\tprofile.rebirth.count = parseWholeDecimal(record.rebirth.count, 0)"
        ),
        (
            "\tlocal w = record.wallet\n"
            "\tprofile.wallet.balance = requireWholeDecimal(w.balance, \"wallet.balance\", 0, MAX_SAFE)\n"
            "\tprofile.wallet.tickets = requireWholeDecimal(w.tickets, \"wallet.tickets\", 0, MAX_SAFE)\n"
            "\tprofile.wallet.fraction = requireWholeDecimal(w.fraction, \"wallet.fraction\", 0, PlayerDataService.FRACTION_SCALE - 1)\n"
            "\n"
            "\tprofile.rebirth.count = requireWholeDecimal(record.rebirth.count, \"rebirth.count\", 0, MAX_SAFE)"
        ),
        "PDS.deserialize_wallet_rebirth",
    )
    src = replace_once(
        src,
        "\tq3.charges = parseWholeDecimal(record.q3.charges, 0)",
        "\tq3.charges = requireWholeDecimal(record.q3.charges, \"q3.charges\", 0, MAX_SAFE)",
        "PDS.deserialize_q3_charges",
    )
    src = replace_once(
        src,
        (
            "\t\tlocal qty = parseWholeDecimal(row.q ~= nil and row.q or row.quantity, 0)\n"
            "\t\tlocal regEntry = self._registry and self._registry.byId and self._registry.byId[localId] or nil\n"
            "\t\tlocal rec = parseWholeDecimal(row.r ~= nil and row.r or row.recent, 0)\n"
            "\t\tif rec > maxRecent then maxRecent = rec end\n"
            "\t\tprofile.inventory[localId] = {\n"
            "\t\t\tid = localId,\n"
            "\t\t\tcatalogueId = (regEntry and regEntry.id) or row.cid or tostring(localId),\n"
            "\t\t\tassetId = (regEntry and regEntry.assetId) or row.aid,\n"
            "\t\t\tname = (regEntry and regEntry.name) or row.n or tostring(localId),\n"
            "\t\t\tart = (regEntry and regEntry.art) or row.art,\n"
            "\t\t\trarity = (regEntry and regEntry.rarity) or row.rar or 1,\n"
            "\t\t\tvalue = (regEntry and (regEntry.unitValue or regEntry[3])) or parseWholeDecimal(row.v, 0),"
        ),
        (
            "\t\tlocal rawQty = row.q ~= nil and row.q or row.quantity\n"
            "\t\tlocal qty = requireWholeDecimal(rawQty, \"inventory.quantity\", 1, MAX_SAFE)\n"
            "\t\tlocal regEntry = self._registry and self._registry.byId and self._registry.byId[localId] or nil\n"
            "\t\tlocal rawRec = row.r ~= nil and row.r or row.recent\n"
            "\t\tlocal rec = (rawRec ~= nil) and requireWholeDecimal(rawRec, \"inventory.recent\", 0, MAX_SAFE) or 0\n"
            "\t\tif rec > maxRecent then maxRecent = rec end\n"
            "\t\tlocal itemVal = (regEntry and (regEntry.unitValue or regEntry[3]))\n"
            "\t\tif itemVal == nil then\n"
            "\t\t\titemVal = (row.v ~= nil) and requireWholeDecimal(row.v, \"inventory.value\", 0, MAX_SAFE) or 0\n"
            "\t\tend\n"
            "\t\tprofile.inventory[localId] = {\n"
            "\t\t\tid = localId,\n"
            "\t\t\tcatalogueId = (regEntry and regEntry.id) or row.cid or tostring(localId),\n"
            "\t\t\tassetId = (regEntry and regEntry.assetId) or row.aid,\n"
            "\t\t\tname = (regEntry and regEntry.name) or row.n or tostring(localId),\n"
            "\t\t\tart = (regEntry and regEntry.art) or row.art,\n"
            "\t\t\trarity = (regEntry and regEntry.rarity) or row.rar or 1,\n"
            "\t\t\tvalue = itemVal,"
        ),
        "PDS.deserialize_inventory",
    )
    src = replace_once(
        src,
        (
            "\tprofile.stats = {\n"
            "\t\ttotalClicks = parseWholeDecimal(stats.totalClicks, 0),\n"
            "\t\ttotalOpens = parseWholeDecimal(stats.totalOpens, 0),\n"
            "\t\ttotalSales = parseWholeDecimal(stats.totalSales, 0),\n"
            "\t}\n"
            "\tprofile.receiptCounter = parseWholeDecimal(stats.receiptCounter, 0)"
        ),
        (
            "\tprofile.stats = {\n"
            "\t\ttotalClicks = (stats.totalClicks ~= nil) and requireWholeDecimal(stats.totalClicks, \"stats.totalClicks\", 0, MAX_SAFE) or 0,\n"
            "\t\ttotalOpens = (stats.totalOpens ~= nil) and requireWholeDecimal(stats.totalOpens, \"stats.totalOpens\", 0, MAX_SAFE) or 0,\n"
            "\t\ttotalSales = (stats.totalSales ~= nil) and requireWholeDecimal(stats.totalSales, \"stats.totalSales\", 0, MAX_SAFE) or 0,\n"
            "\t}\n"
            "\tprofile.receiptCounter = (stats.receiptCounter ~= nil) and requireWholeDecimal(stats.receiptCounter, \"stats.receiptCounter\", 0, MAX_SAFE) or 0"
        ),
        "PDS.deserialize_stats",
    )

    # loadAsync: validate joinGen & wait for unloading profile before checking existing
    src = replace_once(
        src,
        (
            "function PlayerDataService:loadAsync(userId, opts)\n"
            "\tlocal o = opts or {}\n"
            "\tlocal existing = self._profiles[userId]\n"
            "\tif existing and existing.loaded and not existing.lockLost and not existing.readOnly then\n"
            "\t\treturn existing, nil\n"
            "\tend\n"
            "\n"
            "\t-- Hosted servers MUST fail closed if persistence is unavailable.\n"
            "\tif self._persistenceUnavailable or (not self._adapter and not self._isStudio) then\n"
            "\t\tself._loadErrors[userId] = {\n"
            "\t\t\tcode = \"SERVICE_UNAVAILABLE\",\n"
            "\t\t\tmessage = PlayerDataService.KICK_SERVICE_UNAVAILABLE,\n"
            "\t\t\tat = self._clock(),\n"
            "\t\t}\n"
            "\t\tself:log(\"error\", \"load_fail\", { reason = \"SERVICE_UNAVAILABLE\" })\n"
            "\t\treturn nil, { code = \"SERVICE_UNAVAILABLE\", message = PlayerDataService.KICK_SERVICE_UNAVAILABLE }\n"
            "\tend\n"
            "\n"
            "\tif not self._adapter then\n"
            "\t\t-- Studio-only in-memory fallback when no adapter was supplied.\n"
            "\t\treturn self:load(userId, o), nil\n"
            "\tend\n"
            "\n"
            "\tlocal joinGen = o.joinGen or self:beginJoin(userId)\n"
            "\tlocal function hasDeparted()\n"
            "\t\tif not self:isJoinActive(userId, joinGen) then\n"
            "\t\t\treturn true\n"
            "\t\tend\n"
            "\t\tif type(o.isPlayerStillPresent) == \"function\" and o.isPlayerStillPresent() == false then\n"
            "\t\t\treturn true\n"
            "\t\tend\n"
            "\t\treturn false\n"
            "\tend"
        ),
        (
            "function PlayerDataService:loadAsync(userId, opts)\n"
            "\tlocal o = opts or {}\n"
            "\n"
            "\t-- Hosted servers MUST fail closed if persistence is unavailable.\n"
            "\tif self._persistenceUnavailable or (not self._adapter and not self._isStudio) then\n"
            "\t\tself._loadErrors[userId] = {\n"
            "\t\t\tcode = \"SERVICE_UNAVAILABLE\",\n"
            "\t\t\tmessage = PlayerDataService.KICK_SERVICE_UNAVAILABLE,\n"
            "\t\t\tat = self._clock(),\n"
            "\t\t}\n"
            "\t\tself:log(\"error\", \"load_fail\", { reason = \"SERVICE_UNAVAILABLE\" })\n"
            "\t\treturn nil, { code = \"SERVICE_UNAVAILABLE\", message = PlayerDataService.KICK_SERVICE_UNAVAILABLE }\n"
            "\tend\n"
            "\n"
            "\tif not self._adapter then\n"
            "\t\t-- Studio-only in-memory fallback when no adapter was supplied.\n"
            "\t\treturn self:load(userId, o), nil\n"
            "\tend\n"
            "\n"
            "\tlocal joinGen = o.joinGen or self:beginJoin(userId)\n"
            "\tlocal function hasDeparted()\n"
            "\t\tif not self:isJoinActive(userId, joinGen) then\n"
            "\t\t\treturn true\n"
            "\t\tend\n"
            "\t\tif type(o.isPlayerStillPresent) == \"function\" and o.isPlayerStillPresent() == false then\n"
            "\t\t\treturn true\n"
            "\t\tend\n"
            "\t\treturn false\n"
            "\tend\n"
            "\n"
            "\t-- Never reuse a departing/unloading profile; wait (bounded) for its final save + lock release.\n"
            "\tif self:_hasUnloading(userId) then\n"
            "\t\tself:log(\"info\", \"load_wait_unloading\", {})\n"
            "\t\tlocal waitOk, waitErr = self:_waitForUnloadingAsync(userId, o.unloadWaitSeconds, hasDeparted)\n"
            "\t\tif not waitOk then\n"
            "\t\t\tif waitErr == \"PLAYER_LEFT\" then\n"
            "\t\t\t\tself:log(\"warn\", \"load_cancelled_departed\", {})\n"
            "\t\t\t\treturn nil, { code = \"PLAYER_LEFT\", message = \"Player left during load.\" }\n"
            "\t\t\tend\n"
            "\t\t\tself._loadErrors[userId] = {\n"
            "\t\t\t\tcode = \"LOCK_CONFLICT\",\n"
            "\t\t\t\tmessage = PlayerDataService.KICK_LOCK_CONFLICT,\n"
            "\t\t\t\tat = self._clock(),\n"
            "\t\t\t}\n"
            "\t\t\tself:log(\"warn\", \"load_unload_timeout\", { reason = \"UNLOAD_TIMEOUT\" })\n"
            "\t\t\treturn nil, { code = \"LOCK_CONFLICT\", message = PlayerDataService.KICK_LOCK_CONFLICT }\n"
            "\t\tend\n"
            "\tend\n"
            "\n"
            "\tlocal existing = self:_getActiveProfile(userId)\n"
            "\tif existing and existing.loaded and not existing.unloading and not existing.lockLost and not existing.readOnly then\n"
            "\t\tlocal sameGen = (o.joinGen ~= nil and existing.joinGen == o.joinGen)\n"
            "\t\t\tor (o.joinGen == nil and self:isJoinActive(userId, existing.joinGen))\n"
            "\t\tif sameGen then\n"
            "\t\t\treturn existing, nil\n"
            "\t\tend\n"
            "\tend"
        ),
        "PDS.loadAsync_head",
    )

    # loadAsync registration uses _setActiveProfile
    src = replace_once(
        src,
        "\tself._profiles[userId] = profile\n\tself:log(\"info\", isNewPlayer and \"load_new\" or \"load_ok\", {",
        "\tself:_setActiveProfile(userId, profile)\n\tself:log(\"info\", isNewPlayer and \"load_new\" or \"load_ok\", {",
        "PDS.loadAsync_register",
    )

    # get() and unload() use keyed storage
    src = replace_once(
        src,
        (
            "function PlayerDataService:get(userId)\n"
            "\treturn self._profiles[userId]\n"
            "end\n"
            "\n"
            "function PlayerDataService:getLoadError(userId)\n"
            "\treturn self._loadErrors[userId]\n"
            "end\n"
            "\n"
            "function PlayerDataService:unload(userId)\n"
            "\tlocal profile = self._profiles[userId]\n"
            "\tself._profiles[userId] = nil\n"
            "\treturn profile\n"
            "end"
        ),
        (
            "function PlayerDataService:get(userId)\n"
            "\treturn self:_getActiveProfile(userId)\n"
            "end\n"
            "\n"
            "function PlayerDataService:getLoadError(userId)\n"
            "\treturn self._loadErrors[userId]\n"
            "end\n"
            "\n"
            "function PlayerDataService:unload(userId, opts)\n"
            "\tlocal entryKey, profile = self:_findProfileEntry(userId, opts)\n"
            "\tif entryKey then\n"
            "\t\tself:_removeProfileEntry(userId, entryKey)\n"
            "\tend\n"
            "\treturn profile\n"
            "end"
        ),
        "PDS.get_and_unload",
    )

    # saveAsync uses o.profile or _getActiveProfile
    src = replace_once(
        src,
        (
            "function PlayerDataService:saveAsync(userId, opts)\n"
            "\tlocal o = opts or {}\n"
            "\tlocal profile = self._profiles[userId]"
        ),
        (
            "function PlayerDataService:saveAsync(userId, opts)\n"
            "\tlocal o = opts or {}\n"
            "\tlocal profile = o.profile or self:_getActiveProfile(userId)"
        ),
        "PDS.saveAsync_profile_lookup",
    )

    # unloadAndSaveAsync, autosaveTick, flushAllAsync use keyed storage
    src = replace_once(
        src,
        (
            "function PlayerDataService:unloadAndSaveAsync(userId, opts)\n"
            "\tlocal profile = self._profiles[userId]\n"
            "\tlocal ok, reason = false, \"NOT_LOADED\"\n"
            "\tif profile and profile.loaded and not profile.loadFailed and not profile.lockLost and not profile.readOnly then\n"
            "\t\tok, reason = self:saveAsync(userId, {\n"
            "\t\t\treleaseLock = true,\n"
            "\t\t\tforce = true,\n"
            "\t\t\tisAutosave = false,\n"
            "\t\t})\n"
            "\telseif profile and (profile.lockLost or profile.readOnly) then\n"
            "\t\tok, reason = false, \"LOCK_LOST\"\n"
            "\tend\n"
            "\tself._profiles[userId] = nil\n"
            "\treturn ok, reason\n"
            "end\n"
            "\n"
            "function PlayerDataService:autosaveTick(now)\n"
            "\tlocal t = now or self._clock()\n"
            "\tlocal saved, skipped, failed = 0, 0, 0\n"
            "\tlocal userIds = {}\n"
            "\tfor uid in pairs(self._profiles) do\n"
            "\t\tuserIds[#userIds + 1] = uid\n"
            "\tend\n"
            "\ttable.sort(userIds)\n"
            "\tfor _, uid in ipairs(userIds) do\n"
            "\t\tlocal profile = self._profiles[uid]\n"
            "\t\tif profile and profile.loaded and not profile.loadFailed and not profile.lockLost and not profile.autosaveStopped and not profile.readOnly and t >= (profile.nextAutosaveAt or 0) then\n"
            "\t\t\tprofile.nextAutosaveAt = t + self._autosaveInterval\n"
            "\t\t\tlocal ok, reason = self:saveAsync(uid, { isAutosave = true, releaseLock = false })\n"
            "\t\t\tif ok and reason == \"OK\" then\n"
            "\t\t\t\tsaved += 1\n"
            "\t\t\telseif ok then\n"
            "\t\t\t\tskipped += 1\n"
            "\t\t\telse\n"
            "\t\t\t\tfailed += 1\n"
            "\t\t\tend\n"
            "\t\tend\n"
            "\tend\n"
            "\treturn { saved = saved, skipped = skipped, failed = failed }\n"
            "end\n"
            "\n"
            "function PlayerDataService:flushAllAsync(opts)\n"
            "\tlocal o = opts or {}\n"
            "\tlocal timeoutSec = o.timeoutSec or (self._isStudio and PlayerDataService.STUDIO_BIND_TO_CLOSE_TIMEOUT or PlayerDataService.BIND_TO_CLOSE_TIMEOUT)\n"
            "\tlocal userIds = {}\n"
            "\tfor uid, profile in pairs(self._profiles) do\n"
            "\t\tif profile and profile.loaded and not profile.loadFailed and not profile.lockLost and not profile.readOnly then\n"
            "\t\t\tuserIds[#userIds + 1] = uid\n"
            "\t\tend\n"
            "\tend"
        ),
        (
            "function PlayerDataService:unloadAndSaveAsync(userId, opts)\n"
            "\tlocal entryKey, profile = self:_findProfileEntry(userId, opts)\n"
            "\tif not entryKey or not profile then\n"
            "\t\treturn false, \"NOT_LOADED\"\n"
            "\tend\n"
            "\t-- Mark unloading and detach from active slot BEFORE yielding on final save + lock release.\n"
            "\tprofile.unloading = true\n"
            "\tprofile.autosaveStopped = true\n"
            "\tlocal unloadingBucket = self._unloading[userId]\n"
            "\tif not unloadingBucket then\n"
            "\t\tunloadingBucket = {}\n"
            "\t\tself._unloading[userId] = unloadingBucket\n"
            "\tend\n"
            "\tunloadingBucket[entryKey] = true\n"
            "\tif self._activeGen[userId] == entryKey then\n"
            "\t\tself._activeGen[userId] = nil\n"
            "\tend\n"
            "\tlocal ok, reason = false, \"NOT_LOADED\"\n"
            "\tif profile.loaded and not profile.loadFailed and not profile.lockLost and not profile.readOnly then\n"
            "\t\tok, reason = self:saveAsync(userId, {\n"
            "\t\t\treleaseLock = true,\n"
            "\t\t\tforce = true,\n"
            "\t\t\tisAutosave = false,\n"
            "\t\t\tprofile = profile,\n"
            "\t\t})\n"
            "\telseif profile.lockLost or profile.readOnly then\n"
            "\t\tok, reason = false, \"LOCK_LOST\"\n"
            "\tend\n"
            "\t-- Remove ONLY this generation's entry; never delete a newer session's profile.\n"
            "\tself:_removeProfileEntry(userId, entryKey)\n"
            "\treturn ok, reason\n"
            "end\n"
            "\n"
            "function PlayerDataService:autosaveTick(now)\n"
            "\tlocal t = now or self._clock()\n"
            "\tlocal saved, skipped, failed = 0, 0, 0\n"
            "\tlocal userIds = {}\n"
            "\tfor uid in pairs(self._activeGen) do\n"
            "\t\tuserIds[#userIds + 1] = uid\n"
            "\tend\n"
            "\ttable.sort(userIds)\n"
            "\tfor _, uid in ipairs(userIds) do\n"
            "\t\tlocal profile = self:_getActiveProfile(uid)\n"
            "\t\tif profile and profile.loaded and not profile.loadFailed and not profile.lockLost and not profile.autosaveStopped and not profile.readOnly and t >= (profile.nextAutosaveAt or 0) then\n"
            "\t\t\tprofile.nextAutosaveAt = t + self._autosaveInterval\n"
            "\t\t\tlocal ok, reason = self:saveAsync(uid, { isAutosave = true, releaseLock = false, profile = profile })\n"
            "\t\t\tif ok and reason == \"OK\" then\n"
            "\t\t\t\tsaved += 1\n"
            "\t\t\telseif ok then\n"
            "\t\t\t\tskipped += 1\n"
            "\t\t\telse\n"
            "\t\t\t\tfailed += 1\n"
            "\t\t\tend\n"
            "\t\tend\n"
            "\tend\n"
            "\treturn { saved = saved, skipped = skipped, failed = failed }\n"
            "end\n"
            "\n"
            "function PlayerDataService:flushAllAsync(opts)\n"
            "\tlocal o = opts or {}\n"
            "\tlocal timeoutSec = o.timeoutSec or (self._isStudio and PlayerDataService.STUDIO_BIND_TO_CLOSE_TIMEOUT or PlayerDataService.BIND_TO_CLOSE_TIMEOUT)\n"
            "\tlocal userIds = {}\n"
            "\tfor uid in pairs(self._activeGen) do\n"
            "\t\tlocal profile = self:_getActiveProfile(uid)\n"
            "\t\tif profile and profile.loaded and not profile.loadFailed and not profile.lockLost and not profile.readOnly then\n"
            "\t\t\tuserIds[#userIds + 1] = uid\n"
            "\t\tend\n"
            "\tend"
        ),
        "PDS.unload_autosave_flush",
    )

    return src


def patch_bootstrap(src):
    src = replace_once(
        src,
        (
            "local function onPlayerAdded(player)\n"
            "\tlocal uid = player.UserId\n"
            "\tlocal joinGen = playerData:beginJoin(uid)\n"
            "\tlocal skipOwned = entitlements:hasSkipPass(uid)\n"
            "\tlocal profile, loadErr = playerData:loadAsync(uid, {\n"
            "\t\tskipOwned = skipOwned,\n"
            "\t\tjoinGen = joinGen,\n"
            "\t\tisPlayerStillPresent = function()\n"
            "\t\t\treturn player.Parent == Players\n"
            "\t\tend,\n"
            "\t})\n"
            "\tif not profile then\n"
            "\t\tif loadErr and loadErr.code == \"PLAYER_LEFT\" then\n"
            "\t\t\treturn\n"
            "\t\tend\n"
            "\t\tlocal msg = (loadErr and loadErr.message) or PlayerDataService.KICK_LOAD_FAILED\n"
            "\t\tpcall(function() player:Kick(msg) end)\n"
            "\t\treturn\n"
            "\tend\n"
            "\tif not playerData:isJoinActive(uid, joinGen) or player.Parent ~= Players then\n"
            "\t\treturn\n"
            "\tend\n"
            "\tif isActive() then\n"
            "\t\tpendingClicks[uid] = nil\n"
            "\t\tstreamRev[uid] = 0\n"
            "\t\tlastSnapshotReqAt[uid] = nil\n"
            "\t\tpendingSnapshotQueued[uid] = nil\n"
            "\t\tpendingSnapshotPlayer[uid] = nil\n"
            "\t\tsendStreamDirect(player, playerData:snapshot(profile), \"snapshot\")\n"
            "\tend\n"
            "end\n"
            "\n"
            "local function onPlayerRemoving(player)\n"
            "\tlocal uid = player.UserId\n"
            "\tplayerData:cancelJoin(uid)\n"
            "\tpendingClicks[uid] = nil\n"
            "\tlastClickPushAt[uid] = nil\n"
            "\tlastClickErrAt[uid] = nil\n"
            "\tstreamRev[uid] = nil\n"
            "\tlastSnapshotReqAt[uid] = nil\n"
            "\tpendingSnapshotQueued[uid] = nil\n"
            "\tpendingSnapshotPlayer[uid] = nil\n"
            "\tplayerData:unloadAndSaveAsync(uid)\n"
            "end"
        ),
        (
            "local playerJoinGen = {}\n"
            "\n"
            "local function onPlayerAdded(player)\n"
            "\tlocal uid = player.UserId\n"
            "\tlocal joinGen = playerData:beginJoin(uid)\n"
            "\tplayerJoinGen[player] = joinGen\n"
            "\tlocal skipOwned = entitlements:hasSkipPass(uid)\n"
            "\tlocal profile, loadErr = playerData:loadAsync(uid, {\n"
            "\t\tskipOwned = skipOwned,\n"
            "\t\tjoinGen = joinGen,\n"
            "\t\tisPlayerStillPresent = function()\n"
            "\t\t\treturn player.Parent == Players\n"
            "\t\tend,\n"
            "\t})\n"
            "\tif not profile then\n"
            "\t\tif playerJoinGen[player] == joinGen then\n"
            "\t\t\tplayerJoinGen[player] = nil\n"
            "\t\tend\n"
            "\t\tif loadErr and loadErr.code == \"PLAYER_LEFT\" then\n"
            "\t\t\treturn\n"
            "\t\tend\n"
            "\t\tlocal msg = (loadErr and loadErr.message) or PlayerDataService.KICK_LOAD_FAILED\n"
            "\t\tpcall(function() player:Kick(msg) end)\n"
            "\t\treturn\n"
            "\tend\n"
            "\tif not playerData:isJoinActive(uid, joinGen) or player.Parent ~= Players then\n"
            "\t\tif playerJoinGen[player] == joinGen then\n"
            "\t\t\tplayerJoinGen[player] = nil\n"
            "\t\tend\n"
            "\t\treturn\n"
            "\tend\n"
            "\tif isActive() then\n"
            "\t\tpendingClicks[uid] = nil\n"
            "\t\tstreamRev[uid] = 0\n"
            "\t\tlastSnapshotReqAt[uid] = nil\n"
            "\t\tpendingSnapshotQueued[uid] = nil\n"
            "\t\tpendingSnapshotPlayer[uid] = nil\n"
            "\t\tsendStreamDirect(player, playerData:snapshot(profile), \"snapshot\")\n"
            "\tend\n"
            "end\n"
            "\n"
            "local function onPlayerRemoving(player)\n"
            "\tlocal uid = player.UserId\n"
            "\tlocal leavingGen = playerJoinGen[player]\n"
            "\tplayerJoinGen[player] = nil\n"
            "\tplayerData:cancelJoin(uid, leavingGen)\n"
            "\tpendingClicks[uid] = nil\n"
            "\tlastClickPushAt[uid] = nil\n"
            "\tlastClickErrAt[uid] = nil\n"
            "\tstreamRev[uid] = nil\n"
            "\tlastSnapshotReqAt[uid] = nil\n"
            "\tpendingSnapshotQueued[uid] = nil\n"
            "\tpendingSnapshotPlayer[uid] = nil\n"
            "\tplayerData:unloadAndSaveAsync(uid, { joinGen = leavingGen })\n"
            "end"
        ),
        "Bootstrap.player_lifecycle_per_player_gen",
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

    xml_text, pds_old, pds_new = replace_script_cdata(
        xml_text, "PlayerDataService", patch_player_data_service, "PlayerDataService"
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
