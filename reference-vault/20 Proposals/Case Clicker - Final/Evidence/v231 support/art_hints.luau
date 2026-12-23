-- v2.3.1: bounded display-only samples from the *current* server registry.
-- No ticket counts, tier weights, predictive RNG, or full pool are replicated.
do
	for caseId=1,#registry.odds do
		local matches,seen={},{}
		for rarity,weight in ipairs(registry.odds[caseId]) do
			if weight>0 then
				for _,row in ipairs(registry.tiers[rarity]) do
					local id=registry.rows[row].assetId
					if not seen[id] then seen[id]=true;matches[#matches+1]=id end
				end
			end
		end
		local n=math.min(24,#matches)
		local ids=table.create(n)
		for i=1,n do
			ids[i]=matches[1+math.floor((i-.5)*#matches/n)]
		end
		ReplicatedStorage:SetAttribute("CaseArtHints"..caseId,table.concat(ids,","))
	end
end
