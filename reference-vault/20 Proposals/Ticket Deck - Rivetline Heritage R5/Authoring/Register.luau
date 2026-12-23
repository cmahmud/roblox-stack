-- Industrial Register: local review only. No server calls, purchases, balance mutations, or saved items.
local names={"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate"}
local costs={25,75,150,350,750,1500,3500}
local paints={C("1E70EE"),C("17723F"),C("B52628"),C("E5A512"),C("161E28"),C("6225B3"),C("C84215")}
local inks={C("245A9F"),C("27643B"),C("9D3029"),C("73520C"),C("28201A"),C("633882"),C("8E3D12")}
local brights={C("86BCFF"),C("65E7A4"),C("FF9184"),C("FEE16A"),C("F6C46B"),C("D69CFF"),C("FFAA63")}
local materials={"Timber & pressed steel","Ribbed green enamel","Low-profile courier shell","Armored survey safe","Barrel-lid coffer","Ribbed violet enclosure","Stepped orange strongbox"}
local locks={"Central steel catch","Steel draw latch","Twin quarter-turn clamps","Offset square cam","Brass toggle latch","Quarter-turn brass lock","Twin brass clasps"}
local labels=names
local paper=C("FCF8EF");local night=C("0C1E29");local text=C("192939");local mid=C("465765")
local pool={{"Harbor Cap",1,35},{"Bayside Shades",2,55},{"Coral Headphones",3,80},{"Solar Crown",4,150},
    {"Frostband Visor",5,375},{"Brasswing Mantle",6,750},{"Signal Lantern",7,1250}}
local odds={{53,23,11,6,4,2,1},{40,29,14,7,5,3,2},{28,29,21,10,6,4,2},{20,20,24,17,9,6,4},
    {14,16,20,23,12,9,6},{11,13,17,21,16,13,9},{9,11,14,17,19,17,13}}
local left,right,center=Enum.TextXAlignment.Left,Enum.TextXAlignment.Right,Enum.TextXAlignment.Center
-- INDUSTRIAL_FALLBACK
-- INDUSTRIAL_ART
-- INDUSTRIAL_MOTION
local function readout(parent,n,value,x,y,w,h,px,color,font,direction)
	local l=label(parent,n,value,"body",px,color,direction or center)
	l.Font=font or Enum.Font.SourceSansSemibold
	box(l,x,y,math.max(1,w),math.max(1,h))
	l.TextScaled=true
	local k=Instance.new("UITextSizeConstraint");k.MinTextSize=10;k.MaxTextSize=px;k.Parent=l
	return l
end
local function edge(p,n,col,x,y,w,h,alpha)
	local l=frame(p,n,col,alpha or 0);box(l,x,y,w,h);return l
end
local function key(parent,n,value,x,y,w,h,bg,fg,fn,sz)
	local b=button(parent,n);box(b,x,y,w,h);b.BackgroundColor3=bg;b.BackgroundTransparency=0
	readout(b,"Caption",value,5,0,w-10,h,sz or 17,fg,Enum.Font.SourceSansBold)
	b.MouseEnter:Connect(function() tween(b,{BackgroundColor3=bg:Lerp(fg,.105)},.13) end)
	b.MouseLeave:Connect(function() tween(b,{BackgroundColor3=bg},.13) end)
	b.Activated:Connect(fn)
	return b
end
local function cross(p,n,x,y,bg,fg,fn)
	local b=key(p,n,"",x,y,48,48,bg,fg,fn)
	for _,a in {-45,45} do local k=edge(b,"CloseLine",fg,15,23,18,2);k.Rotation=a end
	return b
end
local layer=frame(root,"CaseStudio",ink,1);layer.Visible=false;scale(layer,0,0,1,1);layer.ZIndex=12
local panel=frame(layer,"CasePanel",paper,0);panel.Active=true
local state,index="Closed",1
local oddsOpen,showArt=false,false
local receipt=0
local animation=nil
local itemIndex=3
local lastArea=""
local latest,applyFrame
local start,renderStage,close,award,showReward
local audio=OpeningMotion.MakeAudio(sf,function() return not sf:GetAttribute("SoundEnabled") end)
sf:GetAttributeChangedSignal("SoundEnabled"):Connect(function() if not sf:GetAttribute("SoundEnabled") then audio:Stop() end end)
local function soundMotion(cue,pitch,gain)
	audio:Play(cue,pitch,gain)
end
local function halt()
	local old=animation;animation=nil
	if old then old:Cancel() end
	latest=nil;applyFrame=nil;audio:Stop()
end
local function event()
	sf:SetAttribute("CaseState",state);sf:SetAttribute("CaseView","Industrial Register");sf:SetAttribute("CaseTier",names[index])
	sf:SetAttribute("CaseOdds",oddsOpen);sf:SetAttribute("CaseReceipt",receipt)
	sf:SetAttribute("CasePhase",latest and latest.phase or "")
	sf:SetAttribute("CaseSampleAudioLoaded",audio:Loaded())
	sf:SetAttribute("MockOnly",true)
end
local function active(n)
	return surface.active and state==n
end
-- The register grows from the Cases key, not from the middle of the desktop.
-- Use the exact same integer-row plan for sizing and drawing, including after rotation.
local registerInks={C("0B54BA"),C("006D39"),C("BE1C36"),C("875700"),C("1D1620"),C("7720B2"),C("B23707")}
local function registerPlan(w,h)
	local factor=pref/100
	local footer=h<200 and 48 or 56
	local room=math.max(48,h-48-footer)
	local minimum=UIS.TouchEnabled and 48 or 36
	local wanted=math.max(minimum,math.floor(42*factor+.5))
	local wide=w>=504 and room>=144
	local stack=not wide and room>=84+2*minimum
	local reserve=stack and 84 or 0
	local count=math.clamp(math.floor((room-reserve)/minimum),1,#names)
	local step=math.min(wanted,math.floor((room-reserve)/count))
	local listHeight=step*count
	local hero=stack and math.min(math.floor(120*factor+.5),room-listHeight) or 0
	local listWidth=wide and math.floor(w*.475+.5) or w
	return listHeight+hero+48+footer,footer,listWidth,step,count,hero,wide
end
local function registerBounds(w,h,phone,landscape,mx,safeEnd)
	-- Leave the upper-right player list clear on compact views and preserve the
	-- native jump/thumbstick gutters. The very shortest layout keeps two rows.
	local y0=phone and (h<320 and 65 or 72) or 8
	local bottom=landscape and h<320 and h-4 or safeEnd
	if bottom-y0<144 then y0=math.max(4,bottom-144) end
	local width=math.min(w-mx*2,math.floor(580*pref/100+.5))
	local height,_,listWidth=registerPlan(width,bottom-y0)
	local x=math.floor((w-width)/2)
	local y=y0+math.floor((bottom-y0-height)/2)
	if not phone then
		local q=cells[2].button
		local anchor=deck.Position.X.Offset+q.Position.X.Offset+q.Size.X.Offset*.5
		x=math.clamp(math.floor(anchor-listWidth*.5),mx,w-width-mx)
		y=bottom-height
	end
	return x,math.max(0,y),width,height,phone
end
local function bounds()
	local w,h=math.floor(root.AbsoluteSize.X),math.floor(root.AbsoluteSize.Y)
	local phone=UIS.TouchEnabled or h<420 or w<650
	local landscape=phone and w>h
	local mx=landscape and (h>550 and 210 or 106) or 8
	if w-mx*2<252 then mx=math.max(6,math.floor((w-252)/2)) end
	local my=phone and (h>=320 and 56 or 6) or 8
	local safeEnd=phone and (landscape and h-6 or h-(w>=580 and 228 or 104)) or deck.Position.Y.Offset-9
	if safeEnd-my<216 then my=6 end
	local area=math.max(200,safeEnd-my)
	local f=pref/100
	local opening=state~="Select"
	if not opening then return registerBounds(w,h,phone,landscape,mx,safeEnd) end
	-- A tiny landscape keeps the close control below the native top player overlay.
	if landscape and h<320 and safeEnd>=232 then
		my=math.min(56,safeEnd-200);area=safeEnd-my
	end
	local height=math.min(area,math.floor(385*f))
	local width=math.min(w-mx*2,math.floor(895*f))
	local x=math.floor((w-width)/2)
	local y=math.floor((area-height)/2)+my
	return x,y,width,height,phone
end
local renderSelection
local function rebuild()
	panel:ClearAllChildren();applyFrame=nil
	local x,y,w,h,small=bounds()
	surface.narrow=small;deck.Visible=not small
	box(panel,x,y,w,h)
	if state=="Select" then renderSelection(w,h) else renderStage(w,h) end
	if latest and applyFrame then applyFrame(latest) end
	event()
end
local function selectRow(i)
	if not active("Select") then return end
	if index~=i then showArt=false end
	index=i;oddsOpen=false;soundMotion("catchA",.93+i*.04,.16)
	rebuild()
end
local function makeList(x,y,w,h)
	local f=Instance.new("ScrollingFrame");f.Name="CaseRows";f.BackgroundTransparency=1;f.BorderSizePixel=0
	f.ScrollingDirection=Enum.ScrollingDirection.Y;f.ScrollBarThickness=4;f.ScrollBarImageColor3=C("728592")
	f.AutomaticCanvasSize=Enum.AutomaticSize.None;f.Active=true
	f.Parent=panel;box(f,x,y,w,h);return f
end
-- Snap only after the native drag / momentum has settled. One pending timer
-- per list, never a frame loop. A new selection or reflow creates a fresh list.
local function snapList(rows,step,count,total,first)
	local limit=math.max(0,total-count)
	rows.CanvasSize=UDim2.fromOffset(0,total*step)
	rows.ScrollingEnabled=limit>0
	rows.ScrollBarThickness=limit>0 and 5 or 0
	rows.ScrollBarImageTransparency=0
	rows.ClipsDescendants=true
	if limit==0 then return end
	rows.ElasticBehavior=Enum.ElasticBehavior.Never
	local function place(n)
		rows.CanvasPosition=Vector2.new(0,math.clamp(n,0,limit)*step)
	end
	place(first)
	local down,queued,updated=nil,false,0
	local function settleList()
		if not rows.Parent then return end
		local idle=os.clock()-updated
		if idle<.15 then task.delay(.16-idle,settleList);return end
		queued=false
		if down and down.UserInputState~=Enum.UserInputState.End and down.UserInputState~=Enum.UserInputState.Cancel then return end
		local current=rows.CanvasPosition.Y
		local nearest=math.clamp(math.floor(current/step+.5),0,limit)
		if math.abs(current-nearest*step)>.01 then place(nearest) end
	end
	local function moved()
		updated=os.clock()
		if not queued then queued=true;task.delay(.16,settleList) end
	end
	rows.InputBegan:Connect(function(input) if typ(input) then down=input end end)
	rows.InputEnded:Connect(function(input) if input==down then down=nil;moved() end end)
	rows:GetPropertyChangedSignal("CanvasPosition"):Connect(moved)
end
local function displayOdds(x,y,w,h)
	local count=math.clamp(math.floor(h/36),1,#pool)
	local lh=math.min(54,math.floor(h/count))
	local top=math.floor((h-lh*count)*.5)
	local f=makeList(x,y+top,w,lh*count)
	for i,def in ipairs(pool) do
		local slot=edge(f,"OddsLine",paper,0,lh*(i-1),w-5,lh)
		local artwork=frame(slot,"Thumbnail",ink,1);local k=lh-2;box(artwork,6,1,k,k);itemView(artwork,i)
		readout(slot,"Item",def[1],k+16,0,w-k-90,lh,19,text,nil,left)
		readout(slot,"Percent",tostring(odds[index][i]).."%",w-66,0,52,lh,20,registerInks[def[2]],Enum.Font.SourceSansBold,right)
		if i<#pool then edge(slot,"RowSeam",C("D3D1C8"),k+16,lh-1,w-k-30,1,.3) end
	end
	snapList(f,lh,count,#pool,0)
end
local function rowsAt(x,y,w,step,count)
	local rows=makeList(x,y,w,step*count)
	local rw=w-(count<#names and 7 or 0)
	local iw=math.min(math.floor((step-5)*64/52),rw<250 and 47 or 56)
	local leftEdge=iw+14
	local priceWidth=rw<250 and 54 or 61
	local nameWidth=rw-leftEdge-priceWidth-14
	local nameSize=math.clamp(math.floor(26*pref/100+.5),22,math.max(22,math.min(30,math.floor(nameWidth/4.65))))
	for i,name in ipairs(names) do
		local selectedRow=i==index
		local col=registerInks[i]
		local row=button(rows,name);box(row,0,(i-1)*step,rw,step)
		local rest=selectedRow and paper:Lerp(col,.085) or paper
		row.BackgroundColor3=rest;row.BackgroundTransparency=0
		local glow=frame(row,"CaseIcon",ink,1)
		box(glow,8,2,iw,step-4);catalogIcon(glow,i)
		readout(row,"Tier",name.." Case",leftEdge,0,nameWidth,step-1,nameSize,col,Enum.Font.Antique,left)
		readout(row,"MockPrice","("..comma(costs[i])..")",rw-priceWidth-10,0,priceWidth,step,rw<250 and 17 or 19,selectedRow and col or mid,Enum.Font.SourceSansSemibold,right)
		if i<#names then edge(row,"RowSeam",C("D3D1C8"),leftEdge,step-1,rw-leftEdge-10,1,.25) end
		if selectedRow then edge(row,"Selection",col,0,0,4,step) end
		row.MouseEnter:Connect(function() tween(row,{BackgroundColor3=paper:Lerp(col,selectedRow and .11 or .04)},.09) end)
		row.MouseLeave:Connect(function() tween(row,{BackgroundColor3=rest},.13) end)
		row.Activated:Connect(function() selectRow(i) end)
	end
	local first=index-1-math.floor((count-1)/2)
	snapList(rows,step,count,#names,first)
end
local function exhibit(x,y,w,h,wide)
	local well=edge(panel,"Exhibit",C("0E2231"),x,y,w,h,.05)
	local art=frame(well,"SelectedCaseArt",ink,1)
	local title=names[index].." Case"
	if wide then
		-- The short side-by-side view trades secondary copy, never the model.
		local caption=h>=292 and 48 or h>=213 and 28 or 0
		box(art,3,46,w-6,h-46-caption)
		readout(well,"SelectedCaseName",title,12,0,w-60,47,math.floor(30*pref/100+.5),brights[index],Enum.Font.Antique,left)
		if caption==48 then readout(well,"SelectedCaseMaterial",materials[index],8,h-48,w-16,21,17,white) end
		if caption>0 then readout(well,"SelectedCaseLock",locks[index],8,h-26,w-16,20,16,subtle) end
	else
		local aw=math.floor(w*.46)
		local top=math.max(0,math.floor((h-70)/2))
		box(art,2,0,aw-4,h)
		readout(well,"SelectedCaseName",title,aw,top,w-aw-8,28,25,brights[index],Enum.Font.Antique,left)
		if h>=72 then readout(well,"SelectedCaseMaterial",materials[index],aw,top+30,w-aw-8,20,16,white,nil,left) end
		readout(well,"SelectedCaseLock",locks[index],aw,h>=72 and top+50 or top+28,w-aw-8,19,15,subtle,nil,left)
	end
	mountCase(art,index,false,true,function() return active("Select") end)
end
-- On the list-only or odds page a 3D host may have been destroyed while
-- a cold build was in flight. Complete that request without a buried viewport.
local function awaitingModel(i)
	return RS:IsStudio() and script and script:FindFirstChild("IndustrialMesh"..i)
		and not rejects[i] and not (caseGeometry and caseGeometry.index==i)
end
local function prepareWithoutView(i)
	if not RS:IsStudio() or not script then return end
	local function ready()
		if active("Select") and index==i then
			local authored=caseGeometry and caseGeometry.index==i
			sf:SetAttribute("CaseModelSource",authored and "Authoring mesh ready" or "Native geometry fallback")
		end
	end
	mounts[i]=nil
	if awaitingModel(i) then
		sf:SetAttribute("CaseModelSource","Authored preview loading")
		mounts[i]=ready
	else ready() end
	scheduleMesh(i)
end
-- Closing a drawer may defer Destroying signals. Register only one listener
-- for the lifetime of the HUD and find the current drawer at notification time.
local function syncDecision()
	if not active("Select") then return end
	local drawer=panel:FindFirstChild("SelectedCase")
	if not drawer then return end
	local open=drawer:FindFirstChild("PreviewOpen")
	local amount=drawer:FindFirstChild("MockBalance",true)
	if not open or not amount then return end
	local ready=not awaitingModel(index)
	local valid=balance>=costs[index]
	local canOpen=ready and valid
	open.Active=canOpen;open.Selectable=canOpen
	open.BackgroundColor3=canOpen and green or C("CFD6D6")
	local price=comma(costs[index])
	local caption=open:FindFirstChild("Caption")
	caption.Text=not valid and ("Need "..comma(costs[index]-balance).." more Case-Bux")
		or not ready and "Preparing preview…"
		or ("Open for "..price.." Case-Bux")
	amount.Text=amount.Parent==drawer and (compact(balance).." Case-Bux") or ("Mock balance: "..compact(balance))
end
sf:GetAttributeChangedSignal("Balance"):Connect(syncDecision)
sf:GetAttributeChangedSignal("CaseModelSource"):Connect(syncDecision)
local function drawDecision(w,h,fh,wide,listW)
	local drawer=edge(panel,"SelectedCase",C("EDF0E9"),0,h-fh,w,fh)
	local by=(fh-48)/2
	local pad=fh==48 and 0 or 4
	local oddsW=wide and 76 or math.clamp(math.floor(w*.21),56,82)
	local ox=wide and listW-oddsW-pad or w-pad-oddsW
	local ax=wide and listW+pad or pad
	local aw=wide and w-ax-pad or ox-4-ax
	local open=button(drawer,"PreviewOpen")
	box(open,ax,by,aw,48);open.BackgroundTransparency=0
	local cap=readout(open,"Caption","",5,0,aw-10,48,wide and 20 or 18,C("0B3023"),Enum.Font.SourceSansBold)
	open.MouseEnter:Connect(function() if open.Active then tween(open,{BackgroundColor3=C("59E59F")},.09) end end)
	open.MouseLeave:Connect(function() if open.Active then tween(open,{BackgroundColor3=green},.12) end end)
	open.Activated:Connect(function()
		if active("Select") and open.Active and not awaitingModel(index) and balance>=costs[index] then start() end
	end)
	if wide then
		readout(drawer,"MockBalance","",10,by+2,ox-16,24,19,C("145339"),Enum.Font.SourceSansBold,left)
		readout(drawer,"Scope",oddsOpen and "Scripted preview" or "Mock only • No charge",10,by+25,ox-16,19,14,mid,nil,left)
	else
		box(cap,4,0,aw-8,25)
		readout(open,"MockBalance","",4,25,aw-8,20,15,C("114632"))
	end
	syncDecision()
	key(drawer,"Odds",oddsOpen and "Cases" or "Odds",ox,by,oddsW,48,C("D8E3DF"),text,function()
		if active("Select") then oddsOpen=not oddsOpen;rebuild();soundMotion("catchA",.85,.15) end
	end,17)
end
renderSelection=function(w,h)
	panel.BackgroundColor3=paper;panel.BackgroundTransparency=.045
	local _,fh,listW,step,count,hero,wide=registerPlan(w,h)
	local body=h-48-fh
	local stack=hero>0
	local tabbed=not wide and not stack
	local dark=wide and not oddsOpen
	sf:SetAttribute("CaseLayout",wide and "Side by side" or stack and "Stacked" or "Tabbed")
	local title=oddsOpen and (names[index].." odds") or "Cases"
	local headingW=oddsOpen and (w>=418 and w-267 or w-66) or tabbed and w-150 or listW-(wide and 105 or 153)
	readout(panel,"Heading",title,10,0,headingW,47,29,text,Enum.Font.Antique,left)
	if not oddsOpen and not tabbed then
		local rx=listW-(wide and 95 or 143)
		readout(panel,"CaseUnits","Case-Bux",rx,0,85,48,16,mid,Enum.Font.SourceSansSemibold,right)
	elseif oddsOpen then
		if w>=418 then
			readout(panel,"Disclaimer","Sample odds only • Scripted draw",w-257,0,198,48,15,mid,nil,right)
		else
			readout(panel,"Disclaimer","Sample odds only • Scripted draw",10,28,w-66,18,14,mid,nil,left)
			box(panel:FindFirstChild("Heading"),10,0,w-66,28)
		end
	end
	edge(panel,"HeaderSeam",C("B6B0A2"),0,47,dark and listW or w,1,.33)
	if tabbed and not oddsOpen then
		key(panel,"ShowCasePreview",showArt and "Back to list" or "Preview",w-137,0,87,48,paper,registerInks[index],function()
			if active("Select") then showArt=not showArt;rebuild() end
		end,17)
	end
	if oddsOpen then
		prepareWithoutView(index)
		displayOdds(0,48,w,body)
	elseif wide then
		rowsAt(0,48,listW,step,count)
		exhibit(listW,0,w-listW,48+body,true)
	elseif stack then
		exhibit(0,48,w,hero,false)
		rowsAt(0,48+hero,w,step,count)
	elseif showArt then
		exhibit(0,48,w,body,false)
	else
		rowsAt(0,48,w,step,count)
		prepareWithoutView(index)
	end
	cross(panel,"CloseCases",w-48,0,dark and C("182E3A") or paper,dark and white or text,close)
	drawDecision(w,h,fh,wide,listW)
end
-- INDUSTRIAL_STAGE
award=function(disposition,k,source,quoted)
	-- One local acknowledgment per presentation. There is no wallet, inventory,
	-- server or purchase operation. Never use animation completion as a second grant.
	local sale=disposition=="Quicksold"
	if not active(sale and "Confirm" or "Reward") or source~=resultVersion then return end
	if receipt~=k or stampReceipt==k or itemIndex~=ticket[winner] or pool[itemIndex][3]~=quoted then return end
	stampReceipt=k
	local nextState=sale and "Sold" or "Kept"
	state=nextState
	halt()
	sf:SetAttribute("MockDisposition",disposition.." #"..k)
	sf:SetAttribute("MockPayout",sale and quoted or 0)
	soundMotion(sale and "sold" or "kept",1,sale and .43 or .32)
	event();showReward(true)
	task.delay(sale and 1.20 or .70,function()
		if not active(nextState) or receipt~=k or stampReceipt~=k then return end
		state="Select";oddsOpen=false;rebuild()
	end)
end
start=function()
	if not active("Select") then return end
	-- A hidden poster cannot update its source label. Check the actual slot
	-- when returning from Odds or rotating into the short landscape layout.
	if RS:IsStudio() and script and script:FindFirstChild("IndustrialMesh"..index)
		and not rejects[index] and not (caseGeometry and caseGeometry.index==index) then
		if not panel:FindFirstChild("PreviewPoster",true) then
			oddsOpen=false;showArt=true;rebuild()
		end
		return
	end
	-- One scripted fixture for each tier; no random roll or change to balance.
	halt();receipt+=1;itemIndex=index;ticket[winner]=itemIndex
	sf:SetAttribute("MockPayout",0);sf:SetAttribute("CaseCompletion","")
	oddsOpen=false;state="Opening"
	sf:SetAttribute("MockOutcome",pool[itemIndex][1]);sf:SetAttribute("MockDisposition","")
	rebuild()
	local id=receipt
	local reduceQueued=false
	animation=OpeningMotion.Begin({tier=index,reduced=reduced(),ticks=winner-6,callbacks={
		frame=function(f)
			if not active("Opening") or receipt~=id then return end
			latest=f
			if sf:GetAttribute("CasePhase")~=f.phase then sf:SetAttribute("CasePhase",f.phase) end
			if applyFrame then applyFrame(f) end
			if not f.reduced and reduced() and not reduceQueued then reduceQueued=true;task.defer(function()
				if active("Opening") and receipt==id and animation then animation:Reduce() end
			end) end
		end,
		sound=soundMotion,
		hush=function() audio:Stop() end,
		complete=function(why)
			if not active("Opening") or receipt~=id then return end
			animation=nil;state="Reward";sf:SetAttribute("CaseCompletion",why)
			applyFrame=nil;event();showReward()
		end
	}})
end
close=function()
	if not surface.active then return end
	if selected==2 then change(2) else surface.hide() end
end
surface.back=function()
	if state=="Confirm" then state="Reward";event();showReward()
	elseif oddsOpen then oddsOpen=false;rebuild()
	elseif state=="Select" and showArt then showArt=false;rebuild()
	else close() end
end
surface.hide=function()
	halt();state="Closed";oddsOpen=false;showArt=false;surface.active=false;surface.narrow=false
	layer.Visible=false;panel:ClearAllChildren();forgetMesh();lastArea="";event();layout()
end
surface.show=function()
	state="Select";surface.active=true;oddsOpen=false;showArt=false;layer.Visible=true
	lastArea=tostring(root.AbsoluteSize)..":"..pref..":"..deck.Position.Y.Offset
	rebuild()
end
surface.reflow=function()
	local k=tostring(root.AbsoluteSize)..":"..pref..":"..deck.Position.Y.Offset
	if k~=lastArea then lastArea=k;rebuild() end
end
event()

