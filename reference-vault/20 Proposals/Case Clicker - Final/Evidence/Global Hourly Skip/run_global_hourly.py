from pathlib import Path
import shutil,subprocess,re,sys
D=Path('/private/tmp/cc-skip-hourly-global');T=D/'tests';H=Path.home()/'.local/bin'
P=Path('/private/tmp/cc-skip-hourly-p1lr')
shutil.copytree(P/'tests',T,dirs_exist_ok=True)
shutil.copy2(D/'place_sources.luau',T/'place_sources.luau')
(T/'owner_entry_test.luau').unlink(missing_ok=True)
s=(P/'owner_entry_test.luau').read_text()
s=s.replace('SKIP_TIMED_OWNER_PILOT = true','SKIP_TIMED_OWNER_PILOT = false').replace('SKIP_TIMED_OFFER_APPROVED = false','SKIP_TIMED_OFFER_APPROVED = true')
s=s.replace('local function test(gameId,placeId,studio,entitled)','local function test(gameId,placeId,studio,entitled,guest)')
s=s.replace('local ownerId,sku=876031042,3749185044','local ownerId,sku=(guest and 7553 or 876031042),3749185044')
s=s.replace('local account={UserId=ownerId,Name="p1lr"}','local account={UserId=ownerId,Name=guest and "ordinaryCollector" or "p1lr"}')
s=s.replace('return {ArePaidRandomItemsRestricted=policy}','return {ArePaidRandomItemsRestricted=pl==visitor or policy}')
s=s.replace('GetPolicyInfoForPlayerAsync=function()','GetPolicyInfoForPlayerAsync=function(_,pl)')
s=s.replace('assert(not adapter.status(visitor).timed.enabled and not adapter.status(visitor).timed.priceId and not query(visitor).ok,"visitor must not see or reach owner checkout")','assert(adapter.status(visitor).timed.enabled and not adapter.status(visitor).timed.eligible,"restricted buyer must never obtain checkout eligibility")')
s=s.replace('assert(not buy(visitor,Loot.skipOddsVersion(0),50).ok and checkCount==0)','local seen=query(visitor);assert(seen.ok and not buy(visitor,seen.oddsVersion,50).ok and checkCount==0,"restricted visitor cannot prompt after seeing odds")')
s=s.replace('test(10791834547,119592737653995,false,false)\ntest(10791834547,119592737653995,false,true)','test(10791834547,119592737653995,false,false)\ntest(10791834547,119592737653995,false,false,true)\ntest(10791834547,119592737653995,false,true)')
a=s.index('local mutated,n=setup:gsub(')
b=s.index('print(',a)
s=s[:a]+'''local mutated,n=setup:gsub("local SKIP_TIMED_OWNER_PILOT = false","local SKIP_TIMED_OWNER_PILOT = true",1)
assert(n==1);run=assemble(mutated)
assert(not pcall(test,10791834547,119592737653995,false,false,true),"incorrectly retaining the owner pilot flag must fail ordinary-player checkout")
'''+s[b:]
s=s.replace('PASS exact p1lr-only live-mode RemoteFunctions','PASS exact global hourly live-mode RemoteFunctions (eligible owner and regular player; denied restricted visitor)')
(T/'global_entry_test.luau').write_text(s)
for name in ('host_safe_test','timed_skip_test'):
    p=T/(name+'.luau')
    p.write_text(p.read_text().replace('SKIP_TIMED_OFFER_APPROVED = false','SKIP_TIMED_OFFER_APPROVED = true'))
def run(args,name,check=True):
    with (D/name).open('w') as f:r=subprocess.run(args,cwd=D,stdout=f,stderr=subprocess.STDOUT).returncode
    if check and r:
        lines=(D/name).read_text().splitlines()
        for i,v in enumerate(lines):
            if v.startswith('FAIL '): print('\n'.join(lines[i:i+33]))
        print('\n'.join(lines[-3:]));sys.exit(name+' failed')
run([H/'rbx-headless','-p',D/'Classic Case RNG - Global Hourly Skip.rbxlx','--check'],'place-check.log')
run([H/'rbx-headless','--empty','--jobs','2',*sorted(T.glob('*test.luau'))],'headless.log')
sets=[]
for side in ('base','new'):
    name='lsp-'+side+'.log'
    run([H/'luau-lsp','analyze',D/('lsp-'+side+'.luau')],name,False)
    text=(D/name).read_text();assert 'SyntaxError:' not in text
    sets.append(set(re.findall(r"Unknown global '([^']+)'",text)))
assert not sets[1]-sets[0],sets[1]-sets[0]
print((D/'place-check.log').read_text().strip());print((D/'headless.log').read_text().splitlines()[-1]);print('No new unknown globals; no syntax errors.')
