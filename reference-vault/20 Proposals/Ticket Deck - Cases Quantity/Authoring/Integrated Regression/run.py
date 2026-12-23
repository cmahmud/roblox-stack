"""Trusted detached tests for Cases Quantity local mock. Scratch and source slices only."""
import argparse,hashlib,json,re,subprocess,time
from pathlib import Path
from tempfile import TemporaryDirectory

D=Path(__file__).resolve().parent
P=Path.home()/'ROBLOX/Project Knowledge/20 Proposals'
R=P/'Ticket Deck - Rebirth R1'
B=P/'Ticket Deck - Cases Quantity/Backups/Ticket Deck - Before Cases Quantity.rbxlx'
B_SHA='266623ac91a6898dcca15e6a2dceaefb444bf79ec6620a04548b0e3c89f9cb5c'
BIN=(Path.home()/'.local/bin/rbx-headless').resolve()
BIN_SHA='6df6188b15e269656d604f0889f57cdd155c52dd3ad795702a5453837d1175c5'
MARK=b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'
sha=lambda b:hashlib.sha256(b).hexdigest()

def split(xml):
    i=xml.index(b'<![CDATA[',xml.index(MARK))+9
    j=xml.index(b']]>',i)
    return xml[:i],xml[i:j],xml[j:]

def run(src, test, mutation='', check=None):
    stamp=time.monotonic()
    with TemporaryDirectory(dir=D) as p:
        p=Path(p); home=p/'home'; tmp=p/'temp'; home.mkdir();tmp.mkdir()
        env={'PATH':'/usr/bin:/bin','HOME':str(home),'TMPDIR':str(tmp)}
        if check is not None:
            case=p/'Quantity - compile only.rbxlx';case.write_bytes(check)
            assert sha(case.read_bytes())==sha(check)
            flags=['--check','--project',str(case),'--heap-mib','256']
        else:
            case=p/(test+'.luau');case.write_text(src)
            flags=['--empty','--strict','--fail-on-warn','--heap-mib','64',
                   '--seed','117','--repeat','1' if mutation else '2',str(case)]
        cmd=[str(BIN),'--json','--jobs','2','--timeout','15',*flags]
        job=subprocess.run(cmd,cwd=p,env=env,capture_output=True,text=True,timeout=45)
        report=json.loads(job.stdout)
        result={"name":test,"fixture_sha256":sha(src.encode()) if src else sha(check),"budget":cmd[1:],
                "wall_ms":round((time.monotonic()-stamp)*1000,1),"exit":job.returncode,
                "report":report,"stderr":job.stderr}
        print(test,job.returncode,job.stdout[:1200],job.stderr[:400],flush=True)
        if mutation:
            assert job.returncode==1 and report['failed']==1 and mutation in report['results'][0]['log']
        elif check is not None:
            assert job.returncode==0 and report['passed']==1 and report['failed']==0
            assert 'Compiled 45 scripts' in report['results'][0]['log']
        else:
            assert job.returncode==0 and report['passed']==2 and report['failed']==0
            assert all('PASS:' in n['log'] for n in report['results'])
        return result

def read(name):
    return (D/name).read_text()+'\n'

def section(s,a,b):
    i=s.index(a);j=s.index(b,i+len(a))
    return s[i:j]+'\n'

def record(out,args):
    (D/(args.name+'.json')).write_text(json.dumps(out,indent=2)+'\n')

def main():
    p=argparse.ArgumentParser()
    p.add_argument('candidate',type=Path)
    p.add_argument('--name',default='quantity-regression')
    p.add_argument('--compile',action='store_true')
    p.add_argument('--model',type=Path)
    p.add_argument('--pure',action='store_true')
    p.add_argument('--view',action='store_true')
    a=p.parse_args()
    assert sha(BIN.read_bytes())==BIN_SHA
    reference=R/'Ticket Deck v4 - Rebirth R1.rbxlx'
    assert not reference.samefile(B)
    orig=B.read_bytes()
    assert sha(orig)==B_SHA and reference.read_bytes()==orig
    candidate=a.candidate.read_bytes()
    ol,old,orr=split(orig)
    l,payload,r=split(candidate)
    assert l==ol and r==orr
    assert payload!=old or a.model
    s=payload.decode()
    out=dict(candidate_sha256=sha(candidate),client_sha256=sha(payload),sha_backup=B_SHA,
             backup_distinct_inode=True,unchanged_xml_except_client=True,rbx_headless_sha256=BIN_SHA,tests=[])
    if a.model:out['standalone_model_sha256']=sha(a.model.read_bytes())
    shop_a='\ndo\n if RS:IsStudio() and game.PlaceId==0 then\nlocal ShopModel'
    shop_b='\n-- U3: confined' if '\n-- U3: confined' in s else '\n-- U1: confined'
    out['shop_byte_exact']=section(old.decode(),shop_a,shop_b)==section(s,shop_a,shop_b)
    if a.compile:out['tests'].append(run('', 'compile', check=candidate))
    # Runner explicitly extracts only reviewed source slices. Never Play original or candidate in headless.
    if a.pure:
        out['tests']+=pure(s,a.model)
    if a.view:
        out['tests']+=view(s)+new_tix(s)
    record(out,a)

def pure(candidate,model):
    reg=__import__('random').Random(20261217)
    lim=2**53-1
    special=[(25,12,127,1250,"5"),(25,12,124,1250,"5"),(25,12,1,1250,"1"),(25,3,100000,1250,"4"),
        (25,lim,lim,1250,str(lim//1250)),(25,lim,lim,1250,str(lim//1250+1)),
        (3500,lim,lim,1250,str(lim//3500)),(3500,lim,lim,1250,str(lim//3500+1)),
        (0,1,5,0,"1"),(1,1,5,0,"1"),(1,1,5,0,"0"*1024+"1"),
        *[(25,1,250,35,s) for s in (" 1","1 ","\u00a01","١","+1","-1","1.0","1e0","1,000","0","0"*4096,"9007199254740992","9"*4096,"")]]
    for i in range(1000):
        p=reg.choice([25,75,150,350,750,1500,3500,1,lim,lim-1,reg.randrange(2,12500)])
        lv=reg.choice([1,3,100,9999999999,lim,reg.randrange(1,1000000000)])
        hi=reg.choice([0,35,1250,lim,reg.randrange(1,1000)])
        w=reg.choice([0,p-1,p,lim,reg.randrange(0,lim)])
        k=min(lv,w//p,lim//p,lim//hi if hi else lim)
        n=str(reg.choice([1,k,k+1,lv,lv+1,reg.randrange(1,2*10**15)]))
        special.append((p,lv,w,hi,n))
    vectors=["local vectors={"]
    def lu(x):
        if x is None:return "nil"
        if isinstance(x,str):
            # Luau supports decimal byte escapes, not JSON's \\uNNNN.
            return '"'+''.join(chr(b) if 32<=b<127 and chr(b) not in ('"','\\') else '\\'+str(b).zfill(3) for b in x.encode())+'"'
        return str(x)
    for p,lv,w,hi,r in special:
        n=int(r) if r and r.isascii() and r.isdigit() and len(r.lstrip('0'))<24 else 0
        if not 1<=n<=lim:n=None
        if p==0:
            cap,c,d,rem,why=0,None,None,None,'precision'
        else:
            cap=min(lv,w//p,lim//p,lim//hi if hi else lim)
            c=n*p if n is not None and n*p<=lim else None
            d=max(0,c-w) if c is not None else None
            why='quantity' if n is None else 'limit' if n>lv else 'precision' if c is None or n*hi>lim else 'shortfall' if d else None
            rem=w-c if why is None else None
        vectors.append('{'+','.join(map(lu,(p,lv,w,hi,r,cap,n,c,d,rem,why)))+'},')
    vectors.append("}")
    src=model.read_text() if model else section(candidate,'local Qty=(function()','end)()').split('\n',1)[1]
    code="local Qty=(function()\n"+src+"\nend)()\n"+'\n'.join(vectors)+"\n"+read('pure.mluau')
    result=[run(code,'quantity-oracle')]
    byte='elseif count > level then reason = "limit"'
    assert code.count(byte)==1
    result.append(run(code.replace(byte,'elseif false then reason = "limit"'),'bad-limit','vector 4 accepted'))
    byte='local affordable = math.floor(balance / price)'
    assert code.count(byte)==1
    result.append(run(code.replace(byte,'local affordable = math.ceil(balance / price)'),'bad-max','vector 1 cap'))
    return result

def view(s):
    sg=lambda a,b:section(s,a,b)
    loc=lambda a,b:sg('local '+a,'local '+b)
    mock=read('U3-mock.luau')
    mock=mock.replace('local UIS={TouchEnabled=false}', '''local keyboardSignals={}
local UIS={TouchEnabled=false,OnScreenKeyboardVisible=false,OnScreenKeyboardPosition={Y=0}}
function UIS:GetPropertyChangedSignal(key)
    keyboardSignals[key]=keyboardSignals[key] or {Connect=function(self,fn) self.fn=fn end}
    return keyboardSignals[key]
end
root.AbsolutePosition={X=0,Y=38}
''')
    mock=mock.replace('local sf={}','''local sf={}
function sf:GetAttributeChangedSignal() return {Connect=function() end} end
''')
    mock=mock.replace('Activated=signal()', 'Activated=signal(),Focused=signal(),FocusLost=signal(),Destroying=signal(),Changed=signal(),InputChanged=signal()')
    mock=mock.replace('function Node:FindFirstChild(n,deep)','local attachedInstances={}\nfunction Node:FindFirstChild(n,deep)')
    mock=mock.replace('    for _,child in ipairs(self.children) do\n        if child.Name==n','    for _,child in ipairs(attachedInstances) do if child.Parent==self and child.Name==n then return child end end\n    for _,child in ipairs(self.children) do\n        if child.Name==n')
    a='function Node:SetAttribute(k,v)'
    mock=mock.replace(a,'''function Node:IsDescendantOf(p)
    local s=self.Parent
    while s and s~=p do s=s.Parent end
    return s==p
end
function Node:GetPropertyChangedSignal(k)
    self.properties=self.properties or {}
    self.properties[k]=self.properties[k] or signal()
    return self.properties[k]
end
function Node:CaptureFocus() self.focused=true;if self.Focused.fn then self.Focused.fn() end end
function Node:ReleaseFocus() self.focused=false;if self.FocusLost.fn then self.FocusLost.fn() end end
function Node:IsFocused() return self.focused==true end
function Node:GetAttribute(k) return self[k] end
'''+a)
    mock=mock.replace('local Instance={new=function() return frame(nil,"") end}', '''local Instance={new=function(class,parent)
    local node=frame(parent,class)
    table.insert(attachedInstances,node)
    return node
end}''')
    mock=mock.replace('local Enum={Font={},LineJoinMode={},UserInputType={}}','''local Enum={Font={},LineJoinMode={},UserInputType={},ZIndexBehavior={}, TextXAlignment={Left=1,Center=2,Right=3}, TextYAlignment={}, AutomaticSize={}, ScrollingDirection={}, UIAspectRatioConstraint={}, EasingStyle={}}''')
    mock=mock.replace('local Vector3={new=function() return {} end}', '''local Vector3={new=function() return {} end}
local Vector2=Vector3
local UDim={new=function() return {} end}
local GuiService={}
local vv={}
local MAX=9007199254740991
local function catalogIcon() end
local function prepareWithoutView() end
local function updateBalance(v) sf.DisplayedBalance=v end
local function notify()
    if sf.OnBalance then sf.OnBalance() end
end
local credit={}
local creditEpoch=0
local selected=2
local function change() end
local function round() end
''')
    mock=mock.replace('local function facetPaper(...) return {} end','local function facetPaper(parent) return frame(parent,"Paper") end')

    base=read('U3-common.luau')+loc('function compact(v)','comma=compact')+'''
local comma=compact
'''+loc('names={"Common"','left,right,center=Enum.TextXAlignment')+sg('local Model=(function()','local UpgradesArt=')+mock
    ui=loc('prizeBounds={','caseGeometry,currentWanted,worker')+loc('function readout(parent,n,value','audio=OpeningMotion.MakeAudio')
    ui+=loc('function soundMotion(cue,pitch,gain)','registerInks={')+loc('registerInks={','prism\n')
    ui+=loc('function registerPlan(w,h)','function selectRow(i)')
    ui+=sg('local function syncDecision()','sf:GetAttributeChangedSignal("Balance"):Connect(syncDecision)')
    ui+=sg('local function drawDecision(w,h,fh,wide,listW)','    facetPaper(panel,w,h,paints[index])')+'    drawDecision(w,h,fh,wide,listW)\nend\n'
    ui+=sg('local function positionQuantity()' if 'local function positionQuantity()' in s else "-- The register's compact paper confirmation:",'-- One unbroken path:')
    ui+=sg('local ticket={1,2,4','local function glowFx(p,c,n)')
    ui+=sg('renderStage=function(w,h)','close=function()\n')
    ver2='local function positionQuantity()' in s
    if ver2:
        ui+=sg('surface.reflow=function(force)','\nevent()\n')
    fixture=base+ui+read('view.mluau')+(read('focus.mluau') if ver2 else '')
    results=[run(fixture,'quantity-controller')]
    debit='setCaseBux(remaining)'
    assert fixture.count(debit)==1
    results.append(run(fixture.replace(debit,'setCaseBux(balance)'),'bad-missing-debit','one exact debit'))
    return results

def new_tix(s):
    model=section(s,'rebirth.arith=(function()','\nend)()').split('\n',1)[1]
    render=section(s,'local function mountRebirth(cx)','\n-- Original timed chord')
    f=read('new-tix.mluau').replace('#REBIRTH_AMOUNT_MODEL#',model).replace('#REBIRTH_VIEW#',render)
    return [run(f,'rebirth-earned-vs-spendable')]



if __name__=='__main__':
    main()

