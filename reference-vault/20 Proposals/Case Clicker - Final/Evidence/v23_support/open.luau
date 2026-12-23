	local rng=self._rng
	local groups,total=self._LootRng.batch(caseId,q.count,rng,profile.upgrades.luck or 0,self._registry)
	local entry=self._registry.byId[groups[1][1]]
	local reelStrip=self:buildReelStrip(rng,8)
	local invRows,grantErr=self._InventoryService:grantBatch(profile,groups)
	if not invRows then return false,grantErr end
	profile.wallet.balance=self._QtyQuote.debit(q)
	profile.receiptCounter+=1
	-- Track every discovery; apply Q3's per-opening charge only once.
	for n=2,#groups do
		local e=self._registry.byId[groups[n][1]]
		if not profile.q3.discoveries[e.localId] then profile.q3.discoveries[e.localId]=true;profile.q3.discoveryCount+=1 end
		if not profile.q3.rarities[e.rarity] then profile.q3.rarities[e.rarity]=true;profile.q3.rarityCount+=1 end
	end
	local q3Result=self._Q3Credits.recordOpening(profile.q3,entry.localId,entry.rarity,caseId)
	local item={id=entry.localId,catalogueId=entry.id,assetId=entry.assetId,name=entry.name,rarity=entry.rarity,unitValue=entry.unitValue}
	local receipt={id=profile.receiptCounter,requestId=requestId,caseId=caseId,qty=q.count,cost=q.cost,item=item,total=total,reelStrip=reelStrip}
	if q.count>1 then receipt.groups=groups end
	profile.lastReceipt=receipt
	profile.lastOpenAt=self._clock()
	profile.stats.totalOpens=math.min(self._QtyQuote.MAX_SAFE,profile.stats.totalOpens+1)
	return true,nil,{
		receipt=receipt,reelStrip=reelStrip,invRow=if q.count==1 then invRows[1] else nil,
		batchRows=if q.count>1 then invRows else nil,highestUnit=self._registry.highestUnit,
		balance=profile.wallet.balance,invVersion=profile.invVersion,quoteVersion=profile.quoteVersion,
		stateRev=profile.stateRev or 0,lastReceipt=table.clone(receipt),
		q3={qualified=profile.q3.qualified,discoveryCount=profile.q3.discoveryCount,rarityCount=profile.q3.rarityCount,charges=profile.q3.charges},
	}
end
