-- Private Test owner administration. No Studio, reserved server, or release-universe path.
local ADMIN_OWNER = 876031042 -- p1lr, immutable Roblox UserId
local function adminEnabled()
	local ok, allowed = pcall(function()
		return not RunService:IsStudio()
			and game.GameId == 10791243107 and game.PlaceId == 133744165255328
			and game.PrivateServerId == ""
			and game.CreatorType == Enum.CreatorType.User and game.CreatorId == ADMIN_OWNER
	end)
	return ok and allowed == true
end

local perks = {skip="Skip Animation",vip="VIP",radio="Radio",tag="Custom Tag"}
local ledgerStore
local function getLedgerStore()
	if not adminEnabled() then return nil end
	if ledgerStore then return ledgerStore end
	local ok,value=pcall(function()
		return game:GetService("DataStoreService"):GetDataStore("CCPrivateTestAdminGrantsV1")
	end)
	if ok then ledgerStore=value end
	return ledgerStore
end
local function currentAdminGrant(pl,perk)
	local entry=sessionPerks[pl]
	local deadline=entry and entry.perks[perk]
	return deadline and os.time()<deadline and deadline or nil
end
local function activeAdminTarget(pl,profile)
	return isActive() and pl.Parent==Players and playerData:get(pl.UserId)==profile
		and profile.loaded and not profile.readOnly and playerData:isJoinActive(pl.UserId,profile.joinGen)
end
local function hasAdminLedgerLease(pl,profile)
	return activeAdminTarget(pl,profile) and type(profile.lockExpiresAt)=="number" and profile.lockExpiresAt>os.time()
end
local function validOrdinal(x,minimum)
	return type(x)=="number" and x>=minimum and x<=Protocol.MAX_SAFE and x%1==0
end
local function decodeLedger(record,now)
	if record==nil then return {} end
	if type(record)~="table" or record.v~=1 or not validOrdinal(record.generation,1)
		or not validOrdinal(record.saveSeq,0) or not validOrdinal(record.lockGen,1) or type(record.fence)~="string"
		or #record.fence<1 or #record.fence>128 or type(record.perks)~="table" then return nil end
	local active={}
	for key,deadline in pairs(record.perks) do
		if not perks[key] or type(deadline)~="number" or deadline<0 or deadline%1~=0
			or deadline>now+86405 then return nil end
		if deadline>now then active[key]=deadline end
	end
	return active
end
local function publishPerks(pl,notice)
	local status=entitlements:getEntitlements(pl.UserId)
	if not status.canCustomTag then passPerks:clearSessionTag(pl.UserId) end
	pushEntitlements(pl.UserId,status,notice)
end
local function queueExpiry(pl,profile,key,deadline)
	local entry=sessionPerks[pl]
	if not entry then return end
	local ticket={}
	entry.timers[key]=ticket
	local function expire()
		local current=sessionPerks[pl]
		if current~=entry or entry.timers[key]~=ticket or entry.perks[key]~=deadline then return end
		local remaining=deadline-os.time()
		if remaining>0 then task.delay(remaining,expire);return end
		entry.timers[key]=nil;entry.perks[key]=nil
		-- The persisted absolute expiry is already inactive; no extra DS write.
		if activeAdminTarget(pl,profile) then
			print(string.format("[OwnerAdmin] actor=%d target=%d field=perk:%s reason=expired",ADMIN_OWNER,pl.UserId,key))
			publishPerks(pl,nil)
		end
	end
	task.delay(math.max(0,deadline-os.time()),expire)
end
local function loadAdminPerks(pl,profile,attempt)
	if not adminEnabled() or not hasAdminLedgerLease(pl,profile) then return end
	local store=getLedgerStore()
	local stamp=joinAdminPerkStamps[pl]
	if not store or not stamp then return end
	-- The durable save sequence advances on clean release. An expired takeover
	-- bumps lockGen without advancing that sequence. Compare the captured pair,
	-- not moving profile fields. Retry uses the same opaque claim fence.
	local ok,record=pcall(function()
		return store:UpdateAsync(tostring(pl.UserId),function(old)
			if not hasAdminLedgerLease(pl,profile) then return nil end
			local active=decodeLedger(old,os.time())
			if not active then return nil end
			if old then
				if old.saveSeq>stamp.saveSeq or (old.saveSeq==stamp.saveSeq and old.lockGen>stamp.lockGen) then return nil end
				if old.saveSeq==stamp.saveSeq and old.lockGen==stamp.lockGen then
					if old.fence~=stamp.fence then return nil end
					return {v=1,generation=old.generation,fence=old.fence,saveSeq=old.saveSeq,lockGen=old.lockGen,perks=active}
				end
			end
			local generation=(old and old.generation or 0)+1
			if generation>Protocol.MAX_SAFE then return nil end
			return {v=1,generation=generation,fence=stamp.fence,saveSeq=stamp.saveSeq,lockGen=stamp.lockGen,perks=active}
		end)
	end)
	if not activeAdminTarget(pl,profile) then return end
	local active=ok and type(record)=="table" and record.fence==stamp.fence and decodeLedger(record,os.time())
	if not active then
		if attempt<3 then task.delay(2^attempt,function() loadAdminPerks(pl,profile,attempt+1) end)
		else warn("[OwnerAdmin] private perk ledger unavailable for user "..tostring(pl.UserId)) end
		return
	end
	sessionPerks[pl]={fence=stamp.fence,generation=record.generation,perks=active,timers={}}
	for key,deadline in pairs(active) do queueExpiry(pl,profile,key,deadline) end
	publishPerks(pl,nil) -- rejoining or reconciling is not a grant notification
end
local function persistAdminPerk(pl,profile,key,expected,deadline)
	local entry=sessionPerks[pl]
	local store=getLedgerStore()
	if not entry or not store then return false,"Test perk storage is not ready." end
	local ok,record=pcall(function()
		return store:UpdateAsync(tostring(pl.UserId),function(old)
			if not hasAdminLedgerLease(pl,profile) or sessionPerks[pl]~=entry or type(old)~="table"
				or old.fence~=entry.fence or old.generation~=entry.generation then return nil end
			local now=os.time()
			local active=decodeLedger(old,now)
			if not active or active[key]~=expected or (deadline and deadline<=now) then return nil end
			active[key]=deadline
			return {v=1,generation=old.generation,fence=old.fence,saveSeq=old.saveSeq,lockGen=old.lockGen,perks=active}
		end)
	end)
	local expiryMap=ok and type(record)=="table" and record.fence==entry.fence and decodeLedger(record,os.time())
	if not expiryMap or expiryMap[key]~=deadline then
		-- An ambiguous acknowledgement is never success. Refresh authoritative
		-- state under a fresh fence without replaying notifications or edits.
		if activeAdminTarget(pl,profile) and sessionPerks[pl]==entry then
			sessionPerks[pl]=nil
			publishPerks(pl,nil)
			task.defer(loadAdminPerks,pl,profile,1)
		end
		return false,"Write was not confirmed. Refresh the grants before retrying."
	end
	if not activeAdminTarget(pl,profile) or sessionPerks[pl]~=entry then
		return true,"Saved for their next join.",false
	end
	entry.perks=expiryMap
	entry.timers[key]=nil
	if deadline then queueExpiry(pl,profile,key,deadline) end
	return true,nil,true
end

local function mountMainOwnerAdmin(owner)
	if owner.UserId ~= ADMIN_OWNER or owner.Parent ~= Players or not adminEnabled() or not isActive() then return end
	-- PlayerGui resets on character respawn; the owner Player lives for this connection.
	if owner:FindFirstChild("CCOwnerAdmin") then return end
	local remote = Instance.new("RemoteFunction")
	remote.Name = "CCOwnerAdmin"
	local last = -math.huge
	local pending
	local numeric = {
		balance={{"wallet","balance"},0,Protocol.MAX_SAFE},
		tix={{"wallet","tickets"},0,Protocol.MAX_SAFE},
		fraction={{"wallet","fraction"},0,PlayerDataService.FRACTION_SCALE-1},
		rebirths={{"rebirth","count"},0,Protocol.MAX_SAFE},
		clicks={{"stats","totalClicks"},0,Protocol.MAX_SAFE},
		opens={{"stats","totalOpens"},0,Protocol.MAX_SAFE},
		sales={{"stats","totalSales"},0,Protocol.MAX_SAFE},
		charges={{"q3","charges"},0,Q3Credits.Q3_CHARGE_MAX},
	}
	for _, id in ipairs({"click","luck","speed","slots","multi"}) do
		local def = UpgradeCatalog.byId[id]
		if def then numeric[id]={{"upgrades",id}, id=="multi" and 1 or 0, def.limit or Protocol.MAX_SAFE} end
	end
	local bounds = {
		Health={1,10000}, MaxHealth={1,10000}, WalkSpeed={0,250}, JumpPower={0,250}, JumpHeight={0,100},
	}
	local function integer(x,min,max)
		return type(x)=="number" and x>=min and x<=max and x%1==0
	end
	local function target(id)
		if not integer(id,1,Protocol.MAX_SAFE) or not isActive() then return end
		local pl = Players:GetPlayerByUserId(id)
		if not pl or pl.Parent~=Players then return end
		local profile = playerData:get(id)
		if not profile or not profile.loaded or profile.readOnly or not playerData:isJoinActive(id,profile.joinGen) then return end
		return pl,profile
	end
	local function perkKey(key)
		return type(key)=="string" and string.sub(key,1,5)=="perk:" and string.sub(key,6) or nil
	end
	local function current(pl,profile,key)
		local perk=perkKey(key)
		if perk and perks[perk] then return currentAdminGrant(pl,perk)~=nil end
		local spec = numeric[key]
		if spec then local path=spec[1]; return profile[path[1]][path[2]] end
		local h = pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
		if h and bounds[key] then return h[key],h end
	end
	local function publishEdit(pl,profile,key,value)
		-- Use the ordered delta stream. An out-of-band snapshot would settle or
		-- discard the recipient's unacknowledged case/sale requests.
		local delta = {quoteVersion=profile.quoteVersion}
		if key=="balance" then delta.balance=value
		elseif key=="tix" then delta.tickets=value
		elseif key=="fraction" then delta.fraction=value;delta.tickets=profile.wallet.tickets
		elseif key=="rebirths" then delta.rebirth={count=value}
		elseif key=="charges" then delta.charges=value
		elseif numeric[key][1][1]=="upgrades" then delta.kind=key;delta.newLevel=value end
		sendStream(pl,delta,"delta")
	end
	remote.OnServerInvoke = function(caller,op,id,key,val,minutes)
		if caller~=owner or caller.UserId~=ADMIN_OWNER or caller.Parent~=Players
			or remote.Parent~=owner or not adminEnabled() or not target(ADMIN_OWNER) then return false,"Not authorized." end
		local now = os.clock()
		if now-last<.15 then return false,"Try again in a moment." end
		last = now
		if op=="list" then
			local rows={}
			for _, pl in ipairs(Players:GetPlayers()) do
				if target(pl.UserId) then rows[#rows+1]={id=pl.UserId,name=pl.Name} end
			end
			table.sort(rows,function(a,b) return a.name<b.name end)
			return true,rows
		end
		if op=="commit" then
			local review=pending
			if not review or review.token~=id or now>review.expires then return false,"Review the edit again." end
			pending=nil
			local pl,p=target(review.id)
			if pl~=review.player or p~=review.profile then return false,"That player left or rejoined." end
			local res=router:runServerMutation(review.id,function(profile)
				if profile~=review.profile or not isActive() then return Protocol.err("STALE_QUOTE","Review the edit again.") end
				local old,h=current(pl,profile,review.key)
				if old~=review.old or h~=review.humanoid then return Protocol.err("STALE_QUOTE","The value changed. Review again.") end
				local perk=perkKey(review.key)
				if perk and perks[perk] then
					local real=entitlements:getEntitlements(pl.UserId).realPasses
					if review.value and real[perk] then return Protocol.err("STALE_QUOTE","Player already owns that Roblox pass.") end
					if review.value and perk=="tag" and not entitlements:hasVip(pl.UserId) then
						return Protocol.err("GAMEPASS_REQUIRED","Custom Tag needs VIP first.")
					end
					if currentAdminGrant(pl,perk)~=review.grant then return Protocol.err("STALE_QUOTE","Review the grant again.") end
					local expiry=review.value and os.time()+review.minutes*60 or nil
					local saved,message,live=persistAdminPerk(pl,profile,perk,review.grant,expiry)
					if not saved then return Protocol.err("UNAVAILABLE",message) end
					print(string.format("[OwnerAdmin] actor=%d target=%d field=%s previous=%s value=%s durationMinutes=%s durablePerk=true",
						owner.UserId,pl.UserId,review.key,tostring(old),tostring(review.value),tostring(review.minutes or 0)))
					if live then publishPerks(pl,review.value and {perk=perk,minutes=review.minutes} or nil) end
					return Protocol.ok({adminMessage=message},nil)
				end
				local spec=numeric[review.key]
				if spec then
					local path=spec[1]
					profile[path[1]][path[2]]=review.value
					profile.quoteVersion+=1
					profile.stateRev+=1
					playerData:markDirty(profile)
				else
					if not h or h.Health<=0 then return Protocol.err("STALE_QUOTE","Character no longer loaded.") end
					if review.key=="Health" and review.value>h.MaxHealth then return Protocol.err("INVALID_PAYLOAD","Health cannot exceed MaxHealth.") end
					if review.key=="JumpPower" then h.UseJumpPower=true end
					if review.key=="JumpHeight" then h.UseJumpPower=false end
					h[review.key]=review.value
				end
				print(string.format("[OwnerAdmin] actor=%d target=%d field=%s previous=%s value=%s persistentField=%s",
					owner.UserId,pl.UserId,review.key,tostring(old),tostring(review.value),tostring(spec~=nil)))
				if spec then publishEdit(pl,profile,review.key,review.value) end
				return Protocol.ok(nil,nil)
			end)
			return res.ok==true,res.ok and ((res.data and res.data.adminMessage) or "Applied and logged.") or (res.message or "Edit rejected.")
		end
		local pl,p=target(id)
		if not pl then return false,"Player is not loaded in this server." end
		if op=="read" then
			local fields={}
			for field in pairs(numeric) do fields[field]=current(pl,p,field) end
			for field in pairs(bounds) do fields[field]=current(pl,p,field) end
			local ent=entitlements:getEntitlements(pl.UserId)
			local remaining={}
			for key in pairs(perks) do
				local grant=currentAdminGrant(pl,key)
				if grant then remaining[key]=math.max(0,grant-os.time()) end
			end
			return true,{fields=fields,passes=ent.realPasses,testPerks=ent.testPerks,remaining=remaining,perkStorageReady=sessionPerks[pl]~=nil}
		end
		if op~="prepare" or type(key)~="string" or #key>24 then return false,"Unsupported action." end
		pending=nil
		local spec=numeric[key] or bounds[key]
		local old,h=current(pl,p,key)
		local perk=perkKey(key)
		if perk and perks[perk] then
			if not sessionPerks[pl] then return false,"Test perk storage is not ready." end
			if type(val)~="boolean" or val==old then return false,"No change to apply." end
			if val then
				if minutes==nil then minutes=30 end
				if not integer(minutes,1,1440) then return false,"Enter a whole duration of 1–1440 minutes." end
			elseif minutes~=nil then return false,"A revoke does not take a duration." end
			local e=entitlements:getEntitlements(id)
			if val and e.realPasses[perk] then return false,"Player already owns that Roblox pass." end
			if val and perk=="tag" and not entitlements:hasVip(id) then return false,"Custom Tag needs VIP first." end
			local token=generateGuid and generateGuid()
			if not token then return false,"Cannot confirm safely. Try again later." end
			pending={token=token,expires=now+20,id=id,player=pl,profile=p,key=key,value=val,old=old,
				minutes=minutes,grant=currentAdminGrant(pl,perk),humanoid=nil}
			local detail=val and string.format(" for %d min (continues offline)",minutes) or ""
			return true,{token=token,summary=string.format("@%s: %s %s%s",pl.Name,val and "grant" or "revoke",perks[perk],detail)}
		end
		local low,high
		if numeric[key] then low,high=spec[2],spec[3]
		elseif spec then low,high=spec[1],spec[2] end
		if old==nil or not low or not integer(val,low,high) then return false,"Value is out of range." end
		if key=="Health" and (h.Health<=0 or val>h.MaxHealth) then return false,"Health must be valid for a living character." end
		if old==val then return false,"No change to apply." end
		local token=generateGuid and generateGuid()
		if not token then return false,"Cannot confirm safely. Try again later." end
		pending={token=token,expires=now+20,id=id,player=pl,profile=p,key=key,value=val,old=old,humanoid=h}
		return true,{token=token,summary=string.format("@%s: %s %s → %s",pl.Name,key,tostring(old),tostring(val))}
	end
	remote.Parent=owner
end
