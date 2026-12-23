"""Independent accessory-catalogue verification. Never runs the full place."""
import argparse, hashlib, json, re, subprocess, time
from pathlib import Path
from tempfile import TemporaryDirectory

D=Path(__file__).resolve().parent
P=Path.home()/'ROBLOX/Project Knowledge/20 Proposals'
S1=P/'Ticket Deck - Settings S1/Ticket Deck v4 - Settings S1.rbxlx'
B=P/'Ticket Deck - Accessory Catalogue A1/Backups/Ticket Deck - Before Accessory Catalogue A1.rbxlx'
B_SHA='f608a6d58be5be4c41b01a9aa7441cbbd540ca52944d0de8dc52fb3fa3b759c5'
BIN=(Path.home()/'.local/bin/rbx-headless').resolve()
BIN_SHA='6df6188b15e269656d604f0889f57cdd155c52dd3ad795702a5453837d1175c5'
MARK=b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'
sha=lambda b:hashlib.sha256(b).hexdigest()

def split(blob):
    i=blob.index(b'<![CDATA[',blob.index(MARK))+9
    j=blob.index(b']]>',i)
    return blob[:i],blob[i:j],blob[j:]

def section(s,a,b):
    i=s.index(a);j=s.index(b,i+len(a))
    return s[i:j]+'\n'

def read(p): return (D/p).read_text()+'\n'

def run(src, test, mutation='', check=None, count=None):
    stamp=time.monotonic()
    with TemporaryDirectory(dir=D) as p:
        p=Path(p); home=p/'home'; tmp=p/'temp'; home.mkdir();tmp.mkdir()
        env={'PATH':'/usr/bin:/bin','HOME':str(home),'TMPDIR':str(tmp)}
        if check is not None:
            case=p/'Compile Only.rbxlx';case.write_bytes(check)
            assert sha(case.read_bytes())==sha(check)
            flags=['--check','--project',str(case),'--heap-mib','256']
        else:
            case=p/(test+'.luau');case.write_text(src)
            flags=['--empty','--strict','--fail-on-warn','--heap-mib','64',
                   '--seed','325','--repeat','1' if mutation else '2',str(case)]
        cmd=[str(BIN),'--json','--jobs','2','--timeout','20',*flags]
        job=subprocess.run(cmd,cwd=p,env=env,capture_output=True,text=True,timeout=50)
    assert job.stdout, (test, job.returncode, job.stderr)
    report=json.loads(job.stdout)
    result={"name":test,"fixture_sha256":sha(src.encode()) if src else sha(check),"budget":cmd[1:],
            "wall_ms":round((time.monotonic()-stamp)*1000,1),"exit":job.returncode,
            "report":report,"stderr":job.stderr}
    print(test,job.returncode,job.stdout[:1000],job.stderr[:900],flush=True)
    if mutation:
        assert job.returncode==1 and report['failed']==1 and mutation in report['results'][0]['log'], (test, mutation, job.stdout)
    elif check is not None:
        assert job.returncode==0 and report['passed']==1 and report['failed']==0, test
        comp=re.search(r'Compiled (\d+) scripts',report['results'][0]['log'])
        assert comp and int(comp[1])>=45, (test,job.stdout)
        if count is not None: assert int(comp[1])==count, (test,job.stdout)
    else:
        assert job.returncode==0 and report['passed']==2 and report['failed']==0, (test, job.stdout)
        assert all('PASS:' in n['log'] for n in report['results']), (test, job.stdout)
    return result

def same_section(a,b,start,end): return section(a,start,end)==section(b,start,end)

def static_check(candidate_blob, base_blob):
    old_l,old_client,old_r=split(base_blob)
    l,client,r=split(candidate_blob)
    s=client.decode()
    old=old_client.decode()
    assert client!=old_client, 'candidate lacks A1'
    # Anchors are assertions of unchanged scope. Additional changes need review and an explicit explanation, not an ignored mismatch.
    same={
      'shop_model':same_section(s,old,'local ShopModel=(function()','local ShopArt=(function()'),
      'settings_predicate':same_section(s,old,'function Settings:shouldAutoSell','return table.freeze(Settings)'),
      'rebirth_commit':same_section(s,old,'local function commitRebirth(offer)','-- Inline small, saving-safe ticket artwork.'),
    }
    for op in ('DataStoreService','HttpService','InsertService','PromptPurchase','PromptProductPurchase','MarketplaceService','LoadAssetAsync','GetProductInfoAsync'):
        old_count=len(re.findall(r'\b'+op+r'\b',old))
        new_count=len(re.findall(r'\b'+op+r'\b',s))
        assert new_count <= old_count, ('new IO/runtime service token',op,old_count,new_count)
    for uri in set(re.findall(r'(?:rbxassetid://|rbxthumb://)[^"\'\s]+',s)) - set(re.findall(r'(?:rbxassetid://|rbxthumb://)[^"\'\s]+',old)):
        raise AssertionError(('new runtime remote content URL',uri))
    return s,old,dict(unchanged_xml_except_target_client=l==old_l and r==old_r,untouched_contracts=same,
                 client_sha256=sha(client),cases_qty_present='local Qty=(function()' in s,settings_present='Settings S1 adapter.' in s)

def write(out,name): (D/(name+'.json')).write_text(json.dumps(out,indent=2)+'\n')

def main():
    p=argparse.ArgumentParser()
    p.add_argument('candidate',type=Path)
    p.add_argument('--expect-sha')
    p.add_argument('--script-count',type=int)
    p.add_argument('--name',default='accessory-a1-regression')
    p.add_argument('--model',type=Path)
    p.add_argument('--full',action='store_true')
    a=p.parse_args()
    assert sha(BIN.read_bytes())==BIN_SHA
    base=B.read_bytes()
    assert sha(base)==B_SHA and not S1.samefile(B) and S1.read_bytes()==base
    cand=a.candidate.read_bytes()
    assert a.expect_sha is None or sha(cand)==a.expect_sha, 'candidate hash changed'
    s,old,details=static_check(cand,base)
    out=dict(candidate_sha256=sha(cand),sha_backup=B_SHA,backup_distinct_inode=True,rbx_headless_sha256=BIN_SHA,
             static=details,tests=[run('', 'place-compile',check=cand,count=a.script_count)])
    write(out,a.name)
    if a.full:
        import runpy
        integrated=runpy.run_path(str(D/'suites.py'))['integrated']
        for result in integrated(a,s,old):
            out['tests'].append(result);write(out,a.name)

if __name__=='__main__': main()

