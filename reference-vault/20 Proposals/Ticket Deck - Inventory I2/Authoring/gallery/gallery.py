"""Inventory I2: responsive pooled gallery, selection rail and reusable rarity faces.
Applies only to the already embedded Inventory I1 client source. No filesystem changes.
"""
def apply(s):
    head, tail = s.split('-- I1, local gallery.',1)
    a='\tlocal function installInventory()'.lstrip()
    tail='''-- Inventory I2. Video 7/8's compact paper gallery and fixed footer, with a
-- denser grid and selection actions kept clear of the accessory silhouettes.
''' + tail[tail.index(a):]
    def patch(before,after):
        nonlocal tail
        assert tail.count(before)==1,(before,tail.count(before))
        tail=tail.replace(before,after)
    def section(before,after,value):
        nonlocal tail
        start=tail.index(before)
        end=tail.index(after,start+len(before))
        tail=tail[:start]+value+tail[end:]
    section('\tlocal stock=', '\tlocal variant1=', '''\tlocal stock=RarityBackdrop.Colors
	local ownNames={"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate","Unobtainable"}
''')
    patch('"Duplicates",1,2,3,4,5,6,7}', '"Duplicates",1,2,3,4,5,6,7,8}')
    section('\tlocal function padlock(', '\tlocal function resetSelection()', '''\
	local function padlock(p,s)
		local lock=edge(p,"LockMark",ink,s-17,s-17,13,14,1)
		local loop=edge(lock,"Bow",black,2,0,9,8)
		edge(loop,"Hole",C("FFEBA5"),2,2,5,5)
		local base=edge(lock,"Body",black,0,5,13,9)
		edge(base,"Brass",C("FFCA47"),1,1,11,7)
		edge(base,"Keyhole",black,5,2,3,5)
		return lock
	end

	-- Keep the camera and immutable silhouette measurements from the award
	-- view. Cache original paint so a recycled tile never inherits a tint.
	local function drawArt(t,row,w,h)
		if t.art~=row.art then
			t.art=row.art
			t.vp=itemView(t.preview,row.art,t.vp)
			t.paint={}
			for _,part in ipairs(t.vp:GetDescendants()) do
				if part:IsA("BasePart") then
					local _,sat,luma=part.Color:ToHSV()
					if sat>.28 and luma>.63 then
						table.insert(t.paint,{part,part.Color,luma>.93 and sat<.53 and .42 or .82})
					end
				end
			end
		end
		local color
		if row.hue then color=Color3.fromHSV(row.hue,row.sat,row.bright)
		elseif row.id>7 then color=(row.id>14 and variant2 or variant1)[row.art] end
		for _,v in ipairs(t.paint) do
			v[1].Color=color and v[2]:Lerp(color,v[3]) or v[2]
		end
		fitPrize(t.vp,row.art,w,h)
	end
	local function tileFor(row)
		local s=ui.side
		local t={serial=0}
		local b=button(ui.list,"Reserve");box(b,0,0,s,s)
		t.button=b
		b.Visible=false;b.ClipsDescendants=true
		b.BackgroundColor3=mono;b.BackgroundTransparency=0
		local face=edge(b,"Stock",stock[row.rarity],1,1,s-2,s-2)
		t.face=face
		t.fx=rarityFx:mount(face,row.rarity,row.id)
		local d=s-2
		local titleH=math.clamp(math.round(s*.166),15,24)
		local priceH=math.clamp(math.round(s*.134),13,21)
		local qtyH=math.clamp(math.round(s*.122),14,20)
		t.titleH=titleH
		t.base=d-priceH-qtyH-2
		t.preview=edge(face,"Accessory",ink,0,0,1,1,1)
		t.preview.ClipsDescendants=true
		t.title=line(face,"ItemName","",3,1,d-6,titleH,titleH+1,black)
		t.title.ClipsDescendants=true
		t.value=line(face,"Value","",3,t.base,d-6,priceH,priceH+2,black,Enum.Font.SourceSansItalic)
		t.qty=line(face,"Quantity","",16,d-qtyH-2,d-32,qtyH,qtyH+2,black)
		t.lock=padlock(face,d)
		t.worn=edge(face,"Equipped",C("075843"),4,d-17,14,14)
		mark(t.worn,7,7,snow)
		for _,child in ipairs({t.preview,t.title,t.value,t.qty,t.lock,t.worn}) do child.ZIndex=3 end
		t.edge=edge(b,"Selection",ink,0,0,s,s,1);t.edge.ZIndex=4
		for _,v in ipairs({{1,1,s-2,2},{1,s-3,s-2,2},{1,1,2,s-2},{s-3,1,2,s-2}}) do
			edge(t.edge,"Ring",snow,v[1],v[2],v[3],v[4])
		end
		t.picked=edge(t.edge,"Picked",C("1467BC"),0,0,s,3)
		local began
		b.InputBegan:Connect(function(input)
			if typ(input) then began=t.serial end
		end)
		b.MouseEnter:Connect(function()
			if not pop and b.Visible and UIS:GetLastInputType()~=Enum.UserInputType.Touch then
				t.fx:hover(true)
				if not reduced() then tween(t.preview,{Position=UDim2.fromOffset(2,t.y-1)},.09) end
			end
		end)
		b.MouseLeave:Connect(function()
			if b.Visible and b.Parent==ui.list and t.y then
				t.fx:hover(false)
				tween(t.preview,{Position=UDim2.fromOffset(2,t.y)},.105)
			end
		end)
		b.Activated:Connect(function(input)
			-- A pointer can begin on one stack and release on a recycled slot.
			local token=began;began=nil
			if token and token~=t.serial and (not input or typ(input)) then return end
			local r=t.row
			if inv.active and not pop and b.Visible and b.Parent==ui.list and r and tiles[r.id]==t and data:get(r.id)==r then
				selectRow(r.id)
			end
		end)
		ui.pool+=1
		return t
	end
	local function bindTile(t,row)
		local s=ui.side
		local dark=row.rarity==8
		local b=t.button
		t.serial+=1
		if t.row then t.fx:bind(row.rarity,row.id) end
		t.row=row
		b.Name="Item"..row.id
		b:SetAttribute("ItemId",row.id);b:SetAttribute("Accessory",row.name)
		b:SetAttribute("Value",row.value);b:SetAttribute("Rarity",row.rarity)
		t.title.TextColor3=dark and snow or black
		t.value.TextColor3=dark and C("F2F4FF") or C("162031")
		t.qty.TextColor3=dark and snow or black
		t.title.Text=row.name;t.value.Text=compact(row.value)
		-- Make room for a second baseline only on long accessory names.
		local two=#row.name*6.3>s-8
		t.title.TextWrapped=two
		local th=two and math.floor(t.titleH*1.55) or t.titleH
		t.title.Size=UDim2.fromOffset(s-8,th)
		t.y=th+1
		local h=t.base-t.y
		tween(t.preview,{Position=UDim2.fromOffset(2,t.y)},0)
		t.preview.Size=UDim2.fromOffset(s-6,h)
		drawArt(t,row,s-6,h)
	end
	local function badge(t,row)
		local picked=multi and data.picked[row.id] or false
		local on=picked or data.selected==row.id
		t.button.BackgroundColor3=on and C("1057A4") or mono
		t.edge.Visible=on
		t.picked.Visible=picked;t.lock.Visible=row.locked;t.worn.Visible=row.equipped
		t.qty.Text="×"..compact(row.quantity)
		t.button:SetAttribute("Equipped",row.equipped);t.button:SetAttribute("Locked",row.locked)
		t.button:SetAttribute("Picked",picked);t.button:SetAttribute("Quantity",row.quantity)
		t.button:SetAttribute("Selected",on)
	end

	-- Virtualize the *visible* rectangle, including the first/last partial
	-- row. No loops, viewports or background clocks per inventory record.
	local function refreshWindow(force)
		local list=ui.list
		if not list or not ui.index or ui.changing or not inv.active then return end
		local pos=math.clamp(list.CanvasPosition.Y,0,ui.maxScroll)
		local first=math.floor((pos+ui.gap)/ui.pitch)*ui.cols+1
		local last=math.min(#vis,math.ceil((pos+ui.gridH)/ui.pitch)*ui.cols)
		if not force and first==ui.first and last==ui.last then return end
		ui.first=first;ui.last=last
		local spare=ui.spare
		for id,t in pairs(tiles) do
			local n=ui.index[id]
			if not n or n<first or n>last then
				t.serial+=1
				t.fx:hover(false);t.fx:setVisible(false)
				t.button.Visible=false;t.button.Name="Reserve"
				tween(t.preview,{Position=UDim2.fromOffset(2,t.y)},0)
				tiles[id]=nil
				table.insert(spare,t)
			end
		end
		for k=first,last do
			local row=vis[k]
			local t=tiles[row.id]
			if not t then
				local n=#spare
				for i=n,1,-1 do
					if spare[i].art==row.art then n=i;break end
				end
				t=n>0 and table.remove(spare,n) or tileFor(row)
				bindTile(t,row)
				tiles[row.id]=t
				t.fx:setVisible(true)
				t.button.Visible=true
				badge(t,row)
			elseif force then badge(t,row) end
			if t.index~=k then
				t.index=k
				t.button.Position=UDim2.fromOffset(((k-1)%ui.cols)*ui.pitch,math.floor((k-1)/ui.cols)*ui.pitch)
			end
		end
		tag("Pool",ui.pool);tag("InView",math.max(0,last-first+1))
	end
''')
    patch('dropPopup();filter=v;resetSelection();paint(true);sound("tick")','dropPopup();filter=v;resetSelection();paint(true);sound("filter")')
    patch('sortBy=v;resetSelection();paint(true);sound("tick")','sortBy=v;resetSelection();paint(true);sound("filter")')
    patch('local last=48\n\t\t\tlocal width3=width-last','local last=math.min(width-147,math.clamp(math.floor(width*.35),88,226))\n\t\t\tlocal width3=width-last')
    section('\t\t\thit(parent,"DismissItem"', '\t\telse\n\t\t\tfor i,a in ipairs(actions)', '''\
			local back=hit(parent,"DismissItem","Back",x+width3,y,last,height,mono,function()
				if not pop then data:select(nil);paint(false);sound() end
			end,15,snow)
			local head=math.floor(height*.36)
			back.Caption.Text="‹ Back";box(back.Caption,2,0,last-4,head)
			local ctx=line(back,"SelectionName",row.name,3,head-1,last-6,height-head,17,snow)
			ctx.TextWrapped=true
''')
    patch('if w<240 then cuts={0,49/w,98/w,1-49/w,1} end','if w<260 then cuts={0,49.1/w,98.1/w,1-49/w,1} end')
    patch('local sortCuts={0,.202,.416,.712,1}\n\t\tfor i,v in ipairs({"Name","Quantity","Value","Lowest"}) do','local sortCuts={0,.17,.34,.47,.66,.85,1}\n\t\tlocal labels={"Recent","Name","Qty","Price ↓","Price ↑","RAP"}\n\t\tfor i,v in ipairs(order) do')
    patch('hit(p,"Sort"..v,headings[v],','hit(p,"Sort"..v,labels[i],')
    section('\tlocal function fitScroll(y,side)','\t\tui.empty.Visible=(#vis==0)', '''\
	local function fitScroll(id)
		local k=ui.index[id]
		if not k then return end
		local y=math.floor((k-1)/ui.cols)*ui.pitch
		local top=ui.list.CanvasPosition.Y
		if y<top then top=y elseif y+ui.side>top+ui.gridH then top=y+ui.side-ui.gridH end
		ui.list.CanvasPosition=Vector2.new(0,math.clamp(top,0,ui.maxScroll))
		refreshWindow(false)
	end
	selectRow=function(id)
		if pop or not ui.index[id] then return end
		if multi then data:pick(id)
		elseif data.selected==id then data:select(nil)
		else data:select(id) end
		-- Selection does not invalidate the current search, order or RAP.
		-- Avoid a whole-inventory sort on every tap in a bulk selection.
		refreshWindow(true);footer();report()
		if data.selected then fitScroll(id) end
		sound("select")
	end
	paint=function(toTop)
		local old=ui.list.CanvasPosition.Y
		ui.changing=true
		vis=data:visible(query,sortBy,filter)
		ui.index={}
		for k,row in ipairs(vis) do ui.index[row.id]=k end
		if data.selected and not ui.index[data.selected] then data:select(nil) end
		for id in pairs(data.picked) do if not ui.index[id] then data.picked[id]=nil end end
		local stackHeight=math.max(0,math.ceil(#vis/ui.cols)*ui.pitch-ui.gap)
		ui.maxScroll=math.max(0,stackHeight-ui.gridH)
		ui.list.CanvasSize=UDim2.fromOffset(0,stackHeight)
		ui.list.CanvasPosition=Vector2.new(0,toTop and 0 or math.clamp(old,0,ui.maxScroll))
		ui.changing=false
		refreshWindow(true)
''')
    patch('and names[filter] or filter)','and ownNames[filter] or filter)')
    patch('ui.filter.BackgroundColor3=type(filter)', 'ui.filter.Caption.TextColor3=filter==8 and snow or black\n\t\tui.filter.BackgroundColor3=type(filter)')
    patch('and names[v] or v) or headings[v]','and ownNames[v] or v) or headings[v]')
    patch('end end,17,active and snow or black)','end end,17,(active or v==8) and snow or black)')
    patch('if data.selected then fitScroll(tiles[data.selected].button.Position.Y.Offset,ui.side) end\n\tend\n\tshowList=', 'if data.selected then fitScroll(data.selected) end\n\tend\n\tshowList=')
    section('\tlocal function geometry(W,H)','\tlocal function fingerprint()', '''\
	local function geometry(W,H)
		local factor=pref*.01
		local touch=UIS.TouchEnabled or W<650 or (H<420 and W<940)
		local hideDock=touch or H<420
		local land=touch and W>H and (H<500 or W>=700)
		local sides=land and (H>550 and 210 or 105) or 6
		sides=math.max(2,math.min(sides,math.floor((W-264)/2)))
		local top=math.max(inv.walletBottom or 0,touch and (H<320 and 60 or 68) or 76)
		local stop=not hideDock and deck.Position.Y.Offset-9 or ((land or not touch) and H-6 or H-(W>=580 and 208 or 108))
		if stop-top<210 then top=math.max(2,stop-210) end
		if stop-top<198 then stop=H-3;top=math.max(2,stop-210) end
		local rim=W<500 and 3 or 4
		local room=stop-top-rim*2
		local density=touch and 1 or math.clamp(W/1470,1,1.7)
		local head=touch and 48 or math.round(41*factor*math.sqrt(density))
		local foot=touch and 48 or math.round(50*factor*math.sqrt(density))
		local usable=room-head-foot-3
		local preferred=math.round((touch and 91 or 98)*factor*density)
		local gap=math.clamp(math.floor(preferred*.037),3,6)
		local maxW=W-2*(sides+rim)
		local gutter=math.clamp(math.floor(maxW*.019),12,29)
		local inner=maxW-2*gutter
		local floorSize=touch and 81 or 84
		local cols=math.clamp(math.floor((inner+gap)/(math.max(floorSize,preferred*.922)+gap)),2,10)
		if not touch and W>=960 then cols=math.max(cols,9) end
		if W<430 and inner>=331 and factor<=1 then cols=4 end
		if W<=370 and inner>=249 then cols=math.max(3,cols) end
		local available=math.floor((inner+gap)/cols)-gap
		local side=math.min(available,usable,math.max(preferred,math.floor(available*.97)))
		-- Cap ultra-wide stock at ten columns. Scale artwork with the panel,
		-- not the full width of the monitor, so the world stays visible.
		if cols==10 then side=math.min(side,math.max(84,preferred)) end
		if usable<2*side+gap and usable>=2*floorSize+gap then side=math.floor((usable-gap)/2) end
		if not touch and usable<3*side+2*gap and usable>=3*math.max(84,math.floor(side*.90))+2*gap then side=math.floor((usable-2*gap)/3) end
		local pitch=side+gap
		local gridW=pitch*cols-gap
		local maxRows=touch and (land and 3 or 5) or 4
		local gridH=math.min(usable,maxRows*pitch-gap)
		if gridH>=3*pitch-gap and not touch then gridH=math.min(gridH,math.floor((gridH+gap)/pitch)*pitch-gap) end
		local ww=math.min(maxW,math.max(247,gridW+gutter*2))
		local hh=head+gridH+3+foot
		local x=math.floor((W-ww)/2)-rim
		local y=math.floor(top+(stop-top-hh)/2)-rim
		return {touch=touch,hideDock=hideDock,cols=cols,side=side,pitch=pitch,gap=gap,top=head,footH=foot,gridY=head,
			gridW=gridW,gridH=gridH,w=ww,h=hh,x=math.floor((ww-gridW)/2),
			left=x,upper=y,rim=rim,rail=true,collapsed=touch or gridW<640,pool=0,spare={}}
	end
''')
    patch('local oldRow=ui.list and ui.list.CanvasPosition.Y/ui.pitch or 0','local oldItem=ui.list and math.floor(ui.list.CanvasPosition.Y/ui.pitch)*ui.cols or 0\n\t\trarityFx:clear()')
    patch('ui.list=list\n\t\tui.foot=', '''ui.list=list
		list:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			if list==ui.list and inv.active then refreshWindow(false) end
		end)
		ui.foot=''')
    patch('ui.list.CanvasPosition=Vector2.new(0,math.clamp(oldRow*ui.pitch,0,ui.maxScroll))\n\t\tif data.selected then fitScroll(tiles[data.selected].button.Position.Y.Offset,ui.side) end','''if oldItem>0 then
			ui.list.CanvasPosition=Vector2.new(0,math.clamp(math.floor(oldItem/ui.cols)*ui.pitch,0,ui.maxScroll))
			refreshWindow(false)
		end
		if data.selected then fitScroll(data.selected) end''')
    patch('tiles={};ui={};vis={}', 'rarityFx:clear();tag("Pool",0);tag("InView",0)\n\t\ttiles={};ui={};vis={}')
    # Keep RAP visible while a short-width search is edited. All four touch
    # controls still have 48 logical pixels even at the 247-pixel sheet floor.
    section('\t\tlocal filterW=w>=500','\t\tif titleW>0 then', '''\
		local tiny=w<280
		local filterW=w>=500 and 103 or tiny and 48 or w<330 and 54 or 74
		local rapW=w>=540 and 164 or w>=360 and 99 or tiny and 48 or w<330 and 56 or 83
		local titleW=w>=512 and math.floor(math.min(155,w*.22)) or 0
		local sw=w-titleW-rapW-filterW-closeW-(tiny and 4 or 14)
''')
    patch('local leftX=titleW+4','local leftX=titleW+(tiny and 2 or 4)')
    section('\t\tlocal thin=sw<104','\t\tfieldFit()\n\t\tlocal erase=', '''\
		local function fieldFit()
			box(search,tiny and 2 or 5,-sy,sw-(tiny and 3 or 8)-(#query>0 and clearW or 0),h)
		end
''')
    patch('local fx=leftX+sw+4','local fx=leftX+sw+(tiny and 1 or 4)')
    patch('fx+filterW+3,0,rapW-4','fx+filterW+(tiny and 1 or 3),0,rapW-(tiny and 0 or 4)')
    section('\t\tui.fitHeader=function()', '\tend\n\tlocal function geometry(', '''\
		ui.fitHeader=fieldFit
''')
    patch('ui.filter.Caption.TextColor3=filter==8 and snow or black', '''if ui.w<330 then
			local short={Duplicates="Dupes",Equipped="Worn",Unlocked="Open",[8]="Unobt.",[5]="Legend.",[2]="Uncom."}
			ui.filter.Caption.Text=short[filter] or ui.filter.Caption.Text
		end
		ui.filter.Caption.TextColor3=filter==8 and snow or black''')
    patch('local p,w,h=ui.foot,ui.gridW,ui.footH','local p,w,h=ui.foot,math.max(ui.gridW,198),ui.footH')
    patch('ui.foot=edge(backdrop,"Controls",snow,ui.x,ui.gridY+ui.gridH+3,ui.gridW,ui.footH,1)','local footW=math.max(ui.gridW,198)\n\t\tui.foot=edge(backdrop,"Controls",snow,math.floor((w-footW)/2),ui.gridY+ui.gridH+3,footW,ui.footH,1)')
    patch('inv.narrow=ui.touch;deck.Visible=not ui.touch;inv.walletFits(y)','inv.narrow=ui.hideDock;deck.Visible=not ui.hideDock;inv.walletFits(y)')
    return head+tail

