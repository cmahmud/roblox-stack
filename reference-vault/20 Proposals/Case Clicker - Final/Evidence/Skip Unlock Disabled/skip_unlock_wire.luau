-- Read-only details in a detached Studio session; never a test purchase route.
local oddsCalls=setmetatable({},{__mode="k"})
_rf.SkipOdds.OnServerInvoke=function(pl,caseId,cursor)
	if not isStudio and not skipUnlock.configured then return {ok=false,message="Odds Details is unavailable."} end
	local profile=skipCurrent(pl)
	if not profile then return {ok=false,message="Player data is not ready."} end
	local now=os.clock()
	local window=oddsCalls[pl]
	if not window or now-window.start>=1 then window={start=now,n=0};oddsCalls[pl]=window end
	if window.n>=8 then return {ok=false,message="Wait a moment and try again."} end
	window.n+=1
	local page=LootRng.skipOddsPage(caseId,profile.upgrades.luck or 0,cursor,registry)
	if page.ok then skipUnlock.disclosed(pl,page.oddsVersion) end
	return page
end
_rf.RequestSkipPurchase.OnServerInvoke=function(pl,version)
	return skipUnlock.request(pl,version)
end
-- No placeholder callback for unknown products or Studio. Keep authorized receipts
-- recoverable even if offers are later deliberately disabled.
if skipUnlock.configured and skipLedger and okMP and MarketplaceService then
	MarketplaceService.ProcessReceipt=function(info)
		local ok,done=pcall(skipUnlock.receipt,info)
		if ok and done==true then return Enum.ProductPurchaseDecision.PurchaseGranted end
		if type(info)=="table" and info.ProductId==SKIP_PRODUCT_ID then warn("[SkipUnlock] receipt unresolved; review before enabling offers") end
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	-- PromptProductPurchaseFinished(false) is ambiguous and has no intent ID.
	-- Never clear a possibly charged reservation from that event or a timeout.
end
