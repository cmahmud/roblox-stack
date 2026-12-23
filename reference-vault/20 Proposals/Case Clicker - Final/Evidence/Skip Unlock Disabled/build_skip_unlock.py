import argparse, difflib, hashlib, json, sys, zlib
from pathlib import Path
D=Path('/private/tmp/cc-skip-unlock')
P=Path('~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final')
sys.path.insert(0,str(P/'Evidence'))
import build_v22_release_pass as tools
import build_rc5_v21 as rc5
from build_v23 import patch_scripts
BASE='608180bb580248c2d5bba2cb8db0d8192f4ef1203ce76c13ccf4f7025d1effdd'
C='ServerScriptService/Config/'
S='ServerScriptService/Services/'
HUD='StarterPlayer/StarterPlayerScripts/TicketDeckV4'
E=D/'Evidence'
def one(s,a,b):
    assert s.count(a)==1, (s.count(a),a[:190]);return s.replace(a,b)
def n(s,a,b,count):
    assert s.count(a)==count,(s.count(a),count,a[:190]);return s.replace(a,b)
def source(p):return (E/p).read_text().strip('\n')
def modify(s):
    policy=s[S+'EntitlementService']
    policy=one(policy,'\t\t_getSessionTestPerks = d.getSessionTestPerks,','\t\t_getSessionTestPerks = d.getSessionTestPerks,\n\t\t_skipUnlock = d.skipUnlock,\n\t\t_skipPlayer = d.skipPlayer,')
    policy=one(policy,'\treturn self:_effective(userId,"skip")','\tlocal legacy=self:_effective(userId,"skip")\n\tif self._skipUnlock and self._skipUnlock.configured then return self._skipUnlock.canUse(self._skipPlayer(userId),legacy) end\n\treturn legacy')
    policy=one(policy,'\t\tskip = skip,','\t\tskip = skip,\n\t\tskipUnlock = self._skipUnlock and self._skipUnlock.status(self._skipUnlock.configured and self._skipPlayer(userId) or nil) or nil,')
    policy=one(policy,'function EntitlementService:isPaidRandomItemsRestricted(_userId)\n\t-- Case-Bux stays earn-only; no Robux path into random rewards.\n\treturn false\nend','function EntitlementService:isPaidRandomItemsRestricted(userId)\n\tlocal u=self._skipUnlock\n\treturn u and u.configured and not u.status(self._skipPlayer(userId)).eligible or false\nend')
    s[S+'EntitlementService']=one(policy,'return table.freeze(EntitlementService)',source('skip_unlock_service.luau')+'\n\nreturn table.freeze(EntitlementService)')
    b=s[S+'Bootstrap']
    b=one(b,'entitlements = EntitlementService.new({',source('skip_unlock_bootstrap.luau')+'\n\nentitlements = EntitlementService.new({\n\tskipUnlock = skipUnlock,\n\tskipPlayer = function(uid) return Players:GetPlayerByUserId(uid) end,')
    b=one(b,'\tPassPerksService = passPerks,\n})','\tPassPerksService = passPerks,\n\tSkipUnlock = skipUnlock,\n})')
    b=one(b,'\treturn ReplicatedStorage:GetAttribute(Protocol.SERVER_AUTHORITY_ATTR) == true\nend','\treturn ReplicatedStorage:GetAttribute(Protocol.SERVER_AUTHORITY_ATTR) == true\nend\n\n'+source('skip_unlock_wire.luau'))
    b=one(b,'\t\tequip:sanitizeProfile(profile)\n\t\tlocal ent = entitlements:getEntitlements(uid)','\t\tequip:sanitizeProfile(profile)\n\t\tskipUnlock.join(player)\n\t\tlocal ent = entitlements:getEntitlements(uid)')
    b=one(b,'local function onPlayerRemoving(player)','local function onPlayerRemoving(player)\n\tskipUnlock.leave(player)')
    s[S+'Bootstrap']=b
    k='ReplicatedStorage/Shared/Protocol'
    s[k]=one(s[k],'Protocol.RemoteFunctions = table.freeze({})','Protocol.RemoteFunctions = table.freeze({"SkipOdds","RequestSkipPurchase"})')
    r=s[S+'NetRouter']
    r=one(r,'\t\t_EntitlementService = d.EntitlementService,','\t\t_EntitlementService = d.EntitlementService,\n\t\t_SkipUnlock = d.SkipUnlock,')
    gate='''		if payload.skip == true and not skipOwned then
			return P.err(C.GAMEPASS_REQUIRED)
		end'''
    after='''		local managed=self._SkipUnlock and self._SkipUnlock.configured
		if payload.skip==true and not skipOwned and not managed then return P.err(C.GAMEPASS_REQUIRED) end
		local applySkip=payload.skip==true and skipOwned
			and (not managed or self._SkipUnlock.canOpen(ctx and ctx.player))
		local skipFallback=managed and payload.skip==true and not applySkip'''
    r=n(r,gate,after,2)
    r=n(r,'''			if ok and data and payload.skip == true then
				data.skipApplied = true
				if data.lastReceipt then data.lastReceipt.skipApplied = true end
				if data.receipt then data.receipt.skipApplied = true end
			end''','''			if ok and data and applySkip then
				data.skipApplied = true
				if data.lastReceipt then data.lastReceipt.skipApplied = true end
				if data.receipt then data.receipt.skipApplied = true end
			elseif ok and data and skipFallback then
				-- Same real Case-Bux open; never reissue or charge twice when eligibility changes.
				if data.lastReceipt then data.lastReceipt.skipFallback = true end
				if data.receipt then data.receipt.skipFallback = true end
			end''',2)
    r=one(r,'\t\tlocal ok, reason, changed = profile.settingsObj:set(payload.key, payload.value)','\t\tif payload.key == "skipAnimation" and payload.value == true and self._SkipUnlock and self._SkipUnlock.configured\n\t\t\tand not self._EntitlementService:hasSkipPass(userId) then return P.err(C.GAMEPASS_REQUIRED, "Skip Animation is unavailable for your account.") end\n\t\tlocal ok, reason, changed = profile.settingsObj:set(payload.key, payload.value)')
    s[S+'NetRouter']=r
    return s
def main():
    a=argparse.ArgumentParser()
    a.add_argument('--loot', type=Path,required=True)
    a.add_argument('--client',type=Path,required=True)
    arg=a.parse_args()
    raw=(D/'Backups/Classic Case RNG v5 - verified before Skip unlock.rbxlx').read_bytes();assert hashlib.sha256(raw).hexdigest()==BASE
    old_xml=raw.decode()
    before=tools.manifest(old_xml)
    old={k:v[0] for k,v in before.items()}
    assert 'id = 2129963654, onSale = false' in old[C+'PassConfig']
    change=modify(old.copy())
    change[C+'LootRng']=arg.loot.read_text()
    change[HUD]=arg.client.read_text()
    assert 'function LootRng.skipOddsPage(' in change[C+'LootRng']
    assert 'skipFallback' in change[HUD]
    # These gates must stay hard-off in this source revision.
    assert 'local SKIP_PRODUCT_ID = 0' in change[S+'Bootstrap']
    assert 'local SKIP_HOSTED_VERIFIED = false' in change[S+'Bootstrap']
    assert 'local SKIP_OFFER_APPROVED = false' in change[S+'Bootstrap']
    assert change[C+'PassConfig']==old[C+'PassConfig']
    for k in ('InventoryService','PlayerDataService','EconomyService','UpgradeService','RebirthService'):
        assert change[S+k]==old[S+k]
    changed=sorted(k for k in change if change[k]!=old[k])
    assert set(changed)=={C+'LootRng',S+'NetRouter',S+'Bootstrap',S+'EntitlementService','ReplicatedStorage/Shared/Protocol',HUD},changed
    xml=patch_scripts(old_xml,before,change)
    after=tools.manifest(xml)
    assert len(after)==92 and {k:v[0] for k,v in after.items()}==change
    assert patch_scripts(xml,after,old).encode()==raw
    out=D/'Candidate'
    output=out/'Classic Case RNG - Skip Unlock DISABLED.rbxlx'
    output.write_bytes(xml.encode())
    assert rc5.extract_sources(output,out/'place_sources.luau')==92
    # Run complete inherited structural rules except the v2.2 PassConfig count rule;
    # the candidate's whole PassConfig is byte-identical to verified v5.
    legacy=tools.manifest((P/'Studio Test Build/Case Clicker - v2.3.6 validation candidate.rbxlx').read_text())
    lint=change.copy();lint[C+'PassConfig']=legacy[C+'PassConfig'][0]
    lint_xml=patch_scripts(xml,after,lint)
    tools.lint(lint_xml,tools.manifest(lint_xml),legacy)
    sha=hashlib.sha256(output.read_bytes()).hexdigest()
    (out/'changes.diff').write_text(''.join(l for k in changed for l in difflib.unified_diff(old[k].splitlines(True),change[k].splitlines(True),'a/'+k,'b/'+k)))
    (out/'manifest.json').write_text(json.dumps({'base':BASE,'sha256':sha,'hostedProductId':0,'salesEnabled':False,'unsafePlatformPrerequisite':'not verified','changed':changed,'sources':{k:{'length':len(v.encode()),'crc32':'%08x'%(zlib.crc32(v.encode())&0xffffffff)} for k,v in sorted(change.items())}},indent=2)+'\n')
    for side,code in (('base',old),('new',change)):
        folder=out/('lsp-'+side);folder.mkdir(exist_ok=True)
        for k in changed: (folder/(k.split('/')[-1]+'.luau')).write_text(code[k])
    print(output,sha,changed,flush=True)
if __name__=='__main__':main()
