from pathlib import Path
import json,shutil,subprocess,re,sys
D=Path('/private/tmp/cc-skip-hourly-checkout');O=D/'Candidate';T=O/'tests';H=Path.home()/'.local/bin'
shutil.copytree('/private/tmp/cc-skip-hostsafe/Candidate/tests',T,dirs_exist_ok=True)
shutil.copy2(O/'place_sources.luau',T/'place_sources.luau')
shutil.copy2(D/'Evidence/hourly_checkout_test.luau',T/'hourly_checkout_test.luau')
shutil.copy2(D/"Evidence/hourly_wire_test.luau",T/"hourly_wire_test.luau")
sku=json.loads((O/'manifest.json').read_text())['timedSku']
for name in ('host_safe_test','timed_skip_test','timed_gui_test','skip_unlock_test','v235_admin_test'):
    p=T/(name+'.luau');s=p.read_text()
    if name=='host_safe_test':
        s=s.replace('timedSkip,skipPolicyProvider) ', 'timedSkip,skipPolicyProvider,entitlements) ').replace('local e=runtime({},p,t,p)','local allowLegacy=false;local e=runtime({configured=true},p,t,p,{_effective=function()return allowLegacy end})')
        s=s.replace('assert(not e.status({}).oddsAvailable)\nlocal begin','assert(not e.status({}).oddsAvailable)\nallowLegacy=true;assert(e.status({UserId=77}).oddsAvailable);allowLegacy=false\nlocal begin')
        s=s.replace('SKIP_TIMED_PRODUCT_ID = 0',f'SKIP_TIMED_PRODUCT_ID = {sku}').replace('SKIP_TIMED_HOSTED_VERIFIED = false',f'SKIP_TIMED_HOSTED_VERIFIED = {str(sku>0).lower()}')
    elif name=='timed_skip_test':
        s=s.replace('(not b.known or b.waiting)', '(not b.known or (selected~=timedSkip and b.waiting))')
        s=s.replace('timed=true,configured=', 'timed=true,fixedPrice=50,configured=').replace('.request(active,"odds-v1:l0")','.request(active,"odds-v1:l0",50)')
        s=s.replace('SKIP_TIMED_PRODUCT_ID = 0',f'SKIP_TIMED_PRODUCT_ID = {sku}').replace('SKIP_TIMED_HOSTED_VERIFIED = false',f'SKIP_TIMED_HOSTED_VERIFIED = {str(sku>0).lower()}')
        s=s.replace('and not store[uid].intent','and store[uid].intent and second.status(active).promptOpen')
    elif name=='skip_unlock_test':
        s=s.replace('assert(not boot:find("PromptProductPurchaseFinished:Connect",1,true))',
                    'assert(boot:find("if timedSkip.enabled then",1,true) and boot:find("if pl then timedSkip.promptClosed(pl) end",1,true))')
    elif name=='v235_admin_test':
        if sku>0:
            # Exact shipped behavior: real SKU adds one ledger handle; this fake
            # Roblox policy response allows approved Admin grants after actual odds.
            s=s.replace('assert(h.ownershipCalls()==originalOwnershipChecks)', 'assert(read(bID).fields.balance==retained-2500)\nretained-=2500\nassert(h.ownershipCalls()==originalOwnershipChecks)')
            s=s.replace('            if name=="MarketplaceService" then','            if name == "PolicyService" then return {GetPolicyInfoForPlayerAsync=function() return {ArePaidRandomItemsRestricted=false} end} end\n            if name=="MarketplaceService" then')
            s=s.replace('h.dsTouches()==2)', 'h.dsTouches()==3)')
            s=s.replace('h.getRemote("OpenCase").OnServerEvent:Fire(target,{requestId="test-admin-open-1"', 'assert(h.getRemote("SkipOdds").OnServerInvoke(target,1,1).ok)\nh.getRemote("OpenCase").OnServerEvent:Fire(target,{requestId="test-admin-open-1"')
            s=s.replace('assert(latest().payload.ack.code=="GAMEPASS_REQUIRED")', 'assert(latest().payload.ack.ok and latest().payload.ack.receipt.skipFallback and not latest().payload.ack.receipt.skipApplied)')
    else:
        s=s.replace('select("#",...)==0','select("#",...)==1 and (...)==50')
        s=s.replace('owned=false,priceId=452}}','owned=false,priceId=452,fixedPrice=50}}')
        s=s.replace('h.UnlockTimed.Text=="1 hour · 51 R$"','h.UnlockTimed.Text=="1 hour · unavailable"',1)
        s=s.replace('callbacks[h.UnlockTimed]();task.wait(.1)\nassert(prompts==1','prices[452]=50;g:Destroy();g,h=paint()\ncallbacks[h.UnlockTimed]();task.wait(.1)\nassert(prompts==1',1)
        s=s.replace('Add 1 hour · 51 R$','Add 1 hour · 50 R$').replace('1 hour · 51 R$','1 hour · 50 R$')
    p.write_text(s)
def run(args,name,check=True):
    with (O/name).open('w') as f:r=subprocess.run(args,cwd=O,stdout=f,stderr=subprocess.STDOUT).returncode
    if check and r:
        lines=(O/name).read_text().splitlines()
        for i,v in enumerate(lines):
            if v.startswith('FAIL '): print('\n'.join(lines[i:i+9]))
        print('\n'.join(lines[-3:]));sys.exit(name+' failed')
run([H/'rbx-headless','-p',O/'Classic Case RNG - Hourly Skip Checkout OFF.rbxlx','--check'],'place-check.log')
run([H/'rbx-headless','--empty','--jobs','2',*sorted(T.glob('*test.luau'))],'headless.log')
sets=[]
for side in ('base','new'):
    name='lsp-'+side+'.log'
    run([H/'luau-lsp','analyze',*sorted((O/('lsp-'+side)).glob('*.luau'))],name,False)
    text=(O/name).read_text();assert 'SyntaxError:' not in text
    sets.append(set(re.findall(r"Unknown global '([^']+)'",text)))
assert not sets[1]-sets[0],sets[1]-sets[0]
print((O/'place-check.log').read_text().strip());print((O/'headless.log').read_text().splitlines()[-1]);print('No new unknown globals; no syntax errors.')
