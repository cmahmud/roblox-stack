"""Embed the local-only Inventory surface within the Rivetline previews."""

CONTROLLER = r"""
-- I1, local gallery. The white folio, six-up trays, ink thumb, tile verbs and
-- split blue / charcoal / coral footer follow the supplied videos 7 & 8.
-- These are independent local samples, not grants, ownership or a balance.
local function installInventory()
	local data=InventoryModel.new()
	local inv=inventorySurface
	local stage=frame(root,"InventoryStudio",ink,1)
	stage.Visible=false;stage.ZIndex=12;scale(stage,0,0,1,1)
	local board=frame(stage,"InventoryPanel",C("253042"),.06)
	board.Active=true
	local mono=C("293340")
	local black=C("131B2A")
	local snow=C("FFFFFF")
	local coral=C("FF9488")
	local blue=C("96AFED")
	local mint=C("84E4A0")
	local ice=C("E4EBF4")
	local bold,body=Enum.Font.SourceSansBold,Enum.Font.SourceSansSemibold
	local stock={C("8DC4FF"),C("85E3AD"),C("FFA398"),C("FFE277"),C("F4CA7F"),C("CD9AFF"),C("FFAC6E")}
	local variant1={C("35AE78"),C("39B5E4"),C("107CB3"),C("FF663B"),C("ED566B"),C("3F8AFF"),C("AB82FF")}
	local variant2={C("F3685B"),C("F6BC53"),C("AE90FB"),C("BF72FF"),C("57BCA4"),C("FF965A"),C("56DFDF")}
	local order={"Recent","Name","Quantity","Value","Lowest","RAP"}
	local headings={Recent="Recent",Name="Name",Quantity="Amount",Value="Highest price",Lowest="Lowest price",RAP="Stack RAP"}
	local filters={"All","Equipped","Locked","Unlocked","Duplicates",1,2,3,4,5,6,7}
	local query,sortBy,filter="","Recent","All"
	local multi,pop,offer,skipFuture=false,nil,nil,false
	local ui,vis,tiles={},{},{}
	local area,msgSerial="",0
	local paint,construct,showSale,showList,ask,refresh,selectRow,notice,exitBulk,doneSale
	local function sound(cue)
		soundMotion(cue or "tick",1.08,cue=="sold" and .58 or .34)
	end
	local function tag(name,value)
		if sf:GetAttribute("Inventory"..name)~=value then sf:SetAttribute("Inventory"..name,value) end
	end
	local function report(action)
		local total,count,kinds=data:totals()
		tag("State",not inv.active and "Closed" or pop or (multi and "Bulk") or (data.selected and "Item") or "Browse")
		tag("RAP",total);tag("Quantity",count);tag("Distinct",kinds)
		tag("Visible",#vis);tag("Selected",data.selected or 0);tag("Picked",#data:picks())
		tag("Sort",sortBy);tag("Filter",tostring(filter))
		if action then tag("LastAction",action) end
	end
	local function line(parent,name,title,x,y,w,h,sz,fg,fn,align)
		local t=readout(parent,name,title,x,y,w,h,sz,fg or ink,fn or bold,align or center)
		t.TextWrapped=false
		return t
	end
	local function hit(parent,name,title,x,y,w,h,bg,fn,sz,fg,alpha)
		local b=button(parent,name);box(b,x,y,w,h)
		b.BackgroundColor3=bg;b.BackgroundTransparency=alpha or 0
		local label=line(b,"Caption",title,3,0,w-6,h,sz or 18,fg or black)
		local hot=false
		local function tint(down)
			if not b.Active or not b.Parent then return end
			local c=down and bg:Lerp(ink,.14) or hot and bg:Lerp(snow,.18) or bg
			tween(b,{BackgroundColor3=c},down and .055 or .105)
			tween(label,{Position=UDim2.fromOffset(3,down and 1 or 0)},.075)
		end
		b.MouseEnter:Connect(function() hot=true;tint(false) end)
		b.MouseLeave:Connect(function() hot=false;tint(false) end)
		b.InputBegan:Connect(function(input) if typ(input) then tint(true) end end)
		b.InputEnded:Connect(function(input) if typ(input) then tint(false) end end)
		b.Activated:Connect(function()
			if inv.active and b.Active and b.Parent and b:IsDescendantOf(board) then fn() end
		end)
		return b
	end
	local function mark(parent,cx,cy,col)
		local a=edge(parent,"Check",col,cx-7,cy+1,7,3);a.Rotation=43
		local b=edge(parent,"Check",col,cx-4,cy-1,12,3);b.Rotation=-47
	end
	local function padlock(p,w,h)
		local lock=edge(p,"LockMark",ink,w-20,h-21,16,18,1)
		local loop=edge(lock,"Bow",black,3,0,10,9)
		edge(loop,"Hole",C("FFEBA5"),2,2,6,6)
		local base=edge(lock,"Body",black,1,6,14,11)
		edge(base,"Brass",C("FFCA47"),1,1,12,9)
		edge(base,"Keyhole",black,6,3,2,5)
		return lock
	end
	local function drawArt(parent,row,width,height)
		local pane=edge(parent,"Accessory",ink,0,0,width,height,1)
		pane.ClipsDescendants=true
		local vp=itemView(pane,row.art)
		fitPrize(vp,row.art,width,height)
		if row.id>7 then
			local color=(row.id>14 and variant2 or variant1)[row.art]
			for _,part in ipairs(vp:GetDescendants()) do
				if part:IsA("BasePart") then
					local _,sat,luma=part.Color:ToHSV()
					if sat>.28 and luma>.63 then
						local weight=.80
						if luma>.93 and sat<.53 then weight=.42 end
						part.Color=part.Color:Lerp(color,weight)
					end
				end
			end
		end
		return pane
	end
	local function tileFor(row)
		local s=ui.side
		local t={}
		local b=button(ui.list,"Item"..row.id);box(b,0,0,s,s)
		t.button=b
		b.ClipsDescendants=true
		b.BackgroundColor3=mono;b.BackgroundTransparency=0
		b:SetAttribute("ItemId",row.id);b:SetAttribute("Accessory",row.name)
		local face=edge(b,"Stock",stock[row.rarity],1,1,s-2,s-2)
		t.face=face
		t.edge=edge(b,"Selection",ink,0,0,s,s,1)
		for _,v in ipairs({{1,1,s-2,2},{1,s-3,s-2,2},{1,1,2,s-2},{s-3,1,2,s-2}}) do edge(t.edge,"Ring",black,v[1],v[2],v[3],v[4]) end
		local titleH=math.clamp(math.round(s*.165),14,24)
		local priceH=math.clamp(math.round(s*.132),13,20)
		local qtyH=math.clamp(math.round(s*.119),12,19)
		local height=s-titleH-priceH-qtyH-1
		local preview=drawArt(face,row,s-6,height)
		preview.Position=UDim2.fromOffset(2,titleH)
		local titleSize=math.min(titleH,math.floor((s-10)/math.max(5,#row.name*.486)))
		local title=line(face,"ItemName",row.name,4,0,s-10,titleH+1,math.max(11,titleSize),black)
		title.TextScaled=true;title.ClipsDescendants=true
		-- The longest fixture names fit as two lines in narrow three-up trays.
		if s<108 and #row.name>13 then
			title.TextWrapped=true
			title.Size=UDim2.fromOffset(s-10,titleH+8)
			preview.Position=UDim2.fromOffset(2,titleH+5)
			preview.Size=UDim2.fromOffset(s-6,height-5)
			fitPrize(preview:FindFirstChild("SampleAccessory"),row.art,s-6,height-5)
		end
		local v=line(face,"Value",compact(row.value),3,s-priceH-qtyH-3,s-8,priceH+1,priceH+2,C("1E2733"),Enum.Font.SourceSansItalic)
		t.qty=line(face,"Quantity","",16,s-qtyH-3,s-34,qtyH+1,qtyH+2,black)
		t.lock=padlock(face,s-2,s-2)
		t.worn=edge(face,"Equipped",C("0A5948"),3,s-21,16,16)
		mark(t.worn,8,8,snow)
		t.picked=edge(face,"Picked",C("1C518E"),3,titleH+4,18,18)
		mark(t.picked,9,9,snow)
		b.MouseEnter:Connect(function()
			if not pop and UIS:GetLastInputType()~=Enum.UserInputType.Touch then
				tween(face,{BackgroundColor3=stock[row.rarity]:Lerp(snow,.14)},.1)
				tween(preview,{Position=UDim2.fromOffset(2,titleH+(s<108 and #row.name>13 and 5 or 0)-2)},.11)
			end
		end)
		b.MouseLeave:Connect(function()
			tween(face,{BackgroundColor3=stock[row.rarity]},.14)
			tween(preview,{Position=UDim2.fromOffset(2,titleH+(s<108 and #row.name>13 and 5 or 0))},.13)
		end)
		b.Activated:Connect(function()
			if inv.active and not pop and b.Visible and b.Parent==ui.list and data:get(row.id)==row then selectRow(row.id) end
		end)
		tiles[row.id]=t
		return t
	end
	local function badge(t,row)
		local picked=multi and data.picked[row.id] or false
		local on=picked or data.selected==row.id
		t.button.BackgroundColor3=on and black or mono
		t.edge.Visible=on
		t.picked.Visible=picked;t.lock.Visible=row.locked;t.worn.Visible=row.equipped
		t.qty.Text="×"..compact(row.quantity)
		t.button:SetAttribute("Equipped",row.equipped);t.button:SetAttribute("Locked",row.locked)
		t.button:SetAttribute("Picked",picked);t.button:SetAttribute("Quantity",row.quantity)
		t.button:SetAttribute("Value",row.value);t.button:SetAttribute("Rarity",row.rarity)
	end
	local function resetSelection()
		data:select(nil);data:clear();multi=false
	end
	notice=function(value,ok)
		msgSerial+=1
		local token=msgSerial
		local banner=ui.toast
		banner.Text=value
		banner.BackgroundColor3=ok and C("0A5541") or C("68223B")
		banner.Visible=true
		local y=ui.gridY
		banner.Position=UDim2.fromOffset(ui.x,y+4)
		tween(banner,{Position=UDim2.fromOffset(ui.x,y)},.13)
		task.delay(1.25,function()
			if msgSerial==token and inv.active and banner==ui.toast then banner.Visible=false end
		end)
	end
	local function dropPopup()
		pop=nil;offer=nil;skipFuture=false
		ui.shade:ClearAllChildren();ui.shade.Visible=false
		ui.search.TextEditable=true
		ui.list.ScrollingEnabled=true
	end
	exitBulk=function()
		resetSelection();paint(false);sound("tick")
	end
	local function chooseFilter(v)
		if pop~="Filter" then return end
		dropPopup();filter=v;resetSelection();paint(true);sound("tick")
	end
	local function chooseSort(v)
		if pop and pop~="Sort" then return end
		if pop then dropPopup() end
		sortBy=v;resetSelection();paint(true);sound("tick")
	end
	local function openBulk(which)
		if pop then return end
		resetSelection();multi=true
		if which=="All" then data:pickAll(vis) end
		if which=="Duplicates" then
			for _,r in ipairs(vis) do if r.quantity>1 then data:pick(r.id) end end
		end
		paint(false);sound("tick")
	end
	local function toggleLock(ids)
		if pop or #ids==0 then return end
		local locked=true
		for _,id in ipairs(ids) do if not data:get(id).locked then locked=false;break end end
		local count=data:lock(ids,not locked)
		paint(false);sound(locked and "catchB" or "catchA")
		report(locked and "Unlocked" or "Locked")
		if count>0 then notice((locked and "UNLOCKED   " or "LOCKED   ")..(#ids==1 and data:get(ids[1]).name or compact(count).." stacks"),true) end
	end
	local function equip(id)
		if pop or id~=data.selected then return end
		local worn=data:equip(id);paint(false);sound(worn and "kept" or "tick")
		report(worn and "Equipped" or "Unequipped")
		notice((worn and "EQUIPPED   " or "UNEQUIPPED   ")..data:get(id).name,true)
	end
	local function unequipAll()
		if pop then return end
		local count=data:unequipAll();resetSelection();paint(false)
		report("UnequipAll");sound("tick")
		notice(count>0 and ("UNEQUIPPED   "..compact(count)) or "Nothing equipped",true)
	end
	local function choices(parent,row,x,y,width,height,compactRail)
		local id=row.id
		local function sell()
			if pop or id~=data.selected then return end
			if row.locked then sound("hinge");notice("Unlock this stack before selling.",false);report("Protected");return end
			ask({id},1)
		end
		local actions={
			{"Sell",row.locked and "LOCKED" or (saleConfirmEnabled() and "SELL" or "SELL 1"),sell,row.locked and ice or coral},
			{"Equip",row.equipped and "UNEQUIP" or "EQUIP",function() equip(id) end,mint},
			{"Lock",row.locked and "UNLOCK" or "LOCK",function() if id==data.selected then toggleLock({id}) end end,C("FFDD88")},
		}
		if compactRail then
			local last=48
			local width3=width-last
			for i,a in ipairs(actions) do
				local l=math.floor(width3*(i-1)/3)
				local r=math.floor(width3*i/3)
				hit(parent,a[1],a[2],x+l,y,r-l-1,height,a[4],a[3],19)
			end
			hit(parent,"DismissItem","Back",x+width3,y,last,height,mono,function()
				if not pop then data:select(nil);paint(false);sound() end
			end,17,snow)
		else
			for i,a in ipairs(actions) do
				local t=math.floor(height*(i-1)/3)
				local bottom=math.floor(height*i/3)
				hit(parent,a[1],a[2],x,y+t,width,bottom-t,black,a[3],20,a[4],.15)
			end
		end
	end
	local function footer()
		local p,w,h=ui.foot,ui.gridW,ui.footH
		p:ClearAllChildren()
		if multi then
			local ids=data:picks()
			local locked=#ids>0
			for _,id in ipairs(ids) do if not data:get(id).locked then locked=false;break end end
			local narrow=w<395
			local all=(#ids==#vis and #vis>0)
			local eligible=data:quote(ids)
			local sale=narrow and ("Sell "..#ids) or ("Sell "..compact(eligible.quantity).."   ·   "..compact(eligible.total))
			local cuts={0,.225,.467,.79,1}
			if w<240 then cuts={0,49/w,98/w,1-49/w,1} end
			local function segment(n,title,i,col,fn,enabled)
				local l,r=math.floor(w*cuts[i]),math.floor(w*cuts[i+1])
				local b=hit(p,n,title,l,0,r-l-1,h,enabled and col or ice,fn,18,enabled and black or C("4D5F75"))
				b.Active=enabled;b.Selectable=enabled
			end
			segment("PickAll",all and "Clear" or (narrow and "All" or "Select all"),1,blue,function()
				if pop or not multi then return end
				if all then data:clear() else data:pickAll(vis) end
				paint(false);sound("tick")
			end,#vis>0)
			segment("BulkLock",locked and "Unlock" or "Lock",2,C("FFDB7E"),function()
				if not pop and multi then toggleLock(data:picks()) end
			end,#ids>0)
			segment("BulkSell",eligible.quantity==0 and #ids>0 and "Locked" or sale,3,coral,function()
				if not pop and multi then ask(data:picks(),nil) end
			end,eligible.quantity>0)
			segment("DoneBulk","Done",4,mint,function() if not pop then exitBulk() end end,true)
			return
		end
		local row=data.selected and data:get(data.selected)
		if row and ui.rail then
			choices(p,row,0,0,w,h,true)
			return
		end
		if ui.collapsed then
			local a=math.floor(w*.35);local b=math.floor(w*.32)
			hit(p,"Sort",sortBy=="Recent" and "Sort by" or headings[sortBy],0,0,a-1,h,blue,function()
				if not pop then showList("Sort") end
			end,18)
			hit(p,"UnequipAll","Unequip all",a,0,b-1,h,mono,unequipAll,17,snow)
			hit(p,"Bulk","Select",a+b,0,w-a-b,h,coral,function() openBulk() end,18)
			return
		end
		local split=math.floor(w*.43);local midW=math.floor(w*.145)
		local bottomH=math.floor(h*.61)
		local topH=h-bottomH
		local function stripe(x,wide,n,title)
			local band=edge(p,n,mono,x,0,wide,topH)
			line(band,"Heading",title,0,0,wide,topH,16,snow,body)
		end
		stripe(0,split,"SortStripe","SORT BY")
		local sortCuts={0,.202,.416,.712,1}
		for i,v in ipairs({"Name","Quantity","Value","Lowest"}) do
			local l=math.floor(split*sortCuts[i]);local r=math.floor(split*sortCuts[i+1])
			local chosen=sortBy==v
			hit(p,"Sort"..v,headings[v],l,topH,r-l-1,bottomH,chosen and C("3659AD") or blue,
				function() chooseSort(v) end,16,chosen and snow or black)
		end
		hit(p,"UnequipAll","UNEQUIP\nALL",split,0,midW,h,mono,unequipAll,17,snow)
		local startX=split+midW
		local endW=w-startX
		stripe(startX,endW,"SelectStripe","SELECT")
		local cuts={0,.32,.764,1}
		for i,d in ipairs({{"Bulk","Choose",nil},{"PickDuplicates","Duplicates","Duplicates"},{"SelectAll","All","All"}}) do
			local l=math.floor(endW*cuts[i]);local r=math.floor(endW*cuts[i+1])
			hit(p,d[1],d[2],startX+l,topH,r-l-(i==3 and 0 or 1),bottomH,coral,
				function() openBulk(d[3]) end,17)
		end
	end
	local function fitScroll(y,side)
		local top=ui.list.CanvasPosition.Y
		local bottom=top+ui.gridH
		if y<top then top=y elseif y+side>bottom then top=y+side-ui.gridH end
		ui.list.CanvasPosition=Vector2.new(0,math.clamp(top,0,ui.maxScroll))
	end
	selectRow=function(id)
		if pop then return end
		if multi then
			data:pick(id)
		else
			if data.selected==id then data:select(nil) else data:select(id) end
		end
		paint(false);sound("tick")
		if data.selected then fitScroll(tiles[id].button.Position.Y.Offset,ui.side) end
	end
	paint=function(toTop)
		local old=ui.list.CanvasPosition.Y
		local skipped,seen={},{}
		local chosen
		vis=data:visible(query,sortBy,filter)
		for k,row in ipairs(vis) do
			seen[row.id]=true
			local t=tiles[row.id] or tileFor(row)
			local col=(k-1)%ui.cols
			local r=math.floor((k-1)/ui.cols)
			t.button.Position=UDim2.fromOffset(col*ui.pitch,r*ui.pitch);t.button.Visible=true
			badge(t,row)
			if data.selected==row.id then chosen=row end
		end
		for id,t in pairs(tiles) do
			if not seen[id] then
				t.button.Visible=false
				if data.picked[id] then data:pick(id) end
				if not data:get(id) then t.button:Destroy();table.insert(skipped,id) end
			end
		end
		for _,id in ipairs(skipped) do tiles[id]=nil end
		if ui.actions then ui.actions:Destroy();ui.actions=nil end
		if not chosen then data:select(nil)
		elseif not ui.rail then
			local s=ui.side
			local h=s-22
			local k=tiles[chosen.id].button
			local verbs=edge(k,"ItemActions",black,5,17,s-10,h,.25)
			verbs.ZIndex=3;ui.actions=verbs
			choices(verbs,chosen,0,0,s-10,h,false)
		end
		local stackHeight=math.max(0,math.ceil(#vis/ui.cols)*ui.pitch-ui.gap)
		ui.maxScroll=math.max(0,stackHeight-ui.gridH)
		ui.list.CanvasSize=UDim2.fromOffset(0,stackHeight)
		ui.list.CanvasPosition=Vector2.new(0,toTop and 0 or math.clamp(old,0,ui.maxScroll))
		ui.empty.Visible=(#vis==0)
		local total,count=data:totals()
		ui.emptyText.Text=count>0 and "No matches" or "Inventory empty"
		ui.reset.Visible=count>0
		ui.rap.Text=(ui.w<330 and "RAP\n" or "RAP  ")..compact(total)
		ui.clear.Visible=#query>0
		ui.fitHeader()
		ui.filter.Caption.Text=filter=="All" and "Filter" or (type(filter)=="number" and names[filter] or filter)
		ui.filter.BackgroundColor3=type(filter)=="number" and stock[filter] or filter=="All" and ice or blue
		footer();report()
	end
	local function mask(kind,width,height)
		pop=kind
		ui.search:ReleaseFocus()
		ui.search.TextEditable=false
		ui.list.ScrollingEnabled=false
		local shade=ui.shade;shade:ClearAllChildren();shade.Visible=true
		shade.ZIndex=20
		local x,y=math.floor((ui.w-width)/2),math.floor((ui.h-height)/2)
		local backdrop=edge(shade,"WindowRim",black,x-2,y-2,width+4,height+4)
		backdrop.Active=true
		local window=edge(backdrop,"Window",snow,2,2,width,height)
		window.Active=true
		report();return window
	end
	local function dismiss()
		if not inv.active or not pop then return end
		dropPopup();paint(false);sound("tick")
		if data.selected then fitScroll(tiles[data.selected].button.Position.Y.Offset,ui.side) end
	end
	showList=function(kind,quiet)
		local colorsOnly=kind=="Filter"
		local options=colorsOnly and filters or order
		local width=math.min(ui.w-18,colorsOnly and 460 or 378)
		local cols=colorsOnly and (width>=310 and 4 or 3) or (width<300 and 2 or 3)
		local pitch=ui.touch and 49 or 38
		local n=math.ceil(#options/cols)
		local heading=ui.touch and 48 or 38
		local height=math.min(ui.h-12,heading+n*pitch)
		local panel=mask(kind,width,height)
		line(panel,"Title",colorsOnly and "Filter inventory" or "Sort by",10,0,width-heading-14,heading,22,ink,bold,left)
		hit(panel,"DismissList","Back",width-62,0,62,heading,ice,dismiss,17)
		local scrolling=Instance.new("ScrollingFrame")
		scrolling.Name="Choices";box(scrolling,0,heading,width,height-heading)
		scrolling.BackgroundTransparency=1;scrolling.BorderSizePixel=0;scrolling.ClipsDescendants=true
		scrolling.ScrollBarThickness=4;scrolling.ScrollBarImageColor3=mono
		scrolling.ScrollingDirection=Enum.ScrollingDirection.Y;scrolling.Active=true;scrolling.Parent=panel
		scrolling.CanvasSize=UDim2.fromOffset(0,n*pitch)
		local ww=width-(n*pitch>height-heading and 6 or 0)
		for i,v in ipairs(options) do
			local name=colorsOnly and (type(v)=="number" and names[v] or v) or headings[v]
			local col=(i-1)%cols
			local l,r=math.floor(ww*col/cols),math.floor(ww*(col+1)/cols)
			local active=colorsOnly and filter==v or not colorsOnly and sortBy==v
			local bg=active and mono or colorsOnly and type(v)=="number" and stock[v] or ice
			hit(scrolling,kind..v,name,l,math.floor((i-1)/cols)*pitch,r-l-1,pitch-1,bg,
				function() if colorsOnly then chooseFilter(v) else chooseSort(v) end end,17,active and snow or black)
		end
		if not quiet then sound("tick") end
	end
	doneSale=function(q)
		if not inv.active or not q or q~=offer then return end
		offer=nil
		local wasConfirmed=pop=="Confirm"
		local trusted=wasConfirmed and skipFuture
		local ok,amount=data:sell(q)
		if wasConfirmed then dropPopup() end
		if ok and trusted then setSaleConfirmEnabled(false) end
		resetSelection();paint(false)
		if not ok then
			report("Declined");notice("Not sold. Check the selection.",false);sound("hinge")
			return
		end
		local credit="SOLD   +"..compact(amount).." CASE-BUX"
		if q.locked>0 then credit=credit.."   ·   "..compact(q.locked).." locked" end
		tag("LastPayout",amount);tag("LastSoldQuantity",q.quantity)
		tag("LastSkippedLocks",q.locked);report("Sold")
		notice(credit,true);sound("sold")
	end
	showSale=function()
		local q=offer
		if not q or q.quantity<1 then return end
		local single=not multi and data:get(q.ids[1])
		local adjustable=single and single.quantity>1
		local width=math.min(ui.w-14,math.floor(math.max(356,ui.w*.79)),620)
		local height=math.min(ui.h-10,ui.touch and 209 or 193)
		local action=ui.touch and 48 or 41
		local checkH=ui.touch and 48 or 39
		local top=ui.touch and 48 or 40
		local sumH=height-action-checkH-top
		local panel=mask("Confirm",width,height)
		local short=width<362
		local topBar=edge(panel,"AmountBar",ice,0,0,width,top)
		local title=single and single.name or (compact(q.quantity).." items"..(q.locked>0 and "  ·  "..q.locked.." locked stacks excluded" or ""))
		local widget=adjustable and 189 or 0
		local leftW=width-widget
		local fitted=line(topBar,"Product",title,7,0,leftW-14,top,21,black,bold,adjustable and left or center)
		fitted.TextWrapped=true
		local function adjust(n)
			if pop~="Confirm" or q~=offer then return end
			offer=data:quote({single.id},math.clamp(n,1,single.quantity));showSale();sound("tick")
		end
		if adjustable then
			hit(topBar,"TakeOne","−",leftW,0,48,top,blue,function() adjust(q.quantity-1) end,26)
			line(topBar,"Amount",compact(q.quantity),leftW+48,0,44,top,22,black)
			hit(topBar,"AddOne","+",leftW+92,0,48,top,blue,function() adjust(q.quantity+1) end,26)
			hit(topBar,"SellAll","All",leftW+141,0,48,top,C("B7CEF5"),function() adjust(single.quantity) end,18)
		end
		local headline=line(panel,"Total","Total CASE-BUX: "..compact(q.total),5,top,width-10,sumH,short and 25 or 35,black,body)
		local confirmBox=button(panel,"DontAskAgain")
		box(confirmBox,0,top+sumH,width,checkH)
		local centerX=math.floor(width/2)
		local tick=edge(confirmBox,"Box",mono,centerX-76,math.floor(checkH/2)-9,18,18)
		local inner=edge(tick,"Interior",snow,2,2,14,14)
		line(confirmBox,"Caption","Don't ask again",centerX-51,0,133,checkH,18,black,body,left)
		local function applyTick()
			inner:ClearAllChildren()
			inner.BackgroundColor3=skipFuture and mono or snow
			if skipFuture then mark(inner,7,7,snow) end
			confirmBox:SetAttribute("Checked",skipFuture)
		end
		applyTick()
		confirmBox.Activated:Connect(function()
			if not inv.active or not confirmBox.Parent or pop~="Confirm" or offer~=q then return end
			skipFuture=not skipFuture;applyTick();sound("tick")
		end)
		-- Confirm on the opposite side from the sale rail, and never let
		-- the release/double-tap that opened the prompt also sell something.
		local armed=false
		local confirm=hit(panel,"ConfirmSale","SELL",multi and 0 or width-centerX,height-action,centerX,action,mint,function()
			if pop=="Confirm" and armed then doneSale(q) end
		end,21)
		confirm.Active=false;confirm.Selectable=false;confirm.BackgroundColor3=ice
		task.delay(.28,function()
			if inv.active and pop=="Confirm" and offer==q and confirm.Parent and confirm:IsDescendantOf(board) then
				armed=true;confirm.Active=true;confirm.Selectable=true
				tween(confirm,{BackgroundColor3=mint},.09)
			end
		end)
		hit(panel,"CancelSale","CANCEL",multi and centerX or 0,height-action,width-centerX,action,coral,dismiss,21)
	end
	ask=function(ids,amount)
		if pop or not inv.active or #ids==0 then return end
		local q=data:quote(ids,amount)
		if q.quantity==0 then notice("Unlock selected items to sell.",false);sound("hinge");report("Protected");return end
		offer=q;skipFuture=false
		if not saleConfirmEnabled() then doneSale(q);return end
		showSale();sound("feed")
	end
	local function header()
		local p=ui.sheet
		local w=ui.w
		local h=ui.top
		local closeW=48
		local filterW=w>=500 and 103 or w<330 and 50 or 74
		local rapW=w>=540 and 164 or w>=360 and 99 or w<330 and 55 or 83
		local titleW=w>=512 and math.floor(math.min(155,w*.22)) or 0
		local sw=w-titleW-rapW-filterW-closeW-14
		if titleW>0 then
			local heading=line(p,"Title","INVENTORY",ui.x,0,titleW-ui.x-5,h,23,mono,Enum.Font.Oswald,left)
			heading.FontFace=premium
		end
		local leftX=titleW+4
		local sy=math.floor((h-31)/2)
		local field=edge(p,"SearchPaper",snow,leftX,sy,sw,31)
		local base=edge(field,"Track",C("7A8DA1"),0,29,sw,2)
		local search=Instance.new("TextBox")
		search.Name="Search";search.ClearTextOnFocus=false;search.Text=query;search.MultiLine=false
		search.BackgroundTransparency=1;search.BorderSizePixel=0;search.TextColor3=ink
		search.PlaceholderColor3=C("4F6076");search.PlaceholderText=sw>183 and "Search accessories" or "Search"
		search.Font=body;search.TextSize=sw<114 and 15 or 18
		search.TextXAlignment=left;search.ClipsDescendants=true;search.Parent=field
		local clearW=ui.touch and 48 or 36
		local thin=sw<104
		local function fieldFit()
			box(search,5,-sy,sw-8-(#query>0 and clearW or 0)+(thin and #query>0 and 55 or 0),h)
			field.Size=UDim2.fromOffset(sw+(thin and #query>0 and 55 or 0),31)
			base.Size=UDim2.fromOffset(sw+(thin and #query>0 and 55 or 0),2)
		end
		fieldFit()
		local erase=button(p,"ClearSearch");box(erase,leftX+sw-clearW,0,clearW,h)
		for _,a in {-45,45} do
			local cross=edge(erase,"Cross",mono,math.floor(clearW/2)-7,math.floor(h/2)-1,14,2);cross.Rotation=a
		end
		erase.Activated:Connect(function()
			if not pop and inv.active and search==ui.search then search.Text="" end
		end)
		search:GetPropertyChangedSignal("Text"):Connect(function()
			if not inv.active or pop or search~=ui.search then return end
			query=search.Text
			fieldFit();resetSelection();paint(true)
		end)
		search.Focused:Connect(function()
			if pop or search~=ui.search then search:ReleaseFocus();return end
			base.BackgroundColor3=C("2453B5")
		end)
		search.FocusLost:Connect(function() if base.Parent then base.BackgroundColor3=C("7A8DA1") end end)
		local fx=leftX+sw+4
		local filterKey=hit(p,"Filter","Filter",fx,0,filterW,h,ice,function()
			if not pop then showList("Filter") end
		end,18)
		local rap=line(p,"TotalRAP","",fx+filterW+3,0,rapW-4,h,w<330 and 15 or 22,C("115047"))
		local close=button(p,"CloseInventory");box(close,w-closeW,0,closeW,h)
		for _,a in {-45,45} do
			local cross=edge(close,"Cross",mono,14,math.floor(h/2)-1,20,2);cross.Rotation=a
		end
		close.Activated:Connect(function()
			if inv.active and not pop and close.Parent then change(3) end
		end)
		ui.search,ui.rap,ui.filter,ui.clear=search,rap,filterKey,erase
		ui.fitHeader=function()
			local expanded=thin and #query>0
			box(erase,leftX+sw-clearW+(expanded and 55 or 0),0,clearW,h)
			box(filterKey,fx+(expanded and 55 or 0),0,filterW,h)
			rap.Visible=not expanded
		end
	end
	local function geometry(W,H)
		local factor=pref*.01
		local touch=UIS.TouchEnabled or W<650 or H<420
		local land=touch and W>H
		local sides=land and (H>550 and 210 or 105) or 6
		sides=math.max(2,math.min(sides,math.floor((W-264)/2)))
		local top=math.max(inv.walletBottom or 0,touch and (H<320 and 60 or 68) or 93)
		local stop=not touch and deck.Position.Y.Offset-9 or (land and H-6 or H-(W>=580 and 208 or 108))
		if stop-top<210 then top=math.max(2,stop-210) end
		if stop-top<198 then stop=H-3;top=math.max(2,stop-210) end
		local rim=W<500 and 3 or 4
		local room=stop-top-rim*2
		local maxW=math.min(W-2*(sides+rim),math.round(898*factor))
		local head=touch and 48 or math.round(42*factor)
		local foot=touch and 48 or math.round(50*factor)
		local usable=room-head-foot-3
		local inner=maxW-2*math.clamp(math.floor(maxW*.035),10,33)-8
		local cols=math.clamp(math.floor((inner+2)/(95*math.min(factor,1.025))),2,6)
		if W<=369 then cols=math.max(2,math.floor(inner/92)) end
		if not land and W<=455 and inner>=269 then cols=3 end
		local gap=math.clamp(math.floor(inner/cols*.043),3,7)
		local target=math.floor((inner-gap*(cols-1))/cols)
		local side=math.clamp(target,82,math.round(132*factor))
		if usable>=188 and usable<2*side+gap then side=math.max(90,math.floor((usable-gap)/2)) end
		side=math.min(side,target,usable)
		local pitch=side+gap
		local gridW=pitch*cols-gap
		local gridH=math.min(usable,not land and touch and W<580 and (3*pitch-gap) or 2*pitch-gap)
		local ww=math.min(maxW,math.max(330,gridW+math.clamp(math.floor(gridW*.10),28,75)))
		local hh=head+gridH+3+foot
		local x=math.floor((W-ww)/2)-rim
		local y=math.floor(top+(stop-top-hh)/2)-rim
		return {touch=touch,cols=cols,side=side,pitch=pitch,gap=gap,top=head,footH=foot,gridY=head,
			gridW=gridW,gridH=gridH,w=ww,h=hh,x=math.floor((ww-gridW)/2),
			left=x,upper=y,rim=rim,rail=touch or side<118,collapsed=touch or gridW<545}
	end
	local function fingerprint()
		return tostring(root.AbsoluteSize)..":"..pref..":"..deck.Position.Y.Offset..":"..tostring(UIS.TouchEnabled)..":"..inv.walletBottom
	end
	inv.walletFits=function(panelY)
		inv.panelY=panelY
		wal.Visible=inv.walletBottom>0 and panelY>=inv.walletBottom
	end
	construct=function(enter)
		local W,H=math.floor(root.AbsoluteSize.X),math.floor(root.AbsoluteSize.Y)
		if W<260 or H<210 then return end
		area=fingerprint()
		local oldRow=ui.list and ui.list.CanvasPosition.Y/ui.pitch or 0
		msgSerial+=1
		tiles={}
		ui=geometry(W,H)
		local x,y,r,w,h=ui.left,ui.upper,ui.rim,ui.w,ui.h
		inv.narrow=ui.touch;deck.Visible=not ui.touch;inv.walletFits(y)
		board:ClearAllChildren()
		box(board,x,y,w+r*2,h+r*2)
		local backdrop=facetPaper(board,w,h,blue)
		backdrop.Position=UDim2.fromOffset(r,r);ui.sheet=backdrop
		header()
		local list=Instance.new("ScrollingFrame");list.Name="Items"
		local extra=math.max(7,w-ui.x-ui.gridW-5)
		box(list,ui.x,ui.gridY,ui.gridW+extra,ui.gridH)
		list.Active=true;list.ClipsDescendants=true
		list.BackgroundTransparency=1;list.BorderSizePixel=0;list.ScrollBarThickness=6
		list.ScrollBarImageColor3=black;list.ScrollBarImageTransparency=.035
		list.ScrollingDirection=Enum.ScrollingDirection.Y
		list.ElasticBehavior=Enum.ElasticBehavior.Never
		list.CanvasSize=UDim2.fromOffset(0,0)
		list.Parent=backdrop
		ui.list=list
		ui.foot=edge(backdrop,"Controls",snow,ui.x,ui.gridY+ui.gridH+3,ui.gridW,ui.footH,1)
		local empty=edge(backdrop,"Empty",ink,ui.x,ui.gridY,ui.gridW,ui.gridH,1)
		ui.empty=empty
		local ey=math.floor((ui.gridH-79)/2)
		ui.emptyText=line(empty,"Message","No matches",0,ey,ui.gridW,31,22,mono)
		ui.reset=hit(empty,"ResetSearch","Show all",math.floor((ui.gridW-132)/2),ey+31,132,48,blue,function()
			if pop then return end
			filter="All";query="";ui.search.Text="";resetSelection();paint(true);sound()
		end,19)
		ui.shade=button(backdrop,"Scrim");ui.shade.Visible=false;box(ui.shade,0,0,w,h)
		ui.shade.BackgroundColor3=black;ui.shade.BackgroundTransparency=.56
		ui.shade.Selectable=false
		ui.shade.Activated:Connect(function() if inv.active and pop then dismiss() end end)
		ui.toast=line(backdrop,"Feedback","",ui.x,ui.gridY,ui.gridW,27,18,snow)
		ui.toast.BackgroundTransparency=.035;ui.toast.ZIndex=18;ui.toast.Visible=false
		paint(false)
		ui.list.CanvasPosition=Vector2.new(0,math.clamp(oldRow*ui.pitch,0,ui.maxScroll))
		if data.selected then fitScroll(tiles[data.selected].button.Position.Y.Offset,ui.side) end
		if pop=="Confirm" then showSale() elseif pop then showList(pop,true) end
		tag("Columns",ui.cols);tag("TileSize",ui.side)
		if enter and not reduced() then
			board.Position=UDim2.fromOffset(x,y+6);tween(board,{Position=UDim2.fromOffset(x,y)},.145)
		end
	end
	inv.show=function()
		inv.active=true;stage.Visible=true
		construct(true)
	end
	inv.reflow=function()
		if inv.active and area~=fingerprint() then construct(false) end
	end
	inv.hide=function()
		inv.active=false;inv.narrow=false;stage.Visible=false;inv.panelY=nil
		resetSelection();pop=nil;offer=nil;skipFuture=false
		msgSerial+=1;query="";filter="All";sortBy="Recent";area=""
		tiles={};ui={};vis={}
		board:ClearAllChildren();audio:Stop();report();layout()
	end
	inv.back=function()
		if not inv.active then return end
		if pop then dismiss()
		elseif multi or data.selected then exitBulk()
		elseif query~="" then ui.search.Text=""
		else change(3) end
	end
	report("Ready")
end
installInventory()
"""

def apply(source):
    anchor = "surface.reflow=function()"
    assert source.count(anchor)==1 and "local function installInventory()" not in source
    assert "local InventoryModel=(function()" in source and "local function fitPrize(" in source
    return source.replace(anchor, CONTROLLER+anchor)

