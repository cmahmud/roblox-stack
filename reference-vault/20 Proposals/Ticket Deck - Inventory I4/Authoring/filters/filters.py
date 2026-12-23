"""Compose the Inventory I4 filter, summary, scroll and safe-area changes on I3."""
def apply(s):
    def once(old, new):
        nonlocal s
        assert s.count(old) == 1, (old[:80], s.count(old))
        s = s.replace(old, new, 1)

    def section(start, end, new):
        nonlocal s
        assert s.count(start)==1, start
        i=s.index(start)
        j=s.index(end,i+len(start))
        s=s[:i]+new+s[j:]

    # UI and model share a single order for selections and diagnostic labels.
    once('local function matches(row, filter)\n', '''-- Inventory I4. A set of rarities is a union. Each item property further
-- narrows it; changing lock state replaces the mutually exclusive choice.
InventoryModel.filters=table.freeze({"Equipped","Locked","Unlocked","Duplicates",1,2,3,4,5,6,7,8})
function InventoryModel.toggleFilter(set,key)
    if key=="All" then table.clear(set);return end
    if not table.find(InventoryModel.filters,key) then return end
    if key=="Locked" then set.Unlocked=nil elseif key=="Unlocked" then set.Locked=nil end
    set[key]=not set[key] or nil
end

function InventoryModel.describeFilters(set)
    local out,first={},nil
    for _,key in ipairs(InventoryModel.filters) do
        if set[key] then
            first=first or key
            out[#out+1]=tostring(key)
        end
    end
    return #out==0 and "All" or table.concat(out,"+"),#out,first
end

local function matches(row, filter, byRarity)
    if type(filter)=="table" then
        return (not byRarity or filter[row.rarity])
            and (not filter.Equipped or row.equipped)
            and (not filter.Duplicates or row.quantity>1)
            and (not filter.Locked or row.locked)
            and (not filter.Unlocked or not row.locked)
    end
''')
    once('''    for _,row in pairs(self.rows) do
        if matches(row,filter) then''','''    local byRarity=false
    if type(filter)=="table" then
        for i=1,8 do
            if filter[i] then byRarity=true;break end
        end
    end
    for _,row in pairs(self.rows) do
        if matches(row,filter,byRarity) then''')
    once('function InventoryModel:clear()\n','''-- Count copies, including protected stacks. Sale eligibility is computed
-- independently by quote(); a selection must not be presented as a payout.
function InventoryModel:selectionTotals()
    local quantity,total,stacks,sellable,payout=0,0,0,0,0
    for id in pairs(self.picked) do
        local row=self.rows[id]
        if row then
            stacks+=1
            quantity+=row.quantity
            total+=row.quantity*row.value
            if not row.locked then
                sellable+=row.quantity
                payout+=row.quantity*row.value
            end
        end
    end
    return quantity,total,stacks,sellable,payout
end
function InventoryModel:clear()
''')
    once('''	local filters={"All","Equipped","Locked","Unlocked","Duplicates",1,2,3,4,5,6,7,8}
	local query,sortBy,filter="","Recent","All"''','''	local filters=InventoryModel.filters
	local query,sortBy,filter="","Recent",{}''')
    once('''		tag("Visible",#vis);tag("Selected",data.selected or 0);tag("Picked",#data:picks())
		tag("Sort",sortBy);tag("Filter",tostring(filter))''','''		local pickedQty,pickedRAP,pickedCount=data:selectionTotals()
		local key,countFilters=InventoryModel.describeFilters(filter)
		tag("Visible",#vis);tag("Selected",data.selected or 0);tag("Picked",pickedCount)
		tag("PickedQuantity",pickedQty);tag("PickedRAP",pickedRAP)
		tag("Sort",sortBy);tag("Filter",key);tag("FilterCount",countFilters)''')
    once('''		ui.shade:ClearAllChildren();ui.shade.Visible=false''','''		ui.syncFilters=nil
		ui.shade:ClearAllChildren();ui.shade.Visible=false''')
    once('''		dropPopup();filter=v;resetSelection();paint(true);sound("filter")''','''		InventoryModel.toggleFilter(filter,v)
		resetSelection();paint(true);sound("filter")''')
    # Reuse the upper RAP slot only when there isn't room beside 4 touch targets.
    once('''		p:ClearAllChildren()
		if multi then
			local ids=data:picks()''','''		p:ClearAllChildren()
		if ui.narrowSummary then ui.narrowSummary:Destroy();ui.narrowSummary=nil end
		ui.rap.Visible=true
		if multi then
			local ids=data:picks()''')
    section('''			local narrow=w<395
			local all=''','''				b.Active=enabled;b.Selectable=enabled''',r'''			local copies,rap,_,saleCount,salePayout=data:selectionTotals()
			local all=(#ids==#vis and #vis>0)
			local wide=w>=690
			local summaryW=wide and math.floor(w*.32) or w>=310 and math.min(150,w-202) or 0
			local space=w-summaryW
			local text=compact(copies).." selected"..(wide and "   ·   " or "\n")..compact(rap).." RAP"
			if summaryW>0 then
				line(p,"BulkSummary",text,2,0,summaryW-7,h,wide and 19 or 16,primary,bold,wide and left or center)
			else
				-- Narrowest phones: use the total's footprint during selection
				-- rather than reducing the gallery or clipping a touch target.
				local slot=ui.rap
				slot.Visible=false
				ui.narrowSummary=line(ui.sheet,"BulkSummary","×"..compact(copies).."\n"..compact(rap).." RAP",
					slot.Position.X.Offset,0,slot.Size.X.Offset,ui.top,15,primary)
			end
			local narrow=space<400
			local sale=narrow and ("Sell "..compact(saleCount)) or ("Sell "..compact(saleCount).."   ·   "..compact(salePayout))
			local cuts={0,.225,.467,.79,1}
			if space<260 then cuts={0,49.1/space,98.1/space,1-49/space,1} end
			local function segment(n,title,i,col,fn,enabled)
				local l,r=math.floor(space*cuts[i]),math.floor(space*cuts[i+1])
				local b=hit(p,n,title,summaryW+l,0,r-l-(r-l>48 and 1 or 0),h,enabled and col or ice,fn,18,enabled and black or C("4D5F75"))
''')
    once('segment("BulkSell",eligible.quantity==0','segment("BulkSell",saleCount==0')
    once('end,eligible.quantity>0)','end,saleCount>0)')
    once('''		resetSelection();paint(false)
		if not ok then''','''		resetSelection();paint(false,ok and q.ids or nil)
		if not ok then''')
    once('''	paint=function(toTop)
		local old=ui.list.CanvasPosition.Y''','''	-- Keep a surviving neighbor at the same distance from the viewport top.
	-- Ignore a partially sold stack: Quantity/RAP sorts may relocate it.
	local function restoreTop(previous,offset,skip)
		if offset<=0 or #previous==0 or ui.maxScroll==0 then return 0 end
		local columns,pitch=ui.cols,ui.pitch
		local focus=math.ceil(offset/pitch)
		if focus*pitch+ui.side>offset+ui.gridH then focus=math.floor((offset+ui.side*.5)/pitch) end
		local mid=math.min(#previous,focus*columns+math.floor(columns*.5)+1)
		local ignored
		if skip and #skip>0 then
			ignored={}
			for _,id in ipairs(skip) do ignored[id]=true end
		end
		local function offsetAt(i)
			local row=previous[i]
			if not row or ignored and ignored[row.id] then return end
			local nextIndex=ui.index[row.id]
			if not nextIndex then return end
			local shift=math.floor((nextIndex-1)/columns)-math.floor((i-1)/columns)
			return offset+shift*pitch
		end
		-- A shifted right-hand stack must not anchor to the first item
		-- of the next row while its left-hand neighbor is still visible.
		local first=math.floor((mid-1)/columns)*columns+1
		local last=math.min(first+columns-1,#previous)
		for radius=0,math.max(mid-first,last-mid) do
			local y=mid-radius>=first and offsetAt(mid-radius) or mid+radius<=last and offsetAt(mid+radius)
			if y then return math.clamp(y,0,ui.maxScroll) end
		end
		for i=first-1,1,-1 do
			local y=offsetAt(i)
			if y then return math.clamp(y,0,ui.maxScroll) end
		end
		for i=last+1,#previous do
			local y=offsetAt(i)
			if y then return math.clamp(y,0,ui.maxScroll) end
		end
		return math.min(offset,ui.maxScroll)
	end
	paint=function(toTop,moved)
		local old,previous=ui.list.CanvasPosition.Y,vis''')
    once('''		ui.list.CanvasPosition=Vector2.new(0,toTop and 0 or math.clamp(old,0,ui.maxScroll))''','''		local top=toTop and 0 or restoreTop(previous,old,moved)
		if ui.list.CanvasPosition.Y~=top then ui.list.CanvasPosition=Vector2.new(0,top) end''')
    once('''		ui.emptyText.Text=count>0 and "No matches" or "Inventory empty"
		ui.reset.Visible=count>0''','''		local _,countFilters,firstFilter=InventoryModel.describeFilters(filter)
		local searching=#query>0
		ui.emptyText.Text=count>0 and "No matches" or "Inventory empty"
		ui.emptyHint.Text=count==0 and "Accessories from cases will appear here."
			or searching and countFilters>0 and "Try another name or fewer filters."
			or searching and "Try a shorter name."
			or "Try a different combination of filters."
		ui.reset.Caption.Text=searching and countFilters>0 and "Clear search & filters" or searching and "Clear search" or "Clear filters"
		ui.reset.Visible=count>0
		local ey=math.floor((ui.gridH-(count>0 and 98 or 46))/2)
		box(ui.emptyText,0,ey,ui.gridW,25)
		box(ui.emptyHint,3,ey+25,ui.gridW-6,20)
		box(ui.reset,math.floor((ui.gridW-186)/2),ey+50,186,48)''')
    section('''		ui.filter.Caption.Text=filter=="All"''','''		footer();report()''','''		local solo=countFilters==1 and firstFilter
		local dark=solo==8
		local label=countFilters==0 and "Filter" or countFilters>1 and ("Filters "..countFilters)
			or (type(solo)=="number" and ownNames[solo] or solo)
		if (ui.headerW or ui.w)<330 and solo then
			local short={Duplicates="Dupes",Equipped="Worn",Unlocked="Open",[8]="Unobt.",[5]="Legend.",[2]="Uncom."}
			label=short[solo] or label
		end
		ui.filter.Caption.Text=label
		ui.filter.Caption.TextColor3=dark and snow or black
		ui.filterFace.BackgroundColor3=type(solo)=="number" and stock[solo] or countFilters==0 and ice or blue
		for _,part in ipairs(ui.sliders) do part.BackgroundColor3=dark and snow or mono end
		if ui.syncFilters then ui.syncFilters() end
''')
    section('''	showList=function(kind,quiet)
''','''	doneSale=function(q)''','''	-- Reusable live picker. Updating a choice never destroys the menu, so
	-- touch scrolling, gamepad focus and the user's place in the list survive.
	local function menuChoice(parent,name,title,x,y,w,h,swatch,onTap)
		local key,face=hit(parent,name,title,x,y,w,h,washBlue,onTap,17,mono,1,"menu")
		local indent=swatch and (w<130 and 22 or 28) or 9
		local cy=math.floor(h/2)
		local caption=key.Caption
		caption.TextXAlignment=left
		if swatch then
			local size=w<130 and 11 or 14
			local chip=edge(key,"Swatch",swatch,indent-size-5,cy-math.floor(size/2),size,size)
			easeCorner(chip,3);rim(chip,black,.76);chip.ZIndex=3
			local shine=edge(chip,"Fold",snow,1,1,size-2,math.floor(size*.35),.57)
			easeCorner(shine,2)
		end
		local check=edge(key,"Current",primary,w-23,cy-9,18,18,1)
		check.ZIndex=3;mark(check,9,9,primary)
		local current
		return function(value)
			local active=value==true
			if active==current then return end
			current=active;check.Visible=active
			face.BackgroundTransparency=active and 0 or 1
			caption.TextColor3=active and C("153F89") or mono
			caption.Font=active and bold or body
			box(caption,indent,0,w-indent-(active and 22 or 6),h)
		end
	end
	showList=function(kind,quiet)
		local byStock=kind=="Filter"
		local width=math.min((ui.headerW or ui.w)-16,byStock and 464 or 310)
		local broad=byStock and width>=412
		local pitch=ui.touch and 48 or math.clamp(math.round(33*pref/100),30,39)
		local heading=ui.touch and 48 or 38
		local n=byStock and (broad and 4 or 6) or 3
		local group=byStock and 22 or 0
		local canvasH=n*pitch+group*(broad and 1 or 2)
		local height=math.min(ui.h-12,heading+canvasH+6)
		local panel=mask(kind,width,height)
		local title
		if byStock then
			local endW=width<290 and 53 or 69
			title=line(panel,"Title","",11,0,width-2*endW-22,heading,20,mono,bold,left)
			hit(panel,"FilterAll","Clear",width-2*endW-6,0,endW,heading,ice,function() chooseFilter("All") end,17,primary,1,"menu")
			hit(panel,"DismissList","Done",width-endW-5,0,endW,heading,washBlue,dismiss,17,primary,0,"filter")
		else
			line(panel,"Title","Sort by",13,0,width-heading-18,heading,21,mono,bold,left)
			local close=hit(panel,"DismissList","",width-heading-2,0,heading,heading,ice,dismiss,17,black,1,"menu")
			for _,a in {-45,45} do
				local arm=edge(close,"Cross",mono,math.floor(heading/2)-8,math.floor(heading/2)-1,16,2)
				arm.Rotation=a;arm.ZIndex=3
			end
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
		if byStock then
			local x,y=broad and split+10 or 0,broad and 0 or 2*pitch+group
			line(scrolling,"Status","Status · match all",9,0,(broad and split or ww)-12,group,15,C("455E82"),bold,left)
			line(scrolling,"Rarity","Rarity · match any",x+9,y,ww-x-12,group,15,C("455E82"),bold,left)
			if broad then edge(scrolling,"Rule",strokeColor,split+4,7,1,canvasH-14,.76)
			else edge(scrolling,"Rule",strokeColor,129,y+math.floor(group/2),ww-138,1,.76) end
		else
			edge(scrolling,"Rule",strokeColor,math.floor(ww/2),6,1,canvasH-12,.79)
		end
		local options={}
		for i,v in ipairs(byStock and filters or order) do
			local rarity=type(v)=="number"
			local name=byStock and (rarity and ownNames[v] or v) or headings[v]
			local l,y,r=0,0,ww
			if rarity then
				local sx=broad and split+10 or 0
				local half=math.floor((ww-sx)/2)
				local col=broad and math.floor((v-1)/4) or (v-1)%2
				l=sx+col*half;r=l+half
				y=broad and ((v-1)%4)*pitch+group or (2+math.floor((v-1)/2))*pitch+group*2
			elseif broad then
				y=(i-1)*pitch+group;r=split
			else
				local col=(i-1)%2
				l=math.floor(ww*col/2);r=math.floor(ww*(col+1)/2)
				y=math.floor((i-1)/2)*pitch+group
			end
			local update=menuChoice(scrolling,kind..v,name,l,y,r-l,pitch,rarity and stock[v] or nil,
				function() if byStock then chooseFilter(v) else chooseSort(v) end end)
			if byStock then options[v]=update else update(sortBy==v) end
		end
		if byStock then
			ui.syncFilters=function()
				title.Text=width<290 and (#vis..(#vis==1 and " match" or " matches")) or ("Filters · "..#vis..(#vis==1 and " match" or " matches"))
				for key,update in pairs(options) do update(filter[key]) end
			end
			ui.syncFilters()
		end
		if not quiet then sound("tick") end
	end
''')
    section('''		local ey=math.floor((ui.gridH-79)/2)''','''		ui.shade=button(backdrop,"Scrim")''','''		ui.emptyText=line(empty,"Message","",0,0,ui.gridW,25,22,mono)
		ui.emptyHint=line(empty,"Hint","",3,25,ui.gridW-6,20,16,C("405675"),body)
		ui.reset=hit(empty,"ResetSearch","",math.floor((ui.gridW-186)/2),50,186,48,washBlue,function()
			if pop then return end
			table.clear(filter);query="";ui.search.Text="";resetSelection();paint(true);sound()
		end,18,primary,0,"filter")
''')
    once('msgSerial+=1;query="";filter="All";sortBy="Recent";area=""','msgSerial+=1;query="";table.clear(filter);sortBy="Recent";area=""')
    # Use the real wallet edge, and reserve the *bottom* native control
    # zone on tablets rather than shrinking every row to a narrow column.
    section('''		local sides=land and (H>550 and 210 or 105) or 6''','''		if stop-top<210 then''','''		local tallLand=land and H>550
		local sides=land and not tallLand and 105 or 6
		sides=math.max(2,math.min(sides,math.floor((W-264)/2)))
		local top=math.max(inv.walletBottom or 0,touch and (land and not tallLand and 22 or 68) or 76)
		local stop=not hideDock and deck.Position.Y.Offset-9 or ((land and not tallLand or not touch) and H-6 or H-(W>=580 and 214 or 108))
''')
    once('''		local preferred=math.round((touch and 91 or 98)*factor*density)''','''		local preferred=math.round((land and not tallLand and 87 or touch and 91 or 98)*factor*density)''')
    once('''		local maxRows=touch and (land and 3 or 5) or 4''','''		local maxRows=touch and (land and (tallLand and 4 or 3) or 5) or 4''')
    # Keep high-reaching headers and dialogs clear of the single-player
    # native list observed in I3 (up to 170px wide by 68px in the safe area).
    once('''		local x,y=math.floor((ui.w-width)/2),math.floor((ui.h-height)/2)''','''		local safe=(ui.headerW and width<=ui.headerW) and ui.headerW or ui.w
		local x,y=math.floor((safe-width)/2),math.floor((ui.h-height)/2)''')
    once('''		local w,h=ui.w,ui.top
		local closeW=48''','''		local w,h=ui.headerW or ui.w,ui.top
		local closeW=48''')
    once('''		if cols==10 then side=math.min(side,math.max(84,preferred)) end''','''		if touch then side=math.min(usable,available,math.max(floorSize,side)) end
		if cols==10 then side=math.min(side,math.max(84,preferred)) end''')
    once('''		return {touch=touch,hideDock=hideDock,cols=cols''','''		local headerW
		if touch and y<68 then
			local corner=math.min(174,math.ceil(W*.24))
			headerW=math.min(ww,math.max(247,W-corner-x-rim))
		end
		return {headerW=headerW,touch=touch,hideDock=hideDock,cols=cols''')
    once('''			if not inv.active or pop or search~=ui.search then return end
			query=search.Text''','''			if not inv.active or pop or search~=ui.search or query==search.Text then return end
			query=search.Text''')
    once('local floorSize=touch and 81 or 84', 'local floorSize=touch and 82 or 84')
    once('W<430 and inner>=331 and factor<=1','W<430 and inner>=4*floorSize+3*gap and factor<=1')
    once('W<=370 and inner>=249','W<=370 and inner>=3*floorSize+2*gap')
    return s

