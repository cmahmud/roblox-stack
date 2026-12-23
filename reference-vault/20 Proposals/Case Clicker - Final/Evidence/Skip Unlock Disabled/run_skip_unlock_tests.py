from pathlib import Path
import shutil,subprocess,re
D=Path('/private/tmp/cc-skip-unlock');O=D/'Candidate';T=O/'tests';H=Path.home()/'.local/bin'
shutil.copytree('/private/tmp/cc-launch-admin-v237/Release/run/tests',T,dirs_exist_ok=True)
shutil.copy2(O/'place_sources.luau',T/'place_sources.luau')
shutil.copy2(D/'Evidence/skip_unlock_test.luau',T/'skip_unlock_test.luau')
shutil.copy2(D/'Evidence/odds_test.luau',T/'odds_test.luau')
p=T/'launch_passes_test.luau';s=p.read_text()
s=s.replace('assert(select(3,passState({kind="pass",id="skip"})))','assert(not select(3,passState({kind="pass",id="skip"})))')  # no revived native purchase path
s=s.replace('local item={id="skip"}; local sku','local item={id="vip"}; local sku').replace('env.product={id="vip"};f();assert(bought==1)','env.product={id="radio"};f();assert(bought==1)')
p.write_text(s)
p=T/'v233_shop_test.luau';s=p.read_text()
s=s.replace('passIds={skip=11,vip=22}','passIds={vip=11,radio=22}').replace('passes={{id="skip"},{id="vip"}','passes={{id="vip"},{id="radio"}')
s=s.replace('local pass={id="skip",kind="pass"}','local pass={id="vip",kind="pass"}').replace('api.bind(v,{id="vip",kind="pass"}','api.bind(v,{id="radio",kind="pass"}')
p.write_text(s)
p=T/'rc2b_state_stream_test.luau';s=p.read_text()
s=s.replace('Zero RemoteFunctions; all 14 intents are ClientEvents','Two narrow Skip preview/purchase endpoints; existing intents remain events')
s=s.replace('assert(#P.RemoteFunctions == 0, "v1.7.4 Protocol.RemoteFunctions must be empty")','assert(#P.RemoteFunctions == 2 and P.RemoteFunctions[1]=="SkipOdds" and P.RemoteFunctions[2]=="RequestSkipPurchase", "only the narrow Skip endpoints are RemoteFunctions")')
p.write_text(s)
def run(args,out,check=True):
    with (O/out).open('w') as f:r=subprocess.run(args,cwd=O,stdout=f,stderr=subprocess.STDOUT).returncode
    if check and r:
        lines=(O/out).read_text().splitlines()
        print('\n'.join(l for l in lines if 'FAIL' in l or '_test:' in l)[-1500:])
        print('\n'.join(lines[-3:]))
        raise SystemExit(out+' failed')
run([H/'rbx-headless','-p',O/'Classic Case RNG - Skip Unlock DISABLED.rbxlx','--check'],'place-check.log')
run([H/'rbx-headless','--empty','--jobs','2',*sorted(T.glob('*test.luau'))],'headless.log')
sets=[]
for side in ('base','new'):
    name='lsp-'+side+'.log'
    run([H/'luau-lsp','analyze',*sorted((O/('lsp-'+side)).glob('*.luau'))],name,False)
    text=(O/name).read_text();assert 'SyntaxError:' not in text
    sets.append(set(re.findall(r"Unknown global '([^']+)'",text)))
assert not sets[1]-sets[0],sets[1]-sets[0]
print((O/'place-check.log').read_text().strip());print((O/'headless.log').read_text().splitlines()[-1]);print('No new unknown globals; no syntax errors.')
