#!/usr/bin/env python3
"""Offline CDATA-only patcher: Case Clicker Final v1.9.2 -> v1.9.3 (boot fix).

Fixes (P0 found in Studio v1.9.1 test):
  - TicketDeckV4 line 7 aliases `RS = game:GetService("RunService")`, while lines
    592 and 595 mistakenly called `RS:WaitForChild("Shared")` and
    `RS:WaitForChild(NetProtocol.REMOTES_FOLDER)` instead of ReplicatedStorage.
    Client yielded forever; no UI ever rendered.

Also includes a static lint gate asserting that across ALL scripts in the place,
no RunService-aliased variable calls WaitForChild/FindFirstChild/GetChildren/
GetDescendants (or any container lookup) on RunService.
"""
import argparse
import hashlib
import os
import re
import xml.etree.ElementTree as ET

ROOT = "~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final"
BACKUP_PATH = os.path.join(ROOT, "Backups", "Final v1.9.2 - verified before boot fix.rbxlx")
EXPECTED_BACKUP_SHA = "92fb688bf7648cad7095abfc745915e676b0d74b6993795ca104094e03d0e18a"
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
    """Fail if any RunService-aliased variable calls WaitForChild/FindFirstChild."""
    root = ET.fromstring(xml_text)
    alias_re = re.compile(r'local\s+([A-Za-z_][A-Za-z0-9_]*)\s*=\s*game:GetService\(\s*["\']RunService["\']\s*\)')
    bad_methods = r'(?:WaitForChild|FindFirstChild|FindFirstChildWhichIsA|FindFirstChildOfClass|GetChildren|GetDescendants)'
    violations = []

    def walk(node, path_parts):
        cls = node.attrib.get("class")
        props = node.find("Properties")
        name = ""
        src = ""
        if props is not None:
            n_el = props.find("./string[@name='Name']")
            if n_el is not None:
                name = n_el.text or ""
            s_el = props.find("./ProtectedString[@name='Source']")
            if s_el is not None:
                src = s_el.text or ""
        cur = path_parts + ([name] if name and cls != "DataModel" else [])
        if cls in ("ModuleScript", "Script", "LocalScript"):
            lines = src.splitlines()
            aliases = set()
            for line in lines:
                m = alias_re.search(line)
                if m:
                    aliases.add(m.group(1))
            for alias in sorted(aliases):
                pat = re.compile(rf'\b{re.escape(alias)}\s*:\s*{bad_methods}\s*\(')
                for lineno, line in enumerate(lines, 1):
                    if pat.search(line):
                        violations.append(f"{'/'.join(cur)}:{lineno}: {line.strip()}")
        for child in node.findall("Item"):
            walk(child, cur)

    walk(root, [])
    return violations


def patch_ticket_deck_v4(src):
    old = (
        'local NetShared = RS:WaitForChild("Shared")\n'
        'local NetProtocol = require(NetShared:WaitForChild("Protocol"))\n'
        'local CaseDisplayCatalog = require(NetShared:WaitForChild("CaseDisplayCatalog"))\n'
        'local RemotesFolder = RS:WaitForChild(NetProtocol.REMOTES_FOLDER)'
    )
    new = (
        'local RepS = game:GetService("ReplicatedStorage")\n'
        'local NetShared = RepS:WaitForChild("Shared")\n'
        'local NetProtocol = require(NetShared:WaitForChild("Protocol"))\n'
        'local CaseDisplayCatalog = require(NetShared:WaitForChild("CaseDisplayCatalog"))\n'
        'local RemotesFolder = RepS:WaitForChild(NetProtocol.REMOTES_FOLDER)'
    )
    return replace_once(src, old, new, "TicketDeckV4.net_boot_replicated_storage")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", default=CANONICAL_PATH, help="Output rbxlx path")
    parser.add_argument("--sources", default=PLACE_SOURCES_PATH, help="Output place_sources.luau path")
    parser.add_argument("--check-only", action="store_true", help="Only run lint gate on --out")
    args = parser.parse_args()

    if args.check_only:
        with open(args.out, "r", encoding="utf-8") as f:
            xml_text = f.read()
        violations = lint_no_runservice_child_lookup(xml_text)
        assert not violations, "RunService child-lookup lint FAILED:\n  " + "\n  ".join(violations)
        print(f"Lint PASS: 0 RunService child-lookup violations in {args.out}")
        return

    assert os.path.isfile(BACKUP_PATH), f"Backup missing: {BACKUP_PATH}"
    backup_sha = sha256_file(BACKUP_PATH)
    assert backup_sha == EXPECTED_BACKUP_SHA, f"Backup SHA mismatch: {backup_sha}"
    print(f"Verified backup SHA: {backup_sha}")

    with open(BACKUP_PATH, "r", encoding="utf-8") as f:
        xml_text = f.read()

    # Fail control on v1.9.2 backup
    pre_violations = lint_no_runservice_child_lookup(xml_text)
    assert len(pre_violations) == 2, f"Expected 2 pre-fix violations in v1.9.2, got {len(pre_violations)}: {pre_violations}"
    print(f"Pre-fix lint control OK: detected {len(pre_violations)} RunService WaitForChild violations")

    xml_text, td_old, td_new = replace_script_cdata(
        xml_text, "TicketDeckV4", patch_ticket_deck_v4, "TicketDeckV4"
    )
    print(f"Patched CDATA: TicketDeckV4 ({td_old} -> {td_new} bytes)")

    post_violations = lint_no_runservice_child_lookup(xml_text)
    assert not post_violations, "Post-fix RunService child-lookup lint FAILED:\n  " + "\n  ".join(post_violations)
    print("Post-fix lint PASS: 0 RunService child-lookup violations across all scripts")

    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    with open(args.out, "w", encoding="utf-8") as f:
        f.write(xml_text)

    out_sha = sha256_file(args.out)
    print(f"Wrote {args.out} ({len(xml_text)} bytes, SHA {out_sha})")

    n_src = extract_sources(args.out, args.sources)
    print(f"Extracted {n_src} module sources -> {args.sources}")


if __name__ == "__main__":
    main()
