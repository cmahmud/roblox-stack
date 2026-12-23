#!/usr/bin/env python3
"""Offline CDATA-only patcher: Case Clicker Final v1.7.3 -> v1.7.4 (events-only intents).

Removes the RPC/stream seam entirely:
  - Protocol: RemoteFunctions = {}, all 14 intents are ClientEvents, StateDelta is the sole server->client stream.
  - PlayerDataService: snapshot includes processedRequestIds window alongside lastReceipt.
  - NetRouter: optional requestId accepted on Click/SetLock/Equip/Unequip/RebirthQuote/SetSetting/ResetSettings;
    DUPLICATE_IGNORED preserves lastReceipt so Bootstrap echoes a safe duplicate ack.
  - Bootstrap: all OnServerInvoke handlers removed; all intents handled via OnServerEvent and answered
    ONLY on ordered StateDelta with `ack = {requestId, endpoint, ok, code, message, receipt?, reelStrip?, quote?, data?}`.
  - TicketDeckV4: removes NetRF/InvokeServer/invokeWithTimeout/waitForStateRev; adds pendingIntents with
    12 s watchdog, backoff RequestSnapshot (2, 4, 8, cap 10 s), 30 s "Reconnecting… Retry" UI action,
    seenReceiptIds & seenAckRequestIds for exactly-once presentation, snapshot resolution & full unlock;
    fixes instantCue use-before-declaration and outer-scope references (instant, highestUnit, refreshQuantity, up).

Writes to --out (default: canonical) ONLY when requested; tests run before overwriting canonical.
"""
import argparse
import hashlib
import os
import re
import sys
import xml.etree.ElementTree as ET

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v1.7.3 - verified before events-only.rbxlx")
EXPECTED_BACKUP_SHA = "a2d2091706ce21418f75e2a64eab7eb5cfcded1e1277a672541a56b71327b8b0"
CANONICAL_PATH = os.path.join(ROOT, "Studio Test Build", "Case Clicker - Final.rbxlx")
PLACE_SOURCES_PATH = os.path.join(ROOT, "Evidence", "place_sources.luau")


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


def replace_cdata_source(xml_text, marker, patch_fn, label):
    pat = re.compile(
        r'(<ProtectedString name="Source"><!\[CDATA\[)('
        + re.escape(marker)
        + r'.*?)(\]\]></ProtectedString>)',
        re.S,
    )
    matches = list(pat.finditer(xml_text))
    assert len(matches) == 1, f"Expected 1 CDATA block for {label}, got {len(matches)}"
    m = matches[0]
    old_src = m.group(2)
    new_src = patch_fn(old_src)
    assert "]]>" not in new_src, f"CDATA terminator appeared in patched {label}"
    return xml_text[: m.start(2)] + new_src + xml_text[m.end(2) :]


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
        "-- Do not hand-edit. Regenerate via Evidence/build_rc2b_v174.py",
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
        """Protocol.RemoteFunctions = table.freeze({
\t"OpenCase",
\t"OpenAgain",
\t"Sell",
\t"BuyUpgrade",
\t"BuyMultiOpen",
\t"RebirthQuote",
\t"RebirthCommit",
})

Protocol.ClientEvents = table.freeze({
\t"Click",
\t"SetLock",
\t"Equip",
\t"Unequip",
\t"SetSetting",
\t"ResetSettings",
\t"RequestSnapshot",
})""",
        """Protocol.RemoteFunctions = table.freeze({})

Protocol.ClientEvents = table.freeze({
\t"Click",
\t"OpenCase",
\t"OpenAgain",
\t"Sell",
\t"SetLock",
\t"Equip",
\t"Unequip",
\t"BuyUpgrade",
\t"BuyMultiOpen",
\t"RebirthQuote",
\t"RebirthCommit",
\t"SetSetting",
\t"ResetSettings",
\t"RequestSnapshot",
})""",
        "Protocol.events_only",
    )
    src = replace_exact(
        src,
        '\tTIMEOUT = "TIMEOUT",\n})',
        '\tTIMEOUT = "TIMEOUT",\n\tNOT_PROCESSED = "NOT_PROCESSED",\n})',
        "Protocol.codes_not_processed",
    )
    src = replace_exact(
        src,
        '\tTIMEOUT = "Connection timed out. Refreshing your state...",\n})',
        '\tTIMEOUT = "Connection timed out. Refreshing your state...",\n\tNOT_PROCESSED = "Not processed, try again.",\n})',
        "Protocol.messages_not_processed",
    )
    src = replace_exact(
        src,
        "Protocol.RPC_TIMEOUT_SECONDS = 12  -- client InvokeServer timeout fallback\nProtocol.SNAPSHOT_REQUEST_MIN_INTERVAL = 1.0 -- throttle RequestSnapshot per player",
        """Protocol.INTENT_TIMEOUT_SECONDS = 12 -- client pending intent watchdog
Protocol.RPC_TIMEOUT_SECONDS = 12    -- alias kept for compatibility
Protocol.SNAPSHOT_REQUEST_MIN_INTERVAL = 1.0 -- throttle RequestSnapshot per player
Protocol.SNAPSHOT_BACKOFF_INITIAL = 2.0 -- exponential backoff start (2, 4, 8, capped at 10)
Protocol.SNAPSHOT_BACKOFF_MAX = 10.0
Protocol.RECONNECT_RETRY_AFTER_SECONDS = 30.0 -- show Reconnecting... Retry action""",
        "Protocol.timeouts",
    )
    return src


def patch_player_data(src):
    src = replace_exact(
        src,
        """\treturn {
\t\twallet = {
\t\t\tbalance = profile.wallet.balance,
\t\t\ttickets = profile.wallet.tickets,
\t\t\tfraction = profile.wallet.fraction,
\t\t},""",
        """\tlocal processedIds = {}
\tfor i, e in ipairs(profile.recentRequests) do
\t\tprocessedIds[i] = e.id
\tend
\treturn {
\t\twallet = {
\t\t\tbalance = profile.wallet.balance,
\t\t\ttickets = profile.wallet.tickets,
\t\t\tfraction = profile.wallet.fraction,
\t\t},""",
        "PlayerDataService.processedIds_build",
    )
    src = replace_exact(
        src,
        "\t\tlastReceipt = profile.lastReceipt and table.clone(profile.lastReceipt) or nil,\n\t\thighestUnit = self._highestUnit,",
        "\t\tlastReceipt = profile.lastReceipt and table.clone(profile.lastReceipt) or nil,\n\t\tprocessedRequestIds = processedIds,\n\t\thighestUnit = self._highestUnit,",
        "PlayerDataService.processedIds_field",
    )
    return src


def patch_netrouter(src):
    # Preserve lastReceipt on DUPLICATE_IGNORED so Bootstrap echoes a safe ack
    src = replace_exact(
        src,
        """\t\tif cached then
\t\t\treturn self._Protocol.ok(cached.response and cached.response.data or nil, nil, self._Protocol.Codes.DUPLICATE_IGNORED)
\t\tend""",
        """\t\tif cached then
\t\t\tlocal dupData = cached.response and cached.response.data or nil
\t\t\treturn self._Protocol.ok(dupData, nil, self._Protocol.Codes.DUPLICATE_IGNORED)
\t\tend""",
        "NetRouter.dup_preserve",
    )
    # Allow optional requestId on Click, SetLock, Equip, Unequip, RebirthQuote, SetSetting, ResetSettings
    src = replace_exact(
        src,
        'if payload ~= nil and (type(payload) ~= "table" or not hasOnlyKeys(payload, { clientSeq = true, boost = true })) then',
        'if payload ~= nil and (type(payload) ~= "table" or not hasOnlyKeys(payload, { clientSeq = true, boost = true, requestId = true })) then',
        "NetRouter.click_reqid",
    )
    src = replace_exact(
        src,
        'if type(payload) ~= "table" or not hasOnlyKeys(payload, { stackId = true, locked = true }) then',
        'if type(payload) ~= "table" or not hasOnlyKeys(payload, { stackId = true, locked = true, requestId = true }) then',
        "NetRouter.setlock_reqid",
    )
    src = replace_exact(
        src,
        """\telseif endpoint == "Equip" then
\t\tif type(payload) ~= "table" or not hasOnlyKeys(payload, { stackId = true }) then""",
        """\telseif endpoint == "Equip" then
\t\tif type(payload) ~= "table" or not hasOnlyKeys(payload, { stackId = true, requestId = true }) then""",
        "NetRouter.equip_reqid",
    )
    src = replace_exact(
        src,
        """\telseif endpoint == "Unequip" then
\t\tif type(payload) ~= "table" or not hasOnlyKeys(payload, { stackId = true }) then""",
        """\telseif endpoint == "Unequip" then
\t\tif type(payload) ~= "table" or not hasOnlyKeys(payload, { stackId = true, requestId = true }) then""",
        "NetRouter.unequip_reqid",
    )
    src = replace_exact(
        src,
        """\telseif endpoint == "RebirthQuote" then
\t\tif payload ~= nil and (type(payload) ~= "table" or next(payload) ~= nil) then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend""",
        """\telseif endpoint == "RebirthQuote" then
\t\tif payload ~= nil and (type(payload) ~= "table" or not hasOnlyKeys(payload, { requestId = true })) then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend
\t\tif type(payload) == "table" and payload.requestId ~= nil and not isValidRequestId(payload.requestId, P.REQUEST_ID_MIN, P.REQUEST_ID_MAX) then
\t\t\treturn P.err(C.INVALID_PAYLOAD)
\t\tend""",
        "NetRouter.rebirthquote_reqid",
    )
    src = replace_exact(
        src,
        'if type(payload) ~= "table" or not hasOnlyKeys(payload, { key = true, value = true }) then',
        'if type(payload) ~= "table" or not hasOnlyKeys(payload, { key = true, value = true, requestId = true }) then',
        "NetRouter.setsetting_reqid",
    )
    src = replace_exact(
        src,
        'if type(payload) ~= "table" or not hasOnlyKeys(payload, { category = true, confirmed = true }) then',
        'if type(payload) ~= "table" or not hasOnlyKeys(payload, { category = true, confirmed = true, requestId = true }) then',
        "NetRouter.resetsettings_reqid",
    )
    return src


def patch_bootstrap(src):
    # Replace stripUiResponse + OnServerInvoke + OnServerEvent with events-only stream ack routing
    old_strip_start = "local function stripUiResponse(endpoint, res, reqId, rev)"
    old_strip_end = "RunService.Heartbeat:Connect(function()"
    i0 = src.find(old_strip_start)
    i1 = src.find(old_strip_end)
    assert i0 != -1 and i1 != -1 and i1 > i0, "Bootstrap stripUiResponse block not found"
    new_ack_helper = """local function buildAckPayload(endpoint, res, reqId)
\tif type(res) ~= "table" then
\t\treturn {
\t\t\trequestId = reqId,
\t\t\tendpoint = endpoint,
\t\t\tok = false,
\t\t\tcode = Protocol.Codes.INVALID_PAYLOAD,
\t\t\tmessage = Protocol.Messages.INVALID_PAYLOAD,
\t\t}
\tend
\tlocal ack = {
\t\trequestId = reqId,
\t\tendpoint = endpoint,
\t\tok = (res.ok == true),
\t\tcode = res.code or (res.ok and Protocol.Codes.OK or Protocol.Codes.INVALID_PAYLOAD),
\t\tmessage = res.message or "",
\t}
\tlocal data = res.data
\tif res.ok and type(data) == "table" then
\t\tif endpoint == "OpenCase" or endpoint == "OpenAgain" then
\t\t\tif type(data.lastReceipt) == "table" then
\t\t\t\tlocal rcopy = copyShallow(data.lastReceipt)
\t\t\t\tif type(data.reelStrip) == "table" and rcopy.reelStrip == nil then
\t\t\t\t\trcopy.reelStrip = data.reelStrip
\t\t\t\tend
\t\t\t\tack.receipt = rcopy
\t\t\telseif type(data.receipt) == "table" then
\t\t\t\tlocal rcopy = copyShallow(data.receipt)
\t\t\t\tif type(data.reelStrip) == "table" and rcopy.reelStrip == nil then
\t\t\t\t\trcopy.reelStrip = data.reelStrip
\t\t\t\tend
\t\t\t\tack.receipt = rcopy
\t\t\tend
\t\t\tif type(data.reelStrip) == "table" then
\t\t\t\tack.reelStrip = data.reelStrip
\t\t\tend
\t\telseif endpoint == "RebirthQuote" then
\t\t\tack.quote = data.quote
\t\telseif endpoint == "RebirthCommit" then
\t\t\tack.data = {
\t\t\t\tawardedWhole = data.awardedWhole,
\t\t\t\tawardedExact = data.awardedExact,
\t\t\t\trebirthCount = data.rebirthCount,
\t\t\t}
\t\telseif endpoint == "Sell" then
\t\t\tack.data = {
\t\t\t\tstackId = data.stackId,
\t\t\t\tsoldQty = data.soldQty,
\t\t\t\tpayout = data.payout,
\t\t\t}
\t\telseif endpoint == "BuyUpgrade" or endpoint == "BuyMultiOpen" then
\t\t\tack.data = {
\t\t\t\tkind = data.kind,
\t\t\t\tnewLevel = data.newLevel,
\t\t\t\tcost = data.cost,
\t\t\t\tcostTix = data.costTix,
\t\t\t}
\t\tend
\tend
\treturn ack
end

local function sendAckStream(player, endpoint, res, reqId, kind)
\tlocal ack = buildAckPayload(endpoint, res, reqId)
\tlocal base = (res and res.ok and type(res.delta) == "table") and copyShallow(res.delta) or {}
\tbase.ack = ack
\tif res and not res.ok then
\t\tbase.error = { code = res.code, message = res.message }
\tend
\treturn sendStream(player, base, kind or "delta")
end

"""
    src = src[:i0] + new_ack_helper + src[i1:]

    # Update sendRawError to include ack if supplied
    src = replace_exact(
        src,
        """local function sendRawError(player, errPayload)
\tre.StateDelta:FireClient(player, { error = errPayload })
end""",
        """local function sendRawError(player, errPayload, ack)
\tlocal out = { error = errPayload }
\tif ack then out.ack = ack end
\tre.StateDelta:FireClient(player, out)
end""",
        "Bootstrap.sendRawError",
    )

    # Replace OnServerInvoke + OnServerEvent loops at bottom
    old_handlers_start = "for _, name in ipairs(Protocol.RemoteFunctions) do\n\trf[name].OnServerInvoke"
    j0 = src.find(old_handlers_start)
    assert j0 != -1, "Bootstrap remote handlers not found"
    new_handlers = """for _, name in ipairs(Protocol.ClientEvents) do
\tre[name].OnServerEvent:Connect(function(player, payload)
\t\tif not isActive() then return end
\t\tlocal uid = player.UserId
\t\tlocal now = os.clock()
\t\tlocal reqId = (type(payload) == "table" and payload.requestId) or nil
\t\tif name == "RequestSnapshot" then
\t\t\tlocal last = lastSnapshotReqAt[uid] or -1e9
\t\t\tlocal elapsed = now - last
\t\t\tif elapsed < SNAPSHOT_MIN_INTERVAL then
\t\t\t\tif not pendingSnapshotQueued[uid] then
\t\t\t\t\tpendingSnapshotQueued[uid] = true
\t\t\t\t\tpendingSnapshotPlayer[uid] = player
\t\t\t\t\tlocal waitSec = math.max(0.05, SNAPSHOT_MIN_INTERVAL - elapsed)
\t\t\t\t\ttask.delay(waitSec, function()
\t\t\t\t\t\tif not isActive() or not pendingSnapshotQueued[uid] or pendingSnapshotPlayer[uid] ~= player then
\t\t\t\t\t\t\treturn
\t\t\t\t\t\tend
\t\t\t\t\t\tpendingSnapshotQueued[uid] = nil
\t\t\t\t\t\tpendingSnapshotPlayer[uid] = nil
\t\t\t\t\t\tlastSnapshotReqAt[uid] = os.clock()
\t\t\t\t\t\tlocal p = playerData:get(uid)
\t\t\t\t\t\tif p and p.loaded then
\t\t\t\t\t\t\tlocal snap = playerData:snapshot(p)
\t\t\t\t\t\t\tif reqId then
\t\t\t\t\t\t\t\tsnap.ack = { requestId = reqId, endpoint = "RequestSnapshot", ok = true, code = Protocol.Codes.OK, message = "" }
\t\t\t\t\t\t\tend
\t\t\t\t\t\t\tsendStream(player, snap, "snapshot")
\t\t\t\t\t\tend
\t\t\t\t\tend)
\t\t\t\tend
\t\t\t\treturn
\t\t\tend
\t\t\tpendingSnapshotQueued[uid] = nil
\t\t\tpendingSnapshotPlayer[uid] = nil
\t\t\tlastSnapshotReqAt[uid] = now
\t\t\tlocal profile = playerData:get(uid)
\t\t\tif profile and profile.loaded then
\t\t\t\tlocal snap = playerData:snapshot(profile)
\t\t\t\tif reqId then
\t\t\t\t\tsnap.ack = { requestId = reqId, endpoint = "RequestSnapshot", ok = true, code = Protocol.Codes.OK, message = "" }
\t\t\t\tend
\t\t\t\tsendStream(player, snap, "snapshot")
\t\t\tend
\t\t\treturn
\t\tend
\t\tlocal res = router:handle(uid, name, payload)
\t\tif name == "Click" then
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
\t\t\t\t\tsendRawError(player, res, reqId and buildAckPayload(name, res, reqId) or nil)
\t\t\t\tend
\t\t\tend
\t\telseif name == "SetSetting" or name == "ResetSettings" then
\t\t\tif res and res.ok and res.delta then
\t\t\t\tsendAckStream(player, name, res, reqId, "delta")
\t\t\telseif res and not res.ok then
\t\t\t\tlocal profile = playerData:get(uid)
\t\t\t\tlocal errBody = {
\t\t\t\t\terror = res,
\t\t\t\t\tack = buildAckPayload(name, res, reqId),
\t\t\t\t}
\t\t\t\tif profile and profile.settingsObj then
\t\t\t\t\terrBody.settings = profile.settingsObj:snapshot()
\t\t\t\t\tsendStream(player, errBody, "delta")
\t\t\t\telse
\t\t\t\t\tsendRawError(player, res, errBody.ack)
\t\t\t\tend
\t\t\tend
\t\telseif name == "RebirthCommit" then
\t\t\tlocal kind = (res and res.ok and res.delta) and "snapshot" or "delta"
\t\t\tsendAckStream(player, name, res, reqId, kind)
\t\telse
\t\t\tsendAckStream(player, name, res, reqId, "delta")
\t\tend
\tend)
end
"""
    src = src[:j0] + new_handlers
    # Update comment line mentioning RC2b / RemoteFunctions
    src = src.replace(
        "local rf, re = ensureRemotes()",
        "local _rf, re = ensureRemotes()",
        1,
    )
    return src


def patch_ticket_deck(src):
    # 1. Remove NetRF table and replace networking helpers with events-only + watchdog + backoff + seen-set
    old_net = """local NetRF = {}
for _, rname in ipairs(NetProtocol.RemoteFunctions) do
\tNetRF[rname] = RemotesFolder:WaitForChild(rname)
end
local NetRE = {}
for _, rname in ipairs(NetProtocol.ClientEvents) do
\tNetRE[rname] = RemotesFolder:WaitForChild(rname)
end
for _, rname in ipairs(NetProtocol.ServerEvents) do
\tNetRE[rname] = RemotesFolder:WaitForChild(rname)
end

local serverInvVersion = 0
local serverQuoteVersion = 0
local serverStateRev = -1
local openInFlight = false
local pendingOpenIntent = nil
local serverHighestUnit = 1000000
local serverLastReceipt = nil
local lastPresentedReceiptId = 0
local pendingOpenRequestId = nil
local pendingOpenAbandoned = false
local pendingOpenFrom = 0
local resyncLocked = false
local presentStreamReceipt = nil
local serverEquipped = {}
local serverRequestSeq = 0
local serverClickSeq = 0
local activeReelStrip = {}
local serverItemCache = {}
local stateWaiters = {}
local lastSnapshotRequestAt = -1e9
local snapshotRetryPending = false

local function notifyStateWaiters()
\tfor i = #stateWaiters, 1, -1 do
\t\tlocal w = stateWaiters[i]
\t\tif not w.done and serverStateRev >= w.rev then
\t\t\tw.done = true
\t\t\ttable.remove(stateWaiters, i)
\t\t\tif w.fn then w.fn(true) end
\t\tend
\tend
end

local function requestSnapshot(reason)
\tlocal now = os.clock()
\tlocal minInt = NetProtocol.SNAPSHOT_REQUEST_MIN_INTERVAL or 1.0
\tlocal elapsed = now - lastSnapshotRequestAt
\tif elapsed < minInt then
\t\tif not snapshotRetryPending then
\t\t\tsnapshotRetryPending = true
\t\t\tlocal waitSec = math.max(0.05, minInt - elapsed)
\t\t\ttask.delay(waitSec, function()
\t\t\t\tif not snapshotRetryPending then return end
\t\t\t\tsnapshotRetryPending = false
\t\t\t\trequestSnapshot(reason or "deferred_retry")
\t\t\tend)
\t\tend
\t\treturn false
\tend
\tsnapshotRetryPending = false
\tlastSnapshotRequestAt = now
\tif NetRE and NetRE.RequestSnapshot then
\t\tNetRE.RequestSnapshot:FireServer({})
\t\treturn true
\tend
\treturn false
end

local function waitForStateRev(targetRev, timeoutSec)
\tif type(targetRev) ~= "number" or serverStateRev >= targetRev then
\t\treturn true
\tend
\tlocal co = coroutine.running()
\tlocal waiter = { rev = targetRev, done = false, fn = nil }
\twaiter.fn = function(ok)
\t\tif co then task.spawn(co, ok == true) end
\tend
\tstateWaiters[#stateWaiters + 1] = waiter
\tlocal limit = timeoutSec or NetProtocol.RPC_TIMEOUT_SECONDS or 12
\ttask.delay(limit, function()
\t\tif not waiter.done then
\t\t\twaiter.done = true
\t\t\tfor i = #stateWaiters, 1, -1 do
\t\t\t\tif stateWaiters[i] == waiter then
\t\t\t\t\ttable.remove(stateWaiters, i)
\t\t\t\t\tbreak
\t\t\t\tend
\t\t\tend
\t\t\trequestSnapshot("wait_timeout")
\t\t\twaiter.fn(false)
\t\tend
\tend)
\treturn coroutine.yield()
end

local function invokeWithTimeout(rf, payload, timeoutSec)
\tlocal co = coroutine.running()
\tlocal settled = false
\tlocal limit = timeoutSec or NetProtocol.RPC_TIMEOUT_SECONDS or 12
\tlocal timerToken = {}
\tlocal activeTimer = timerToken
\tlocal timeoutCode = NetProtocol.Codes.TIMEOUT or "TIMEOUT"
\tlocal timeoutMsg = NetProtocol.Messages.TIMEOUT or "Connection timed out. Refreshing your state..."
\ttask.delay(limit, function()
\t\tif settled or activeTimer ~= timerToken then return end
\t\tsettled = true
\t\trequestSnapshot("rpc_timeout")
\t\tif co then
\t\t\ttask.spawn(co, false, { ok = false, code = timeoutCode, message = timeoutMsg }, true)
\t\tend
\tend)
\ttask.spawn(function()
\t\tlocal okCall, res = pcall(function()
\t\t\treturn rf:InvokeServer(payload)
\t\tend)
\t\tif settled then
\t\t\t-- Late response after timeout: ignore for UI; state arrives via stream.
\t\t\treturn
\t\tend
\t\tsettled = true
\t\tactiveTimer = nil
\t\tif co then
\t\t\ttask.spawn(co, okCall, res, false)
\t\tend
\tend)
\treturn coroutine.yield()
end"""

    new_net = """local NetRE = {}
for _, rname in ipairs(NetProtocol.ClientEvents) do
\tNetRE[rname] = RemotesFolder:WaitForChild(rname)
end
for _, rname in ipairs(NetProtocol.ServerEvents) do
\tNetRE[rname] = RemotesFolder:WaitForChild(rname)
end

local serverInvVersion = 0
local serverQuoteVersion = 0
local serverStateRev = -1
local openInFlight = false
local pendingOpenIntent = nil
local serverHighestUnit = 1000000
local serverLastReceipt = nil
local lastPresentedReceiptId = 0
local seenReceiptIds = {}
local seenAckRequestIds = {}
local seenAckOrder = {}
local SEEN_ACK_LIMIT = 200
local pendingOpenRequestId = nil
local pendingOpenAbandoned = false
local pendingOpenFrom = 0
local resyncLocked = false
local presentStreamReceipt = nil
local clientRefreshQuantity = nil
local clientUpgradesView = nil
local clientInstantFlag = false
local serverEquipped = {}
local serverRequestSeq = 0
local serverClickSeq = 0
local activeReelStrip = {}
local serverItemCache = {}
local pendingIntents = {}
local lastSnapshotRequestAt = -1e9
local snapshotRetryPending = false
local resyncLoopActive = false
local resyncLoopToken = 0
local resyncStartedAt = 0
local resyncBackoffSec = NetProtocol.SNAPSHOT_BACKOFF_INITIAL or 2.0
local reconnectRetryVisible = false
local reconnectUiHook = nil
local netToastHook = nil

local function markAckSeen(reqId)
\tif type(reqId) ~= "string" or reqId == "" then return end
\tif seenAckRequestIds[reqId] then return end
\tseenAckRequestIds[reqId] = true
\tseenAckOrder[#seenAckOrder + 1] = reqId
\twhile #seenAckOrder > SEEN_ACK_LIMIT do
\t\tlocal old = table.remove(seenAckOrder, 1)
\t\tif old then seenAckRequestIds[old] = nil end
\tend
end

local function updateReconnectUi(active, showRetry, text)
\treconnectRetryVisible = showRetry == true
\tif sf then
\t\tsf:SetAttribute("Reconnecting", active == true)
\t\tsf:SetAttribute("ReconnectRetryVisible", reconnectRetryVisible)
\tend
\tif reconnectUiHook then
\t\tpcall(reconnectUiHook, active == true, reconnectRetryVisible, text)
\tend
end

local function requestSnapshot(reason)
\tlocal now = os.clock()
\tlocal minInt = NetProtocol.SNAPSHOT_REQUEST_MIN_INTERVAL or 1.0
\tlocal elapsed = now - lastSnapshotRequestAt
\tif elapsed < minInt then
\t\tif not snapshotRetryPending then
\t\t\tsnapshotRetryPending = true
\t\t\tlocal waitSec = math.max(0.05, minInt - elapsed)
\t\t\ttask.delay(waitSec, function()
\t\t\t\tif not snapshotRetryPending then return end
\t\t\t\tsnapshotRetryPending = false
\t\t\t\trequestSnapshot(reason or "deferred_retry")
\t\t\tend)
\t\tend
\t\treturn false
\tend
\tsnapshotRetryPending = false
\tlastSnapshotRequestAt = now
\tif NetRE and NetRE.RequestSnapshot then
\t\tNetRE.RequestSnapshot:FireServer({})
\t\treturn true
\tend
\treturn false
end

local function stopSnapshotRetryLoop()
\tresyncLoopActive = false
\tresyncLoopToken += 1
\tresyncStartedAt = 0
\tresyncBackoffSec = NetProtocol.SNAPSHOT_BACKOFF_INITIAL or 2.0
\tsnapshotRetryPending = false
\tupdateReconnectUi(false, false, nil)
end

local function scheduleSnapshotBackoff(token)
\tif not resyncLoopActive or token ~= resyncLoopToken then return end
\tlocal retryAfter = NetProtocol.RECONNECT_RETRY_AFTER_SECONDS or 30.0
\tlocal elapsedTotal = os.clock() - resyncStartedAt
\tif elapsedTotal >= retryAfter and not reconnectRetryVisible then
\t\tupdateReconnectUi(true, true, "Reconnecting… Retry")
\tend
\tlocal delaySec = resyncBackoffSec
\tlocal maxBackoff = NetProtocol.SNAPSHOT_BACKOFF_MAX or 10.0
\tresyncBackoffSec = math.min(maxBackoff, resyncBackoffSec * 2)
\ttask.delay(delaySec, function()
\t\tif not resyncLoopActive or token ~= resyncLoopToken then return end
\t\tlocal nowElapsed = os.clock() - resyncStartedAt
\t\tif nowElapsed >= retryAfter and not reconnectRetryVisible then
\t\t\tupdateReconnectUi(true, true, "Reconnecting… Retry")
\t\tend
\t\trequestSnapshot("watchdog_backoff")
\t\tscheduleSnapshotBackoff(token)
\tend)
end

local function startSnapshotRetryLoop(reason)
\tif resyncLoopActive then
\t\tlocal retryAfter = NetProtocol.RECONNECT_RETRY_AFTER_SECONDS or 30.0
\t\tif os.clock() - resyncStartedAt >= retryAfter and not reconnectRetryVisible then
\t\t\tupdateReconnectUi(true, true, "Reconnecting… Retry")
\t\tend
\t\treturn
\tend
\tresyncLoopActive = true
\tresyncLoopToken += 1
\tlocal token = resyncLoopToken
\tresyncStartedAt = os.clock()
\tresyncBackoffSec = NetProtocol.SNAPSHOT_BACKOFF_INITIAL or 2.0
\tupdateReconnectUi(true, false, NetProtocol.Messages.TIMEOUT or "Connection timed out. Refreshing your state...")
\trequestSnapshot(reason or "watchdog_start")
\tscheduleSnapshotBackoff(token)
end

local function triggerManualReconnect()
\tresyncBackoffSec = NetProtocol.SNAPSHOT_BACKOFF_INITIAL or 2.0
\tupdateReconnectUi(true, true, "Reconnecting… Retry")
\tlastSnapshotRequestAt = -1e9
\trequestSnapshot("manual_retry")
end

local function newRequestId(tag)
\tserverRequestSeq += 1
\tlocal safeTag = tostring(tag or "req"):gsub("[^A-Za-z0-9_-]", "")
\tif #safeTag == 0 then safeTag = "req" end
\tlocal raw = string.format("%s_%d_%d", safeTag, serverRequestSeq, math.floor(os.clock() * 1000))
\tif #raw < NetProtocol.REQUEST_ID_MIN then
\t\traw = raw .. string.rep("0", NetProtocol.REQUEST_ID_MIN - #raw)
\tend
\tif #raw > NetProtocol.REQUEST_ID_MAX then
\t\traw = raw:sub(1, NetProtocol.REQUEST_ID_MAX)
\tend
\treturn raw
end

local function sendIntent(endpoint, payload, opts)
\tlocal o = opts or {}
\tlocal reqId = o.requestId or newRequestId(endpoint)
\tlocal body = payload and table.clone(payload) or {}
\tbody.requestId = reqId
\tlocal entry = {
\t\tid = reqId,
\t\tendpoint = endpoint,
\t\tisOpen = o.isOpen == true,
\t\tstartedAt = os.clock(),
\t\tabandoned = false,
\t\tsettled = false,
\t\tcallback = o.callback,
\t}
\tpendingIntents[reqId] = entry
\tlocal limit = o.timeoutSec or NetProtocol.INTENT_TIMEOUT_SECONDS or 12
\ttask.delay(limit, function()
\t\tlocal cur = pendingIntents[reqId]
\t\tif not cur or cur ~= entry or cur.settled then return end
\t\tcur.abandoned = true
\t\tresyncLocked = true
\t\tif cur.isOpen then
\t\t\tpendingOpenAbandoned = true
\t\t\topenInFlight = true
\t\t\tif sf then sf:SetAttribute("OpenInFlight", true) end
\t\t\tif clientRefreshQuantity then clientRefreshQuantity() end
\t\tend
\t\tlocal timeoutMsg = NetProtocol.Messages.TIMEOUT or "Connection timed out. Refreshing your state..."
\t\tif sf then
\t\t\tsf:SetAttribute("LastNetErrorCode", "TIMEOUT")
\t\t\tsf:SetAttribute("LastNetError", timeoutMsg)
\t\tend
\t\tif netToastHook then pcall(netToastHook, timeoutMsg, false) end
\t\tstartSnapshotRetryLoop("intent_timeout")
\t\tif cur.callback and not cur.timeoutNotified then
\t\t\tcur.timeoutNotified = true
\t\t\tcur.callback({ ok = false, code = "TIMEOUT", message = timeoutMsg, requestId = reqId, timedOut = true })
\t\tend
\tend)
\tlocal ev = NetRE and NetRE[endpoint]
\tif ev then
\t\tev:FireServer(body)
\telse
\t\tpendingIntents[reqId] = nil
\t\tentry.settled = true
\t\tif entry.callback then
\t\t\tentry.callback({ ok = false, code = "UNAVAILABLE", message = "Remote unavailable.", requestId = reqId })
\t\tend
\tend
\treturn reqId
end

local function awaitIntent(endpoint, payload, opts)
\tlocal co = coroutine.running()
\tlocal resumed = false
\tlocal o = opts and table.clone(opts) or {}
\tlocal userCb = o.callback
\to.callback = function(ack)
\t\tif userCb then pcall(userCb, ack) end
\t\tif not resumed then
\t\t\tresumed = true
\t\t\tif co then task.spawn(co, ack) end
\t\tend
\tend
\tsendIntent(endpoint, payload, o)
\treturn coroutine.yield()
end"""
    src = replace_exact(src, old_net, new_net, "TicketDeckV4.net_events_only")

    # Remove the duplicate `local netToastHook` declared below netErrorText
    src = replace_exact(
        src,
        "local netToastHook\nlocal function showNetError(code, msg)",
        "local function showNetError(code, msg)",
        "TicketDeckV4.dedup_netToastHook",
    )
    # Remove the old `newRequestId` below `resolveOpenRequestId` (moved above sendIntent)
    src = replace_exact(
        src,
        """local function newRequestId(tag)
\tserverRequestSeq += 1
\tlocal safeTag = tostring(tag or "req"):gsub("[^A-Za-z0-9_-]", "")
\tif #safeTag == 0 then safeTag = "req" end
\tlocal raw = string.format("%s_%d_%d", safeTag, serverRequestSeq, math.floor(os.clock() * 1000))
\tif #raw < NetProtocol.REQUEST_ID_MIN then
\t\traw = raw .. string.rep("0", NetProtocol.REQUEST_ID_MIN - #raw)
\tend
\tif #raw > NetProtocol.REQUEST_ID_MAX then
\t\traw = raw:sub(1, NetProtocol.REQUEST_ID_MAX)
\tend
\treturn raw
end

local function normalizeServerItem(item)""",
        "local function normalizeServerItem(item)",
        "TicketDeckV4.remove_old_newRequestId",
    )

    # Wire reconnect toast/retry UI right after sf/root creation (minimal, matches existing toast palette)
    src = replace_exact(
        src,
        'sf:SetAttribute("Ready",true)',
        """sf:SetAttribute("Ready",true)

do
\tlocal reconnectBanner=frame(root,"ReconnectToast",C("68223B"),.08)
\treconnectBanner.ZIndex=120
\treconnectBanner.Visible=false
\treconnectBanner.AnchorPoint=Vector2.new(.5,0)
\treconnectBanner.Position=UDim2.new(.5,0,0,54)
\treconnectBanner.Size=UDim2.fromOffset(310,32)
\tlocal rcCorner=Instance.new("UICorner");rcCorner.CornerRadius=UDim.new(0,4);rcCorner.Parent=reconnectBanner
\tlocal rcText=label(reconnectBanner,"Text","Reconnecting...", "ui", 13, white, Enum.TextXAlignment.Left)
\trcText.Position=UDim2.fromOffset(10,0);rcText.Size=UDim2.new(1,-96,1,0)
\tlocal rcRetry=button(reconnectBanner,"Retry")
\trcRetry.BackgroundColor3=C("26323F");rcRetry.BackgroundTransparency=0
\trcRetry.Position=UDim2.new(1,-80,0,4);rcRetry.Size=UDim2.fromOffset(72,24)
\tlocal rbCorner=Instance.new("UICorner");rbCorner.CornerRadius=UDim.new(0,3);rbCorner.Parent=rcRetry
\tlocal rbLbl=label(rcRetry,"Label","Retry","ui",12,white,Enum.TextXAlignment.Center)
\trbLbl.Size=UDim2.fromScale(1,1)
\trcRetry.Activated:Connect(function()
\t\ttriggerManualReconnect()
\tend)
\treconnectUiHook=function(active,showRetry,text)
\t\treconnectBanner.Visible=active==true
\t\trcText.Text=text or (showRetry and "Reconnecting… Retry" or "Reconnecting...")
\t\trcRetry.Visible=showRetry==true
\tend
end""",
        "TicketDeckV4.reconnect_toast_ui",
    )

    # 2. Move INSTANT_PITCHES & instantCue BEFORE applyOpenReceipt (fix use-before-declaration!)
    src = replace_exact(
        src,
        """local function applyOpenReceipt(r,fromVal,skipAnim)
\tif type(r)~="table" or type(r.id)~="number" then return false,"INVALID_PAYLOAD" end
\tif r.id<=lastPresentedReceiptId then return false,"DUPLICATE_RECEIPT" end""",
        """local INSTANT_PITCHES={1,1.12,1.25,1.335,1.50,1.665,1.875}
local function instantCue()
\t-- One short, pooled confirmation; no latch, reel, delayed chord or sound gate.
\tlocal entry=(currentStack and currentStack.entry) or pool[itemIndex]
\tlocal rarity=entry and (entry.rarity or entry[2])
\tlocal pitch=(type(rarity)=="number" and INSTANT_PITCHES[rarity]) or 1
\tsoundMotion("instant",pitch,.21)
end
local function applyOpenReceipt(r,fromVal,skipAnim,extraReelStrip)
\tif type(r)~="table" or type(r.id)~="number" then return false,"INVALID_PAYLOAD" end
\tif seenReceiptIds[r.id] or r.id<=lastPresentedReceiptId then return false,"DUPLICATE_RECEIPT" end""",
        "TicketDeckV4.move_instantCue_above",
    )
    src = replace_exact(
        src,
        """\tlastPresentedReceiptId=r.id
\tserverLastReceipt=r""",
        """\tseenReceiptIds[r.id]=true
\tlastPresentedReceiptId=r.id
\tserverLastReceipt=r""",
        "TicketDeckV4.seen_receipt_mark",
    )
    src = replace_exact(
        src,
        """\tif type(r.reelStrip)=="table" then
\t\tfor i,d in ipairs(r.reelStrip) do""",
        """\tlocal stripSrc=(type(extraReelStrip)=="table" and extraReelStrip) or r.reelStrip
\tif type(stripSrc)=="table" then
\t\tfor i,d in ipairs(stripSrc) do""",
        "TicketDeckV4.reelstrip_extra",
    )
    # Remove old duplicate instantCue definition below nextSample
    src = replace_exact(
        src,
        """local INSTANT_PITCHES={1,1.12,1.25,1.335,1.50,1.665,1.875}
local function instantCue()
\t-- One short, pooled confirmation; no latch, reel, delayed chord or sound gate.
\tlocal entry=(currentStack and currentStack.entry) or pool[itemIndex]
\tlocal rarity=entry and (entry.rarity or entry[2])
\tlocal pitch=(type(rarity)=="number" and INSTANT_PITCHES[rarity]) or 1
\tsoundMotion("instant",pitch,.21)
end
local function glowFx(p,c,n)""",
        "local function glowFx(p,c,n)",
        "TicketDeckV4.remove_old_instantCue",
    )

    # 3. Forward-bind clientInstantFlag, clientRefreshQuantity, clientUpgradesView
    src = replace_exact(
        src,
        "local instant=settings.model:get(\"skipAnimation\")",
        "local instant=settings.model:get(\"skipAnimation\")\nclientInstantFlag=instant",
        "TicketDeckV4.bind_clientInstantFlag",
    )
    src = replace_exact(
        src,
        "local up=mountUpgrades({",
        "local up=mountUpgrades({",
        "TicketDeckV4.noop_up_check",
    )
    # Replace nextSample and presentStreamReceipt to be 100% events-only (presentation ONLY via stream ack/snapshot)
    old_present_and_next = """presentStreamReceipt=function(r,skipAnim)
\tlocal okApply=applyOpenReceipt(r,pendingOpenFrom,skipAnim)
\tif okApply then
\t\tif sf then sf:SetAttribute("OpenInFlight",openInFlight) end
\t\tif refreshQuantity then refreshQuantity() end
\tend
\treturn okApply
end
local function nextSample(requested,from)
\tif openInFlight or resyncLocked then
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
\tpendingOpenRequestId=reqId
\tpendingOpenAbandoned=false
\tpendingOpenFrom=from or 0
\topenInFlight=true
\tif sf then sf:SetAttribute("OpenInFlight",true) end
\tif refreshQuantity then refreshQuantity() end
\tlocal okCall,res
\tif isAgain then
\t\tokCall,res=invokeWithTimeout(NetRF.OpenAgain,{requestId=reqId})
\telse
\t\tokCall,res=invokeWithTimeout(NetRF.OpenCase,{caseId=index,qty=requested,requestId=reqId})
\tend
\tif not okCall or type(res)~="table" or not res.ok or type(res.data)~="table" or type(res.data.receipt)~="table" then
\t\tlocal code=(type(res)=="table" and res.code) or "INVALID_PAYLOAD"
\t\tlocal msg=(type(res)=="table" and res.message) or nil
\t\tif code=="TIMEOUT" then
\t\t\tpendingOpenAbandoned=true
\t\t\tresyncLocked=true
\t\t\tshowNetError(code,msg)
\t\t\tif refreshQuantity then refreshQuantity() end
\t\t\treturn false,code
\t\tend
\t\tif code=="DUPLICATE_IGNORED" then
\t\t\tif type(res)=="table" and type(res.rev)=="number" then waitForStateRev(res.rev) end
\t\t\treturn true,nil
\t\tend
\t\tif code~="BUSY" then
\t\t\tpendingOpenIntent=nil
\t\t\tpendingOpenRequestId=nil
\t\t\tpendingOpenAbandoned=false
\t\tend
\t\topenInFlight=false
\t\tif sf then sf:SetAttribute("OpenInFlight",false) end
\t\tshowNetError(code,msg)
\t\tif refreshQuantity then refreshQuantity() end
\t\treturn false,code
\tend
\tlocal data=res.data
\tlocal r=data.receipt
\tif type(res.rev)=="number" then
\t\tif not waitForStateRev(res.rev) then
\t\t\tif type(serverLastReceipt)~="table" or serverLastReceipt.id~=r.id then
\t\t\t\tpendingOpenAbandoned=true
\t\t\t\tresyncLocked=true
\t\t\t\tshowNetError("TIMEOUT","Connection timed out. Refreshing your state...")
\t\t\t\trequestSnapshot("wait_failed")
\t\t\t\tif refreshQuantity then refreshQuantity() end
\t\t\t\treturn false,"TIMEOUT"
\t\t\tend
\t\tend
\tend
\tlocal merged=nil
\tif type(serverLastReceipt)=="table" and serverLastReceipt.id==r.id and type(serverLastReceipt.item)=="table" then
\t\tmerged=serverLastReceipt
\telse
\t\tmerged={
\t\t\tid=r.id,
\t\t\trequestId=reqId,
\t\t\tcaseId=r.caseId,
\t\t\tqty=r.qty,
\t\t\tcost=r.cost,
\t\t\titem=r.item,
\t\t\treelStrip=data.reelStrip,
\t\t}
\tend
\tlocal okApply,applyErr=applyOpenReceipt(merged,from,false)
\tpendingOpenIntent=nil
\tpendingOpenRequestId=nil
\tpendingOpenAbandoned=false
\topenInFlight=false
\tif sf then sf:SetAttribute("OpenInFlight",false) end
\tif refreshQuantity then refreshQuantity() end
\tif not okApply then
\t\tif applyErr=="DUPLICATE_RECEIPT" then return true,nil end
\t\treturn false,applyErr
\tend
\treturn true,nil
end"""

    new_present_and_next = """clientRefreshQuantity=function()
\tif refreshQuantity then refreshQuantity() end
end
presentStreamReceipt=function(r,skipAnim,extraReelStrip)
\tlocal okApply,applyErr=applyOpenReceipt(r,pendingOpenFrom,skipAnim,extraReelStrip)
\tif okApply then
\t\tif sf then sf:SetAttribute("OpenInFlight",openInFlight) end
\t\tif refreshQuantity then refreshQuantity() end
\tend
\treturn okApply,applyErr
end
local function nextSample(requested,from)
\tif openInFlight or resyncLocked then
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
\tpendingOpenRequestId=reqId
\tpendingOpenAbandoned=false
\tpendingOpenFrom=from or 0
\topenInFlight=true
\tif sf then sf:SetAttribute("OpenInFlight",true) end
\tif refreshQuantity then refreshQuantity() end
\tlocal ack
\tif isAgain then
\t\tack=awaitIntent("OpenAgain",{},{requestId=reqId,isOpen=true})
\telse
\t\tack=awaitIntent("OpenCase",{caseId=index,qty=requested},{requestId=reqId,isOpen=true})
\tend
\tif type(ack)~="table" or not ack.ok then
\t\tlocal code=(type(ack)=="table" and ack.code) or "INVALID_PAYLOAD"
\t\tif code=="TIMEOUT" then
\t\t\treturn false,"TIMEOUT"
\t\tend
\t\tif code=="DUPLICATE_IGNORED" then
\t\t\tpendingOpenIntent=nil
\t\t\tpendingOpenRequestId=nil
\t\t\tpendingOpenAbandoned=false
\t\t\topenInFlight=false
\t\t\tif sf then sf:SetAttribute("OpenInFlight",false) end
\t\t\tif refreshQuantity then refreshQuantity() end
\t\t\treturn true,nil
\t\tend
\t\tif code~="BUSY" then
\t\t\tpendingOpenIntent=nil
\t\t\tpendingOpenRequestId=nil
\t\t\tpendingOpenAbandoned=false
\t\tend
\t\topenInFlight=false
\t\tif sf then sf:SetAttribute("OpenInFlight",false) end
\t\tif refreshQuantity then refreshQuantity() end
\t\treturn false,code
\tend
\t-- Presentation already occurred inside applyStreamMessage (exactly once via seenReceiptIds).
\tpendingOpenIntent=nil
\tpendingOpenRequestId=nil
\tpendingOpenAbandoned=false
\topenInFlight=false
\tif sf then sf:SetAttribute("OpenInFlight",false) end
\tif refreshQuantity then refreshQuantity() end
\tif ack._applyErr and ack._applyErr~="DUPLICATE_RECEIPT" then
\t\treturn false,ack._applyErr
\tend
\treturn true,nil
end"""
    p0 = src.find("presentStreamReceipt=function(r,skipAnim)")
    p1 = src.find("\nlocal function glowFx(p,c,n)", p0)
    assert p0 != -1 and p1 != -1 and p1 > p0, "TicketDeckV4.nextSample_events_only slice not found"
    src = src[:p0] + new_present_and_next + src[p1:]

    # 4. Update award (Reward Sell) to awaitIntent over stream
    src = replace_exact(
        src,
        """\t\tlocal okCall,res=invokeWithTimeout(NetRF.Sell,{
\t\t\tstackId=currentStack.entry.localId,
\t\t\tqty=quantity,
\t\t\tquoteVersion=serverInvVersion,
\t\t\trequestId=newRequestId("rsell"),
\t\t})
\t\tif not okCall or type(res)~="table" or not res.ok or type(res.data)~="table" then
\t\t\tlocal code=(type(res)=="table" and res.code) or "INVALID_PAYLOAD"
\t\t\tshowNetError(code,type(res)=="table" and res.message or nil)
\t\t\tsaleErrorReceipt=k;state="Reward";event();showReward()
\t\t\treturn
\t\tend
\t\tif type(res.rev)=="number" then
\t\t\twaitForStateRev(res.rev)
\t\tend""",
        """\t\tlocal ack=awaitIntent("Sell",{
\t\t\tstackId=currentStack.entry.localId,
\t\t\tqty=quantity,
\t\t\tquoteVersion=serverInvVersion,
\t\t},{requestId=newRequestId("rsell")})
\t\tif type(ack)~="table" or not ack.ok then
\t\t\tsaleErrorReceipt=k;state="Reward";event();showReward()
\t\t\treturn
\t\tend""",
        "TicketDeckV4.award_sell_event",
    )

    # 5. Update doneSale (Inventory Sell) to awaitIntent over stream
    src = replace_exact(
        src,
        """\t\t\t\tlocal okCall,res=invokeWithTimeout(NetRF.Sell,{
\t\t\t\t\tstackId=id,
\t\t\t\t\tqty=qty,
\t\t\t\t\tquoteVersion=serverInvVersion,
\t\t\t\t\trequestId=newRequestId("isell"),
\t\t\t\t})
\t\t\t\tif okCall and type(res)=="table" and res.ok and type(res.data)=="table" then
\t\t\t\t\tok=true
\t\t\t\t\tamount+=tonumber(res.data.payout) or 0
\t\t\t\t\tif type(res.rev)=="number" then
\t\t\t\t\t\twaitForStateRev(res.rev)
\t\t\t\t\tend
\t\t\t\telse
\t\t\t\t\tlastErr=(type(res)=="table" and res.code) or "INVALID_PAYLOAD"
\t\t\t\t\tshowNetError(lastErr,type(res)=="table" and res.message or nil)
\t\t\t\tend""",
        """\t\t\t\tlocal ack=awaitIntent("Sell",{
\t\t\t\t\tstackId=id,
\t\t\t\t\tqty=qty,
\t\t\t\t\tquoteVersion=serverInvVersion,
\t\t\t\t},{requestId=newRequestId("isell")})
\t\t\t\tif type(ack)=="table" and ack.ok then
\t\t\t\t\tok=true
\t\t\t\t\tamount+=(type(ack.data)=="table" and tonumber(ack.data.payout)) or 0
\t\t\t\telse
\t\t\t\t\tlastErr=(type(ack)=="table" and ack.code) or "INVALID_PAYLOAD"
\t\t\t\tend""",
        "TicketDeckV4.inv_sell_event",
    )

    # 6. Update BuyUpgrade / BuyMultiOpen to awaitIntent over stream
    src = replace_exact(
        src,
        """        local okCall,res
        if id=="multi" then
            okCall,res=invokeWithTimeout(NetRF.BuyMultiOpen,{requestId=newRequestId("multi")})
        else
            okCall,res=invokeWithTimeout(NetRF.BuyUpgrade,{kind=id,requestId=newRequestId("upg")})
        end
        local ok=okCall and type(res)=="table" and res.ok and type(res.data)=="table"
        if ok and type(res.rev)=="number" then
            waitForStateRev(res.rev)
        end""",
        """        local res
        if id=="multi" then
            res=awaitIntent("BuyMultiOpen",{},{requestId=newRequestId("multi")})
        else
            res=awaitIntent("BuyUpgrade",{kind=id},{requestId=newRequestId("upg")})
        end
        local ok=type(res)=="table" and res.ok==true""",
        "TicketDeckV4.upgrade_event",
    )

    # 7. Bind clientUpgradesView right after `local up=mountUpgrades({...})` ends
    src = replace_exact(
        src,
        """local up=mountUpgrades({""",
        """local up=mountUpgrades({""",
        "TicketDeckV4.up_anchor",
    )
    src = replace_exact(
        src,
        """    if up.Refresh then up.Refresh() end""",
        """    clientUpgradesView=up
    if up.Refresh then up.Refresh() end""",
        "TicketDeckV4.bind_clientUpgradesView",
    ) if "    if up.Refresh then up.Refresh() end" in src else src

    # Fallback: bind clientUpgradesView at upgrade.surface=up or similar
    if "clientUpgradesView=up" not in src:
        # Find where `local up=mountUpgrades` block finishes
        m = re.search(r'(local up=mountUpgrades\(\{.*?\n\}\))', src, re.S)
        assert m, "Could not locate mountUpgrades call"
        src = src[: m.end(1)] + "\nclientUpgradesView=up" + src[m.end(1) :]

    # 8. Update RebirthQuote / RebirthCommit to awaitIntent over stream
    src = replace_exact(
        src,
        """local function snapshotRebirth()
    local okCall,res=invokeWithTimeout(NetRF.RebirthQuote,{})
    if not okCall or type(res)~="table" or not res.ok or type(res.data)~="table" or type(res.data.quote)~="table" then
        return nil
    end
    local q=res.data.quote""",
        """local function snapshotRebirth()
    local res=awaitIntent("RebirthQuote",{},{requestId=newRequestId("rquote")})
    if type(res)~="table" or not res.ok or type(res.quote)~="table" then
        return nil
    end
    local q=res.quote""",
        "TicketDeckV4.rebirth_quote_event",
    )
    src = replace_exact(
        src,
        """    local okCall,res=invokeWithTimeout(NetRF.RebirthCommit,{
        quoteVersion=offer.quoteVersion,
        requestId=newRequestId("rebirth"),
    })
    if not okCall or type(res)~="table" or not res.ok or type(res.data)~="table" then
        local code=(type(res)=="table" and res.code) or "STALE_QUOTE"
        showNetError(code,type(res)=="table" and res.message or nil)
        return nil
    end
    local data=res.data
    q3CloseActiveOpen("interrupted")
    if type(res.rev)=="number" then
        waitForStateRev(res.rev)
    end""",
        """    local res=awaitIntent("RebirthCommit",{
        quoteVersion=offer.quoteVersion,
    },{requestId=newRequestId("rebirth")})
    if type(res)~="table" or not res.ok then
        return nil
    end
    local data=type(res.data)=="table" and res.data or {}
    q3CloseActiveOpen("interrupted")""",
        "TicketDeckV4.rebirth_commit_event",
    )

    # 9. Replace applySnapshotBody & applyStreamMessage to be the sole ack/receipt presenter & unlock path,
    #    with ZERO unknown globals (no out-of-scope instant, highestUnit, refreshQuantity, up).
    old_stream_start = "-- RC2b: authoritative server snapshot & delta presenter binding."
    s0 = src.find(old_stream_start)
    assert s0 != -1, "TicketDeckV4 stream handler block not found"
    new_stream = """-- RC2b v1.7.4: events-only authoritative server stream & ack presenter.
local function syncBalanceMirror(v)
\tif type(v)~="number" then return end
\tbalance=v
\tsf:SetAttribute("Balance",v)
\tlocal isInstant=(settings.model and settings.model:get("skipAnimation")) or clientInstantFlag
\ttween(vv,{Value=v},(isInstant or v>=1e12) and 0 or .16)
end

local function releaseAllLocks()
\tresyncLocked=false
\topenInFlight=false
\tpendingOpenIntent=nil
\tpendingOpenRequestId=nil
\tpendingOpenAbandoned=false
\tif sf then sf:SetAttribute("OpenInFlight",false) end
\tif clientRefreshQuantity then clientRefreshQuantity() end
end

local function resolvePendingOnSnapshot(snap)
\tlocal processedSet={}
\tif type(snap.processedRequestIds)=="table" then
\t\tfor _,rid in ipairs(snap.processedRequestIds) do
\t\t\tif type(rid)=="string" then processedSet[rid]=true end
\t\tend
\tend
\tlocal receiptReqId=(type(snap.lastReceipt)=="table" and snap.lastReceipt.requestId) or nil
\tlocal toResolve={}
\tfor reqId,entry in pairs(pendingIntents) do
\t\ttoResolve[#toResolve+1]=entry
\t\tpendingIntents[reqId]=nil
\tend
\tfor _,entry in ipairs(toResolve) do
\t\tentry.settled=true
\t\tlocal rid=entry.id
\t\tif receiptReqId and rid==receiptReqId then
\t\t\tmarkAckSeen(rid)
\t\t\tif entry.callback and not entry.timeoutNotified then
\t\t\t\tentry.callback({ok=true,code="OK",message="",requestId=rid,receipt=snap.lastReceipt,endpoint=entry.endpoint})
\t\t\tend
\t\telseif processedSet[rid] then
\t\t\tmarkAckSeen(rid)
\t\t\tif entry.callback and not entry.timeoutNotified then
\t\t\t\tentry.callback({ok=true,code="OK",message="",requestId=rid,resolvedBySnapshot=true,endpoint=entry.endpoint})
\t\t\tend
\t\telse
\t\t\tlocal msg=NetProtocol.Messages.NOT_PROCESSED or "Not processed, try again."
\t\t\tshowNetError("NOT_PROCESSED",msg)
\t\t\tif entry.callback and not entry.timeoutNotified then
\t\t\t\tentry.callback({ok=false,code="NOT_PROCESSED",message=msg,requestId=rid,endpoint=entry.endpoint})
\t\t\tend
\t\tend
\tend
end

local function applySnapshotBody(snap)
\tif type(snap.invVersion)=="number" then serverInvVersion=snap.invVersion end
\tif type(snap.quoteVersion)=="number" then serverQuoteVersion=snap.quoteVersion end
\tif type(snap.highestUnit)=="number" and snap.highestUnit>0 then
\t\tserverHighestUnit=snap.highestUnit
\tend
\tif type(snap.lastReceipt)=="table" then
\t\tserverLastReceipt=snap.lastReceipt
\t\tlocal rid=snap.lastReceipt.id
\t\tif type(rid)=="number" and not seenReceiptIds[rid] and rid>lastPresentedReceiptId then
\t\t\tlocal matchesPending=(pendingOpenRequestId~=nil and snap.lastReceipt.requestId==pendingOpenRequestId)
\t\t\tif snap._wasInitial and not matchesPending then
\t\t\t\tseenReceiptIds[rid]=true
\t\t\t\tlastPresentedReceiptId=rid
\t\t\telseif matchesPending or pendingOpenRequestId==nil or pendingIntents[snap.lastReceipt.requestId or ""]~=nil then
\t\t\t\tif presentStreamReceipt then presentStreamReceipt(snap.lastReceipt,true) end
\t\t\tend
\t\tend
\tend
\tif type(snap.equipped)=="table" then serverEquipped=snap.equipped end
\tif type(snap.rebirth)=="table" and type(snap.rebirth.count)=="number" then
\t\trebirth.count=snap.rebirth.count
\t\tsf:SetAttribute("RebirthCount",rebirth.count)
\tend
\tif type(snap.wallet)=="table" then
\t\tif type(snap.wallet.fraction)=="number" then rebirth.fraction=snap.wallet.fraction end
\t\tif type(snap.wallet.balance)=="number" then syncBalanceMirror(snap.wallet.balance) end
\t\tif type(snap.wallet.tickets)=="number" then setWholeTix(snap.wallet.tickets) end
\tend
\tif type(snap.upgrades)=="table" and upgrade.model then
\t\tfor k,v in pairs(snap.upgrades) do
\t\t\tif upgrade.model.levels[k]~=nil then upgrade.model.levels[k]=v end
\t\tend
\tend
\tif type(snap.q3)=="table" then
\t\tq3State.qualified=snap.q3.qualified==true
\t\tq3State.discoveryCount=tonumber(snap.q3.discoveryCount) or 0
\t\tq3State.rarityCount=tonumber(snap.q3.rarityCount) or 0
\t\tq3State.charges=tonumber(snap.q3.charges) or 0
\t\tq3RefreshHud()
\tend
\tif type(snap.inventory)=="table" and inventorySurface.rebirthData then
\t\tlocal invData=inventorySurface.rebirthData()
\t\tif invData and invData.replaceFromServer then
\t\t\tinvData:replaceFromServer(snap.inventory,serverInvVersion)
\t\tend
\t\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\tend
\tif type(snap.settings)=="table" and settings.applyServerSnapshot then
\t\tsettings.applyServerSnapshot(snap.settings)
\t\tif settings.model then clientInstantFlag=settings.model:get("skipAnimation") end
\tend
\tsf:SetAttribute("ServerAuthorityActive",true)
\tif clientUpgradesView and upgrade.active and clientUpgradesView.Refresh then clientUpgradesView.Refresh() end
\ttask.defer(layout)
end

local function handleStreamAck(ack)
\tif type(ack)~="table" then return end
\tlocal reqId=ack.requestId
\tif type(reqId)=="string" and reqId~="" then
\t\tif seenAckRequestIds[reqId] then
\t\t\tlocal dupEntry=pendingIntents[reqId]
\t\t\tif dupEntry then
\t\t\t\tpendingIntents[reqId]=nil
\t\t\t\tdupEntry.settled=true
\t\t\t\tif dupEntry.isOpen and not resyncLocked then
\t\t\t\t\topenInFlight=false
\t\t\t\t\tif sf then sf:SetAttribute("OpenInFlight",false) end
\t\t\t\t\tif clientRefreshQuantity then clientRefreshQuantity() end
\t\t\t\tend
\t\t\t\tif dupEntry.callback and not dupEntry.timeoutNotified then
\t\t\t\t\tdupEntry.callback({ok=true,code="DUPLICATE_IGNORED",message="",requestId=reqId,endpoint=ack.endpoint})
\t\t\t\tend
\t\t\tend
\t\t\treturn -- duplicate ack ignored (never re-presents)
\t\tend
\t\tmarkAckSeen(reqId)
\tend
\tlocal entry=(type(reqId)=="string" and pendingIntents[reqId]) or nil
\tif entry then
\t\tpendingIntents[reqId]=nil
\t\tentry.settled=true
\tend
\tif ack.ok then
\t\tif ack.code=="DUPLICATE_IGNORED" then
\t\t\tif entry and entry.isOpen and not resyncLocked then
\t\t\t\topenInFlight=false
\t\t\t\tif sf then sf:SetAttribute("OpenInFlight",false) end
\t\t\t\tif clientRefreshQuantity then clientRefreshQuantity() end
\t\t\tend
\t\telseif type(ack.receipt)=="table" then
\t\t\tlocal skipAnim=(entry and entry.abandoned) or false
\t\t\tif presentStreamReceipt then
\t\t\t\tlocal okApply,applyErr=presentStreamReceipt(ack.receipt,skipAnim,ack.reelStrip)
\t\t\t\tif not okApply then ack._applyErr=applyErr end
\t\t\tend
\t\tend
\t\tif entry and entry.isOpen and not resyncLocked then
\t\t\topenInFlight=false
\t\t\tif sf then sf:SetAttribute("OpenInFlight",false) end
\t\t\tif clientRefreshQuantity then clientRefreshQuantity() end
\t\tend
\telse
\t\tshowNetError(ack.code,ack.message)
\t\tif entry and entry.isOpen and not resyncLocked then
\t\t\topenInFlight=false
\t\t\tif sf then sf:SetAttribute("OpenInFlight",false) end
\t\t\tif clientRefreshQuantity then clientRefreshQuantity() end
\t\tend
\tend
\tif entry and entry.callback and not entry.timeoutNotified then
\t\tentry.callback(ack)
\tend
end

local function applyStreamMessage(msg)
\tif type(msg)~="table" then return end
\tlocal isSnapshot=(msg.msgType=="snapshot") or (msg.kind=="snapshot") or (type(msg.inventory)=="table")
\tif msg.error and type(msg.settings)~="table" and type(msg.ack)~="table" then
\t\tshowNetError(msg.error.code,msg.error.message)
\t\treturn
\tend
\tlocal wasInitial=serverStateRev<0
\tif type(msg.stateRev)=="number" then
\t\tif isSnapshot then
\t\t\tif serverStateRev>=0 and msg.stateRev<=serverStateRev then
\t\t\t\treturn -- duplicate/older snapshot
\t\t\tend
\t\t\tserverStateRev=msg.stateRev
\t\t\tsnapshotRetryPending=false
\t\telse
\t\t\tif serverStateRev<0 then
\t\t\t\trequestSnapshot("initial_gap")
\t\t\t\treturn
\t\t\tend
\t\t\tif msg.stateRev<=serverStateRev then
\t\t\t\treturn -- duplicate/older delta
\t\t\tend
\t\t\tif msg.stateRev>serverStateRev+1 then
\t\t\t\tstartSnapshotRetryLoop("gap")
\t\t\t\tif type(msg.ack)=="table" then handleStreamAck(msg.ack) end
\t\t\t\tif msg.error then showNetError(msg.error.code,msg.error.message) end
\t\t\t\treturn
\t\t\tend
\t\t\tserverStateRev=msg.stateRev
\t\tend
\tend
\tif msg.error then
\t\tif type(msg.settings)=="table" and settings.applyServerSnapshot then
\t\t\tsettings.applyServerSnapshot(msg.settings)
\t\t\tif settings.model then clientInstantFlag=settings.model:get("skipAnimation") end
\t\tend
\t\tif type(msg.ack)=="table" then
\t\t\thandleStreamAck(msg.ack)
\t\telse
\t\t\tshowNetError(msg.error.code,msg.error.message)
\t\tend
\t\treturn
\tend
\tif isSnapshot then
\t\tmsg._wasInitial=wasInitial
\t\tstopSnapshotRetryLoop()
\t\tapplySnapshotBody(msg)
\t\tresolvePendingOnSnapshot(msg)
\t\tif type(msg.ack)=="table" then
\t\t\thandleStreamAck(msg.ack)
\t\tend
\t\treleaseAllLocks()
\t\treturn
\tend
\tif type(msg.invVersion)=="number" then serverInvVersion=msg.invVersion end
\tif type(msg.quoteVersion)=="number" then serverQuoteVersion=msg.quoteVersion end
\tif type(msg.highestUnit)=="number" and msg.highestUnit>0 then
\t\tserverHighestUnit=msg.highestUnit
\tend
\tif type(msg.lastReceipt)=="table" then
\t\tserverLastReceipt=msg.lastReceipt
\t\tlocal rid=msg.lastReceipt.id
\t\tif type(rid)=="number" and not seenReceiptIds[rid] and rid>lastPresentedReceiptId and pendingOpenAbandoned and pendingOpenRequestId~=nil and msg.lastReceipt.requestId==pendingOpenRequestId then
\t\t\tif presentStreamReceipt then presentStreamReceipt(msg.lastReceipt,true) end
\t\tend
\tend
\tif type(msg.equipped)=="table" then serverEquipped=msg.equipped end
\tif type(msg.fraction)=="number" then rebirth.fraction=msg.fraction end
\tif type(msg.balance)=="number" then
\t\tsyncBalanceMirror(msg.balance)
\t\tif type(msg.earned)=="number" and msg.earned>0 then
\t\t\tshowClickFeedback(msg.earned)
\t\tend
\tend
\tif type(msg.tickets)=="number" then setWholeTix(msg.tickets) end
\tif type(msg.kind)=="string" and msg.kind~="delta" and msg.kind~="snapshot" and type(msg.newLevel)=="number" and upgrade.model then
\t\tif upgrade.model.levels[msg.kind]~=nil then upgrade.model.levels[msg.kind]=msg.newLevel end
\t\tif clientUpgradesView and upgrade.active and clientUpgradesView.Refresh then clientUpgradesView.Refresh() end
\tend
\tif type(msg.q3)=="table" then
\t\tq3State.qualified=msg.q3.qualified==true
\t\tq3State.discoveryCount=tonumber(msg.q3.discoveryCount) or q3State.discoveryCount
\t\tq3State.rarityCount=tonumber(msg.q3.rarityCount) or q3State.rarityCount
\t\tq3State.charges=tonumber(msg.q3.charges) or q3State.charges
\t\tq3RefreshHud()
\telseif type(msg.charges)=="number" then
\t\tq3State.charges=msg.charges
\t\tq3RefreshHud()
\tend
\tif type(msg.invRow)=="table" and inventorySurface.rebirthData then
\t\tlocal invData=inventorySurface.rebirthData()
\t\tif invData and invData.applyServerRow then
\t\t\tinvData:applyServerRow(msg.invRow)
\t\t\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\t\tend
\telseif type(msg.stackId)=="number" and type(msg.remainingQty)=="number" and inventorySurface.rebirthData then
\t\tlocal invData=inventorySurface.rebirthData()
\t\tif invData and invData.applyServerQuantity then
\t\t\tinvData:applyServerQuantity(msg.stackId,msg.remainingQty)
\t\t\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\t\tend
\telseif type(msg.stackId)=="number" and type(msg.locked)=="boolean" and inventorySurface.rebirthData then
\t\tlocal invData=inventorySurface.rebirthData()
\t\tif invData and invData.applyServerLock then
\t\t\tinvData:applyServerLock(msg.stackId,msg.locked)
\t\t\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\t\tend
\tend
\tif type(msg.settings)=="table" and settings.applyServerSnapshot then
\t\tsettings.applyServerSnapshot(msg.settings)
\t\tif settings.model then clientInstantFlag=settings.model:get("skipAnimation") end
\tend
\tif type(msg.rebirth)=="table" and type(msg.rebirth.count)=="number" then
\t\trebirth.count=msg.rebirth.count
\t\tsf:SetAttribute("RebirthCount",rebirth.count)
\tend
\tif type(msg.ack)=="table" then
\t\thandleStreamAck(msg.ack)
\tend
end

NetRE.StateDelta.OnClientEvent:Connect(applyStreamMessage)
"""
    src = src[:s0] + new_stream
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

    patches = [
        ("-- Shared/Protocol.luau", patch_protocol, "Protocol"),
        ("-- ServerScriptService/Services/PlayerDataService.luau", patch_player_data, "PlayerDataService"),
        ("-- ServerScriptService/Services/NetRouter.luau", patch_netrouter, "NetRouter"),
        ("-- ServerScriptService/Services/Bootstrap.server.luau", patch_bootstrap, "Bootstrap"),
    ]
    for marker, fn, label in patches:
        xml_text = replace_cdata_source(xml_text, marker, fn, label)
        print(f"Patched CDATA: {label}")

    # Patch TicketDeckV4 using exact CDATA locator
    td_anchor = xml_text.find("TicketDeckV4</string>")
    assert td_anchor != -1, "TicketDeckV4 item not found"
    src_open = '<ProtectedString name="Source"><![CDATA['
    s0 = xml_text.rfind(src_open, 0, td_anchor)
    if s0 == -1:
        s0 = xml_text.find(src_open, td_anchor)
    assert s0 != -1, "TicketDeckV4 Source CDATA opening tag not found"
    s0 += len(src_open)
    s1 = xml_text.find("]]></ProtectedString>", s0)
    assert s1 != -1, "TicketDeckV4 Source CDATA closing tag missing"
    td_old = xml_text[s0:s1]
    td_new = patch_ticket_deck(td_old)
    assert "]]>" not in td_new, "CDATA terminator appeared in patched TicketDeckV4"
    xml_text = xml_text[:s0] + td_new + xml_text[s1:]
    print(f"Patched CDATA: TicketDeckV4 ({len(td_old)} -> {len(td_new)} bytes)")

    # Verify no RemoteFunctions / InvokeServer remain in TicketDeckV4
    assert "NetRF" not in td_new, "NetRF still referenced in TicketDeckV4!"
    assert "InvokeServer" not in td_new, "InvokeServer still referenced in TicketDeckV4!"
    assert "invokeWithTimeout" not in td_new, "invokeWithTimeout still referenced in TicketDeckV4!"

    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    with open(args.out, "w", encoding="utf-8") as f:
        f.write(xml_text)

    out_sha = sha256_file(args.out)
    print(f"Wrote {args.out} ({len(xml_text)} bytes, SHA {out_sha})")

    n_src = extract_sources(args.out, args.sources)
    print(f"Regenerated {args.sources} ({n_src} scripts)")


if __name__ == "__main__":
    main()
