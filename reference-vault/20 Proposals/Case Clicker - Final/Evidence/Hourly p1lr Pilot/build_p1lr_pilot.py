import difflib,hashlib,json,sys,zlib
from pathlib import Path
D=Path('/private/tmp/cc-skip-hourly-p1lr');P=Path('~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final')
sys.path.insert(0,str(P/'Evidence'))
import build_v22_release_pass as v22
import build_rc5_v21 as rc5
from build_v23 import patch_scripts
BASE='6a31573c14d1a1963daa0850abf761477b8dddbe2a95e8563cde23ed7a0efd2a'
B='ServerScriptService/Services/Bootstrap'
a='local SKIP_TIMED_OWNER_PILOT = false'
b='local SKIP_TIMED_OWNER_PILOT = true'
raw=(P/'Backups/Hourly owner pilot OFF - verified before p1lr enable.rbxlx').read_bytes()
assert hashlib.sha256(raw).hexdigest()==BASE
xml=raw.decode();before=v22.manifest(xml);old={k:v[0] for k,v in before.items()};s=old.copy()
assert s[B].count(a)==1
s[B]=s[B].replace(a,b)
assert all('local '+k in s[B] for k in ('SKIP_PRODUCT_ID = 0','SKIP_OFFER_APPROVED = false','SKIP_TIMED_OFFER_APPROVED = false','SKIP_TIMED_OWNER_PILOT = true','SKIP_TIMED_PILOT_OWNER = 876031042','SKIP_TIMED_FIXED_PRICE = 50','SKIP_TIMED_PRODUCT_ID = 3749185044'))
assert all(x in s[B] for x in ('game.GameId==10791834547 and placeId==119592737653995','not pilot or pl.UserId==SKIP_TIMED_PILOT_OWNER','info.PriceInRobux==SKIP_TIMED_FIXED_PRICE','if not selected.offerFor(pl)'))
result=patch_scripts(xml,before,s);after=v22.manifest(result)
assert len(after)==92 and {k:v[0] for k,v in after.items()}==s and patch_scripts(result,after,old).encode()==raw
rb=D/'Classic Case RNG - Hourly p1lr Pilot.rbxlx';rb.write_bytes(result.encode())
assert rc5.extract_sources(rb,D/'place_sources.luau')==92
sha=hashlib.sha256(rb.read_bytes()).hexdigest()
(D/'changes.diff').write_text(''.join(difflib.unified_diff(old[B].splitlines(True),s[B].splitlines(True),'a/'+B,'b/'+B)))
(D/'manifest.json').write_text(json.dumps({'base':BASE,'sha256':sha,'timedSku':3749185044,'permanentSku':0,'globalOffersEnabled':False,'pilotEnabled':True,'pilotOwnerId':876031042,'fixedRobux':50,'changed':[B],'sources':{k:{'length':len(v.encode()),'crc32':'%08x'%(zlib.crc32(v.encode())&0xffffffff)} for k,v in sorted(s.items())}},indent=2)+'\n')
print(rb,sha,flush=True)
for side,v in (('base',old),('new',s)):
    (D/('lsp-'+side+'.luau')).write_text(v[B])
legacy=v22.manifest((P/'Studio Test Build/Case Clicker - v2.3.6 validation candidate.rbxlx').read_text())
pc='ServerScriptService/Config/PassConfig';lint=s.copy();lint[pc]=legacy[pc][0]
lint_xml=patch_scripts(result,after,lint);v22.lint(lint_xml,v22.manifest(lint_xml),legacy)
