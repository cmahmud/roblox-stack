import argparse,difflib,hashlib,json,sys,zlib
from pathlib import Path
D=Path('/private/tmp/cc-skip-hourly-checkout');P=Path('~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final')
sys.path.insert(0,str(P/'Evidence'))
import build_v22_release_pass as v22
import build_rc5_v21 as rc5
from build_v23 import patch_scripts
BASE='5a117e747e0488f262906d450ad2e7e05c615822ae59fcbbc030a7bb7e593a29'
B='ServerScriptService/Services/Bootstrap';E='ServerScriptService/Services/EntitlementService';HUD='StarterPlayer/StarterPlayerScripts/TicketDeckV4';PC='ServerScriptService/Config/PassConfig'
def one(s,a,b):
    assert s.count(a)==1,(s.count(a),a[:180]);return s.replace(a,b)

def edit_boot(s,sku):
    s=one(s,'-- Deliberately hard-off. No new product, catalog visibility or purchase proof.','''-- Timed offers remain off in this build. A verified SKU is receipt-recognized separately
-- from offer approval so later suspension does not discard previously paid receipts.''')
    s=one(s,'local SKIP_TIMED_PRODUCT_ID = 0\nlocal SKIP_TIMED_HOSTED_VERIFIED = false',f'local SKIP_TIMED_PRODUCT_ID = {sku}\nlocal SKIP_TIMED_HOSTED_VERIFIED = {str(sku>0).lower()}')
    s=one(s,'local SKIP_TIMED_OFFER_APPROVED = false','local SKIP_TIMED_OFFER_APPROVED = false\nlocal SKIP_TIMED_FIXED_PRICE = 50')
    s=one(s,'\t\ttimed=timed,','\t\ttimed=timed,\n\t\tfixedPrice=timed and SKIP_TIMED_FIXED_PRICE or nil,')
    s=one(s,'and type(info.PriceInRobux)=="number" and info.PriceInRobux>0','''and type(info.PriceInRobux)=="number"
				and (if timed then info.PriceInRobux==SKIP_TIMED_FIXED_PRICE else info.PriceInRobux>0)''')
    s=one(s,'\tstatus.oddsAvailable=permanentSkip.enabled or timedSkip.enabled or status.owned or status.timed.owned','''	local legacy=skipUnlock.configured and pl~=nil and entitlements~=nil and entitlements:_effective(pl.UserId,"skip")
	status.oddsAvailable=permanentSkip.enabled or timedSkip.enabled or status.owned or status.timed.owned or legacy==true''')
    s=one(s,'_rf.RequestSkipPurchase.OnServerInvoke=function(pl,version,kind)','_rf.RequestSkipPurchase.OnServerInvoke=function(pl,version,kind,confirmedPrice)')
    s=one(s,'\tif (permanentSkip.configured and (not a.known or a.waiting)) or (timedSkip.configured and (not b.known or b.waiting)) then','''	if (permanentSkip.configured and (not a.known or a.waiting))
		or (timedSkip.configured and (not b.known or (selected~=timedSkip and b.waiting))) then''')
    s=one(s,'local ok,result=pcall(selected.request,pl,version)','local ok,result=pcall(selected.request,pl,version,confirmedPrice)')
    s=one(s,'''	-- PromptProductPurchaseFinished(false) is ambiguous and has no intent ID.
	-- Never clear a possibly charged reservation from that event or a timeout.''','''	-- Roblox documents this signal as a prompt closure, not a receipt. It only
	-- releases the same-server timed UI latch. The persisted cooldown, purchase
	-- log and grant never depend on this Boolean or on observing this signal.
	if timedSkip.enabled then
		MarketplaceService.PromptProductPurchaseFinished:Connect(function(uid,sku)
			if sku~=SKIP_TIMED_PRODUCT_ID then return end
			local pl=Players:GetPlayerByUserId(uid)
			if pl then timedSkip.promptClosed(pl) end
		end)
	end''')
    return s

def edit_service(s):
    a=s.index('function EntitlementService.newSkipUnlock(d)'); pre,s=s[:a],s[a:]
    s=one(s,'\tlocal DURATION=3600','\tlocal DURATION=3600\n\tlocal TIMED_RETRY_SECONDS=30')
    s=one(s,'\tlocal function get(pl)','''	local function blockedIntent(record)
		local intent=record and record.intent
		-- Prior timed candidates stored no expiry. They never sold products;
		-- ignore that legacy timed intent for retry, but never delete credit.
		return intent~=nil and (not timed or (intent.retryAfter or 0)>d.unix())
	end
	local function get(pl)''')
    s=one(s,'\t\tif timed then\n\t\t\tif record.purchaseId~=nil then return nil end','''		if timed then
			if record.intent and record.intent.retryAfter~=nil and not usableID(record.intent.retryAfter) then return nil end
			if record.purchaseId~=nil then return nil end''')
    s=one(s,'or previous.expiresAt~=status.expiresAt then','or previous.expiresAt~=status.expiresAt\n\t\t\tor previous.retryAt~=status.retryAt or previous.promptOpen~=status.promptOpen then')
    s=one(s,'\tlocal function signalExpiry(pl,s)','''	local function signalRetry(pl,s)
		local intent=timed and s.record and s.record.intent
		local at=intent and intent.retryAfter
		if not at or at<=d.unix() or s.retryTimer==at then return end
		s.retryTimer=at
		d.delay(at-d.unix(),function()
			if get(pl)~=s or s.retryTimer~=at then return end
			s.retryTimer=nil
			statusChanged(pl,s)
			signalRetry(pl,s)
		end)
	end
	local function signalExpiry(pl,s)''')
    s=one(s,'\t\t\tsignalExpiry(pl,s)\n\t\t\tlocal function advance','\t\t\tsignalExpiry(pl,s)\n\t\t\tsignalRetry(pl,s)\n\t\t\tlocal function advance')
    s=one(s,'\t\t\t\tif not s.record then\n\t\t\t\t\tlocal loaded, newer','\t\t\t\tif timed or not s.record then\n\t\t\t\t\tlocal loaded, newer')
    s=one(s,'\t\t\t\t\tif not s.record then s.record = loaded and decode(newer) or nil end','''					local latest=loaded and decode(newer) or nil
					if latest and (not s.record or (timed and (latest.receiptCount or 0)>(s.record.receiptCount or 0))) then
						s.record=latest
					end''')
    s=one(s,'\t\t\t\tsignalExpiry(pl,s)\n\t\t\t\tif get(pl)','\t\t\t\tsignalExpiry(pl,s)\n\t\t\t\tsignalRetry(pl,s)\n\t\t\t\tif get(pl)')
    s=one(s,'\t\t\tready=s ~= nil and canReserve(s.record) and s.record.intent == nil and not s.prompting,','''			ready=s ~= nil and canReserve(s.record) and not blockedIntent(s.record) and not s.platformPrompt and not s.prompting,
			promptOpen=timed and s~=nil and s.platformPrompt==true,
			retryAt=timed and s and blockedIntent(s.record) and s.record.intent.retryAfter or nil,
			fixedPrice=enabled and d.fixedPrice or nil,''')
    s=one(s,'''			awaitingReview=s ~= nil and s.record ~= nil and s.record.intent ~= nil,
			waiting=s ~= nil and s.record ~= nil and s.record.intent ~= nil,''','''			awaitingReview=s ~= nil and not timed and blockedIntent(s.record),
			waiting=s ~= nil and (blockedIntent(s.record) or s.platformPrompt==true),''')
    s=one(s,'\tfunction api.request(pl, version)','''	function api.promptClosed(pl)
		local s=get(pl)
		if not timed or not s or not s.platformPrompt then return end
		s.platformPrompt=nil
		statusChanged(pl,s)
	end
	function api.request(pl, version, confirmedPrice)''')
    s=one(s,'\t\tif s.record and s.record.intent then return deny("A prior purchase needs verification. Do not pay again; contact support if charged.") end','''		if timed and (d.fixedPrice~=50 or confirmedPrice~=d.fixedPrice) then return deny("The confirmed price must be 50 Robux.") end
		if timed and s.platformPrompt then return deny("Close the Roblox purchase prompt first. If it is already closed, rejoin.") end
		if blockedIntent(s.record) then
			if timed then return deny("Wait briefly before opening another Roblox purchase prompt.") end
			return deny("A prior purchase needs verification. Do not pay again; contact support if charged.")
		end''')
    s=one(s,'\t\t\tif not canReserve(current) or current.intent then return nil end','''			if not canReserve(current) or blockedIntent(current) then return nil end''')
    s=one(s,'nextRecord.intent={id=intentID,disclosure=version}','nextRecord.intent={id=intentID,disclosure=version,retryAfter=timed and (d.unix()+TIMED_RETRY_SECONDS) or nil}')
    s=one(s,'\t\ts.record=record\n\t\tif get(pl)~=s','\t\ts.record=record\n\t\tsignalRetry(pl,s)\n\t\tif get(pl)~=s')
    s=one(s,'\t\tlocal prompted=pcall(d.prompt,pl,d.productId)','''		if timed then s.platformPrompt=true end
		local prompted=pcall(d.prompt,pl,d.productId)''')
    s=one(s,'\t\tif not prompted then return finish(false,"The purchase could not be confirmed. Check your purchases before retrying.") end','''		if not prompted then
			return finish(false,if timed then "Roblox checkout did not respond. Check for a charge and rejoin before trying again."
				else "The purchase could not be confirmed. Check your purchases before retrying.")
		end''')
    s=one(s,'return {schema=1,expiresAt=deadline,receipts=receipts,receiptCount=(current.receiptCount or 0)+1}', '''-- Receipts are not tied to a checkout nonce. A late receipt cannot
				-- release a more recent prompt or wipe its retry cooldown.
				return {schema=1,expiresAt=deadline,receipts=receipts,receiptCount=(current.receiptCount or 0)+1,intent=current.intent}''')
    s=one(s,'s.record=record;statusChanged(pl,s);signalExpiry(pl,s)','s.record=record;statusChanged(pl,s);signalExpiry(pl,s);signalRetry(pl,s)')
    return pre+s

def edit_hud(s):
    s=one(s,'local function quote(id)','local function quote(id,fixedPrice)')
    s=one(s,'and type(info.PriceInRobux)=="number" and info.PriceInRobux>0 then','and type(info.PriceInRobux)=="number" and info.PriceInRobux>0\n\t\t\tand (fixedPrice==nil or info.PriceInRobux==fixedPrice) then')
    s=one(s,'\tfunction NetRE.SkipHasOffers()','''	local function checkoutStatus()
		local timed=offers().timed
		if timed and timed.promptOpen then return "Close the Roblox prompt first (rejoin if needed)." end
		if timed and type(timed.retryAt)=="number" then
			return ("Checkout cooldown · %ds"):format(math.max(0,math.ceil(timed.retryAt-os.time())))
		end
		return "Waiting for Roblox to confirm"
	end
	function NetRE.SkipHasOffers()''')
    s=one(s,'elseif waiting() then label.Text="Waiting for Roblox to confirm"','elseif waiting() then label.Text=checkoutStatus()')
    s=one(s,'elseif pending then offerState.Text="Waiting for Roblox to confirm"','elseif pending then offerState.Text=checkoutStatus()')
    s=one(s,'local v=quote(id)','local v=quote(id,plan.fixedPrice)')
    s=one(s,'local confirmed=quote(requestedId)','local confirmed=quote(requestedId,plan.fixedPrice)')
    s=one(s,'pcall(rf.InvokeServer,rf,shownVersion,offer.key)','pcall(rf.InvokeServer,rf,shownVersion,offer.key,shownPrice)')
    s=one(s,'version=nil;status.Text=if ok and type(v)=="table"','status.Text=if ok and type(v)=="table"')
    return s

a=argparse.ArgumentParser()
a.add_argument('--verified-hourly-sku',type=int,default=0,help='Receipting and policy only, after verifying the real Roblox SKU remains Unlisted/off-sale. This never enables offers.')
arg=a.parse_args()
assert 0<=arg.verified_hourly_sku<2**53 and arg.verified_hourly_sku not in (2129963654,2132591154,2129035517,2132009742)
raw=(P/'Backups/Private staged Skip OFF - verified before hourly checkout.rbxlx').read_bytes()
assert hashlib.sha256(raw).hexdigest()==BASE
xml=raw.decode();before=v22.manifest(xml);old={k:v[0] for k,v in before.items()};s=old.copy()
s[B]=edit_boot(old[B],arg.verified_hourly_sku);s[E]=edit_service(old[E]);s[HUD]=edit_hud(old[HUD])
assert all('local '+k in s[B] for k in ('SKIP_PRODUCT_ID = 0','SKIP_HOSTED_VERIFIED = false','SKIP_OFFER_APPROVED = false','SKIP_TIMED_OFFER_APPROVED = false','SKIP_TIMED_FIXED_PRICE = 50'))
assert 'id = 2129963654, onSale = false' in s[PC]
keys=sorted(k for k in s if s[k]!=old[k]);assert set(keys)=={B,E,HUD}
result=patch_scripts(xml,before,s);after=v22.manifest(result)
assert len(after)==92 and {k:v[0] for k,v in after.items()}==s and patch_scripts(result,after,old).encode()==raw
out=D/'Candidate';rb=out/'Classic Case RNG - Hourly Skip Checkout OFF.rbxlx';rb.write_bytes(result.encode())
assert rc5.extract_sources(rb,out/'place_sources.luau')==92
legacy=v22.manifest((P/'Studio Test Build/Case Clicker - v2.3.6 validation candidate.rbxlx').read_text())
lint=s.copy();lint[PC]=legacy[PC][0]
lint_xml=patch_scripts(result,after,lint);v22.lint(lint_xml,v22.manifest(lint_xml),legacy)
sha=hashlib.sha256(rb.read_bytes()).hexdigest()
(out/'changes.diff').write_text(''.join(l for k in keys for l in difflib.unified_diff(old[k].splitlines(True),s[k].splitlines(True),'a/'+k,'b/'+k)))
(out/'manifest.json').write_text(json.dumps({'base':BASE,'sha256':sha,'timedSku':arg.verified_hourly_sku,'permanentSku':0,'salesEnabled':False,'fixedRobux':50,'retrySeconds':30,'changed':keys,'sources':{k:{'length':len(v.encode()),'crc32':'%08x'%(zlib.crc32(v.encode())&0xffffffff)} for k,v in sorted(s.items())}},indent=2)+'\n')
for side,v in (('base',old),('new',s)):
    folder=out/('lsp-'+side);folder.mkdir(exist_ok=True)
    for k in keys: (folder/(k.split('/')[-1]+'.luau')).write_text(v[k])
print(rb,sha,keys,flush=True)
