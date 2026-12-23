"""Detached view controller and bounds tests only. Not an input, render or device test."""
from pathlib import Path
import hashlib,json,os,subprocess,tempfile
folder=Path(__file__).resolve().parent
model=(folder.parent/'logic'/'ShopModel.luau').read_text()
view=(folder/'ShopView.luau').read_text()
spec=(folder/'ShopView.spec.luau').read_text()
assert all(b not in view+model+spec for b in ('game:', 'require(', 'loadstring', 'MarketplaceService', 'DataStoreService', 'HttpService', 'FireServer','InvokeServer'))
def run(code):
    source=spec.replace('-- MODEL_HERE',model).replace('-- VIEW_HERE',code)
    with tempfile.TemporaryDirectory(dir=folder) as td:
        p=Path(td)/'CheckShopUI.luau'
        p.write_text(source)
        r=subprocess.run([str(Path.home()/'.local/bin/rbx-headless'),'--empty','--jobs','1','--timeout','20','--heap-mib','144','--json',str(p)],cwd=td,text=True,capture_output=True,timeout=26,env=dict(HOME=td,TMPDIR=td,PATH='/usr/bin:/bin'))
        if not r.stdout: raise RuntimeError(r.stderr)
        out=json.loads(r.stdout.replace(td,'<fixture>'))
        print(out)
        return out
summary={'sha256':hashlib.sha256(view.encode()).hexdigest(),'model_sha256':hashlib.sha256(model.encode()).hexdigest(),'note':'Isolated control/state & logical layout; no claim of rendered Studio or native touch tests.'}
summary['result']=run(view)
assert summary['result']['passed']==1
summary['negative_control']=run(view.replace('ctx.deck.Visible=not view.hide','ctx.deck.Visible=view.hide'))
assert summary['negative_control']['failed']==1 and 'stale dock' in str(summary['negative_control'])
(folder/'Shop S1 - detached view checks.json').write_text(json.dumps(summary,indent=2)+'\n')

