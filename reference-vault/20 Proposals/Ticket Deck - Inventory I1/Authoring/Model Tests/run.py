from pathlib import Path
import hashlib,json,subprocess
d=Path(__file__).resolve().parent
model=(d.parent/'InventoryModel.luau').read_bytes()
test=b'local InventoryModel=(function()\n'+model+b'\nend)()\n'+(d/'spec.luau').read_bytes()
(d/'test.luau').write_bytes(test)
proc=subprocess.run([str(Path.home()/'.local/bin/rbx-headless'),'--empty','--jobs','1','--timeout','15','--heap-mib','64','--json',str(d/'test.luau')],cwd=d,env=dict(HOME=str(d),TMPDIR=str(d),PATH='/usr/bin:/bin'),text=True,capture_output=True,timeout=25)
print(proc.stdout,proc.stderr)
out=dict(sha256=hashlib.sha256(model).hexdigest(),result=json.loads(proc.stdout))
(d/'evidence.json').write_text(json.dumps(out,indent=2))
assert not proc.returncode and out['result']['passed']==1
print(out['sha256'])
