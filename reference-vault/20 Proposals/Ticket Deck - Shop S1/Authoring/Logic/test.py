"""Local pure-Luau Shop S1 tests. Run with python3 -B test.py next to the two .luau files."""
from pathlib import Path
import hashlib, json, os, subprocess, tempfile
folder = Path(__file__).resolve().parent
model = (folder/'ShopModel.luau').read_text()
fixture = (folder/'ShopModel.spec.luau').read_text()
assert all(x not in model+fixture for x in ['game:', 'require(', 'loadstring', 'MarketplaceService', 'DataStoreService', 'HttpService', 'FireServer','InvokeServer'])
exe = Path.home()/'.local/bin/rbx-headless'
assert exe.exists()
summary = {'model_sha256':hashlib.sha256(model.encode()).hexdigest(),'spec_sha256':hashlib.sha256(fixture.encode()).hexdigest(),'tests':[]}
def run(prefix,source,expect_error=None):
    script = 'local ShopModel = (function()\n'+source+'\nend)()\n'+fixture
    with tempfile.TemporaryDirectory(dir=folder) as temp:
        case=Path(temp)/'IsolatedShop.luau'
        case.write_text(script)
        cmd=[str(exe),'--empty','--jobs','1','--timeout','20','--heap-mib','96','--json',str(case)]
        result=subprocess.run(cmd,cwd=temp,capture_output=True,text=True,timeout=30,env=dict(HOME=temp,TMPDIR=temp,PATH='/usr/bin:/bin'))
        if not result.stdout: raise RuntimeError(result.stderr)
        obj=json.loads(result.stdout)
        test=obj['results'][0]
        if expect_error:
            assert expect_error in str(test) and obj['passed']==0,(prefix,test)
            print('REJECTED',prefix,expect_error,flush=True)
        else:
            assert obj['passed']==1 and not result.returncode and 'PASS Shop S1' in test['log'],test
            print('ACCEPTED',prefix,test['log'],flush=True)
        summary['tests'].append({'name':prefix,'expected_failure':expect_error,'source_sha256':hashlib.sha256(script.encode()).hexdigest(),'passed':obj['passed'],'failed':obj.get('failed'),'log':test.get('log','').replace(temp,'<fixture>'),'error':(test.get('error') or '').replace(temp,'<fixture>')[:300]})
run('current S1',model)
for label,old,replacement,expect in [
    ('overpriced pass','price=1499','price=1599','catalog mismatch skip'),
    ('missing VIP gate','product.requires and not self:owns(product.requires)','false','requires_vip status'),
    ('restart instead of extend','math.max(self.expiresAt,now)+p.seconds','now+p.seconds','extend at commit not quote'),
    ('shared receipt identity bypass','if not receipt or receipt~=self.pending then','if not receipt then','stale status'),
    ('repeated code rewards','if self.used[code] then','if false then','used status'),
]:
    assert old in model
    run(label,model.replace(old,replacement),expect)
(folder/'Shop S1 - model checks.json').write_text(json.dumps(summary,indent=2)+'\n')
print(summary['model_sha256'])
