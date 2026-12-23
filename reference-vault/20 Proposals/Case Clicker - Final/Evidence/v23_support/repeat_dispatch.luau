surface.repeatCase=function(back,from)
	if not active(back) or receipt~=from or repeatOpen.selling or resyncLocked then return end
	local r=serverLastReceipt
	if not r or r.id~=from or r.caseId~=index then return end
	local count=r.qty
	if not instant then
		if not openInFlight then start(count,from) end
		return
	end
	if not clientEntitlements.skip or not settings.model:get("skipAnimation") then return end
	if openInFlight and not repeatOpen.running then return end
	local ok,why=repeatOpen:submit({id=from,qty=count,tier=index,back=back},function(c)
		-- Nothing deferred can cross a receipt, a case change, or the Settings pass gate.
		if not active(c.back) or receipt~=c.id or index~=c.tier or resyncLocked
			or not instant or not clientEntitlements.skip or not settings.model:get("skipAnimation") then return nil end
		if not openingQuote(c.qty).accepted then openQuantity(c.back,c.qty,c.id);return nil end
		local ok,code=nextSample(c.qty,c.id)
		if repeatOpen.cancelled then return nil end
		if not ok then
			if code=="INSUFFICIENT_FUNDS" then openQuantity(c.back,c.qty,c.id) end
			return nil
		end
		local next=serverLastReceipt
		if not next or not next.skipApplied or next.id~=c.id+1 or receipt~=next.id
			or next.caseId~=c.tier or next.qty~=c.qty or not active("Reward") then return nil end
		return {id=next.id,qty=c.qty,tier=c.tier,back="Reward"}
	end)
	if not ok and why=="FULL" and not repeatOpen.fullNotice then
		repeatOpen.fullNotice=true
		if netToastHook then pcall(netToastHook,"Opening queue full. Let a few rewards finish.",false) end
	end
end
