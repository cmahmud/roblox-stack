from pathlib import Path
import shutil,subprocess,re,sys
D=Path('/private/tmp/cc-skip-hostsafe');O=D/'Candidate';T=O/'tests';H=Path.home()/'.local/bin'
shutil.copytree('/private/tmp/cc-skip-timed/Candidate/tests',T,dirs_exist_ok=True)
shutil.copy2(O/'place_sources.luau',T/'place_sources.luau')
p=T/'timed_gui_test.luau';text=p.read_text()
text=text.replace('task,marketFixture,attachFixture,clockFixture)\n','task,marketFixture,attachFixture,clockFixture,RS)\n')
# This fixture compiles a source slice; inject the exact RunService decision in both modes.
text=text.replace('task,marketFixture,attachFixture,clockFixture)\\n','task,marketFixture,attachFixture,clockFixture,RS)\\n')
text=text.replace('function(button,cb)callbacks[button]=cb end,nowTime)','function(button,cb)callbacks[button]=cb end,nowTime,{IsStudio=function() return studioMode end})')
text=text.replace('local function nowTime()return wall end','local function nowTime()return wall end\nlocal studioMode=false')
i=text.index('local function paint()')
text=text[:i]+'''assert(not net.SkipOddsVisible(),"hosted, both SKUs disabled")
net.SkipDetails(anchor,1,1,true);task.wait(.1)
assert(not pg:FindFirstChild("CaseOddsDisclosure") and oddsRequests==0 and quotes==0 and prompts==0)
studioMode=true
assert(net.SkipOddsVisible(),"disabled detached Studio still has read-only real odds")
'''+text[i:]
text=text.replace('state.skipUnlock={enabled=true,','studioMode=false\nstate.skipUnlock={oddsAvailable=true,enabled=true,')
p.write_text(text)
(T/'host_safe_test.luau').write_text('''local S=require("./place_sources")
local s=S["ServerScriptService/Services/Bootstrap"]
local shot=s:sub(assert(s:find("function skipUnlock.status(pl)",1,true)),assert(s:find("function skipUnlock.canUse",1,true))-1)
local runtime=assert(loadstring("return function(skipUnlock,permanentSkip,timedSkip,skipPolicyProvider) "..shot.." return skipUnlock end"))()
local permanent, timed={},{}
local function svc(v) return {enabled=false,status=function() return table.clone(v) end} end
local p,t=svc(permanent),svc(timed)
local e=runtime({},p,t,p)
assert(not e.status({}).oddsAvailable)
p.enabled=true;assert(e.status({}).oddsAvailable);p.enabled=false
t.enabled=true;assert(e.status({}).oddsAvailable);t.enabled=false
permanent.owned=true;assert(e.status({}).oddsAvailable);permanent.owned=false
timed.owned=true;assert(e.status({}).oddsAvailable);timed.owned=false
assert(not e.status({}).oddsAvailable)
local begin=assert(s:find("_rf.SkipOdds.OnServerInvoke=function",1,true))
local last=assert(s:find("local promptByPlayer",begin,true))
local code=s:sub(begin,last-1)
local api=assert(loadstring("return function(_rf,isStudio,skipUnlock,skipCurrent,oddsCalls,LootRng,registry,clock) local os={clock=clock};"..code.." return _rf.SkipOdds.OnServerInvoke end"))()
local loads=0
local reg={skipOddsPage=function() loads+=1;return {ok=true,oddsVersion="l0"} end}
e.disclosed=function()end
local function handler(studio) return api({SkipOdds={}},studio,e,function() return {upgrades={luck=0}} end,{},reg,{},function() return 1 end) end
assert(not handler(false)({},1,1).ok and loads==0)
assert(handler(true)({},1,1).ok and loads==1)
timed.owned=true;assert(handler(false)({},1,1).ok and loads==2)
for _,string in ipairs({"local SKIP_PRODUCT_ID = 0","local SKIP_TIMED_PRODUCT_ID = 0","local SKIP_HOSTED_VERIFIED = false","local SKIP_TIMED_HOSTED_VERIFIED = false","local SKIP_OFFER_APPROVED = false","local SKIP_TIMED_OFFER_APPROVED = false"}) do assert(s:find(string,1,true)) end
local h=S["StarterPlayer/StarterPlayerScripts/TicketDeckV4"]
assert(h:find("if not NetRE.SkipOddsVisible() then return end",1,true))
assert(h:find('if state=="Reward" and NetRE.SkipOddsVisible() then',1,true))
assert(h:find('if NetRE.SkipOddsVisible() then\\n\\t\\tkey(host,"CaseOddsDetails"',1,true))
assert(h:find('if NetRE.SkipOddsVisible() then\\n\\t\\tkey(paper,"CaseOddsDetails"',1,true))
assert(h:find('if canShowOdds then\\n                action(p,"SkipUnlockDetails"',1,true))
print("PASS actual hosted odds guard, disabled stage no request/view, Studio read-only, retained valid access and no commerce flag drift")
'''.replace('\\n','\\n').replace('\\t','\\t'))
def run(args,name,check=True):
    with (O/name).open('w') as f:r=subprocess.run(args,cwd=O,stdout=f,stderr=subprocess.STDOUT).returncode
    if check and r:
        lines=(O/name).read_text().splitlines()
        for i,v in enumerate(lines):
            if v.startswith('FAIL '): print('\n'.join(lines[i:i+7]))
        print('\n'.join(lines[-3:]));sys.exit(name+' failed')
run([H/'rbx-headless','-p',O/'Classic Case RNG - private staged Skip OFF.rbxlx','--check'],'place-check.log')
run([H/'rbx-headless','--empty','--jobs','2',*sorted(T.glob('*test.luau'))],'headless.log')
sets=[]
for side in ('base','new'):
    name='lsp-'+side+'.log'
    run([H/'luau-lsp','analyze',*sorted((O/('lsp-'+side)).glob('*.luau'))],name,False)
    text=(O/name).read_text();assert 'SyntaxError:' not in text
    sets.append(set(re.findall(r"Unknown global '([^']+)'",text)))
assert not sets[1]-sets[0],sets[1]-sets[0]
print((O/'place-check.log').read_text().strip());print((O/'headless.log').read_text().splitlines()[-1]);print('No new unknown globals; no syntax errors.')
