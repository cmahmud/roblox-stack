import hashlib, json, pathlib, re, sys, zipfile
baseline, candidate, archive = map(pathlib.Path,sys.argv[1:])
a,b=baseline.read_bytes(),candidate.read_bytes()
target=b'RBXTD31160AEB3714594B8B95419981104F0'
def remove_script(blob):
    anchor=blob.find(b'referent="'+target+b'"')
    assert anchor!=-1, "Ticket Deck script target missing"
    start=blob.index(b'<![CDATA[',blob.index(b'<ProtectedString name="Source">',anchor))
    end=blob.index(b']]></ProtectedString>',start)
    assert start<end
    return blob[:start]+blob[end:],blob[start:end]
a_fixed,a_script=remove_script(a); b_fixed,b_script=remove_script(b)
assert a_fixed==b_fixed, "Unexpected differences outside Ticket Deck client"
assert a_script!=b_script
for prohibited in (b'assetdelivery.roblox.com',b'apis.roblox.com/marketplace-sales',b'GetProductInfoAsync',b'SearchCatalogAsync',b'InsertService',b'rbxthumb://type=Asset'):
    assert b_script.count(prohibited)<=a_script.count(prohibited), prohibited
with zipfile.ZipFile(archive) as z:
    names=z.namelist()
    places=[n for n in names if n.endswith(".rbxlx")]
    assert len(places)==1 and z.testzip() is None
    assert z.read(places[0])==b
print(json.dumps({
    "baselineSha256":hashlib.sha256(a).hexdigest(),
    "buildSha256":hashlib.sha256(b).hexdigest(),
    "zipSha256":hashlib.sha256(archive.read_bytes()).hexdigest(),
    "baselineBytes":len(a),"buildBytes":len(b),
    "sameOutsideTicketDeckClient":True,"archiveRoundTrip":True,"noNewPlatformAssetFetchPath":True,
},indent=2))
