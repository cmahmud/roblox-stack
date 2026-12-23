from pathlib import Path
import csv,json,hashlib,re,difflib,math,unicodedata,xml.etree.ElementTree as E
from datetime import datetime
D=Path(__file__).resolve().parent
P=Path('/private/tmp/caseclicker-balance-study')
A=Path.home()/'ROBLOX/Project Knowledge/20 Proposals'
AUD=A/'Ticket Deck - Live Catalogue L6/Catalogue Audit'
def sha(b):return hashlib.sha256(b).hexdigest()
def need(p,h):
    b=p.read_bytes();assert sha(b)==h,p
    return b
BASE='093a5dc820ec3abdf49a7251a56adcff44bdd0d8f3b09d8b70d98995c05f93de'
DATA='fd96720d82ba4783f51a63e3ecd1412decf55e345b59a197f0079a9cc092f0c7'
CAL='70643b27100f06edbfd0d990cfc82dce38e2ebe5e212d5e62d9aa75b8bce98d9'
COV='cd593fa598411123ed3fa02e15d0c147d87bbf90c28d1ec9dc2349edc860adb3'
MASTER='b72c45f3710ec2e82fc266fb8e841cdf11945ffcfbaf6307ef54687980d237df'
RECEIPT='c0854463665a6a7f98f87d4ff141926c9d3567a393f778555c140953fb0ef42b'
raw=need(D/'Fast Reel 093a - verified backup.rbxlx',BASE)
a=raw.index(b'<string name="Name">TicketDeckV4</string>')
b=raw.index(b'<![CDATA[',a)+9;e=raw.index(b']]>',b)
old=raw[b:e].decode();s=old
def once(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a[:140])
    s=s.replace(a,b,1)
def piece(a,b,rep):
    global s
    i=s.index(a);j=s.index(b,i+len(a));s=s[:i]+rep+s[j:]
items=json.loads(need(P/'candidate-item-economy.json',DATA))
config=json.loads(need(P/'candidate-seven-case-calibration.json',CAL))
assert (config['coverageSha256'],config['masterSha256'],config['count'])==(COV,MASTER,len(items)) and len(items)==1949
def rows(p,dig,key):
    return {r[key]:r for r in csv.DictReader(need(p,dig).decode('utf-8-sig').splitlines(keepends=True)) if r[key]}
master=rows(AUD/'Case Clicker - Master Item Catalogue.csv',MASTER,'roblox_asset_id')
coverage=rows(A/'Ticket Deck - Live Catalogue L9/Evidence/Case Clicker - L9 Asset Coverage.csv',COV,'roblox_asset_id')
ledger={(r['asset_id'],r['response_sha256']):r for r in map(json.loads,need(AUD/'_work/raw/rap_snapshot.jsonl',RECEIPT).decode().splitlines())}
assert all(r['thumbnail_available'] in ('yes','no') for r in coverage.values())
kinds={8,41,42,43,44,45,46,47}
used=set()
bytier=[[] for _ in range(7)]
def lua(x):
    if type(x)==int: return str(x)
    if type(x)==str: return json.dumps(x,ensure_ascii=False)
    if type(x)==list: return '{'+','.join(map(lua,x))+'}'
    raise ValueError(x)
shard_count=255
modules={}
data_rows=[]
for r in items:
    i=r['assetId']; name=r['name']; kind=r['assetType']; tick=r['tier']; val=r['unitValue']; rap=r['referenceRap']; date=r['observedUtc']; dig=r['referenceSha256']; url=r['referenceSource']
    assert i not in used and re.fullmatch(r'[1-9][0-9]*',i) and int(i)<2**53 and len(name.encode())<=320
    assert all(unicodedata.category(c) not in {'Cc','Cs'} for c in name)
    assert kind in kinds and type(tick)==int and 1<=tick<=7 and type(val)==int and 1<=val<=5350 and r['weight']==1
    dates=datetime.fromisoformat(date.replace('Z','+00:00'));assert dates.tzinfo is not None
    m,c=master[i],coverage[i]
    assert m['row_type']=='verified_official' and m['creator_type']=='User' and m['creator_id']=='1'
    assert c['metadata_verified']=='yes' and c['thumbnail_available']=='yes' and not c['hold_or_failure_reason']
    assert c['asset_type_id']==str(kind) and c['item_name']==name and m['item_name']==name and m['asset_type_id']==str(kind)
    assert m['snapshot_rap_status']=='verified_positive' and type(rap)==int and rap>=1
    assert (m['snapshot_rap_robux'],m['snapshot_retrieved_utc'],m['snapshot_response_sha256'],m['snapshot_source_url'])==(str(rap),date,dig,url)
    assert url=='https://economy.roblox.com/v1/assets/'+i+'/resale-data' and re.fullmatch(r'[0-9a-f]{64}',dig)
    receipt=ledger[(i,dig)]
    assert (receipt['status'],receipt['url'],receipt['retrieved_utc'],receipt['recentAveragePrice'])==(200,url,date,rap)
    used.add(i)
    bytier[tick-1].append(val)
    data_rows.append([i,name,kind,tick,val])
tier_count=list(map(len,bytier))
assert tier_count==config['perRarityCount']==[278,278,279,278,279,278,279]
for k in range(0,len(data_rows),shard_count):
    modules[f'CCOfficialCopyData{k//shard_count+1:02d}']='return {\n'+''.join(' '+lua(row)+',\n' for row in data_rows[k:k+shard_count])+'}\n'
params=[]
for i,c in enumerate(config['cases']):
    odds,weights,total=c['rarityWeights'],c['oneDrawPerItemByRarity'],c['oneDrawTickets']
    assert c['caseId']==i+1 and sum(odds)==100 and len(odds)==len(weights)==7
    assert all(type(k)==int and k>=0 for k in odds+weights)
    assert sum(a*b for a,b in zip(tier_count,weights))==total and all(cn*w*100==o*total for cn,w,o in zip(tier_count,weights,odds))
    assert max(0,*odds)>0 and 1<=total<2**31
    mean=sum(sum(v)*w for v,w in zip(bytier,weights))/total
    assert math.isclose(mean,c['proposedMeanPayout'],rel_tol=1e-9)
    params.append([c['price'],odds,weights,total])
assert [x[0] for x in params]==[25,75,150,350,750,1500,3500]
modules['CCOfficialCopyCaseConfig']='return '+lua(params)+'\n'
registry=(D/'official-scope-registry.luau').read_text().replace('__SHARDS__',str(len(modules)-1))
once('local InventoryModel=(function()',registry+'\nlocal InventoryModel=(function()')
thumb=(D/'official-copy-thumbnail.luau').read_text()
once('local function mountSessionCases()',thumb+'\nlocal function mountSessionCases()')
# Preserve original authored assets and reference module outside the new pool.
piece('function InventoryModel:grantOriginal(', 'function InventoryModel:get(id)',
'''function InventoryModel:grantCopy(entry,count)
    if type(entry)~="table" or OfficialRegistry.byId[entry.localId]~=entry then return false end
    local id,value=entry.localId,entry[3]
    if type(count)~="number" or not (count>=1 and count%1==0 and count<=self:capacityFor(value)) then return false end
    local row=self.rows[id]
    if row and (row.catalogueId~=entry.id or row.value~=value or row.quantity>MAX-count) then return false end
    self._recent+=1
    if row then
        row.quantity+=count
        row.recent=self._recent
    else
        self.rows[id]={id=id, catalogueId=entry.id, officialCopy=entry, name=entry.name, art=entry.art, rarity=entry.rarity,
            value=value, quantity=count, locked=false, equipped=false, recent=self._recent, search=entry.name:lower()}
    end
    self._version+=1
    return true
end

''')
once('if #term>21 then return result end','if #term>120 then return result end')
once('local costs={25,75,150,350,750,1500,3500}','local costs={}\nfor i,c in ipairs(OfficialRegistry.cfg) do costs[i]=c[1] end')
piece('local pool=Catalogue.casePool()', 'local left,right,center=',
      'local pool=OfficialRegistry.rows\nlocal odds=OfficialRegistry.odds\n')
piece('function Stack.roll(', 'return table.freeze(Stack)',
'''function Stack.roll(receipt,count,case,rng)
    assert(whole(receipt) and whole(count) and count > 0,"Invalid local receipt")
    local id=assert(OfficialRegistry.atTicket(case,rng:NextInteger(1,OfficialRegistry.total(case))),"Invalid exact ticket")
    local entry=assert(pool[id])
    local unit=entry[3]
    assert(whole(unit) and count<=math.floor(MAX_SAFE/unit),"Invalid exact value")
    return table.freeze({receipt=receipt,id=id,entry=entry,count=count,unit=unit,total=unit*count})
end

''')
piece('local function displayOdds(x,y,w,h)', 'local function rowsAt(',
'''local function displayOdds(x,y,w,h)
    local count=math.clamp(math.floor(h/36),1,7)
    local lh=math.min(54,math.floor(h/count))
    local top=math.floor((h-lh*count)*.5)
    local f=makeList(x,y+top,w,lh*count)
    for i,name in ipairs(names) do
        local slot=edge(f,"OddsLine",sheet,0,lh*(i-1),w-5,lh,.48)
        local percent=odds[index][i]
        local variants=OfficialRegistry.variantCount(index,i)
        local mark=edge(slot,"RarityMark",brights[i],6,6,7,lh-12,0)
        readout(slot,"Item",name.." · "..variants.." items",22,0,w-94,lh,18,registerInks[i],nil,left)
        readout(slot,"Percent",tostring(percent).."%",w-66,0,52,lh,20,registerInks[i],Enum.Font.SourceSansBold,right)
        if i<7 then edge(slot,"RowSeam",C("70869B"),22,lh-1,w-30,1,.73) end
    end
    snapList(f,lh,count,7,0)
end
''')
once('local reelPattern=table.freeze({1,2,4,3,2,1,7,3,4,2,5,2,3,1,6,4})','local reelSlots=16')
once('Stack.roll(receipt+1,q.count,pool,odds[index],stackRng)','Stack.roll(receipt+1,q.count,index,stackRng)')
once('inventory:grantOriginal(sample.id,pool[sample.id],sample.count)','inventory:grantCopy(sample.entry,sample.count)')
once('local saleQuote=inventory:quote({itemIndex},quantity)','local saleQuote=inventory:quote({currentStack.entry.localId},quantity)')
once('currentStack.id~=itemIndex or currentStack.count~=quantity','currentStack.id~=itemIndex or currentStack.entry~=pool[itemIndex] or currentStack.count~=quantity')
once('"One draw per opening"','"One draw per opening"') if s.count('"One draw per opening"')==1 else None
# Small deterministic visual sample from the current allowed distribution, independent of the concealed win.
once('box(belt,0,0,(winner+#reelPattern)*chip,chip)','box(belt,0,0,(winner+reelSlots)*chip,chip)')
piece('\t\tlocal stamp=not isHero and not Catalogue.originals[i].role','\tend\n\tfor slot,i in ipairs(reelPattern)',
'''		local image=collectibleImage(art,pool[i])
		scale(image,0,0,1,1)
		slip.Visible=false
		return slip,art,image
''')
once('for slot,i in ipairs(reelPattern) do slips[slot]=buildSlip("Decoy"..slot,i,false) end',
'''for slot=1,reelSlots do
		local total=OfficialRegistry.total(index)
		local sampleTicket=math.floor((slot-.5)*total/reelSlots)+1
		local i=assert(OfficialRegistry.atTicket(index,sampleTicket))
		slips[slot]=buildSlip("Decoy"..slot,i,false)
	end''')
piece('\t\t\tif lens then\n\t\t\t\tfitPrize(lens,itemIndex','\t\tend\n\t\t-- Recycle a fixed window',
'''			-- The same native image scales with the exact winner’s existing card.
''')
once('OpeningMotion.ReelCell(first,j,#reelPattern)','OpeningMotion.ReelCell(first,j,reelSlots)')
piece('\t\t\t-- One synchronous rebind. Same ViewportFrame, camera and card,','\t\tend\n\tend\n\tlocal footer=edge(panel,"Result"',
'''			vp=collectibleImage(art,pool[itemIndex],vp)
			scale(vp,0,0,1,1)
''')
once('local b=roleBounds[Catalogue.originals[itemIndex].role] or prizeBounds[itemIndex]','local b={.5,.5,1,1}')
piece('\t\tif model then\n\t\t\tlocal s=math.min(room,middle)','\t\tlocal function ',
'''		if model then model.Visible=true end
''') if False else None
# This confirmation path originally found an authored Viewport only; native images use the same reserved card.
once('local model=hero and hero:FindFirstChild("SampleAccessory",true)','local model=nil -- copy art stays on its own card; never fit it as a 3D model')
once('\t\tlocal function discardLive(t)\n\t\t\tif t.vp then',
'''		local function discardLive(t)
			if t.copyImage then t.copyImage:Destroy();t.copyImage=nil end
			if t.vp then''')
once('''			t.art=row.art
			t.inspect=inspect==true
			local a=row.catalogueId and Catalogue.find(row.catalogueId)''',
'''			t.art=row.art
			t.inspect=inspect==true
			if row.officialCopy then
				local def=row.officialCopy
				assert(OfficialRegistry.byId[row.id]==def)
				if t.artMode~="official image" then
					discardLive(t)
					if t.plate then t.plate:Destroy();t.plate=nil end
					if t.pigment then t.pigment:Destroy();t.pigment=nil end
					t.artMode="official image"
					t.preview:SetAttribute("Artwork","official image")
				end
				t.preview.Visible=true
				t.copyImage=collectibleImage(t.preview,def,t.copyImage)
				local side=math.max(1,math.floor(math.min(w,h)-4))
				box(t.copyImage,math.floor((w-side)/2),math.floor((h-side)/2),side,side)
				return
			elseif t.copyImage then t.copyImage:Destroy();t.copyImage=nil end
			local a=row.catalogueId and Catalogue.find(row.catalogueId)''')
once('return compact(currentStack.total).." VALUE"','return compact(currentStack.total).." CASE-BUX VALUE"')
once('local scopeNote=', 'local scopeNote=') if 'local scopeNote=' in s and s.count('local scopeNote=')==1 else None
assert 'inventory:grantOriginal' not in s and 'referenceRap' not in registry and 'referenceRap' not in thumb
assert s.count('rbxthumb://type=Asset')==1 and ']]>' not in s
mods=b''
for name,body in modules.items():
    ref='RBXOFF'+sha(name.encode())[:28]
    assert ref.encode() not in raw and ']]>' not in body and len(body.encode())<60000
    prop='<Item class="ModuleScript" referent="'+ref+'"><Properties><string name="Name">'+name+'</string><ProtectedString name="Source"><![CDATA['+body+']]></ProtectedString></Properties></Item>'
    mods+=('\n                '+prop).encode()
    (D/(name+'.luau')).write_text(body)
change=s.encode()+raw[e:raw.index(b'</Properties>',e)+len(b'</Properties>')]+mods
block=old.encode()+raw[e:raw.index(b'</Properties>',e)+len(b'</Properties>')]
assert raw.count(block)==1
candidate=raw.replace(block,change,1)
assert candidate.count(change)==1 and candidate.replace(change,block,1)==raw
file=D/'Case Clicker - Main Local Collectible Copy Review.rbxlx'
file.write_bytes(candidate)
(D/'TicketDeckLocalCollectibleCopies.client.luau').write_text(s)
(D/'official-collectible-copies.diff').write_text(''.join(difflib.unified_diff(old.splitlines(keepends=True),s.splitlines(keepends=True),fromfile='fast reel exact',tofile='official-copy detached review')))
report={'sha256':sha(candidate),'place':file.name,'baseline':BASE,'owner_scope':'detached session-local nontransferable and nonpurchasable collectible copies only',
 'asset_identity_canonical_rows':len(items),'tier_counts':tier_count,'verified_roblox_thumbnail_eligible':len(items),'actual_native_render_in_this_build':'not tested',
 'platform_ownership_awards':0,'new_wear_routes':0,'server_changes':0,'roblox_rap_embedded':False,'provisional_value_config_sha256':CAL,
 'import_rows_sha256':DATA,'audit_cover_sha256':COV,'first_party_master_sha256':MASTER,'nested_data_scripts':len(modules),
 'scripts_expected':56+len(modules),'bit_exact_inverse':True}
(D/'official-copies-build-report.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report,indent=2))
