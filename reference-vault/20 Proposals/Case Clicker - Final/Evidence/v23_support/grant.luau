-- All groups are preflighted before the first write. No yield or service call
-- occurs inside the commit; the observer sees precisely one inventory revision.
local function wireRow(self,row)
	return {id=row.id,catalogueId=row.catalogueId,assetId=row.assetId,name=row.name,rarity=row.rarity,value=row.value,
		quantity=row.quantity,locked=row.locked,equipped=row.equipped,recent=row.recent,
		equippable=self._EquipAllowlist~=nil and self._EquipAllowlist.get(row.assetId)~=nil}
end
function InventoryService:grantBatch(profile,groups)
	local total,_,distinct=self:totals(profile)
	local delta={}
	for _,g in ipairs(groups) do
		local e=self._registry.byId[g[1]]
		local n=g[2]
		if not e or n<1 or n%1~=0 or n>math.floor((MAX_SAFE-total)/e.unitValue) then return nil,"CAPACITY_EXCEEDED" end
		total+=n*e.unitValue
		local before=profile.inventory[e.localId]
		if before then
			if before.catalogueId~=e.id or before.value~=e.unitValue then return nil,"INVALID_PAYLOAD" end
		else
			distinct+=1
			if distinct>self._maxStacks then return nil,"STACK_LIMIT_EXCEEDED" end
		end
	end
	for i,g in ipairs(groups) do
		local e=self._registry.byId[g[1]]
		local row=profile.inventory[e.localId] or {id=e.localId,catalogueId=e.id,assetId=e.assetId,name=e.name,art=e.art,
			rarity=e.rarity,value=e.unitValue,quantity=0,locked=false,equipped=false}
		profile.invRecent+=1
		row.recent=profile.invRecent;row.quantity+=g[2]
		profile.inventory[e.localId]=row
		delta[i]=wireRow(self,row)
	end
	touch(self,profile)
	return delta
end

function InventoryService:sellReceipt(profile,receiptId,itemId,version)
	local r=profile.lastReceipt
	if not r or r.id~=receiptId or not r.groups or profile.invVersion~=version then return false,"STALE_QUOTE" end
	local selections={}
	local payout=0
	local count=0
	for i,g in ipairs(r.groups) do
		if not itemId or g[1]==itemId then
			local row=profile.inventory[g[1]]
			local n=g[2]-(g[3] or 0)
			if n>0 and row and not row.locked and not row.equipped then
				-- Older ownership must never be consumed if this award was previously sold.
				n=math.min(n,row.quantity)
				if n>0 then
					selections[#selections+1]={i,row,n}
					payout+=row.value*n;count+=n
				end
			end
		end
	end
	if count==0 then return false,"NOT_FOUND" end
	local balance=self._QtyQuote.credit(profile.wallet.balance,payout)
	if not balance then return false,"CAPACITY_EXCEEDED" end
	local still,removed={},{}
	for _,s in ipairs(selections) do
		local g,row,n=r.groups[s[1]],s[2],s[3]
		g[3]=(g[3] or 0)+n
		row.quantity-=n
		if row.quantity==0 then profile.inventory[row.id]=nil;removed[#removed+1]=row.id
		else still[#still+1]=wireRow(self,row) end
	end
	profile.wallet.balance=balance
	touch(self,profile)
	return true,nil,{payout=payout,soldQty=count,balance=balance,batchRows=still,batchRemoved=removed,
		receiptSale=r.id,receiptSaleItem=itemId or 0,invVersion=profile.invVersion,quoteVersion=profile.quoteVersion,stateRev=profile.stateRev}
end
