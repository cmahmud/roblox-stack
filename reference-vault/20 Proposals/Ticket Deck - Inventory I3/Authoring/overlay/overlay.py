from pathlib import Path

REFERENCE = Path('~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Inventory I2/Authoring/CaseClicker.I2.client.luau')
HERE = Path(__file__).parent

def edit(s, a, b):
    if s.count(a)!=1: raise ValueError(f"Expected one match, found {s.count(a)} for {a!r}")
    return s.replace(a,b,1)

PRE=r'''	-- The action deck rides on the selected tile's canvas coordinates, never
	-- on a pooled slot or in the sorting bar. A touch target can overhang a
	-- small tile slightly; clamp to the content so edge items stay tappable.
	local syncActions
	local function actionBounds(t)
		local size=math.max(ui.side,ui.touch and 100 or 0)
		local inset=math.floor((ui.side-size)/2)
		local x=math.clamp(t.button.Position.X.Offset+inset,0,ui.gridW-size)
		local y=math.clamp(t.button.Position.Y.Offset+inset,0,ui.maxScroll+ui.gridH-size)
		return x,y,size
	end
	local function dropActions()
		local panel=ui.actions
		if not panel then return end
		local focus=GuiService.SelectedObject
		local owner=ui.actionOwner
		ui.actions=nil;ui.actionOwner=nil
		if focus and focus:IsDescendantOf(panel) then
			local tile=tiles[owner.id]
			if tile and tile.button.Visible and tile.button.Parent==ui.list and not pop and data.selected~=owner.id then
				GuiService.SelectedObject=tile.button
			else
				GuiService.SelectedObject=nil
			end
		end
		panel:Destroy()
	end
'''
DECK=r'''	-- Only one four-way menu exists. The dismiss corner reuses the same
	-- artwork, tint and aspect-aware camera; the other three are live actions.
	local function soften(part,r)
		local round=Instance.new("UICorner")
		round.CornerRadius=UDim.new(0,r);round.Parent=part
	end
	local function actionIcon(parent,name,color,state)
		local function rect(x,y,w,h,angle)
			local d=edge(parent,"Ink",color,x,y,w,h)
			if angle then d.Rotation=angle end
			return d
		end
		if name=="Sell" then
			-- Angled price tag with an eyelet.
			local tag=rect(3,4,12,10,-34);soften(tag,2)
			edge(tag,"Eye",black,2,4,2,2)
			edge(tag,"Fold",black,8,1,1,8,.47)
		elseif name=="Equip" then
			-- Clothes hanger. A worn piece is indicated by a check.
			if state then
				mark(parent,9,8,color)
			else
				rect(6,1,5,2);rect(10,2,2,3);rect(8,4,3,2,-30);rect(8,5,2,4)
				rect(1,9,9,2,-34);rect(8,9,9,2,34);rect(1,12,16,2)
			end
		else
			local head=state and 7 or 4
			rect(head,2,9,2);rect(head,3,2,5);rect(head+7,3,2,state and 2 or 5)
			local pad=rect(2,7,14,9);soften(pad,2)
			edge(pad,"Keyhole",black,6,2,2,5)
		end
	end
	local function itemActions(t,row,x,y,size,enter,focusName)
		local id,serial=row.id,t.serial
		local list=ui.list
		local owner={id=id,serial=serial,equipped=row.equipped,locked=row.locked,version=data._version}
		local panel=edge(list,"TileActions",black,x,y,size,size)
		ui.actions=panel;ui.actionOwner=owner
		panel.ZIndex=8;panel.Active=true
		panel:SetAttribute("ItemId",id);panel:SetAttribute("Accessory",row.name)
		soften(panel,5)
		local ring=Instance.new("UIStroke")
		ring.Thickness=1;ring.Color=snow;ring.Transparency=.16;ring.Parent=panel
		local function current()
			return inv.active and not pop and not multi and data.selected==id
				and ui.list==list and ui.actions==panel and panel.Parent==list
				and tiles[id]==t and t.serial==serial and t.row==row
				and t.button.Visible and data:get(id)==row and owner.version==data._version
				and row.equipped==owner.equipped and row.locked==owner.locked
		end
		local half=math.floor((size-4)/2)
		local keys={}
		local function key(name,col,r,title,accent,state,fn)
			local tx=col==0 and 1 or half+3
			local ty=r==0 and 1 or half+3
			local w=col==0 and half or size-tx-1
			local h=r==0 and half or size-ty-1
			local b=button(panel,name);box(b,tx,ty,w,h)
			keys[name]=b
			local picture=name=="DismissItem"
			local color=picture and accent or black:Lerp(accent,state and .18 or .085)
			b.BackgroundColor3=color;b.BackgroundTransparency=0
			soften(b,4)
			local sign,baseline
			if picture then
				local art=edge(b,"ActionAccessory",ink,1,11,w-2,h-12,1)
				art.ClipsDescendants=true
				drawArt({preview=art},row,w-2,h-12)
				local cross=edge(b,"Caption",black,0,0,12,12,.13)
				cross.ZIndex=4;soften(cross,3)
				for _,angle in {-45,45} do edge(cross,"Line",snow,2,5,8,2).Rotation=angle end
			else
				local fs=math.clamp(math.floor(w*.34),14,19)
				local glyph=math.clamp(math.floor(h*.39),16,24)
				local gap=h<44 and 0 or 2
				local top=math.floor((h-glyph-gap-fs-1)/2)
				local icon=edge(b,"Symbol",ink,math.floor((w-glyph)/2),top,glyph,glyph,1)
				local zoom=Instance.new("UIScale");zoom.Scale=glyph/18;zoom.Parent=icon
				actionIcon(icon,name,accent,state)
				baseline=top+glyph+gap
				sign=line(b,"Caption",title,1,baseline,w-2,fs+1,fs,accent)
			end
			local hot,press=false,nil
			local function shade(down)
				if not current() then return end
				local tone=down and (picture and accent:Lerp(black,.13) or color:Lerp(accent,.15)) or hot and color:Lerp(snow,.09) or color
				tween(b,{BackgroundColor3=tone},down and .052 or .098)
				if sign then
					tween(sign,{Position=UDim2.fromOffset(1,baseline+(down and not reduced() and 1 or 0))},.085)
				end
			end
			if sign and enter and not reduced() then
				sign.Position=UDim2.fromOffset(1,baseline+3)
				tween(sign,{Position=UDim2.fromOffset(1,baseline)},.13)
				b.BackgroundColor3=black;tween(b,{BackgroundColor3=color},.12)
			end
			b.MouseEnter:Connect(function() hot=UIS:GetLastInputType()~=Enum.UserInputType.Touch;shade(false) end)
			b.MouseLeave:Connect(function() hot=false;shade(false) end)
			b.InputBegan:Connect(function(input)
				if typ(input) and current() then
					local duplicate=press and not press.released and input.UserInputType==Enum.UserInputType.Touch
					press={kind=input.UserInputType,point=input.Position,offset=list.CanvasPosition.Y,duplicate=duplicate}
					shade(true)
				end
			end)
			b.InputEnded:Connect(function(input)
				if typ(input) and press then press.released=true;shade(false) end
			end)
			b.Activated:Connect(function(input)
				local down=press;press=nil
				if not current() or not b.Active or b.Parent~=panel then return end
				if input and typ(input) then
					if not down or down.duplicate or down.kind~=input.UserInputType or math.abs(down.offset-list.CanvasPosition.Y)>3 then return end
					if input.Position and down.point and (input.Position-down.point).Magnitude>12 then return end
				end
				fn()
			end)
			return b
		end
		local dismiss=key("DismissItem",0,0,"",stock[row.rarity],false,function() selectRow(id) end)
		local wear=key("Equip",1,0,row.equipped and "Unequip" or "Equip",mint,row.equipped,function() equip(id) end)
		local sale=key("Sell",0,1,row.locked and "Locked" or ((row.quantity>1 or saleConfirmEnabled()) and "Sell" or "Sell 1"),
			row.locked and C("B3BDC9") or coral,false,function()
			if row.locked then sound("hinge");notice("Unlock this stack before selling.",false);report("Protected");return end
			ask({id},1)
		end)
		local latch=key("Lock",1,1,row.locked and "Unlock" or "Lock",C("FFDD88"),row.locked,function() toggleLock({id}) end)
		dismiss.NextSelectionRight=wear;dismiss.NextSelectionDown=sale
		wear.NextSelectionLeft=dismiss;wear.NextSelectionDown=latch
		sale.NextSelectionUp=dismiss;sale.NextSelectionRight=latch
		latch.NextSelectionUp=wear;latch.NextSelectionLeft=sale
		if focusName or GuiService.SelectedObject==t.button then GuiService.SelectedObject=keys[focusName] or wear end
	end
	syncActions=function()
		local id=data.selected
		local t=id and not multi and not pop and tiles[id]
		if not t or not t.button.Visible or t.row~=data:get(id) then dropActions();return end
		local x,y,size=actionBounds(t)
		local offset=ui.list.CanvasPosition.Y
		if y<offset-.5 or y+size>offset+ui.gridH+.5 then dropActions();return end
		local row,owner,prev=t.row,ui.actionOwner,ui.actions
		local same=owner and owner.id==id and owner.serial==t.serial
		if same and owner.version==data._version and owner.equipped==row.equipped and owner.locked==row.locked
			and prev.Position.X.Offset==x and prev.Position.Y.Offset==y then return end
		local focus=GuiService.SelectedObject
		local retain=same and focus and focus.Parent==prev and focus.Name
		dropActions()
		itemActions(t,row,x,y,size,not same,retain)
	end
'''

def apply(s):
    s=edit(s,'\t-- Virtualize the *visible* rectangle, including the first/last partial',PRE+'\t-- Virtualize the *visible* rectangle, including the first/last partial')
    s=edit(s,'if not force and first==ui.first and last==ui.last then return end','if not force and first==ui.first and last==ui.last then syncActions();return end')
    s=edit(s,'\t\ttag("Pool",ui.pool);tag("InView",math.max(0,last-first+1))','\t\tsyncActions()\n\t\ttag("Pool",ui.pool);tag("InView",math.max(0,last-first+1))')
    i=s.index('\tlocal function choices(parent,row,')
    j=s.index('\tlocal function footer()',i)
    s=s[:i]+DECK+s[j:]
    s=edit(s,'''		local row=data.selected and data:get(data.selected)
		if row and ui.rail then
			choices(p,row,0,0,w,h,true)
			return
		end
''','')
    s=edit(s,'rim=rim,rail=true,collapsed=','rim=rim,collapsed=')
    s=edit(s,'''		local y=math.floor((k-1)/ui.cols)*ui.pitch
		local top=ui.list.CanvasPosition.Y
		if y<top then top=y elseif y+ui.side>top+ui.gridH then top=y+ui.side-ui.gridH end''','''		local side=math.max(ui.side,ui.touch and 100 or 0)
		local y=math.floor((k-1)/ui.cols)*ui.pitch+math.floor((ui.side-side)/2)
		y=math.clamp(y,0,ui.maxScroll+ui.gridH-side)
		local top=ui.list.CanvasPosition.Y
		if y<top then top=y elseif y+side>top+ui.gridH then top=y+side-ui.gridH end''')
    s=edit(s,'\t\trefreshWindow(true);footer();report()','\t\trefreshWindow(true);if multi then footer() end;report()')
    s=edit(s,'\t\tpop=kind\n\t\tui.search:ReleaseFocus()', '\t\tpop=kind\n\t\tdropActions()\n\t\tui.search:ReleaseFocus()')
    s=edit(s,'\t\tlocal room=stop-top-rim*2','''		-- In a very short split view reserve two complete 48pt targets.
		if touch and stop-top<199+rim*2 then
			stop=H;top=math.max(2,H-199-rim*2)
		end
		local room=stop-top-rim*2''')
    s=edit(s,'\t\tif pop or not ui.index[id] then return end\n\t\tif multi then data:pick(id)','''		if pop or not ui.index[id] then return end
		ui.toast.Visible=false
		if multi then data:pick(id)''')
    s=edit(s,'''		local y=ui.gridY
		banner.Position=UDim2.fromOffset(ui.x,y+4)
		tween(banner,{Position=UDim2.fromOffset(ui.x,y)},.13)''','''		local x,y,w=ui.x,ui.gridY,ui.gridW
		local a=ui.actions
		if a and a.Position.Y.Offset-ui.list.CanvasPosition.Y<31 then
			if a.Position.Y.Offset-ui.list.CanvasPosition.Y+a.Size.Y.Offset<=ui.gridH-31 then
				y+=ui.gridH-27
			else
				local l,r=a.Position.X.Offset,ui.gridW-a.Position.X.Offset-a.Size.X.Offset
				w=math.max(l,r)-3
				if r>=l then x+=ui.gridW-w end
				if w<115 then banner.Text=ok and (value:match("^%S+") or value) or "Locked" end
			end
		end
		box(banner,x,y+4,w,27)
		tween(banner,{Position=UDim2.fromOffset(x,y)},.13)''')
    s=edit(s,'if list==ui.list and inv.active then refreshWindow(false) end','''if list==ui.list and inv.active then
				if ui.toast and not ui.changing then ui.toast.Visible=false end
				refreshWindow(false)
			end''')
    s=edit(s,'\t\t\tif typ(input) then began=t.serial end','''			if typ(input) and ui.list and b.Parent==ui.list and b.Visible and inv.active and not pop then
				began={serial=t.serial,offset=ui.list.CanvasPosition.Y,action=ui.actions,point=input.Position}
			end''')
    s=edit(s,'\t\t\tif token and token~=t.serial and (not input or typ(input)) then return end','''			if input and typ(input) then
				if not token or token.serial~=t.serial or token.action~=ui.actions or b.Parent~=ui.list or not ui.list then return end
				if math.abs(token.offset-ui.list.CanvasPosition.Y)>3 then return end
				if input.Position and token.point and (input.Position-token.point).Magnitude>12 then return end
			end''')
    s=edit(s,'elseif data.selected==id then data:select(nil)','elseif data.selected==id and ui.actions then data:select(nil)')
    return s

if __name__=='__main__':
    import hashlib
    text=REFERENCE.read_text()
    assert hashlib.sha256(text.encode()).hexdigest()=='15c59495de6c09022e1d82f51211bda5476cf471772c00ab8170d36aad7d59e7'
    out=apply(text)
    (HERE/'candidate.luau').write_text(out)
    print('Candidate',len(out),hashlib.sha256(out.encode()).hexdigest())

