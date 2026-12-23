#!/opt/homebrew/bin/python3
"""Pack/unpack verification on real bytes + adapter tests using service doubles.
The local simulator does NOT verify pixels displayed inside Roblox Studio.
"""
import json, subprocess, tempfile, sys, random, re
from pathlib import Path
import build_atlas as pack
ROOT=pack.ROOT
def fixture(folder):
    stream=bytearray()
    rng=random.Random(137)
    for _ in pack.ALL: stream+=rng.randbytes(4*132*132)
    (folder/"fixture.rgba").write_bytes(stream)
    (folder/"tiles.json").write_text(json.dumps(dict(keys=pack.ALL,path="fixture.rgba",width=132,height=132)))
    pack.build(folder,folder)
def run(folder,srcdir):
    src=(folder/"ShopArt.luau").read_text()
    qa=json.loads((folder/"atlas.json").read_text())
    W,H=qa["dimensions"]
    items=pack.unpack(srcdir)
    assert list(items)==pack.ALL and pack.verify(src,W,H,items)==16
    assert pack.sha(src.encode())==qa["module_sha256"]
    rejected=[]
    def bad(label,fn):
        try: fn()
        except (ValueError,KeyError,TypeError,RuntimeError): rejected.append(label)
        else: raise AssertionError("missed "+label)
    bad("digest",lambda:pack.verify(src.replace(qa["rgba_sha256"],"0"*64),W,H,items))
    bad("sprite order",lambda:pack.verify(src.replace("skip={","wrong={"),W,H,items))
    bad("off atlas",lambda:pack.verify(src.replace("skip={4,","skip={1025,"),W,H,items))
    bad("duplicate",lambda:pack.pack({**items,'vip':items['skip']}))
    w,h,b=items['skip']
    bad("blank",lambda:pack.pack({**items,'skip':(w,h,bytes(len(b)))}))
    chk=(ROOT/"ShopArt.spec.luau").read_text()
    args=dict(W=W,H=H,BYTES=W*H*4,KEYS=",".join(json.dumps(k) for k in items),
        B64=(qa['zstd_bytes']+2)//3*4,SOURCE=src)
    for k,v in args.items(): chk=chk.replace("__"+k+"__",str(v))
    exe=Path.home()/".local/bin/rbx-headless"
    with tempfile.TemporaryDirectory(dir=folder) as d:
        path=Path(d)/"Art.luau"
        path.write_text(chk)
        cmd=[str(exe),"--empty","--jobs","1","--timeout","15","--heap-mib","96","--json",str(path)]
        p=subprocess.run(cmd,cwd=d,env=dict(HOME=d,TMPDIR=d,PATH="/usr/bin:/bin"),capture_output=True,text=True,timeout=25)
        if not p.stdout: raise RuntimeError(p.stderr[-1500:])
        report=json.loads(p.stdout)
        log=report['results'][0]['log']
        if p.returncode or report["passed"]!=1 or "PASS runtime adapter " not in log:
            raise RuntimeError(str(report)[-2400:])
        qa={"checks":re.search(r'PASS runtime adapter \d+ checks',log)[0],"verified_icons":len(items),
            "module_sha256":qa["module_sha256"],"runtime_doubles":True,
            "readback_scope":"Real per-sprite byte roundtrip in packager; adapter unit test has stubbed Roblox APIs. Verify actual Studio runtime independently.",
            "rejected_invalid_variants":rejected}
        (folder/"atlas-qa.json").write_text(json.dumps(qa,indent=2)+'\n')
        print(json.dumps(qa,indent=2))
if __name__=="__main__":
    if "--fixture" in sys.argv:
        with tempfile.TemporaryDirectory(dir=ROOT) as d:
            d=Path(d);fixture(d);run(d,d)
    else: run(ROOT,ROOT/"input")
