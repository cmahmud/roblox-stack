from pathlib import Path
import shutil,subprocess,re,sys
D=Path('/private/tmp/cc-skip-hourly-p1lr');T=D/'tests';H=Path.home()/'.local/bin'
shutil.copytree('/private/tmp/cc-skip-hourly-checkout/Candidate/tests',T,dirs_exist_ok=True)
shutil.copy2(D/'place_sources.luau',T/'place_sources.luau')
shutil.copy2(D/'owner_entry_test.luau',T/'owner_entry_test.luau')
for name in ('host_safe_test','timed_skip_test','hourly_wire_test','v235_admin_test'):
    p=T/(name+'.luau');s=p.read_text()
    if name=='host_safe_test':
        a='local function svc(v) return {enabled=false,status=function() return table.clone(v) end} end'
        b='local function svc(v) local instance={enabled=false};instance.status=function() local t=table.clone(v);t.enabled=instance.enabled;return t end;return instance end'
        assert a in s;s=s.replace(a,b)
    elif name=='timed_skip_test':
        s=s.replace("'if not selected.enabled'","'if not selected.offerFor(pl)'")
    elif name=='hourly_wire_test':
        s=s.replace('local function wire()','permanent.offerFor=function()return permanent.enabled end\ntimed.offerFor=function(p)return p==pl and timed.enabled end\nlocal function wire()')
    else:
        a='if name=="MarketplaceService" then\n                return {'
        b='if name=="MarketplaceService" then\n                return {\n                    PromptProductPurchaseFinished=makeSignal(),'
        assert a in s;s=s.replace(a,b)
        # This regression runs the owner administration path rather than the hourly
        # buy prompt. Missing Marketplace quote is correct for this fixture.
    p.write_text(s)
def run(args,name,check=True):
    with (D/name).open('w') as f:r=subprocess.run(args,cwd=D,stdout=f,stderr=subprocess.STDOUT).returncode
    if check and r:
        lines=(D/name).read_text().splitlines()
        for i,v in enumerate(lines):
            if v.startswith('FAIL '): print('\n'.join(lines[i:i+33]))
        print('\n'.join(lines[-3:]));sys.exit(name+' failed')
run([H/'rbx-headless','-p',D/'Classic Case RNG - Hourly p1lr Pilot.rbxlx','--check'],'place-check.log')
run([H/'rbx-headless','--empty','--jobs','2',*sorted(T.glob('*test.luau'))],'headless.log')
sets=[]
for side in ('base','new'):
    name='lsp-'+side+'.log'
    run([H/'luau-lsp','analyze',D/('lsp-'+side+'.luau')],name,False)
    text=(D/name).read_text();assert 'SyntaxError:' not in text
    sets.append(set(re.findall(r"Unknown global '([^']+)'",text)))
assert not sets[1]-sets[0],sets[1]-sets[0]
print((D/'place-check.log').read_text().strip());print((D/'headless.log').read_text().splitlines()[-1]);print('No new unknown globals; no syntax errors.')
