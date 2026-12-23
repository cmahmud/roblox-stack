"""v2.3 atomic inventory sale transform. Use apply({path: Luau source}); returns a new mapping."""
P="ReplicatedStorage/Shared/Protocol"
I="ServerScriptService/Services/InventoryService"
R="ServerScriptService/Services/NetRouter"
B="ServerScriptService/Services/Bootstrap"
T="StarterPlayer/StarterPlayerScripts/TicketDeckV4"
def once(s,a,b):
    assert s.count(a)==1, ("unexpected anchor",a[:100],s.count(a))
    return s.replace(a,b,1)
def apply(mapping):
    out=dict(mapping)
    out[P]=once(out[P], '\n\t"Sell",','\n\t"Sell",\n\t"SellAll",')
    ins='''-- Never yield while calculating or applying a sale. No client-supplied prices,
-- counts or balances. A selected subset can only narrow the eligible set.
function InventoryService:sellAll(profile, version, subset)
	if profile.invVersion ~= version then return false, "STALE_QUOTE" end
	local worn = {}
	for _, asset in ipairs(profile.equipped or {}) do worn[tostring(asset)] = true end
	local removed, payout, quantity = {}, 0, 0
	local room = MAX_SAFE - profile.wallet.balance
	for id, row in pairs(profile.inventory) do
		if (not subset or subset[id]) and not row.locked and not row.equipped and not worn[tostring(row.assetId)] then
			if row.quantity < 1 or row.quantity % 1 ~= 0 or row.value < 1 or row.value % 1 ~= 0 then
				return false, "INVALID_PAYLOAD"
			end
			local amount = row.quantity * row.value
			if amount > room - payout then return false, "CAPACITY_EXCEEDED" end
			payout += amount
			quantity += row.quantity
			removed[#removed + 1] = id
		end
	end
	local receiptSale, soldGroups
	if #removed > 0 then
		local gone={}
		for _, id in ipairs(removed) do profile.inventory[id] = nil; gone[id]=true end
		-- Selling the complete inventory stack also consumes any unsold award units
		-- from the active receipt. A later acquisition cannot revive the old sale.
		local rr=profile.lastReceipt
		if rr and rr.groups then
			for _,g in ipairs(rr.groups) do
				if gone[g[1]] and (g[3] or 0)<g[2] then
					g[3]=g[2]
					soldGroups=soldGroups or {}
					soldGroups[tostring(g[1])]=g[3]
					receiptSale=rr.id
				end
			end
		end
		profile.wallet.balance += payout
		touch(self, profile)
	end
	local ack = {payout=payout, soldQty=quantity, soldStacks=#removed}
	local delta = {removedStackIds=removed, balance=profile.wallet.balance,
		invVersion=profile.invVersion, quoteVersion=profile.quoteVersion, stateRev=profile.stateRev,
		receiptSale=receiptSale,soldGroups=soldGroups}
	return true, nil, ack, delta
end

'''
    out[I]=once(out[I],'function InventoryService:rebirthSnapshot(profile)',ins+'function InventoryService:rebirthSnapshot(profile)')
    route='''	elseif endpoint == "SellAll" then
		if type(payload) ~= "table" or not hasOnlyKeys(payload, {requestId=true, quoteVersion=true, stackIds=true})
			or not isValidRequestId(payload.requestId, P.REQUEST_ID_MIN, P.REQUEST_ID_MAX)
			or not isFiniteInt(payload.quoteVersion) or payload.quoteVersion < 0 then
			return P.err(C.INVALID_PAYLOAD)
		end
		local subset
		if payload.stackIds ~= nil then
			if type(payload.stackIds) ~= "table" then return P.err(C.INVALID_PAYLOAD) end
			subset = {}
			local n, largest = 0, 0
			for k, id in pairs(payload.stackIds) do
				n += 1
				if n > P.MAX_INVENTORY_STACKS or not isFiniteInt(k) or k < 1 or k > P.MAX_INVENTORY_STACKS
					or not isFiniteInt(id) or id < 1 or id > P.MAX_SAFE or subset[id] then
					return P.err(C.INVALID_PAYLOAD)
				end
				largest = math.max(largest, k)
				subset[id] = true
			end
			if n ~= largest then return P.err(C.INVALID_PAYLOAD) end
		end
		return withSingleFlight(self, profile, payload.requestId, function()
			local ok, errCode, ack, delta = self._InventoryService:sellAll(profile, payload.quoteVersion, subset)
			return toResult(self, ok, errCode, ack, delta)
		end)

'''
    out[R]=once(out[R],'\telseif endpoint == "Sell" then',route+'\telseif endpoint == "Sell" then')
    out[B]=once(out[B],'\t\telseif endpoint == "Sell" then','\t\telseif endpoint == "SellAll" then\n\t\t\tack.data = {payout=data.payout, soldQty=data.soldQty, soldStacks=data.soldStacks}\n\t\telseif endpoint == "Sell" then')
    t=out[T]
    t=once(t,'if not row.locked then\n                sellable','if not row.locked and not row.equipped then\n                sellable')
    t=once(t,'function InventoryModel:quote(ids, singleCount)','function InventoryModel:quote(ids, singleCount, saleScope)')
    t=once(t,'if row.locked then\n                locked += 1','if row.locked or (saleScope and row.equipped) then\n                locked += 1')
    t=once(t,'ids=table.freeze(quoted), quantity=quantity, total=total, locked=locked,','ids=table.freeze(quoted), quantity=quantity, total=total, locked=locked,\n        saleScope=saleScope, serverVersion=serverInvVersion,')
    t=once(t,'ask(data:picks(),nil)','ask(data:picks(),nil,"selected")')
    t=once(t,'\tlocal function footer()','''	local function sellWholeInventory()
		if pop or not inv.active then return end
		local ids={}
		for id in pairs(data.rows) do ids[#ids+1]=id end
		if #ids==0 then notice("Nothing to sell.",false);return end
		ask(ids,nil,"all")
	end
	local function footer()''')
    t=once(t,'line(p,"WearStatus","Server wear",a,0,b,h,13,mono)','hit(p,"SellAllInventory","Sell All",a,0,b,h,coral,sellWholeInventory,18,black)')
    t=once(t,'line(p,"WearStatus","Server wear",split,0,midW,h,13,mono)','hit(p,"SellAllInventory","Sell All",split+1,0,midW-2,h,coral,sellWholeInventory,17,black)')
    t=once(t,'ask=function(ids,amount)','ask=function(ids,amount,saleScope)')
    t=once(t,'local q=data:quote(ids,amount)\n\t\tif q.quantity==0 then notice("Unlock selected items to sell.",false);','local q=data:quote(ids,amount,saleScope)\n\t\tif q.quantity==0 then notice("Nothing eligible to sell.",false);')
    t=once(t,'local row=#ids==1 and data:get(ids[1]) or nil','local row=not saleScope and #ids==1 and data:get(ids[1]) or nil')
    begin=t.index('\t\tlocal amounts=data:quoteAmounts(q)\n',t.index('\tdoneSale=function(q)'))
    finish=t.index('\t\tif wasConfirmed then dropPopup()',begin)
    t=t[:begin]+'''		local amounts=data:quoteAmounts(q)
		local ack
		if amounts and q.saleScope then
			local payload={quoteVersion=q.serverVersion}
			if q.saleScope=="selected" then payload.stackIds=q.ids end
			ack=awaitIntent("SellAll",payload,{requestId=newRequestId("bulkSale")})
		elseif amounts and #q.ids==1 then
			local id=q.ids[1]
			ack=awaitIntent("Sell",{stackId=id,qty=amounts[id],quoteVersion=q.serverVersion},{requestId=newRequestId("isell")})
		end
		local ok=type(ack)=="table" and ack.ok and type(ack.data)=="table" and (ack.data.soldQty or 0)>0
		local amount=ok and ack.data.payout or 0
'''+t[finish:]
    t=once(t,'q.locked).." locked"','q.locked).." protected"')
    t=once(t,'offer.locked==1 and " locked stack excluded" or " locked stacks excluded"','offer.locked==1 and " protected stack excluded" or " protected stacks excluded"')
    marker='\tif type(msg.invRow)=="table" and inventorySurface.rebirthData then'
    t=once(t,marker,'''	if type(msg.removedStackIds)=="table" and #msg.removedStackIds>0 and inventorySurface.rebirthData then
		local rows=inventorySurface.rebirthData()
		if rows then
			for _,id in ipairs(msg.removedStackIds) do rows:applyServerQuantity(id,0) end
			if inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
		end
	end
'''+marker)
    out[T]=t
    return out

