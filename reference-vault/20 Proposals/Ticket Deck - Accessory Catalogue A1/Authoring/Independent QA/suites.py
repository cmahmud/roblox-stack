"""Independent readback against modules from emitted place, not assembler copies."""
import re
from __main__ import run,read,section

def integrated(a,s,old):
    model=section(s,'local Catalogue=(function()','local InventoryModel=(function()')
    inv=section(s,'local InventoryModel=(function()','local function mountMockCases()')
    repl=section(s,'rebirth.arith=(function()','local MAX=9007199254740991')
    # Cut at the end of arithmetic module, not later UI. String test validates that exact splice.
    repl=repl[:repl.index('end)()')+len('end)()')]
    pre=read('host.mluau')+model
    if a.model:
        assert a.model.read_text().strip() in model, 'external authoring and emitted module diverge'
    assert 'function Catalogue.casePool' in model and 'return table.freeze(Catalogue)' in model
    fitting=section(s,'local function mountCatalogue(ctx)','\n\tlocal rarityFx=RarityBackdrop')
    # All S1 economic functions must be equivalent; actual integrated receipt flow below.
    for a1,b1 in [
        ('local function quote()','local lastArea='),
        ('award=function(disposition,k,source,quoted,noAsk)','start=function(count,from)'),
        ('local function commitRebirth(offer)','-- Inline small, saving-safe ticket artwork.'),
        ('local ShopModel=(function()','local ShopArt=(function()'),
    ]: assert section(s,a1,b1)==section(old,a1,b1), a1
    data=section(s,'local names={"Common"','local left,right,center=Enum.TextXAlignment')
    rules=section(s,'local Stack=(function()','local stackRng=')
    qty=section(s,'local stackRng=Random.new()','local function quote()')
    qty=qty.replace('local quantityDraft,refreshQuantity\n','')
    sample=section(s,'local function nextSample(requested,from)','local function instantCue()')
    award=section(s,'award=function(disposition,k,source,quoted,noAsk)','start=function(count,from)')
    settings=section(s,'settings.model=(function()','end)().new').split('\n',1)[1]
    sf=pre+read('case.mluau').replace('#DATA#',data).replace('#SETTINGS#',settings).replace('#STACK_AND_QTY#',rules+qty).replace('#SAMPLE#',sample).replace('#AWARD#','local award\n'+award)
    th=pre+'local rebirth={}\n'+repl+'\n'+inv+read('database.mluau')
    yield run(th,'a1-database-inventory')
    yield run(sf,'a1-cases-receipt')
    # Counterexample fixtures are detached and cannot be opened in Studio.
    clause='and ids[a.id]==a'
    assert clause in th,'review test gate before rebinding mutant'
    yield run(th.replace(clause,'',1),'bad-forged-rights','forged original')
    first='local draw = rng:NextInteger(1, tickets)'
    assert first in sf
    yield run(sf.replace(first,'rng:NextInteger(1, tickets)\n    '+first,1),'bad-extra-draw','one draw, even for big stacks')
    cg='sf:SetAttribute("MockCatalogueId",pool[itemIndex].id)'
    if cg in sf:
        yield run(sf.replace(cg,'sf:SetAttribute("MockCatalogueId","stale")',1),'bad-stale-case-item','reward canonical id')
    extra='{'
    extra+=','.join('{id="roblox:7'+f'{idx:04d}'+'",name="Corpus Asset '+f'{idx:04d}'+'",creator="Synthetic references",category="Rbx QA",permission="research-only",availability="QA corpus",status="Fixture",robloxAssetId="7'+f'{idx:04d}'+'",playable=false}' for idx in range(1,4001))
    extra+='}'
    alt,n=re.subn(r'(?m)^local references=\{.*\}$','local references='+extra,model,count=1)
    assert n==1, 'update detached source injection for multiline data declaration'
    yield run(read('host.mluau')+alt+read('catalogue-host.mluau')+fitting+read('catalogue-view.mluau'),'a1-mounted-catalogue-4000')

    art=section(s,'local function itemView(', '-- Only rebuild artist-authored')
    lens=section(s,'local function perspective(host,name,reuse)','local function buildCase(host,n,large,animated)')
    art_fixture=pre+read('catalogue-host.mluau')+'local ink,white=C("1A2230"),C("FFF8ED")\n'+lens+art+read('framing.mluau')
    yield run(art_fixture,'a1-original-role-geometry')
    corruption=section(art,'local roleBounds={','local function fitPrize')
    assert corruption
    bad=art_fixture.replace(corruption,'local roleBounds={}\n',1)
    yield run(bad,'bad-legacy-role-bounds','shape bounds derived from actual local parts')

