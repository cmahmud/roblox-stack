"""Targeted post-review correction. Run on sources after apply_multi.apply."""
from pathlib import Path

HERE=Path(__file__).resolve().parent
def src(f):return (HERE/f).read_text().strip('\n')
def one(s,a,b):
    assert s.count(a)==1, ('review r1 anchor',a[:100],s.count(a))
    return s.replace(a,b,1)
def apply(s):
    def get(name):
        matches=[k for k in s if k.endswith('/'+name)]
        assert len(matches)==1,matches
        return matches[0]
    k=get('InventoryService');a=s[k]
    a=one(a,'\tlocal selections={}\n\tlocal payout=0', '''\tlocal worn={}
	for _,asset in ipairs(profile.equipped or {}) do worn[tostring(asset)]=true end
	local selections={}
	local payout=0''')
    a=one(a,'if n>0 and row and not row.locked and not row.equipped then', '''if n>0 and row and itemId and row.locked then return false,"ITEM_LOCKED" end
			if n>0 and row and not row.locked and not row.equipped and not worn[tostring(row.assetId)] then''')
    a=one(a,'''	if rr and rr.groups then
		for _,g in ipairs(rr.groups) do
			if g[1]==stackId then g[3]=math.min(g[2],(g[3] or 0)+q.qty);break end
		end
	end''','''	if rr then
		if rr.groups then
			for _,g in ipairs(rr.groups) do
				if g[1]==stackId then g[3]=math.min(g[2],(g[3] or 0)+q.qty);break end
			end
		elseif rr.item and rr.item.id==stackId then
			rr.soldQty=math.min(rr.qty,(rr.soldQty or 0)+q.qty)
		end
	end''')
    s[k]=a
    k=get('NetRouter');a=s[k]
    i=a.index('elseif endpoint == "OpenAgain"');j=a.index('elseif endpoint == "Sell"',i)
    p=a[i:j]
    p=one(p,'{ requestId = true, skip = true }','{ requestId = true, skip = true, receiptId = true }')
    p=one(p,'\t\tif payload.skip ~= nil', '''		if payload.receiptId~=nil and (not isFiniteInt(payload.receiptId) or payload.receiptId<1) then
			return P.err(C.INVALID_PAYLOAD)
		end
		if payload.skip ~= nil''')
    p=one(p,'\t\t\tlocal ok, errCode, data = self._EconomyService:openAgain', '''			if payload.receiptId and (not profile.lastReceipt or profile.lastReceipt.id~=payload.receiptId) then
				return P.err(C.STALE_QUOTE)
			end
			local ok, errCode, data = self._EconomyService:openAgain''')
    a=a[:i]+p+a[j:]
    a=one(a,'if not isFiniteInt(payload.receiptId) or payload.receiptId<1 or payload.qty~=nil then', 'if not isFiniteInt(payload.receiptId) or payload.receiptId<1 then')
    a=one(a,'''			if payload.receiptId then
				local ok,errCode,data=self._InventoryService:sellReceipt(profile,payload.receiptId,payload.stackId,payload.quoteVersion)
				return toResult(self,ok,errCode,data,data)
			end''','''			if payload.receiptId then
				local r=profile.lastReceipt
				if not r or r.id~=payload.receiptId then return P.err(C.STALE_QUOTE) end
				if r.groups then
					if payload.qty~=nil then return P.err(C.INVALID_PAYLOAD) end
					local ok,errCode,data=self._InventoryService:sellReceipt(profile,r.id,payload.stackId,payload.quoteVersion)
					return toResult(self,ok,errCode,data,data)
				end
				-- Preserve the original single reward sale rules, but bind it to that exact award.
				if not r.item or r.item.id~=payload.stackId or r.qty~=payload.qty or (r.soldQty or 0)>0 then return P.err(C.STALE_QUOTE) end
			end''')
    s[k]=a
    k=get('PlayerDataService');a=s[k]
    a=one(a,'\t\tresponse={ok=true,code=response.code,data={}}', '''		local d=response.data
		response={ok=true,code=response.code,data={batchReplay=true,invVersion=d.invVersion,
			receiptId=d.receipt and d.receipt.id or d.receiptSale,payout=d.payout,soldQty=d.soldQty}}''')
    s[k]=a
    k=get('Bootstrap');a=s[k]
    a=one(a,'\tif res.ok and type(data) == "table" then\n\t\tif endpoint == "OpenCase"', '''	if res.ok and type(data) == "table" then
		if data.batchReplay and res.code==Protocol.Codes.DUPLICATE_IGNORED then
			ack.batchReplay={receiptId=data.receiptId,invVersion=data.invVersion}
		end
		if endpoint == "OpenCase"''')
    s[k]=a
    k=get('TicketDeckV4');a=s[k]
    a=one(a,'local presentStreamReceipt = nil','local presentStreamReceipt = nil\nlocal refreshBatchReceipt = nil')
    a=one(a,'local start,renderStage,close,award,showReward,openQuantity',src('repeat.luau')+'\nlocal repeatOpen=makeCaseRepeat(task.defer)\nlocal start,renderStage,close,award,showReward,openQuantity')
    a=one(a,'\t\tstate="Reward";rebuild();instantCue()\n\tend\n\treturn true,nil','''		if not repeatOpen.cancelled then state="Reward";rebuild();instantCue() end
	end
	return true,nil''')
    a=one(a,'awaitIntent("OpenAgain",{skip=wantSkip}', 'awaitIntent("OpenAgain",{skip=wantSkip,receiptId=from}')
    a=one(a,'''			openInFlight=false
			if sf then sf:SetAttribute("OpenInFlight",false) end
			if refreshQuantity then refreshQuantity() end
			return true,nil''','''			if not resyncLocked then
				openInFlight=false
				if sf then sf:SetAttribute("OpenInFlight",false) end
				if refreshQuantity then refreshQuantity() end
			end
			return true,nil''')
    a=one(a,'''	local busy=false;local confirm
	local function hideConfirm() if confirm then confirm:Destroy();confirm=nil end end
	local function completeSale(item)
		if busy or openInFlight or not here() then return end
		busy=true;hideConfirm()
		local a=awaitIntent("Sell",{receiptId=id,stackId=item,quoteVersion=serverInvVersion},{requestId=newRequestId("batchsell")})
		busy=false''','''	local busy=false;local confirm
	local function hideConfirm() if confirm then confirm:Destroy();confirm=nil end end
	local function blocked() return busy or openInFlight or resyncLocked or repeatOpen.running or repeatOpen.selling end
	local function completeSale(item,version,noAsk)
		if blocked() or not here() then return end
		hideConfirm()
		if version~=serverInvVersion then
			status.Text="Inventory changed. Review the sale again."
			return
		end
		busy=true;repeatOpen.selling=true
		local a=awaitIntent("Sell",{receiptId=id,stackId=item,quoteVersion=version},{requestId=newRequestId("batchsell")})
		busy=false;repeatOpen.selling=false
		if a and a.ok and a.code~="DUPLICATE_IGNORED" and noAsk then setSaleConfirmEnabled(false) end''')
    a=one(a,'''		if busy or openInFlight then return end
		if not saleConfirmEnabled() then completeSale(item);return end
		hideConfirm()
		confirm=edge(host,"ConfirmSale",white,1,h-fh-3,bw-2,fh+2,0)
		local cb=math.max(80,math.floor(bw*.27))
		readout(confirm,"Prompt",item and "Sell this reward?" or "Sell all eligible rewards?",3,0,bw-2*cb-5,fh,14,text,Enum.Font.SourceSansBold,left)
		key(confirm,"Cancel","Cancel",bw-2*cb-4,1,cb-2,fh,C("D6E6F2"),hideConfirm)
		key(confirm,"Confirm","Confirm",bw-cb-3,1,cb,fh,C("FFA29C"),function() completeSale(item) end)''','''		if blocked() or confirm then return end
		local version=serverInvVersion
		if not saleConfirmEnabled() then completeSale(item,version,false);return end
		local noAsk=false
		confirm=edge(host,"ConfirmSale",white,1,h-fh-39,bw-2,fh+38,0)
		local cb=math.max(63,math.min(103,math.floor(bw*.26)))
		readout(confirm,"Prompt",item and "Sell this reward?" or "Sell eligible rewards?",5,0,bw-12,25,16,text,Enum.Font.SourceSansBold,left)
		local check
		check=key(confirm,"DontAskAgain","□ Don't ask again",3,27,bw-2*cb-9,fh,C("EAF1F7"),function()
			noAsk=not noAsk
			check.Caption.Text=(noAsk and "☑" or "□").." Don't ask again"
		end)
		check.Caption.TextScaled=true
		key(confirm,"Cancel","Cancel",bw-2*cb-4,27,cb-2,fh,C("D6E6F2"),hideConfirm)
		key(confirm,"Confirm","Confirm",bw-cb-3,27,cb-2,fh,C("FFA29C"),function() completeSale(item,version,noAsk) end)''')
    a=one(a,'''		if busy or openInFlight then return end
		if not openingQuote(r.qty).accepted then openQuantity("Reward",r.qty,id);return end
		start(r.qty,id)''','''		if busy or confirm then return end
		surface.repeatCase("Reward",id)''')
    a=one(a,'if not busy and not openInFlight then state="Select";soundMotion("kept",1,.30);rebuild() end','if not blocked() and not confirm then state="Select";soundMotion("kept",1,.30);rebuild() end')
    a=one(a,'local canSell=not sold and owned and not owned.locked and not owned.equipped','local canSell=not sold and owned and not owned.locked and not owned.equipped and not table.find(serverEquipped,tostring(e.assetId))')
    a=one(a,'if busy or not canEquip then return end','if blocked() or confirm or not canEquip then return end')
    a=one(a,'''			inventorySurface.earnedWear.toggle(owned)
				if here() then draw(true) end''','''			repeatOpen.selling=true
				inventorySurface.earnedWear.toggle(owned)
				repeatOpen.selling=false
				if here() then draw(true) end''')
    a=one(a,'	list:GetAttributeChangedSignal("ReceiptRefresh"):Connect(function() draw(true) end)\n\tdraw(true)', '''	list:GetAttributeChangedSignal("ReceiptRefresh"):Connect(function() draw(true) end)
	refreshBatchReceipt=function()
		if here() then draw(true) end
	end
	draw(true)''')
    a=one(a,'\t\t\tlocal function ready() return valid("Reward") and not openInFlight end', '\t\t\tlocal function ready() return valid("Reward") and not openInFlight and not resyncLocked and not repeatOpen.running and not repeatOpen.selling end')
    i=a.index('\t\t\t\tlocal back=sold and "Sold" or "Reward"');j=a.index('\n\t\t\tend,keySize)',i)
    a=a[:i]+'''				local back=sold and "Sold" or "Reward"
				if valid(back) then surface.repeatCase(back,k) end'''+a[j:]
    a=one(a,'''					inventorySurface.earnedWear.toggle(rewardRow)
					if valid("Reward") then showReward(false) end''','''					repeatOpen.selling=true
					inventorySurface.earnedWear.toggle(rewardRow)
					repeatOpen.selling=false
					if valid("Reward") then showReward(false) end''')
    a=one(a,'''	if sale then
		local ack=awaitIntent("Sell",{
			stackId=currentStack.entry.localId,
			qty=quantity,
			quoteVersion=serverInvVersion,''','''	if sale then
		if repeatOpen.running or repeatOpen.selling or openInFlight or resyncLocked then return end
		repeatOpen.selling=true
		local ack=awaitIntent("Sell",{
			receiptId=k,
			stackId=currentStack.entry.localId,
			qty=quantity,
			quoteVersion=serverInvVersion,''')
    a=one(a,'''		},{requestId=newRequestId("rsell")})
		if type(ack)''','''		},{requestId=newRequestId("rsell")})
		repeatOpen.selling=false
		if receipt~=k or not active(confirmed and "Confirm" or "Reward") then return end
		if type(ack)''')
    a=one(a,'\nsurface.isSpinLocked=function()', '\n'+src('repeat_dispatch.luau')+'\nsurface.isSpinLocked=function()')
    a=one(a,'surface.hide=function()\n\tquantityDraft=nil;', 'surface.hide=function()\n\trepeatOpen:cancel();refreshBatchReceipt=nil\n\tquantityDraft=nil;')
    a=one(a,'''		serverLastReceipt=snap.lastReceipt
		local rid=snap.lastReceipt.id''','''		local rid=snap.lastReceipt.id
		if serverLastReceipt and serverLastReceipt.id==rid and serverLastReceipt.groups then
			-- Preserve the mounted receipt object; refresh only its authoritative sale counts.
			serverLastReceipt.groups=snap.lastReceipt.groups
		else
			serverLastReceipt=snap.lastReceipt
		end''')
    a=one(a,'''			invData:replaceFromServer(snap.inventory,serverInvVersion)
		end
		if inventorySurface.rebirthChanged''','''			invData:replaceFromServer(snap.inventory,serverInvVersion)
		end
		if refreshBatchReceipt then refreshBatchReceipt() end
		if inventorySurface.rebirthChanged''')
    a=one(a,'''	if ack.ok then
		if ack.code=="DUPLICATE_IGNORED" then''','''	if ack.ok then
		if ack.code=="DUPLICATE_IGNORED" then
			local replay=ack.batchReplay
			if replay and (serverInvVersion<(replay.invVersion or 0) or
				(entry and entry.isOpen and lastPresentedReceiptId<(replay.receiptId or 0))) then
				resyncLocked=true
				startSnapshotRetryLoop("batch_replay")
			end''')
    a=one(a,'''			if sold then g[3]=sold end
		end
	end
	if type(msg.invRow)''','''			if sold then g[3]=sold end
		end
		if refreshBatchReceipt then refreshBatchReceipt() end
	end
	if type(msg.invRow)''')
    a=one(a,'surface.isSpinLocked=function()','surface.cancelRepeat=function() repeatOpen:cancel() end\nsurface.isSpinLocked=function()')
    a=one(a,'''\t\t\tif msg.stateRev>serverStateRev+1 then
				startSnapshotRetryLoop("gap")''','''\t\t\tif msg.stateRev>serverStateRev+1 then
				if surface.cancelRepeat then surface.cancelRepeat() end
				startSnapshotRetryLoop("gap")
				if type(msg.ack)=="table" and type(msg.ack.receipt)=="table" and msg.ack.receipt.groups then
					resyncLocked=true
					return -- do not present a batch before its inventory delta; recover it from the snapshot
				end''')
    s[k]=a
    return s

