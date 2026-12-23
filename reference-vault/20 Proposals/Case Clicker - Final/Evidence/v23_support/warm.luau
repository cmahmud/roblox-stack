-- One worker and at most 16 temporary image probes. Loading a new receipt cancels
-- stale *queued* work, not the in-flight ContentProvider call. Prioritize the hero/visible reel.
local caseThumbWarm=(function()
	local epoch,queue,working=0,{},false
	local loaded,order={},{}
	local function remember(uri)
		if loaded[uri] then return end
		loaded[uri]=true;table.insert(order,uri)
		if #order>384 then loaded[table.remove(order,1)]=nil end
	end
	local function pump()
		if working then return end
		working=true
		task.spawn(function()
			while #queue>0 do
				local group={}
				local probes={}
				for _=1,math.min(16,#queue) do
					local uri=table.remove(queue)
					if not loaded[uri] then
						local pic=Instance.new("ImageLabel");pic.Image=uri
						probes[#probes+1]=pic;group[#group+1]=uri
					end
				end
				if #probes>0 then
					pcall(function()
						game:GetService("ContentProvider"):PreloadAsync(probes,function(uri,status)
							if status==Enum.AssetFetchStatus.Success then remember(uri) end
						end)
					end)
					for i,pic in ipairs(probes) do if pic.IsLoaded then remember(group[i]) end;pic:Destroy() end
				end
				if #queue>0 then task.wait() end
			end
			working=false
		end)
	end
	return {
		begin=function(winnerEntry,strip,batch)
			epoch+=1;table.clear(queue)
			local seen={}
			local ordered={}
			local function add(e)
				if not e then return end
				local uri=collectibleUri(e)
				if not seen[uri] and not loaded[uri] then seen[uri]=true;ordered[#ordered+1]=uri end
			end
			add(winnerEntry);for _,e in ipairs(strip) do add(e) end
			if batch then for _,g in ipairs(batch) do add(pool[g[1]]) end end
			for i=#ordered,1,-1 do queue[#queue+1]=ordered[i] end
			pump()
		end,
		clear=function() epoch+=1;table.clear(queue) end,
	}
end)()
