#!/usr/bin/env python3
"""Offline CDATA-only patcher: Case Clicker Final v1.9.3 -> v1.9.4 (Studio fixes).

Fixes verified live in Roblox Studio Play Solo:
  1. P0: TicketDeckV4:11131 & :11137 passed invalid font key "ui" to label(...);
     fonts table defines only {body, bold, head, number} -> Font nil crash before
     StateDelta bind. Changed to "body" (toast text) and "bold" (Retry button).
  2. P1: TicketDeckV4 applyStreamMessage returned early on isSnapshot before
     checking msg.notice (and stopSnapshotRetryLoop clears ReconnectToast).
     Moved the msg.notice check right after stopSnapshotRetryLoop() in the
     snapshot branch so the Studio saving-off notice displays on boot.
  3. P1: InventoryModel:applyServerRow replaced self.rows[id] with a new table
     and inv.rebirthChanged never called paint(false), causing Lock/Sell
     TileActions to stay stale or drop after SetLock. Updated applyServerRow
     to mutate existing row tables in place and added `if inv.active then
     paint(false) end` to inv.rebirthChanged.

Static lint gates:
  - No RunService-aliased variable calls WaitForChild/FindFirstChild/etc.
  - Every literal 4th argument to label(parent, name, value, fontKey, ...)
    must exist in TicketDeckV4's `fonts` table.
"""
import argparse
import hashlib
import os
import re
import xml.etree.ElementTree as ET

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v1.9.3 - verified before studio fixes.rbxlx")
EXPECTED_BACKUP_SHA = "b9a25f3f3f4c55fa051aa8039a592b5624d7084e60a5921a62461fa3d8bf018a"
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
            stripped = line.lstrip()
            if stripped.startswith("--"):
                continue
            for m in call_re.finditer(line):
                violations.append((name_el.text, lineno, m.group(0), line.strip()))
    return violations


def lint_label_font_keys(xml_text):
    """Fail if any literal font key passed to label() is absent from `fonts`."""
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


def patch_ticket_deck_v4(src):
    # 1. P0: invalid font keys "ui" -> "body" / "bold"
    src = replace_once(
        src,
        'local rcText=label(reconnectBanner,"Text","Reconnecting...", "ui", 13, white, Enum.TextXAlignment.Left)',
        'local rcText=label(reconnectBanner,"Text","Reconnecting...", "body", 13, white, Enum.TextXAlignment.Left)',
        "TicketDeckV4:11131 font key",
    )
    src = replace_once(
        src,
        'local rbLbl=label(rcRetry,"Label","Retry","ui",12,white,Enum.TextXAlignment.Center)',
        'local rbLbl=label(rcRetry,"Label","Retry","bold",12,white,Enum.TextXAlignment.Center)',
        "TicketDeckV4:11137 font key",
    )

    # 2. P1: show Studio saving-off notice inside snapshot branch AFTER stopSnapshotRetryLoop()
    src = replace_once(
        src,
        '''\tif isSnapshot then
\t\tmsg._wasInitial=wasInitial
\t\tstopSnapshotRetryLoop()
\t\tapplySnapshotBody(msg)
\t\tif type(msg.ack)=="table" then
\t\t\thandleStreamAck(msg.ack)
\t\tend
\t\tresolvePendingOnSnapshot(msg)
\t\treleaseAllLocks()
\t\treturn
\tend''',
        '''\tif isSnapshot then
\t\tmsg._wasInitial=wasInitial
\t\tstopSnapshotRetryLoop()
\t\tapplySnapshotBody(msg)
\t\tif type(msg.notice)=="string" and msg.notice~="" and reconnectUiHook and not sf:GetAttribute("SavingNoticeShown") then
\t\t\tsf:SetAttribute("SavingNoticeShown",true)
\t\t\treconnectUiHook(true,false,msg.notice)
\t\t\ttask.delay(8,function()
\t\t\t\tif reconnectUiHook and not resyncLocked then reconnectUiHook(false,false,"") end
\t\t\tend)
\t\tend
\t\tif type(msg.ack)=="table" then
\t\t\thandleStreamAck(msg.ack)
\t\tend
\t\tresolvePendingOnSnapshot(msg)
\t\treleaseAllLocks()
\t\treturn
\tend''',
        "TicketDeckV4 snapshot msg.notice",
    )

    # 2b. Remove duplicate delta-branch msg.notice block (notice is sent in snapshot)
    src = replace_once(
        src,
        '''\tif type(msg.notice)=="string" and msg.notice~="" and reconnectUiHook and not sf:GetAttribute("SavingNoticeShown") then
\t\tsf:SetAttribute("SavingNoticeShown",true)
\t\treconnectUiHook(true,false,msg.notice)
\t\ttask.delay(8,function()
\t\t\tif reconnectUiHook and not resyncLocked then reconnectUiHook(false,false,"") end
\t\tend)
\tend
\tif type(msg.ack)=="table" then
\t\thandleStreamAck(msg.ack)
\tend
end

NetRE.StateDelta.OnClientEvent:Connect(applyStreamMessage)''',
        '''\tif type(msg.ack)=="table" then
\t\thandleStreamAck(msg.ack)
\tend
end

NetRE.StateDelta.OnClientEvent:Connect(applyStreamMessage)''',
        "TicketDeckV4 remove duplicate delta msg.notice",
    )

    # 3a. P1: applyServerRow mutates existing row table in place so tile.row stays equal to data:get(id)
    src = replace_once(
        src,
        '''    self.rows[id]={
        id=id,
        catalogueId=entry.id,
        officialCopy=entry,
        name=entry.name,
        art=entry.art,
        rarity=entry.rarity,
        value=entry.unitValue,
        quantity=qty,
        locked=raw.locked==true,
        equipped=raw.equipped==true,
        recent=tonumber(raw.recent) or 0,
        search=entry.name:lower(),
    }''',
        '''    local existing=self.rows[id]
    if existing then
        existing.catalogueId=entry.id
        existing.officialCopy=entry
        existing.name=entry.name
        existing.art=entry.art
        existing.rarity=entry.rarity
        existing.value=entry.unitValue
        existing.quantity=qty
        existing.locked=raw.locked==true
        existing.equipped=raw.equipped==true
        existing.recent=tonumber(raw.recent) or 0
        existing.search=entry.name:lower()
    else
        self.rows[id]={
            id=id,
            catalogueId=entry.id,
            officialCopy=entry,
            name=entry.name,
            art=entry.art,
            rarity=entry.rarity,
            value=entry.unitValue,
            quantity=qty,
            locked=raw.locked==true,
            equipped=raw.equipped==true,
            recent=tonumber(raw.recent) or 0,
            search=entry.name:lower(),
        }
    end''',
        "TicketDeckV4 applyServerRow in-place",
    )

    # 3b. P1: inv.rebirthChanged repaints active Inventory view on server delta
    src = replace_once(
        src,
        '''\tinv.rebirthChanged=function()
\t\tpcall(inv.earnedWear.reconcile) -- Local-only visual cleanup cannot interrupt economy.
\t\treport("Rebirth")
\tend''',
        '''\tinv.rebirthChanged=function()
\t\tpcall(inv.earnedWear.reconcile) -- Local-only visual cleanup cannot interrupt economy.
\t\tif inv.active then paint(false) end
\t\treport("Rebirth")
\tend''',
        "TicketDeckV4 inv.rebirthChanged paint",
    )
    return src


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lint-only", action="store_true")
    args = ap.parse_args()

    if args.lint_only:
        with open(CANONICAL_PATH, "r", encoding="utf-8") as f:
            xml_text = f.read()
        v1 = lint_no_runservice_child_lookup(xml_text)
        v2 = lint_label_font_keys(xml_text)
        assert not v1, f"RunService violations: {v1}"
        assert not v2, f"Font key violations: {v2}"
        print("Lint OK: 0 RunService child lookups, 0 invalid label() font keys")
        return

    assert os.path.exists(BACKUP_PATH), f"Backup missing: {BACKUP_PATH}"
    backup_sha = sha256_file(BACKUP_PATH)
    assert backup_sha == EXPECTED_BACKUP_SHA, f"Backup SHA mismatch: {backup_sha}"
    print(f"Verified backup SHA: {backup_sha}")

    with open(BACKUP_PATH, "r", encoding="utf-8") as f:
        xml_text = f.read()

    # Fail control on v1.9.3 backup
    pre_font = lint_label_font_keys(xml_text)
    assert len(pre_font) == 2, f"Expected 2 pre-fix font violations in v1.9.3, got {len(pre_font)}: {pre_font}"
    print(f"Pre-fix lint control OK: detected {len(pre_font)} invalid label() font keys")

    xml_text, td_old, td_new = replace_script_cdata(
        xml_text, "TicketDeckV4", patch_ticket_deck_v4, "TicketDeckV4"
    )
    print(f"Patched CDATA: TicketDeckV4 ({td_old} -> {td_new} bytes)")

    post_rs = lint_no_runservice_child_lookup(xml_text)
    assert not post_rs, f"Post-fix RunService violations: {post_rs}"
    post_font = lint_label_font_keys(xml_text)
    assert not post_font, f"Post-fix font violations: {post_font}"
    print("Post-fix lint OK: 0 RunService child lookups, 0 invalid label() font keys")

    ET.fromstring(xml_text)
    tmp_path = CANONICAL_PATH + ".tmp"
    with open(tmp_path, "w", encoding="utf-8") as f:
        f.write(xml_text)
    os.replace(tmp_path, CANONICAL_PATH)

    new_sha = sha256_file(CANONICAL_PATH)
    n_scripts = extract_sources(CANONICAL_PATH, PLACE_SOURCES_PATH)
    print(f"Wrote canonical v1.9.4 SHA: {new_sha}")
    print(f"Extracted {n_scripts} scripts to {PLACE_SOURCES_PATH}")


if __name__ == "__main__":
    main()
