#!/usr/bin/env python3
"""Offline CDATA-only patcher: Case Clicker Final v2.0.2 -> v2.0.3 (portrait label fit).

Fixes Studio Test v2.0 Bug #1:
  * Portrait TileActions "Can't wear" overflows its 48x48 button because
    TicketDeckV4 key() set `sign.TextScaled=true;sign.TextWrapped=false`.
    In Roblox Engine, setting TextWrapped=false resets TextScaled=false, so
    UITextSizeConstraint (MinTextSize=8, MaxTextSize=fs) had no effect.
  * Fix: set `sign.TextWrapped=true;sign.TextScaled=true` so the label wraps
    and scales within the existing UITextSizeConstraint.
"""
import argparse
import difflib
import hashlib
import os
import re
import xml.etree.ElementTree as ET

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v2.0.2 - verified before label fix.rbxlx")
EXPECTED_BACKUP_SHA = "4651651d9846807b0caeeba79f97e0ff263453d6fb1e5ca839806fc3fa220754"
CANONICAL_PATH = os.path.join(ROOT, "Studio Test Build", "Case Clicker - Final.rbxlx")
PLACE_SOURCES_PATH = os.path.join(ROOT, "Evidence", "place_sources.luau")
DIFF_PATH = os.path.join(ROOT, "Evidence", "v2.0.2-to-v2.0.3-label fit.diff")

OLD_SNIPPET = "sign.TextScaled=true;sign.TextWrapped=false"
NEW_SNIPPET = "sign.TextWrapped=true;sign.TextScaled=true"


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def get_script_source(xml_text, script_name):
    root = ET.fromstring(xml_text)
    matches = []
    for item in root.iter("Item"):
        props = item.find("Properties")
        if props is None:
            continue
        name_el = props.find("./string[@name='Name']")
        src_el = props.find("./ProtectedString[@name='Source']")
        if name_el is not None and name_el.text == script_name and src_el is not None:
            matches.append(src_el.text or "")
    assert len(matches) == 1, f"get_script_source({script_name}): found {len(matches)}"
    return matches[0]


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
    return updated, old_src, new_src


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
        while f"]{eq}]" in src or f"[{eq}[" in src:
            eq += "="
        lines.append(f'\t["{path}"] = [{eq}[')
        lines.append(src)
        lines.append(f"]{eq}],")
    lines.append("}")
    with open(out_path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    return len(entries)


def lint_no_runservice_child_lookup(xml_text):
    hits = []
    root = ET.fromstring(xml_text)
    for item in root.iter("Item"):
        props = item.find("Properties")
        if props is None:
            continue
        name_el = props.find("./string[@name='Name']")
        src_el = props.find("./ProtectedString[@name='Source']")
        if name_el is None or src_el is None:
            continue
        src = src_el.text or ""
        if re.search(r"RunService\s*:\s*(?:WaitForChild|FindFirstChild)\s*\(", src):
            hits.append(name_el.text)
    return hits


def lint_label_font_keys(xml_text):
    hits = []
    td = get_script_source(xml_text, "TicketDeckV4")
    for m in re.finditer(r'\blabel\s*\([^)]*,\s*"([A-Za-z0-9_]+)"\s*\)', td):
        key = m.group(1)
        if key not in ("bold", "medium", "regular", "mono", "black", "heavy", "semibold"):
            hits.append(key)
    return hits


def patch_ticket_deck(src):
    count = src.count(OLD_SNIPPET)
    assert count == 1, f"Expected exactly 1 occurrence of {OLD_SNIPPET!r}, found {count}"
    return src.replace(OLD_SNIPPET, NEW_SNIPPET, 1)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lint-only", action="store_true")
    args = ap.parse_args()

    if args.lint_only:
        xml_text = open(CANONICAL_PATH, "r", encoding="utf-8").read()
        assert not lint_no_runservice_child_lookup(xml_text)
        assert not lint_label_font_keys(xml_text)
        td = get_script_source(xml_text, "TicketDeckV4")
        assert "CCLocalEarnedSwordpack" not in td
        assert OLD_SNIPPET not in td
        assert td.count(NEW_SNIPPET) == 1
        eq_src = get_script_source(xml_text, "EquipService")
        assert "_appliedIds" not in eq_src
        print("Lint OK: v2.0.3 portrait label fit")
        return

    assert os.path.exists(BACKUP_PATH), f"Backup missing: {BACKUP_PATH}"
    backup_sha = sha256_file(BACKUP_PATH)
    assert backup_sha == EXPECTED_BACKUP_SHA, f"Backup SHA mismatch: {backup_sha}"
    print(f"Verified backup SHA: {backup_sha}")

    xml_text = open(BACKUP_PATH, "r", encoding="utf-8").read()
    xml_text, old_src, new_src = replace_script_cdata(xml_text, "TicketDeckV4", patch_ticket_deck, "TicketDeckV4")
    print(f"Patched CDATA: TicketDeckV4 ({len(old_src)} -> {len(new_src)} bytes)")

    post_rs = lint_no_runservice_child_lookup(xml_text)
    assert not post_rs, f"RunService violations: {post_rs}"
    post_font = lint_label_font_keys(xml_text)
    assert not post_font, f"Font key violations: {post_font}"
    td_src = get_script_source(xml_text, "TicketDeckV4")
    assert "CCLocalEarnedSwordpack" not in td_src
    assert OLD_SNIPPET not in td_src
    assert td_src.count(NEW_SNIPPET) == 1
    eq_src = get_script_source(xml_text, "EquipService")
    assert "_appliedIds" not in eq_src
    print("Post-fix lint OK: 0 RunService child lookups, 0 invalid font keys, 0 CCLocalEarnedSwordpack, 0 _appliedIds, sign.TextWrapped=true;sign.TextScaled=true verified")

    ET.fromstring(xml_text)
    tmp_path = CANONICAL_PATH + ".tmp"
    with open(tmp_path, "w", encoding="utf-8") as f:
        f.write(xml_text)
    os.replace(tmp_path, CANONICAL_PATH)

    diff_lines = list(difflib.unified_diff(
        old_src.splitlines(True),
        new_src.splitlines(True),
        fromfile="a/StarterPlayer/StarterPlayerScripts/TicketDeckV4.luau (v2.0.2)",
        tofile="b/StarterPlayer/StarterPlayerScripts/TicketDeckV4.luau (v2.0.3)",
        n=4,
    ))
    with open(DIFF_PATH, "w", encoding="utf-8") as f:
        f.writelines(diff_lines)
    print(f"Wrote diff: {DIFF_PATH} ({len(diff_lines)} lines)")

    new_sha = sha256_file(CANONICAL_PATH)
    n_scripts = extract_sources(CANONICAL_PATH, PLACE_SOURCES_PATH)
    print(f"Wrote canonical v2.0.3 SHA: {new_sha}")
    print(f"Extracted {n_scripts} scripts to {PLACE_SOURCES_PATH}")


if __name__ == "__main__":
    main()
