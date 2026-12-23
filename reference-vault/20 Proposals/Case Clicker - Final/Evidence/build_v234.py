#!/usr/bin/env python3
"""Build v2.3.4 from the byte-verified v2.3.3 candidate backup."""
import argparse
import difflib
import hashlib
import json
from pathlib import Path
import sys
import zlib

BASE = "c80e280d1ba5b772fad233771a32dd7ee647f23ae3e4d68f3e2428b308b1f9b7"
UI = "StarterPlayer/StarterPlayerScripts/TicketDeckV4"
RESET = "\tpanel.BackgroundColor3=night;panel.BackgroundTransparency=1\n"
BATCH = (
    '\tif state=="Reward" and serverLastReceipt and serverLastReceipt.groups then\n'
    '\t\tbatchSummary(w,h);return\n'
    '\tend\n'
)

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
    scripts = old.copy()
    key = "renderStage=function(w,h)\n"
    assert old[UI].count(key + BATCH + RESET) == 1
    scripts[UI] = old[UI].replace(key + BATCH + RESET, key + RESET + BATCH, 1)
    from reward_buttons_patch import apply
    scripts[UI] = apply(scripts[UI])
    result = patch_scripts(xml, before, scripts)
    after = v22.manifest(result)
    assert len(before) == len(after) == 92
    assert {name: row[0] for name, row in after.items()} == scripts
    assert patch_scripts(result, after, old).encode("utf-8") == raw
    v22.lint(result, after, before)
    out.mkdir(parents=True, exist_ok=True)
    place = out / "Case Clicker - v2.3.4 validation candidate.rbxlx"
    place.write_bytes(result.encode("utf-8"))
    assert rc5.extract_sources(place, out / "place_sources.luau") == 92
    (out / "v2.3.3-to-v2.3.4-summary layout.diff").write_text("".join(difflib.unified_diff(
        old[UI].splitlines(True), scripts[UI].splitlines(True), fromfile="a/" + UI, tofile="b/" + UI)))
    for side, src in (("base", old[UI]), ("new", scripts[UI])):
        folder = out / ("lsp-" + side)
        folder.mkdir(exist_ok=True)
        (folder / "TicketDeckV4.luau").write_text(src)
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
