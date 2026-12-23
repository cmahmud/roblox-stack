"""Detached pure-Luau runner: no Studio, no game, empty data model."""
import hashlib,json,os,pathlib,subprocess
base=pathlib.Path(__file__).resolve().parent
mod=(base/'UpgradesModel.luau').read_text()
tests=(base/'UpgradesModel.spec.luau').read_text()
exe=pathlib.Path.home()/'.local/bin/rbx-headless'
def run(source):
    code='local Model=(function()\n'+source+'\nend)()\n'+tests
    args=[str(exe),'--empty','--plain','--json','--jobs','1','--timeout','10','--eval',code]
    r=subprocess.run(args,cwd=base,env={'PATH':'/usr/bin:/bin','HOME':str(base),'TMPDIR':str(base)},capture_output=True,text=True)
    print(r.returncode, r.stdout[:1500],r.stderr[:400])
    return r.returncode,json.loads(r.stdout)
status,result=run(mod)
assert status==0, result
negative,control=run(mod.replace('title="Multi-Open", currency="Tix"','title="Multi-Open", currency="Case-Bux"'))
assert negative!=0, control
(base/'model-qa.json').write_text(json.dumps({"module_sha256":hashlib.sha256(mod.encode()).hexdigest(),"pure_luau":result,"expected_failure_currency_mutation":control},indent=2)+'\n')
