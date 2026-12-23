import difflib,hashlib,json,sys,zlib
from pathlib import Path
D=Path('/private/tmp/cc-skip-native-off');P=Path('~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final')
sys.path.insert(0,str(P/'Evidence'))
import build_v22_release_pass as v22
import build_rc5_v21 as rc5
from build_v23 import patch_scripts
BASE='8de93fff17c95745ba077d0ba61df53b2811b35a56a7d41a0f08e1dab65ca65a'
B='ServerScriptService/Services/Bootstrap';H='StarterPlayer/StarterPlayerScripts/TicketDeckV4'
def one(s,a,b):
    assert s.count(a)==1,(s.count(a),a[:180]);return s.replace(a,b)
def boot(s):
    s=one(s,'-- Timed offers remain off in this build. A verified SKU is receipt-recognized separately\n-- from offer approval so later suspension does not discard previously paid receipts.',
          '-- The verified hourly SKU is receipt-recognized separately from offer approval,\n-- so later suspension preserves previously paid access and late receipts.')
    s=one(s,'local SKIP_TIMED_FIXED_PRICE = 50','''local SKIP_TIMED_FIXED_PRICE = 50
-- Native passes are externally listed. Do not enable this path or its platform
-- sale unless the website also enforces the same eligibility and disclosure.
local SKIP_NATIVE_OFFER_APPROVED = false
local SKIP_NATIVE_PASS_ID = 2129963654
local SKIP_NATIVE_FIXED_PRICE = 999
local nativeSkip={active=SKIP_NATIVE_OFFER_APPROVED and not isStudio and okMP and MarketplaceService~=nil
	and game.GameId==10791834547 and placeId==119592737653995
	and PassConfig.getPassId(game.GameId,"skip")==SKIP_NATIVE_PASS_ID,prompts=setmetatable({},{__mode="k"})}''')
    s=one(s,'\tstatus.oddsAvailable=status.enabled==true or status.timed.enabled==true or status.owned or status.timed.owned or legacy==true\n\tstatus.eligible=skipPolicyProvider.status(pl).eligible','''	status.eligible=skipPolicyProvider.status(pl).eligible
	if nativeSkip.active and pl then
		status.enabled=true
		status.priceId=SKIP_NATIVE_PASS_ID
		status.fixedPrice=SKIP_NATIVE_FIXED_PRICE
		status.quoteKind="gamePass"
		status.waiting=nativeSkip.prompts[pl]==true
		status.ready=skipCurrent(pl)~=nil and status.timed.known and not status.timed.waiting and not status.waiting
	end
	status.oddsAvailable=status.enabled==true or status.timed.enabled==true or status.owned or status.timed.owned or legacy==true''')
    s=one(s,'local promptByPlayer=setmetatable({},{__mode="k"})','''local promptByPlayer=setmetatable({},{__mode="k"})
function nativeSkip.request(pl,version,confirmedPrice)
	local function deny(message) return {ok=false,message=message} end
	if not nativeSkip.active then return deny("Permanent Skip is off sale.") end
	if confirmedPrice~=SKIP_NATIVE_FIXED_PRICE then return deny("The confirmed price must be 999 Robux.") end
	local p=skipCurrent(pl)
	local function valid()
		return p~=nil and skipCurrent(pl)==p and type(version)=="string"
			and version==LootRng.skipOddsVersion(p.upgrades.luck or 0) and skipPolicyProvider.canOpen(pl)
	end
	if not valid() then return deny("Review your current case odds first.") end
	if entitlements:_rawOwned(pl.UserId,"skip") or permanentSkip.status(pl).owned then
		return deny("Skip is already permanently unlocked.")
	end
	local ownsNow=MarketplaceService:UserOwnsGamePassAsync(pl.UserId,SKIP_NATIVE_PASS_ID)
	if ownsNow~=false then return deny("Already owned or Roblox ownership is unavailable.") end
	local policy=game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(pl)
	local verified=os.clock()
	if type(policy)~="table" or policy.ArePaidRandomItemsRestricted~=false or not valid() then
		return deny("Permanent Skip is unavailable for your account.")
	end
	local info=MarketplaceService:GetProductInfoAsync(SKIP_NATIVE_PASS_ID,Enum.InfoType.GamePass)
	if type(info)~="table" or info.IsForSale~=true or info.PriceInRobux~=SKIP_NATIVE_FIXED_PRICE
		or (info.TargetId~=nil and info.TargetId~=SKIP_NATIVE_PASS_ID) or not valid() or os.clock()-verified>=15 then
		return deny("Roblox did not verify the 999 Robux offer.")
	end
	-- Retain the current-session latch on ambiguous native errors; a reconnect
	-- clears the latch and rechecks real ownership before another native prompt.
	nativeSkip.prompts[pl]=true
	pushEntitlements(pl.UserId,entitlements:getEntitlements(pl.UserId))
	if not valid() or os.clock()-verified>=15 then
		nativeSkip.prompts[pl]=nil
		pushEntitlements(pl.UserId,entitlements:getEntitlements(pl.UserId))
		return deny("Permanent Skip is unavailable for your account.")
	end
	MarketplaceService:PromptGamePassPurchase(pl,SKIP_NATIVE_PASS_ID)
	return {ok=true,message="Roblox purchase prompt opened."}
end''')
    s=one(s,'''	local selected=kind=="timed" and timedSkip or permanentSkip
	if not selected.offerFor(pl) then return {ok=false,message="Skip unlock is off sale."} end
	if not skipCurrent(pl) or promptByPlayer[pl] then return {ok=false,message="Wait for the current purchase."} end
	local a,b=permanentSkip.status(pl),timedSkip.status(pl)
	if (permanentSkip.configured and (not a.known or a.waiting))
		or (timedSkip.configured and (not b.known or (selected~=timedSkip and b.waiting))) then
		return {ok=false,message="A prior purchase needs verification. Do not pay again if charged."}
	end
	promptByPlayer[pl]=true
	local ok,result=pcall(selected.request,pl,version,confirmedPrice)''','''	local native=kind=="permanent"
	local selected=kind=="timed" and timedSkip or permanentSkip
	if (native and not nativeSkip.active) or (not native and not selected.offerFor(pl)) then
		return {ok=false,message="Skip unlock is off sale."}
	end
	if not skipCurrent(pl) or promptByPlayer[pl] or nativeSkip.prompts[pl] then
		return {ok=false,message="Wait for the current purchase."}
	end
	local a,b=permanentSkip.status(pl),timedSkip.status(pl)
	if (permanentSkip.configured and (not a.known or a.waiting))
		or (timedSkip.configured and (not b.known or (selected~=timedSkip and b.waiting))) then
		return {ok=false,message="A prior purchase needs verification. Do not pay again if charged."}
	end
	promptByPlayer[pl]=true
	local ok,result=pcall(native and nativeSkip.request or selected.request,pl,version,confirmedPrice)''')
    s=one(s,'\t\t\t\tentitlements:handlePurchaseFinished(player.UserId, passId, wasPurchased)','''				local nativeClosed=passId==SKIP_NATIVE_PASS_ID and nativeSkip.prompts[player]==true
				if nativeClosed then nativeSkip.prompts[player]=nil end
				entitlements:handlePurchaseFinished(player.UserId, passId, wasPurchased)
				if nativeClosed and wasPurchased~=true then
					pushEntitlements(player.UserId,entitlements:getEntitlements(player.UserId))
				end''')
    return s
def hud(s):
    s=one(s,'local function quote(id,fixedPrice)','local function quote(id,fixedPrice,quoteKind)')
    s=one(s,'local ok,info=pcall(m.GetProductInfoAsync,m,id,Enum.InfoType.Product)','local ok,info=pcall(m.GetProductInfoAsync,m,id,if quoteKind=="gamePass" then Enum.InfoType.GamePass else Enum.InfoType.Product)')
    s=one(s,'local v=quote(id,plan.fixedPrice)','local v=quote(id,plan.fixedPrice,plan.quoteKind)')
    s=one(s,'local confirmed=quote(requestedId,plan.fixedPrice)','local confirmed=quote(requestedId,plan.fixedPrice,plan.quoteKind)')
    return s
raw=(P/'Backups/Global Hourly Skip - verified before native permanent OFF.rbxlx').read_bytes()
assert hashlib.sha256(raw).hexdigest()==BASE
xml=raw.decode();before=v22.manifest(xml);old={k:v[0] for k,v in before.items()};s=old.copy();s[B]=boot(old[B]);s[H]=hud(old[H])
pc='ServerScriptService/Config/PassConfig'
assert 'id = 2129963654, onSale = false' in s[pc]
assert all(x in s[B] for x in ('SKIP_NATIVE_OFFER_APPROVED = false','SKIP_NATIVE_FIXED_PRICE = 999','SKIP_PRODUCT_ID = 0','SKIP_OFFER_APPROVED = false','SKIP_TIMED_OFFER_APPROVED = true','SKIP_TIMED_FIXED_PRICE = 50'))
result=patch_scripts(xml,before,s);after=v22.manifest(result)
assert len(after)==92 and {k:v[0] for k,v in after.items()}==s and patch_scripts(result,after,old).encode()==raw
rb=D/'Classic Case RNG - Native Permanent Skip OFF.rbxlx';rb.write_bytes(result.encode())
sha=hashlib.sha256(rb.read_bytes()).hexdigest()
print(rb,sha,flush=True)
assert rc5.extract_sources(rb,D/'place_sources.luau')==92
keys=sorted(k for k in s if s[k]!=old[k]);assert set(keys)=={B,H}
(D/'changes.diff').write_text(''.join(l for k in keys for l in difflib.unified_diff(old[k].splitlines(True),s[k].splitlines(True),'a/'+k,'b/'+k)))
(D/'manifest.json').write_text(json.dumps({'base':BASE,'sha256':sha,'timedSku':3749185044,'nativePassId':2129963654,'permanentProductId':0,'globalHourlyOfferEnabled':True,'nativePermanentOfferEnabled':False,'nativeFixedRobux':999,'timedFixedRobux':50,'changed':keys,'sources':{k:{'length':len(v.encode()),'crc32':'%08x'%(zlib.crc32(v.encode())&0xffffffff)} for k,v in sorted(s.items())}},indent=2)+'\n')
for side,v in (('base',old),('new',s)):
    folder=D/('lsp-'+side);folder.mkdir(exist_ok=True)
    for k in keys:(folder/(k.split('/')[-1]+'.luau')).write_text(v[k])
legacy=v22.manifest((P/'Studio Test Build/Case Clicker - v2.3.6 validation candidate.rbxlx').read_text())
lint=s.copy();lint[pc]=legacy[pc][0]
lint_xml=patch_scripts(result,after,lint);v22.lint(lint_xml,v22.manifest(lint_xml),legacy)
