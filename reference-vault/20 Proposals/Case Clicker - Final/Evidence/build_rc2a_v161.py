#!/usr/bin/env python3
"""Build Case Clicker Final v1.6.1 (RC2a fixes) from verified v1.6 backup.

CDATA-only edits to 5 RC2a scripts:
  1. ReplicatedStorage/Shared/Protocol
  2. ServerScriptService/Services/EconomyService
  3. ServerScriptService/Services/InventoryService
  4. ServerScriptService/Services/NetRouter
  5. ServerScriptService/Services/Bootstrap

Also extracts all 30 RC2a script sources from the target .rbxlx into
Evidence/rc2a_place_sources.luau so offline rbx-headless tests load the
actual script sources from the place (no embedded hand-copies).
"""
import argparse
import hashlib
import os
import re
import sys
import xml.etree.ElementTree as ET

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v1.6 - verified before RC2a fixes.rbxlx")
BACKUP_SHA = "9bdc86cba5557f2a510b16e4dc83d8662fb51137d589d1524e7385f0071bea9c"
CANONICAL_PATH = os.path.join(ROOT, "Studio Test Build", "Case Clicker - Final.rbxlx")
EXTRACTED_OUT = os.path.join(ROOT, "Evidence", "place_sources.luau")

TARGET_MARKERS = {
    "ReplicatedStorage/Shared/Protocol": "-- Shared/Protocol.luau",
    "ServerScriptService/Services/EconomyService": "-- ServerScriptService/Services/EconomyService.luau",
    "ServerScriptService/Services/InventoryService": "-- ServerScriptService/Services/InventoryService.luau",
    "ServerScriptService/Services/NetRouter": "-- ServerScriptService/Services/NetRouter.luau",
    "ServerScriptService/Services/Bootstrap": "-- ServerScriptService/Services/Bootstrap.server.luau",
}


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


def patch_protocol(src):
    old = """Protocol.RateLimits = table.freeze({
\tClick = table.freeze({ burst = 4, refillPerSec = 12, hardCapPerSec = 16 }),
\tOpenCase = table.freeze({ minInterval = 0.25 }),
\tOpenAgain = table.freeze({ minInterval = 0.25 }),
\tDefault = table.freeze({ burst = 10, refillPerSec = 4 }),
})"""
    new = """Protocol.CLICK_PUSH_INTERVAL = 0.1 -- <= 10 Hz coalesced click delta push per player
Protocol.CLICK_ERR_INTERVAL = 1.0  -- throttle repeated click error/rate-limit pushes

Protocol.RateLimits = table.freeze({
\tClick = table.freeze({ burst = 4, refillPerSec = 12, hardCapPerSec = 16 }),
\tOpenCase = table.freeze({ minInterval = 0.25 }),
\tOpenAgain = table.freeze({ minInterval = 0.25 }),
\tDefault = table.freeze({ burst = 10, refillPerSec = 4 }),
})"""
    return replace_exact(src, old, new, "Protocol.RateLimits")


def patch_economy(src):
    old = """function EconomyService:click(profile, boostActive)
\tlocal clickLevel = profile.upgrades.click or 0
\tlocal base = self._ClickFormula.baseForLevel(clickLevel)
\tlocal bonus = self._ClickFormula.q3BonusForRank(clickLevel)
\tlocal basePaid = self._ClickFormula.q3ClickTotal(base, 0)
\tlocal boosted = false
\tlocal total = basePaid
\tif boostActive == true and profile.q3.charges > 0 and bonus > 0 then
\t\tprofile.q3.charges -= 1
\t\ttotal = self._ClickFormula.q3ClickTotal(base, bonus)
\t\tboosted = true
\tend
\tlocal newBalance = self._QtyQuote.credit(profile.wallet.balance, total)
\tif not newBalance then
\t\treturn false, "CAPACITY_EXCEEDED"
\tend
\tprofile.wallet.balance = newBalance
\tprofile.quoteVersion += 1
\treturn true, nil, {
\t\tearned = total,
\t\tbase = basePaid,
\t\tbonus = boosted and (total - basePaid) or 0,
\t\tboosted = boosted,
\t\tcharges = profile.q3.charges,
\t\tbalance = profile.wallet.balance,
\t\tquoteVersion = profile.quoteVersion,
\t}
end"""
    new = """function EconomyService:click(profile)
\tlocal clickLevel = profile.upgrades.click or 0
\tlocal base = self._ClickFormula.baseForLevel(clickLevel)
\tlocal bonus = self._ClickFormula.q3BonusForRank(clickLevel)
\tlocal basePaid = self._ClickFormula.q3ClickTotal(base, 0)
\t-- Matches TicketDeckV4.luau:907 (q3Active = true): server derives boost eligibility
\t-- and auto-spends a charge whenever charges > 0 and bonus > 0.
\tlocal boosted = profile.q3.charges > 0 and bonus > 0
\tlocal total = boosted and self._ClickFormula.q3ClickTotal(base, bonus) or basePaid
\tlocal newBalance = self._QtyQuote.credit(profile.wallet.balance, total)
\tif not newBalance then
\t\treturn false, "CAPACITY_EXCEEDED"
\tend
\t-- Atomic commit: only spend the charge after credit validation succeeds.
\tif boosted then
\t\tprofile.q3.charges -= 1
\tend
\tprofile.wallet.balance = newBalance
\tprofile.quoteVersion += 1
\treturn true, nil, {
\t\tearned = total,
\t\tbase = basePaid,
\t\tbonus = boosted and (total - basePaid) or 0,
\t\tboosted = boosted,
\t\tcharges = profile.q3.charges,
\t\tbalance = profile.wallet.balance,
\t\tquoteVersion = profile.quoteVersion,
\t}
end"""
    return replace_exact(src, old, new, "EconomyService:click")


def patch_inventory(src):
    old_sell = """\tprofile.wallet.balance = newBalance
\tif q.qty >= row.quantity then
\t\tprofile.inventory[stackId] = nil
\telse
\t\trow.quantity -= q.qty
\tend
\ttouch(self, profile)
\treturn true, nil, {
\t\tstackId = stackId,
\t\tsoldQty = q.qty,
\t\tpayout = q.payout,
\t\tbalance = profile.wallet.balance,
\t\tinvVersion = profile.invVersion,
\t\tquoteVersion = profile.quoteVersion,
\t}"""
    new_sell = """\tprofile.wallet.balance = newBalance
\tlocal unequippedAssetId = nil
\tif q.qty >= row.quantity then
\t\tif row.assetId and (row.equipped or table.find(profile.equipped, row.assetId)) then
\t\t\trow.equipped = false
\t\t\tfor i = #profile.equipped, 1, -1 do
\t\t\t\tif profile.equipped[i] == row.assetId then
\t\t\t\t\ttable.remove(profile.equipped, i)
\t\t\t\tend
\t\t\tend
\t\t\tunequippedAssetId = row.assetId
\t\tend
\t\tprofile.inventory[stackId] = nil
\telse
\t\trow.quantity -= q.qty
\tend
\ttouch(self, profile)
\tlocal result = {
\t\tstackId = stackId,
\t\tsoldQty = q.qty,
\t\tpayout = q.payout,
\t\tbalance = profile.wallet.balance,
\t\tinvVersion = profile.invVersion,
\t\tquoteVersion = profile.quoteVersion,
\t}
\tif unequippedAssetId then
\t\tlocal equippedCopy = {}
\t\tfor i, v in ipairs(profile.equipped) do
\t\t\tequippedCopy[i] = v
\t\tend
\t\tresult.unequippedAssetId = unequippedAssetId
\t\tresult.equipped = equippedCopy
\tend
\treturn true, nil, result"""
    src = replace_exact(src, old_sell, new_sell, "InventoryService:sell")

    old_reset = """function InventoryService:rebirthReset(profile)
\tfor id, row in pairs(profile.inventory) do
\t\tif not row.locked then
\t\t\tprofile.inventory[id] = nil
\t\tend
\tend
\ttouch(self, profile)
end"""
    new_reset = """function InventoryService:rebirthReset(profile)
\tlocal removedEquipped = {}
\tfor id, row in pairs(profile.inventory) do
\t\tif not row.locked then
\t\t\tif row.equipped and row.assetId then
\t\t\t\trow.equipped = false
\t\t\t\tremovedEquipped[row.assetId] = true
\t\t\tend
\t\t\tprofile.inventory[id] = nil
\t\tend
\tend
\tif next(removedEquipped) then
\t\tlocal keepEquipped = {}
\t\tfor _, assetId in ipairs(profile.equipped) do
\t\t\tif not removedEquipped[assetId] then
\t\t\t\tkeepEquipped[#keepEquipped + 1] = assetId
\t\t\tend
\t\tend
\t\tprofile.equipped = keepEquipped
\tend
\ttouch(self, profile)
end"""
    return replace_exact(src, old_reset, new_reset, "InventoryService:rebirthReset")


def patch_net_router(src):
    old_click = """\t\tif not checkClickRate(self, profile, now) then
\t\t\treturn P.err(C.RATE_LIMITED)
\t\tend
\t\tlocal boost = (type(payload) == "table" and payload.boost == true) or false
\t\tlocal ok, errCode, data = self._EconomyService:click(profile, boost)
\t\treturn toResult(self, ok, errCode, data, data)"""
    new_click = """\t\tif not checkClickRate(self, profile, now) then
\t\t\treturn P.err(C.RATE_LIMITED)
\t\tend
\t\t-- Ignore any client boost flag; EconomyService derives boost eligibility server-side.
\t\tlocal ok, errCode, data = self._EconomyService:click(profile)
\t\treturn toResult(self, ok, errCode, data, data)"""
    src = replace_exact(src, old_click, new_click, "NetRouter:Click")

    old_setting = """\t\treturn P.ok({ changed = changed, settings = profile.settingsObj:snapshot() })"""
    new_setting = """\t\tlocal data = { changed = changed, settings = profile.settingsObj:snapshot() }
\t\treturn P.ok(data, data)"""
    return replace_exact(src, old_setting, new_setting, "NetRouter:SetSetting")


def patch_bootstrap(src):
    old_services = """local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")"""
    new_services = """local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")"""
    src = replace_exact(src, old_services, new_services, "Bootstrap.services")

    old_handlers = """local function onPlayerAdded(player)
\tlocal skipOwned = entitlements:hasSkipPass(player.UserId)
\tlocal profile = playerData:load(player.UserId, { skipOwned = skipOwned })
\tif isActive() then
\t\tre.StateSnapshot:FireClient(player, playerData:snapshot(profile))
\tend
end

local function onPlayerRemoving(player)
\tplayerData:unload(player.UserId)
end

for _, player in ipairs(Players:GetPlayers()) do
\ttask.spawn(onPlayerAdded, player)
end
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

for _, name in ipairs(Protocol.RemoteFunctions) do
\trf[name].OnServerInvoke = function(player, payload)
\t\tif not isActive() then
\t\t\treturn Protocol.err(Protocol.Codes.UNAVAILABLE, "Server authority disabled.")
\t\tend
\t\tlocal res = router:handle(player.UserId, name, payload)
\t\tif res and res.ok and res.delta then
\t\t\tre.StateDelta:FireClient(player, res.delta)
\t\tend
\t\treturn res
\tend
end

for _, name in ipairs(Protocol.ClientEvents) do
\tre[name].OnServerEvent:Connect(function(player, payload)
\t\tif not isActive() then return end
\t\tlocal res = router:handle(player.UserId, name, payload)
\t\tif res and res.delta then
\t\t\tre.StateDelta:FireClient(player, res.delta)
\t\telseif res and not res.ok then
\t\t\tre.StateDelta:FireClient(player, { error = res })
\t\tend
\tend)
end"""
    new_handlers = """local CLICK_PUSH_INTERVAL = Protocol.CLICK_PUSH_INTERVAL or 0.1
local CLICK_ERR_INTERVAL = Protocol.CLICK_ERR_INTERVAL or 1.0
local pendingClicks = {}   -- [userId] = { player = player, delta = table, dirty = true }
local lastClickPushAt = {} -- [userId] = number
local lastClickErrAt = {}  -- [userId] = { [code] = number }

local function flushClick(uid, now)
\tlocal entry = pendingClicks[uid]
\tif not entry or not entry.dirty then return false end
\tlocal last = lastClickPushAt[uid] or -1e9
\tif now - last < CLICK_PUSH_INTERVAL then return false end
\tlocal delta = entry.delta
\tentry.dirty = false
\tentry.delta = nil
\tlastClickPushAt[uid] = now
\tre.StateDelta:FireClient(entry.player, delta)
\treturn true
end

RunService.Heartbeat:Connect(function()
\tlocal now = os.clock()
\tfor uid, entry in pairs(pendingClicks) do
\t\tif entry.dirty then
\t\t\tflushClick(uid, now)
\t\tend
\tend
end)

local function onPlayerAdded(player)
\tlocal skipOwned = entitlements:hasSkipPass(player.UserId)
\tlocal profile = playerData:load(player.UserId, { skipOwned = skipOwned })
\tif isActive() then
\t\tpendingClicks[player.UserId] = nil
\t\tre.StateSnapshot:FireClient(player, playerData:snapshot(profile))
\tend
end

local function onPlayerRemoving(player)
\tlocal uid = player.UserId
\tpendingClicks[uid] = nil
\tlastClickPushAt[uid] = nil
\tlastClickErrAt[uid] = nil
\tplayerData:unload(uid)
end

for _, player in ipairs(Players:GetPlayers()) do
\ttask.spawn(onPlayerAdded, player)
end
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

for _, name in ipairs(Protocol.RemoteFunctions) do
\trf[name].OnServerInvoke = function(player, payload)
\t\tif not isActive() then
\t\t\treturn Protocol.err(Protocol.Codes.UNAVAILABLE, "Server authority disabled.")
\t\tend
\t\tlocal res = router:handle(player.UserId, name, payload)
\t\tif res and res.ok and res.delta then
\t\t\tpendingClicks[player.UserId] = nil
\t\t\tre.StateDelta:FireClient(player, res.delta)
\t\tend
\t\treturn res
\tend
end

for _, name in ipairs(Protocol.ClientEvents) do
\tre[name].OnServerEvent:Connect(function(player, payload)
\t\tif not isActive() then return end
\t\tlocal res = router:handle(player.UserId, name, payload)
\t\tif name == "Click" then
\t\t\tlocal uid = player.UserId
\t\t\tlocal now = os.clock()
\t\t\tif res and res.ok and res.delta then
\t\t\t\tlocal entry = pendingClicks[uid]
\t\t\t\tif entry then
\t\t\t\t\tentry.player = player
\t\t\t\t\tentry.delta = res.delta
\t\t\t\t\tentry.dirty = true
\t\t\t\telse
\t\t\t\t\tpendingClicks[uid] = { player = player, delta = res.delta, dirty = true }
\t\t\t\tend
\t\t\t\tflushClick(uid, now)
\t\t\telseif res and not res.ok then
\t\t\t\tlocal byCode = lastClickErrAt[uid]
\t\t\t\tif not byCode then
\t\t\t\t\tbyCode = {}
\t\t\t\t\tlastClickErrAt[uid] = byCode
\t\t\t\tend
\t\t\t\tlocal code = res.code or Protocol.Codes.INVALID_PAYLOAD
\t\t\t\tlocal lastErr = byCode[code] or -1e9
\t\t\t\tif now - lastErr >= CLICK_ERR_INTERVAL then
\t\t\t\t\tbyCode[code] = now
\t\t\t\t\tre.StateDelta:FireClient(player, { error = res })
\t\t\t\tend
\t\t\tend
\t\telse
\t\t\tif res and res.delta then
\t\t\t\tpendingClicks[player.UserId] = nil
\t\t\t\tre.StateDelta:FireClient(player, res.delta)
\t\t\telseif res and not res.ok then
\t\t\t\tre.StateDelta:FireClient(player, { error = res })
\t\t\tend
\t\tend
\tend)
end"""
    return replace_exact(src, old_handlers, new_handlers, "Bootstrap.handlers")


PATCHERS = {
    "ReplicatedStorage/Shared/Protocol": patch_protocol,
    "ServerScriptService/Services/EconomyService": patch_economy,
    "ServerScriptService/Services/InventoryService": patch_inventory,
    "ServerScriptService/Services/NetRouter": patch_net_router,
    "ServerScriptService/Services/Bootstrap": patch_bootstrap,
}


def replace_cdata_source(xml_text, marker, patch_fn, label):
    pattern = re.compile(
        r'(<ProtectedString name="Source"><!\[CDATA\[)('
        + re.escape(marker)
        + r'.*?)(\]\]></ProtectedString>)',
        re.DOTALL,
    )
    matches = list(pattern.finditer(xml_text))
    assert len(matches) == 1, f"Expected 1 CDATA block for {label}, got {len(matches)}"
    m = matches[0]
    old_src = m.group(2)
    new_src = patch_fn(old_src)
    assert "]]>" not in new_src, f"CDATA terminator appeared in patched {label}"
    assert new_src != old_src, f"No change produced for {label}"
    return xml_text[: m.start(2)] + new_src + xml_text[m.end(2) :]


def extract_all_scripts(rbxlx_path):
    tree = ET.parse(rbxlx_path)
    root = tree.getroot()
    scripts = {}

    def walk(elem, prefix=""):
        for item in elem.findall("Item"):
            cls = item.attrib.get("class", "")
            props = item.find("Properties")
            name = ""
            source = None
            if props is not None:
                for p in props:
                    if p.attrib.get("name") == "Name":
                        name = p.text or ""
                    elif p.attrib.get("name") == "Source":
                        source = p.text or ""
            full = f"{prefix}/{name}" if prefix else name
            if cls in ("Script", "LocalScript", "ModuleScript"):
                scripts[full] = source or ""
            walk(item, full)

    walk(root)
    return scripts


def lua_long_string(s):
    eq = "="
    while f"]{eq}]" in s or f"[{eq}[" in s:
        eq += "="
    return f"[{eq}[\n{s}]{eq}]" if s.startswith("\n") else f"[{eq}[{s}]{eq}]"


def write_extracted_bundle(scripts, out_path):
    rc2a_keys = sorted(
        k
        for k in scripts
        if k.startswith("ReplicatedStorage/Shared/")
        or k.startswith("ServerScriptService/Config/")
        or k.startswith("ServerScriptService/Services/")
    )
    assert len(rc2a_keys) == 30, f"Expected 30 RC2a scripts, got {len(rc2a_keys)}"
    lines = [
        "-- Auto-generated by Evidence/build_rc2a_v161.py from Case Clicker - Final.rbxlx.",
        "-- Contains exact script sources extracted from the place for rbx-headless --empty tests.",
        "local Sources = {}",
        "",
    ]
    for k in rc2a_keys:
        src = scripts[k]
        # Remove leading newline artifact only if present (xml never adds one here).
        eq = "="
        while f"]{eq}]" in src or f"[{eq}[" in src:
            eq += "="
        # Lua ignores a single newline immediately after opening long bracket, so emit one!
        lines.append(f'Sources["{k}"] = [{eq}[\n{src}]{eq}]')
        lines.append("")
    lines.append("return Sources")
    lines.append("")
    with open(out_path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    return len(rc2a_keys)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", required=True, help="Output candidate .rbxlx path")
    parser.add_argument("--extract-out", default=EXTRACTED_OUT, help="Generated Luau source bundle path")
    parser.add_argument("--only-extract", action="store_true", help="Only extract sources from --out")
    args = parser.parse_args()

    if args.only_extract:
        scripts = extract_all_scripts(args.out)
        n = write_extracted_bundle(scripts, args.extract_out)
        print(f"Extracted {n} RC2a scripts from {args.out} -> {args.extract_out}")
        return

    actual_sha = sha256_file(BACKUP_PATH)
    assert actual_sha == BACKUP_SHA, f"Backup SHA mismatch: {actual_sha}"

    with open(BACKUP_PATH, "r", encoding="utf-8") as f:
        xml_text = f.read()

    for label, marker in TARGET_MARKERS.items():
        xml_text = replace_cdata_source(xml_text, marker, PATCHERS[label], label)

    with open(args.out, "w", encoding="utf-8") as f:
        f.write(xml_text)

    # Verify XML parses cleanly and only the 5 targeted RC2a scripts changed.
    base_scripts = extract_all_scripts(BACKUP_PATH)
    new_scripts = extract_all_scripts(args.out)
    assert set(base_scripts.keys()) == set(new_scripts.keys()), "Script set changed!"
    changed = sorted(k for k in base_scripts if base_scripts[k] != new_scripts[k])
    expected_changed = sorted(TARGET_MARKERS.keys())
    assert changed == expected_changed, f"Unexpected changed scripts: {changed} != {expected_changed}"

    n = write_extracted_bundle(new_scripts, args.extract_out)
    print(f"Wrote {args.out} (SHA {sha256_file(args.out)})")
    print(f"Total scripts: {len(new_scripts)}, changed: {len(changed)} ({', '.join(changed)})")
    print(f"Extracted {n} RC2a scripts -> {args.extract_out}")


if __name__ == "__main__":
    main()
