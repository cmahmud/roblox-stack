#!/usr/bin/env python3
"""Offline CDATA-only patcher: Case Clicker Final v1.7 -> v1.7.1 (RC2b fixes).

Fixes:
  P1 (1): Absolute authoritative inventory state (no double-decrement on partial sell)
          + per-player monotonic stateRev + idempotent StateDelta/StateSnapshot handling.
  P1 (2): Quantity picker confirmation after OpenAgain shortfall dispatches OpenCase
          with the revised qty and a fresh requestId; Cancel retains old receipt.
  P2 (3): Settings category/whole reset routes through ResetSettings with validation
          and explicit confirmation for "All"; rejected SetSetting/ResetSettings
          deltas carry authoritative settings snapshot for client rollback.
  P2 (4): Client openInFlight lock + requestId reuse on transient retries + button
          disabling; server checks profile.inFlight (BUSY) before rate-limit
          minInterval (after cached requestId replay).
"""
import hashlib
import os
import re
import sys
import xml.etree.ElementTree as ET

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v1.7 - verified before RC2b fixes.rbxlx")
EXPECTED_BACKUP_SHA = "ed0e66fb43116a0caf8036be083f08a7de109c394f247da79edda0230d2a2fc2"
TMP_DIR = "/tmp/cc-rc2b-v171"
TMP_OUT = os.path.join(TMP_DIR, "Case Clicker - Final.rbxlx")
EXTRACTED_OUT = os.path.join(ROOT, "Evidence", "place_sources.luau")


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def replace_exact(src, old, new, label, count=1):
    actual = src.count(old)
    assert actual == count, f"[{label}] expected {count} match(es), got {actual}"
    return src.replace(old, new)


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
    return xml_text[: m.start(2)] + new_src + xml_text[m.end(2) :], new_src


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
        "-- Do not hand-edit. Regenerate via Evidence/build_rc2b_v171.py",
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
    return replace_exact(
        src,
        '\t"SetSetting",\n})',
        '\t"SetSetting",\n\t"ResetSettings",\n})',
        "Protocol.ClientEvents ResetSettings",
    )


def patch_player_data(src):
    src = replace_exact(
        src,
        "\t\tinvVersion = 0,\n\t\tquoteVersion = 1,",
        "\t\tinvVersion = 0,\n\t\tquoteVersion = 1,\n\t\tstateRev = 0,",
        "PlayerDataService.createProfile stateRev",
    )
    src = replace_exact(
        src,
        "\t\tinvVersion = profile.invVersion,\n\t\tquoteVersion = profile.quoteVersion,",
        "\t\tinvVersion = profile.invVersion,\n\t\tquoteVersion = profile.quoteVersion,\n\t\tstateRev = profile.stateRev or 0,",
        "PlayerDataService.snapshot stateRev",
    )
    return src


def patch_economy(src):
    src = replace_exact(
        src,
        "\tprofile.wallet.balance = newBalance\n\tprofile.quoteVersion += 1\n\treturn true, nil, {\n\t\tearned = total,\n\t\tbase = basePaid,\n\t\tbonus = boosted and (total - basePaid) or 0,\n\t\tboosted = boosted,\n\t\tcharges = profile.q3.charges,\n\t\tbalance = profile.wallet.balance,\n\t\tquoteVersion = profile.quoteVersion,\n\t}",
        "\tprofile.wallet.balance = newBalance\n\tprofile.quoteVersion += 1\n\tprofile.stateRev = (profile.stateRev or 0) + 1\n\treturn true, nil, {\n\t\tearned = total,\n\t\tbase = basePaid,\n\t\tbonus = boosted and (total - basePaid) or 0,\n\t\tboosted = boosted,\n\t\tcharges = profile.q3.charges,\n\t\tbalance = profile.wallet.balance,\n\t\tquoteVersion = profile.quoteVersion,\n\t\tstateRev = profile.stateRev,\n\t}",
        "EconomyService.click stateRev",
    )
    src = replace_exact(
        src,
        "\t\tinvVersion = profile.invVersion,\n\t\tquoteVersion = profile.quoteVersion,\n\t\tlastReceipt = table.clone(profile.lastReceipt),",
        "\t\tinvVersion = profile.invVersion,\n\t\tquoteVersion = profile.quoteVersion,\n\t\tstateRev = profile.stateRev or 0,\n\t\tlastReceipt = table.clone(profile.lastReceipt),",
        "EconomyService.openCase stateRev",
    )
    return src


def patch_inventory(src):
    src = replace_exact(
        src,
        "local function touch(self, profile)\n\tprofile.invVersion += 1\n\tprofile.quoteVersion += 1\n\tif self._onMutate then",
        "local function touch(self, profile)\n\tprofile.invVersion += 1\n\tprofile.quoteVersion += 1\n\tprofile.stateRev = (profile.stateRev or 0) + 1\n\tif self._onMutate then",
        "InventoryService.touch stateRev",
    )
    src = replace_exact(
        src,
        "\treturn true, nil, {\n\t\tinvVersion = profile.invVersion,\n\t\tquoteVersion = profile.quoteVersion,\n\t\tstackId = stackId,\n\t\tlocked = row.locked,\n\t}",
        "\treturn true, nil, {\n\t\tinvVersion = profile.invVersion,\n\t\tquoteVersion = profile.quoteVersion,\n\t\tstateRev = profile.stateRev or 0,\n\t\tstackId = stackId,\n\t\tlocked = row.locked,\n\t\tinvRow = {\n\t\t\tid = row.id,\n\t\t\tcatalogueId = row.catalogueId,\n\t\t\tassetId = row.assetId,\n\t\t\tname = row.name,\n\t\t\trarity = row.rarity,\n\t\t\tvalue = row.value,\n\t\t\tquantity = row.quantity,\n\t\t\tlocked = row.locked,\n\t\t\tequipped = row.equipped,\n\t\t\trecent = row.recent,\n\t\t},\n\t}",
        "InventoryService.setLock absolute state",
    )
    src = replace_exact(
        src,
        "\tlocal result = {\n\t\tstackId = stackId,\n\t\tsoldQty = q.qty,\n\t\tpayout = q.payout,\n\t\tbalance = profile.wallet.balance,\n\t\tinvVersion = profile.invVersion,\n\t\tquoteVersion = profile.quoteVersion,\n\t}",
        "\tlocal remainingRow = profile.inventory[stackId]\n\tlocal result = {\n\t\tstackId = stackId,\n\t\tsoldQty = q.qty,\n\t\tremainingQty = remainingRow and remainingRow.quantity or 0,\n\t\tinvRow = remainingRow and {\n\t\t\tid = remainingRow.id,\n\t\t\tcatalogueId = remainingRow.catalogueId,\n\t\t\tassetId = remainingRow.assetId,\n\t\t\tname = remainingRow.name,\n\t\t\trarity = remainingRow.rarity,\n\t\t\tvalue = remainingRow.value,\n\t\t\tquantity = remainingRow.quantity,\n\t\t\tlocked = remainingRow.locked,\n\t\t\tequipped = remainingRow.equipped,\n\t\t\trecent = remainingRow.recent,\n\t\t} or nil,\n\t\tpayout = q.payout,\n\t\tbalance = profile.wallet.balance,\n\t\tinvVersion = profile.invVersion,\n\t\tquoteVersion = profile.quoteVersion,\n\t\tstateRev = profile.stateRev or 0,\n\t}",
        "InventoryService.sell absolute state",
    )
    return src


def patch_upgrade(src):
    src = replace_exact(
        src,
        "\tprofile.upgrades[id] = q.level + 1\n\tprofile.wallet.balance = profile.wallet.balance - q.cost\n\tprofile.quoteVersion += 1\n\tif self._onMutate then self._onMutate(profile) end\n\treturn true, nil, {\n\t\tkind = id,\n\t\tnewLevel = profile.upgrades[id],\n\t\tcost = q.cost,\n\t\tbalance = profile.wallet.balance,\n\t\tquoteVersion = profile.quoteVersion,\n\t}",
        "\tprofile.upgrades[id] = q.level + 1\n\tprofile.wallet.balance = profile.wallet.balance - q.cost\n\tprofile.quoteVersion += 1\n\tprofile.stateRev = (profile.stateRev or 0) + 1\n\tif self._onMutate then self._onMutate(profile) end\n\treturn true, nil, {\n\t\tkind = id,\n\t\tnewLevel = profile.upgrades[id],\n\t\tcost = q.cost,\n\t\tbalance = profile.wallet.balance,\n\t\tquoteVersion = profile.quoteVersion,\n\t\tstateRev = profile.stateRev,\n\t}",
        "UpgradeService.buy stateRev",
    )
    src = replace_exact(
        src,
        "\tprofile.upgrades.multi = q.level + 1\n\tprofile.quoteVersion += 1\n\tif self._onMutate then self._onMutate(profile) end\n\treturn true, nil, {\n\t\tkind = \"multi\",\n\t\tnewLevel = profile.upgrades.multi,\n\t\tcostTix = q.cost,\n\t\ttickets = profile.wallet.tickets,\n\t\tfraction = profile.wallet.fraction,\n\t\tquoteVersion = profile.quoteVersion,\n\t}",
        "\tprofile.upgrades.multi = q.level + 1\n\tprofile.quoteVersion += 1\n\tprofile.stateRev = (profile.stateRev or 0) + 1\n\tif self._onMutate then self._onMutate(profile) end\n\treturn true, nil, {\n\t\tkind = \"multi\",\n\t\tnewLevel = profile.upgrades.multi,\n\t\tcostTix = q.cost,\n\t\ttickets = profile.wallet.tickets,\n\t\tfraction = profile.wallet.fraction,\n\t\tquoteVersion = profile.quoteVersion,\n\t\tstateRev = profile.stateRev,\n\t}",
        "UpgradeService.buyMultiOpen stateRev",
    )
    return src


def patch_rebirth(src):
    return replace_exact(
        src,
        "\t\tquoteVersion = profile.quoteVersion,\n\t\tsnapshot = snapshot,",
        "\t\tquoteVersion = profile.quoteVersion,\n\t\tstateRev = profile.stateRev or 0,\n\t\tsnapshot = snapshot,",
        "RebirthService.commit stateRev",
    )


def patch_equip(src):
    src = replace_exact(
        src,
        "\tprofile.invVersion += 1\n\treturn true, nil, {\n\t\tstackId = stackId,\n\t\tassetId = allowed.assetIdStr,\n\t\tequipped = true,\n\t\tinvVersion = profile.invVersion,\n\t}",
        "\tprofile.invVersion += 1\n\tprofile.stateRev = (profile.stateRev or 0) + 1\n\treturn true, nil, {\n\t\tstackId = stackId,\n\t\tassetId = allowed.assetIdStr,\n\t\tequipped = true,\n\t\tinvVersion = profile.invVersion,\n\t\tstateRev = profile.stateRev,\n\t\tinvRow = {\n\t\t\tid = row.id,\n\t\t\tcatalogueId = row.catalogueId,\n\t\t\tassetId = row.assetId,\n\t\t\tname = row.name,\n\t\t\trarity = row.rarity,\n\t\t\tvalue = row.value,\n\t\t\tquantity = row.quantity,\n\t\t\tlocked = row.locked,\n\t\t\tequipped = row.equipped,\n\t\t\trecent = row.recent,\n\t\t},\n\t}",
        "EquipService.equip stateRev",
    )
    src = replace_exact(
        src,
        "\t\tprofile.equipped = {}\n\t\tprofile.invVersion += 1\n\t\treturn true, nil, { equipped = {}, invVersion = profile.invVersion }",
        "\t\tprofile.equipped = {}\n\t\tprofile.invVersion += 1\n\t\tprofile.stateRev = (profile.stateRev or 0) + 1\n\t\treturn true, nil, { equipped = {}, invVersion = profile.invVersion, stateRev = profile.stateRev }",
        "EquipService.unequip all stateRev",
    )
    src = replace_exact(
        src,
        "\tprofile.invVersion += 1\n\treturn true, nil, {\n\t\tstackId = stackId,\n\t\tequipped = false,\n\t\tinvVersion = profile.invVersion,\n\t}",
        "\tprofile.invVersion += 1\n\tprofile.stateRev = (profile.stateRev or 0) + 1\n\treturn true, nil, {\n\t\tstackId = stackId,\n\t\tequipped = false,\n\t\tinvVersion = profile.invVersion,\n\t\tstateRev = profile.stateRev,\n\t\tinvRow = {\n\t\t\tid = row.id,\n\t\t\tcatalogueId = row.catalogueId,\n\t\t\tassetId = row.assetId,\n\t\t\tname = row.name,\n\t\t\trarity = row.rarity,\n\t\t\tvalue = row.value,\n\t\t\tquantity = row.quantity,\n\t\t\tlocked = row.locked,\n\t\t\tequipped = row.equipped,\n\t\t\trecent = row.recent,\n\t\t},\n\t}",
        "EquipService.unequip one stateRev",
    )
    return src


def patch_net_router(src):
    src = replace_exact(
        src,
        """\t\tif not checkMinInterval(profile, "Open", P.RateLimits.OpenCase.minInterval, now) then
\t\t\t-- Allow duplicate requestId replay even inside cooldown window
\t\t\tlocal cached = self._PlayerDataService:findRequest(profile, payload.requestId)
\t\t\tif cached then
\t\t\t\treturn P.ok(cached.response and cached.response.data or nil, nil, C.DUPLICATE_IGNORED)
\t\t\tend
\t\t\treturn P.err(C.RATE_LIMITED)
\t\tend""",
        """\t\t-- Allow duplicate requestId replay and reject concurrent in-flight opens before cooldown
\t\tlocal cached = self._PlayerDataService:findRequest(profile, payload.requestId)
\t\tif cached then
\t\t\treturn P.ok(cached.response and cached.response.data or nil, nil, C.DUPLICATE_IGNORED)
\t\tend
\t\tif profile.inFlight then
\t\t\treturn P.err(C.BUSY)
\t\tend
\t\tif not checkMinInterval(profile, "Open", P.RateLimits.OpenCase.minInterval, now) then
\t\t\treturn P.err(C.RATE_LIMITED)
\t\tend""",
        "NetRouter.OpenCase single-flight before cooldown",
    )
    src = replace_exact(
        src,
        """\t\tif not checkMinInterval(profile, "Open", P.RateLimits.OpenAgain.minInterval, now) then
\t\t\tlocal cached = self._PlayerDataService:findRequest(profile, payload.requestId)
\t\t\tif cached then
\t\t\t\treturn P.ok(cached.response and cached.response.data or nil, nil, C.DUPLICATE_IGNORED)
\t\t\tend
\t\t\treturn P.err(C.RATE_LIMITED)
\t\tend""",
        """\t\tlocal cached = self._PlayerDataService:findRequest(profile, payload.requestId)
\t\tif cached then
\t\t\treturn P.ok(cached.response and cached.response.data or nil, nil, C.DUPLICATE_IGNORED)
\t\tend
\t\tif profile.inFlight then
\t\t\treturn P.err(C.BUSY)
\t\tend
\t\tif not checkMinInterval(profile, "Open", P.RateLimits.OpenAgain.minInterval, now) then
\t\t\treturn P.err(C.RATE_LIMITED)
\t\tend""",
        "NetRouter.OpenAgain single-flight before cooldown",
    )
    src = replace_exact(
        src,
        """\t\tlocal data = { changed = changed, settings = profile.settingsObj:snapshot() }
\t\treturn P.ok(data, data)
\tend""",
        """\t\tprofile.stateRev = (profile.stateRev or 0) + 1
\t\tlocal data = { changed = changed, settings = profile.settingsObj:snapshot(), stateRev = profile.stateRev }
\t\treturn P.ok(data, data)

\telseif endpoint == "ResetSettings" then
\t\tif type(payload) ~= "table" or not hasOnlyKeys(payload, { category = true, confirmed = true }) then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tif not isValidString(payload.category, 1, P.MAX_STRING_LEN) then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tif payload.confirmed ~= nil and type(payload.confirmed) ~= "boolean" then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tif payload.category == "All" and payload.confirmed ~= true then
\t\t\treturn P.err(C.INVALID_PAYLOAD, "Explicit confirmation required.")
\t\tend
\t\tlocal rl = P.RateLimits.Default
\t\tif not checkTokenBucket(profile, "ResetSettings", rl.burst, rl.refillPerSec, now) then
\t\t\treturn P.err(C.RATE_LIMITED)
\t\tend
\t\tif not profile.settingsObj then
\t\t\treturn P.err(C.UNAVAILABLE)
\t\tend
\t\tlocal ok, reason, changed = profile.settingsObj:reset(payload.category)
\t\tif not ok then
\t\t\treturn P.err(C.INVALID_PAYLOAD, reason)
\t\tend
\t\tprofile.stateRev = (profile.stateRev or 0) + 1
\t\tlocal data = { changed = changed, settings = profile.settingsObj:snapshot(), stateRev = profile.stateRev }
\t\treturn P.ok(data, data)
\tend""",
        "NetRouter.SetSetting stateRev + ResetSettings",
    )
    return src


def patch_bootstrap(src):
    return replace_exact(
        src,
        """\t\t\telseif res and not res.ok then
\t\t\t\tre.StateDelta:FireClient(player, { error = res })
\t\t\tend""",
        """\t\t\telseif res and not res.ok then
\t\t\t\tlocal errDelta = { error = res }
\t\t\t\tif name == "SetSetting" or name == "ResetSettings" then
\t\t\t\t\tlocal profile = playerData:get(player.UserId)
\t\t\t\t\tif profile then
\t\t\t\t\t\terrDelta.stateRev = profile.stateRev or 0
\t\t\t\t\t\tif profile.settingsObj then
\t\t\t\t\t\t\terrDelta.settings = profile.settingsObj:snapshot()
\t\t\t\t\t\tend
\t\t\t\t\tend
\t\t\t\tend
\t\t\t\tre.StateDelta:FireClient(player, errDelta)
\t\t\tend""",
        "Bootstrap settings rejection rollback payload",
    )


def patch_ticket_deck(src):
    # 1. Track serverStateRev, openInFlight, pendingOpenIntent
    src = replace_exact(
        src,
        "local serverInvVersion = 0\nlocal serverQuoteVersion = 0",
        "local serverInvVersion = 0\nlocal serverQuoteVersion = 0\nlocal serverStateRev = -1\nlocal openInFlight = false\nlocal pendingOpenIntent = nil",
        "TicketDeck serverStateRev & openInFlight vars",
    )

    # 2. Helper to reuse requestId for transient retries of same open intent
    src = replace_exact(
        src,
        """local function newRequestId(tag)""",
        """local function resolveOpenRequestId(tag, intentKey, genFn)
\tif pendingOpenIntent and pendingOpenIntent.key == intentKey then
\t\treturn pendingOpenIntent.requestId
\tend
\tlocal rid = genFn(tag)
\tpendingOpenIntent = { key = intentKey, requestId = rid }
\treturn rid
end

local function newRequestId(tag)""",
        "TicketDeck resolveOpenRequestId helper",
    )

    # 3. Replace InventoryModel:applyServerSell with absolute setter (never subtracts)
    src = replace_exact(
        src,
        """function InventoryModel:applyServerSell(id, soldQty)
    local row=self.rows[id]
    if not row then return end
    local q=tonumber(soldQty) or row.quantity
    row.quantity-=q
    if row.quantity<=0 then
        self.rows[id]=nil
        self.picked[id]=nil
        if self.selected==id then self.selected=nil end
    end
    self._version+=1
end""",
        """function InventoryModel:applyServerQuantity(id, remainingQty)
    local row=self.rows[id]
    if not row then return end
    local q=tonumber(remainingQty) or 0
    if q<=0 then
        self.rows[id]=nil
        self.picked[id]=nil
        if self.selected==id then self.selected=nil end
    else
        row.quantity=q
    end
    self._version+=1
end
function InventoryModel:applyServerSell(id, remainingQty)
    return self:applyServerQuantity(id, remainingQty)
end""",
        "TicketDeck InventoryModel absolute quantity setter",
    )

    # 4. Guard openQuantity against openInFlight
    src = replace_exact(
        src,
        """openQuantity=function(back,requested,from)
\tif not active(back) or (back~="Select" and back~="Reward" and back~="Sold") then return end""",
        """openQuantity=function(back,requested,from)
\tif openInFlight then return end
\tif not active(back) or (back~="Select" and back~="Reward" and back~="Sold") then return end""",
        "TicketDeck openQuantity openInFlight guard",
    )

    # 5. Disable ConfirmQuantity submit while openInFlight
    src = replace_exact(
        src,
        "\t\tenabled(submit,q.accepted and ready,green)",
        "\t\tenabled(submit,q.accepted and ready and not openInFlight,green)",
        "TicketDeck ConfirmQuantity disabled during openInFlight",
    )

    # 6. Guard nextSample with openInFlight + requestId reuse on transient failure
    src = replace_exact(
        src,
        """local function nextSample(requested,from)
\tif q3ReopenBlocked(q3OpenLockEnd,os.clock(),instant) then
\t\tq3Log("blocked_reopen",{caseIndex=index,quantity=requested,remainingSeconds=math.max(0,q3OpenLockEnd-os.clock()),reason="spin_lock"})
\t\treturn false,"BUSY"
\tend
\tif from and from~=0 and from~=receipt then return false,"STALE_QUOTE" end
\tlocal okCall,res
\tif from and from~=0 then
\t\tokCall,res=pcall(function()
\t\t\treturn NetRF.OpenAgain:InvokeServer({requestId=newRequestId("again")})
\t\tend)
\telse
\t\tokCall,res=pcall(function()
\t\t\treturn NetRF.OpenCase:InvokeServer({caseId=index,qty=requested,requestId=newRequestId("open")})
\t\tend)
\tend
\tif not okCall or type(res)~="table" or not res.ok or type(res.data)~="table" or type(res.data.receipt)~="table" then
\t\tlocal code=(type(res)=="table" and res.code) or "INVALID_PAYLOAD"
\t\tlocal msg=(type(res)=="table" and res.message) or nil
\t\tshowNetError(code,msg)
\t\treturn false,code
\tend
\tlocal data=res.data""",
        """local function nextSample(requested,from)
\tif openInFlight then
\t\treturn false,"BUSY"
\tend
\tif q3ReopenBlocked(q3OpenLockEnd,os.clock(),instant) then
\t\tq3Log("blocked_reopen",{caseIndex=index,quantity=requested,remainingSeconds=math.max(0,q3OpenLockEnd-os.clock()),reason="spin_lock"})
\t\treturn false,"BUSY"
\tend
\tif from and from~=0 and from~=receipt then return false,"STALE_QUOTE" end
\tlocal isAgain=from and from~=0
\tlocal intentKey=isAgain and ("again:"..tostring(from)) or ("open:"..tostring(index)..":"..tostring(requested)..":"..tostring(receipt))
\tlocal reqId=resolveOpenRequestId(isAgain and "again" or "open",intentKey,newRequestId)
\topenInFlight=true
\tif sf then sf:SetAttribute("OpenInFlight",true) end
\tif refreshQuantity then refreshQuantity() end
\tlocal okCall,res
\tif isAgain then
\t\tokCall,res=pcall(function()
\t\t\treturn NetRF.OpenAgain:InvokeServer({requestId=reqId})
\t\tend)
\telse
\t\tokCall,res=pcall(function()
\t\t\treturn NetRF.OpenCase:InvokeServer({caseId=index,qty=requested,requestId=reqId})
\t\tend)
\tend
\topenInFlight=false
\tif sf then sf:SetAttribute("OpenInFlight",false) end
\tif not okCall or type(res)~="table" or not res.ok or type(res.data)~="table" or type(res.data.receipt)~="table" then
\t\tlocal code=(type(res)=="table" and res.code) or "INVALID_PAYLOAD"
\t\tlocal msg=(type(res)=="table" and res.message) or nil
\t\tlocal transient=(not okCall) or code=="BUSY" or code=="RATE_LIMITED" or code=="UNAVAILABLE"
\t\tif not transient then pendingOpenIntent=nil end
\t\tshowNetError(code,msg)
\t\tif refreshQuantity then refreshQuantity() end
\t\treturn false,code
\tend
\tpendingOpenIntent=nil
\tlocal data=res.data""",
        "TicketDeck nextSample openInFlight & retry requestId reuse",
    )

    # 7. OpenAgain button ready() check + callback guard
    src = replace_exact(
        src,
        """\t\t\tlocal function ready() return valid("Reward") end""",
        """\t\t\tlocal function ready() return valid("Reward") and not openInFlight end""",
        "TicketDeck OpenAgain ready guard",
    )
    src = replace_exact(
        src,
        """\t\t\t\tif not valid(back) or (not instant and awaitingModel(index)) then return end""",
        """\t\t\t\tif openInFlight or not valid(back) or (not instant and awaitingModel(index)) then return end""",
        "TicketDeck OpenAgain callback guard",
    )

    # 8. Picker confirmation sends OpenCase (from = 0), not OpenAgain with old receipt id!
    src = replace_exact(
        src,
        """\thalt()
\tlocal okOpen,errCode=nextSample(count,from)""",
        """\tif openInFlight then return end
\thalt()
\t-- Confirming from the Quantity picker always opens the revised qty via OpenCase.
\tlocal dispatchFrom=picked and 0 or from
\tlocal okOpen,errCode=nextSample(count,dispatchFrom)""",
        "TicketDeck start picker dispatchFrom=0 + openInFlight guard",
    )

    # 9. Settings confirm passes explicit confirmation=true for All
    src = replace_exact(
        src,
        """            if kind=="restore" then previewOutcome=nil;ctx.reset("All");say("All settings restored to defaults.")""",
        """            if kind=="restore" then previewOutcome=nil;ctx.reset("All",true);say("All settings restored to defaults.")""",
        "TicketDeck mountSettings explicit confirm for reset All",
    )

    # 10. Settings reset routes through server ResetSettings + add applyServerSnapshot helper
    src = replace_exact(
        src,
        """function settings.reset(category)
    local ok,why,changed=settings.model:reset(category)
    if not ok then return false,why end
    sf:SetAttribute("SettingsLastReset",category)
    if next(changed) then settings.apply(changed) end
    return true,nil,changed
end""",
        """function settings.applyServerSnapshot(snap)
    if type(snap)~="table" or not settings.model then return end
    local changed={}
    if type(snap.skipOwned)=="boolean" then
        local okOwn,_,dOwn=settings.model:setSkipOwned(snap.skipOwned)
        if okOwn and type(dOwn)=="table" then merge(changed,dOwn) end
    end
    for k,v in pairs(snap) do
        if k~="skipOwned" then
            local okSet,_,d=settings.model:set(k,v)
            if okSet and type(d)=="table" then merge(changed,d) end
        end
    end
    if next(changed) and settings.apply then settings.apply(changed) end
end
function settings.reset(category,confirmed)
    if category=="All" and confirmed~=true then return false,"confirmation-required" end
    local ok,why,changed=settings.model:reset(category)
    if not ok then return false,why end
    sf:SetAttribute("SettingsLastReset",category)
    if next(changed) then settings.apply(changed) end
    if NetRE and NetRE.ResetSettings then
        NetRE.ResetSettings:FireServer({category=category,confirmed=(category=="All") and true or nil})
    end
    return true,nil,changed
end""",
        "TicketDeck settings.reset server routing & applyServerSnapshot",
    )

    # 11. applyServerSnapshot monotonic stateRev + settings helper
    src = replace_exact(
        src,
        """applyServerSnapshot=function(snap)
\tif type(snap)~="table" then return end
\tif type(snap.invVersion)=="number" then serverInvVersion=snap.invVersion end""",
        """applyServerSnapshot=function(snap)
\tif type(snap)~="table" then return end
\tif type(snap.stateRev)=="number" then
\t\tif snap.stateRev<=serverStateRev then return end
\t\tserverStateRev=snap.stateRev
\tend
\tif type(snap.invVersion)=="number" then serverInvVersion=snap.invVersion end""",
        "TicketDeck applyServerSnapshot stateRev check",
    )
    src = replace_exact(
        src,
        """\tif type(snap.settings)=="table" and settings.model and settings.apply then
\t\tlocal changed={}
\t\tfor k,v in pairs(snap.settings) do
\t\t\tif settings.model:get(k)~=v then
\t\t\t\tlocal okSet,_,d=settings.model:set(k,v)
\t\t\t\tif okSet and type(d)=="table" then
\t\t\t\t\tfor dk,dv in pairs(d) do changed[dk]=dv end
\t\t\t\tend
\t\t\tend
\t\tend
\t\tif next(changed) then settings.apply(changed) end
\tend""",
        """\tif type(snap.settings)=="table" and settings.applyServerSnapshot then
\t\tsettings.applyServerSnapshot(snap.settings)
\tend""",
        "TicketDeck applyServerSnapshot settings sync",
    )

    # 12. applyServerDelta: error rollback, monotonic stateRev idempotency, absolute invRow/remainingQty, settings helper
    src = replace_exact(
        src,
        """applyServerDelta=function(delta)
\tif type(delta)~="table" then return end
\tif delta.error then
\t\tshowNetError(delta.error.code,delta.error.message)
\t\treturn
\tend
\tif type(delta.invVersion)=="number" then serverInvVersion=delta.invVersion end""",
        """applyServerDelta=function(delta)
\tif type(delta)~="table" then return end
\tif delta.error then
\t\tshowNetError(delta.error.code,delta.error.message)
\t\tif type(delta.settings)=="table" and settings.applyServerSnapshot then
\t\t\tif type(delta.stateRev)~="number" or delta.stateRev>=serverStateRev then
\t\t\t\tsettings.applyServerSnapshot(delta.settings)
\t\t\tend
\t\tend
\t\treturn
\tend
\tif type(delta.stateRev)=="number" then
\t\tif delta.stateRev<=serverStateRev then return end
\t\tserverStateRev=delta.stateRev
\tend
\tif delta.inventory then
\t\tapplyServerSnapshot(delta)
\t\treturn
\tend
\tif type(delta.invVersion)=="number" then serverInvVersion=delta.invVersion end""",
        "TicketDeck applyServerDelta stateRev idempotency & error rollback",
    )
    src = replace_exact(
        src,
        """\tif type(delta.invRow)=="table" and inventorySurface.rebirthData then
\t\tlocal invData=inventorySurface.rebirthData()
\t\tif invData and invData.applyServerRow then
\t\t\tinvData:applyServerRow(delta.invRow)
\t\t\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\t\tend
\tend
\tif type(delta.stackId)=="number" and type(delta.locked)=="boolean" and inventorySurface.rebirthData then
\t\tlocal invData=inventorySurface.rebirthData()
\t\tif invData and invData.applyServerLock then
\t\t\tinvData:applyServerLock(delta.stackId,delta.locked)
\t\t\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\t\tend
\tend
\tif type(delta.stackId)=="number" and type(delta.soldQty)=="number" and inventorySurface.rebirthData then
\t\tlocal invData=inventorySurface.rebirthData()
\t\tif invData and invData.applyServerSell then
\t\t\tinvData:applyServerSell(delta.stackId,delta.soldQty)
\t\t\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\t\tend
\tend
\tif type(delta.settings)=="table" and settings.model and settings.apply then
\t\tlocal changed={}
\t\tfor k,v in pairs(delta.settings) do
\t\t\tif settings.model:get(k)~=v then
\t\t\t\tlocal okSet,_,d=settings.model:set(k,v)
\t\t\t\tif okSet and type(d)=="table" then
\t\t\t\t\tfor dk,dv in pairs(d) do changed[dk]=dv end
\t\t\t\tend
\t\t\tend
\t\tend
\t\tif next(changed) then settings.apply(changed) end
\tend
\tif type(delta.rebirth)=="table" and type(delta.rebirth.count)=="number" then
\t\trebirth.count=delta.rebirth.count
\t\tsf:SetAttribute("RebirthCount",rebirth.count)
\tend
\tif delta.inventory then
\t\tapplyServerSnapshot(delta)
\tend""",
        """\tif type(delta.invRow)=="table" and inventorySurface.rebirthData then
\t\tlocal invData=inventorySurface.rebirthData()
\t\tif invData and invData.applyServerRow then
\t\t\tinvData:applyServerRow(delta.invRow)
\t\t\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\t\tend
\telseif type(delta.stackId)=="number" and type(delta.remainingQty)=="number" and inventorySurface.rebirthData then
\t\tlocal invData=inventorySurface.rebirthData()
\t\tif invData and invData.applyServerQuantity then
\t\t\tinvData:applyServerQuantity(delta.stackId,delta.remainingQty)
\t\t\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\t\tend
\telseif type(delta.stackId)=="number" and type(delta.locked)=="boolean" and inventorySurface.rebirthData then
\t\tlocal invData=inventorySurface.rebirthData()
\t\tif invData and invData.applyServerLock then
\t\t\tinvData:applyServerLock(delta.stackId,delta.locked)
\t\t\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\t\tend
\tend
\tif type(delta.settings)=="table" and settings.applyServerSnapshot then
\t\tsettings.applyServerSnapshot(delta.settings)
\tend
\tif type(delta.rebirth)=="table" and type(delta.rebirth.count)=="number" then
\t\trebirth.count=delta.rebirth.count
\t\tsf:SetAttribute("RebirthCount",rebirth.count)
\tend""",
        "TicketDeck applyServerDelta absolute invRow/remainingQty & settings helper",
    )

    return src


def main():
    assert os.path.isfile(BACKUP_PATH), f"Backup missing: {BACKUP_PATH}"
    backup_sha = sha256_file(BACKUP_PATH)
    assert backup_sha == EXPECTED_BACKUP_SHA, f"Backup SHA mismatch: {backup_sha}"
    print(f"Verified backup SHA: {backup_sha}")

    with open(BACKUP_PATH, "r", encoding="utf-8") as f:
        xml = f.read()

    patches = [
        ("-- Shared/Protocol.luau", patch_protocol, "Protocol"),
        ("-- ServerScriptService/Services/PlayerDataService.luau", patch_player_data, "PlayerDataService"),
        ("-- ServerScriptService/Services/EconomyService.luau", patch_economy, "EconomyService"),
        ("-- ServerScriptService/Services/InventoryService.luau", patch_inventory, "InventoryService"),
        ("-- ServerScriptService/Services/UpgradeService.luau", patch_upgrade, "UpgradeService"),
        ("-- ServerScriptService/Services/RebirthService.luau", patch_rebirth, "RebirthService"),
        ("-- ServerScriptService/Services/EquipService.luau", patch_equip, "EquipService"),
        ("-- ServerScriptService/Services/NetRouter.luau", patch_net_router, "NetRouter"),
        ("-- ServerScriptService/Services/Bootstrap.server.luau", patch_bootstrap, "Bootstrap"),
    ]

    for marker, fn, label in patches:
        xml, _ = replace_cdata_source(xml, marker, fn, label)
        print(f"Patched CDATA: {label}")

    td_name_idx = xml.find('<string name="Name">TicketDeckV4</string>')
    assert td_name_idx != -1, "TicketDeckV4 not found"
    src_open = '<ProtectedString name="Source"><![CDATA['
    src_close = ']]></ProtectedString>'
    prop_start = xml.rfind("<Properties>", 0, td_name_idx)
    prop_end = xml.find("</Properties>", td_name_idx)
    s0 = xml.find(src_open, prop_start, prop_end)
    assert s0 != -1, "TicketDeckV4 Source not inside its <Properties>"
    s1 = xml.find(src_close, s0 + len(src_open), prop_end)
    assert s1 != -1, "TicketDeckV4 Source CDATA closing tag missing"
    td_old = xml[s0 + len(src_open) : s1]
    td_new = patch_ticket_deck(td_old)
    assert "]]>" not in td_new, "CDATA terminator appeared in patched TicketDeckV4"
    xml = xml[: s0 + len(src_open)] + td_new + xml[s1:]
    print(f"Patched CDATA: TicketDeckV4 ({len(td_old)} -> {len(td_new)} bytes)")

    os.makedirs(TMP_DIR, exist_ok=True)
    with open(TMP_OUT, "w", encoding="utf-8") as f:
        f.write(xml)

    # Validate XML structure
    ET.parse(TMP_OUT)
    out_sha = sha256_file(TMP_OUT)
    print(f"Wrote temp place: {TMP_OUT}")
    print(f"Temp SHA: {out_sha}")

    count = extract_sources(TMP_OUT, EXTRACTED_OUT)
    print(f"Regenerated {EXTRACTED_OUT} ({count} modules/scripts)")


if __name__ == "__main__":
    main()
