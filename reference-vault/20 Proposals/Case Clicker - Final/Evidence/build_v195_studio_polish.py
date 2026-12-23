#!/usr/bin/env python3
"""Offline CDATA-only patcher: Case Clicker Final v1.9.4 -> v1.9.5 (Studio polish).

Fixes from Release/Studio Test v1.9.4.md:
  1. Inventory TileActions "No wear" clips in 87x87 tiles on phone portrait ->
     rename to "Can't wear" and apply TextScaled + UITextSizeConstraint (min 8,
     max fs) with 2px side inset in key() non-picture captions.
  2. Retry toast reads "Reconnecting… Retry" duplicating the "Retry" button ->
     toast text "Reconnecting…" + button "Retry".
  3. Phone landscape Cases shows only 2 rows above "Choose quantity" with
     preview collapsed -> keep Cases vertically scrollable with all 7 rows
     reachable (VerticalScrollBarInset=ScrollBar, 6px higher-contrast bar,
     rw=w-8 clearance, and landscape y0=52/60 for extra vertical room).
  4. Tight "Skip animation PASS" (~3px) next to close X in portrait ->
     rightEdge w-51 -> w-58 (10px gap).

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
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v1.9.4 - verified before studio polish.rbxlx")
EXPECTED_BACKUP_SHA = "ec8ab43c00d86e5709d9b37a77f2e48eb28f80eb9702d313319502013a939a7f"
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


def patch_rebirth_service(src):
    src = replace_once(
        src,
        '\t\t_PlayerDataService = d.PlayerDataService,',
        '\t\t_Protocol = d.Protocol,\n\t\t_PlayerDataService = d.PlayerDataService,',
        "RebirthService Protocol dep",
    )
    src = replace_once(
        src,
        '\t-- Reset:  balance -> 0, unlocked inventory, standard upgrades (click/luck/speed/slots),\n\t--         Q3 run state, lastReceipt.\n\tprofile.wallet.balance = 0',
        '\t-- Reset:  balance -> STARTING_CASE_BUX (10,000), unlocked inventory, standard upgrades (click/luck/speed/slots),\n\t--         Q3 run state, lastReceipt.\n\tprofile.wallet.balance = (self._Protocol and self._Protocol.STARTING_CASE_BUX) or 10000',
        "RebirthService reset balance to STARTING_CASE_BUX",
    )
    return src


def patch_bootstrap(src):
    return replace_once(
        src,
        '''local rebirth = RebirthService.new({
\tRebirthArith = RebirthArith,
\tInventoryService = inventory,
\tUpgradeService = upgrades,
\tQ3Credits = Q3Credits,
\tPlayerDataService = playerData,
})''',
        '''local rebirth = RebirthService.new({
\tProtocol = Protocol,
\tRebirthArith = RebirthArith,
\tInventoryService = inventory,
\tUpgradeService = upgrades,
\tQ3Credits = Q3Credits,
\tPlayerDataService = playerData,
})''',
        "Bootstrap RebirthService Protocol dep",
    )


def patch_ticket_deck_v4(src):
    # 1a. TileActions caption sizing: add 2px inset + TextScaled + UITextSizeConstraint
    src = replace_once(
        src,
        '''\t\t\t\tsign=line(b,"Caption",title,1,baseline,w-2,fs+1,fs,accent)
\t\t\t\tsign.TextStrokeColor3=black;sign.TextStrokeTransparency=.59''',
        '''\t\t\t\tsign=line(b,"Caption",title,2,baseline,w-4,fs+1,fs,accent)
\t\t\t\tsign.TextScaled=true;sign.TextWrapped=false
\t\t\t\tlocal capLimit=Instance.new("UITextSizeConstraint")
\t\t\t\tcapLimit.MinTextSize=8;capLimit.MaxTextSize=fs;capLimit.Parent=sign
\t\t\t\tsign.TextStrokeColor3=black;sign.TextStrokeTransparency=.59''',
        "TicketDeckV4 TileActions caption constraint",
    )

    # 1b. Rename "No wear" -> "Can't wear"
    src = replace_once(
        src,
        '(supported and (row.equipped and "Unequip" or "Equip") or "No wear")',
        '(supported and (row.equipped and "Unequip" or "Equip") or "Can\'t wear")',
        "TicketDeckV4 TileActions unavailable label",
    )

    # 2. Retry toast: remove duplicate "Retry" suffix (button already says "Retry")
    src = replace_once(
        src,
        '\t\tif not reconnectRetryVisible then\n\t\t\tupdateReconnectUi(true, true, "Reconnecting… Retry")\n\t\tend',
        '\t\tif not reconnectRetryVisible then\n\t\t\tupdateReconnectUi(true, true, "Reconnecting…")\n\t\tend',
        "TicketDeckV4 retry toast timer",
    )
    src = replace_once(
        src,
        '\tupdateReconnectUi(true, true, "Reconnecting… Retry")',
        '\tupdateReconnectUi(true, true, "Reconnecting…")',
        "TicketDeckV4 retry toast manual",
    )
    src = replace_once(
        src,
        '\t\trcText.Text=text or (showRetry and "Reconnecting… Retry" or "Reconnecting...")',
        '\t\trcText.Text=text or (showRetry and "Reconnecting…" or "Reconnecting...")',
        "TicketDeckV4 retry toast fallback",
    )

    # 3. Phone landscape Cases scrolling + vertical room (no redesign)
    src = replace_once(
        src,
        '\tlocal y0=phone and (h<320 and 65 or 72) or 8',
        '\tlocal y0=phone and (h<320 and 52 or (landscape and 60 or 72)) or 8',
        "TicketDeckV4 registerBounds landscape y0",
    )
    src = replace_once(
        src,
        '''\tf.ScrollingDirection=Enum.ScrollingDirection.Y;f.ScrollBarThickness=4;f.ScrollBarImageColor3=C("728592")
\tf.AutomaticCanvasSize=Enum.AutomaticSize.None;f.Active=true''',
        '''\tf.ScrollingDirection=Enum.ScrollingDirection.Y;f.ScrollBarThickness=6;f.ScrollBarImageColor3=C("4F6372")
\tf.VerticalScrollBarInset=Enum.ScrollBarInset.ScrollBar
\tf.AutomaticCanvasSize=Enum.AutomaticSize.None;f.Active=true''',
        "TicketDeckV4 makeList scrollbar inset and contrast",
    )
    src = replace_once(
        src,
        '\trows.ScrollBarThickness=limit>0 and 5 or 0',
        '\trows.ScrollBarThickness=limit>0 and 6 or 0',
        "TicketDeckV4 snapList scrollbar thickness",
    )
    src = replace_once(
        src,
        '    local rw=w-(count<#names and 7 or 0)',
        '    local rw=w-(count<#names and 8 or 0)',
        "TicketDeckV4 rowsAt scrollbar clearance",
    )

    # 4. Skip animation PASS spacing next to close X (w-51 -> w-58, 3px -> 10px gap)
    src = replace_once(
        src,
        '    local rightEdge=wide and listW-5 or w-51',
        '    local rightEdge=wide and listW-5 or w-58',
        "TicketDeckV4 SkipAnimation gap from CloseCases",
    )

    # 5. Owner decision: Rebirth confirmation copy reflects Case-Bux reset to 10,000
    src = replace_once(
        src,
        '            text(paper,"ResetWealth","Case-Bux & unlocked items",muted,"body",15,pad,sectionY+17,half,17,left)',
        '            text(paper,"ResetWealth","Case-Bux (to 10,000) & unlocked items",muted,"body",15,pad,sectionY+17,half,17,left)',
        "TicketDeckV4 Rebirth ResetWealth copy",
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

    xml_text, rb_old, rb_new = replace_script_cdata(
        xml_text, "RebirthService", patch_rebirth_service, "RebirthService"
    )
    print(f"Patched CDATA: RebirthService ({rb_old} -> {rb_new} bytes)")
    xml_text, bs_old, bs_new = replace_script_cdata(
        xml_text, "Bootstrap", patch_bootstrap, "Bootstrap"
    )
    print(f"Patched CDATA: Bootstrap ({bs_old} -> {bs_new} bytes)")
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
    print(f"Wrote canonical v1.9.5 SHA: {new_sha}")
    print(f"Extracted {n_scripts} scripts to {PLACE_SOURCES_PATH}")


if __name__ == "__main__":
    main()
