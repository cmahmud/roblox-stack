"""Detached, deterministic Rebirth tests using pinned rbx-headless."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
from tempfile import TemporaryDirectory
import time
import zipfile

H = Path(__file__).resolve().parent
PIN = '6df6188b15e269656d604f0889f57cdd155c52dd3ad795702a5453837d1175c5'
U3_SHA = 'e245a8e907613820cd80413ff272f46070b6f56f4af3cc65045611423b2c4220'
C = b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'
sha = lambda b: hashlib.sha256(b).hexdigest()

def exhibit(path):
    if path.suffix.lower()=='.zip':
        with zipfile.ZipFile(path) as zp:
            zz = [n for n in zp.namelist() if n.endswith('.rbxlx')]
            assert len(zz)==1
            return zp.read(zz[0])
    return path.read_bytes()

def split(xml):
    i=xml.index(b'<![CDATA[',xml.index(C))+9
    j=xml.index(b']]>',i)
    return xml[:i],xml[i:j],xml[j:]

def sec(s, begin, end):
    i=s.index(begin)
    j=s.index(end,i+len(begin))
    return s[i:j]

def run_one(name, src, args, negative=None):
    H.mkdir(mode=0o700, parents=True, exist_ok=True)
    with TemporaryDirectory(dir=H) as td:
        root=Path(td); home=root/'home'; temp=root/'temp'
        home.mkdir();temp.mkdir()
        env={'PATH':'/usr/bin:/bin','HOME':str(home),'TMPDIR':str(temp)}
        test=root/(name+'.luau')
        test.write_text(src)
        exe=(Path.home()/'.local/bin/rbx-headless').resolve()
        assert sha(exe.read_bytes())==PIN
        argv=[str(exe),'--empty','--strict','--fail-on-warn','--heap-mib','64',
              '--jobs','2','--seed','117','--repeat','1' if negative else '2','--timeout','15','--json',str(test)]
        t=time.monotonic()
        p=subprocess.run(argv,cwd=root,env=env,timeout=45,capture_output=True,text=True)
        dt=round((time.monotonic()-t)*1000,1)
        mode='pinned-rbx-headless-0.6.1'
        report=json.loads(p.stdout)
        result={'runner':mode,'name':name,'wall_ms':dt,'fixture_sha256':sha(src.encode()),
                'generated_sha256':sha(test.read_bytes()),
                'exit':p.returncode,'stdout':p.stdout,'stderr':p.stderr,'negative':negative,'report':report}
        print(name,result['exit'],result['stdout'][:850],result['stderr'][:600])
        if negative:
            assert p.returncode!=0 and negative in p.stdout+p.stderr
        else:
            assert p.returncode==0 and 'PASS' in p.stdout
            if report:assert report['passed']==2 and report['failed']==0
        return result

def oracle_rows():
    import random
    R=random.Random(3413)
    B=1_000_000_000
    M=2**53-1
    cases=[
        (0,0,0,0),(1,0,0,0),(B-1,0,0,0),(B-1,1,0,0),(B-1,2,0,0),
        (B,0,0,0),(B+1,0,0,0),(0,B-1,0,0),(0,B,0,0),(0,B+1,0,0),
        (1_500_000_000,0,0,0),(1_500_000_000,0,1,500_000_000),
        (B+1,0,0,B-1),(B+1,0,11,B-1),(B,0,0,B-1),(B,0,1_000_000,1),
        (B-1,0,1_000_000,999_999_999),(M,M,0,0),(M,M,42,123_456_789),(M,M-1,2,0),
        (M,0,M,0),(M,1,M-19_000_000,0),(0,M,0,999_999_999),
        (M-1,53,8289,7),(B*9_007_199-1,0,0,0),(B*9_007_199,0,0,0),(B*9_007_199+1,0,0,0),
        (B,0,M,0),(B-1,0,M,0),(B,B-1,M-1,1)
    ]
    def exact_tix(w, f):
        return str(w) + ('.'+str(f).zfill(9).rstrip('0') if f else '')
    def render(fields):
        return '{'+','.join('true' if e is True else 'false' if e is False else repr(e).replace("'",'"') if isinstance(e,str) else str(int(e)) for e in fields)+'},'
    for ix in range(1024):
        cap=R.choice([B,B+100,10*B,M,M])
        x,y=R.randrange(cap),R.randrange(cap)
        if ix%7 == 0: x=R.choice([M-2,M-1,M,B-1,B,B+1])
        if ix%25 == 0: y=R.choice([0,1,2,M,M-R.randrange(10)])
        w=R.randrange(2**16) if ix%11 else M-R.randrange(30000)
        f=R.randrange(B)
        cases.append((x,y,w,f))
    cases += [(10**80 + B-1,1,5,20), (10**80-1,10**80-1,5,B-1), (10**100-1,155,3,140),
        (M+1,M+1,M,0), (2**80+123456,2**70+1,M-22,11),
        (int('123456789123456789123456789123456789'),int('100000000000000000000000000000001'),41,16)]
    for ix in range(64):
        digits=R.randrange(17,119)
        cases.append((R.randrange(10**digits), R.randrange(10**digits), R.randrange(M), R.randrange(B)))
    rep = lambda n: str(n) if n>M else n
    lines=["local vectors={"]
    for x,y,w,f in cases:
        wealth=x+y
        q,r=divmod(wealth,B)
        bonus,frac=divmod(f+r,B)
        nxt=w+q+bonus
        observed=0 if wealth<B else nxt-w
        if wealth<B: nxt,frac=w,f
        lines.append(render((rep(x),rep(y),rep(w),f,wealth>=B,max(B-wealth,0),rep(q),r,rep(nxt),frac,str(wealth),exact_tix(w,f),exact_tix(nxt,frac),rep(observed))))
    lines.append("}")
    lines.append("local products={")
    for ix in range(90):
        a,b=[R.randrange(10**R.randrange(1,50)) for _ in range(2)]
        lines.append(render((rep(a),rep(b),rep(a*b),rep(a+b))))
    lines.append("}")
    return "\n".join(lines)+"\n"

def compile_case(xml):
    exe=(Path.home()/'.local/bin/rbx-headless').resolve()
    assert sha(exe.read_bytes())==PIN
    with TemporaryDirectory(dir=H) as td:
        root=Path(td); home=root/'home'; temp=root/'temp'
        home.mkdir();temp.mkdir()
        env={'PATH':'/usr/bin:/bin','HOME':str(home),'TMPDIR':str(temp)}
        place=root/'Rebirth R1 - compile only.rbxlx'
        place.write_bytes(xml)
        assert sha(place.read_bytes())==sha(xml)
        argv=[str(exe),'--check','--project',str(place),'--heap-mib','256','--timeout','15','--jobs','2','--json']
        p=subprocess.run(argv,cwd=root,env=env,timeout=45,capture_output=True,text=True)
        report=json.loads(p.stdout)
        print('compile',p.returncode,report)
        assert p.returncode==0 and report['failed']==0 and report['passed']==1
        assert 'Compiled 45 scripts' in report['results'][0]['log']
        return report

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--model',type=Path)
    ap.add_argument('--candidate',type=Path)
    ap.add_argument('--baseline',type=Path)
    ap.add_argument('--compile',action='store_true')
    args=ap.parse_args()
    summary={}
    source=None
    if args.candidate:
        xml=exhibit(args.candidate)
        a,source,b=split(xml)
        if args.baseline:
            prev=exhibit(args.baseline)
            assert sha(prev)==U3_SHA
            prev_a,prev_lua,prev_b=split(prev)
            assert a==prev_a and b==prev_b,"unexpected changes outside the single UI script"
            assert source != prev_lua
        summary['place_sha256']=sha(xml)
        summary['client_sha256']=sha(source)
        summary['xml_unchanged_except_ui_script']=bool(args.baseline)
    src=args.model.read_text() if args.model else sec(source.decode(),'rebirth.arith=(function()\n','\nend)()').split('\n',1)[1].rstrip()+'\n'
    vectors=oracle_rows()
    tests=(H/'quote.mluau').read_text()
    tests='local Model=(function()\n'+src+'\nend)()\n'+vectors+tests
    summary['model_sha256']=sha(src.encode())
    if args.compile and args.candidate:
        summary['compile'] = compile_case(xml)
    summary['results']=[run_one('quote',tests,args)]
    # Deliberately lower the threshold in isolated wrapper; the boundary assertion must detect it.
    bad='local OriginalQuote=Model.quote\nModel={quote=function(c,r,...)\nlocal q,e=OriginalQuote(c,r,...)\nif q and c==999999999 and r==0 then q=table.clone(q);q.eligible=true end\nreturn q,e end,exactTix=Model.exactTix}\n'
    summary['results'].append(run_one('bad-eligibility',tests.replace('local vectors=',bad+'local vectors=',1),args,'eligibility'))
    extra='local OriginalQuote = Model.quote\nModel={quote=function(c,r,w,f)\nlocal q,e=OriginalQuote(c,r,w,f)\nif q and c==1500000000 and w==1 and f==500000000 then q=table.clone(q);q.nextWhole=2 end\nreturn q,e end,exactTix=Model.exactTix}\n'
    summary['results'].append(run_one('bad-remainder-carry',tests.replace('local vectors=',extra+'local vectors=',1),args,'new whole'))
    if source and (H/'inventory.mluau').exists():
        s=source.decode()
        inv=sec(s,'local InventoryModel=(function()','\nend)()\nlocal function mountMockCases')+'\nend)()\n'
        assert 'return InventoryModel' in inv
        assert 'rebirth.arith' in inv
        combined='local RebirthModel=(function()\n'+src+'\nend)()\nlocal rebirth={arith=RebirthModel}\n'+inv+(H/'inventory.mluau').read_text()
        summary['results'].append(run_one('inventory-rebirth',combined,args))
        badlock=combined.replace('if row.locked then\n            lockedStacks+=1','if false then\n            lockedStacks+=1',1)
        assert badlock != combined
        summary['results'].append(run_one('bad-locked-eligible',badlock,args,'eligible exact unlocked RAP'))
        if (H/'transaction.mluau').exists():
            up=sec(s,'local Model=(function()','\nlocal UpgradesArt=')
            sho=sec(s,'local ShopModel=(function()','\nlocal ShopArt=(function()')
            tix=sec(s,'local function setWholeTix','local function updateBalance')
            fmt=sec(s,'local function compact(v)','local function setWholeTix')
            assert 'setWholeTix(v)' in s
            io=sec(s,'upgrade.model=Model.new({','local up=mountUpgrades')
            wir=sec(s,'local function snapshotRebirth()','-- Inline small, saving-safe ticket artwork.')
            if args.baseline:
                ref=prev_lua.decode()
                assert sho==sec(ref,'local ShopModel=(function()','\nlocal ShopArt=(function()')
                summary['unchanged_shop_model']=True
            setup=(H/'txn-mock.mluau').read_text()
            fixture='local RebirthModel=(function()\n'+src+'\nend)()\n'+setup+inv+sho+up+fmt+tix+'\ndata=InventoryModel.new()\n'+io+wir+(H/'transaction.mluau').read_text()
            summary['results'].append(run_one('transaction',fixture,args))
    if source and (H/'view.mluau').exists():
        full=source.decode()
        end='\n-- Original timed chord' if '\n-- Original timed chord' in full else '\nmountRebirth({'
        view=sec(full,'local function mountRebirth(cx)',end)
        fixture=(H/'view.mluau').read_text().replace('#VIEW_SOURCE#',view)
        summary['results'].append(run_one('view-transitions',fixture,args))
    (H/'rebirth-regression.json').write_text(json.dumps(summary,indent=2)+'\n')

if __name__=='__main__':
    main()

