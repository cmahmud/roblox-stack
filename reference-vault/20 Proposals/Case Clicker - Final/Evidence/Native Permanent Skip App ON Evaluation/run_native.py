from pathlib import Path
import shutil,subprocess,re,sys
O=Path('/private/tmp/cc-skip-native-off')
D=Path('/private/tmp/cc-skip-native-'+sys.argv[1]);T=D/'tests';H=Path.home()/'.local/bin'
P=Path('/private/tmp/cc-skip-hourly-global')
shutil.copytree(P/'tests',T,dirs_exist_ok=True)
shutil.copy2(D/'place_sources.luau',T/'place_sources.luau')
shutil.copy2(O/'native_entry_test.luau',T/'native_entry_test.luau')
for name in ('host_safe_test','timed_skip_test','hourly_wire_test','global_entry_test','timed_gui_test'):
    p=T/(name+'.luau');s=p.read_text()
    if name=='host_safe_test':
        s=s.replace('timedSkip,skipPolicyProvider,entitlements) ','timedSkip,skipPolicyProvider,entitlements,nativeSkip) ').replace('_effective=function()return allowLegacy end})','_effective=function()return allowLegacy end},{active=false})')
    elif name=='timed_skip_test':
        s=s.replace("'if not selected.offerFor(pl)'","'not selected.offerFor(pl)'")
    elif name=='hourly_wire_test':
        s=s.replace('SKIP_TIMED_PRODUCT_ID,Enum) ','SKIP_TIMED_PRODUCT_ID,Enum,nativeSkip) ').replace('Players,0,expect,chosen)','Players,0,expect,chosen,{active=false,prompts={}})')
    elif name=='global_entry_test':
        s=s.replace('registry,_rf,warn)','registry,_rf,warn,PassConfig)').replace('Loot,registry,rf,function()end)','Loot,registry,rf,function()end,{getPassId=function()return 2129963654 end})')
    else:
        s=s.replace('local prices={[451]=777,[452]=50}','local nativePrompts=0\nlocal prices={[2129963654]=999,[452]=50}')
        s=s.replace('assert(k==Enum.InfoType.Product);quotes+=1','assert(k==(if id==2129963654 then Enum.InfoType.GamePass else Enum.InfoType.Product));quotes+=1')
        s=s.replace('assert(select("#",...)==1 and (...)==50,"client must never send a product ID")',
          'if key=="permanent" then assert(select("#",...)==1 and (...)==999 and version==loot.skipOddsVersion(luck));nativePrompts+=1;return {ok=true} end\n\tassert(select("#",...)==1 and (...)==50,"client must never send a product ID")')
        s=s.replace('owned=false,priceId=451,timed=', 'owned=false,priceId=2129963654,fixedPrice=999,quoteKind="gamePass",timed=')
        s=s.replace('Permanent · 777 R$','Permanent · 999 R$')
        s=s.replace('state.realPasses={skip=true};g:Destroy()','''prices[2129963654]=998;callbacks[h.Unlock]();task.wait(.1)
assert(nativePrompts==0 and h.Unlock.Text=="Permanent · unavailable")
prices[2129963654]=999;g:Destroy();g,h=paint()
callbacks[h.Unlock]();task.wait(.1);assert(nativePrompts==1)
state.realPasses={skip=true};g:Destroy()''')
    p.write_text(s)
def run(args,name,check=True):
    with (D/name).open('w') as f:r=subprocess.run(args,cwd=D,stdout=f,stderr=subprocess.STDOUT).returncode
    if check and r:
        lines=(D/name).read_text().splitlines()
        for i,v in enumerate(lines):
            if v.startswith('FAIL '): print('\n'.join(lines[i:i+38]))
        print('\n'.join(lines[-3:]));sys.exit(name+' failed')
run([H/'rbx-headless','-p',next(D.glob('*.rbxlx')),'--check'],'place-check.log')
run([H/'rbx-headless','--empty','--jobs','2',*sorted(T.glob('*test.luau'))],'headless.log')
sets=[]
for side in ('base','new'):
    name='lsp-'+side+'.log'
    run([H/'luau-lsp','analyze',*sorted((D/('lsp-'+side)).glob('*.luau'))],name,False)
    t=(D/name).read_text();assert 'SyntaxError:' not in t
    sets.append(set(re.findall(r"Unknown global '([^']+)'",t)))
assert not sets[1]-sets[0],sets[1]-sets[0]
print(D,(D/'place-check.log').read_text().strip());print((D/'headless.log').read_text().splitlines()[-1]);print('No new unknown globals; no syntax errors.')
