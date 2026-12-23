#!/usr/bin/env python3
"""Offline CDATA-only patcher: Case Clicker Final v1.7.2 -> v1.7.3 (stream fixes).

Fixes:
  P1 (lost reward after timeout):
    - Server openCase/openAgain accept optional requestId; profile.lastReceipt and
      the open delta carry {id, requestId, caseId, qty, cost, item, reelStrip} and
      Bootstrap attaches rev = rev on emitted lastReceipt.
    - Client tracks lastPresentedReceiptId (monotonic, once-only), pendingOpenRequestId,
      and pendingOpenAbandoned. Stream receipts matching pendingOpenRequestId after a
      timeout or recovery snapshot present the reward window directly (skip animation).
      Initial join snapshot advances lastPresentedReceiptId without popping old history.
  P1 (waitForStateRev failure ignored / premature openInFlight release):
    - Client holds openInFlight through both invokeWithTimeout and waitForStateRev.
    - On waitForStateRev failure or RPC TIMEOUT: do NOT proceed with presentation,
      set resyncLocked=true & pendingOpenAbandoned=true, show TIMEOUT/resync toast,
      request snapshot, and hold openInFlight until recovery snapshot arrives.
    - No overlapping open requests during resync.
  P2 (snapshot request throttling can strand recovery):
    - Client requestSnapshot coalesces and schedules a deferred retry via task.delay
      when throttled; cancelled once a newer snapshot arrives.
    - Server RequestSnapshot throttle coalesces and queues one deferred snapshot
      per player instead of silently dropping.
  Cleanup:
    - Remove obsolete StateSnapshot RemoteEvent from Protocol.ServerEvents.
    - Remove obsolete NetRE.StateSnapshot listener and dead applyServerSnapshot /
      applyServerDelta declarations and aliases from TicketDeckV4.
"""
import hashlib
import os
import re
import xml.etree.ElementTree as ET

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v1.7.2 - verified before stream fixes.rbxlx")
EXPECTED_BACKUP_SHA = "8f379be7be8c915c66a2e3a5e9380a9f7d827728c73fa3b1c384c84b09305302"
TMP_DIR = "/tmp/cc-rc2b-v173"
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
        "-- Do not hand-edit. Regenerate via Evidence/build_rc2b_v173.py",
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
    old = """Protocol.ServerEvents = table.freeze({
\t"StateSnapshot",
\t"StateDelta",
})"""
    new = """Protocol.ServerEvents = table.freeze({
\t"StateDelta",
})"""
    return replace_exact(src, old, new, "Protocol remove StateSnapshot")


def patch_economy(src):
    src = replace_exact(
        src,
        "function EconomyService:openCase(profile, caseId, qty, overrideRng)",
        "function EconomyService:openCase(profile, caseId, qty, overrideRng, requestId)",
        "EconomyService:openCase signature",
    )
    old_receipt = """\tprofile.lastReceipt = {
\t\tid = receiptId,
\t\tcaseId = caseId,
\t\tqty = q.count,
\t}"""
    new_receipt = """\tprofile.lastReceipt = {
\t\tid = receiptId,
\t\trequestId = requestId,
\t\tcaseId = caseId,
\t\tqty = q.count,
\t\tcost = q.cost,
\t\titem = {
\t\t\tid = entry.localId,
\t\t\tcatalogueId = entry.id,
\t\t\tassetId = entry.assetId,
\t\t\tname = entry.name,
\t\t\trarity = entry.rarity,
\t\t\tunitValue = entry.unitValue or entry[3],
\t\t},
\t\treelStrip = reelStrip,
\t}"""
    src = replace_exact(src, old_receipt, new_receipt, "EconomyService:openCase stream receipt")
    old_again = """function EconomyService:openAgain(profile, overrideRng)
\tif not profile.lastReceipt then
\t\treturn false, "INVALID_PAYLOAD"
\tend
\treturn self:openCase(profile, profile.lastReceipt.caseId, profile.lastReceipt.qty, overrideRng)
end"""
    new_again = """function EconomyService:openAgain(profile, overrideRng, requestId)
\tif not profile.lastReceipt then
\t\treturn false, "INVALID_PAYLOAD"
\tend
\treturn self:openCase(profile, profile.lastReceipt.caseId, profile.lastReceipt.qty, overrideRng, requestId)
end"""
    src = replace_exact(src, old_again, new_again, "EconomyService:openAgain requestId")
    return src


def patch_netrouter(src):
    src = replace_exact(
        src,
        "local ok, errCode, data = self._EconomyService:openCase(profile, payload.caseId, payload.qty, overrideRng)",
        "local ok, errCode, data = self._EconomyService:openCase(profile, payload.caseId, payload.qty, overrideRng, payload.requestId)",
        "NetRouter OpenCase requestId",
    )
    src = replace_exact(
        src,
        "local ok, errCode, data = self._EconomyService:openAgain(profile, overrideRng)",
        "local ok, errCode, data = self._EconomyService:openAgain(profile, overrideRng, payload.requestId)",
        "NetRouter OpenAgain requestId",
    )
    return src


def patch_bootstrap(src):
    src = replace_exact(
        src,
        "local lastSnapshotReqAt = {} -- [userId] = number",
        """local lastSnapshotReqAt = {} -- [userId] = number
local pendingSnapshotQueued = {} -- [userId] = boolean
local pendingSnapshotPlayer = {} -- [userId] = Player""",
        "Bootstrap deferred snapshot state",
    )
    old_send = """local function sendStreamDirect(player, msg, kind)
\tlocal uid = player.UserId
\tlocal nextRev = (streamRev[uid] or 0) + 1
\tstreamRev[uid] = nextRev
\tlocal out = copyShallow(msg)
\tout.msgType = kind or "delta"
\tout.stateRev = nextRev
\tre.StateDelta:FireClient(player, out)
\treturn nextRev
end"""
    new_send = """local function sendStreamDirect(player, msg, kind)
\tlocal uid = player.UserId
\tlocal nextRev = (streamRev[uid] or 0) + 1
\tstreamRev[uid] = nextRev
\tlocal out = copyShallow(msg)
\tout.msgType = kind or "delta"
\tout.stateRev = nextRev
\tif type(out.lastReceipt) == "table" then
\t\tlocal rcopy = copyShallow(out.lastReceipt)
\t\trcopy.rev = nextRev
\t\tout.lastReceipt = rcopy
\tend
\tif kind == "snapshot" then
\t\tpendingSnapshotQueued[uid] = nil
\t\tpendingSnapshotPlayer[uid] = nil
\tend
\tre.StateDelta:FireClient(player, out)
\treturn nextRev
end"""
    src = replace_exact(src, old_send, new_send, "Bootstrap sendStreamDirect receipt rev")

    src = replace_exact(
        src,
        "\t\tlastSnapshotReqAt[uid] = nil\n\t\tsendStreamDirect(player, playerData:snapshot(profile), \"snapshot\")",
        "\t\tlastSnapshotReqAt[uid] = nil\n\t\tpendingSnapshotQueued[uid] = nil\n\t\tpendingSnapshotPlayer[uid] = nil\n\t\tsendStreamDirect(player, playerData:snapshot(profile), \"snapshot\")",
        "Bootstrap onPlayerAdded cleanup",
    )
    src = replace_exact(
        src,
        "\tlastSnapshotReqAt[uid] = nil\n\tplayerData:unload(uid)",
        "\tlastSnapshotReqAt[uid] = nil\n\tpendingSnapshotQueued[uid] = nil\n\tpendingSnapshotPlayer[uid] = nil\n\tplayerData:unload(uid)",
        "Bootstrap onPlayerRemoving cleanup",
    )

    old_req_snap = """\t\tif name == "RequestSnapshot" then
\t\t\tlocal last = lastSnapshotReqAt[uid] or -1e9
\t\t\tif now - last < SNAPSHOT_MIN_INTERVAL then
\t\t\t\treturn
\t\t\tend
\t\t\tlastSnapshotReqAt[uid] = now
\t\t\tlocal profile = playerData:get(uid)
\t\t\tif profile and profile.loaded then
\t\t\t\tsendStream(player, playerData:snapshot(profile), "snapshot")
\t\t\tend
\t\t\treturn
\t\tend"""
    new_req_snap = """\t\tif name == "RequestSnapshot" then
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
\t\t\t\t\t\t\tsendStream(player, playerData:snapshot(p), "snapshot")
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
\t\t\t\tsendStream(player, playerData:snapshot(profile), "snapshot")
\t\t\tend
\t\t\treturn
\t\tend"""
    src = replace_exact(src, old_req_snap, new_req_snap, "Bootstrap RequestSnapshot deferred queue")
    return src


def patch_ticket_deck(src):
    # 1. Stream state vars + deferred snapshot retry + resync/receipt tracking
    old_vars = """local serverLastReceipt = nil
local serverEquipped = {}
local serverRequestSeq = 0
local serverClickSeq = 0
local activeReelStrip = {}
local serverItemCache = {}
local stateWaiters = {}
local lastSnapshotRequestAt = -1e9"""
    new_vars = """local serverLastReceipt = nil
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
local snapshotRetryPending = false"""
    src = replace_exact(src, old_vars, new_vars, "TicketDeckV4 stream vars")

    old_req_fn = """local function requestSnapshot(reason)
\tlocal now = os.clock()
\tlocal minInt = NetProtocol.SNAPSHOT_REQUEST_MIN_INTERVAL or 1.0
\tif now - lastSnapshotRequestAt < minInt then
\t\treturn false
\tend
\tlastSnapshotRequestAt = now
\tif NetRE and NetRE.RequestSnapshot then
\t\tNetRE.RequestSnapshot:FireServer({})
\t\treturn true
\tend
\treturn false
end"""
    new_req_fn = """local function requestSnapshot(reason)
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
end"""
    src = replace_exact(src, old_req_fn, new_req_fn, "TicketDeckV4 requestSnapshot deferred retry")

    # 2. Stale comment
    src = replace_exact(
        src,
        "-- RC2b: rebirth resets run atomically on the server and mirror via StateSnapshot.",
        "-- RC2b: rebirth resets run atomically on the server and mirror via StateDelta.",
        "TicketDeckV4 stale StateSnapshot comment",
    )

    # 3. Dead applyServerDelta / applyServerSnapshot declarations
    src = replace_exact(src, "local applyServerDelta\n", "", "TicketDeckV4 remove applyServerDelta decl")
    src = replace_exact(src, "local applyServerSnapshot\n", "", "TicketDeckV4 remove applyServerSnapshot decl")

    # 4. Stream-driven nextSample & presentStreamReceipt (P1 #1 + P1 #2)
    old_next_sample = """local function nextSample(requested,from)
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
\t\tokCall,res=invokeWithTimeout(NetRF.OpenAgain,{requestId=reqId})
\telse
\t\tokCall,res=invokeWithTimeout(NetRF.OpenCase,{caseId=index,qty=requested,requestId=reqId})
\tend
\topenInFlight=false
\tif sf then sf:SetAttribute("OpenInFlight",false) end
\tif not okCall or type(res)~="table" or not res.ok or type(res.data)~="table" or type(res.data.receipt)~="table" then
\t\tlocal code=(type(res)=="table" and res.code) or "INVALID_PAYLOAD"
\t\tlocal msg=(type(res)=="table" and res.message) or nil
\t\tlocal transient=(not okCall) or code=="BUSY" or code=="RATE_LIMITED" or code=="UNAVAILABLE" or code=="TIMEOUT"
\t\tif not transient then pendingOpenIntent=nil end
\t\tshowNetError(code,msg)
\t\tif refreshQuantity then refreshQuantity() end
\t\treturn false,code
\tend
\tpendingOpenIntent=nil
\tlocal data=res.data
\tlocal r=data.receipt
\tif type(res.rev)=="number" then
\t\twaitForStateRev(res.rev)
\tend
\tlocal entry=normalizeServerItem(r.item)
\tif not entry then
\t\tshowNetError("INVALID_PAYLOAD","Invalid reward item.")
\t\treturn false,"INVALID_PAYLOAD"
\tend
\tlocal nextStrip={}
\tif type(data.reelStrip)=="table" then
\t\tfor i,d in ipairs(data.reelStrip) do
\t\t\tlocal norm=normalizeServerItem(d)
\t\t\tif norm then nextStrip[i]=norm end
\t\tend
\tend
\tactiveReelStrip=nextStrip
\tlocal count=r.qty
\tlocal unit=entry.unitValue
\tlocal sample=table.freeze({receipt=r.id,id=entry.localId,entry=entry,count=count,unit=unit,total=unit*count})
\tq3CloseActiveOpen("interrupted")
\tcurrentStack=sample;receipt=sample.receipt;itemIndex=sample.id;quantity=sample.count
\tcommittedWinner=itemIndex
\topeningDuration=OpeningMotion.Duration(index,false,upgrade.model and upgrade.model:quote("speed").value)
\twinner=6+OpeningMotion.ReelTravel(openingDuration)
\tcaseArt.hero(sample.entry)
\tcaseThumbWarm.winner(sample.entry)
\tsf:SetAttribute("CaseOpeningDurationSeconds",instant and 0 or OpeningMotion.Duration(index,reduced(),openingDuration))
\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\tq3RefreshHud()
\tsf:SetAttribute("MockReopenFrom",from or 0)
\tsf:SetAttribute("MockOpeningCost",r.cost)
\tsf:SetAttribute("MockOutcome",entry[1])
\tsf:SetAttribute("MockCatalogueId",entry.id)
\tsf:SetAttribute("MockUnitValue",currentStack.unit)
\tsf:SetAttribute("MockQuantity",quantity)
\tautoPreviewText=nil
\tsf:SetAttribute("MockValue",quote())
\tsf:SetAttribute("MockPayout",0);sf:SetAttribute("MockDisposition","")
\tsf:SetAttribute("CaseCompletion",instant and "instant" or "")
\treturn true,nil
end"""
    new_next_sample = """local function applyOpenReceipt(r,fromVal,skipAnim)
\tif type(r)~="table" or type(r.id)~="number" then return false,"INVALID_PAYLOAD" end
\tif r.id<=lastPresentedReceiptId then return false,"DUPLICATE_RECEIPT" end
\tlocal entry=normalizeServerItem(r.item)
\tif not entry then
\t\tshowNetError("INVALID_PAYLOAD","Invalid reward item.")
\t\treturn false,"INVALID_PAYLOAD"
\tend
\tlastPresentedReceiptId=r.id
\tserverLastReceipt=r
\tif pendingOpenRequestId and r.requestId==pendingOpenRequestId then
\t\tpendingOpenRequestId=nil
\t\tpendingOpenAbandoned=false
\t\tpendingOpenIntent=nil
\tend
\tlocal nextStrip={}
\tif type(r.reelStrip)=="table" then
\t\tfor i,d in ipairs(r.reelStrip) do
\t\t\tlocal norm=normalizeServerItem(d)
\t\t\tif norm then nextStrip[i]=norm end
\t\tend
\tend
\tactiveReelStrip=nextStrip
\tlocal count=r.qty
\tlocal unit=entry.unitValue
\tlocal sample=table.freeze({receipt=r.id,id=entry.localId,entry=entry,count=count,unit=unit,total=unit*count})
\tq3CloseActiveOpen("interrupted")
\tcurrentStack=sample;receipt=sample.receipt;itemIndex=sample.id;quantity=sample.count
\tcommittedWinner=itemIndex
\topeningDuration=OpeningMotion.Duration(index,false,upgrade.model and upgrade.model:quote("speed").value)
\twinner=6+OpeningMotion.ReelTravel(openingDuration)
\tcaseArt.hero(sample.entry)
\tcaseThumbWarm.winner(sample.entry)
\tsf:SetAttribute("CaseOpeningDurationSeconds",(instant or skipAnim) and 0 or OpeningMotion.Duration(index,reduced(),openingDuration))
\tif inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
\tq3RefreshHud()
\tsf:SetAttribute("MockReopenFrom",fromVal or 0)
\tsf:SetAttribute("MockOpeningCost",r.cost)
\tsf:SetAttribute("MockOutcome",entry[1])
\tsf:SetAttribute("MockCatalogueId",entry.id)
\tsf:SetAttribute("MockUnitValue",currentStack.unit)
\tsf:SetAttribute("MockQuantity",quantity)
\tautoPreviewText=nil
\tsf:SetAttribute("MockValue",quote())
\tsf:SetAttribute("MockPayout",0);sf:SetAttribute("MockDisposition","")
\tsf:SetAttribute("CaseCompletion",(instant or skipAnim) and "instant" or "")
\tif skipAnim then
\t\tq3OpenLockEnd=0
\t\tq3CloseActiveOpen("instant",0)
\t\tquantityDraft=nil;refreshQuantity=nil;oddsOpen=false
\t\tstate="Reward";rebuild();instantCue()
\tend
\treturn true,nil
end
presentStreamReceipt=function(r,skipAnim)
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
\t\t\trequestSnapshot("rpc_timeout")
\t\t\tif type(serverLastReceipt)=="table" and serverLastReceipt.id and serverLastReceipt.id>lastPresentedReceiptId and serverLastReceipt.requestId==reqId then
\t\t\t\tpresentStreamReceipt(serverLastReceipt,true)
\t\t\tend
\t\t\tif refreshQuantity then refreshQuantity() end
\t\t\treturn false,code
\t\tend
\t\tlocal transient=(not okCall) or code=="BUSY" or code=="RATE_LIMITED" or code=="UNAVAILABLE"
\t\tif not transient then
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
\t\tlocal synced=waitForStateRev(res.rev)
\t\tif not synced then
\t\t\tpendingOpenAbandoned=true
\t\t\tresyncLocked=true
\t\t\tshowNetError("TIMEOUT","Connection timed out. Refreshing your state...")
\t\t\trequestSnapshot("wait_failed")
\t\t\tif refreshQuantity then refreshQuantity() end
\t\t\treturn false,"TIMEOUT"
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
    src = replace_exact(src, old_next_sample, new_next_sample, "TicketDeckV4 stream-driven nextSample")

    # 5. applySnapshotBody + applyStreamMessage + remove StateSnapshot listener & aliases
    old_snap_receipt = '\tif type(snap.lastReceipt)=="table" then serverLastReceipt=snap.lastReceipt end'
    new_snap_receipt = """\tif type(snap.lastReceipt)=="table" then
\t\tserverLastReceipt=snap.lastReceipt
\t\tif type(snap.lastReceipt.id)=="number" and snap.lastReceipt.id>lastPresentedReceiptId then
\t\t\tlocal matchesPending=(pendingOpenRequestId~=nil and snap.lastReceipt.requestId==pendingOpenRequestId)
\t\t\tif snap._wasInitial and not matchesPending then
\t\t\t\tlastPresentedReceiptId=snap.lastReceipt.id
\t\t\telseif matchesPending or pendingOpenRequestId==nil then
\t\t\t\tif presentStreamReceipt then presentStreamReceipt(snap.lastReceipt,true) end
\t\t\tend
\t\tend
\tend"""
    src = replace_exact(src, old_snap_receipt, new_snap_receipt, "TicketDeckV4 snapshot lastReceipt recovery")

    old_stream_tail = """\tif type(msg.stateRev)=="number" then
\t\tif isSnapshot then
\t\t\tif serverStateRev>=0 and msg.stateRev<=serverStateRev then
\t\t\t\treturn -- duplicate/older snapshot
\t\t\tend
\t\t\tserverStateRev=msg.stateRev
\t\telse"""
    new_stream_tail = """\tlocal wasInitial=serverStateRev<0
\tif type(msg.stateRev)=="number" then
\t\tif isSnapshot then
\t\t\tif serverStateRev>=0 and msg.stateRev<=serverStateRev then
\t\t\t\treturn -- duplicate/older snapshot
\t\t\tend
\t\t\tserverStateRev=msg.stateRev
\t\t\tsnapshotRetryPending=false
\t\telse"""
    src = replace_exact(src, old_stream_tail, new_stream_tail, "TicketDeckV4 snapshot clears retry")

    old_snap_apply = """\tif isSnapshot then
\t\tapplySnapshotBody(msg)
\t\tnotifyStateWaiters()
\t\treturn
\tend"""
    new_snap_apply = """\tif isSnapshot then
\t\tmsg._wasInitial=wasInitial
\t\tapplySnapshotBody(msg)
\t\tif resyncLocked then
\t\t\tresyncLocked=false
\t\t\topenInFlight=false
\t\t\tif sf then sf:SetAttribute("OpenInFlight",false) end
\t\t\tif refreshQuantity then refreshQuantity() end
\t\tend
\t\tnotifyStateWaiters()
\t\treturn
\tend"""
    src = replace_exact(src, old_snap_apply, new_snap_apply, "TicketDeckV4 snapshot releases resync lock")

    old_delta_receipt = '\tif type(msg.lastReceipt)=="table" then serverLastReceipt=msg.lastReceipt end'
    new_delta_receipt = """\tif type(msg.lastReceipt)=="table" then
\t\tserverLastReceipt=msg.lastReceipt
\t\tif type(msg.lastReceipt.id)=="number" and msg.lastReceipt.id>lastPresentedReceiptId and pendingOpenAbandoned and pendingOpenRequestId~=nil and msg.lastReceipt.requestId==pendingOpenRequestId then
\t\t\tif presentStreamReceipt then presentStreamReceipt(msg.lastReceipt,true) end
\t\tend
\tend"""
    src = replace_exact(src, old_delta_receipt, new_delta_receipt, "TicketDeckV4 delta lastReceipt recovery")

    old_listeners = """applyServerSnapshot=applyStreamMessage
applyServerDelta=applyStreamMessage

NetRE.StateSnapshot.OnClientEvent:Connect(applyStreamMessage)
NetRE.StateDelta.OnClientEvent:Connect(applyStreamMessage)"""
    new_listeners = "NetRE.StateDelta.OnClientEvent:Connect(applyStreamMessage)"
    src = replace_exact(src, old_listeners, new_listeners, "TicketDeckV4 remove StateSnapshot listener & aliases")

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
        ("-- ServerScriptService/Services/EconomyService.luau", patch_economy, "EconomyService"),
        ("-- ServerScriptService/Services/NetRouter.luau", patch_netrouter, "NetRouter"),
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
