import difflib,hashlib,json,sys,zlib
from pathlib import Path
D=Path('/private/tmp/cc-skip-hourly-global');P=Path('~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final')
sys.path.insert(0,str(P/'Evidence'))
import build_v22_release_pass as v22
import build_rc5_v21 as rc5
from build_v23 import patch_scripts
BASE='7e5624159335c1f9b79c30ec5769b65a29492ba83bb3fe870f7c80d46a4bc71b'
B='ServerScriptService/Services/Bootstrap'
flags=[('local SKIP_TIMED_OFFER_APPROVED = false','local SKIP_TIMED_OFFER_APPROVED = true'),
       ('local SKIP_TIMED_OWNER_PILOT = true','local SKIP_TIMED_OWNER_PILOT = false')]
raw=(P/'Backups/Hourly p1lr pilot v10 - verified before global hourly.rbxlx').read_bytes()
assert hashlib.sha256(raw).hexdigest()==BASE
result=raw
for a,b in flags:
    assert result.count(a.encode())==1 and b.encode() not in result
    result=result.replace(a.encode(),b.encode(),1)
rollback=result
for a,b in flags:
    assert rollback.count(b.encode())==1
    rollback=rollback.replace(b.encode(),a.encode(),1)
assert rollback==raw and len(result)==len(raw)
assert all(x.encode() in result for x in ('local SKIP_PRODUCT_ID = 0','local SKIP_OFFER_APPROVED = false','local SKIP_TIMED_FIXED_PRICE = 50','local SKIP_TIMED_PRODUCT_ID = 3749185044'))
rb=D/'Classic Case RNG - Global Hourly Skip.rbxlx';rb.write_bytes(result)
sha=hashlib.sha256(rb.read_bytes()).hexdigest()
print(rb,sha,flush=True)
xml=raw.decode();before=v22.manifest(xml);old={k:v[0] for k,v in before.items()};s=old.copy()
for a,b in flags:
    assert s[B].count(a)==1
    s[B]=s[B].replace(a,b,1)
assert patch_scripts(xml,before,s).encode()==result
assert len(s)==92 and rc5.extract_sources(rb,D/'place_sources.luau')==92
(D/'changes.diff').write_text(''.join(difflib.unified_diff(old[B].splitlines(True),s[B].splitlines(True),'a/'+B,'b/'+B)))
(D/'manifest.json').write_text(json.dumps({'base':BASE,'sha256':sha,'timedSku':3749185044,'permanentSku':0,'globalHourlyOfferEnabled':True,'ownerPilotEnabled':False,'permanentOfferEnabled':False,'fixedRobux':50,'changed':[B],'sources':{k:{'length':len(v.encode()),'crc32':'%08x'%(zlib.crc32(v.encode())&0xffffffff)} for k,v in sorted(s.items())}},indent=2)+'\n')
for side,v in (('base',old),('new',s)):
    (D/('lsp-'+side+'.luau')).write_text(v[B])
legacy=v22.manifest((P/'Studio Test Build/Case Clicker - v2.3.6 validation candidate.rbxlx').read_text())
pc='ServerScriptService/Config/PassConfig';lint=s.copy();lint[pc]=legacy[pc][0]
lint_xml=patch_scripts(xml,before,lint);v22.lint(lint_xml,v22.manifest(lint_xml),legacy)
