#!/usr/bin/env python3
"""Build v2.3.5 from the byte-verified v2.3.4 candidate backup."""
import argparse
import difflib
import hashlib
import json
from pathlib import Path
import sys
import zlib

BASE = "e8fe9dcc56498a7645e9e5b8778028ec5309c0a32488977734f1551e954e5202"
from apply_admin import apply, HUD, BOOT, ENT, PERKS

def main(base, out, evidence):
    sys.path.insert(0, str(evidence))
    import build_v22_release_pass as v22
    import build_rc5_v21 as rc5
    from build_v23 import patch_scripts
    raw = base.read_bytes()
    assert hashlib.sha256(raw).hexdigest() == BASE, "Unexpected source SHA"
    xml = raw.decode("utf-8")
    before = v22.manifest(xml)
    old = {name: row[0] for name, row in before.items()}
    assert out.resolve().is_relative_to(Path("/private/tmp")),out
    assert "verified before v2.3.5" in base.name
    scripts = apply(old.copy())
    keys = sorted(k for k in scripts if scripts[k]!=old[k])
    assert set(keys)=={HUD,BOOT,ENT,PERKS}
    result = patch_scripts(xml, before, scripts)
    after = v22.manifest(result)
    assert len(before) == len(after) == 92
    assert {name: row[0] for name, row in after.items()} == scripts
    assert patch_scripts(result, after, old).encode("utf-8") == raw
    v22.lint(result, after, before)
    out.mkdir(parents=True, exist_ok=True)
    place = out / "Case Clicker - v2.3.5 validation candidate.rbxlx"
    place.write_bytes(result.encode("utf-8"))
    assert rc5.extract_sources(place, out / "place_sources.luau") == 92
    d = "".join(line for k in keys for line in difflib.unified_diff(
        old[k].splitlines(True), scripts[k].splitlines(True), fromfile="a/" + k, tofile="b/" + k))
    (out / "v2.3.4-to-v2.3.5-private admin.diff").write_text(d)
    for side, side_sources in (("base", old), ("new", scripts)):
        folder = out / ("lsp-" + side)
        folder.mkdir(exist_ok=True)
        for k in keys:
            (folder / (k.split("/")[-1]+".luau")).write_text(side_sources[k])
    (out / "source-crc32.json").write_text(json.dumps({
        name: {"length": len(s.encode()), "crc32": f"{zlib.crc32(s.encode()):08x}"}
        for name, s in sorted(scripts.items())
    }, indent=2) + "\n")
    print("Base:", BASE)
    print("Candidate:", hashlib.sha256(place.read_bytes()).hexdigest())
    print("Changed scripts:", [k for k in scripts if scripts[k] != old[k]])
    print("PASS: lints; exact reverse-patch parity; 92 sources")

if __name__ == "__main__":
    p = argparse.ArgumentParser()
    for key in ("base", "out", "evidence"):
        p.add_argument("--" + key, type=Path, required=True)
    main(**vars(p.parse_args()))
