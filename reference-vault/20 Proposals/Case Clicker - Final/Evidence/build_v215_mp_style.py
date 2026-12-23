#!/usr/bin/env python3
"""Offline CDATA patcher: Case Clicker Final v2.1.4 -> v2.1.5 (multiplayer ClassicStyle + default R6 BodyColors).

Changes:
  1. ServerScriptService/Services/InventoryService:
     - Adds VALUE_ATTR ("CC_InventoryValue"), VALUE_PUBLISH_INTERVAL (0.5s),
       normalizeValue(v), and newValuePublisher(deps) for server-authoritative,
       throttled/coalesced Player attribute publishing (<= ~2/s per player).
     - Uses InventoryService:totals(profile), which matches client
       InventoryModel:totals() exactly (unlocked + locked).
  2. ServerScriptService/Services/Bootstrap:
     - Wires InventoryService onMutate -> invValuePublisher:schedule(plr, profile)
       covering open, sell, rebirth, and any other inventory mutation.
     - Calls invValuePublisher:publishNow(player, profile) on load and
       invValuePublisher:clearPlayer(uid) on PlayerRemoving.
  3. ServerScriptService/Services/R6SpawnService:
     - Sets all 6 HumanoidDescription BodyColors to ClassicStyle tier-0
       Color3.fromRGB(232, 229, 219) (#E8E5DB) so server-side BodyColors are
       never pure black (#000000).
  4. TicketDeckV4 (client):
     - Reads replicated Player attribute CC_InventoryValue for EVERY player
       (local player falls back to sf:GetAttribute("InventoryRAP") before the
       attribute replicates).
     - Paints ClassicStyle and updates overhead VALUE label for EVERY player.
     - Settings "Show overhead value" toggle controls visibility for all players.
"""
import argparse
import difflib
from pathlib import Path

import build_rc5_v21 as base

root = Path(base.ROOT)
backup = root / "Backups/Final v2.1.4 - verified before multiplayer style.rbxlx"
place = Path(base.CANONICAL_PATH)
diff_path = root / "Evidence/v2.1.4-to-v2.1.5-multiplayer style.diff"
expected_backup_sha = "586866b59292311d2c3ad0f20fdfec92e9ec9eddb858e70f4026e3555c351660"


def one(s, a, b, label=""):
    count = s.count(a)
    assert count == 1, f"{label or a[:40]}: expected 1 match, got {count}"
    return s.replace(a, b, 1)


def patch_inventory_service(s):
    s = one(
        s,
        "local MAX_SAFE = 9007199254740991\n",
        "local MAX_SAFE = 9007199254740991\n\n"
        "InventoryService.VALUE_ATTR = \"CC_InventoryValue\"\n"
        "InventoryService.VALUE_PUBLISH_INTERVAL = 0.5\n\n"
        "function InventoryService.normalizeValue(v)\n"
        "\tif type(v) == \"number\" and v == v and v >= 0 and v < math.huge then\n"
        "\t\treturn math.floor(v)\n"
        "\tend\n"
        "\treturn 0\n"
        "end\n\n"
        "function InventoryService.newValuePublisher(deps)\n"
        "\tlocal d = deps or {}\n"
        "\tlocal invSvc = assert(d.inventoryService, \"newValuePublisher requires inventoryService\")\n"
        "\tlocal attrName = d.attrName or InventoryService.VALUE_ATTR\n"
        "\tlocal minInterval = d.minInterval\n"
        "\tif type(minInterval) ~= \"number\" or minInterval < 0 then\n"
        "\t\tminInterval = InventoryService.VALUE_PUBLISH_INTERVAL\n"
        "\tend\n"
        "\tlocal clockFn = d.clock or os.clock\n"
        "\tlocal delayFn = d.delay or task.delay\n"
        "\tlocal isPresent = d.isPlayerPresent\n"
        "\tlocal states = {}\n\n"
        "\tlocal function writeAttr(player, value)\n"
        "\t\tpcall(function()\n"
        "\t\t\tplayer:SetAttribute(attrName, value)\n"
        "\t\tend)\n"
        "\tend\n\n"
        "\tlocal function ensureState(player, profile)\n"
        "\t\tlocal uid = (player and player.UserId) or (profile and profile.userId)\n"
        "\t\tif uid == nil then return nil, nil end\n"
        "\t\tlocal st = states[uid]\n"
        "\t\tif not st then\n"
        "\t\t\tst = {\n"
        "\t\t\t\tplayer = player,\n"
        "\t\t\t\tprofile = profile,\n"
        "\t\t\t\tlastAt = -1e9,\n"
        "\t\t\t\tlastValue = nil,\n"
        "\t\t\t\ttimerPending = false,\n"
        "\t\t\t\tdirty = false,\n"
        "\t\t\t\tremoved = false,\n"
        "\t\t\t}\n"
        "\t\t\tstates[uid] = st\n"
        "\t\telse\n"
        "\t\t\tif player ~= nil then st.player = player end\n"
        "\t\t\tif profile ~= nil then st.profile = profile end\n"
        "\t\t\tst.removed = false\n"
        "\t\tend\n"
        "\t\treturn uid, st\n"
        "\tend\n\n"
        "\tlocal pub = {}\n\n"
        "\tfunction pub:publishNow(player, profile)\n"
        "\t\tlocal _, st = ensureState(player, profile)\n"
        "\t\tif not st or not st.player or not st.profile then return nil end\n"
        "\t\tlocal total = invSvc:totals(st.profile)\n"
        "\t\tlocal val = InventoryService.normalizeValue(total)\n"
        "\t\tlocal changed = (st.lastValue ~= val)\n"
        "\t\tst.lastValue = val\n"
        "\t\tst.lastAt = clockFn()\n"
        "\t\tst.dirty = false\n"
        "\t\tif changed then\n"
        "\t\t\twriteAttr(st.player, val)\n"
        "\t\tend\n"
        "\t\treturn val\n"
        "\tend\n\n"
        "\tfunction pub:schedule(player, profile)\n"
        "\t\tlocal _, st = ensureState(player, profile)\n"
        "\t\tif not st or not st.player or not st.profile then return false end\n"
        "\t\tlocal now = clockFn()\n"
        "\t\tlocal total = invSvc:totals(st.profile)\n"
        "\t\tlocal val = InventoryService.normalizeValue(total)\n"
        "\t\tif not st.timerPending and (now - st.lastAt) >= minInterval then\n"
        "\t\t\tif st.lastValue ~= val then\n"
        "\t\t\t\tst.lastValue = val\n"
        "\t\t\t\tst.lastAt = now\n"
        "\t\t\t\tst.dirty = false\n"
        "\t\t\t\twriteAttr(st.player, val)\n"
        "\t\t\t\treturn true\n"
        "\t\t\tend\n"
        "\t\t\tst.dirty = false\n"
        "\t\t\treturn false\n"
        "\t\tend\n"
        "\t\tst.dirty = true\n"
        "\t\tif not st.timerPending then\n"
        "\t\t\tst.timerPending = true\n"
        "\t\t\tlocal waitSec = math.max(0.01, minInterval - (now - st.lastAt))\n"
        "\t\t\tdelayFn(waitSec, function()\n"
        "\t\t\t\tst.timerPending = false\n"
        "\t\t\t\tif st.removed or not st.dirty or not st.player or not st.profile then\n"
        "\t\t\t\t\treturn\n"
        "\t\t\t\tend\n"
        "\t\t\t\tif isPresent and not isPresent(st.player) then\n"
        "\t\t\t\t\treturn\n"
        "\t\t\t\tend\n"
        "\t\t\t\tlocal latestTotal = invSvc:totals(st.profile)\n"
        "\t\t\t\tlocal latestVal = InventoryService.normalizeValue(latestTotal)\n"
        "\t\t\t\tst.dirty = false\n"
        "\t\t\t\tif st.lastValue ~= latestVal then\n"
        "\t\t\t\t\tst.lastValue = latestVal\n"
        "\t\t\t\t\tst.lastAt = clockFn()\n"
        "\t\t\t\t\twriteAttr(st.player, latestVal)\n"
        "\t\t\t\tend\n"
        "\t\t\tend)\n"
        "\t\tend\n"
        "\t\treturn false\n"
        "\tend\n\n"
        "\tfunction pub:clearPlayer(userId)\n"
        "\t\tlocal st = states[userId]\n"
        "\t\tif st then\n"
        "\t\t\tst.removed = true\n"
        "\t\t\tst.dirty = false\n"
        "\t\t\tstates[userId] = nil\n"
        "\t\tend\n"
        "\tend\n\n"
        "\treturn pub\n"
        "end\n",
        "InventoryService value publisher",
    )
    return s


def patch_bootstrap(s):
    s = one(
        s,
        "local inventory = InventoryService.new({\n"
        "\tregistry = registry,\n"
        "\tProtocol = Protocol,\n"
        "\tQtyQuote = QtyQuote,\n"
        "\tRebirthArith = RebirthArith,\n"
        "\tEquipAllowlist = EquipAllowlist,\n"
        "})",
        "local invValuePublisher\n"
        "local inventory = InventoryService.new({\n"
        "\tregistry = registry,\n"
        "\tProtocol = Protocol,\n"
        "\tQtyQuote = QtyQuote,\n"
        "\tRebirthArith = RebirthArith,\n"
        "\tEquipAllowlist = EquipAllowlist,\n"
        "\tonMutate = function(profile)\n"
        "\t\tif invValuePublisher and profile and profile.userId ~= nil then\n"
        "\t\t\tlocal okP, plr = pcall(function() return Players:GetPlayerByUserId(profile.userId) end)\n"
        "\t\t\tif okP and plr and plr.Parent == Players then\n"
        "\t\t\t\tinvValuePublisher:schedule(plr, profile)\n"
        "\t\t\tend\n"
        "\t\tend\n"
        "\tend,\n"
        "})\n"
        "invValuePublisher = InventoryService.newValuePublisher({\n"
        "\tinventoryService = inventory,\n"
        "\tisPlayerPresent = function(player)\n"
        "\t\treturn player ~= nil and player.Parent == Players\n"
        "\tend,\n"
        "\tclock = os.clock,\n"
        "\tdelay = task.delay,\n"
        "})",
        "Bootstrap invValuePublisher wire",
    )
    s = one(
        s,
        "\t\tlocal initSnap = playerData:snapshot(profile)\n",
        "\t\tinvValuePublisher:publishNow(player, profile)\n"
        "\t\tlocal initSnap = playerData:snapshot(profile)\n",
        "Bootstrap publishNow on load",
    )
    s = one(
        s,
        "\tr6Spawner:clearPlayer(player)\n",
        "\tr6Spawner:clearPlayer(player)\n"
        "\tinvValuePublisher:clearPlayer(uid)\n",
        "Bootstrap clearPlayer on leave",
    )
    return s


def patch_r6_spawn_service(s):
    s = one(
        s,
        "local DEFAULT_RESPAWN_TIME = 5\n",
        "local DEFAULT_RESPAWN_TIME = 5\n"
        "-- Matches ClassicStyle tier-0 (\"Classic\", rgb={232,229,219}) so server-side\n"
        "-- BodyColors are never pure black (#000000) before client styling runs.\n"
        "local DEFAULT_BODY_COLOR = Color3.fromRGB(232, 229, 219)\n",
        "R6SpawnService DEFAULT_BODY_COLOR",
    )
    s = one(
        s,
        "\t\tlocal okDesc, desc = pcall(function()\n"
        "\t\t\treturn Instance.new(\"HumanoidDescription\")\n"
        "\t\tend)\n"
        "\t\tif not okDesc or not desc then\n"
        "\t\t\treturn nil, \"description_new_failed:\" .. tostring(desc)\n"
        "\t\tend\n",
        "\t\tlocal okDesc, desc = pcall(function()\n"
        "\t\t\tlocal d = Instance.new(\"HumanoidDescription\")\n"
        "\t\t\td.HeadColor = DEFAULT_BODY_COLOR\n"
        "\t\t\td.TorsoColor = DEFAULT_BODY_COLOR\n"
        "\t\t\td.LeftArmColor = DEFAULT_BODY_COLOR\n"
        "\t\t\td.RightArmColor = DEFAULT_BODY_COLOR\n"
        "\t\t\td.LeftLegColor = DEFAULT_BODY_COLOR\n"
        "\t\t\td.RightLegColor = DEFAULT_BODY_COLOR\n"
        "\t\t\treturn d\n"
        "\t\tend)\n"
        "\t\tif not okDesc or not desc then\n"
        "\t\t\treturn nil, \"description_new_failed:\" .. tostring(desc)\n"
        "\t\tend\n",
        "R6SpawnService default BodyColors on description",
    )
    return s


def patch_ticket_deck_v4(s):
    s = one(
        s,
        '        local amount=mine and sf:GetAttribute("InventoryRAP") or 0\n'
        '        local value=ClassicStyle.value(amount)\n'
        '        local band=ClassicStyle.choose(value)\n'
        '        if mine then\n'
        '            rapLabel.Text=compact(value).." VALUE"\n'
        '            if sf:GetAttribute("ClassicLookTier")~=band.key then sf:SetAttribute("ClassicLookTier",band.key) end\n'
        '        end\n',
        '        local raw=who:GetAttribute("CC_InventoryValue")\n'
        '        local amount=(type(raw)=="number") and raw or (mine and sf:GetAttribute("InventoryRAP") or 0)\n'
        '        local value=ClassicStyle.value(amount)\n'
        '        local band=ClassicStyle.choose(value)\n'
        '        rapLabel.Text=compact(value).." VALUE"\n'
        '        if mine then\n'
        '            if sf:GetAttribute("ClassicLookTier")~=band.key then sf:SetAttribute("ClassicLookTier",band.key) end\n'
        '        end\n',
        "ClassicStyle render all players from CC_InventoryValue",
    )
    s = one(
        s,
        '    if mine then\n'
        '        connect(sf:GetAttributeChangedSignal("InventoryRAP"),refreshLook)\n'
        '    end\n',
        '    connect(who:GetAttributeChangedSignal("CC_InventoryValue"),refreshLook)\n'
        '    if mine then\n'
        '        connect(sf:GetAttributeChangedSignal("InventoryRAP"),refreshLook)\n'
        '    end\n',
        "ClassicStyle subscribe CC_InventoryValue for all players",
    )
    s = one(
        s,
        '\tlocal rap=label(q,"RAP",who==lp and (compact(sf:GetAttribute("InventoryRAP") or 0).." VALUE") or "","number",14,gold)\n'
        ' rap:SetAttribute("LocalInventoryValue",who==lp)\n'
        ' rap.Visible=who==lp and settings.model:get("overheadRap")\n',
        '\tlocal initRaw=who:GetAttribute("CC_InventoryValue")\n'
        '\tlocal initAmt=(type(initRaw)=="number") and initRaw or (who==lp and (sf:GetAttribute("InventoryRAP") or 0) or 0)\n'
        '\tlocal rap=label(q,"RAP",compact(ClassicStyle.value(initAmt)).." VALUE","number",14,gold)\n'
        ' rap:SetAttribute("LocalInventoryValue",who==lp)\n'
        ' rap.Visible=settings.model:get("overheadRap")\n',
        "Billboard initial RAP and visibility for all players",
    )
    s = one(
        s,
        '                if rap and rap:IsA("TextLabel") then rap.Visible=q.overheadRap and rap:GetAttribute("LocalInventoryValue")==true end\n',
        '                if rap and rap:IsA("TextLabel") then rap.Visible=q.overheadRap end\n',
        "Settings overheadRap toggle for all players",
    )
    return s


def lint(xml_text):
    base.run_lints(xml_text)
    inv_src = base.get_script_source(xml_text, "InventoryService")
    for tok in ["VALUE_ATTR", "CC_InventoryValue", "normalizeValue", "newValuePublisher", "publishNow", "clearPlayer"]:
        assert tok in inv_src, f"Missing {tok} in InventoryService"
    boot_src = base.get_script_source(xml_text, "Bootstrap")
    for tok in ["invValuePublisher", "onMutate = function(profile)", "publishNow(player, profile)", "clearPlayer(uid)"]:
        assert tok in boot_src, f"Missing {tok} in Bootstrap"
    r6_src = base.get_script_source(xml_text, "R6SpawnService")
    for tok in ["DEFAULT_BODY_COLOR", "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor"]:
        assert tok in r6_src, f"Missing {tok} in R6SpawnService"
    td_src = base.get_script_source(xml_text, "TicketDeckV4")
    assert 'who:GetAttribute("CC_InventoryValue")' in td_src
    assert 'who:GetAttributeChangedSignal("CC_InventoryValue")' in td_src
    assert 'rap:GetAttribute("LocalInventoryValue")==true' not in td_src
    print("Lint OK: v2.1.5 multiplayer ClassicStyle + CC_InventoryValue + default R6 BodyColors")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lint-only", action="store_true")
    args = ap.parse_args()

    if args.lint_only:
        lint(place.read_text())
        print("PASS lints")
        return

    assert base.sha256_file(backup) == expected_backup_sha, "Backup SHA mismatch"
    xml = backup.read_text()
    diff = []
    targets = [
        ("InventoryService", "ServerScriptService/Services/InventoryService", patch_inventory_service),
        ("Bootstrap", "ServerScriptService/Services/Bootstrap", patch_bootstrap),
        ("R6SpawnService", "ServerScriptService/Services/R6SpawnService", patch_r6_spawn_service),
        ("TicketDeckV4", "StarterPlayerScripts/TicketDeckV4", patch_ticket_deck_v4),
    ]
    for name, label_path, fn in targets:
        xml, old, new = base.replace_script_cdata(xml, name, fn, name)
        diff.extend(
            difflib.unified_diff(
                old.splitlines(True),
                new.splitlines(True),
                f"a/{label_path}",
                f"b/{label_path}",
            )
        )

    lint(xml)
    assert place.read_bytes() in (backup.read_bytes(), xml.encode()), "Canonical place has unexpected concurrent edits"
    tmp = place.with_suffix(".tmp")
    tmp.write_text(xml)
    tmp.replace(place)
    diff_path.write_text("".join(diff))

    n_scripts = base.extract_sources(place, base.PLACE_SOURCES_PATH)
    sha = base.sha256_file(place)
    log = Path(base.SHA_LOG_PATH)
    if sha not in log.read_text():
        with log.open("a") as f:
            f.write(f"{sha}  Studio Test Build/Case Clicker - Final.rbxlx (v2.1.5 multiplayer ClassicStyle)\n")
    print(f"Extracted {n_scripts} scripts -> {base.PLACE_SOURCES_PATH}")
    print(f"v2.1.5 SHA-256: {sha}")


if __name__ == "__main__":
    main()
