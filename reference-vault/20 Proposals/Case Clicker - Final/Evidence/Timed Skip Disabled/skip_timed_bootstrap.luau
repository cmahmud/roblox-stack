-- Deliberately hard-off. No new product, catalog visibility or purchase proof.
local SKIP_PRODUCT_ID = 0
local SKIP_HOSTED_VERIFIED = false
local SKIP_OFFER_APPROVED = false
local SKIP_TIMED_PRODUCT_ID = 0
local SKIP_TIMED_HOSTED_VERIFIED = false
local SKIP_TIMED_OFFER_APPROVED = false
local function skipCurrent(pl)
	local p=pl and playerData:get(pl.UserId)
	return isActive and isActive() and p and pl.Parent==Players and p.loaded and not p.readOnly
		and playerData:isJoinActive(pl.UserId,p.joinGen)
		and (isStudio or (type(p.lockExpiresAt)=="number" and p.lockExpiresAt>os.time())) and p or nil
end
local permanentSkip
local function makeSkipProduct(productId,verified,offers,storeName,timed)
	local ledger,policy,readOptions
	local configured=productId>0 and SKIP_PRODUCT_ID~=SKIP_TIMED_PRODUCT_ID and verified and not isStudio
		and game.GameId==10791834547 and placeId==119592737653995
	if configured then
		pcall(function()
			readOptions=Instance.new("DataStoreGetOptions")
			readOptions.UseCache=false
			ledger=game:GetService("DataStoreService"):GetDataStore(storeName)
			policy=game:GetService("PolicyService")
		end)
	end
	return EntitlementService.newSkipUnlock({
		configured=configured,
		offerApproved=offers and ledger~=nil and policy~=nil and okMP and MarketplaceService~=nil,
		productId=productId,
		timed=timed,
		active=skipCurrent,
		clock=os.clock,
		unix=os.time,
		spawn=task.spawn,
		delay=task.delay,
		player=function(uid) return Players:GetPlayerByUserId(uid) end,
		policy=function(pl) return policy:GetPolicyInfoForPlayerAsync(pl) end,
		read=function(uid) return ledger:GetAsync(tostring(uid),readOptions) end,
		update=function(uid,fn) return ledger:UpdateAsync(tostring(uid),fn) end,
		makeId=function() return generateGuid and generateGuid() end,
		prompt=function(pl,id) MarketplaceService:PromptProductPurchase(pl,id) end,
		isOnSale=function(id)
			local info=MarketplaceService:GetProductInfoAsync(id,Enum.InfoType.Product)
			return type(info)=="table" and info.IsForSale==true and type(info.PriceInRobux)=="number" and info.PriceInRobux>0
		end,
		version=function(pl)
			local p=skipCurrent(pl)
			return p and LootRng.skipOddsVersion(p.upgrades.luck or 0) or nil
		end,
		-- A temporary admin perk is not permanent ownership. A native pass or the
		-- other permanent unlock, however, makes a timed purchase redundant.
		legacy=function(pl) return entitlements:_rawOwned(pl.UserId,"skip") or (timed and permanentSkip~=nil and permanentSkip.status(pl).owned) end,
		changed=function(pl) pushEntitlements(pl.UserId,entitlements:getEntitlements(pl.UserId)) end,
	})
end
permanentSkip=makeSkipProduct(SKIP_PRODUCT_ID,SKIP_HOSTED_VERIFIED,SKIP_OFFER_APPROVED,"CCLaunchSkipUnlockV1",false)
local timedSkip=makeSkipProduct(SKIP_TIMED_PRODUCT_ID,SKIP_TIMED_HOSTED_VERIFIED,SKIP_TIMED_OFFER_APPROVED,"CCLaunchSkipTimedV1",true)
local skipPolicyProvider=if timedSkip.configured then timedSkip else permanentSkip
local skipUnlock={configured=permanentSkip.configured or timedSkip.configured}
function skipUnlock.status(pl)
	local status=permanentSkip.status(pl)
	status.timed=timedSkip.status(pl)
	status.eligible=skipPolicyProvider.status(pl).eligible
	return status
end
function skipUnlock.canUse(pl,legacy)
	if not skipUnlock.configured then return legacy==true end
	local s=skipUnlock.status(pl)
	return s.eligible and (legacy==true or s.owned or s.timed.owned)
end
function skipUnlock.canOpen(pl)
	return skipPolicyProvider.canOpen(pl)
end
function skipUnlock.disclosed(pl,version)
	permanentSkip.disclosed(pl,version)
	timedSkip.disclosed(pl,version)
end
function skipUnlock.join(pl)
	permanentSkip.join(pl)
	timedSkip.join(pl)
end
function skipUnlock.leave(pl)
	permanentSkip.leave(pl)
	timedSkip.leave(pl)
end
