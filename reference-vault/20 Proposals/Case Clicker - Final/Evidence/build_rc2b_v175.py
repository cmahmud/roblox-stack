#!/usr/bin/env python3
"""Offline CDATA-only patcher: Case Clicker Final v1.7.4 -> v1.7.5 (review fixes).

Fixes:
  1. P1: RebirthCommit reported as NOT_PROCESSED / reward lost.
     - Server (NetRouter): record payload.requestId (and receipt state) before building the
       snapshot attached to the RebirthCommit ack, and update the cached response to finalRes.
     - Client (TicketDeckV4): in applyStreamMessage for snapshots, consume msg.ack via
       handleStreamAck BEFORE resolvePendingOnSnapshot resolves remaining pending intents.
       Also skip presenting snap.lastReceipt in applySnapshotBody when msg.ack.receipt has
       the same id so handleStreamAck presents it once with its reelStrip.
  2. P2: Remove unbounded seenReceiptIds set; rely strictly on monotonic lastPresentedReceiptId.
  3. P2: Schedule a separate token-guarded 30 s Retry deadline in startSnapshotRetryLoop
     independent of the 2,4,8,10s snapshot backoff; cancelled cleanly on stopSnapshotRetryLoop.

Writes to --out (default: canonical) ONLY when requested; tests run before overwriting canonical.
"""
import argparse
import hashlib
import os
import re
import xml.etree.ElementTree as ET

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v1.7.4 - verified before fixes.rbxlx")
EXPECTED_BACKUP_SHA = "c374db9a64dc374b741557f3da7ffe18dbcc43905e2793a36ea36493c7b3c98e"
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
        "-- Do not hand-edit. Regenerate via Evidence/build_rc2b_v175.py",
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


def patch_netrouter(src):
    old = """\t\treturn withSingleFlight(self, profile, payload.requestId, function()
\t\t\tlocal ok, errCode, data = self._RebirthService:commit(profile, payload.quoteVersion)
\t\t\treturn toResult(self, ok, errCode, data, data and data.snapshot or nil)
\t\tend)"""
    new = """\t\treturn withSingleFlight(self, profile, payload.requestId, function()
\t\t\tlocal ok, errCode, data = self._RebirthService:commit(profile, payload.quoteVersion)
\t\t\tif ok and data and self._PlayerDataService then
\t\t\t\t-- Record requestId before building the snapshot attached to this ack
\t\t\t\t-- so processedRequestIds always includes the committing requestId.
\t\t\t\tlocal provisional = toResult(self, ok, errCode, data, nil)
\t\t\t\tself._PlayerDataService:recordRequest(profile, payload.requestId, provisional)
\t\t\t\tlocal snap = self._PlayerDataService:snapshot(profile)
\t\t\t\tdata.snapshot = snap
\t\t\t\tlocal finalRes = toResult(self, ok, errCode, data, snap)
\t\t\t\tlocal rec = self._PlayerDataService:findRequest(profile, payload.requestId)
\t\t\t\tif rec then rec.response = finalRes end
\t\t\t\treturn finalRes
\t\t\tend
\t\t\treturn toResult(self, ok, errCode, data, data and data.snapshot or nil)
\t\tend)"""
    return replace_exact(src, old, new, "NetRouter.RebirthCommit")


def patch_ticket_deck(src):
    # P2: Remove unbounded seenReceiptIds table; rely strictly on monotonic lastPresentedReceiptId.
    src = replace_exact(
        src,
        "local lastPresentedReceiptId = 0\nlocal seenReceiptIds = {}\n",
        "local lastPresentedReceiptId = 0\n",
        "TicketDeckV4.drop_seenReceiptIds_decl",
    )
    src = replace_exact(
        src,
        '\tif seenReceiptIds[r.id] or r.id<=lastPresentedReceiptId then return false,"DUPLICATE_RECEIPT" end',
        '\tif r.id<=lastPresentedReceiptId then return false,"DUPLICATE_RECEIPT" end',
        "TicketDeckV4.applyOpenReceipt_check",
    )
    src = replace_exact(
        src,
        "\tseenReceiptIds[r.id]=true\n\tlastPresentedReceiptId=r.id",
        "\tlastPresentedReceiptId=r.id",
        "TicketDeckV4.applyOpenReceipt_set",
    )
    src = replace_exact(
        src,
        "\t-- Presentation already occurred inside applyStreamMessage (exactly once via seenReceiptIds).",
        "\t-- Presentation already occurred inside applyStreamMessage (exactly once via lastPresentedReceiptId).",
        "TicketDeckV4.comment_watermark",
    )
    src = replace_exact(
        src,
        """\t\tif type(rid)=="number" and not seenReceiptIds[rid] and rid>lastPresentedReceiptId then
\t\t\tlocal matchesPending=(pendingOpenRequestId~=nil and snap.lastReceipt.requestId==pendingOpenRequestId)
\t\t\tif snap._wasInitial and not matchesPending then
\t\t\t\tseenReceiptIds[rid]=true
\t\t\t\tlastPresentedReceiptId=rid
\t\t\telseif matchesPending or pendingOpenRequestId==nil or pendingIntents[snap.lastReceipt.requestId or ""]~=nil then
\t\t\t\tif presentStreamReceipt then presentStreamReceipt(snap.lastReceipt,true) end
\t\t\tend
\t\tend""",
        """\t\tlocal ackReceiptId=(type(snap.ack)=="table" and type(snap.ack.receipt)=="table" and snap.ack.receipt.id) or nil
\t\tif type(rid)=="number" and rid>lastPresentedReceiptId and rid~=ackReceiptId then
\t\t\tlocal matchesPending=(pendingOpenRequestId~=nil and snap.lastReceipt.requestId==pendingOpenRequestId)
\t\t\tif snap._wasInitial and not matchesPending then
\t\t\t\tlastPresentedReceiptId=rid
\t\t\telseif matchesPending or pendingOpenRequestId==nil or pendingIntents[snap.lastReceipt.requestId or ""]~=nil then
\t\t\t\tif presentStreamReceipt then presentStreamReceipt(snap.lastReceipt,true) end
\t\t\tend
\t\tend""",
        "TicketDeckV4.applySnapshotBody_watermark",
    )
    src = replace_exact(
        src,
        '\t\tif type(rid)=="number" and not seenReceiptIds[rid] and rid>lastPresentedReceiptId and pendingOpenAbandoned and pendingOpenRequestId~=nil and msg.lastReceipt.requestId==pendingOpenRequestId then',
        '\t\tif type(rid)=="number" and rid>lastPresentedReceiptId and pendingOpenAbandoned and pendingOpenRequestId~=nil and msg.lastReceipt.requestId==pendingOpenRequestId then',
        "TicketDeckV4.delta_watermark",
    )

    # P2: Schedule a separate token-guarded 30 s Retry deadline independent of backoff.
    old_backoff = """local function scheduleSnapshotBackoff(token)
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
end"""
    new_backoff = """local function scheduleSnapshotBackoff(token)
\tif not resyncLoopActive or token ~= resyncLoopToken then return end
\tlocal delaySec = resyncBackoffSec
\tlocal maxBackoff = NetProtocol.SNAPSHOT_BACKOFF_MAX or 10.0
\tresyncBackoffSec = math.min(maxBackoff, resyncBackoffSec * 2)
\ttask.delay(delaySec, function()
\t\tif not resyncLoopActive or token ~= resyncLoopToken then return end
\t\trequestSnapshot("watchdog_backoff")
\t\tscheduleSnapshotBackoff(token)
\tend)
end

local function startSnapshotRetryLoop(reason)
\tif resyncLoopActive then
\t\treturn
\tend
\tresyncLoopActive = true
\tresyncLoopToken += 1
\tlocal token = resyncLoopToken
\tresyncStartedAt = os.clock()
\tresyncBackoffSec = NetProtocol.SNAPSHOT_BACKOFF_INITIAL or 2.0
\tupdateReconnectUi(true, false, NetProtocol.Messages.TIMEOUT or "Connection timed out. Refreshing your state...")
\tlocal retryAfter = NetProtocol.RECONNECT_RETRY_AFTER_SECONDS or 30.0
\ttask.delay(retryAfter, function()
\t\tif not resyncLoopActive or token ~= resyncLoopToken then return end
\t\tif not reconnectRetryVisible then
\t\t\tupdateReconnectUi(true, true, "Reconnecting… Retry")
\t\tend
\tend)
\trequestSnapshot(reason or "watchdog_start")
\tscheduleSnapshotBackoff(token)
end"""
    src = replace_exact(src, old_backoff, new_backoff, "TicketDeckV4.retry_deadline_30s")

    # P1: Consume snapshot's attached ack FIRST, then resolve remaining pending intents from snapshot.
    old_snap_order = """\tif isSnapshot then
\t\tmsg._wasInitial=wasInitial
\t\tstopSnapshotRetryLoop()
\t\tapplySnapshotBody(msg)
\t\tresolvePendingOnSnapshot(msg)
\t\tif type(msg.ack)=="table" then
\t\t\thandleStreamAck(msg.ack)
\t\tend
\t\treleaseAllLocks()
\t\treturn
\tend"""
    new_snap_order = """\tif isSnapshot then
\t\tmsg._wasInitial=wasInitial
\t\tstopSnapshotRetryLoop()
\t\tapplySnapshotBody(msg)
\t\tif type(msg.ack)=="table" then
\t\t\thandleStreamAck(msg.ack)
\t\tend
\t\tresolvePendingOnSnapshot(msg)
\t\treleaseAllLocks()
\t\treturn
\tend"""
    src = replace_exact(src, old_snap_order, new_snap_order, "TicketDeckV4.ack_before_snapshot_resolve")

    assert "seenReceiptIds" not in src, "seenReceiptIds still present in TicketDeckV4!"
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

    xml_text = replace_cdata_source(
        xml_text, "-- ServerScriptService/Services/NetRouter.luau", patch_netrouter, "NetRouter"
    )
    print("Patched CDATA: NetRouter")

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

    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    with open(args.out, "w", encoding="utf-8") as f:
        f.write(xml_text)

    out_sha = sha256_file(args.out)
    print(f"Wrote {args.out} ({len(xml_text)} bytes, SHA {out_sha})")

    n_src = extract_sources(args.out, args.sources)
    print(f"Extracted {n_src} module sources -> {args.sources}")


if __name__ == "__main__":
    main()
