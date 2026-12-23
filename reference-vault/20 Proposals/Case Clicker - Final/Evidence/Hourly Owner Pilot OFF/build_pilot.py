import difflib,hashlib,json,sys,zlib
from pathlib import Path
D=Path('/private/tmp/cc-skip-hourly-pilot');P=Path('~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final')
sys.path.insert(0,str(P/'Evidence'))
import build_v22_release_pass as v22
import build_rc5_v21 as rc5
from build_v23 import patch_scripts
BASE='b1b9d6b061822c7e620ef63e7098f5fde464ae27c6c835627fe2c4725f46f7d5'
B='ServerScriptService/Services/Bootstrap';E='ServerScriptService/Services/EntitlementService'
def one(s,a,b):
    assert s.count(a)==1,(s.count(a),a[:180]);return s.replace(a,b)
def bootstrap(s):
    s=one(s,'local SKIP_TIMED_OFFER_APPROVED = false','''local SKIP_TIMED_OFFER_APPROVED = false
-- A reviewed pilot may use the same pricing, policy, disclosure and receipts.
-- Never open it via an admin grant, client request, player attribute or Studio.
local SKIP_TIMED_OWNER_PILOT = false
local SKIP_TIMED_PILOT_OWNER = 876031042''')
    s=one(s,'local function makeSkipProduct(productId,verified,offers,storeName,timed)','''local function makeSkipProduct(productId,verified,offers,storeName,timed)
	local pilot=timed and SKIP_TIMED_OWNER_PILOT''')
    s=one(s,'offerApproved=offers and ledger~=nil','offerApproved=(offers or pilot) and ledger~=nil')
    s=one(s,'\t\tfixedPrice=timed and SKIP_TIMED_FIXED_PRICE or nil,','''		fixedPrice=timed and SKIP_TIMED_FIXED_PRICE or nil,
		offerPlayer=function(pl) return not pilot or pl.UserId==SKIP_TIMED_PILOT_OWNER end,''')
    s=one(s,'status.oddsAvailable=permanentSkip.enabled or timedSkip.enabled or status.owned','status.oddsAvailable=status.enabled==true or status.timed.enabled==true or status.owned')
    return one(s,'if not selected.enabled then return {ok=false,message="Skip unlock is off sale."} end','if not selected.offerFor(pl) then return {ok=false,message="Skip unlock is off sale."} end')
def service(s):
    a=s.index('function EntitlementService.newSkipUnlock(d)');pre,s=s[:a],s[a:]
    s=one(s,'\tfunction api.status(pl)','''	function api.offerFor(pl)
		return enabled and pl~=nil and (d.offerPlayer==nil or d.offerPlayer(pl)==true)
	end
	function api.status(pl)''')
    s=one(s,'local s = get(pl)\n\t\treturn {\n\t\t\tenabled=enabled,','local s = get(pl)\n\t\tlocal offer=api.offerFor(pl)\n\t\treturn {\n\t\t\tenabled=offer,')
    s=one(s,'fixedPrice=enabled and d.fixedPrice or nil','fixedPrice=offer and d.fixedPrice or nil')
    s=one(s,'priceId=enabled and d.productId or nil','priceId=offer and d.productId or nil')
    s=one(s,'if not enabled or not usableID(d.productId) or not s then','if not api.offerFor(pl) or not usableID(d.productId) or not s then')
    return pre+s
raw=(P/'Backups/Hourly checkout OFF - verified before owner pilot.rbxlx').read_bytes()
assert hashlib.sha256(raw).hexdigest()==BASE
xml=raw.decode();before=v22.manifest(xml);old={k:v[0] for k,v in before.items()};s=old.copy()
s[B]=bootstrap(old[B]);s[E]=service(old[E])
assert all('local '+k in s[B] for k in ('SKIP_PRODUCT_ID = 0','SKIP_OFFER_APPROVED = false','SKIP_TIMED_OFFER_APPROVED = false','SKIP_TIMED_OWNER_PILOT = false','SKIP_TIMED_FIXED_PRICE = 50','SKIP_TIMED_PRODUCT_ID = 3749185044'))
keys=sorted(k for k in s if s[k]!=old[k]);assert set(keys)=={B,E}
result=patch_scripts(xml,before,s);after=v22.manifest(result)
assert len(after)==92 and {k:v[0] for k,v in after.items()}==s and patch_scripts(result,after,old).encode()==raw
rb=D/'Classic Case RNG - Hourly Owner Pilot OFF.rbxlx';rb.write_bytes(result.encode())
assert rc5.extract_sources(rb,D/'place_sources.luau')==92
legacy=v22.manifest((P/'Studio Test Build/Case Clicker - v2.3.6 validation candidate.rbxlx').read_text())
pc='ServerScriptService/Config/PassConfig';lint=s.copy();lint[pc]=legacy[pc][0]
lint_xml=patch_scripts(result,after,lint);v22.lint(lint_xml,v22.manifest(lint_xml),legacy)
sha=hashlib.sha256(rb.read_bytes()).hexdigest()
(D/'changes.diff').write_text(''.join(l for k in keys for l in difflib.unified_diff(old[k].splitlines(True),s[k].splitlines(True),'a/'+k,'b/'+k)))
(D/'manifest.json').write_text(json.dumps({'base':BASE,'sha256':sha,'timedSku':3749185044,'permanentSku':0,'salesEnabled':False,'pilotEnabled':False,'pilotOwnerId':876031042,'fixedRobux':50,'changed':keys,'sources':{k:{'length':len(v.encode()),'crc32':'%08x'%(zlib.crc32(v.encode())&0xffffffff)} for k,v in sorted(s.items())}},indent=2)+'\n')
print(rb,sha,keys,flush=True)
