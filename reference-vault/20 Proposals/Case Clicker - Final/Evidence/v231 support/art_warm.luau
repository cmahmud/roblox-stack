-- Two bounded lanes. A cold picker request never holds up the committed winner.
-- Roblox cannot cancel an in-flight PreloadAsync; switching cancels everything
-- not sent yet, and the only carry-over is the small batch already in flight.
local caseThumbWarm=(function()
	local loaded,order={},{}
	local picker={queue={},busy=false,batch=4,gap=.20}
	local result={queue={},busy=false,batch=8,gap=.06}
	local chosen=nil
	local function remember(uri)
		if loaded[uri] then return end
		loaded[uri]=true;table.insert(order,uri)
		if #order>384 then loaded[table.remove(order,1)]=nil end
	end
	local function run(lane,uris)
		table.clear(lane.queue)
		local seen={}
		local ordered={}
		for _,u in ipairs(uris) do
			if not seen[u] and not loaded[u] then ordered[#ordered+1]=u;seen[u]=true end
		end
		for i=#ordered,1,-1 do lane.queue[#lane.queue+1]=ordered[i] end
		if lane.busy or #lane.queue==0 then return end
		lane.busy=true
		task.spawn(function()
			while #lane.queue>0 do
				local probes,ids={},{}
				for _=1,math.min(lane.batch,#lane.queue) do
					local uri=table.remove(lane.queue)
					if not loaded[uri] then
						local pic=Instance.new("ImageLabel");pic.Image=uri
						probes[#probes+1]=pic;ids[#ids+1]=uri
					end
				end
				if #probes>0 then
					pcall(function()
						game:GetService("ContentProvider"):PreloadAsync(probes,function(uri,status)
							if table.find(ids,uri) and status==Enum.AssetFetchStatus.Success then remember(uri) end
						end)
					end)
					for i,pic in ipairs(probes) do
						if pic.IsLoaded then remember(ids[i]) end
						pic:Destroy()
					end
				end
				if #lane.queue>0 then task.wait(lane.gap) end
			end
			lane.busy=false
		end)
	end
	local api={veilStarted=nil}
	function api.select(caseId)
		if caseId==chosen then return end
		chosen=caseId
		local hints=RepS:GetAttribute("CaseArtHints"..caseId)
		local uris={}
		for id in string.gmatch(type(hints)=="string" and hints or "","%d+") do
			uris[#uris+1]=collectibleUri({assetId=id})
			if #uris>=24 then break end
		end
		run(picker,uris)
	end
	function api.visibleCount(h)
		local lineH=math.clamp(math.floor(h*.14),27,42)
		local fh=math.clamp(math.floor(h*.19),35,48)
		local rh=math.clamp(math.floor(h*.20),44,63)
		return math.clamp(math.ceil(math.max(30,h-lineH-23-fh-4)/rh)+2,1,12)
	end
	function api.begin(winnerEntry,strip,batch,visibleCount)
		chosen=nil;table.clear(picker.queue);api.veilStarted=nil
		local uris={collectibleUri(winnerEntry)}
		for i=1,math.min(8,#strip) do uris[#uris+1]=collectibleUri(strip[i]) end
		if batch then
			for i=1,math.min(visibleCount,#batch) do
				local e=pool[batch[i][1]]
				if e then uris[#uris+1]=collectibleUri(e) end
			end
		end
		run(result,uris)
	end
	function api.clear()
		chosen=nil;api.veilStarted=nil;table.clear(picker.queue);table.clear(result.queue)
	end
	return api
end)()
