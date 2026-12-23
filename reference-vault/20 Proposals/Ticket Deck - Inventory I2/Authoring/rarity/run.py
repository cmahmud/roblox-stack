from pathlib import Path
import subprocess, json, hashlib
D=Path(__file__).resolve().parent
mod=(D/'RarityBackdrop.luau').read_text()
results={}
for mode in ['plate','fallback','control']:
    code='local mode="'+mode+'"\n'+(D/'stub.luau').read_text()+'\nlocal RarityBackdrop=(function()\n'+mod+'\nend)()\n'+(D/'spec.luau').read_text()
    (D/'checks.luau').write_text(code)
    p=subprocess.run([str(Path.home()/'.local/bin/rbx-headless'),'--empty','--jobs','1','--timeout','15','--heap-mib','64','--json',str(D/'checks.luau')],cwd=D,env=dict(HOME=str(D),TMPDIR=str(D),PATH='/usr/bin:/bin'),text=True,capture_output=True,timeout=25)
    print(mode,p.returncode,p.stdout[:4200],p.stderr[:2200])
    out=json.loads(p.stdout)
    results[mode]=out
    if mode=='control':
        assert p.returncode!=0 and 'negative control' in p.stdout
    else:
        assert p.returncode==0 and out['passed']==1
(D/'Rarity QA.json').write_text(json.dumps(dict(sha256=hashlib.sha256(mod.encode()).hexdigest(),modes=results),indent=2))
