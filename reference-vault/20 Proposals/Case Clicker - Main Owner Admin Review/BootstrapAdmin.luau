local function mountMainOwnerAdmin(owner)
	if not adminEnabled or owner.UserId ~= ADMIN_OWNER or owner.Parent ~= Players then return end
	local gui=owner:WaitForChild("PlayerGui",10)
	if not gui or owner.Parent ~= Players or gui:FindFirstChild("CCOwnerAdmin") then return end
	local remote=Instance.new("RemoteFunction")
	remote.Name="CCOwnerAdmin"
	local last=-math.huge
	local pending
	local numeric={
		balance={{"wallet","balance"},0,Protocol.MAX_SAFE},
		tix={{"wallet","tickets"},0,Protocol.MAX_SAFE},
		fraction={{"wallet","fraction"},0,PlayerDataService.FRACTION_SCALE-1},
		rebirths={{"rebirth","count"},0,Protocol.MAX_SAFE},
		clicks={{"stats","totalClicks"},0,Protocol.MAX_SAFE},
		opens={{"stats","totalOpens"},0,Protocol.MAX_SAFE},
		sales={{"stats","totalSales"},0,Protocol.MAX_SAFE},
		charges={{"q3","charges"},0,1000000},
	}
	for _, id in ipairs({"click","luck","speed","slots","multi"}) do
		local def=UpgradeCatalog.byId[id]
		if def then numeric[id]={{"upgrades",id},id=="multi" and 1 or 0,def.limit or Protocol.MAX_SAFE} end
	end
	local bounds={
		Health={1,10000}, MaxHealth={1,10000}, WalkSpeed={0,250}, JumpPower={0,250}, JumpHeight={0,100},
	}
	local function integer(x,min,max)
		return type(x)=="number" and x>=min and x<=max and x%1==0
	end
	local function target(id)
		if not integer(id,-Protocol.MAX_SAFE,Protocol.MAX_SAFE) then return end
		local pl=Players:GetPlayerByUserId(id)
		if not pl or pl.Parent~=Players then return end
		local p=playerData:get(id)
		if not p or not p.loaded or p.readOnly or not isActive() then return end
		return pl,p
	end
	local function current(pl,p,key)
		local spec=numeric[key]
		if spec then local path=spec[1];return p[path[1]][path[2]] end
		local h=pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
		if h and bounds[key] then return h[key],h end
	end
	remote.OnServerInvoke=function(caller,op,id,key,val)
		if not adminEnabled or caller~=owner or caller.UserId~=ADMIN_OWNER or caller.Parent~=Players then return false,"Not authorized." end
		local now=os.clock()
		if now-last<.15 then return false,"Try again in a moment." end
		last=now
		if op=="list" then
			local rows={}
			for _,pl in ipairs(Players:GetPlayers()) do
				if target(pl.UserId) then rows[#rows+1]={id=pl.UserId,name=pl.Name} end
			end
			table.sort(rows,function(a,b) return a.name<b.name end)
			return true,rows
		end
		if op=="commit" then
			local review=pending
			pending=nil
			if not review or review.token~=id or now>review.expires then return false,"Review the edit again." end
			local pl,p=target(review.id)
			if pl~=review.player or p~=review.profile then return false,"That player left or rejoined." end
			local res=router:runServerMutation(review.id,function(profile)
				local old,h=current(pl,profile,review.key)
				if old~=review.old or h~=review.humanoid then return Protocol.err("STALE_QUOTE","The value changed. Review again.") end
				local spec=numeric[review.key]
				if spec then
					local path=spec[1]
					profile[path[1]][path[2]]=review.value
					profile.quoteVersion+=1
					profile.stateRev+=1
					playerData:markDirty(profile)
				else
					if not h then return Protocol.err("STALE_QUOTE","Character no longer loaded.") end
					if review.key=="Health" and review.value>h.MaxHealth then return Protocol.err("INVALID_PAYLOAD","Health cannot exceed MaxHealth.") end
					if review.key=="JumpPower" then h.UseJumpPower=true end
					if review.key=="JumpHeight" then h.UseJumpPower=false end
					h[review.key]=review.value
				end
				print(string.format("[OwnerAdmin] actor=%d target=%d field=%s previous=%s value=%s persistentField=%s",
					owner.UserId,pl.UserId,review.key,tostring(old),tostring(review.value),tostring(spec~=nil)))
				if spec then
					local snap=playerData:snapshot(profile)
					snap.lastReceipt=nil
					snap.entitlements=entitlements:getEntitlements(pl.UserId)
					sendStream(pl,snap,"snapshot")
				end
				return Protocol.ok(nil,nil)
			end)
			return res.ok==true,res.ok and "Applied and logged." or (res.message or "Edit rejected.")
		end
		local pl,p=target(id)
		if not pl then return false,"Player is not loaded in this server." end
		if op=="read" then
			local fields={}
			for field in pairs(numeric) do fields[field]=current(pl,p,field) end
			for field in pairs(bounds) do fields[field]=current(pl,p,field) end
			local ent=entitlements:getEntitlements(pl.UserId)
			return true,{fields=fields,passes={skip=ent.skip,vip=ent.vip,radio=ent.radio,tag=ent.tag}}
		end
		if op~="prepare" or type(key)~="string" or #key>24 then return false,"Unsupported action." end
		pending=nil
		local spec=numeric[key] or bounds[key]
		local old,h=current(pl,p,key)
		local low,high
		if numeric[key] then low,high=spec[2],spec[3]
		elseif spec then low,high=spec[1],spec[2] end
		if old==nil or not low or not integer(val,low,high) then return false,"Value is out of range." end
		if key=="Health" and val>h.MaxHealth then return false,"Health cannot exceed MaxHealth." end
		if old==val then return false,"No change to apply." end
		local token=generateGuid and generateGuid()
		if not token then return false,"Cannot confirm safely. Try again later." end
		pending={token=token,expires=now+20,id=id,player=pl,profile=p,key=key,value=val,old=old,humanoid=h}
		return true,{token=token,summary=string.format("@%s: %s %s → %s",pl.Name,key,tostring(old),tostring(val))}
	end
	remote.Parent=gui
end
