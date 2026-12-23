local QA_OWNER_ID = 876031042 -- p1lr; never authorize by displayed or typed name.
local qaPasses = {skip=false,vip=false,radio=false,tag=false}
local qaOriginalOwned = entitlements._rawOwned
function entitlements:_rawOwned(uid,key)
	if uid==QA_OWNER_ID and qaPasses[key]~=nil then return qaPasses[key] end
	return qaOriginalOwned(self,uid,key)
end

local function mountOwnerQA(player)
	if player.UserId~=QA_OWNER_ID then return end
	local gui=player:WaitForChild("PlayerGui",10)
	if not gui or player.Parent~=Players then return end
	local bridge=Instance.new("RemoteFunction")
	bridge.Name="CCPrivateOwnerQA"
	local last=-1
	local counts={clicks="totalClicks",opens="totalOpens",sales="totalSales"}
	local function n(value,lo,hi)
		if type(value)~="number" or value~=value or value%1~=0 or value<lo or value>hi then return nil end
		return value
	end
	bridge.OnServerInvoke=function(caller,key,value,qty)
		if caller~=player or caller.UserId~=QA_OWNER_ID or caller.Parent~=Players or not RunService:IsStudio() or game.PlaceId~=0 or game.GameId~=0 then
			return false,"Local owner only."
		end
		if type(key)~="string" or #key>32 then return false,"Invalid field." end
		local now=os.clock()
		if now-last<0.09 then return false,"Try that again." end
		last=now
		local p=playerData:get(caller.UserId)
		if not p or not p.loaded or p.readOnly or not isActive() then return false,"Profile not ready." end
		if key=="read" then
			local out={balance=p.wallet.balance,tix=p.wallet.tickets,fraction=p.wallet.fraction,rebirths=p.rebirth.count,clicks=p.stats.totalClicks,opens=p.stats.totalOpens,sales=p.stats.totalSales,charges=p.q3.charges}
			for k,v in pairs(p.upgrades) do out[k]=v end
			for k,v in pairs(qaPasses) do out["pass_"..k]=v end
			local h=caller.Character and caller.Character:FindFirstChildOfClass("Humanoid")
			if h then out.health=h.Health;out.maxHealth=h.MaxHealth;out.walk=h.WalkSpeed;out.jumpPower=h.JumpPower;out.jumpHeight=h.JumpHeight end
			return true,out
		end
		local result=router:runServerMutation(caller.UserId,function(profile)
			local id=key:match("^pass_(%l+)$")
			local h=caller.Character and caller.Character:FindFirstChildOfClass("Humanoid")
			local max=Protocol.MAX_SAFE
			local fieldChanged=true
			if id and qaPasses[id]~=nil and type(value)=="boolean" then
				qaPasses[id]=value
				pushEntitlements(caller.UserId,entitlements:getEntitlements(caller.UserId))
			elseif key=="balance" and n(value,0,max) then profile.wallet.balance=value
			elseif key=="tix" and n(value,0,max) then profile.wallet.tickets=value
			elseif key=="fraction" and n(value,0,PlayerDataService.FRACTION_SCALE-1) then profile.wallet.fraction=value
			elseif key=="rebirths" and n(value,0,max) then profile.rebirth.count=value
			elseif counts[key] and n(value,0,max) then profile.stats[counts[key]]=value
			elseif key=="charges" and n(value,0,1000000) then profile.q3.charges=value
			elseif UpgradeCatalog.byId[key] and n(value,key=="multi" and 1 or 0,UpgradeCatalog.byId[key].limit or max) then
				profile.upgrades[key]=value
			elseif key=="item" and n(value,1,max) and n(qty,1,max) then
				local entry=registry.byId[value]
				if not entry then return Protocol.err("INVALID_PAYLOAD","Use a supported case-pool asset ID.") end
				local ok,reason=inventory:grantCopy(profile,entry,qty)
				if not ok then return Protocol.err(reason) end
				invValuePublisher:publishNow(caller,profile)
			elseif key=="empty" and value==true then
				table.clear(profile.inventory)
				table.clear(profile.equipped)
				profile.invVersion+=1
				invValuePublisher:publishNow(caller,profile)
				local rec=playerReconcilers[caller]
				if rec then rec:requestReconcile("local QA reset") end
			elseif h and key=="health" and n(value,1,math.floor(h.MaxHealth)) then h.Health=value;fieldChanged=false
			elseif h and key=="maxHealth" and n(value,1,10000) then h.MaxHealth=value;h.Health=math.min(h.Health,value);fieldChanged=false
			elseif h and key=="walk" and n(value,0,250) then h.WalkSpeed=value;fieldChanged=false
			elseif h and key=="jumpPower" and n(value,0,250) then h.UseJumpPower=true;h.JumpPower=value;fieldChanged=false
			elseif h and key=="jumpHeight" and n(value,0,100) then h.UseJumpPower=false;h.JumpHeight=value;fieldChanged=false
			elseif key=="respawn" and value==true then r6Spawner:spawnPlayer(caller);fieldChanged=false
			else return Protocol.err("INVALID_PAYLOAD","Unknown field or value out of range.") end
			if fieldChanged then
				profile.quoteVersion+=1
				profile.stateRev+=1
				profile.dirty=true
				profile.dirtyRev=(profile.dirtyRev or 0)+1
				local snap=playerData:snapshot(profile)
				snap.entitlements=entitlements:getEntitlements(caller.UserId)
				-- Don't repop the previous case reward when editing a QA field.
				snap.lastReceipt=nil
				sendStream(caller,snap,"snapshot")
			end
			return Protocol.ok(nil,nil)
		end)
		return result.ok==true,result.ok and "Applied to this local session." or (result.message or result.code)
	end
	bridge.Parent=gui
end
