-- A single receipt can resolve many explicitly pressed actions. They retain
-- their original row identities and run in FIFO order, one response at a time.
local function makeBatchResultQueue(defer, capacity)
	local q={fifo={},pending={},current=nil,last=nil}
	function q:emit()
		if self.watch then self.watch() end
	end
	function q:size()
		return #self.fifo+(self.current and 1 or 0)
	end
	function q:key(receiptId,kind,index)
		return tostring(receiptId)..":"..kind..":"..tostring(index or 0)
	end
	function q:pump()
		if self.current then return end
		local a=table.remove(self.fifo,1)
		if not a then return end
		self.current=a
		a.run(a,function(result)
			if self.current~=a then return end -- a late or repeated completion has no effect
			self.current=nil
			self.pending[a.key]=nil
			if result then self.last={receiptId=a.receiptId,message=result} end
			self:emit()
			defer(function() self:pump() end)
		end)
		if self.current==a then self:emit() end
	end
	function q:push(a)
		a.key=self:key(a.receiptId,a.kind,a.stackId)
		if self.pending[a.key] then return false,"ALREADY_QUEUED" end
		if self:size()>=capacity then return false,"FULL" end
		self.pending[a.key]=a
		table.insert(self.fifo,a)
		self:emit()
		defer(function() self:pump() end)
		return true
	end
	return q
end

local function receiptSalePayout(a,ack)
	if type(ack)~="table" or not ack.ok or type(ack.data)~="table" then return nil end
	local d=ack.data
	if d.receiptId~=a.receiptId or d.receiptSaleItem~=(a.stackId or 0) then return nil end
	local n=d.payout
	if type(n)~="number" or n~=n or n%1~=0 or n<=0 or n>NetProtocol.MAX_SAFE then return nil end
	return n
end
local batchActions=makeBatchResultQueue(task.defer,64)
local function findBatchGroup(r,stackId)
	for _,g in ipairs(r.groups) do if g[1]==stackId then return g end end
	return nil
end
local function batchOwned(id)
	local invData=inventorySurface.rebirthData and inventorySurface.rebirthData()
	return invData and invData:get(id) or nil
end
local function eligibleBatchSale(g)
	local row=batchOwned(g[1])
	return (g[3] or 0)<g[2] and row and not row.locked and not row.equipped
		and not table.find(serverEquipped,tostring(row.officialCopy and row.officialCopy.assetId))
end
local function runBatchAction(a,done)
	if resyncLocked then done("Not sent while your inventory is syncing.");return end
	local r=serverLastReceipt
	if not r or r.id~=a.receiptId or not r.groups then done("Not sent: this reward is no longer current.");return end
	local g=a.stackId and findBatchGroup(r,a.stackId)
	if a.stackId and (not g or (g[3] or 0)>=g[2] or not batchOwned(a.stackId)) then
		done("Already sold or no longer in your inventory.")
		return
	end
	local isWear=a.kind=="Equip" or a.kind=="Unequip"
	if not isWear then
		if g and not eligibleBatchSale(g) then done("Locked or equipped items weren't sold.");return end
		if not g then
			local eligible=false
			for _,group in ipairs(r.groups) do if eligibleBatchSale(group) then eligible=true;break end end
			if not eligible then done("No eligible rewards left to sell.");return end
		end
	end
	local function transmit(approvedVersion,noAsk)
		if approvedVersion~=nil and approvedVersion~=serverInvVersion then
			done("Inventory changed. Review the sale again.");return
		end
		if resyncLocked or not serverLastReceipt or serverLastReceipt.id~=a.receiptId then
			done("Not sent: this reward changed.");return
		end
		a.phase="sending";batchActions:emit()
		local endpoint=isWear and a.kind or "Sell"
		local payload={receiptId=a.receiptId,stackId=a.stackId}
		if not isWear then payload.quoteVersion=approvedVersion or serverInvVersion end
		local ack=awaitIntent(endpoint,payload,{requestId=a.requestId})
		local paid=receiptSalePayout(a,ack)
		if paid then
			if noAsk then setSaleConfirmEnabled(false) end
			if active("Reward") and serverLastReceipt and serverLastReceipt.id==a.receiptId then soundMotion("sold",1,.36) end
			done("SOLD  +"..compact(paid).." Case-Bux")
		elseif ack and ack.ok then
			if isWear and ack.code~="DUPLICATE_IGNORED" then
				done(if a.kind=="Equip" then "Equipped." else "Unequipped.")
			else
				done(nil) -- A snapshot/replay can prove processing without proving a payout.
			end
		elseif ack and ack.code=="TIMEOUT" then
			done("Still checking this action. Review your inventory before trying again.")
		else
			done(netErrorText(ack and ack.code or "STALE_QUOTE",ack and ack.message))
		end
	end
	if not isWear and saleConfirmEnabled() then
		if not active("Reward") then done("Not sent: sale confirmation was closed.");return end
		a.phase="confirm"
		a.quoteVersion=serverInvVersion
		a.respond=function(approved,noAsk)
			if batchActions.current~=a or a.phase~="confirm" then return end
			a.phase="responding"
			if not approved then done("Sale not sent.");return end
			transmit(a.quoteVersion,noAsk)
		end
		return -- current action remains active until explicitly approved/cancelled
	end
	transmit(nil,false)
end
local function queueBatchAction(r,kind,stackId)
	if openInFlight or resyncLocked or repeatOpen.running or repeatOpen.selling then
		if netToastHook then pcall(netToastHook,"Wait for the opening to finish.",false) end
		return
	end
	local action={receiptId=r.id,kind=kind,stackId=stackId,requestId=newRequestId("result"),run=runBatchAction}
	local ok,why=batchActions:push(action)
	if not ok and why=="FULL" and netToastHook then
		pcall(netToastHook,"Reward action queue full. Let a few actions finish.",false)
	end
end
