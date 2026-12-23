"""U3 detached tests; read released local copy only, compile temporary copy only, no Studio or network."""
from pathlib import Path
import hashlib, json, subprocess as sp, sys, time
D=Path(__file__).absolute().parent
assert D.resolve()==Path('/tmp/cc-u3-tests').resolve(), "Use private scratch directory"
EXE=(Path.home()/'.local/bin/rbx-headless').resolve()
sha=lambda x:hashlib.sha256(x).hexdigest()
pin='6df6188b15e269656d604f0889f57cdd155c52dd3ad795702a5453837d1175c5'
assert sha(EXE.read_bytes())==pin
env={'PATH':'/usr/bin:/bin','HOME':str(D/'home'),'TMPDIR':str(D/'temp')}
for k in ('HOME','TMPDIR'):
    assert Path(env[k]).resolve().is_relative_to(D)
    Path(env[k]).mkdir(mode=0o700,exist_ok=True)
base=Path.home()/'ROBLOX/Project Knowledge/20 Proposals'
u1=base/'Ticket Deck - Upgrades U1'
u2=base/'Ticket Deck - Upgrades U2'
orig=u2/'Ticket Deck v4 - Upgrades U2.rbxlx'
backup=u2/'Backups/Ticket Deck - Before Upgrades U3.rbxlx'
for f in [orig,backup]:
    assert sha(f.read_bytes())=='252da822e1ade3314f5cb3f6969625c9608614952e0434299ed8ca2f3555c0b8'
U3=Path('/tmp/caseclicker-u3/release')
early='early' in sys.argv
legacy='legacy' in sys.argv or early
lua=(u1/'Authoring/CaseClicker.U1.client.luau' if legacy else U3/'CaseClicker.U3.client.luau')
if not legacy and len(sys.argv)>1 and sys.argv[1].endswith('.rbxlx'):
    rbx=Path(sys.argv[1])
else:
    rbx=(u1 if legacy else U3)/('Ticket Deck v4 - Upgrades U'+('1' if legacy else '3')+'.rbxlx')
xml=rbx.read_bytes()
def split(data):
    i=data.index(b'<![CDATA[',data.index(b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'))+9
    j=data.index(b']]>',i)
    return data[:i],data[i:j],data[j:]
l,data,r=split(xml)
if lua.exists(): assert data==lua.read_bytes()
s=data.decode()
left,_,right=split(backup.read_bytes())
assert (left,right)==(l,r)
trace={'version':'U1-control' if legacy else 'U3','place_sha256':sha(xml),'client_sha256':sha(data),'rbx_headless_sha256':pin,'compared_u2_same_xml_except_local_client':True,'source_slices':[],'runs':{}}
def seg(a,b,tail=''):
    i=s.index(a)
    j=s.index(b,i+len(a))
    t=s[i:j]+tail
    trace['source_slices'].append({'first':s[:i].count('\n')+1,'last':s[:j].count('\n')+1,'sha256':sha(t.encode()),'anchor':a})
    return t+'\n'
def local(name,next):
    return seg('local '+name,'local '+next)
def content(name):return (D/name).read_text()+'\n'
def run(test,src=None,negative=None):
    args=[str(EXE),'--seed','117','--timeout','15','--json','--jobs','2']
    if src is not None:
        fixture=D/('generated-'+test+'.luau')
        fixture.write_text(src)
        args+=['--empty','--strict','--fail-on-warn','--heap-mib','64','--repeat','1' if negative else '2',str(fixture)]
    else:
        dest=D/'U3-compile-only.rbxlx'
        dest.write_bytes(xml)
        assert sha(dest.read_bytes())==sha(xml)
        args+=['--check','--project',str(dest),'--heap-mib','256']
    t=time.monotonic()
    p=sp.run(args,cwd=D,env=env,capture_output=True,text=True,timeout=60)
    dt=round((time.monotonic()-t)*1000,1)
    if src is None:dest.unlink()
    print(test,p.returncode,p.stdout[:1200],p.stderr[:400],flush=True)
    report=json.loads(p.stdout)
    details=trace['runs'][test]={'args':args[1:],'wall_ms':dt,'exit':p.returncode,'report':report,'intentional_failure':negative,'fixture_sha256':sha(src.encode()) if src else None}
    (D/(test+'.json')).write_text(json.dumps(details,indent=2)+'\n')
    if negative:
        assert p.returncode==1 and report['failed']==1 and negative in report['results'][0]['log']
    else:
        assert p.returncode==0 and report['failed']==0 and report['passed']==(1 if src is None else 2)
        if src is not None:assert all('PASS' in entry['log'] for entry in report['results'])
if 'compile' in sys.argv:run('compile')
if 'compile-only' in sys.argv:run('compile');sys.exit()
def wrapped(name,f):
    return 'local '+name+'=(function()\n'+(U3.parent/f).read_text()+'\nend)()\n'
md=wrapped('Model','UpgradesModel.luau') if early else seg('local Model=(function()\n','local UpgradesArt=')
fmt=local('function compact(v)','function updateBalance(v)')
common=content('common.luau')+fmt+local('names={"Common"','left,right,center=Enum.TextXAlignment')+md
if (not legacy or early) and 'pure' in sys.argv:
    stack=wrapped('Stack','Stack.luau') if early else seg('local Stack=(function()', 'end)()', 'end)()')
    pure=common+stack+content('pure.luau')
    run('regression',pure)
    assert pure.count('id="multi", title="Multi-Open", currency="Tix"')==1
    run('bad-currency',pure.replace('id="multi", title="Multi-Open", currency="Tix"','id="multi", title="Multi-Open", currency="Case-Bux"'),"Tix-only")
    draw='local draw = rng:NextInteger(1, tickets)'
    assert pure.count(draw)==1
    run('extra-draw',pure.replace(draw,draw+'; rng:NextInteger(1,tickets)'),'one weighted draw')
if 'view' in sys.argv or 'motion' in sys.argv:
    view=common+content('mock.luau')+local('prizeBounds={','caseGeometry,currentWanted,worker')+local('function readout(parent,n,value','audio=OpeningMotion.MakeAudio')+local('function soundMotion(cue,pitch,gain)','registerInks={')+local('registerInks={','prism\n')+local('function registerPlan(w,h)','function selectRow(i)')+seg('local function syncDecision()', 'sf:GetAttributeChangedSignal("Balance"):Connect(syncDecision)')+seg('local function drawDecision(w,h,fh,wide,listW)', '    facetPaper(panel,w,h,paints[index])')+'    drawDecision(w,h,fh,wide,listW)\nend\n'+seg('local ticket={1,2,4','local function glowFx(p,c,n)')+seg('renderStage=function(w,h)','close=function()\n')+content('view.luau')
    if 'motion' in sys.argv:
        # Use real motion, marker, framing and ribbon code, but mock display and RenderStepped signals.
        clk=content('clock.luau')+seg('local OpeningMotion=(function()','local function readout(parent,n,value')
        fx=seg('local function glowFx(p,c,n)','-- Static reel stamps')+seg('local framing={','renderStage=function(w,h)')
        assert view.count(content('mock.luau'))==1 and view.count(content('view.luau'))==1
        mview=view.replace(content('mock.luau'),content('mock.luau')+clk).replace('renderStage=function(w,h)',fx+'renderStage=function(w,h)').replace(content('view.luau'),content('motion.luau'))
        run('motion-controller',mview)
    if 'view' not in sys.argv:pass
    elif legacy:run('legacy-view',view.replace('local legacy=false','local legacy=true'))
    else:
        run('view',view)
        bad='sf:SetAttribute("MockPayout",sale and quoted or 0)'
        assert view.count(bad)==1
        run('bad-payout',view.replace(bad,bad.replace('quoted','pool[itemIndex][3]')),'stack payout')
(D/('evidence-legacy.json' if legacy else 'evidence.json')).write_text(json.dumps(trace,indent=2)+'\n')

