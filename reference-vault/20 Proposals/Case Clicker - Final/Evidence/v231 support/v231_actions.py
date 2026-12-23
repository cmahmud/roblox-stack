"""Apply v2.3.1 receipt queue and replay corrections to the v2.3 source map."""
from pathlib import Path
HERE=Path(__file__).resolve().parent
def load(n):return (HERE/n).read_text().strip('\n')
def one(s,a,b):
    assert s.count(a)==1,('v231 receipt anchor',a[:140],s.count(a))
    return s.replace(a,b,1)
def apply(s):
    def key(name):
        kk=[p for p in s if p.endswith('/'+name)]
        assert len(kk)==1,kk
        return kk[0]
    k=key('NetRouter');a=s[k]
    a=one(a,'function NetRouter:handle(userId, endpoint, payload, ctx)', '''-- A reward button cannot equip an older duplicate after that exact reward
-- was sold, or mutate a newly opened receipt.
local function checkReceiptWear(profile,receiptId,stackId)
	if receiptId==nil then return nil end
	local r=profile.lastReceipt
	if not r or r.id~=receiptId or not r.groups then return "STALE_QUOTE" end
	for _,g in ipairs(r.groups) do
		if g[1]==stackId and (g[3] or 0)<g[2] then return nil end
	end
	return "NOT_FOUND"
end

function NetRouter:handle(userId, endpoint, payload, ctx)''')
    i=a.index('elseif endpoint == "Equip"');j=a.index('elseif endpoint == "BuyUpgrade"',i)
    p=a[i:j]
    assert p.count('{ stackId = true, requestId = true }')==2
    p=p.replace('{ stackId = true, requestId = true }','{ stackId = true, requestId = true, receiptId = true }')
    anchor='\t\tif payload.requestId ~= nil'
    assert p.count(anchor)==2
    p=p.replace(anchor,'''		if payload.receiptId~=nil and (not isFiniteInt(payload.receiptId) or payload.receiptId<1
			or not isFiniteInt(payload.stackId) or payload.stackId<1 or payload.requestId==nil) then
			return P.err(C.INVALID_PAYLOAD)
		end
'''+anchor)
    anchor='\t\treturn withSingleFlight(self, profile, payload.requestId, function()\n'
    assert p.count(anchor)==2
    p=p.replace(anchor,anchor+'''			local receiptError=checkReceiptWear(profile,payload.receiptId,payload.stackId)
			if receiptError then return P.err(receiptError) end
''')
    a=a[:i]+p+a[j:]
    a=one(a,'''			local ok, errCode, data = self._InventoryService:sell(profile, payload.stackId, payload.qty, payload.quoteVersion)
			return toResult(self, ok, errCode, data, data)''','''			local ok, errCode, data = self._InventoryService:sell(profile, payload.stackId, payload.qty, payload.quoteVersion)
			if ok and payload.receiptId then data.receiptSale=payload.receiptId;data.receiptSaleItem=payload.stackId end
			return toResult(self, ok, errCode, data, data)''')
    s[k]=a
    k=key('PlayerDataService');a=s[k]
    a=one(a,'receiptId=d.receipt and d.receipt.id or d.receiptSale,payout=d.payout,soldQty=d.soldQty','receiptId=d.receipt and d.receipt.id or d.receiptSale,receiptSaleItem=d.receiptSaleItem,payout=d.payout,soldQty=d.soldQty')
    s[k]=a
    k=key('Bootstrap');a=s[k]
    a=one(a,'''				stackId = data.stackId,
				soldQty = data.soldQty,
				payout = data.payout,''','''				stackId = data.stackId,
				soldQty = data.soldQty,
				payout = data.payout,
				receiptId = data.receiptSale or data.receiptId,
				receiptSaleItem = data.receiptSaleItem,''')
    s[k]=a
    k=key('TicketDeckV4');a=s[k]
    a=one(a,'local function batchSummary(w,h)',load('receipt_queue231.luau')+'\n\nlocal function batchSummary(w,h)')
    a=one(a,'done(nil) -- A snapshot/replay','done("") -- A snapshot/replay')
    a=one(a,'if isWear and ack.code~="DUPLICATE_IGNORED" then','if isWear and ack.code~="DUPLICATE_IGNORED" and not ack.resolvedBySnapshot then')
    i=a.index('\tlocal busy=false;local confirm',a.index('local function batchSummary'));j=a.index('\n\tlocal mounted=',i)
    a=a[:i]+load('receipt_footer231.luau')+'\n'+a[j:]
    a=one(a,'''		for pos,obj in pairs(mounted) do
			if force or pos<first or pos>finish then obj:Destroy();mounted[pos]=nil end
		end
		for pos=first,finish do
			if mounted[pos] then continue end''','''		for pos,cell in pairs(mounted) do
			if pos<first or pos>finish then cell.object:Destroy();mounted[pos]=nil end
		end
		for pos=first,finish do
			if mounted[pos] then
				if force then mounted[pos].update() end
				continue
			end''')
    a=one(a,'''			local inv=inventorySurface.rebirthData and inventorySurface.rebirthData()
			local owned=inv and inv:get(g[1])
			local row=edge(list,"Reward"..pos,C("F4F6FA"),0,(pos-1)*rh,bw-12,rh-3,.14)
			mounted[pos]=row''','''			local row=edge(list,"Reward"..pos,C("F4F6FA"),0,(pos-1)*rh,bw-12,rh-3,.14)''')
    i=a.index('\t\t\tlocal sold=(g[3] or 0)>=g[2] or not owned',a.index('local function batchSummary'));j=a.index('\n\t\tend\n\tend\n\tlist:GetPropertyChangedSignal("CanvasPosition")',i)
    a=a[:i]+load('receipt_rows231.luau')+a[j:]
    a=one(a,'''	list:GetAttributeChangedSignal("ReceiptRefresh"):Connect(function() draw(true) end)
	refreshBatchReceipt=function()
		if here() then draw(true) end
	end
	draw(true)''','''	refreshBatchReceipt=function()
		if not here() then return end
		draw(true);syncConfirm()
		local result=batchActions.last
		local pending=batchActions:size()
		local prefix=if result and result.receiptId==id and result.message~="" then result.message else "Total value  "..compact(r.total or 0)
		status.Text=prefix..(if pending>0 then "  ·  "..pending.." pending" else "")
	end
	batchActions.watch=refreshBatchReceipt
	refreshBatchReceipt()''')
    a=one(a,'''start=function(count,from)
	if q3ReopenBlocked''','''start=function(count,from)
	if batchActions:size()>0 then
		if netToastHook then pcall(netToastHook,"Let your queued reward actions finish first.",false) end
		return
	end
	if q3ReopenBlocked''')
    a=one(a,'''surface.repeatCase=function(back,from)
	if not active''','''surface.receiptActionsBusy=function() return batchActions:size()>0 end
surface.repeatCase=function(back,from)
	if batchActions:size()>0 then
		if netToastHook then pcall(netToastHook,"Let your queued reward actions finish first.",false) end
		return
	end
	if not active''')
    a=one(a,'''surface.hide=function()
	repeatOpen:cancel();refreshBatchReceipt=nil''','''surface.hide=function()
	repeatOpen:cancel();refreshBatchReceipt=nil;batchActions.watch=nil
	local leaving=batchActions.current
	if leaving and leaving.phase=="confirm" then leaving.respond(false) end''')
    a=one(a,'''		if type(ack)~="table" or not ack.ok then
			saleErrorReceipt=k;state="Reward";event();showReward()
			return
		end
		saleErrorReceipt=nil''','''		local paid=receiptSalePayout({receiptId=k,stackId=currentStack.entry.localId},ack)
		if not paid then
			saleErrorReceipt=if ack and ack.ok then nil else k
			state="Reward";event();showReward()
			return
		end
		quoted=paid
		saleErrorReceipt=nil''')
    a=one(a,'''				if type(msg.ack)=="table" and type(msg.ack.receipt)=="table" and msg.ack.receipt.groups then
					resyncLocked=true
					return -- do not present a batch before its inventory delta; recover it from the snapshot
				end''','''				local delayed=msg.ack
				if (surface.receiptActionsBusy and surface.receiptActionsBusy()) or
					(type(delayed)=="table" and type(delayed.receipt)=="table" and delayed.receipt.groups) then
					resyncLocked=true
					return -- wait for the authoritative inventory before dispatching another receipt action
				end''')
    a=one(a,'''			if sold then g[3]=sold end
		end
		if refreshBatchReceipt then refreshBatchReceipt() end
	end''','''			if sold then g[3]=sold end
		end
	end''')
    # Refresh after all additions, removals, roster updates and item-lock mirrors.
    i=a.index('local function applyStreamMessage(msg)');j=a.index('if type(msg.entitlements)=="table"',i)
    a=a[:j]+'''if refreshBatchReceipt and (msg.receiptSale or msg.invRow or msg.removedStackIds or msg.equipped) then refreshBatchReceipt() end
	'''+a[j:]
    s[k]=a
    return s

