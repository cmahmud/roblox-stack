"""Trusted detached tests for Settings S1 prototype. Scratch and reviewed source slices only."""
import argparse,hashlib,json,re,subprocess,time
from pathlib import Path
from tempfile import TemporaryDirectory

D=Path(__file__).resolve().parent
P=Path.home()/'ROBLOX/Project Knowledge/20 Proposals'
R=P/'Ticket Deck - Cases Quantity'
B=P/'Ticket Deck - Settings S1/Backups/Ticket Deck - Before Settings S1.rbxlx'
B_SHA='940676091095fc6bfe8aa0a9eb858fa97a4857b92bf9e5ee1abb678b391d48c1'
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
            case=p/'Settings S1 - compile only.rbxlx';case.write_bytes(check)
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
    p.add_argument('--name',default='settings-s1-regression')
    p.add_argument('--compile',action='store_true')
    p.add_argument('--model',type=Path)
    p.add_argument('--pure',action='store_true')
    p.add_argument('--view',action='store_true')
    p.add_argument('--view-source',type=Path)
    p.add_argument('--wiring',action='store_true')
    a=p.parse_args()
    assert sha(BIN.read_bytes())==BIN_SHA
    reference=R/'Ticket Deck v4 - Cases Quantity.rbxlx'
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
        out['tests']+=view(s,a.model,a.view_source)
    if a.wiring:out['tests']+=wiring(s,old.decode())
    record(out,a)


def find_model(candidate,model):
    if model:return model.read_text()
    return section(candidate,'settings.model=(function()','end)().new').split('\n',1)[1]
def pure(candidate,model):
    s=find_model(candidate,model)
    fixture='local Settings=(function()\n'+s+'\nend)()\n'+read('model.mluau')
    results=[run(fixture,'settings-model')]
    first='if not s.autoSellRarities[row.rarity] then'
    assert first in fixture
    results.append(run(fixture.replace(first,'if false then',1),'bad-or-filter','AND rarity'))
    first='if row.locked or row.protected then'
    assert first in fixture
    results.append(run(fixture.replace(first,'if row.protected then',1),'bad-no-lock','AND rarity'))
    first='if key=="skipAnimation" and valid and not self._skipOwned then'
    assert first in fixture
    results.append(run(fixture.replace(first,'if false then',1),'bad-skip-ownership','no owned skip seed'))
    return results

def view(s,model,view_source):
    s_model=find_model(s,model)
    src=view_source.read_text() if view_source else section(s,'local function mountSettings(ctx)','\nlocal view\nlocal names=')
    focus='local uiFocusSupported='+('true' if 'local function alignFocusedEdit()' in src else 'false')+'\n'
    fixture=read('host.mluau')+focus+'local Settings=(function()\n'+s_model+'\nend)()\n'+src+'\n'+read('view.mluau')
    return [run(fixture,'settings-view')]

def wiring(s,old):
    # Exercise actual assembled view+model+effects+adapter against synthetic services.
    # Byte comparison checks untouched decision components in the same UI client.
    for a,b in [
        ('award=function(disposition,k,source,quoted,noAsk)','start=function(count,from)'),
        ('local function commitRebirth(offer)','-- Inline small, saving-safe ticket artwork.'),
        ('local ShopModel=(function()','local ShopArt=(function()'),
    ]:
        assert section(s,a,b)==section(old,a,b),a
    assert 'ctx.commit(offer)' not in section(s,'local function mountSettings(ctx)','\nlocal view\nlocal names=')
    assert section(s,'local function nextSample(requested,from)','local function instantCue()').count('setCaseBux(')==1
    a='.shouldAutoSell' if '.shouldAutoSell' in s else ':shouldAutoSell'
    model=find_model(s,None)
    adapter=section(s,'-- Settings S1 adapter.','\nlayout()\nsf:SetAttribute("Ready",true)')
    assert 'SettingsAutoSellLast' in s and 'previewTrade=previewTrade' in s
    trans=section(s,'\tlocal wash=(settings.model:get("hudTransparency")-20)/100','\tbox(bill')
    sale=section(s,'local function saleConfirmEnabled()','local surface={active=false')
    shop=section(s,'local ShopModel=(function()','local ShopArt=(function()')
    report_shop=section(s,'        local hasSkip=session:owns("skip")','        if settings.setSkipOwned then settings.setSkipOwned(hasSkip) end')+'        if settings.setSkipOwned then settings.setSkipOwned(hasSkip) end\n'
    focus='local uiFocusSupported='+('true' if 'local function alignFocusedEdit()' in adapter else 'false')+'\n'
    fixture=read('host.mluau')+focus+read('wiring.mluau').replace('#SHOP_CLASS#',shop).replace('#SHOP_REPORT#',report_shop).replace('#S1_WIRING#',adapter).replace('#SALE_FUNCS#',sale).replace('#TRANSPARENCY#',trans).replace('#MODEL#',model)
    results=[run(fixture,'settings-assembled-wiring')]
    x='groups.ui.Volume=values.masterVolume*values.uiVolume/10000'
    assert x in fixture
    results.append(run(fixture.replace(x,'groups.ui.Volume=values.uiVolume/100',1),'bad-audio-master','UI master multiplier'))
    data=section(s,'local names={"Common"','local left,right,center=Enum.TextXAlignment')
    rules=section(s,'local Stack=(function()','local stackRng=')
    qty=section(s,'local Qty=(function()','local function quote()')
    qty=qty.replace('local quantityDraft,refreshQuantity\n','')
    sample=section(s,'local function nextSample(requested,from)','local function instantCue()')
    award=section(s,'award=function(disposition,k,source,quoted,noAsk)','start=function(count,from)')
    f=read('host.mluau')+'local Settings=(function()\n'+model+'\nend)()\n'+read('case.mluau').replace('#DATA#','local C=Color3.fromHex\n'+data).replace('#STACK_AND_QTY#',rules+qty).replace('#SAMPLE#',sample).replace('#AWARD#','local award\n'+award)
    results.append(run(f,'settings-live-case-hooks'))
    return results

if __name__=='__main__':
    main()

