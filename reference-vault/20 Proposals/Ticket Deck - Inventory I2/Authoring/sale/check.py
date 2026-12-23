from pathlib import Path
import hashlib, sys, os, re, subprocess, json
from sale import apply
root=Path(__file__).resolve().parent
src=(Path.home()/'ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Inventory I1/Authoring/CaseClicker.I1.client.luau').read_text()
assert hashlib.sha256(src.encode()).hexdigest()=='e51d2e3c4e65b8c13de8e38d466f79da2d2c591c4a4876dcc933386b090b7a19'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
base=Path('/tmp/caseclicker-i1/qa')
detached=(base/'I1Desk.luau').read_text()
prefix=detached[:detached.index('local rgb=')]
suffix=detached[detached.index('local function expect(v,msg)'):detached.index('-- Detached GUI/state regression.')]
suffix+=(base/'common.luau').read_text().split('local function hud(p)')[0]+(base/'inventoryshared.luau').read_text()
body=apply(src)
a=body.index('local InventoryModel=(function()')+len('local InventoryModel=(function()')
b=body.index('return InventoryModel\n\nend)()',a)+len('return InventoryModel\n')
model=root.parent/'model'/'InventoryModel.luau'
body=body[:a]+'\n'+model.read_text()+body[b:]
body=body[body.index('local rgb='):body.index('local function billboard(')]+body[body.index('local InventoryModel=(function()'):]
body=body.replace('pg.ScreenOrientation=Enum.ScreenOrientation.Sensor','')
body='local qaData\n'+body.replace('local data=InventoryModel.new()', '''local data=InventoryModel.new(true); qaData=data
  -- Limit the I1 mock renderer to selected fixtures. Model and sale logic intact.
  for k,r in pairs(data.rows) do
    if k~=1 and k~=6 and k~=17 and k~=18 and k~=19 and k~=20 and k~=21 and k~=36 and k~=109 then data.rows[k]=nil end
  end''')
body=body.replace('local stock={C("8DC4FF")','local stock={C("8DC4FF")').replace('C("FFAC6E")}', 'C("FFAC6E"),C("111111")}')
fixture=prefix+body+'\n'+suffix+'\n'+(root/'suite.luau').read_text()
assert not re.search(r"DataStoreService|:FireServer\(|:InvokeServer\(|:PromptPurchase\(|HttpService:RequestAsync|[Hh]ttp[Gg]et\(|loadstring|os.execute|io.open|requestInternal|TeleportService|MarketplaceService|require\([0-9]",fixture)
for control in [False,True]:
    run=root/('negative.luau' if control else 'full.luau')
    run.write_text(fixture.replace('if not confirm and (not row or row.quantity==1)', 'if not confirm') if control else fixture)
    exe=Path.home()/'.local/bin/rbx-headless'
    cp=subprocess.run([str(exe),'--empty','--jobs','1','--timeout','22','--heap-mib','160','--json',str(run)],cwd=root,env=dict(HOME=str(root),TMPDIR=str(root),PATH='/usr/bin:/bin'),capture_output=True,text=True,timeout=38)
    if not cp.stdout: print(cp.stderr[:600]);raise SystemExit(1)
    result=json.loads(cp.stdout)
    q=result['results'][0]
    out={'sale_sha256':sha(root/'sale.py'),'model_sha256':sha(model),'fixture_sha256':sha(run),'negative_control':control,'result':result}
    (root/('negative.json' if control else 'full.json')).write_text(json.dumps(out,ensure_ascii=False,indent=2))
    print(run.name,q.get('log','')[-1000:],q.get('error',''),flush=True)
    if control:
        assert result['failed']==1 and 'off removed picker' in str(q)
    else:
        assert result['passed']==1 and 'PASS' in q['log']
