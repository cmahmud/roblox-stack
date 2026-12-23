-- Deliberately disabled. These constants are source-only, never ReplicatedStorage/attributes.
-- No published product ID, external purchase restrictions or charging behavior verified.
local SKIP_PRODUCT_ID = 0
local SKIP_HOSTED_VERIFIED = false
local SKIP_OFFER_APPROVED = false
local skipLedger, skipPolicy
local skipProductTarget = SKIP_PRODUCT_ID > 0 and SKIP_HOSTED_VERIFIED and not isStudio
	and game.GameId == 10791834547 and placeId == 119592737653995
if skipProductTarget then
	pcall(function()
		skipLedger = game:GetService("DataStoreService"):GetDataStore("CCLaunchSkipUnlockV1")
		skipPolicy = game:GetService("PolicyService")
	end)
end
local function skipCurrent(pl)
	local p=pl and playerData:get(pl.UserId)
	return isActive and isActive() and p and pl.Parent==Players and p.loaded and not p.readOnly
		and playerData:isJoinActive(pl.UserId,p.joinGen) and p or nil
end
local skipUnlock=EntitlementService.newSkipUnlock({
	configured=skipProductTarget,
	offerApproved=SKIP_OFFER_APPROVED and skipLedger~=nil and skipPolicy~=nil and okMP and MarketplaceService~=nil,
	productId=SKIP_PRODUCT_ID,
	active=skipCurrent,
	clock=os.clock,
	spawn=task.spawn,
	delay=task.delay,
	player=function(uid) return Players:GetPlayerByUserId(uid) end,
	policy=function(pl) return skipPolicy:GetPolicyInfoForPlayerAsync(pl) end,
	read=function(uid) return skipLedger:GetAsync(tostring(uid)) end,
	update=function(uid,fn) return skipLedger:UpdateAsync(tostring(uid),fn) end,
	makeId=function() return generateGuid and generateGuid() end,
	prompt=function(pl,id) MarketplaceService:PromptProductPurchase(pl,id) end,
	isOnSale=function(id)
		local info=MarketplaceService:GetProductInfoAsync(id,Enum.InfoType.Product)
		return type(info)=="table" and info.IsForSale == true and type(info.PriceInRobux)=="number" and info.PriceInRobux>0
	end,
	version=function(pl)
		local p=skipCurrent(pl)
		return p and LootRng.skipOddsVersion(p.upgrades.luck or 0) or nil
	end,
	legacy=function(pl) return entitlements:_effective(pl.UserId,"skip") end,
	changed=function(pl) pushEntitlements(pl.UserId,entitlements:getEntitlements(pl.UserId)) end,
})
