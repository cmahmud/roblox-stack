"""Compare authorised catalogue metadata to build sources. Read-only; stdout evidence."""
import datetime, hashlib, json, re, sys
from pathlib import Path
P=Path(sys.argv[1])
rows=json.loads(P.read_text())
assert isinstance(rows,list) and len(rows)>0
seen=set()
cnt={}
sources={}
dated=positive=officialCreator=0
for n,r in enumerate(rows,1):
    why=f"research row {n}"
    assert isinstance(r,dict), why
    decimal=r.get('robloxAssetId')
    assert isinstance(decimal,str) and re.fullmatch('[1-9][0-9]*',decimal), (why,'asset decimal text',decimal)
    key=r.get('id')
    assert key=='roblox:'+decimal and key not in seen, (why,'identity',key)
    seen.add(key)
    assert isinstance(r.get('name'),str) and r['name'].strip(), (why,'name')
    assert isinstance(r.get('category'),str) and r['category'].strip(), (why,'category')
    status=r.get('status')
    status_key=json.dumps(status,sort_keys=True,ensure_ascii=False)
    cnt[status_key]=1+cnt.get(status_key,0)
    creator=r.get('creator')
    assert creator is not None, (why,'creator provenance')
    assert r.get('creatorId')=='1' and r.get('creatorType')=='User', (why,'not official')
    officialCreator+=1
    release=r.get('releaseDate')
    if release:
        assert isinstance(release,str), (why,'release date type')
        datetime.datetime.fromisoformat(release.replace('Z','+00:00'));dated+=1
    # Unknown marketplace references are not zero or in-game RAP.
    ref=r.get('referenceRap')
    if ref is not None:
        source=r.get('referenceSource')
        assert isinstance(source,str) and source.startswith('https://'), (why,'reference source',source)
        assert type(ref) in (float,int) and ref>=0 and ref%1==0, (why,'reference rap',ref)
        assert r.get('referenceRapObservedUtc'), (why,'reference timestamp')
        datetime.datetime.fromisoformat(r['referenceRapObservedUtc'].replace('Z','+00:00'))
        sources[source.split('/')[2]]=1+sources.get(source.split('/')[2],0)
        positive+=ref>0
    assert r.get('inGameRap') is None and r.get('provisionalRap') is None and r.get('rarity') is None, (why,'unexpected economy')
    assert r.get('availability') is not None and r.get('permission') is not None, (why,'permission availability missing')
    assert r.get('metadataSource') and r.get('observedUtc') and r.get('sourceUrls'), (why,'metadata provenance missing')
    assert r.get('permission')=='research-only'
    assert set(r['rights'])=={'thumbnail','model','equip','mockReward','trade'} and all(v is False for v in r['rights'].values()), (why,'false rights')
    assert r['equipmentCompatibility']=={'R6':'not tested','R15':'not tested'}, (why,'rig evidence')
    for capability in ('thumbnail','thumbnailId','thumbnailUri','meshId','textureId','modelId','equipId','inGameRap','inGameRarity'):
        entry=r.get(capability)
        if isinstance(entry,dict):
            assert not any(entry.get(k) for k in ('enabled','allowed','permitted','uri','id','assetId')), (why,'binding',capability)
        else:
            assert entry is None or entry is False or entry in ('not-tested','untested','not-permitted','unavailable'), (why,'unexpected binding',capability)
build_scalars={}
for p in (Path(x) for x in sys.argv[2:]):
    s=p.read_text()
    loaded={k for k in seen if k in s or 'rbxassetid://'+k.split(':')[1] in s or 'id='+k.split(':')[1]+'&' in s }
    assert not loaded, (p.name,len(loaded),sorted(loaded)[:10])
    build_scalars[p.name]=hashlib.sha256(s.encode()).hexdigest()
print(json.dumps(dict(source=P.name,sha256=hashlib.sha256(P.read_bytes()).hexdigest(),rows=len(rows),
    official_creator_observed=officialCreator,unique_decimal_asset_ids=len(seen),release_date_known=dated,
    positive_reference_rap=positive,reference_sources=sources,status_groups=cnt,studio_bindings=0,source_hashes=build_scalars),indent=2,sort_keys=True))

