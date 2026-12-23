import argparse,difflib,hashlib,json,sys,zlib
from pathlib import Path
D=Path('/private/tmp/cc-skip-timed')
P=Path('~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final')
sys.path.insert(0,str(P/'Evidence'))
import build_v22_release_pass as v22
import build_rc5_v21 as rc5
from build_v23 import patch_scripts
BASE='26b3b5b72be905e45110251ac0be7efc89ba9c3c384e10b045ee613a2e2a77ad'
C='ServerScriptService/Config/';S='ServerScriptService/Services/'
HUD='StarterPlayer/StarterPlayerScripts/TicketDeckV4'
def one(s,a,b):
    assert s.count(a)==1,(s.count(a),a[:220]);return s.replace(a,b)
def service(s):
    s=one(s,'local ttl = 30','''local ttl = 30
	local timed=d.timed == true
	local DURATION=3600
	-- Retain all receipt IDs. Stop new offers well before the DataStore record
	-- limit; no expiry, eviction or refund fiction for known paid receipts.
	local MAX_TIMED_OFFERS=4096
	local function activeExpiry(record)
		return record and record.expiresAt or 0
	end
	local function ownedNow(record)
		return record~=nil and (if timed then activeExpiry(record)>d.unix() else record.purchaseId~=nil)
	end
	local function canReserve(record)
		return record~=nil and (if timed then (record.receiptCount or 0)<MAX_TIMED_OFFERS else not record.purchaseId)
	end''')
    s=one(s,'''		if record.purchaseId ~= nil and not validText(record.purchaseId, 256) then return nil end
		return record''','''		if record.purchaseId ~= nil and not validText(record.purchaseId, 256) then return nil end
		if timed then
			if record.purchaseId~=nil then return nil end
			if record.expiresAt~=nil and not usableID(record.expiresAt) then return nil end
			local previous=record.receipts
			if previous~=nil then
				if type(previous)~="table" or not usableID(record.receiptCount) or record.expiresAt==nil then return nil end
				local count=0
				for id,deadline in pairs(previous) do
					if not validText(id,256) or not usableID(deadline) or deadline>record.expiresAt then return nil end
					count+=1
				end
				if count~=record.receiptCount then return nil end
			elseif record.receiptCount~=nil or record.expiresAt~=nil then
				return nil
			end
		end
		return record''')
    s=one(s,'or previous.ready~=status.ready or previous.awaitingReview~=status.awaitingReview','or previous.ready~=status.ready or previous.awaitingReview~=status.awaitingReview or previous.expiresAt~=status.expiresAt')
    s=one(s,'\tlocal function refresh(pl, s)','''	local function signalExpiry(pl,s)
		if not timed or get(pl)~=s then return end
		local deadline=activeExpiry(s.record)
		if deadline<=d.unix() or s.timer==deadline then return end
		s.timer=deadline
		-- Bound timer length for eventual very large stacks. Exact expiry is still checked per use.
		d.delay(math.min(deadline-d.unix(),3600),function()
			if get(pl)~=s or s.timer~=deadline then return end
			s.timer=nil
			statusChanged(pl,s)
			signalExpiry(pl,s)
		end)
	end
	local function refresh(pl, s)''')
    s=one(s,'\t\t\tstatusChanged(pl, s)\n\t\t\tlocal function advance','\t\t\tstatusChanged(pl, s)\n\t\t\tsignalExpiry(pl,s)\n\t\t\tlocal function advance')
    s=one(s,'\t\t\t\tstatusChanged(pl, s)\n\t\t\t\tif get(pl)', '\t\t\t\tstatusChanged(pl, s)\n\t\t\t\tsignalExpiry(pl,s)\n\t\t\t\tif get(pl)')
    s=one(s,'''			owned=s ~= nil and s.record ~= nil and s.record.purchaseId ~= nil,
			ready=s ~= nil and s.record ~= nil and s.record.intent == nil and not s.prompting,''','''			owned=s ~= nil and ownedNow(s.record),
			ready=s ~= nil and canReserve(s.record) and s.record.intent == nil and not s.prompting,
			expiresAt=timed and s and activeExpiry(s.record)>0 and activeExpiry(s.record) or nil,''')
    s=one(s,'\t\t\tawaitingReview=s ~= nil and s.record ~= nil and s.record.intent ~= nil,','\t\t\tawaitingReview=s ~= nil and s.record ~= nil and s.record.intent ~= nil,\n\t\t\twaiting=s ~= nil and s.record ~= nil and s.record.intent ~= nil,\n\t\t\tknown=s~=nil and s.record~=nil,')
    s=one(s,'if s.prompting or not s.record or s.record.purchaseId or d.legacy(pl) then','if s.prompting or not canReserve(s.record) or d.legacy(pl) then')
    s=one(s,'''			if not current or current.purchaseId or current.intent then return nil end
			return {schema=1,intent={id=intentID,disclosure=version}}''','''			if not canReserve(current) or current.intent then return nil end
			local nextRecord=table.clone(current)
			nextRecord.intent={id=intentID,disclosure=version}
			return nextRecord''')
    s=one(s,'return v and v.intent and v.intent.id==intentID and {schema=1} or nil','''if not v or not v.intent or v.intent.id~=intentID then return nil end
				local nextRecord=table.clone(v)
				nextRecord.intent=nil
				return nextRecord''')
    s=one(s,'''			if current.purchaseId==info.PurchaseId then return current end''','''			if timed then
				local previous=current.receipts or {}
				if previous[info.PurchaseId] then return current end
				-- A valid, distinct timed receipt carries a full 3,600 seconds even if
				-- a disconnect prevented the session from observing the charge. Policy
				-- controls use; it cannot discard a native receipt or shorten its credit.
				local now=d.unix()
				local start=math.max(now,activeExpiry(current))
				if not usableID(now) or start>9007199254740991-DURATION then return nil end
				local deadline=start+DURATION
				local receipts=table.clone(previous)
				receipts[info.PurchaseId]=deadline
				return {schema=1,expiresAt=deadline,receipts=receipts,receiptCount=(current.receiptCount or 0)+1}
			end
			if current.purchaseId==info.PurchaseId then return current end''')
    s=one(s,'''		if not record or record.purchaseId~=info.PurchaseId then return false end''','''		if not record or (if timed then not (record.receipts and record.receipts[info.PurchaseId]) else record.purchaseId~=info.PurchaseId) then return false end''')
    s=one(s,'if s then s.record=record;statusChanged(pl,s) end','if s then s.record=record;statusChanged(pl,s);signalExpiry(pl,s) end')
    s=one(s,"s.record = ok and decode(record) or nil","if not s.record then s.record = ok and decode(record) or nil end")
    s=one(s,"s.record = loaded and decode(newer) or nil","if not s.record then s.record = loaded and decode(newer) or nil end")
    s=one(s,"s.record=record\n\t\tif get(pl)~=s","if timed and s.record and (s.record.receiptCount or 0)>(record.receiptCount or 0) then\n\t\t\treturn finish(false,\"A recent payment was verified. Check your remaining time.\")\n\t\tend\n\t\ts.record=record\n\t\tif get(pl)~=s")
    s=one(s,"if cleared and latest then s.record=decode(latest) end","local restored=cleared and latest and decode(latest) or nil\n\t\t\tif restored and (not timed or not s.record or (restored.receiptCount or 0)>=(s.record.receiptCount or 0)) then s.record=restored end")
    s=one(s,"if s then s.record=record;statusChanged(pl,s);signalExpiry(pl,s) end","if s and (not timed or not s.record or (record.receiptCount or 0)>(s.record.receiptCount or 0)) then\n\t\t\ts.record=record;statusChanged(pl,s);signalExpiry(pl,s)\n\t\tend")
    return s
def bootstrap(s):
    a=s.index('-- Deliberately disabled.')
    b=s.index('entitlements = EntitlementService.new({',a)
    s=s[:a]+(D/'Evidence/skip_timed_bootstrap.luau').read_text().strip('\n')+'\n\n'+s[b:]
    s=one(s,'''_rf.RequestSkipPurchase.OnServerInvoke=function(pl,version)
	return skipUnlock.request(pl,version)
end''','''local promptByPlayer=setmetatable({},{__mode="k"})
_rf.RequestSkipPurchase.OnServerInvoke=function(pl,version,kind)
	if kind~=nil and kind~="permanent" and kind~="timed" then return {ok=false,message="Unknown Skip option."} end
	local selected=kind=="timed" and timedSkip or permanentSkip
	if not selected.enabled then return {ok=false,message="Skip unlock is off sale."} end
	if not skipCurrent(pl) or promptByPlayer[pl] then return {ok=false,message="Wait for the current purchase."} end
	local a,b=permanentSkip.status(pl),timedSkip.status(pl)
	if (permanentSkip.configured and (not a.known or a.waiting)) or (timedSkip.configured and (not b.known or b.waiting)) then
		return {ok=false,message="A prior purchase needs verification. Do not pay again if charged."}
	end
	promptByPlayer[pl]=true
	local ok,result=pcall(selected.request,pl,version)
	promptByPlayer[pl]=nil
	return ok and result or {ok=false,message="The purchase could not be checked. Do not pay again if charged."}
end''')
    s=one(s,'''if skipUnlock.configured and skipLedger and okMP and MarketplaceService then
	MarketplaceService.ProcessReceipt=function(info)
		local ok,done=pcall(skipUnlock.receipt,info)
		if ok and done==true then return Enum.ProductPurchaseDecision.PurchaseGranted end
		if type(info)=="table" and info.ProductId==SKIP_PRODUCT_ID then warn("[SkipUnlock] receipt unresolved; review before enabling offers") end
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end''','''if (permanentSkip.configured or timedSkip.configured) and okMP and MarketplaceService then
	MarketplaceService.ProcessReceipt=function(info)
		local sku=type(info)=="table" and info.ProductId
		local service=sku==SKIP_PRODUCT_ID and permanentSkip.configured and permanentSkip
			or sku==SKIP_TIMED_PRODUCT_ID and timedSkip.configured and timedSkip
		if service then
			local ok,done=pcall(service.receipt,info)
			if ok and done==true then return Enum.ProductPurchaseDecision.PurchaseGranted end
			warn("[SkipUnlock] receipt unresolved; review before enabling offers")
		end
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end''')
    return s
def main():
    a=argparse.ArgumentParser()
    a.add_argument('--client',type=Path,required=True)
    arg=a.parse_args()
    raw=(D/'Backups/Skip Unlock OFF - verified before timed route.rbxlx').read_bytes()
    assert hashlib.sha256(raw).hexdigest()==BASE
    xml=raw.decode()
    before=v22.manifest(xml)
    old={k:v[0] for k,v in before.items()}
    s=old.copy()
    s[S+'Bootstrap']=bootstrap(old[S+'Bootstrap'])
    s[S+'EntitlementService']=service(old[S+'EntitlementService'])
    s[HUD]=arg.client.read_text()
    assert 'id = 2129963654, onSale = false' in s[C+'PassConfig']
    for k in ('SKIP_PRODUCT_ID = 0','SKIP_HOSTED_VERIFIED = false','SKIP_OFFER_APPROVED = false',
              'SKIP_TIMED_PRODUCT_ID = 0','SKIP_TIMED_HOSTED_VERIFIED = false','SKIP_TIMED_OFFER_APPROVED = false'):
        assert 'local '+k in s[S+'Bootstrap']
    keys=sorted(k for k in s if s[k]!=old[k]);assert set(keys)=={S+'Bootstrap',S+'EntitlementService',HUD},keys
    result=patch_scripts(xml,before,s);after=v22.manifest(result)
    assert len(after)==92 and {k:v[0] for k,v in after.items()}==s and patch_scripts(result,after,old).encode()==raw
    output=D/'Candidate'
    rb=output/'Classic Case RNG - Timed Skip DISABLED.rbxlx';rb.write_bytes(result.encode())
    assert rc5.extract_sources(rb,output/'place_sources.luau')==92
    legacy=v22.manifest((P/'Studio Test Build/Case Clicker - v2.3.6 validation candidate.rbxlx').read_text())
    lint=s.copy();lint[C+'PassConfig']=legacy[C+'PassConfig'][0]
    lint_xml=patch_scripts(result,after,lint)
    v22.lint(lint_xml,v22.manifest(lint_xml),legacy)
    sha=hashlib.sha256(rb.read_bytes()).hexdigest()
    (output/'changes.diff').write_text(''.join(l for k in keys for l in difflib.unified_diff(old[k].splitlines(True),s[k].splitlines(True),'a/'+k,'b/'+k)))
    (output/'manifest.json').write_text(json.dumps({'base':BASE,'sha256':sha,'permanentSku':0,'timedSku':0,'salesEnabled':False,'seconds':3600,'plannedRobux':50,'changed':keys,'sources':{k:{'length':len(v.encode()),'crc32':'%08x'%(zlib.crc32(v.encode())&0xffffffff)} for k,v in sorted(s.items())}},indent=2)+'\n')
    for side,code in (('base',old),('new',s)):
        folder=output/('lsp-'+side);folder.mkdir(exist_ok=True)
        for k in keys: (folder/(k.split('/')[-1]+'.luau')).write_text(code[k])
    print(rb,sha,keys,flush=True)
if __name__=='__main__':main()
