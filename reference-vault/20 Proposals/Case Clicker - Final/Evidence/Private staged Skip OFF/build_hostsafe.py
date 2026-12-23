import difflib, hashlib, json, sys, zlib
from pathlib import Path
D=Path('/private/tmp/cc-skip-hostsafe');P=Path('~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final')
sys.path.insert(0,str(P/'Evidence'))
import build_v22_release_pass as v22
import build_rc5_v21 as rc5
from build_v23 import patch_scripts
BASE='7df1c546f8ec044af78f40f14e4a38b72587365ea5a92819665e3835785737fa'
B='ServerScriptService/Services/Bootstrap';HUD='StarterPlayer/StarterPlayerScripts/TicketDeckV4'
def one(s,a,b):
    assert s.count(a)==1, (s.count(a),a[:180]);return s.replace(a,b)
raw=(D/'Backups/Timed Skip OFF - verified before hosted display.rbxlx').read_bytes()
assert hashlib.sha256(raw).hexdigest()==BASE
xml=raw.decode();before=v22.manifest(xml);old={k:v[0] for k,v in before.items()};s=old.copy()
b=one(s[B],'\tstatus.timed=timedSkip.status(pl)','''	status.timed=timedSkip.status(pl)
	-- No disabled hosted endpoint is advertised. Existing paid access keeps
	-- read-only odds even if its SKU goes off sale; Studio is read-only.
	status.oddsAvailable=permanentSkip.enabled or timedSkip.enabled or status.owned or status.timed.owned''')
b=one(b,'if not isStudio and not skipUnlock.configured then return {ok=false,message="Odds Details is unavailable."} end','if not isStudio and not skipUnlock.status(pl).oddsAvailable then return {ok=false,message="Odds Details is unavailable."} end')
s[B]=b
h=one(s[HUD],'\tfunction NetRE.SkipDetails(anchor,caseId,quantity,mayBuy)','''	function NetRE.SkipOddsVisible()
		return RS:IsStudio() or offers().oddsAvailable==true
	end
	function NetRE.SkipDetails(anchor,caseId,quantity,mayBuy)
		if not NetRE.SkipOddsVisible() then return end''')
h=one(h,'local details=key(paper,"CaseOddsDetails","Odds",w-99,4,49,38,C("DBE9F4"),ink,function()\n\t\tif guarded() then NetRE.SkipDetails(paper,index,qNow().count or 1,false) end\n\tend,14)','''if NetRE.SkipOddsVisible() then
		key(paper,"CaseOddsDetails","Odds",w-99,4,49,38,C("DBE9F4"),ink,function()
			if guarded() then NetRE.SkipDetails(paper,index,qNow().count or 1,false) end
		end,14)
	end''')
h=one(h,'local function qNow() return openingQuote(field.Text) end\n\tif NetRE.SkipOddsVisible() then','local function qNow() return openingQuote(field.Text) end\n\tif NetRE.SkipOddsVisible() then')
h=one(h,'pad+48,0,w-pad-155,47,w<314','pad+48,0,w-pad-(NetRE.SkipOddsVisible() and 155 or 105),47,w<314')
h=one(h,'bw-101,lineH,math.clamp(lineH*.58','bw-(NetRE.SkipOddsVisible() and 101 or 49),lineH,math.clamp(lineH*.58')
h=one(h,'\tkey(host,"CaseOddsDetails","Odds",bw-94,1,50,lineH,C("DBE9F4"),function() NetRE.SkipDetails(host,index,r.qty,false) end)','\tif NetRE.SkipOddsVisible() then\n\t\tkey(host,"CaseOddsDetails","Odds",bw-94,1,50,lineH,C("DBE9F4"),function() NetRE.SkipDetails(host,index,r.qty,false) end)\n\tend')
h=one(h,'if state=="Reward" then\n\t\tlocal detail=button(top,"CaseOddsDetails")','if state=="Reward" and NetRE.SkipOddsVisible() then\n\t\tlocal detail=button(top,"CaseOddsDetails")')
h=one(h,'''            local st=own and "Permanently unlocked" or temp and "Admin perk" or available and "See current unlock options" or "Unlocks not available yet"''','''            local st=own and "Permanently unlocked" or temp and "Admin perk" or available and "See current unlock options" or "Permanent and 1-hour unlocks unavailable"''')
h=one(h,'''            local controlsY=yy+math.max(d,80)+34;local backW=math.floor(ww*.275)
            action(p,"Back","Back",xx,controlsY,backW,view.hit,shell,back)
            action(p,"SkipUnlockDetails",available and "Case odds & unlock options" or "Case odds & options",xx+backW+5,controlsY,ww-backW-5,view.hit,mint,function()
                NetRE.SkipDetails(p,1,1,true)
            end)''','''            local controlsY=yy+math.max(d,80)+34
            local canShowOdds=NetRE.SkipOddsVisible()
            local backW=canShowOdds and math.floor(ww*.275) or ww
            action(p,"Back","Back",xx,controlsY,backW,view.hit,shell,back)
            if canShowOdds then
                action(p,"SkipUnlockDetails",available and "Case odds & unlock options" or "Case odds & options",xx+backW+5,controlsY,ww-backW-5,view.hit,mint,function()
                    NetRE.SkipDetails(p,1,1,true)
                end)
            end''')
s[HUD]=h
for k in ('SKIP_PRODUCT_ID = 0','SKIP_TIMED_PRODUCT_ID = 0','SKIP_HOSTED_VERIFIED = false','SKIP_TIMED_HOSTED_VERIFIED = false','SKIP_OFFER_APPROVED = false','SKIP_TIMED_OFFER_APPROVED = false'):
    assert 'local '+k in b
keys=sorted(k for k in s if s[k]!=old[k]);assert set(keys)=={B,HUD}
result=patch_scripts(xml,before,s);after=v22.manifest(result)
assert len(after)==92 and {k:v[0] for k,v in after.items()}==s and patch_scripts(result,after,old).encode()==raw
out=D/'Candidate';rb=out/'Classic Case RNG - private staged Skip OFF.rbxlx';rb.write_bytes(result.encode())
assert rc5.extract_sources(rb,out/'place_sources.luau')==92
legacy=v22.manifest((P/'Studio Test Build/Case Clicker - v2.3.6 validation candidate.rbxlx').read_text())
pc='ServerScriptService/Config/PassConfig';lint=s.copy();lint[pc]=legacy[pc][0]
lint_xml=patch_scripts(result,after,lint)
v22.lint(lint_xml,v22.manifest(lint_xml),legacy)
sha=hashlib.sha256(rb.read_bytes()).hexdigest()
(out/'changes.diff').write_text(''.join(l for k in keys for l in difflib.unified_diff(old[k].splitlines(True),s[k].splitlines(True),'a/'+k,'b/'+k)))
(out/'manifest.json').write_text(json.dumps({'base':BASE,'sha256':sha,'timedSku':0,'permanentSku':0,'salesEnabled':False,'changed':keys,'sources':{k:{'length':len(v.encode()),'crc32':'%08x'%(zlib.crc32(v.encode())&0xffffffff)} for k,v in sorted(s.items())}},indent=2)+'\n')
for side,v in (('base',old),('new',s)):
    folder=out/('lsp-'+side);folder.mkdir(exist_ok=True)
    for k in keys: (folder/(k.split('/')[-1]+'.luau')).write_text(v[k])
print(rb,sha,keys,flush=True)
