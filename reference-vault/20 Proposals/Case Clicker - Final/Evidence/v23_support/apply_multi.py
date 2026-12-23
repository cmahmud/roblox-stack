"""v2.3 release-only Multi-Open patch. Input/output: dict[path, script source]."""
from pathlib import Path
import re
HERE=Path(__file__).resolve().parent
def src(f): return (HERE/f).read_text().strip('\n')
def once(s,a,b):
    assert s.count(a)==1, ('expected exactly once',a[:140],s.count(a))
    return s.replace(a,b,1)
def apply(sources):
    s=sources
    def get(suffix):
        names=[k for k in s if k.endswith('/'+suffix)]
        assert len(names)==1,names
        return names[0]
    k=get('LootRng');s[k]=once(s[k],'return table.freeze(LootRng)',src('roll.luau')+'\n\nreturn table.freeze(LootRng)')
    k=get('InventoryService');a=s[k];a=once(a,'function InventoryService:get(profile, stackId)',src('grant.luau')+'\n\nfunction InventoryService:get(profile, stackId)')
    a=once(a,'\tlocal remainingRow = profile.inventory[stackId]', '''\t-- Inventory sales consume recent award units first; a batch receipt cannot sell them twice.
	local rr=profile.lastReceipt
	if rr and rr.groups then
		for _,g in ipairs(rr.groups) do
			if g[1]==stackId then g[3]=math.min(g[2],(g[3] or 0)+q.qty);break end
		end
	end
	local remainingRow = profile.inventory[stackId]''')
    s[k]=a
    k=get('EconomyService');a=s[k];i=a.index('\tlocal rng = self._rng',a.index('function EconomyService:openCase'));j=a.index('\nfunction EconomyService:buildReelStrip',i);s[k]=a[:i]+src('open.luau')+'\n'+a[j:]
    k=get('NetRouter');a=s[k]
    old='{ stackId = true, qty = true, quoteVersion = true, requestId = true }'
    a=once(a,old,'{ stackId = true, qty = true, quoteVersion = true, requestId = true, receiptId = true }')
    i=a.index('\t\tif not isFiniteInt(payload.stackId)',a.index('elseif endpoint == "Sell"'));j=a.index('\n\t\tif payload.qty',i)
    a=a[:i]+'''		if payload.receiptId~=nil then
			if not isFiniteInt(payload.receiptId) or payload.receiptId<1 or payload.qty~=nil then return P.err(C.INVALID_PAYLOAD) end
			if payload.stackId~=nil and (not isFiniteInt(payload.stackId) or payload.stackId<1) then return P.err(C.INVALID_PAYLOAD) end
		elseif not isFiniteInt(payload.stackId) or payload.stackId<1 then return P.err(C.INVALID_PAYLOAD) end'''+a[j:]
    a=once(a,'\t\t\tlocal ok, errCode, data = self._InventoryService:sell(profile, payload.stackId, payload.qty, payload.quoteVersion)','''			if payload.receiptId then
				local ok,errCode,data=self._InventoryService:sellReceipt(profile,payload.receiptId,payload.stackId,payload.quoteVersion)
				return toResult(self,ok,errCode,data,data)
			end
			local ok, errCode, data = self._InventoryService:sell(profile, payload.stackId, payload.qty, payload.quoteVersion)''')
    s[k]=a
    k=get('Bootstrap');a=s[k]
    a=once(a,'\tbase.ack = ack','''	-- Don't serialize duplicate full result arrays in both the ack and delta.
	if ack.receipt and ack.receipt.groups then
		base.receipt=nil;base.lastReceipt=nil;base.reelStrip=nil;ack.reelStrip=nil
	end
	base.ack = ack''')
    s[k]=a
    k=get('PlayerDataService');a=s[k]
    a=once(a,'\tlocal entry = {\n\t\tid = requestId,\n\t\tcode = response', '''	-- Keep replay-safe IDs, not up to 50 large batch result arrays per player.
	if response and response.data and response.data.batchRows then
		response={ok=true,code=response.code,data={}}
	end
	local entry = {
		id = requestId,
		code = response''')
    s[k]=a
    k=get('TicketDeckV4');a=s[k]
    i=a.index('\t\t\t\tif sold then\n\t\t\t\t\t-- Same housing');j=a.index('\n\t\t\tend,keySize)',i)
    a=a[:i]+'''				-- The receipt presenter has already rebuilt and bound the new reward.
				-- This handler still points at the old controls; never redraw from here.'''+a[j:]
    a=once(a,'\tlocal key = item.catalogueId', '''	local cached=serverItemCache[localId]
	if cached and cached.assetId==assetId and cached.name==nm and cached.rarity==tier and cached.unitValue==unit then return cached end
	local key = item.catalogueId''')
    i=a.index('-- One independent best-effort ContentProvider');j=a.index('local left,right,center=',i);a=a[:i]+src('warm.luau')+'\n'+a[j:]
    a=once(a,'fallback.Visible=not loaded','fallback.Visible=not loaded and expired')
    a=once(a,'caseThumbWarm.winner(sample.entry)','caseThumbWarm.begin(sample.entry,nextStrip,r.groups)')
    a=once(a,'count=count,unit=unit,total=unit*count','count=count,unit=unit,total=r.total or (unit*count)')
    a=once(a,'renderStage=function(w,h)',src('summary.luau')+'''
renderStage=function(w,h)
	if state=="Reward" and serverLastReceipt and serverLastReceipt.groups then
		batchSummary(w,h);return
	end''')
    a=once(a,'applyFrame=nil;event();showReward()','applyFrame=nil;event();if serverLastReceipt and serverLastReceipt.groups then rebuild() else showReward() end')
    a=once(a,'\tif instant then\n\t\tq3OpenLockEnd=0\n\t\tstate="Reward";rebuild();instantCue()', '\tif instant then\n\t\tq3OpenLockEnd=0\n\t\t-- The stream presented this receipt already; never remount the warmed reward here.')
    a=once(a,'\tif type(msg.invRow)=="table" and inventorySurface.rebirthData then', '''	if type(msg.batchRows)=="table" and inventorySurface.rebirthData then
		local invData=inventorySurface.rebirthData()
		if invData then
			for _,row in ipairs(msg.batchRows) do invData:applyServerRow(row) end
			for _,id in ipairs(msg.batchRemoved or {}) do invData:applyServerQuantity(id,0) end
			if inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
		end
	end
	if serverLastReceipt and serverLastReceipt.groups and msg.receiptSale==serverLastReceipt.id then
		for _,g in ipairs(serverLastReceipt.groups) do
			local sold=msg.soldGroups and msg.soldGroups[tostring(g[1])]
			if sold then g[3]=sold end
		end
	end
	if type(msg.invRow)=="table" and inventorySurface.rebirthData then''')
    a=once(a,'\t\tresult(fresh)\n\tend\n\tif isOpening then','\t\tresult(fresh)\n\t\tif state=="Reward" then\n\t\t\tlocal hero=panel:FindFirstChild("Preview"..winner,true)\n\t\t\tif hero then revealPictures(panel,hero,ox,prizeY+headH,middle,room,{[collectibleUri(currentStack.entry)]=true}) end\n\t\tend\n\tend\n\tif isOpening then')
    s[k]=a
    k=get('InventoryService');s[k]=once(s[k],'local still,removed={},{}','local still,removed,soldGroups={},{},{}');s[k]=once(s[k],'g[3]=(g[3] or 0)+n','g[3]=(g[3] or 0)+n;soldGroups[tostring(row.id)]=g[3]');s[k]=once(s[k],'batchRemoved=removed,','batchRemoved=removed,soldGroups=soldGroups,')
    return s
def tests(s):
    s=once(s,'assert(d.invRow and d.invRow.quantity == 3 and d.invRow.id == d.receipt.item.id, "invRow must match granted stack")','''local shown=0;for _,row in ipairs(d.batchRows) do shown+=row.quantity end
	assert(shown==3 and d.batchRows[1].id==d.receipt.item.id, "all independently rolled copies included; rarest first")''')
    s=once(s,'\t-- Partial sell 1 of 3','''	-- This test isolates the absolute-delta presenter, not probability of a triple.
	profile.inventory[stackId].quantity=3
	-- Partial sell 1 of 3''')
    return s

