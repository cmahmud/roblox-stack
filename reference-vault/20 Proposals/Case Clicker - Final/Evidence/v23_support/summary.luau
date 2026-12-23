-- Show disclosure only after the native visible thumbnails load. On a cold
-- request retain live footer actions during loading; never gate Open Again/Sell.
local function revealPictures(host,artRoot,x,y,w,h,expected)
	local thumbs={}
	for _,p in ipairs(artRoot:GetDescendants()) do
		if p:IsA("ImageLabel") and p.Name=="NativeCopyThumbnail" and
			(not expected or expected[p.Image]) then thumbs[#thumbs+1]=p end
	end
	if #thumbs==0 then return end
	local function pending()
		for _,p in ipairs(thumbs) do
			if p.Parent and not p.IsLoaded and p.Parent:GetAttribute("ThumbnailState")~="unavailable" then return true end
		end
		return false
	end
	local old=host:FindFirstChild("ArtworkHydration")
	if old then old:Destroy() end
	if not pending() then return end
	local cover=edge(host,"ArtworkHydration",C("FAF8F4"),x,y,w,h,0)
	cover.ZIndex=8;cover.Active=false
	local caption=readout(cover,"Loading","Loading artwork…",4,0,w-8,h,17,mid,Enum.Font.SourceSansSemibold)
	caption.ZIndex=9
	task.spawn(function()
		while cover.Parent and pending() do task.wait(.065) end
		if cover.Parent then cover:Destroy() end
	end)
end

-- Reusable, bounded row pool: only the visible portion of a high-level batch
-- mounts Roblox GUI/thumbnail instances, whether the receipt has 2 or 1,949 stacks.
local function batchSummary(w,h)
	local r=serverLastReceipt
	local id=r.id
	local bw=math.min(w,math.floor(550*pref/100));local x=math.floor((w-bw)/2)
	local host=edge(panel,"BatchResults",white,x,0,bw,h,.04)
	local deco=facetPaper(host,bw,h,brights[index]);deco.ZIndex=1
	local lineH=math.clamp(math.floor(h*.14),27,42)
	readout(host,"Caption",comma(r.qty).." opened  ·  "..#r.groups.." rewards",8,0,bw-47,lineH,math.clamp(lineH*.58,15,21),text,Enum.Font.SourceSansBold,left)
	local status=readout(host,"GrandTotal","Total value  "..compact(r.total or 0),8,lineH-1,bw-16,21,16,C("086442"),Enum.Font.SourceSansSemibold,left)
	local function here() return active("Reward") and serverLastReceipt==r and host.Parent==panel end
	local function key(parent,name,caption,xx,yy,ww,hh,color,fn)
		local b=button(parent,name);box(b,xx,yy,ww,hh);b.BackgroundTransparency=.09;b.BackgroundColor3=color
		readout(b,"Caption",caption,1,0,ww-2,hh,math.clamp(hh*.50,13,18),text,Enum.Font.SourceSansBold)
		b.Activated:Connect(function() if here() then fn() end end);return b
	end
	key(host,"Close","×",bw-39,1,37,lineH,C("E5E7EF"),function() close() end)
	local y0=lineH+23;local fh=math.clamp(math.floor(h*.19),35,48)
	local rh=math.clamp(math.floor(h*.20),44,63);local sh=math.max(30,h-y0-fh-4)
	local list=Instance.new("ScrollingFrame");list.Name="BatchList";list.Parent=host
	list.BackgroundTransparency=1;list.BorderSizePixel=0;list.ScrollBarThickness=4
	box(list,3,y0,bw-6,sh);list.CanvasSize=UDim2.fromOffset(0,#r.groups*rh)
	local fkey=(bw-10)/3
	local busy=false;local confirm
	local function hideConfirm() if confirm then confirm:Destroy();confirm=nil end end
	local function completeSale(item)
		if busy or openInFlight or not here() then return end
		busy=true;hideConfirm()
		local a=awaitIntent("Sell",{receiptId=id,stackId=item,quoteVersion=serverInvVersion},{requestId=newRequestId("batchsell")})
		busy=false
		if not here() then return end
		if a and a.ok then
			local paid=a.data and a.data.payout or 0
			status.Text="SOLD  +"..compact(paid).." Case-Bux  ·  Total "..compact(r.total or 0)
			soundMotion("sold",1,.36);list:SetAttribute("ReceiptRefresh",(list:GetAttribute("ReceiptRefresh") or 0)+1)
		else status.Text=netErrorText(a and a.code or "STALE_QUOTE",a and a.message) end
	end
	local function sell(item)
		if busy or openInFlight then return end
		if not saleConfirmEnabled() then completeSale(item);return end
		hideConfirm()
		confirm=edge(host,"ConfirmSale",white,1,h-fh-3,bw-2,fh+2,0)
		local cb=math.max(80,math.floor(bw*.27))
		readout(confirm,"Prompt",item and "Sell this reward?" or "Sell all eligible rewards?",3,0,bw-2*cb-5,fh,14,text,Enum.Font.SourceSansBold,left)
		key(confirm,"Cancel","Cancel",bw-2*cb-4,1,cb-2,fh,C("D6E6F2"),hideConfirm)
		key(confirm,"Confirm","Confirm",bw-cb-3,1,cb,fh,C("FFA29C"),function() completeSale(item) end)
	end
	key(host,"OpenAgain","Open Again",3,h-fh,fkey,fh,C("95CAFF"),function()
		if busy or openInFlight then return end
		if not openingQuote(r.qty).accepted then openQuantity("Reward",r.qty,id);return end
		start(r.qty,id)
	end)
	key(host,"SellResults","Sell All Results",5+fkey,h-fh,fkey,fh,C("FFA29C"),function() sell(nil) end)
	key(host,"KeepAll","Keep All",7+2*fkey,h-fh,fkey,fh,C("DBCAFF"),function()
		if not busy and not openInFlight then state="Select";soundMotion("kept",1,.30);rebuild() end
	end)
	local mounted={};local last=-1
	local function draw(force)
		if not here() then return end
		local first=math.clamp(math.floor(list.CanvasPosition.Y/rh)+1,1,#r.groups)
		if first==last and not force then return end
		last=first
		local finish=math.min(#r.groups,first+math.ceil(sh/rh)+1)
		for pos,obj in pairs(mounted) do
			if force or pos<first or pos>finish then obj:Destroy();mounted[pos]=nil end
		end
		for pos=first,finish do
			if mounted[pos] then continue end
			local g=r.groups[pos];local e=pool[g[1]]
			if not e then continue end
			local inv=inventorySurface.rebirthData and inventorySurface.rebirthData()
			local owned=inv and inv:get(g[1])
			local row=edge(list,"Reward"..pos,C("F4F6FA"),0,(pos-1)*rh,bw-12,rh-3,.14)
			mounted[pos]=row
			local hero=edge(row,"Rarity",brights[e.rarity],0,0,rh-3,rh-3,pos==1 and 0 or .2)
			local pic=collectibleImage(hero,e);scale(pic,0,0,1,1);hero.ClipsDescendants=true
			if pos==1 then
				local stroke=Instance.new("UIStroke");stroke.Color=brights[e.rarity];stroke.Thickness=2;stroke.Parent=hero
				local glint=Instance.new("UIGradient");glint.Color=ColorSequence.new(white,brights[e.rarity]);glint.Rotation=35;glint.Parent=hero
			end
			local kw=math.clamp(math.floor(bw*.13),44,66)
			local info=math.max(40,bw-rh-2*kw-28)
			local nm=readout(row,"Name",e.name,rh+3,0,info,math.floor(rh*.49),math.min(18,rh*.34),text,Enum.Font.SourceSansBold,left)
			nm.TextTruncate=Enum.TextTruncate.AtEnd
			local sold=(g[3] or 0)>=g[2] or not owned
			readout(row,"QuantityValue",(sold and "SOLD  ·  " or "×"..comma(g[2]).."  ·  ")..compact(e.unitValue*g[2]),rh+3,math.floor(rh*.46),info,rh*.45,14,mid,Enum.Font.SourceSansSemibold,left)
			local canSell=not sold and owned and not owned.locked and not owned.equipped
			local b=key(row,"Sell",sold and "Sold" or "Sell",bw-2*kw-19,3,kw,rh-9,canSell and C("FFC2BC") or C("E0E5EA"),function() if canSell then sell(g[1]) end end)
			b.Active=canSell==true
			local canEquip=not sold and owned and owned.equippable==true and inventorySurface.earnedWear~=nil
			local eb=key(row,"Equip",owned and owned.equipped and "Unequip" or "Equip",bw-kw-16,3,kw,rh-9,canEquip and C("ACEAC2") or C("E0E5EA"),function()
				if busy or not canEquip then return end
				inventorySurface.earnedWear.toggle(owned)
				if here() then draw(true) end
			end)
			eb.Active=canEquip==true
		end
	end
	list:GetPropertyChangedSignal("CanvasPosition"):Connect(function() draw(false) end)
	list:GetAttributeChangedSignal("ReceiptRefresh"):Connect(function() draw(true) end)
	draw(true)
	revealPictures(host,list,3,y0,bw-6,sh,nil)
end
