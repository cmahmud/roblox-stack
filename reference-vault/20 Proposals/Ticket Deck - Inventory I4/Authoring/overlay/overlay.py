"""I4: draw a single inspection bubble & reversible, token-safe contextual controls."""
def apply(s):
    def swap(a,b):
        nonlocal s
        if s.count(a)!=1:
            raise ValueError((a,s.count(a)))
        s=s.replace(a,b)
    def cut(a,b,replacement):
        nonlocal s
        i=s.index(a, s.index('local function installInventory()'))
        j=s.index(b,i+1)
        s=s[:i]+replacement+s[j:]
    start='\tlocal function tileFor(row)'
    swap(start,r'''	-- One inspect gesture for the whole recycled window. No frame callback;
	-- a short drag, released press, sort or rebinding invalidates its ticket.
	local Inspect={}
	local peek
	local function exact(n)
		local s=string.format("%.0f",n)
		return (s:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))
	end
	function Inspect.dismiss()
		if not peek then return end
		local old=peek
		peek=nil
		if old.panel then old.panel:Destroy() end
	end
	function Inspect.bubble(t,row,held)
		-- This is a sibling of the list, not a child of the clip region. Prefer
		-- above the finger, then below; at short heights use the opposite side.
		local w=math.min(ui.w-8,math.clamp(math.round(ui.side*2.8),278,356))
		local h=math.clamp(math.floor(ui.side*1.05),97,119)
		local x=ui.x+t.button.Position.X.Offset
		local y=ui.gridY+t.button.Position.Y.Offset-ui.list.CanvasPosition.Y
		local cx,cy=x+ui.side*.5,y+ui.side*.5
		local xx,yy=cx-w*.5,cy-h*.5
		if y>=h+10 then yy=y-h-7
		elseif ui.h-y-ui.side>=h+10 then yy=y+ui.side+7
		elseif x>=w+10 then xx=x-w-7
		elseif ui.w-x-ui.side>=w+10 then xx=x+ui.side+7
		elseif math.max(x,ui.w-x-ui.side)>=235 then
			w=math.min(w,math.floor(math.max(x,ui.w-x-ui.side))-10)
			xx=cx<ui.w/2 and x+ui.side+7 or x-w-7
		else yy=cy<ui.h/2 and ui.h-h-3 or 3 end
		xx=math.floor(math.clamp(xx,3,ui.w-w-3))
		yy=math.floor(math.clamp(yy,3,ui.h-h-3))
		local panel=edge(ui.sheet,"ItemInspect",ink,xx,yy,w,h,1)
		panel.ZIndex=19;panel:SetAttribute("ItemId",row.id)
		local shell=edge(panel,"Paper",black,0,0,w,h,.025)
		easeCorner(shell,6);rim(shell,snow,.36)
		local aw=math.min(h-12,math.floor(w*.285))
		local ay=math.floor((h-aw)/2)
		local swatch=edge(panel,"Stock",stock[row.rarity],6,ay,aw,aw)
		easeCorner(swatch,4)
		local art=edge(panel,"InspectAccessory",ink,9,ay+3,aw-6,aw-6,1)
		art.ClipsDescendants=true
		drawArt({preview=art},row,aw-6,aw-6)
		local tx=aw+15
		local tw=w-tx-9
		local step=math.floor((h-10)/4)
		local fs=math.clamp(step-4,15,20)
		line(panel,"Title",row.name,tx,4,tw,step+1,fs+3,snow,bold,left)
		local function read(n,idx,label,value,col)
			line(panel,n,label.."   "..exact(value),tx,5+step*idx,tw,step,fs,col,idx==3 and bold or body,left)
		end
		read("Unit",1,"RAP each",row.value,ice)
		read("Quantity",2,"Quantity",row.quantity,ice)
		read("Stack",3,"Stack RAP",row.quantity*row.value,mint)
		if held then
			-- The release that opened this cannot select the tile. The first
			-- deliberate tap on the readout closes it, not anything below it.
			local shield=button(panel,"CloseInspect")
			scale(shield,0,0,1,1);shield.Selectable=false;shield.ZIndex=3
			shield.Activated:Connect(function()
				if peek and peek.panel==panel then Inspect.dismiss() end
			end)
		end
		if not reduced() then
			panel.Position=UDim2.fromOffset(xx,yy+(yy<cy and 3 or -3))
			tween(panel,{Position=UDim2.fromOffset(xx,yy)},.11)
		end
		return panel
	end
	function Inspect.arm(t,press,action)
		Inspect.dismiss()
		local b,row,list=t.button,t.row,ui.list
		if not inv.active or pop or not list or not row or not b.Visible or b.Parent~=list then return end
		if not action and ui.actionOwner and ui.actionOwner.id==row.id then return end
		local ticket={tile=t,press=press,offset=list.CanvasPosition.Y,action=action,serial=t.serial}
		peek=ticket
		task.delay(press and .44 or .32,function()
			if peek~=ticket then return end
			if not inv.active or pop or not b.Visible or list~=ui.list or b.Parent~=list
				or t.serial~=ticket.serial or tiles[row.id]~=t or data:get(row.id)~=row
				or math.abs(list.CanvasPosition.Y-ticket.offset)>1
				or (action and action~=ui.actions)
				or (press and (press.released or press.cancelled or press.duplicate)) then
				Inspect.dismiss();return
			end
			if press then press.inspected=true end
			ticket.panel=Inspect.bubble(t,row,press~=nil)
		end)
	end
	function Inspect.release(press)
		press.released=true
		if not peek or peek.press~=press then return end
		if not peek.panel then Inspect.dismiss();return end
		local ticket=peek
		task.delay(3.2,function() if peek==ticket then Inspect.dismiss() end end)
	end
	function Inspect.move(input)
		if not peek or not peek.press then return end
		local p=peek.press
		if p.pointer==input and not p.released and p.point and input.Position
			and (input.Position-p.point).Magnitude>10 then
			p.cancelled=true;Inspect.dismiss()
		end
	end
	UIS.InputChanged:Connect(Inspect.move)
	UIS.InputEnded:Connect(function(input)
		if peek and peek.press and peek.press.pointer==input and not peek.press.released then Inspect.release(peek.press) end
	end)
''' + start)
    cut('\t\tt.edge=edge(b,"Selection"', '\t\tb.Activated:Connect(function(input)',r'''		-- Inside the card: pale keyline at rest on hover, paired ink and
		-- white contours on selection. A picked stack adds corner ticks.
		t.edge=edge(b,"Selection",ink,1,1,s-2,s-2,1);t.edge.ZIndex=4
		easeCorner(t.edge,4)
		t.ring=rim(t.edge,snow,1)
		local inner=edge(t.edge,"Ring",ink,2,2,s-6,s-6,1)
		easeCorner(inner,3)
		t.inner=rim(inner,C("174E9B"),1)
		t.picked=edge(t.edge,"Picked",ink,0,0,s-2,s-2,1)
		for _,x in {2,s-12} do
			for _,y in {2,s-6} do edge(t.picked,"Tick",snow,x,y,10,4) end
		end
		local began
		b.InputBegan:Connect(function(input)
			if typ(input) and ui.list and b.Parent==ui.list and b.Visible and inv.active and not pop then
				Inspect.dismiss()
				local duplicate=began and not began.released and began.serial==t.serial and input.UserInputType==Enum.UserInputType.Touch
				began={serial=t.serial,offset=ui.list.CanvasPosition.Y,action=ui.actions,point=input.Position,pointer=input,duplicate=duplicate}
				if input.UserInputType==Enum.UserInputType.Touch and not duplicate then Inspect.arm(t,began) end
			end
		end)
		b.InputEnded:Connect(function(input)
			if began and began.pointer==input then Inspect.release(began) end
		end)
		b.MouseEnter:Connect(function()
			if inv.active and not pop and b.Visible and t.y and b.Parent==ui.list and UIS:GetLastInputType()~=Enum.UserInputType.Touch then
				t.fx:hover(true)
				if not t.active then tween(t.ring,{Transparency=.16,Thickness=1.6},.095) end
				if not reduced() then tween(t.preview,{Position=UDim2.fromOffset(2,t.y-1)},.09) end
				Inspect.arm(t)
			end
		end)
		b.MouseLeave:Connect(function()
			if peek and peek.tile==t and not peek.press and not peek.action then Inspect.dismiss() end
			if b.Visible and b.Parent==ui.list and t.y then
				t.fx:hover(false)
				if not t.active then tween(t.ring,{Transparency=1},.105) end
				tween(t.preview,{Position=UDim2.fromOffset(2,t.y)},.105)
			end
		end)
''')
    swap('if not token or token.serial~=t.serial','if not token or token.inspected or token.cancelled or token.duplicate or token.serial~=t.serial')
    cut('\t\tt.button.BackgroundColor3=on and', '\t\tt.qty.Text="×"',r'''		t.button.BackgroundColor3=on and C("1057A4") or C("CBD8E7")
		if t.active~=on or t.bulkPicked~=picked or t.activeStamp~=t.serial then
			local seconds=t.activeStamp==t.serial and .12 or 0
			t.active,t.bulkPicked,t.activeStamp=on,picked,t.serial
			tween(t.ring,{Thickness=on and 2 or 1,Transparency=on and .05 or 1},seconds)
			tween(t.inner,{Thickness=picked and 3 or 2,Transparency=on and .04 or 1},seconds)
		end
		t.picked.Visible=picked
		local covered=ui.actionOwner and ui.actionOwner.id==row.id and ui.actionOwner.serial==t.serial
		t.lock.Visible=not covered and row.locked;t.worn.Visible=not covered and row.equipped
		t.title.Visible=not covered;t.qty.Visible=not covered;t.value.Visible=not covered
''')
    swap('local pos=math.clamp(list.CanvasPosition.Y,0,ui.maxScroll)', '''if peek and (force or math.abs(peek.offset-list.CanvasPosition.Y)>1) then Inspect.dismiss() end
		local pos=math.clamp(list.CanvasPosition.Y,0,ui.maxScroll)''')
    swap('local function mask(kind,width,height)\n','local function mask(kind,width,height)\n\t\tInspect.dismiss()\n')
    swap('construct=function(enter)\n','construct=function(enter)\n\t\tInspect.dismiss()\n')
    swap('inv.hide=function()\n','inv.hide=function()\n\t\tInspect.dismiss()\n')
    swap('inv.back=function()\n','inv.back=function()\n\t\tif peek and peek.panel then Inspect.dismiss();return end\n')

    swap('\tlocal function dropActions()',r'''	local function expose(t,row,selected)
		t.title.Visible=not selected;t.qty.Visible=not selected;t.value.Visible=not selected
		t.lock.Visible=not selected and row.locked;t.worn.Visible=not selected and row.equipped
		-- Upgrade only this stack from its resting illustration. Do not
		-- replace the accessory while rebuilding lock and equip labels.
		drawArt(t,row,t.preview.Size.X.Offset,t.preview.Size.Y.Offset,selected)
	end
	local function retire(panel)
		-- Retired controls become inert synchronously, not at tween completion.
		-- Do not wrap viewport content in a CanvasGroup or decorate its host.
		panel.Active=false;panel.Name="ActionExit";panel.ZIndex=6
		for _,o in ipairs(panel:GetDescendants()) do
			if o:IsA("TextButton") then
				o.Active=false;o.Selectable=false;o.Name="Retired"
				tween(o,{BackgroundTransparency=1},.085)
			elseif o:IsA("TextLabel") then
				tween(o,{TextTransparency=1,TextStrokeTransparency=1,Position=o.Position+UDim2.fromOffset(0,2)},.075)
			elseif o:IsA("Frame") and o.BackgroundTransparency<1 then
				tween(o,{BackgroundTransparency=1},.075)
			elseif o:IsA("ViewportFrame") then tween(o,{ImageTransparency=1},.075)
			elseif o:IsA("UIStroke") then tween(o,{Transparency=1},.075) end
		end
		ui.exiting=panel
		task.delay(.095,function()
			if ui.exiting==panel then ui.exiting=nil end
			if panel.Parent then panel:Destroy() end
		end)
	end
	local function dropActions(renew)''')
    swap('local owner=ui.actionOwner\n\t\tui.actions=nil;ui.actionOwner=nil',r'''local owner=ui.actionOwner
		if peek and peek.action==panel then Inspect.dismiss() end
		ui.actions=nil;ui.actionOwner=nil
		local tile=tiles[owner.id]
		local bound=tile and tile.serial==owner.serial and tile.button.Visible and tile.button.Parent==ui.list
		if bound and not renew then expose(tile,tile.row,false) end''')
    swap('\t\tpanel:Destroy()\n\tend\n\t-- Virtualize',r'''		if ui.exiting then ui.exiting:Destroy();ui.exiting=nil end
		if not renew and bound and not pop and not multi and data.selected~=owner.id and not reduced() then
			retire(panel)
		else panel:Destroy() end
	end
	-- Virtualize''')
    swap('local panel=edge(list,"TileActions",black,x,y,size,size)',r'''if ui.exiting and ui.exiting:GetAttribute("ItemId")==id then ui.exiting:Destroy();ui.exiting=nil end
		local panel=edge(list,"TileActions",black,x,y,size,size,1)''')
    swap('''		soften(panel,5)
		local ring=Instance.new("UIStroke")
		ring.Thickness=1;ring.Color=snow;ring.Transparency=.16;ring.Parent=panel''',r'''		if enter then expose(t,row,true) end
		local glass=edge(panel,"Glass",black,0,0,size,size,.78)
		soften(glass,5);rim(glass,snow,.12)''')
    swap('''			local color=picture and accent or black:Lerp(accent,state and .18 or .085)
			b.BackgroundColor3=color;b.BackgroundTransparency=0
			soften(b,4)''',r'''			local color=picture and accent or black:Lerp(accent,state and .095 or .04)
			local skin=b
			if picture then skin=edge(b,"Tint",color,0,0,w,h) end
			local alpha=picture and .055 or .195
			skin.BackgroundColor3=color;skin.BackgroundTransparency=alpha
			soften(skin,4)''')
    swap('sign=line(b,"Caption",title,1,baseline,w-2,fs+1,fs,accent)',r'''sign=line(b,"Caption",title,1,baseline,w-2,fs+1,fs,accent)
				sign.TextStrokeColor3=black;sign.TextStrokeTransparency=.59''')
    cut('\t\t\t\tlocal tone=down and (picture and', '\t\t\tb.Activated:Connect(function(input)',r'''				local tone=down and (picture and accent:Lerp(black,.13) or color:Lerp(accent,.10)) or hot and color:Lerp(snow,.055) or color
				tween(skin,{BackgroundColor3=tone,BackgroundTransparency=down and .035 or hot and .10 or alpha},down and .052 or .098)
				if sign then
					tween(sign,{TextTransparency=0,Position=UDim2.fromOffset(1,baseline+(down and not reduced() and 1 or 0))},.085)
				end
			end
			if enter and not reduced() then
				if sign then
					sign.Position=UDim2.fromOffset(1,baseline+3);sign.TextTransparency=.58
					tween(sign,{Position=UDim2.fromOffset(1,baseline),TextTransparency=0},.13)
				end
				skin.BackgroundTransparency=.74
				tween(skin,{BackgroundTransparency=alpha},.12)
			end
			b.MouseEnter:Connect(function()
				hot=UIS:GetLastInputType()~=Enum.UserInputType.Touch;shade(false)
				if picture and hot and current() then Inspect.arm(t,nil,panel) end
			end)
			b.MouseLeave:Connect(function()
				if picture and peek and peek.action==panel and not peek.press then Inspect.dismiss() end
				hot=false;shade(false)
			end)
			b.InputBegan:Connect(function(input)
				if typ(input) and current() then
					Inspect.dismiss()
					local duplicate=press and not press.released and input.UserInputType==Enum.UserInputType.Touch
					press={kind=input.UserInputType,point=input.Position,offset=list.CanvasPosition.Y,duplicate=duplicate,pointer=input}
					if picture and input.UserInputType==Enum.UserInputType.Touch and not duplicate then Inspect.arm(t,press,panel) end
					shade(true)
				end
			end)
			b.InputEnded:Connect(function(input)
				if press and press.pointer==input then Inspect.release(press);shade(false) end
			end)
''')
    swap('if not down or down.duplicate or down.kind~=input.UserInputType or math.abs(down.offset-list.CanvasPosition.Y)>3', 'if not down or down.inspected or down.cancelled or down.duplicate or down.kind~=input.UserInputType or math.abs(down.offset-list.CanvasPosition.Y)>3')
    swap('\t\tdropActions()\n\t\titemActions(t,row,','\t\tdropActions(same)\n\t\titemActions(t,row,')
    # A single active gallery touch. Drag distance is monitored throughout
    # the gesture, not merely at release (protects a drag-out-and-back).
    swap('\tlocal peek\n','\tlocal peek,heldPress\n')
    swap('\tfunction Inspect.release(press)\n',r'''	function Inspect.track(p)
		if p.pointer.UserInputType~=Enum.UserInputType.Touch then return end
		if heldPress and not heldPress.released then
			heldPress.cancelled=true;p.cancelled=true
		end
		heldPress=p
	end
	function Inspect.reset()
		if heldPress then heldPress.cancelled=true;heldPress=nil end
		Inspect.dismiss()
	end
	function Inspect.release(press)
		if heldPress==press then heldPress=nil end
''')
    swap('''		if not peek or not peek.press then return end
		local p=peek.press
		if p.pointer==input and not p.released and p.point and input.Position''','''		local p=heldPress
		if p and p.pointer==input and not p.released and p.point and input.Position''')
    swap('if peek and peek.press and peek.press.pointer==input and not peek.press.released then Inspect.release(peek.press) end',
         'if heldPress and heldPress.pointer==input then Inspect.release(heldPress) end')
    swap('if input.UserInputType==Enum.UserInputType.Touch and not duplicate then Inspect.arm(t,began) end',
         'Inspect.track(began)\n\t\t\t\tif input.UserInputType==Enum.UserInputType.Touch and not duplicate then Inspect.arm(t,began) end')
    swap('if picture and input.UserInputType==Enum.UserInputType.Touch and not duplicate then Inspect.arm(t,press,panel) end',
         'Inspect.track(press)\n\t\t\t\t\tif picture and input.UserInputType==Enum.UserInputType.Touch and not duplicate then Inspect.arm(t,press,panel) end')
    swap('local token=began;began=nil','local token=began;began=nil\n\t\t\tif token and not token.released then Inspect.release(token) end')
    swap('local down=press;press=nil','local down=press;press=nil\n\t\t\t\tif down and not down.released then Inspect.release(down) end')
    for gate in ['local function mask(kind,width,height)','construct=function(enter)','inv.hide=function()']:
        swap(gate+'\n\t\tInspect.dismiss()',gate+'\n\t\tInspect.reset()')
    swap('if peek and (force or math.abs(peek.offset-list.CanvasPosition.Y)>1) then Inspect.dismiss() end',
         'if force or (peek and math.abs(peek.offset-list.CanvasPosition.Y)>1) or (heldPress and math.abs(heldPress.offset-list.CanvasPosition.Y)>3) then Inspect.reset() end')
    return s

