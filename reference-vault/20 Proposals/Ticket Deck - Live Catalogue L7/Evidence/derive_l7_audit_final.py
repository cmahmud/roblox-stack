from __future__ import annotations
from pathlib import Path
import collections
import csv
from datetime import datetime, timezone
import hashlib
import json
import re
import unicodedata
import xml.etree.ElementTree as ET

BASE = Path('/private/tmp/caseclicker-live-l6-market')
OUT = Path(__file__).resolve().parent
AUDIT = Path.home() / 'ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L6/Catalogue Audit'
PLACE_SHA = '00f18537e268230c81e629713a90b0f89ea7659aa79ad7059b9f52dc23527979'
MASTER_SHA = 'b72c45f3710ec2e82fc266fb8e841cdf11945ffcfbaf6307ef54687980d237df'
RECEIPTS_SHA = 'c0854463665a6a7f98f87d4ff141926c9d3567a393f778555c140953fb0ef42b'
PLACE_FILENAME = 'Ticket Deck v4 - Live Catalogue L7 Final Review.rbxlx'
SOURCE_FILENAME = 'TicketDeckLiveCatalogueL7FinalReview.client.luau'
MAX_EXACT = 2**53 - 1
SHARD_ROWS = 320
RESALE_PREFIX = 'https://economy.roblox.com/v1/assets/'
TYPES = {8:'Hat',18:'Classic face',19:'Gear',41:'Hair',42:'Face accessory',43:'Neck',44:'Shoulder',45:'Front',46:'Back',47:'Waist',
         67:'Jacket',68:'Sweater',72:'Dress or skirt'}
STATUS = {'Limited': 'Limited', 'Limited U': 'Limited U', 'Not limited': 'Catalogue reference',
          'Modern collectible': 'Roblox collectible', 'Unknown': 'Limited class unverified'}
ROLE = {'admin':'admin', 'staff_program':'staff', 'contest_prize':'prize', 'event_prize':'event'}
FAMILIES = {'Dominus', 'Sparkle Time', 'Valkyrie', 'Domino Crown', 'Antlers', 'Clockwork', 'Federation', 'Sword Pack'}
CONFLICTS = {'76059498', '76063110'}

def sha(b):
    return hashlib.sha256(b).hexdigest()

def sealed_file(path, expected):
    b = path.read_bytes()
    assert sha(b) == expected, path
    return b

def checked_text(s, cap):
    assert isinstance(s, str) and 0 < len(s.encode()) <= cap and s.strip() == s and not any(
        unicodedata.category(ch) in {'Cc', 'Cs'} for ch in s), repr(s)
    return s

def exact_id(s):
    return isinstance(s, str) and bool(re.fullmatch(r'[1-9][0-9]*', s)) and int(s) <= MAX_EXACT

def stamp(s):
    assert re.fullmatch(r'\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(?:\.\d{1,6})?Z', s), s
    t = datetime.fromisoformat(s.removesuffix('Z')).replace(tzinfo=timezone.utc)
    assert t.year >= 2020
    return s

def lua(v):
    if v is None: return 'nil'
    if v is True: return 'true'
    if v is False: return 'false'
    if type(v) is int: return str(v)
    assert isinstance(v, str), v
    return json.dumps(v, ensure_ascii=False)

def replace_once(s, old, new):
    assert s.count(old) == 1, old[:120]
    return s.replace(old, new, 1)

raw = sealed_file(OUT/'L6 Release Review 2 - verified backup.rbxlx', PLACE_SHA)
old_src_bytes = (BASE/'TicketDeckLiveCatalogueL6ReleaseReview2.client.luau').read_bytes()
assert raw.count(old_src_bytes) == 1
old_src = old_src_bytes.decode()
begin = old_src.index('local archive=table.freeze({')
end = old_src.index('local function robux(n)', begin)
old_data = old_src[begin:old_src.index('local foldMap=',begin)]
old_types = {}
for ident,native in re.findall(r'table\.freeze\(\{id="([1-9][0-9]*)",[^\n]+?nativeType=([0-9]+)',old_data):
    n = int(native)
    assert old_types.get(ident,n) == n
    old_types[ident]=n
assert len(old_types) == 489
historical_match = re.search(r'local historySeeds=table.freeze\(\{(.*?)\n\}\)', old_src, re.S)
assert historical_match
old_history = set(re.findall(r'\["([0-9]+)"\]', historical_match.group(1)))
assert len(old_history) == 25

master = sealed_file(AUDIT/'Case Clicker - Master Item Catalogue.csv', MASTER_SHA)
receipts = sealed_file(AUDIT/'_work/raw/rap_snapshot.jsonl', RECEIPTS_SHA)
quote_ledger = {}
for line in receipts.decode().splitlines():
    rec = json.loads(line)
    key = (rec['asset_id'],rec['response_sha256'])
    assert key not in quote_ledger
    quote_ledger[key] = rec
seen = {}
discarded = 0
paid = []
roles = collections.Counter()
new_history = {}
types_by_id = {}
statuses_by_id = {}
for rawrow in csv.DictReader(master.decode('utf-8-sig').splitlines(keepends=True)):
    if rawrow['row_type']=='unresolved_historical':
        assert not rawrow['snapshot_rap_robux']
        discarded += 1
        continue
    assert rawrow['row_type']=='verified_official', rawrow['row_type']
    row = rawrow
    ident = row['roblox_asset_id']
    assert exact_id(ident) and row['catalogue_key']=='RBX-'+ident and ident not in seen
    assert row['creator_type']=='User' and row['creator_id']=='1' and row['official_roblox_origin']=='yes'
    assert row['identity_source'].startswith('catalog_search:') or row['identity_source']=='economy_v2_asset_details'
    stamp(row['identity_verified_utc'])
    kind = int(row['asset_type_id'])
    assert kind in TYPES
    retained = ident in old_types
    assert row['baseline_status'] in (('retained','retained_corrected') if retained else ('new',))
    if retained:
        assert old_types[ident] == kind, ident
    types_by_id[ident] = kind
    name = checked_text(row['item_name'], 320)
    alias = checked_text(row['aliases'], 320) if row['aliases'] else None
    family = row['iconic_family'] or None
    assert family is None or family in FAMILIES
    status = STATUS[row['limited_class']]
    statuses_by_id[ident] = row['limited_class']
    off_sale = {'yes':True, 'no':False, 'unknown':None}[row['primary_off_sale']]
    sellers = {'yes':True, 'no':False, 'unknown':None}[row['has_resellers']]
    role = ROLE.get(row['significance_class']) if row['significance_source'].strip() else None
    assert role!='admin' or ident=='10468797'
    if role: roles[role]+=1
    if ident not in old_history and 'footage_frame (exact verified match)' in row['case_clicker_historical_evidence']:
        video, at = row['case_clicker_video_file'],row['case_clicker_timestamp']
        assert re.fullmatch(r'[0-9]+\.mp4',video) and re.fullmatch(r'\d\d:\d\d\.\d\d\d',at)
        new_history[ident] = f'Original footage · V{video.removesuffix(".mp4")} {at}'
    rap = observed = receipt_sha = None
    assert not row['snapshot_quote_effective_utc']
    if row['snapshot_rap_status']=='verified_positive':
        assert status in ('Limited','Limited U') and ident not in CONFLICTS
        rap_s = row['snapshot_rap_robux']
        assert exact_id(rap_s)
        rap = int(rap_s)
        observed = stamp(row['snapshot_retrieved_utc'])
        url = RESALE_PREFIX + ident + '/resale-data'
        receipt_sha = row['snapshot_response_sha256']
        assert re.fullmatch(r'[0-9a-f]{64}', receipt_sha) and row['snapshot_source_url']==url
        rec = quote_ledger[(ident,receipt_sha)]
        assert rec['status']==200 and rec.get('error') is None and type(rec['recentAveragePrice']) is int
        assert (rec['recentAveragePrice'], rec['retrieved_utc'], rec['url'])==(rap,observed,url)
        paid.append(ident)
    else:
        assert not row['snapshot_rap_robux']
    assert (ident in CONFLICTS)==(row['snapshot_rap_status']=='conflicting_data')
    seen[ident]=(ident,name,kind,status,off_sale,sellers,family,retained,alias,role,rap,observed,receipt_sha)
assert (len(seen),len(paid),discarded)==(2573,2320,71)
assert set(old_types) <= set(seen) and len(set(seen)-set(old_types))==2084
assert {k:v for k,v in types_by_id.items() if k in old_types}==old_types
assert set(old_history) <= set(seen)

# Data-only generated modules, split deliberately well below the Studio script editing limit.
def module_xml(name,source):
    ref='RBXL7'+sha(name.encode())[:30]
    assert ref.encode() not in raw and ']]>' not in source
    return ('\n                <Item class="ModuleScript" referent="'+ref+'"><Properties>'
            '<string name="Name">'+name+'</string><ProtectedString name="Source"><![CDATA['
            +source+']]></ProtectedString></Properties></Item>').encode()

all_ids = sorted(seen,key=int)
module_sources = {}
for first in range(0,len(seen),SHARD_ROWS):
    name = f'L7CatalogueData{first//SHARD_ROWS+1:02d}'
    statements = ['-- Generated, data only; catalogue receipt audit is kept with the L7 build.', 'return {']
    for ident in all_ids[first:first+SHARD_ROWS]:
        data = list(seen[ident])
        while data[-1] is None: data.pop()
        statements.append(' {'+','.join(map(lua,data))+'},')
    statements += ['}', '']
    source = '\n'.join(statements)
    assert len(source.encode()) < 100_000
    module_sources[name]=source
data_source = (OUT/'l7-runtime-preamble.luau').read_text()
data_source = replace_once(data_source,'__L7_MODULE_COUNT__',str(len(module_sources)))
s = old_src[:begin] + data_source + old_src[end:]
if new_history:
    first='local historySeeds=table.freeze({\n'
    additions=''.join(f' [{lua(ident)}]={lua(value)},\n' for ident,value in sorted(new_history.items()))
    s=replace_once(s,first,first+additions)

# Legacy roles continue to use their individually scoped type tests. Newly audited roles
# accept only explicit classifications whose source appeared in the pinned master.
start=s.index('local function roleFor(r)')
stop=s.index('local function liveSlice(model)',start)
s=s[:start]+(OUT/'l7-runtime-index-final.luau').read_text()+s[stop:]
start=s.index('local function historicalRows(criteria)')
stop=s.index('local query=""',start)
s=s[:start]+'''local function historicalRows(criteria)
 return indexedRows(criteria,nil,"name")
end
'''+s[stop:]
start=s.index('local documentedSavedPrimaryOff=table.freeze({')
stop=s.index('local roleRefs=table.freeze({',start)
s=s[:start]+s[stop:]
s=replace_once(s,'TicketDeckLiveCatalogueL6','TicketDeckLiveCatalogueL7')
s=replace_once(s,'return r and rigid[r.nativeType] and not knownBrandAssets[tonumber(r.id)]',
'''if not r or not rigid[r.nativeType] or knownBrandAssets[tonumber(r.id)] then return false end
 local archived=indexById[r.id]
 return not archived or archived.gridEligible''')
s=replace_once(s,'if not mediaAllowed(r) or not (savedIdentities[r] or r.nativeVerified==true) then return false end',
'''if not mediaAllowed(r) then return false end
 local archived=indexById[r.id]
 if archived and not archived.gridEligible then return false end
 if r~=archived and r.nativeVerified~=true then return false end''')
s=replace_once(s,'local caption=(r.nativeType==19 and "Gear reference") or "Metadata only"',
'''local caption=(r.nativeType==19 and "Gear reference") or "Metadata only"
 local archived=indexById[r.id]
 if archived and not archived.gridEligible and r.nativeType~=19 then caption=r.category.." reference" end''')
s=replace_once(s,'local function amount(n) return compact and (robux(n):gsub(" Robux$","")) or robux(n) end',
'''local function amount(n) return compact and (robux(n):gsub(" Robux$"," R$")) or robux(n) end''')
s=replace_once(s,'or "No verified saved RAP snapshot",10,26,aw-20,19,11)',
'''or (r.status=="Limited class unverified" and "RAP withheld · source class conflict" or "No verified saved RAP snapshot"),10,26,aw-20,19,11)''')
s=replace_once(s,'observed.observedUtc:sub(1,10).." UTC · Not live"', 'observed.observedUtc:sub(1,10).." "..observed.observedUtc:sub(12,19).." UTC · Not live"')
s=replace_once(s,'Saved prices are dated references, not purchase offers','Saved RAP is dated, not live or a purchase offer')
assert 'GetProductInfoAsync' in s and 'HttpService' not in s and 'script:FindFirstChild' in s
assert len(s.encode()) < 100_000 and ']]>' not in s

mods = b''.join(module_xml(name,body) for name,body in module_sources.items())
source_bytes = s.encode()
old_boundary=old_src_bytes + b']]></ProtectedString>\n                </Properties>'
new_boundary=source_bytes + b']]></ProtectedString>\n                </Properties>' + mods
assert raw.count(old_boundary)==1
prod=raw.replace(old_boundary,new_boundary,1)
assert prod.count(new_boundary)==1 and prod.replace(new_boundary,old_boundary,1)==raw
tree=ET.fromstring(prod)
scripts=[i for i in tree.iter('Item') if i.get('class')=='LocalScript' and i.findtext("Properties/string[@name='Name']")=='TicketDeckV4']
assert len(scripts)==1 and scripts[0].findtext("Properties/ProtectedString[@name='Source']")==s
indexed={i.findtext("Properties/string[@name='Name']"):i.findtext("Properties/ProtectedString[@name='Source']") for i in scripts[0].findall("Item[@class='ModuleScript']") if (i.findtext("Properties/string[@name='Name']") or '').startswith('L7CatalogueData')}
assert indexed==module_sources
assert sum(i.get('class') in ('LocalScript','Script','ModuleScript') for i in tree.iter('Item'))==46+len(module_sources)

(OUT/PLACE_FILENAME).write_bytes(prod)
(OUT/SOURCE_FILENAME).write_text(s)
for name,source in module_sources.items(): (OUT/(name+'.luau')).write_text(source)
report={
 'place': PLACE_FILENAME, 'sha256': sha(prod), 'baseline_sha256': PLACE_SHA, 'master_sha256': MASTER_SHA,
 'receipt_ledger_sha256': RECEIPTS_SHA, 'baseline_byte_inverse_verified': True,
 'retained':len(old_types), 'new_verified':len(set(seen)-set(old_types)), 'verified':len(seen), 'unresolved_excluded':discarded,
 'rap_positive_receipt_matches':len(paid), 'no_rap':len(seen)-len(paid), 'conflicts_without_quote':sorted(CONFLICTS),
 'classic_status_counts':dict(collections.Counter(statuses_by_id.values())),
 'role_counts_from_audit':dict(roles), 'legacy_count':len(old_history)+len(new_history),
 'snapshot_first_utc':min(seen[i][11] for i in paid), 'snapshot_last_utc':max(seen[i][11] for i in paid),
 'catalogue_script_bytes':len(source_bytes), 'expected_script_count':46+len(module_sources),
 'data_module_bytes':{name:len(body.encode()) for name,body in module_sources.items()},
}
(OUT/'l7-final-build-report.json').write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n')
print(json.dumps(report,indent=2))
