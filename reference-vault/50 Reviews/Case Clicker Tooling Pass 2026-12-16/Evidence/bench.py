import datetime,hashlib,json,os,pathlib,re,statistics,subprocess,time
from xml.sax.saxutils import escape
D=pathlib.Path.cwd()
H=pathlib.Path.home()
exe=H/'.local/opt/rbx-headless/0.6.1-dfb54f1/rbx-headless'
source=H/'ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Upgrades U1/Backups/Ticket Deck - Before Tooling Pass.rbxlx'
place=D/'Fixture.rbxlx'
environment={ 'PATH':'/usr/bin:/bin', 'HOME':str(D/'empty-home'),'TMPDIR':str(D/'tmp'), 'LC_ALL':'C'}
for k in ('tmp','empty-home','evidence'): (D/k).mkdir(exist_ok=True)
def items(cls,name,body='',props='',ref='n'):
 return f'<Item class="{cls}" referent="{ref}"><Properties><string name="Name">{name}</string>{props}</Properties>{body}</Item>'
def script(cls,name,code,ref):
 return items(cls,name,props='<ProtectedString name="Source">'+escape(code)+'</ProtectedString><bool name="Disabled">false</bool>',ref=ref)
server="""
local Rep = game:GetService('ReplicatedStorage')
local rf = Instance.new('RemoteFunction')
rf.Name = 'SampleQuote'
rf.OnServerInvoke = function(player, qty)
    assert(qty >= 1 and qty <= 3)
    return player.UserId * 100 + qty * 7
end
rf.Parent=Rep
"""
client="""
local p=game:GetService('Players').LocalPlayer
local q=game:GetService('ReplicatedStorage'):WaitForChild('SampleQuote'):InvokeServer(3)
assert(q==p.UserId*100+21,'per-client mock quote mismatch')
print('CLIENT_QUOTE_OK',p.UserId,q)
"""
xml='<roblox version="4">'+items('ReplicatedStorage','ReplicatedStorage',ref='rs')+items('ServerScriptService','ServerScriptService',script('Script','ServerFixture',server,'sscript'),ref='ss')+items('StarterPlayer','StarterPlayer',items('StarterPlayerScripts','StarterPlayerScripts',script('LocalScript','ClientFixture',client,'cscript'),ref='sps'),ref='sp')+'</roblox>'
place.write_text(xml)
test=D/'regression.luau'
test.write_text("""
local players=game:GetService('Players'):GetPlayers()
assert(#players==2,'run with exactly two simulated clients')
local q=game:GetService('ReplicatedStorage'):FindFirstChild('SampleQuote')
assert(q and q:IsA('RemoteFunction'),'server startup must create fixture remote')
local totals={}; local balance=10000
for i=1,500000 do
    local prize=(i*17)%41
    local price=(i*7)%53
    if balance>=price then balance+=prize-price end
    assert(balance>=0,'mock balance must never become negative')
    totals[prize]=(totals[prize] or 0)+1
end
local n=0;for _,v in pairs(totals) do n+=v end
assert(n==500000 and totals[0]==12195,'ledger fixture count mismatch')
print('LEDGER_OK',balance)
""".strip()+'\n')
neg=D/'negative.luau';neg.write_text("assert(#game:GetService('Players'):GetPlayers()==3,'EXPECTED_NEGATIVE_TWO_NOT_THREE')\n")
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def run(tag,args,returncode):
 t=time.perf_counter()
 p=subprocess.run(['/usr/bin/time','-l',str(exe),*args],cwd=D,env=environment,capture_output=True,text=True,timeout=60)
 wall=round((time.perf_counter()-t)*1000,1)
 (D/'evidence'/f'{tag}.stdout.json').write_text(p.stdout)
 (D/'evidence'/f'{tag}.time.txt').write_text(p.stderr)
 assert p.returncode==returncode,(tag,p.returncode,p.stderr[-1300:],p.stdout[-1300:])
 info=json.loads(p.stdout)
 mm=re.search(r'(\d+)\s+maximum resident set size',p.stderr)
 return dict(tag=tag,cmd=args,wall_ms=wall,max_rss_bytes=int(mm[1]) if mm else None,passed=info.get('passed'),failed=info.get('failed'),details=info)
u=D/'U1-compile-only.rbxlx'
if not u.exists():u.write_bytes(source.read_bytes())
assert sha(u)==sha(source)=='9f54b0ae934f9930338178499ffe256ad819c5710dd36c4a4e9df33355f8104b'
checks=[]
checks.append(run('u1-compile',['-p',str(u),'--check','--json'],0))
base=['-p',str(place),'--play','--strict','--players','2','--timeout','15','--json','--seed','117']
checks.append(run('direct-play',[*base,str(test)],0))
assert 'CLIENT_QUOTE_OK' in str(checks[-1]['details']) and 'LEDGER_OK' in str(checks[-1]['details']),str(checks[-1])[-3000:]
checks.append(run('negative',[*base,str(neg)],1))
assert 'EXPECTED_NEGATIVE_TWO_NOT_THREE' in str(checks[-1]['details'])
for rep in range(5):
 for jobs in ([1,2,4] if rep%2==0 else [4,2,1]):
  r=run(f'run-{rep+1}-jobs-{jobs}',[*base,'--repeat','8','--jobs',str(jobs),str(test)],0)
  assert r['passed']==8
  checks.append(r)
report={'recorded_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'fixture_sha':sha(place),'script_sha':sha(test),'u1_sha':sha(u),'exe_sha':sha(exe),
'limits':'New CLI process per sample, warmed filesystem, parent/child max RSS per Darwin time(1), not aggregate parallel RAM. Studio GUI not run for these tests; times not comparable with editor startup.',
'measurements':[dict({k:v for k,v in t.items() if k!='details'},log=t['details'].get('results',[{}])[0].get('log','')[:380]) for t in checks],
'medians_ms':{str(j):statistics.median(t['wall_ms'] for t in checks if t['tag'].endswith('jobs-'+str(j))) for j in (1,2,4)}}
(D/'evidence'/'benchmark.json').write_text(json.dumps(report,indent=2)+'\n')
print('Direct U1 compile, synthetic two-client Play, expected failure, 120 parallel tests passed'); print(report['medians_ms'])
