-- The register's compact paper confirmation: one edit row, one live total,
-- then explicit Cancel / Open. Focus loss and keyboard Done never open a case.
local function pickerCurrent(d)
	return active("Quantity") and quantityDraft==d and d.tier==index
end
local function closeQuantity(d)
	if not pickerCurrent(d) then return end
	quantityDraft=nil;refreshQuantity=nil
	state=d.back;oddsOpen=d.odds
	rebuild()
end
openQuantity=function(back,requested,from)
	if not active(back) or (back~="Select" and back~="Reward" and back~="Sold") then return end
	if back~="Select" and from~=receipt then return end
	quantityDraft={back=back,tier=index,text=string.format("%.0f",requested or 1),from=from or 0,odds=oddsOpen}
	state="Quantity";oddsOpen=false
	rebuild()
	soundMotion("catchA",1.08,.12)
end
renderQuantity=function(w,h)
	local d=quantityDraft
	if not pickerCurrent(d) then return end
	d.homeY=panel.Position.Y.Offset
	panel.BackgroundColor3=sheet;panel.BackgroundTransparency=.015
	local paper=facetPaper(panel,w,h,paints[index])
	paper.Name="QuantityPicker"
	local line=Instance.new("UIStroke")
	line.Thickness=1;line.Transparency=.30;line.Color=C("3D4D66");line.Parent=panel
	local pad=w<314 and 8 or 12
	local usable=w-2*pad
	local controlY,foot=48,h-49
	local helpY=math.max(96,foot-41)
	local accent=registerInks[index]
	local ico=frame(paper,"CaseMiniature",sheet,1);box(ico,pad,4,42,32)
	catalogIcon(ico,index)
	readout(paper,"PickerHeading","Open "..names[index].." Case",pad+48,0,w-pad-99,47,w<314 and 21 or 25,accent,Enum.Font.SourceSansBold,left)
	edge(paper,"HeaderRule",accent,pad,46,usable,1,.67)
	local x=pad
	local minusW,plusW,maxW,gap=48,48,58,4
	local inputW=usable-minusW-plusW-maxW-gap*3
	local inputX=x+minusW+gap
	local plusX=inputX+inputW+gap
	local maxX=w-pad-maxW
	local field=Instance.new("TextBox")
	field.Name="CaseQuantityInput";field.Text=d.text;field.PlaceholderText="Quantity"
	field.ClearTextOnFocus=false;field.MultiLine=false;field.ClipsDescendants=true
	field.TextWrapped=false;field.TextScaled=true;field.TextColor3=ink
	field.PlaceholderColor3=C("4C5D73");field.Font=Enum.Font.SourceSansBold
	field.BackgroundColor3=C("FBFDFF");field.BorderSizePixel=0
	local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,4);c.Parent=field
	local track=Instance.new("UIStroke");track.Color=accent;track.Transparency=.53;track.Parent=field
	local typeLimit=Instance.new("UITextSizeConstraint");typeLimit.MinTextSize=10;typeLimit.MaxTextSize=26;typeLimit.Parent=field
	box(field,inputX,controlY,inputW,48);field.Parent=paper
	local helper=readout(paper,"QuantityLimit","",pad,controlY+48,usable,14,13,mid,nil,left)
	helper.Visible=helpY>=controlY+62
	local total=readout(paper,"QuantityTotal","",pad,helpY,usable,20,w<314 and 19 or 22,C("09583F"),Enum.Font.SourceSansBold,left)
	local status=readout(paper,"QuantityStatus","",pad,helpY+20,usable,18,14,mid,nil,left)
	local buttonW=math.floor((usable-6)*.42)
	local width=usable-buttonW-6
	local cancel=key(paper,"CancelQuantity","CANCEL",pad,foot,buttonW,48,C("DCE7F4"),ink,function() closeQuantity(d) end,17)
	local submit
	local function guarded()
		return pickerCurrent(d) and field:IsDescendantOf(panel)
	end
	local function qNow() return openingQuote(field.Text) end
	local function editCount(n)
		if guarded() and n and n>=1 then
			field.Text=string.format("%.0f",n)
			-- Assigning the same text need not emit Roblox TextChanged.
			if refreshQuantity then refreshQuantity() end
			soundMotion("catchA",1.16,.09)
		end
	end
	local minus=key(paper,"CaseQuantityMinus","−",x,controlY,minusW,48,C("E1EAF5"),ink,function()
		local q=qNow();if q.count and q.count>1 then editCount(q.count-1) end
	end,24)
	local plus=key(paper,"CaseQuantityPlus","+",plusX,controlY,plusW,48,C("E1EAF5"),ink,function()
		local q=qNow()
		if q.cap>0 and (not q.count or q.count<q.cap) then editCount((q.count or 0)+1) end
	end,23)
	local max=key(paper,"CaseQuantityMax","MAX",maxX,controlY,maxW,48,C("E3D4FA"),C("422A67"),function()
		local q=qNow();if q.cap>0 then editCount(q.cap) end
	end,17)
	submit=key(paper,"ConfirmQuantity","OPEN",pad+buttonW+6,foot,width,48,green,C("082D1E"),function()
		if not guarded() then return end
		local q=qNow()
		if not q.accepted or (not instant and awaitingModel(index)) then refreshQuantity();return end
		start(q.count,d.from)
	end,19)
	cross(paper,"CloseQuantity",w-48,0,sheet,text,function() closeQuantity(d) end)
	local function enabled(b,ok,col)
		b.Active=ok;b.Selectable=ok;b.Interactable=ok;b.BackgroundColor3=ok and col or C("E9EBEF")
	end
	local updates=function()
		if not guarded() then return end
		d.text=field.Text
		local q=qNow()
		local ready=instant or not awaitingModel(index)
		helper.Text=compact(costs[index]).." each  ·  Level cap "..compact(stackCount()).."  ·  MAX "..compact(q.cap)
		total.Text=q.cost and ("TOTAL   "..compact(q.cost).." CASE-BUX") or "TOTAL   —"
		status.TextColor3=q.accepted and mid or C("88364B")
		if q.reason=="quantity" then status.Text="Enter a positive whole quantity."
		elseif q.reason=="limit" then status.Text="Above your Multi-Open level."
		elseif q.reason=="shortfall" then status.Text="Need "..compact(q.shortfall).." more Case-Bux."
		elseif q.reason then status.Text="Quantity outside the exact preview range."
		elseif not ready then status.Text="Preparing 3D preview…"
		else status.Text=compact(balance).." Case-Bux available  ·  Mock wallet" end
		enabled(minus,q.count~=nil and q.count>1,C("E1EAF5"))
		enabled(plus,q.cap>0 and (not q.count or q.count<q.cap),C("E1EAF5"))
		enabled(max,q.cap>0,C("E3D4FA"))
		enabled(submit,q.accepted and ready,green)
		submit:FindFirstChild("Caption").Text=q.accepted and "OPEN ×"..compact(q.count) or "OPEN"
		sf:SetAttribute("MockPickerQuantity",q.count)
		sf:SetAttribute("MockPickerLimit",stackCount())
		sf:SetAttribute("MockPickerMax",q.cap)
		sf:SetAttribute("MockPickerCost",q.cost)
		sf:SetAttribute("MockPickerAccepted",q.accepted)
		sf:SetAttribute("MockPickerReason",q.reason or (not ready and "preparing" or ""))
		-- Zero-control paths expose the same data for existing Studio tooling.
		sf:SetAttribute("MockCanAfford",q.accepted)
		sf:SetAttribute("MockNextCost",q.cost)
	end
	refreshQuantity=updates
	field:GetPropertyChangedSignal("Text"):Connect(updates)
	field.Focused:Connect(function()
		if not guarded() then return end
		d.focused=true
		positionQuantity()
		track.Transparency=.12
		task.defer(function()
			if guarded() and field:IsFocused() then field.CursorPosition=#field.Text+1;field.SelectionStart=1 end
		end)
	end)
	field.FocusLost:Connect(function()
		if not guarded() then return end
		d.focused=false
		positionQuantity()
		track.Transparency=.53;updates()
		if d.reflowLater then
			task.defer(function()
				if guarded() and not d.focused then d.reflowLater=nil;rebuild() end
			end)
		end
	end)
	cancel.NextSelectionRight=submit;submit.NextSelectionLeft=cancel
	updates()
	if not instant then prepareWithoutView(index) end
end
