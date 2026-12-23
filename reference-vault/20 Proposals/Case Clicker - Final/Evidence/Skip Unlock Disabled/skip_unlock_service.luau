-- Account ledger for the optional, permanent in-experience Skip unlock. Roblox
-- charges and produces receipts; this never modifies a native pass or grants items.
function EntitlementService.newSkipUnlock(d)
	local sessions = {}
	local configured = d.configured == true
	local enabled = configured and d.offerApproved == true
	local ttl = 30
	local api = { configured = configured, enabled = enabled }
	local function usableID(id)
		return type(id) == "number" and id > 0 and id <= 9007199254740991 and id % 1 == 0
	end
	local function validText(v, limit)
		return type(v) == "string" and #v > 0 and #v <= limit and not v:find("%c")
	end
	local function decode(record)
		if record == nil then return {schema=1} end
		if type(record) ~= "table" or record.schema ~= 1 then return nil end
		if record.intent ~= nil and (type(record.intent) ~= "table" or not validText(record.intent.id, 64) or not validText(record.intent.disclosure, 128)) then return nil end
		if record.purchaseId ~= nil and not validText(record.purchaseId, 256) then return nil end
		return record
	end
	local function get(pl)
		local s = pl and sessions[pl]
		return s and d.active(pl) and s or nil
	end
	local function validPolicy(s)
		return s and s.allowed == true and s.policyUntil > d.clock()
	end
	local function statusChanged(pl, s)
		if get(pl)~=s or not d.changed then return end
		local status=api.status(pl)
		local previous=s.published
		if not previous or previous.eligible~=status.eligible or previous.owned~=status.owned
			or previous.ready~=status.ready or previous.awaitingReview~=status.awaitingReview then
			s.published=status
			d.changed(pl)
		end
	end
	local function refresh(pl, s)
		if not s or s.refreshing then return false end
		s.refreshing = true
		local ok, info = pcall(d.policy, pl)
		s.refreshing = false
		if get(pl) ~= s then return false end
		s.allowed = ok and type(info) == "table" and info.ArePaidRandomItemsRestricted == false
		s.policyUntil = d.clock() + ttl
		return s.allowed
	end
	function api.join(pl)
		if not configured or not usableID(pl.UserId) or not d.active(pl) then return end
		if sessions[pl] then return end
		local s = {policyUntil=0}
		sessions[pl] = s
		d.spawn(function()
			local ok, record = pcall(d.read, pl.UserId)
			if get(pl) ~= s then return end
			s.record = ok and decode(record) or nil
			refresh(pl, s)
			statusChanged(pl, s)
			local function advance()
				if get(pl) ~= s then return end
				if not s.record then
					local loaded, newer = pcall(d.read, pl.UserId)
					if get(pl) ~= s then return end
					s.record = loaded and decode(newer) or nil
				end
				refresh(pl, s)
				statusChanged(pl, s)
				if get(pl) == s then d.delay(ttl - 5, advance) end
			end
			if get(pl) == s then d.delay(ttl - 5, advance) end
		end)
	end
	function api.leave(pl) sessions[pl] = nil end
	function api.status(pl)
		local s = get(pl)
		return {
			enabled=enabled,
			eligible=validPolicy(s) == true,
			owned=s ~= nil and s.record ~= nil and s.record.purchaseId ~= nil,
			ready=s ~= nil and s.record ~= nil and s.record.intent == nil and not s.prompting,
			priceId=enabled and d.productId or nil,
			oddsVersion=pl and d.version(pl) or nil,
			awaitingReview=s ~= nil and s.record ~= nil and s.record.intent ~= nil,
		}
	end
	function api.canUse(pl, legacy)
		if not configured then return legacy == true end
		local state=api.status(pl)
		return state.eligible and (legacy == true or state.owned)
	end
	function api.disclosed(pl, version)
		local s=get(pl)
		if s and validText(version,128) and d.version(pl)==version then s.disclosed=version end
	end
	function api.canOpen(pl)
		if not configured then return true end
		local s=get(pl)
		local version=s and d.version(pl)
		return validPolicy(s)==true and version~=nil and s.disclosed==version
	end
	local function deny(message) return {ok=false,message=message} end
	function api.request(pl, version)
		local s=get(pl)
		if not enabled or not usableID(d.productId) or not s then return deny("Skip unlock is off sale.") end
		if not validText(version,128) or s.disclosed~=version or d.version(pl)~=version then return deny("Open Odds Details first.") end
		if s.record and s.record.intent then return deny("A prior purchase needs verification. Do not pay again; contact support if charged.") end
		if s.prompting or not s.record or s.record.purchaseId or d.legacy(pl) then return deny("Skip is already owned or unavailable.") end
		s.prompting=true
		local function finish(ok,message)
			s.prompting=false
			statusChanged(pl,s)
			return {ok=ok,message=message}
		end
		if not refresh(pl,s) then return finish(false,"This feature is unavailable for your account.") end
		local checked,onSale=pcall(d.isOnSale,d.productId)
		if not checked or onSale~=true or get(pl)~=s or d.version(pl)~=version or not validPolicy(s) then return finish(false,"Skip unlock is unavailable.") end
		local gotID,intentID=pcall(d.makeId)
		if not gotID or not validText(intentID,64) then return finish(false,"Skip unlock is unavailable.") end
		local reserved, record=pcall(d.update,pl.UserId,function(before)
			local current=decode(before)
			if not current or current.purchaseId or current.intent then return nil end
			return {schema=1,intent={id=intentID,disclosure=version}}
		end)
		record=reserved and record~=nil and decode(record) or nil
		if not record or not record.intent or record.intent.id~=intentID then return finish(false,"A purchase is already pending or the service is unavailable.") end
		s.record=record
		if get(pl)~=s or d.version(pl)~=version or not validPolicy(s) or d.legacy(pl) then
			-- No prompt has been attempted, so this particular reservation is safe to release.
			local cleared,latest=pcall(d.update,pl.UserId,function(before)
				local v=decode(before)
				return v and v.intent and v.intent.id==intentID and {schema=1} or nil
			end)
			if cleared and latest then s.record=decode(latest) end
			return finish(false,"Skip unlock is unavailable.")
		end
		local prompted=pcall(d.prompt,pl,d.productId)
		-- Even on ambiguous platform errors, do not launch a duplicate prompt.
		if not prompted then return finish(false,"The purchase could not be confirmed. Check your purchases before retrying.") end
		return finish(true,"Roblox purchase prompt opened.")
	end
	function api.receipt(info)
		if not configured or type(info)~="table" or info.ProductId~=d.productId or not usableID(info.PlayerId) or not validText(info.PurchaseId,256) then return false end
		local ok,result=pcall(d.update,info.PlayerId,function(before)
			local current=decode(before)
			if not current then return nil end
			if current.purchaseId==info.PurchaseId then return current end
			-- Missing authorization or a distinct duplicate charge is not a refund.
			-- Leave unresolved, fail closed, and allow support to reconcile before enabling sales.
			if not current.intent or current.purchaseId then return nil end
			return {schema=1,purchaseId=info.PurchaseId}
		end)
		local record=ok and result~=nil and decode(result) or nil
		if not record or record.purchaseId~=info.PurchaseId then return false end
		local pl=d.player(info.PlayerId)
		local s=get(pl)
		if s then s.record=record;statusChanged(pl,s) end
		return true
	end
	return api
end
