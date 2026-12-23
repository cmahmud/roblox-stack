#!/usr/bin/env python3
"""Create a detached v2.2.1 from the byte-verified v2.2 backup."""
from pathlib import Path
import argparse,difflib,hashlib,json,re,zlib
import build_rc5_v21 as base
import build_v22_release_pass as v22

OLD_SHA="e4eeebccfe83dae23dfdd24dd8a4b5c9452910afd91a2b2c8e0627a6ca183163"
KEY="ServerScriptService/Config/PassConfig"
old='id = 2132254734,\n\t\t\tonSale = false,\n\t\t\tprice = 1499,'
new=old.replace("1499","650")

def build(source,out):
    raw=source.read_bytes()
    assert hashlib.sha256(raw).hexdigest()==OLD_SHA
    assert out.resolve().is_relative_to(Path("/private/tmp"))
    out.mkdir(parents=True,exist_ok=True)
    xml,old_src,new_src=base.replace_script_cdata(raw.decode(),"PassConfig",lambda x:base.replace_once(x,old,new,"Skip Animation price"),KEY)
    data=xml.encode()
    assert data.count(new.encode())==1 and data.replace(new.encode(),old.encode())==raw
    scripts=v22.manifest(xml)
    p=scripts[KEY][0]
    assert len(scripts)==90 and p.count("onSale = false")==4 and "onSale = true" not in p
    assert re.findall(r"\[(\d+)\]\s*=\s*table.freeze",p)==["10791243107"]
    assert re.findall(r"\bid\s*=\s*(\d+)",p)==["2132254734","2129926683","2130628928","2130766771"]
    v22.lint(xml,scripts,scripts)  # exact authorized PassConfig delta was independently asserted above
    place=out/"Case Clicker - Final v2.2.1.rbxlx";place.write_bytes(data)
    (out/"v2.2-to-v2.2.1-skip-price.diff").write_text("".join(difflib.unified_diff(old_src.splitlines(True),new_src.splitlines(True),fromfile="a/"+KEY,tofile="b/"+KEY)))
    assert base.extract_sources(place,out/"place_sources.luau")==90
    (out/"v2.2.1-offline-source-crc32.json").write_text(json.dumps({k:{"length":len(s.encode()),"crc32":f"{zlib.crc32(s.encode()):08x}"} for k,(s,*_) in sorted(scripts.items())},indent=2)+"\n")
    print(hashlib.sha256(data).hexdigest())
if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("--source",type=Path,required=True)
    ap.add_argument("--out",type=Path,required=True)
    a=ap.parse_args()
    build(a.source,a.out)
