-- Industrial Register: local review only. No server calls, purchases, balance mutations, or saved items.
local names={"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate"}
local costs={25,75,150,350,750,1500,3500}
local paints={C("1E70EE"),C("17723F"),C("B52628"),C("E5A512"),C("161E28"),C("6225B3"),C("C84215")}
local inks={C("245A9F"),C("27643B"),C("9D3029"),C("73520C"),C("28201A"),C("633882"),C("8E3D12")}
local brights={C("86BCFF"),C("65E7A4"),C("FF9184"),C("FEE16A"),C("F6C46B"),C("D69CFF"),C("FFAA63")}
local materials={"Timber & pressed steel","Ribbed green enamel","Low-profile courier shell","Armored survey safe","Barrel-lid coffer","Ribbed violet enclosure","Stepped orange strongbox"}
local locks={"Central steel catch","Steel draw latch","Twin quarter-turn clamps","Offset square cam","Brass toggle latch","Quarter-turn brass lock","Twin brass clasps"}
local labels={"Common","Uncommon","Rare","Epic"}
local paper=C("FCF8EF");local night=C("0C1E29");local text=C("192939");local mid=C("465765")
local pool={{"Harbor Cap",1,35},{"Bayside Shades",2,55},{"Coral Headphones",3,80},{"Solar Crown",4,150}}
local odds={{65,24,9,2},{55,28,13,4},{45,31,17,7},{39,29,22,10},{32,29,25,14},{25,26,29,20},{15,25,34,26}}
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
	local height=math.min(area,math.floor((opening and 385 or 546)*f))
	local width=math.min(w-mx*2,math.floor((opening and 895 or 725)*f))
	local x=math.floor((w-width)/2)
	if not phone and not opening then
		local q=cells[2].button
		x=math.clamp(math.floor(deck.Position.X.Offset+q.Position.X.Offset+q.Size.X.Offset/2-width/2),mx,w-width-mx)
	end
	local y=math.floor((area-height)/2)+my
	if not phone and not opening then y=safeEnd-height end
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
local function displayOdds(x,y,w,h)
	local f=makeList(x,y,w,h);local lh=math.max(43,math.floor((h-30)/4))
	for i,def in ipairs(pool) do
		local slot=edge(f,"OddsLine",paper,6,lh*(i-1),w-12,lh,.2)
		local artwork=frame(slot,"Thumbnail",ink,1);local k=math.min(52,lh);box(artwork,0,(lh-k)/2,k,k);itemView(artwork,i)
		readout(slot,"Item",def[1],k+5,0,w-k-79,lh,18,text,nil,left)
		readout(slot,"Percent",tostring(odds[index][i]).."%",w-64,0,49,lh,19,inks[def[2]],Enum.Font.SourceSansBold,right)
	end
	readout(f,"Disclaimer","Sample odds only. The reveal is scripted.",8,lh*4,w-16,29,14,mid)
	f.CanvasSize=UDim2.fromOffset(0,lh*4+32)
end
local function rowsAt(x,y,w,h)
	local rows=makeList(x,y,w,h)
	local rh=math.max(UIS.TouchEnabled and 48 or 42,math.floor(h/7))
	rows.CanvasSize=UDim2.fromOffset(0,7*rh)
	for i,name in ipairs(names) do
		local selectedRow=i==index
		local row=button(rows,name)
		box(row,0,(i-1)*rh,w-6,rh)
		local rest=selectedRow and C("DEEAF1") or paper
		row.BackgroundColor3=rest;row.BackgroundTransparency=selectedRow and .02 or .20
		local glow=frame(row,"CaseIcon",ink,1)
		local iw=w<320 and 55 or 69;box(glow,5,1,iw,rh-2);catalogIcon(glow,i)
		local lead=iw+11
		readout(row,"Tier",name.." Case",lead,0,w-lead-63,rh,w<300 and 22 or 25,inks[i],Enum.Font.Antique,left)
		readout(row,"MockPrice",comma(costs[i]),w-58,0,43,rh,17,mid,Enum.Font.SourceSansSemibold,right)
		edge(row,"RowSeam",C("D0CDC1"),5,rh-1,w-13,1,.31)
		if selectedRow then edge(row,"Selection",inks[i],0,0,4,rh) end
		row.MouseEnter:Connect(function() tween(row,{BackgroundColor3=rest:Lerp(inks[i],.065)},.09) end)
		row.MouseLeave:Connect(function() tween(row,{BackgroundColor3=rest},.13) end)
		row.Activated:Connect(function() selectRow(i) end)
	end
	rows.CanvasPosition=Vector2.new(0,math.clamp((index-.5)*rh-h*.5,0,math.max(0,7*rh-h)))
end
local function exhibit(x,y,w,h,wide)
	local well=edge(panel,"Exhibit",C("0E2231"),x,y,w,h,.07)
	local art=frame(well,"SelectedCaseArt",ink,1)
	local nameFont=wide and 30 or 23
	if wide then
		box(art,3,0,w-6,math.max(64,h-73))
		readout(well,"SelectedCaseName",names[index].." Case",13,h-81,w-26,39,nameFont,brights[index],Enum.Font.Antique,left)
		readout(well,"SelectedCaseMaterial",materials[index],14,h-48,w-29,23,16,white,nil,left)
		readout(well,"SelectedCaseLock",locks[index],14,h-26,w-29,19,13,subtle,nil,left)
	else
		local aw=math.floor(w*.49)
		box(art,2,0,aw,h)
		readout(well,"SelectedCaseName",names[index].." Case",aw,math.floor(h*.19),w-aw-8,28,nameFont,brights[index],Enum.Font.Antique,left)
		readout(well,"SelectedCaseMaterial",materials[index],aw,math.floor(h*.19)+30,w-aw-8,20,15,white,nil,left)
		readout(well,"SelectedCaseLock",locks[index],aw,math.floor(h*.19)+49,w-aw-8,19,13,subtle,nil,left)
	end
	mountCase(art,index,false,true,function() return active("Select") end)
end
renderSelection=function(w,h)
	panel.BackgroundColor3=paper;panel.BackgroundTransparency=.06
	local hg=48
	local fh=h<300 and 56 or 69
	local body=h-hg-fh
	local wide=w>=562
	local stack=not wide and body>=244
	local bodyMode=wide and "Side by side" or stack and "Stacked" or "Tabbed"
	sf:SetAttribute("CaseLayout",bodyMode)
	local title=oddsOpen and "Sample odds" or showArt and not (wide or stack) and names[index].." Case" or "Cases"
	readout(panel,"Heading",title,13,0,w-(wide and 100 or 150),hg,29,text,Enum.Font.Antique,left)
	cross(panel,"CloseCases",w-48,0,paper,text,close)
	edge(panel,"HeaderSeam",C("A39E90"),0,hg-1,w,1,.5)
	if not wide and not stack and not oddsOpen then
		key(panel,"ShowCasePreview",showArt and "Back to list" or "Preview",w-137,0,87,48,paper,inks[index],function()
			if active("Select") then showArt=not showArt;rebuild() end
		end,16)
	end
	if oddsOpen then
		displayOdds(0,hg,w,body)
	elseif wide then
		local listW=math.floor(w*.44)
		rowsAt(0,hg,listW,body)
		exhibit(listW,hg,w-listW,body,true)
	elseif stack then
		local hh=math.clamp(math.floor(body*.38),96,164)
		exhibit(0,hg,w,hh,false)
		rowsAt(0,hg+hh,w,body-hh)
	elseif showArt then
		exhibit(0,hg,w,body,false)
	else
		rowsAt(0,hg,w,body)
		scheduleMesh(index)
	end
	local drawer=edge(panel,"SelectedCase",C("EDF0E9"),0,h-fh,w,fh,.045)
	local valid=balance>=costs[index]
	local act=math.min(math.floor(w*.74),w-75)
	local by=fh==56 and 4 or 17
	local mock=fh>56 and "MOCK PREVIEW  /  NO CHARGE" or nil
	if mock then
		readout(drawer,"Scope",mock,11,0,w-22,17,12,mid,Enum.Font.SourceSansBold,left)
	end
	local open=key(drawer,"PreviewOpen",valid and ("Open for "..comma(costs[index]).." Case-Bux") or ("Need "..comma(costs[index]-balance).." more Case-Bux"),8,by,act-8,48,valid and green or C("CFD6D6"),C("0B3023"),function()
		if active("Select") and balance>=costs[index] then start() end
	end,19)
	open.Active=valid;open.Selectable=valid
	key(drawer,"Odds",oddsOpen and "← Cases" or "Odds",act+4,by,w-act-12,48,C("DEE7E5"),text,function()
		if active("Select") then oddsOpen=not oddsOpen;rebuild();soundMotion("catchA",.85,.15) end
	end,17)
end
-- INDUSTRIAL_STAGE
award=function(disposition)
	if not active("Reward") and not active("Confirm") then return end
	sf:SetAttribute("MockDisposition",disposition.." #"..receipt)
	halt();state="Select";oddsOpen=false;rebuild()
	soundMotion("catchB",1.08,.12)
	local line=panel:FindFirstChild("Scope",true)
	if line then line.Text=disposition.."  •  Mock only, no charge or grant" end
end
start=function()
	if not active("Select") then return end
	halt();receipt+=1;itemIndex=ticket[winner]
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
	lastArea=tostring(root.AbsoluteSize)..":"..pref
	rebuild()
end
surface.reflow=function()
	local k=tostring(root.AbsoluteSize)..":"..pref
	if k~=lastArea then lastArea=k;rebuild() end
end
event()

