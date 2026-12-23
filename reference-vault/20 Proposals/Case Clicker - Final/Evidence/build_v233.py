#!/usr/bin/env python3
"""Build a detached, reproducible Case Clicker v2.3.3 from the verified v2.3.2 rollback."""
import argparse, difflib, hashlib, importlib.util, json, re, sys, zlib
from pathlib import Path

BASE="f5b2f28368f54dd80698be8791a50a46cab52140a4c8bd3a43454b83dcc260c0"
PROTOCOL="ReplicatedStorage/Shared/Protocol"
PASSES="ServerScriptService/Config/PassConfig"

def sha(raw):
    return hashlib.sha256(raw).hexdigest()

def load(p):
    name="_v233_"+p.stem
    spec=importlib.util.spec_from_file_location(name,p)
    m=importlib.util.module_from_spec(spec)
    sys.modules[name]=m
    sys.path.insert(0,str(p.parent))
    try:
        spec.loader.exec_module(m)
    finally:
        sys.path.pop(0)
    return m

def textdiff(before,after,keys):
    return "".join(line for k in keys for line in difflib.unified_diff(
        before[k][0].splitlines(True),after[k][0].splitlines(True),
        fromfile="a/"+k,tofile="b/"+k))

def build(base,out,evidence,patch):
    out=out.resolve()
    assert out.is_relative_to(Path("/private/tmp")),out
    sys.path.insert(0,str(evidence))
    import build_v22_release_pass as v22
    import build_rc5_v21 as rc5
    from build_v23 import patch_scripts
    raw=base.read_bytes()
    assert sha(raw)==BASE,"Wrong source; must use the verified v2.3.2 candidate, not v2.2.1"
    original=raw.decode("utf-8")
    before=v22.manifest(original)
    old={x:v[0] for x,v in before.items()}
    s=old.copy()
    patch_log=[]
    for p in patch:
        prev=s.copy()
        s=load(p.resolve()).apply(s)
        assert set(s)==set(old),p
        changed=sorted(x for x in s if s[x]!=prev[x])
        assert changed,p
        patch_log.append({"patch":p.name,"changed":changed})
    ui = "StarterPlayer/StarterPlayerScripts/TicketDeckV4"
    assert s[ui] != old[ui], "Shop client unchanged"
    assert all(s[k] == old[k] for k in old if "/RewardPools/" in k or k.endswith("/CaseConfig") or k.endswith("/LootRng")), "Unexpected reward probability or exclusions change"
    assert s[PASSES]==old[PASSES]
    assert re.findall(r"Protocol\.DailyCaseBux\s*=\s*table\.freeze\(\{([^}]+)\}\)",s[PROTOCOL])==["2500, 3500, 5000, 6500, 8500, 12500, 50000"]
    xml=patch_scripts(original,before,s)
    after=v22.manifest(xml)
    assert len(after)==len(before)==92
    assert {k:v[0] for k,v in after.items()}==s
    assert patch_scripts(xml,after,old).encode("utf-8")==raw,"Non-source change or lossy transformation"
    v22.lint(xml,after,before)
    changes=[k for k in sorted(after) if after[k][0]!=before[k][0]]
    out.mkdir(parents=True,exist_ok=True)
    place=out/"Case Clicker - v2.3.3 validation candidate.rbxlx"
    place.write_bytes(xml.encode())
    assert rc5.extract_sources(place,out/"place_sources.luau")==92
    (out/"v2.3.2-to-v2.3.3-launch prep.diff").write_text(textdiff(before,after,changes))
    (out/"v2.3.3-offline-source-crc32.json").write_text(json.dumps({
        k:{"length":len(s.encode()),"crc32":f"{zlib.crc32(s.encode()):08x}"}
        for k,(s,*_) in sorted(after.items())
    },indent=2)+"\n")
    for side, src in [("lsp-base",before),("lsp-new",after)]:
        dest=out/side
        dest.mkdir(exist_ok=True)
        for k in changes:
            (dest/(k.rsplit("/",1)[-1]+".luau")).write_text(src[k][0])
    meta={"base":BASE,"sha":sha(place.read_bytes()),"scripts":len(after),"changed":changes,"transforms":patch_log}
    (out/"v2.3.3-build.json").write_text(json.dumps(meta,indent=2)+"\n")
    print(json.dumps(meta,indent=2))

if __name__=="__main__":
    ap=argparse.ArgumentParser()
    for key in ("base","out","evidence"):
        ap.add_argument("--"+key,type=Path,required=True)
    ap.add_argument("--patch",type=Path,action="append",required=True,help="Repeat in recorded integration order")
    build(**vars(ap.parse_args()))

