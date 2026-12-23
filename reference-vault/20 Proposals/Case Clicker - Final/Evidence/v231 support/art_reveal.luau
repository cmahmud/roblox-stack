-- Measure the *currently displayed* receipt, using actual native GUI IsLoaded,
-- not a PreloadAsync return, thumbnail assignment, or a previous receipt.
local function revealPictures(host,artRoot,x,y,w,h,expected)
	local id=receipt
	local thumbs={}
	for _,p in ipairs(artRoot:GetDescendants()) do
		if p:IsA("ImageLabel") and p.Name=="NativeCopyThumbnail" and (not expected or expected[p.Image]) then
			thumbs[#thumbs+1]=p
		end
	end
	local function current()
		return sf:GetAttribute("CaseArtReceiptId")==id and receipt==id and host.Parent~=nil and artRoot.Parent~=nil
	end
	local function status()
		local unseen=false
		for _,p in ipairs(thumbs) do
			if not p.Parent then return "superseded" end
			if not p.IsLoaded then
				if p.Parent:GetAttribute("ThumbnailState")=="unavailable" then unseen=true else return "pending" end
			end
		end
		return (#thumbs==0 or unseen) and "unavailable" or "ready"
	end
	local function measured(state)
		if not current() or sf:GetAttribute("CaseArtRevealState")~="pending" then return end
		if state=="superseded" then
			-- Scroll/rebind hid original rows before their art arrived: not a load measurement.
			sf:SetAttribute("CaseArtRevealState","interrupted")
			return
		end
		if sf:GetAttribute("CaseArtRevealMode")=="skip" then
			local t=caseThumbWarm.veilStarted
			sf:SetAttribute("CaseSkipVeilMs",t and math.round((os.clock()-t)*1000) or 0)
		end
		sf:SetAttribute("CaseArtRevealState",state)
	end
	local old=host:FindFirstChild("ArtworkHydration")
	if old then old:Destroy() end
	local now=status()
	if now~="pending" then measured(now);return end
	local cover=edge(host,"ArtworkHydration",C("FAF8F4"),x,y,w,h,0)
	cover.ZIndex=8;cover.Active=false
	local caption=readout(cover,"Loading","Loading artwork…",4,0,w-8,h,17,mid,Enum.Font.SourceSansSemibold)
	caption.ZIndex=9
	if current() and not caseThumbWarm.veilStarted then caseThumbWarm.veilStarted=os.clock() end
	task.spawn(function()
		while current() and cover.Parent and status()=="pending" do task.wait(.03) end
		if not cover.Parent then return end
		if current() then measured(status()) end
		cover:Destroy()
	end)
end
