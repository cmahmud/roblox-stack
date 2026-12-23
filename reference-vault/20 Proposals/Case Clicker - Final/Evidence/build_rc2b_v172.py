#!/usr/bin/env python3
"""Offline CDATA-only patcher: Case Clicker Final v1.7.1 -> v1.7.2 (single state stream).

Architectural simplification (planner decision):
  1. ONE state channel: all authoritative state reaches the client ONLY via the
     server->client StateDelta RemoteEvent stream (kind="delta"|"snapshot").
     RPC (RemoteFunction) responses carry only {ok, code, message, requestId, rev, data}
     where data is UI-only (receipt/reelStrip, quote, payout/soldQty, kind/cost,
     awardedWhole/awardedExact/rebirthCount). Client NEVER applies wallet, inventory,
     upgrades, settings, or Tix from an RPC response.
  2. One per-player ordered sendStream(player, msg, kind) in Bootstrap assigns
     contiguous wire stateRev (1, 2, 3, ...) at emit time. Pending clicks always
     flush through the same sendStream before any non-click emit (preserving v1.6.2).
     Rebirth, rejoin, and RequestSnapshot emit kind="snapshot" on StateDelta.
  3. Client applies stream messages strictly in order:
     - duplicate (rev == serverStateRev) ignored
     - gap (rev > serverStateRev + 1, or delta before initial snapshot) -> rate-limited
       RequestSnapshot intent
     - snapshot (kind="snapshot" with rev > serverStateRev) replaces all state and
       sets serverStateRev = rev
     - settings rejection error deltas carry current settings + next stateRev and roll
       back optimistic UI edits via the stream
  4. UI waits for stream state after RPCs via waitForStateRev(res.rev) with timeout
     fallback to RequestSnapshot.
  5. Every client InvokeServer call is wrapped in invokeWithTimeout (12s via
     task.spawn + task.delay): releases openInFlight/locks, shows TIMEOUT error toast,
     fires RequestSnapshot, and ignores late responses for UI.
"""
import hashlib
import os
import re
import xml.etree.ElementTree as ET

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v1.7.1 - verified before state stream.rbxlx")
EXPECTED_BACKUP_SHA = "940834c0832d9b4c3993ca793fe6a547bce4905848a8f331d33b82ac1f59b9b4"
TMP_DIR = "/tmp/cc-rc2b-v172"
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
        "-- Do not hand-edit. Regenerate via Evidence/build_rc2b_v172.py",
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
        '\t"ResetSettings",\n})',
        '\t"ResetSettings",\n\t"RequestSnapshot",\n})',
        "Protocol.ClientEvents RequestSnapshot",
    )
    src = replace_exact(
        src,
        '\tNOT_FOUND = "NOT_FOUND",\n})',
        '\tNOT_FOUND = "NOT_FOUND",\n\tTIMEOUT = "TIMEOUT",\n})',
        "Protocol.Codes.TIMEOUT",
    )
    src = replace_exact(
        src,
        '\tNOT_FOUND = "Item not found.",\n})',
        '\tNOT_FOUND = "Item not found.",\n\tTIMEOUT = "Connection timed out. Refreshing your state...",\n})',
        "Protocol.Messages.TIMEOUT",
    )
    src = replace_exact(
        src,
        "Protocol.CLICK_ERR_INTERVAL = 1.0  -- throttle repeated click error/rate-limit pushes",
        "Protocol.CLICK_ERR_INTERVAL = 1.0  -- throttle repeated click error/rate-limit pushes\n"
        "Protocol.RPC_TIMEOUT_SECONDS = 12  -- client InvokeServer timeout fallback\n"
        "Protocol.SNAPSHOT_REQUEST_MIN_INTERVAL = 1.0 -- throttle RequestSnapshot per player",
        "Protocol timeout & snapshot interval constants",
    )
    src = replace_exact(
        src,
        "\tOpenAgain = table.freeze({ minInterval = 0.25 }),\n\tDefault = table.freeze({ burst = 10, refillPerSec = 4 }),",
        "\tOpenAgain = table.freeze({ minInterval = 0.25 }),\n"
        "\tRequestSnapshot = table.freeze({ minInterval = 1.0 }),\n"
        "\tDefault = table.freeze({ burst = 10, refillPerSec = 4 }),",
        "Protocol.RateLimits.RequestSnapshot",
    )
    return src


def patch_bootstrap(src):
    old_block = '''local CLICK_PUSH_INTERVAL = Protocol.CLICK_PUSH_INTERVAL or 0.1
local CLICK_ERR_INTERVAL = Protocol.CLICK_ERR_INTERVAL or 1.0
local pendingClicks = {}   -- [userId] = { player = player, delta = table, dirty = true }
local lastClickPushAt = {} -- [userId] = number
local lastClickErrAt = {}  -- [userId] = { [code] = number }

local function flushClick(uid, now)
	local entry = pendingClicks[uid]
	if not entry or not entry.dirty then return false end
	local last = lastClickPushAt[uid] or -1e9
	if now - last < CLICK_PUSH_INTERVAL then return false end
	local delta = entry.delta
	entry.dirty = false
	entry.delta = nil
	lastClickPushAt[uid] = now
	re.StateDelta:FireClient(entry.player, delta)
	return true
end

local function flushPendingClickNow(uid, now)
	local entry = pendingClicks[uid]
	if not entry or not entry.dirty or not entry.delta then
		pendingClicks[uid] = nil
		return false
	end
	local delta = entry.delta
	pendingClicks[uid] = nil
	lastClickPushAt[uid] = now
	re.StateDelta:FireClient(entry.player, delta)
	return true
end

RunService.Heartbeat:Connect(function()
	local now = os.clock()
	for uid, entry in pairs(pendingClicks) do
		if entry.dirty then
			flushClick(uid, now)
		end
	end
end)

local function onPlayerAdded(player)
	local skipOwned = entitlements:hasSkipPass(player.UserId)
	local profile = playerData:load(player.UserId, { skipOwned = skipOwned })
	if isActive() then
		pendingClicks[player.UserId] = nil
		re.StateSnapshot:FireClient(player, playerData:snapshot(profile))
	end
end

local function onPlayerRemoving(player)
	local uid = player.UserId
	pendingClicks[uid] = nil
	lastClickPushAt[uid] = nil
	lastClickErrAt[uid] = nil
	playerData:unload(uid)
end

for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, player)
end
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

for _, name in ipairs(Protocol.RemoteFunctions) do
	rf[name].OnServerInvoke = function(player, payload)
		if not isActive() then
			return Protocol.err(Protocol.Codes.UNAVAILABLE, "Server authority disabled.")
		end
		local res = router:handle(player.UserId, name, payload)
		if res and res.ok and res.delta then
			flushPendingClickNow(player.UserId, os.clock())
			re.StateDelta:FireClient(player, res.delta)
		end
		return res
	end
end

for _, name in ipairs(Protocol.ClientEvents) do
	re[name].OnServerEvent:Connect(function(player, payload)
		if not isActive() then return end
		local res = router:handle(player.UserId, name, payload)
		if name == "Click" then
			local uid = player.UserId
			local now = os.clock()
			if res and res.ok and res.delta then
				local entry = pendingClicks[uid]
				if entry then
					entry.player = player
					entry.delta = res.delta
					entry.dirty = true
				else
					pendingClicks[uid] = { player = player, delta = res.delta, dirty = true }
				end
				flushClick(uid, now)
			elseif res and not res.ok then
				local byCode = lastClickErrAt[uid]
				if not byCode then
					byCode = {}
					lastClickErrAt[uid] = byCode
				end
				local code = res.code or Protocol.Codes.INVALID_PAYLOAD
				local lastErr = byCode[code] or -1e9
				if now - lastErr >= CLICK_ERR_INTERVAL then
					byCode[code] = now
					re.StateDelta:FireClient(player, { error = res })
				end
			end
		else
			if res and res.delta then
				flushPendingClickNow(player.UserId, os.clock())
				re.StateDelta:FireClient(player, res.delta)
			elseif res and not res.ok then
				local errDelta = { error = res }
				if name == "SetSetting" or name == "ResetSettings" then
					local profile = playerData:get(player.UserId)
					if profile then
						errDelta.stateRev = profile.stateRev or 0
						if profile.settingsObj then
							errDelta.settings = profile.settingsObj:snapshot()
						end
					end
				end
				re.StateDelta:FireClient(player, errDelta)
			end
		end
	end)
end'''

    new_block = '''local CLICK_PUSH_INTERVAL = Protocol.CLICK_PUSH_INTERVAL or 0.1
local CLICK_ERR_INTERVAL = Protocol.CLICK_ERR_INTERVAL or 1.0
local SNAPSHOT_MIN_INTERVAL = Protocol.SNAPSHOT_REQUEST_MIN_INTERVAL or 1.0
local pendingClicks = {}    -- [userId] = { player = player, delta = table, dirty = true }
local lastClickPushAt = {}  -- [userId] = number
local lastClickErrAt = {}   -- [userId] = { [code] = number }
local streamRev = {}        -- [userId] = last emitted wire stateRev (contiguous 1, 2, 3, ...)
local lastSnapshotReqAt = {} -- [userId] = number

local function copyShallow(tbl)
	local out = {}
	for k, v in pairs(tbl) do
		out[k] = v
	end
	return out
end

-- Single per-player ordered state channel (StateDelta RemoteEvent).
-- Increments wire stateRev at emit time so coalesced clicks never create gaps.
local function sendRawError(player, errPayload)
	re.StateDelta:FireClient(player, { error = errPayload })
end

local function sendStreamDirect(player, msg, kind)
	local uid = player.UserId
	local nextRev = (streamRev[uid] or 0) + 1
	streamRev[uid] = nextRev
	local out = copyShallow(msg)
	out.msgType = kind or "delta"
	out.stateRev = nextRev
	re.StateDelta:FireClient(player, out)
	return nextRev
end

local function flushPendingClickNow(uid, now)
	local entry = pendingClicks[uid]
	if not entry or not entry.dirty or not entry.delta then
		pendingClicks[uid] = nil
		return nil
	end
	local delta = entry.delta
	local player = entry.player
	pendingClicks[uid] = nil
	lastClickPushAt[uid] = now
	return sendStreamDirect(player, delta, "delta")
end

-- Always flush any pending click before emitting another state message.
local function sendStream(player, msg, kind)
	flushPendingClickNow(player.UserId, os.clock())
	return sendStreamDirect(player, msg, kind)
end

local function flushClick(uid, now)
	local entry = pendingClicks[uid]
	if not entry or not entry.dirty then return false end
	local last = lastClickPushAt[uid] or -1e9
	if now - last < CLICK_PUSH_INTERVAL then return false end
	local delta = entry.delta
	local player = entry.player
	entry.dirty = false
	entry.delta = nil
	lastClickPushAt[uid] = now
	sendStreamDirect(player, delta, "delta")
	return true
end

local function stripUiResponse(endpoint, res, reqId, rev)
	if type(res) ~= "table" then
		return Protocol.err(Protocol.Codes.INVALID_PAYLOAD)
	end
	if not res.ok then
		return {
			ok = false,
			code = res.code,
			message = res.message,
			requestId = reqId,
		}
	end
	local src = res.data
	local uiData = nil
	if type(src) == "table" then
		if endpoint == "OpenCase" or endpoint == "OpenAgain" then
			uiData = {
				receipt = src.receipt,
				reelStrip = src.reelStrip,
			}
		elseif endpoint == "Sell" then
			uiData = {
				stackId = src.stackId,
				soldQty = src.soldQty,
				payout = src.payout,
			}
		elseif endpoint == "BuyUpgrade" then
			uiData = {
				kind = src.kind,
				cost = src.cost,
			}
		elseif endpoint == "BuyMultiOpen" then
			uiData = {
				kind = src.kind,
				costTix = src.costTix,
			}
		elseif endpoint == "RebirthQuote" then
			uiData = {
				quote = src.quote,
			}
		elseif endpoint == "RebirthCommit" then
			uiData = {
				awardedWhole = src.awardedWhole,
				awardedExact = src.awardedExact,
				rebirthCount = src.rebirthCount,
			}
		end
	end
	return {
		ok = true,
		code = res.code,
		message = res.message or "",
		requestId = reqId,
		rev = rev,
		data = uiData,
	}
end

RunService.Heartbeat:Connect(function()
	local now = os.clock()
	for uid, entry in pairs(pendingClicks) do
		if entry.dirty then
			flushClick(uid, now)
		end
	end
end)

local function onPlayerAdded(player)
	local uid = player.UserId
	local skipOwned = entitlements:hasSkipPass(uid)
	local profile = playerData:load(uid, { skipOwned = skipOwned })
	if isActive() then
		pendingClicks[uid] = nil
		streamRev[uid] = 0
		lastSnapshotReqAt[uid] = nil
		sendStreamDirect(player, playerData:snapshot(profile), "snapshot")
	end
end

local function onPlayerRemoving(player)
	local uid = player.UserId
	pendingClicks[uid] = nil
	lastClickPushAt[uid] = nil
	lastClickErrAt[uid] = nil
	streamRev[uid] = nil
	lastSnapshotReqAt[uid] = nil
	playerData:unload(uid)
end

for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, player)
end
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

for _, name in ipairs(Protocol.RemoteFunctions) do
	rf[name].OnServerInvoke = function(player, payload)
		if not isActive() then
			return Protocol.err(Protocol.Codes.UNAVAILABLE, "Server authority disabled.")
		end
		local reqId = (type(payload) == "table" and payload.requestId) or nil
		local res = router:handle(player.UserId, name, payload)
		local emittedRev = streamRev[player.UserId] or 0
		if res and res.ok and res.delta then
			local kind = (name == "RebirthCommit") and "snapshot" or "delta"
			emittedRev = sendStream(player, res.delta, kind)
		end
		return stripUiResponse(name, res, reqId, emittedRev)
	end
end

for _, name in ipairs(Protocol.ClientEvents) do
	re[name].OnServerEvent:Connect(function(player, payload)
		if not isActive() then return end
		local uid = player.UserId
		local now = os.clock()
		if name == "RequestSnapshot" then
			local last = lastSnapshotReqAt[uid] or -1e9
			if now - last < SNAPSHOT_MIN_INTERVAL then
				return
			end
			lastSnapshotReqAt[uid] = now
			local profile = playerData:get(uid)
			if profile and profile.loaded then
				sendStream(player, playerData:snapshot(profile), "snapshot")
			end
			return
		end
		local res = router:handle(uid, name, payload)
		if name == "Click" then
			if res and res.ok and res.delta then
				local entry = pendingClicks[uid]
				if entry then
					entry.player = player
					entry.delta = res.delta
					entry.dirty = true
				else
					pendingClicks[uid] = { player = player, delta = res.delta, dirty = true }
				end
				flushClick(uid, now)
			elseif res and not res.ok then
				local byCode = lastClickErrAt[uid]
				if not byCode then
					byCode = {}
					lastClickErrAt[uid] = byCode
				end
				local code = res.code or Protocol.Codes.INVALID_PAYLOAD
				local lastErr = byCode[code] or -1e9
				if now - lastErr >= CLICK_ERR_INTERVAL then
					byCode[code] = now
					sendRawError(player, res)
				end
			end
		else
			if res and res.delta then
				sendStream(player, res.delta, "delta")
			elseif res and not res.ok then
				if name == "SetSetting" or name == "ResetSettings" then
					local profile = playerData:get(uid)
					if profile and profile.settingsObj then
						sendStream(player, {
							error = res,
							settings = profile.settingsObj:snapshot(),
						}, "delta")
					else
						sendRawError(player, res)
					end
				else
					sendRawError(player, res)
				end
			end
		end
	end)
end'''

    return replace_exact(src, old_block, new_block, "Bootstrap single state stream")


def patch_ticket_deck(src):
    # 1. Add stateWaiters, requestSnapshot, waitForStateRev, and invokeWithTimeout right after local activeReelStrip/serverItemCache
    src = replace_exact(
        src,
        "local activeReelStrip = {}\nlocal serverItemCache = {}",
        """local activeReelStrip = {}
local serverItemCache = {}
local stateWaiters = {}
local lastSnapshotRequestAt = -1e9

local function notifyStateWaiters()
	for i = #stateWaiters, 1, -1 do
		local w = stateWaiters[i]
		if not w.done and serverStateRev >= w.rev then
			w.done = true
			table.remove(stateWaiters, i)
			if w.fn then w.fn(true) end
		end
	end
end

local function requestSnapshot(reason)
	local now = os.clock()
	local minInt = NetProtocol.SNAPSHOT_REQUEST_MIN_INTERVAL or 1.0
	if now - lastSnapshotRequestAt < minInt then
		return false
	end
	lastSnapshotRequestAt = now
	if NetRE and NetRE.RequestSnapshot then
		NetRE.RequestSnapshot:FireServer({})
		return true
	end
	return false
end

local function waitForStateRev(targetRev, timeoutSec)
	if type(targetRev) ~= "number" or serverStateRev >= targetRev then
		return true
	end
	local co = coroutine.running()
	local waiter = { rev = targetRev, done = false, fn = nil }
	waiter.fn = function(ok)
		if co then task.spawn(co, ok == true) end
	end
	stateWaiters[#stateWaiters + 1] = waiter
	local limit = timeoutSec or NetProtocol.RPC_TIMEOUT_SECONDS or 12
	task.delay(limit, function()
		if not waiter.done then
			waiter.done = true
			for i = #stateWaiters, 1, -1 do
				if stateWaiters[i] == waiter then
					table.remove(stateWaiters, i)
					break
				end
			end
			requestSnapshot("wait_timeout")
			waiter.fn(false)
		end
	end)
	return coroutine.yield()
end

local function invokeWithTimeout(rf, payload, timeoutSec)
	local co = coroutine.running()
	local settled = false
	local limit = timeoutSec or NetProtocol.RPC_TIMEOUT_SECONDS or 12
	local timerToken = {}
	local activeTimer = timerToken
	local timeoutCode = NetProtocol.Codes.TIMEOUT or "TIMEOUT"
	local timeoutMsg = NetProtocol.Messages.TIMEOUT or "Connection timed out. Refreshing your state..."
	task.delay(limit, function()
		if settled or activeTimer ~= timerToken then return end
		settled = true
		requestSnapshot("rpc_timeout")
		if co then
			task.spawn(co, false, { ok = false, code = timeoutCode, message = timeoutMsg }, true)
		end
	end)
	task.spawn(function()
		local okCall, res = pcall(function()
			return rf:InvokeServer(payload)
		end)
		if settled then
			-- Late response after timeout: ignore for UI; state arrives via stream.
			return
		end
		settled = true
		activeTimer = nil
		if co then
			task.spawn(co, okCall, res, false)
		end
	end)
	return coroutine.yield()
end""",
        "TicketDeckV4 stream waiter & timeout helpers",
    )

    # 2. OpenCase / OpenAgain: use invokeWithTimeout, NEVER call applyServerDelta(data), wait for stream rev
    src = replace_exact(
        src,
        """	local okCall,res
	if isAgain then
		okCall,res=pcall(function()
			return NetRF.OpenAgain:InvokeServer({requestId=reqId})
		end)
	else
		okCall,res=pcall(function()
			return NetRF.OpenCase:InvokeServer({caseId=index,qty=requested,requestId=reqId})
		end)
	end
	openInFlight=false
	if sf then sf:SetAttribute("OpenInFlight",false) end
	if not okCall or type(res)~="table" or not res.ok or type(res.data)~="table" or type(res.data.receipt)~="table" then
		local code=(type(res)=="table" and res.code) or "INVALID_PAYLOAD"
		local msg=(type(res)=="table" and res.message) or nil
		local transient=(not okCall) or code=="BUSY" or code=="RATE_LIMITED" or code=="UNAVAILABLE"
		if not transient then pendingOpenIntent=nil end
		showNetError(code,msg)
		if refreshQuantity then refreshQuantity() end
		return false,code
	end
	pendingOpenIntent=nil
	local data=res.data
	local r=data.receipt
	if applyServerDelta then applyServerDelta(data) end""",
        """	local okCall,res
	if isAgain then
		okCall,res=invokeWithTimeout(NetRF.OpenAgain,{requestId=reqId})
	else
		okCall,res=invokeWithTimeout(NetRF.OpenCase,{caseId=index,qty=requested,requestId=reqId})
	end
	openInFlight=false
	if sf then sf:SetAttribute("OpenInFlight",false) end
	if not okCall or type(res)~="table" or not res.ok or type(res.data)~="table" or type(res.data.receipt)~="table" then
		local code=(type(res)=="table" and res.code) or "INVALID_PAYLOAD"
		local msg=(type(res)=="table" and res.message) or nil
		local transient=(not okCall) or code=="BUSY" or code=="RATE_LIMITED" or code=="UNAVAILABLE" or code=="TIMEOUT"
		if not transient then pendingOpenIntent=nil end
		showNetError(code,msg)
		if refreshQuantity then refreshQuantity() end
		return false,code
	end
	pendingOpenIntent=nil
	local data=res.data
	local r=data.receipt
	if type(res.rev)=="number" then
		waitForStateRev(res.rev)
	end""",
        "TicketDeckV4 nextSample single stream + timeout",
    )

    # 3. Reward Sell: invokeWithTimeout, wait for stream rev, no applyServerDelta
    src = replace_exact(
        src,
        """		local okCall,res=pcall(function()
			return NetRF.Sell:InvokeServer({
				stackId=currentStack.entry.localId,
				qty=quantity,
				quoteVersion=serverInvVersion,
				requestId=newRequestId("rsell"),
			})
		end)
		if not okCall or type(res)~="table" or not res.ok or type(res.data)~="table" then
			local code=(type(res)=="table" and res.code) or "INVALID_PAYLOAD"
			showNetError(code,type(res)=="table" and res.message or nil)
			saleErrorReceipt=k;state="Reward";event();showReward()
			return
		end
		if applyServerDelta then applyServerDelta(res.data) end""",
        """		local okCall,res=invokeWithTimeout(NetRF.Sell,{
			stackId=currentStack.entry.localId,
			qty=quantity,
			quoteVersion=serverInvVersion,
			requestId=newRequestId("rsell"),
		})
		if not okCall or type(res)~="table" or not res.ok or type(res.data)~="table" then
			local code=(type(res)=="table" and res.code) or "INVALID_PAYLOAD"
			showNetError(code,type(res)=="table" and res.message or nil)
			saleErrorReceipt=k;state="Reward";event();showReward()
			return
		end
		if type(res.rev)=="number" then
			waitForStateRev(res.rev)
		end""",
        "TicketDeckV4 reward sell single stream + timeout",
    )

    # 4. Inventory Sell: invokeWithTimeout, wait for stream rev, no applyServerDelta
    src = replace_exact(
        src,
        """				local okCall,res=pcall(function()
					return NetRF.Sell:InvokeServer({
						stackId=id,
						qty=qty,
						quoteVersion=serverInvVersion,
						requestId=newRequestId("isell"),
					})
				end)
				if okCall and type(res)=="table" and res.ok and type(res.data)=="table" then
					ok=true
					amount+=tonumber(res.data.payout) or 0
					if applyServerDelta then applyServerDelta(res.data) end
				else""",
        """				local okCall,res=invokeWithTimeout(NetRF.Sell,{
					stackId=id,
					qty=qty,
					quoteVersion=serverInvVersion,
					requestId=newRequestId("isell"),
				})
				if okCall and type(res)=="table" and res.ok and type(res.data)=="table" then
					ok=true
					amount+=tonumber(res.data.payout) or 0
					if type(res.rev)=="number" then
						waitForStateRev(res.rev)
					end
				else""",
        "TicketDeckV4 inventory sell single stream + timeout",
    )

    # 5. Upgrades / Multi-Open: invokeWithTimeout, wait for stream rev, no applyServerDelta
    src = replace_exact(
        src,
        """        local okCall,res
        if id=="multi" then
            okCall,res=pcall(function()
                return NetRF.BuyMultiOpen:InvokeServer({requestId=newRequestId("multi")})
            end)
        else
            okCall,res=pcall(function()
                return NetRF.BuyUpgrade:InvokeServer({kind=id,requestId=newRequestId("upg")})
            end)
        end
        local ok=okCall and type(res)=="table" and res.ok and type(res.data)=="table"
        if ok and applyServerDelta then applyServerDelta(res.data) end""",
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
        "TicketDeckV4 upgrades single stream + timeout",
    )

    # 6. RebirthQuote: invokeWithTimeout
    src = replace_exact(
        src,
        """local function snapshotRebirth()
    local okCall,res=pcall(function()
        return NetRF.RebirthQuote:InvokeServer({})
    end)""",
        """local function snapshotRebirth()
    local okCall,res=invokeWithTimeout(NetRF.RebirthQuote,{})""",
        "TicketDeckV4 RebirthQuote timeout",
    )

    # 7. RebirthCommit: invokeWithTimeout, wait for stream snapshot, NEVER apply state from RPC
    src = replace_exact(
        src,
        """    local okCall,res=pcall(function()
        return NetRF.RebirthCommit:InvokeServer({
            quoteVersion=offer.quoteVersion,
            requestId=newRequestId("rebirth"),
        })
    end)
    if not okCall or type(res)~="table" or not res.ok or type(res.data)~="table" then
        local code=(type(res)=="table" and res.code) or "STALE_QUOTE"
        showNetError(code,type(res)=="table" and res.message or nil)
        return nil
    end
    local data=res.data
    q3CloseActiveOpen("interrupted")
    if data.snapshot and applyServerSnapshot then
        applyServerSnapshot(data.snapshot)
    else
        rebirth.count=data.rebirthCount or (rebirth.count+1)
        rebirth.fraction=data.fraction or 0
        setCaseBux(0)
        setWholeTix(data.tickets or 0)
    end""",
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
        "TicketDeckV4 RebirthCommit single stream + timeout",
    )

    # 8. Replace applyServerSnapshot & applyServerDelta with strict single-stream handler
    old_stream = '''applyServerSnapshot=function(snap)
	if type(snap)~="table" then return end
	if type(snap.stateRev)=="number" then
		if snap.stateRev<=serverStateRev then return end
		serverStateRev=snap.stateRev
	end
	if type(snap.invVersion)=="number" then serverInvVersion=snap.invVersion end
	if type(snap.quoteVersion)=="number" then serverQuoteVersion=snap.quoteVersion end
	if type(snap.highestUnit)=="number" and snap.highestUnit>0 then
		serverHighestUnit=snap.highestUnit
		highestUnit=snap.highestUnit
	end
	if type(snap.lastReceipt)=="table" then serverLastReceipt=snap.lastReceipt end
	if type(snap.equipped)=="table" then serverEquipped=snap.equipped end
	if type(snap.rebirth)=="table" and type(snap.rebirth.count)=="number" then
		rebirth.count=snap.rebirth.count
		sf:SetAttribute("RebirthCount",rebirth.count)
	end
	if type(snap.wallet)=="table" then
		if type(snap.wallet.fraction)=="number" then rebirth.fraction=snap.wallet.fraction end
		if type(snap.wallet.balance)=="number" then syncBalanceMirror(snap.wallet.balance) end
		if type(snap.wallet.tickets)=="number" then setWholeTix(snap.wallet.tickets) end
	end
	if type(snap.upgrades)=="table" and upgrade.model then
		for k,v in pairs(snap.upgrades) do
			if upgrade.model.levels[k]~=nil then upgrade.model.levels[k]=v end
		end
	end
	if type(snap.q3)=="table" then
		q3State.qualified=snap.q3.qualified==true
		q3State.discoveryCount=tonumber(snap.q3.discoveryCount) or 0
		q3State.rarityCount=tonumber(snap.q3.rarityCount) or 0
		q3State.charges=tonumber(snap.q3.charges) or 0
		q3RefreshHud()
	end
	if type(snap.inventory)=="table" and inventorySurface.rebirthData then
		local invData=inventorySurface.rebirthData()
		if invData and invData.replaceFromServer then
			invData:replaceFromServer(snap.inventory,serverInvVersion)
		end
		if inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
	end
	if type(snap.settings)=="table" and settings.applyServerSnapshot then
		settings.applyServerSnapshot(snap.settings)
	end
	sf:SetAttribute("ServerAuthorityActive",true)
	if up and upgrade.active and up.Refresh then up.Refresh() end
	task.defer(layout)
end

applyServerDelta=function(delta)
	if type(delta)~="table" then return end
	if delta.error then
		showNetError(delta.error.code,delta.error.message)
		if type(delta.settings)=="table" and settings.applyServerSnapshot then
			if type(delta.stateRev)~="number" or delta.stateRev>=serverStateRev then
				settings.applyServerSnapshot(delta.settings)
			end
		end
		return
	end
	if type(delta.stateRev)=="number" then
		if delta.stateRev<=serverStateRev then return end
		serverStateRev=delta.stateRev
	end
	if delta.inventory then
		applyServerSnapshot(delta)
		return
	end
	if type(delta.invVersion)=="number" then serverInvVersion=delta.invVersion end
	if type(delta.quoteVersion)=="number" then serverQuoteVersion=delta.quoteVersion end
	if type(delta.highestUnit)=="number" and delta.highestUnit>0 then
		serverHighestUnit=delta.highestUnit
		highestUnit=delta.highestUnit
	end
	if type(delta.lastReceipt)=="table" then serverLastReceipt=delta.lastReceipt end
	if type(delta.equipped)=="table" then serverEquipped=delta.equipped end
	if type(delta.fraction)=="number" then rebirth.fraction=delta.fraction end
	if type(delta.balance)=="number" then
		syncBalanceMirror(delta.balance)
		if type(delta.earned)=="number" and delta.earned>0 then
			showClickFeedback(delta.earned)
		end
	end
	if type(delta.tickets)=="number" then setWholeTix(delta.tickets) end
	if type(delta.kind)=="string" and type(delta.newLevel)=="number" and upgrade.model then
		if upgrade.model.levels[delta.kind]~=nil then upgrade.model.levels[delta.kind]=delta.newLevel end
		if up and upgrade.active and up.Refresh then up.Refresh() end
	end
	if type(delta.q3)=="table" then
		q3State.qualified=delta.q3.qualified==true
		q3State.discoveryCount=tonumber(delta.q3.discoveryCount) or q3State.discoveryCount
		q3State.rarityCount=tonumber(delta.q3.rarityCount) or q3State.rarityCount
		q3State.charges=tonumber(delta.q3.charges) or q3State.charges
		q3RefreshHud()
	elseif type(delta.charges)=="number" then
		q3State.charges=delta.charges
		q3RefreshHud()
	end
	if type(delta.invRow)=="table" and inventorySurface.rebirthData then
		local invData=inventorySurface.rebirthData()
		if invData and invData.applyServerRow then
			invData:applyServerRow(delta.invRow)
			if inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
		end
	elseif type(delta.stackId)=="number" and type(delta.remainingQty)=="number" and inventorySurface.rebirthData then
		local invData=inventorySurface.rebirthData()
		if invData and invData.applyServerQuantity then
			invData:applyServerQuantity(delta.stackId,delta.remainingQty)
			if inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
		end
	elseif type(delta.stackId)=="number" and type(delta.locked)=="boolean" and inventorySurface.rebirthData then
		local invData=inventorySurface.rebirthData()
		if invData and invData.applyServerLock then
			invData:applyServerLock(delta.stackId,delta.locked)
			if inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
		end
	end
	if type(delta.settings)=="table" and settings.applyServerSnapshot then
		settings.applyServerSnapshot(delta.settings)
	end
	if type(delta.rebirth)=="table" and type(delta.rebirth.count)=="number" then
		rebirth.count=delta.rebirth.count
		sf:SetAttribute("RebirthCount",rebirth.count)
	end
end

NetRE.StateSnapshot.OnClientEvent:Connect(applyServerSnapshot)
NetRE.StateDelta.OnClientEvent:Connect(applyServerDelta)'''

    new_stream = '''local function applySnapshotBody(snap)
	if type(snap.invVersion)=="number" then serverInvVersion=snap.invVersion end
	if type(snap.quoteVersion)=="number" then serverQuoteVersion=snap.quoteVersion end
	if type(snap.highestUnit)=="number" and snap.highestUnit>0 then
		serverHighestUnit=snap.highestUnit
		highestUnit=snap.highestUnit
	end
	if type(snap.lastReceipt)=="table" then serverLastReceipt=snap.lastReceipt end
	if type(snap.equipped)=="table" then serverEquipped=snap.equipped end
	if type(snap.rebirth)=="table" and type(snap.rebirth.count)=="number" then
		rebirth.count=snap.rebirth.count
		sf:SetAttribute("RebirthCount",rebirth.count)
	end
	if type(snap.wallet)=="table" then
		if type(snap.wallet.fraction)=="number" then rebirth.fraction=snap.wallet.fraction end
		if type(snap.wallet.balance)=="number" then syncBalanceMirror(snap.wallet.balance) end
		if type(snap.wallet.tickets)=="number" then setWholeTix(snap.wallet.tickets) end
	end
	if type(snap.upgrades)=="table" and upgrade.model then
		for k,v in pairs(snap.upgrades) do
			if upgrade.model.levels[k]~=nil then upgrade.model.levels[k]=v end
		end
	end
	if type(snap.q3)=="table" then
		q3State.qualified=snap.q3.qualified==true
		q3State.discoveryCount=tonumber(snap.q3.discoveryCount) or 0
		q3State.rarityCount=tonumber(snap.q3.rarityCount) or 0
		q3State.charges=tonumber(snap.q3.charges) or 0
		q3RefreshHud()
	end
	if type(snap.inventory)=="table" and inventorySurface.rebirthData then
		local invData=inventorySurface.rebirthData()
		if invData and invData.replaceFromServer then
			invData:replaceFromServer(snap.inventory,serverInvVersion)
		end
		if inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
	end
	if type(snap.settings)=="table" and settings.applyServerSnapshot then
		settings.applyServerSnapshot(snap.settings)
	end
	sf:SetAttribute("ServerAuthorityActive",true)
	if up and upgrade.active and up.Refresh then up.Refresh() end
	task.defer(layout)
end

local function applyStreamMessage(msg)
	if type(msg)~="table" then return end
	local isSnapshot=(msg.msgType=="snapshot") or (msg.kind=="snapshot") or (type(msg.inventory)=="table")
	if msg.error and type(msg.settings)~="table" then
		showNetError(msg.error.code,msg.error.message)
		return
	end
	if type(msg.stateRev)=="number" then
		if isSnapshot then
			if serverStateRev>=0 and msg.stateRev<=serverStateRev then
				return -- duplicate/older snapshot
			end
			serverStateRev=msg.stateRev
		else
			if serverStateRev<0 then
				requestSnapshot("initial_gap")
				return
			end
			if msg.stateRev<=serverStateRev then
				return -- duplicate/older delta
			end
			if msg.stateRev>serverStateRev+1 then
				requestSnapshot("gap")
				if msg.error then showNetError(msg.error.code,msg.error.message) end
				return
			end
			serverStateRev=msg.stateRev
		end
	end
	if msg.error then
		if type(msg.settings)=="table" and settings.applyServerSnapshot then
			settings.applyServerSnapshot(msg.settings)
		end
		showNetError(msg.error.code,msg.error.message)
		notifyStateWaiters()
		return
	end
	if isSnapshot then
		applySnapshotBody(msg)
		notifyStateWaiters()
		return
	end
	if type(msg.invVersion)=="number" then serverInvVersion=msg.invVersion end
	if type(msg.quoteVersion)=="number" then serverQuoteVersion=msg.quoteVersion end
	if type(msg.highestUnit)=="number" and msg.highestUnit>0 then
		serverHighestUnit=msg.highestUnit
		highestUnit=msg.highestUnit
	end
	if type(msg.lastReceipt)=="table" then serverLastReceipt=msg.lastReceipt end
	if type(msg.equipped)=="table" then serverEquipped=msg.equipped end
	if type(msg.fraction)=="number" then rebirth.fraction=msg.fraction end
	if type(msg.balance)=="number" then
		syncBalanceMirror(msg.balance)
		if type(msg.earned)=="number" and msg.earned>0 then
			showClickFeedback(msg.earned)
		end
	end
	if type(msg.tickets)=="number" then setWholeTix(msg.tickets) end
	if type(msg.kind)=="string" and msg.kind~="delta" and msg.kind~="snapshot" and type(msg.newLevel)=="number" and upgrade.model then
		if upgrade.model.levels[msg.kind]~=nil then upgrade.model.levels[msg.kind]=msg.newLevel end
		if up and upgrade.active and up.Refresh then up.Refresh() end
	end
	if type(msg.q3)=="table" then
		q3State.qualified=msg.q3.qualified==true
		q3State.discoveryCount=tonumber(msg.q3.discoveryCount) or q3State.discoveryCount
		q3State.rarityCount=tonumber(msg.q3.rarityCount) or q3State.rarityCount
		q3State.charges=tonumber(msg.q3.charges) or q3State.charges
		q3RefreshHud()
	elseif type(msg.charges)=="number" then
		q3State.charges=msg.charges
		q3RefreshHud()
	end
	if type(msg.invRow)=="table" and inventorySurface.rebirthData then
		local invData=inventorySurface.rebirthData()
		if invData and invData.applyServerRow then
			invData:applyServerRow(msg.invRow)
			if inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
		end
	elseif type(msg.stackId)=="number" and type(msg.remainingQty)=="number" and inventorySurface.rebirthData then
		local invData=inventorySurface.rebirthData()
		if invData and invData.applyServerQuantity then
			invData:applyServerQuantity(msg.stackId,msg.remainingQty)
			if inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
		end
	elseif type(msg.stackId)=="number" and type(msg.locked)=="boolean" and inventorySurface.rebirthData then
		local invData=inventorySurface.rebirthData()
		if invData and invData.applyServerLock then
			invData:applyServerLock(msg.stackId,msg.locked)
			if inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
		end
	end
	if type(msg.settings)=="table" and settings.applyServerSnapshot then
		settings.applyServerSnapshot(msg.settings)
	end
	if type(msg.rebirth)=="table" and type(msg.rebirth.count)=="number" then
		rebirth.count=msg.rebirth.count
		sf:SetAttribute("RebirthCount",rebirth.count)
	end
	notifyStateWaiters()
end

applyServerSnapshot=applyStreamMessage
applyServerDelta=applyStreamMessage

NetRE.StateSnapshot.OnClientEvent:Connect(applyStreamMessage)
NetRE.StateDelta.OnClientEvent:Connect(applyStreamMessage)'''

    src = replace_exact(src, old_stream, new_stream, "TicketDeckV4 single stream handler")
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
