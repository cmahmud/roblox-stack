"""Inventory I3 • independent control chrome + legible item typography.
Apply only to the I2 client; compatible with the separate overlay pass.
"""
from pathlib import Path
from hashlib import sha256

def apply(s):
    marker="local function installInventory()"
    top, body=s.split(marker)
    def use(before,after):
        nonlocal body
        assert body.count(before)==1,(before[:130],body.count(before))
        body=body.replace(before,after)
    def splice(first,last,text):
        a=body.index(first)
        b=body.index(last,a+len(first))
        use(body[a:b],text)
    use('local board=frame(stage,"InventoryPanel",C("253042"),.06)','local board=frame(stage,"InventoryPanel",C("253042"),1)')
    splice('\tlocal function hit(parent,name,title,','\tlocal function mark(parent,',r'''	-- I3: preserve the faceted stock, light paper and three historical control
	-- colors. Let a single tint follow input rather than recoloring each label.
	local strokeColor=C("526B8B")
	local primary=C("294E9A")
	local washBlue=C("DDE9FF")
	local function easeCorner(o,round)
		local cut=Instance.new("UICorner")
		cut.CornerRadius=UDim.new(0,round);cut.Parent=o
	end
	local function rim(o,col,a)
		local line=Instance.new("UIStroke")
		line.Color=col;line.Thickness=1;line.Transparency=a
		line.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;line.Parent=o
		return line
	end
	local function lift(host,x,y,w,h,r)
		-- Local translucent penumbra; no external shadow texture or blur.
		for i=3,1,-1 do
			local s=edge(host,"Shade",ink,x-i,y-i+2,w+i*2,h+i*2,.975-.016*(4-i))
			easeCorner(s,r+i)
		end
	end
	local function tactile(b,label,padX,padY,r,light)
		local w,h=b.Size.X.Offset,b.Size.Y.Offset
		local wash=edge(b,"FeedbackWash",light and snow or primary,padX,padY,w-padX*2,h-padY*2,1)
		easeCorner(wash,r)
		wash.ZIndex=2
		if label then label.ZIndex=3 end
		local hot,down=false,false
		local rest
		local function sync()
			if not b.Parent then return end
			if not b.Active then hot=false;down=false end
			local t=down and .055 or hot and .10 or .15
			tween(wash,{BackgroundTransparency=down and .80 or hot and .90 or 1},t)
			if label and label.Parent then
				rest=rest or label.Position
				local p=down and not reduced() and UDim2.fromOffset(rest.X.Offset,rest.Y.Offset+1) or rest
				tween(label,{Position=p},t)
			end
		end
		b.MouseEnter:Connect(function()
			if UIS:GetLastInputType()~=Enum.UserInputType.Touch then hot=true;sync() end
		end)
		b.MouseLeave:Connect(function() hot=false;down=false;sync() end)
		b.InputBegan:Connect(function(input) if typ(input) then down=true;sync() end end)
		b.InputEnded:Connect(function(input)
			if not typ(input) then return end
			down=false
			if input.UserInputType==Enum.UserInputType.Touch then hot=false end
			sync()
		end)
		b:GetPropertyChangedSignal("Active"):Connect(function() if not b.Active then sync() end end)
	end
	local function hit(parent,name,title,x,y,w,h,bg,fn,sz,fg,alpha,style)
		local b=button(parent,name);box(b,x,y,w,h)
		local padX,padY=0,0
		local radius=style=="menu" and 4 or 5
		local face=b
		if parent==ui.foot or style=="menu" or style=="filter" then
			-- Keep the full target on touch even when the visible key is smaller.
			padX=style=="menu" and 1 or 2
			padY=style=="menu" and 2 or math.max(3,math.floor((h-math.min(42,math.max(32,h*.76)))/2))
			face=edge(b,"Surface",bg,padX,padY,w-padX*2,h-padY*2,alpha or 0)
		else
			b.BackgroundColor3=bg;b.BackgroundTransparency=alpha or 0
		end
		easeCorner(face,radius)
		if style=="filter" or (parent==ui.foot and not style) then rim(face,strokeColor,.72) end
		local label=line(b,"Caption",title,4,0,math.max(1,w-8),h,sz or 18,fg or black)
		tactile(b,label,padX,padY,radius,fg==snow)
		b.Activated:Connect(function()
			if inv.active and b.Active and b.Parent and b:IsDescendantOf(board) then fn() end
		end)
		return b,face
	end
''')
    use('local function tileFor(row)',r'''-- Cache native label measurements per gallery size. TextScaled may
	-- silently wrap and then clip the second word at small tile widths.
	local okText,metric=pcall(function() return game:GetService("TextService") end)
	local function titleFit(t,name,s)
		ui.titles=ui.titles or {}
		local spec=ui.titles[name]
		local width=s-6
		if not spec then
			local function span(value,px)
				if okText then
					return metric:GetTextSize(value,px,bold,Vector2.new(4096,128)).X
				end
				return math.ceil(#value*px*.54)
			end
			local maxSize=t.titleH
			local minSize=math.max(12,math.floor(maxSize*.82))
			local px=maxSize
			while px>minSize and span(name,px)>width-2 do px-=1 end
			local two=span(name,px)>width-2
			if two then
				px=math.clamp(math.floor(s*.142),12,19)
				for word in name:gmatch("%S+") do
					while px>10 and span(word,px)>width-2 do px-=1 end
				end
			end
			spec={px=px,two=two,h=two and px*2+1 or t.titleH}
			ui.titles[name]=spec
		end
		t.title.TextScaled=false
		t.title.TextSize=spec.px
		t.title.TextWrapped=spec.two
		box(t.title,2,1,width,spec.h)
		t.title.Text=name
		return spec.h
	end
	local function tileFor(row)''')
    splice('\t\tt.title.Text=row.name;t.value.Text=compact(row.value)','\t\tt.y=th+1',r'''		t.value.Text=compact(row.value)
		local th=titleFit(t,row.name,s)
''')
    use('t.button.BackgroundColor3=on and C("1057A4") or mono','t.button.BackgroundColor3=on and C("1057A4") or C("52657B")')
    use('b.BackgroundColor3=mono;b.BackgroundTransparency=0','b.BackgroundColor3=C("52657B");b.BackgroundTransparency=0')
    # The overlay removes the retired single-selection action rail. This pass
    # only restyles the bulk controls and fixed collection footer.
    use('local b=hit(p,n,title,l,0,r-l-1,h,enabled and col or ice,fn,18,enabled and black or C("4D5F75"))','local b=hit(p,n,title,l,0,r-l-(r-l>48 and 1 or 0),h,enabled and col or ice,fn,18,enabled and black or C("4D5F75"))')
    splice('\t\tif ui.collapsed then','\tlocal function fitScroll(id)',r'''		if ui.collapsed then
			local a=math.floor(w*.35);local b=math.floor(w*.32)
			local sort=hit(p,"Sort",sortBy=="Recent" and "Sort by" or headings[sortBy],0,0,a,h,blue,function()
				if not pop then showList("Sort") end
			end,18)
			if a>=96 then
				box(sort.Caption,6,0,a-28,h)
				for j=0,1 do
					local arm=edge(sort,"Chevron",mono,a-21+5*j,math.floor(h/2),8,2)
					arm.Rotation=j==0 and 42 or -42;arm.ZIndex=3
				end
			end
			hit(p,"UnequipAll","Unequip all",a,0,b,h,mono,unequipAll,17,snow)
			hit(p,"Bulk","Select",a+b,0,w-a-b,h,coral,function() openBulk() end,18)
			return
		end
		-- The single-row footer never becomes an item inspector. One press
		-- still applies any desktop sort or begins either selection shortcut.
		local split=math.floor(w*.49)
		local midW=math.floor(w*.145)
		local startX=split+midW
		local endW=w-startX
		local py=math.max(3,math.floor((h-math.min(42,math.max(32,h*.76)))/2))
		local function rail(x,wide,name,title,col,head)
			local band=edge(p,name,col,x+2,py,wide-4,h-2*py)
			easeCorner(band,5);rim(band,strokeColor,.74)
			local l=line(band,"Heading",title,2,0,head-4,h-2*py,15,mono,Enum.Font.Oswald)
			l.FontFace=premium
			edge(band,"Rule",mono,head-2,6,1,math.max(1,h-2*py-12),.72)
		end
		local sortHead=math.clamp(math.floor(w*.058),38,66)
		local pickHead=math.clamp(math.floor(w*.068),46,76)
		rail(0,split,"SortStripe","SORT",C("CADCFF"),sortHead)
		rail(startX,endW,"SelectStripe","SELECT",C("FFBAAC"),pickHead)
		local sortCuts={0,.18,.34,.46,.66,.86,1}
		local labels={"Recent","Name","Qty","Price","Price","RAP"}
		for i,v in ipairs(order) do
			local l=sortHead+math.floor((split-sortHead)*sortCuts[i])
			local r=sortHead+math.floor((split-sortHead)*sortCuts[i+1])
			local chosen=sortBy==v
			local fg=chosen and snow or black
			local b=hit(p,"Sort"..v,labels[i],l,0,r-l,h,chosen and primary or blue,
				function() chooseSort(v) end,17,fg,chosen and 0 or 1,"segment")
			if i==4 or i==5 then
				local width=r-l
				box(b.Caption,2,0,width-16,h)
				local x,y=width-12,math.floor(h/2)
				local d=i==4 and 1 or -1
				local stem=edge(b,"Stem",fg,x,y-5,2,10);stem.ZIndex=3
				for side=-1,1,2 do
					local tip=edge(b,"Wing",fg,x-2+side*2,y+2*d,6,2)
					tip.Rotation=-side*d*44;tip.ZIndex=3
				end
			end
		end
		hit(p,"UnequipAll","Unequip all",split,0,midW,h,mono,unequipAll,17,snow)
		local cuts={0,.328,.765,1}
		for i,d in ipairs({{"Bulk","Choose",nil},{"PickDuplicates","Duplicates","Duplicates"},{"SelectAll","All","All"}}) do
			local l=pickHead+math.floor((endW-pickHead)*cuts[i])
			local r=pickHead+math.floor((endW-pickHead)*cuts[i+1])
			hit(p,d[1],d[2],startX+l,0,r-l,h,coral,
				function() openBulk(d[3]) end,17,black,1,"segment")
		end
	end
''')
    use('ui.filter.BackgroundColor3=type(filter)=="number" and stock[filter] or filter=="All" and ice or blue',r'''ui.filterFace.BackgroundColor3=type(filter)=="number" and stock[filter] or filter=="All" and ice or blue
		for _,part in ipairs(ui.sliders) do part.BackgroundColor3=filter==8 and snow or mono end''')
    splice('\t\tlocal backdrop=edge(shade,"WindowRim"', '\t\treport();return window',r'''		local picker=kind~="Confirm"
		if picker and not ui.touch and kind=="Filter" and ui.h>height+ui.top+10 then
			x=math.clamp(ui.filterRight-width,6,ui.w-width-6)
			y=ui.top+2
		end
		shade.BackgroundTransparency=picker and .75 or .56
		lift(shade,x,y,width,height,6)
		local backdrop=edge(shade,"WindowRim",C("6F829D"),x-1,y-1,width+2,height+2)
		backdrop.Active=true
		local window=edge(backdrop,"Window",snow,1,1,width,height)
		window.Active=true
		easeCorner(backdrop,7);easeCorner(window,6)
		if picker and not reduced() then
			backdrop.Position=UDim2.fromOffset(x-1,y-5)
			tween(backdrop,{Position=UDim2.fromOffset(x-1,y-1)},.135)
		end
''')
    splice('\tshowList=function(kind,quiet)','\tdoneSale=function(q)',r'''	showList=function(kind,quiet)
		local byStock=kind=="Filter"
		local width=math.min(ui.w-16,byStock and 464 or 310)
		local broad=byStock and width>=412
		local pitch=ui.touch and 48 or math.clamp(math.round(33*pref/100),30,39)
		local heading=ui.touch and 48 or 38
		local n=byStock and (broad and 5 or 7) or 3
		local group=byStock and not broad and 22 or 0
		local canvasH=n*pitch+group
		local height=math.min(ui.h-12,heading+canvasH+6)
		local panel=mask(kind,width,height)
		line(panel,"Title",byStock and "Filter inventory" or "Sort by",13,0,width-heading-18,heading,21,mono,bold,left)
		local close=hit(panel,"DismissList","",width-heading-2,0,heading,heading,ice,dismiss,17,black,1,"menu")
		for _,a in {-45,45} do
			local arm=edge(close,"Cross",mono,math.floor(heading/2)-8,math.floor(heading/2)-1,16,2)
			arm.Rotation=a;arm.ZIndex=3
		end
		edge(panel,"Rule",strokeColor,11,heading-1,width-22,1,.77)
		local scrolling=Instance.new("ScrollingFrame")
		scrolling.Name="Choices";box(scrolling,6,heading,width-12,height-heading-5)
		scrolling.BackgroundTransparency=1;scrolling.BorderSizePixel=0;scrolling.ClipsDescendants=true
		scrolling.ScrollBarThickness=4;scrolling.ScrollBarImageColor3=strokeColor
		scrolling.ScrollingDirection=Enum.ScrollingDirection.Y;scrolling.Active=true;scrolling.Parent=panel
		scrolling.CanvasSize=UDim2.fromOffset(0,canvasH)
		local ww=width-12-(canvasH>height-heading-5 and 6 or 0)
		local split=math.floor(ww*.316)
		if broad then
			edge(scrolling,"Rule",strokeColor,split+4,7,1,canvasH-14,.76)
			line(scrolling,"Rarity","Rarity",split+19,0,ww-split-24,pitch,16,C("455E82"),bold,left)
		elseif byStock then
			line(scrolling,"Rarity","Rarity",8,3*pitch,ww-12,group,15,C("455E82"),bold,left)
			edge(scrolling,"Rule",strokeColor,60,3*pitch+math.floor(group/2),ww-69,1,.76)
		else
			edge(scrolling,"Rule",strokeColor,math.floor(ww/2),6,1,canvasH-12,.79)
		end
		for i,v in ipairs(byStock and filters or order) do
			local rarity=type(v)=="number"
			local name=byStock and (rarity and ownNames[v] or v=="All" and "All items" or v) or headings[v]
			local l,y,r=0,0,ww
			if rarity then
				local sx=broad and split+10 or 0
				local half=math.floor((ww-sx)/2)
				local col=broad and math.floor((v-1)/4) or (v-1)%2
				l=sx+col*half;r=l+half
				y=(broad and 1+(v-1)%4 or 3+math.floor((v-1)/2))*pitch+group
			elseif byStock and broad then
				y=(i-1)*pitch;r=split
			elseif byStock and i==1 then
				r=ww
			else
				local k=i-(byStock and 2 or 1)
				local col=k%2
				l=math.floor(ww*col/2);r=math.floor(ww*(col+1)/2)
				y=(math.floor(k/2)+(byStock and 1 or 0))*pitch
			end
			local active=byStock and filter==v or not byStock and sortBy==v
			local width=r-l
			local btn=hit(scrolling,kind..v,name,l,y,width,pitch,washBlue,
				function() if byStock then chooseFilter(v) else chooseSort(v) end end,
				17,active and C("153F89") or mono,active and 0 or 1,"menu")
			local indent=rarity and (width<130 and 22 or 28) or 9
			local tail=active and 23 or 6
			box(btn.Caption,indent,0,width-indent-tail,pitch)
			btn.Caption.TextXAlignment=left;btn.Caption.Font=active and bold or body
			local cy=math.floor(pitch/2)
			if rarity then
				local size=width<130 and 11 or 14
				local chip=edge(btn,"Swatch",stock[v],indent-size-5,cy-math.floor(size/2),size,size)
				easeCorner(chip,3);rim(chip,black,.76);chip.ZIndex=3
				local shine=edge(chip,"Fold",snow,1,1,size-2,math.floor(size*.35),v==8 and .73 or .52)
				easeCorner(shine,2)
			end
			if active then
				local check=edge(btn,"Current",primary,width-24,cy-9,18,18,1)
				check.ZIndex=3;mark(check,9,9,primary)
			end
		end
		if not quiet then sound("tick") end
	end
''')
    splice('\tlocal function header()', '\tlocal function geometry(W,H)',r'''	local function header()
		local p=ui.sheet
		local w,h=ui.w,ui.top
		local closeW=48
		local tiny=w<280
		local filterW=w>=540 and 124 or w>=500 and 102 or tiny and 48 or w<330 and 54 or 74
		local rapW=w>=540 and 156 or w>=360 and 99 or tiny and 48 or w<330 and 56 or 83
		local titleW=w>=512 and math.floor(math.min(153,w*.21,w-rapW-filterW-closeW-122)) or 0
		local sw=w-titleW-rapW-filterW-closeW-(tiny and 4 or 14)
		if titleW>0 then
			local heading=line(p,"Title","INVENTORY",ui.x,0,titleW-ui.x-5,h,math.clamp(h-16,21,29),mono,Enum.Font.Oswald,left)
			heading.FontFace=premium
		end
		local leftX=titleW+(tiny and 2 or 4)
		local sy=math.max(3,math.floor((h-math.min(42,math.max(32,h*.76)))/2))
		local field=edge(p,"SearchPaper",snow,leftX,sy,sw,h-2*sy,.035)
		easeCorner(field,5)
		local ring=rim(field,strokeColor,.50)
		local dim=C("506886")
		local clearW=ui.touch and 48 or 36
		local indent=sw>=146 and 31 or tiny and 2 or 6
		if indent>10 then
			local cy=math.floor((h-2*sy)/2)
			local lens=edge(field,"Glass",dim,10,cy-7,10,10,1)
			easeCorner(lens,5)
			local loop=rim(lens,dim,0);loop.Thickness=1.65
			local grip=edge(field,"Stem",dim,18,cy+4,7,2);grip.Rotation=44
		end
		local search=Instance.new("TextBox")
		search.Name="Search";search.ClearTextOnFocus=false;search.Text=query;search.MultiLine=false
		search.BackgroundTransparency=1;search.BorderSizePixel=0;search.TextColor3=ink
		search.PlaceholderColor3=C("4F6076");search.PlaceholderText=sw>=188 and "Search accessories" or "Search"
		search.Font=body;search.TextSize=sw<114 and 15 or 18
		search.TextXAlignment=left;search.ClipsDescendants=true;search.Parent=field
		local function fieldFit()
			box(search,indent,-sy,sw-indent-(tiny and 1 or 2)-(#query>0 and clearW or 0),h)
		end
		fieldFit()
		local function closeKey(n,x,wide,sz)
			local b=button(p,n);box(b,x,0,wide,h)
			tactile(b,nil,math.floor((wide-26)/2),math.floor((h-26)/2),5,false)
			for _,a in {-45,45} do
				local bar=edge(b,"Cross",mono,math.floor((wide-sz)/2),math.floor(h/2)-1,sz,2)
				bar.Rotation=a;bar.ZIndex=3
			end
			return b
		end
		local erase=closeKey("ClearSearch",leftX+sw-clearW,clearW,13)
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
			tween(ring,{Color=primary,Thickness=1.7,Transparency=.04},.1)
		end)
		search.FocusLost:Connect(function()
			if ring.Parent then tween(ring,{Color=strokeColor,Thickness=1,Transparency=.50},.14) end
		end)
		local fx=leftX+sw+(tiny and 1 or 4)
		local filterKey,face=hit(p,"Filter","Filter",fx,0,filterW,h,ice,function()
			if not pop then showList("Filter") end
		end,18,black,0,"filter")
		ui.filterFace,ui.filterRight,ui.sliders=face,fx+filterW,{}
		if filterW>=100 then
			local cy=math.floor(h/2)
			for k=1,2 do
				local y=cy+(k==1 and -5 or 3)
				local strip=edge(filterKey,"Rail",mono,12,y,15,2)
				local thumb=edge(filterKey,"Knob",mono,k==1 and 15 or 21,y-2,3,6)
				strip.ZIndex=3;thumb.ZIndex=3
				table.insert(ui.sliders,strip);table.insert(ui.sliders,thumb)
			end
			box(filterKey.Caption,30,0,filterW-37,h)
		end
		local rap=line(p,"TotalRAP","",fx+filterW+(tiny and 1 or 3),0,rapW-(tiny and 0 or 4),h,w<330 and 15 or 21,C("115047"))
		local close=closeKey("CloseInventory",w-closeW,closeW,19)
		close.Activated:Connect(function()
			if inv.active and not pop and close.Parent then change(3) end
		end)
		ui.search,ui.rap,ui.filter,ui.clear=search,rap,filterKey,erase
		ui.fitHeader=fieldFit
	end
''')
    use('local backdrop=facetPaper(board,w,h,blue)',r'''lift(board,r,r,w,h,5)
		-- Keep shape and stroke beside, never above, the pooled ViewportFrames.
		-- Studio's compositor can blank clipped descendants of decorated hosts.
		local backing=edge(board,"PaperEdge",mono,r-1,r-1,w+2,h+2,.23)
		easeCorner(backing,5)
		local backdrop=facetPaper(board,w,h,blue)
		local facets=backdrop:FindFirstChild("Prism")
		if facets then easeCorner(facets,5) end''')
    use('list.ScrollBarImageColor3=black;list.ScrollBarImageTransparency=.035','list.ScrollBarImageColor3=C("455C77");list.ScrollBarImageTransparency=.12')
    use('ui.toast.BackgroundTransparency=.035;','easeCorner(ui.toast,4);ui.toast.BackgroundTransparency=.035;')
    # Keep numeric entry, held quote protections, confirm-off behavior,
    # and the actual lock check independent of how the controls are drawn.
    return top+marker+body

if __name__=='__main__':
    base=Path.home()/'ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Inventory I2/Authoring/CaseClicker.I2.client.luau'
    src=base.read_text()
    assert sha256(src.encode()).hexdigest()=='15c59495de6c09022e1d82f51211bda5476cf471772c00ab8170d36aad7d59e7'
    out=apply(src)
    Path(__file__).with_suffix('.luau').write_text(out)
    print(sha256(out.encode()).hexdigest(),len(out))
