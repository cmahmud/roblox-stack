-- UI-only concept: no charge, grants, server, inventory state, remotes or saving.
local names={"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate"}
local costs={25,75,150,350,750,1500,3500}
local paints={C("1459DB"),C("119D5C"),C("DD203C"),C("FFC212"),C("101420"),C("7F36D9"),C("FF5B0A")}
local inks={C("245A9F"),C("27643B"),C("9D3029"),C("73520C"),C("28201A"),C("633882"),C("8E3D12")}
local brights={C("86BCFF"),C("65E7A4"),C("FF9184"),C("FEE16A"),C("F6C46B"),C("D69CFF"),C("FFAA63")}
local paper=C("FCF8EF");local night=C("0C1E29");local text=C("192939");local mid=C("485965")
local pool={{"Harbor Cap",1,35},{"Bayside Shades",2,55},{"Coral Headphones",3,80},{"Solar Crown",4,150}}
local odds={{65,24,9,2},{55,28,13,4},{45,31,17,7},{39,29,22,10},{32,29,25,14},{25,26,29,20},{15,25,34,26}}
local left,right,center=Enum.TextXAlignment.Left,Enum.TextXAlignment.Right,Enum.TextXAlignment.Center
-- PLACE_MODELS
local function readout(parent,n,value,x,y,w,h,px,color,font,direction)
	local l=label(parent,n,value,"body",px,color,direction or center)
	l.Font=font or Enum.Font.SourceSansSemibold
	box(l,x,y,w,h)
	l.TextScaled=true
	local k=Instance.new("UITextSizeConstraint");k.MinTextSize=9;k.MaxTextSize=px;k.Parent=l
	return l
end
local function key(parent,n,value,x,y,w,h,bg,fg,fn,sz)
	local b=button(parent,n);box(b,x,y,w,h);b.BackgroundColor3=bg;b.BackgroundTransparency=0
	local l=readout(b,"Caption",value,5,0,w-10,h,sz or 17,fg,Enum.Font.SourceSansBold)
	b.MouseEnter:Connect(function() tween(b,{BackgroundColor3=bg:Lerp(fg,.105)},.13) end)
	b.MouseLeave:Connect(function() tween(b,{BackgroundColor3=bg},.13) end)
	b.Activated:Connect(fn)
	return b,l
end
local layer=frame(root,"CaseStudio",ink,1);layer.Visible=false;scale(layer,0,0,1,1);layer.ZIndex=12
local panel=frame(layer,"CasePanel",paper,0);panel.Active=true
local state,view,index="Closed","Register",1
local oddsOpen=false
local token=0
local receipt=0
local animation=nil
local itemIndex=3
local update,finish,start,renderSelection,renderStage,close,award
local lastArea=""
local ticks={}
for j=1,4 do
	local s=s1:Clone()
	s.Name="ProofTone"..j;s.Volume=({.15,.22,.20,.15})[j]
	s.SoundId=j==2 and "rbxasset://sounds/action_jump_land.mp3" or s1.SoundId
	s.Parent=sf;ticks[j]=s
end
local function sound(which,pitch)
	if not sf:GetAttribute("SoundEnabled") then return end
	local s=ticks[which];s:Stop();s.PlaybackSpeed=pitch;s.TimePosition=0;s:Play()
end
local function halt()
	token+=1
	if animation then animation:Disconnect();animation=nil end
	for _,s in ticks do s:Stop() end
end
local function event()
	sf:SetAttribute("CaseState",state);sf:SetAttribute("CaseView",view);sf:SetAttribute("CaseTier",names[index])
	sf:SetAttribute("CaseOdds",oddsOpen);sf:SetAttribute("CaseReceipt",receipt)
	sf:SetAttribute("MockOnly",true)
end
local function active(n)
	return surface.active and state==n
end
local function bounds()
	local w,h=math.floor(root.AbsoluteSize.X),math.floor(root.AbsoluteSize.Y)
	local phone=UIS.TouchEnabled or h<500 or w<650
	local landscape=phone and w>h
	local mx=landscape and (h>550 and 210 or 106) or 8
	if w-mx*2<252 then mx=math.max(6,math.floor((w-252)/2)) end
	local my=phone and (h>=320 and 56 or 6) or 8
	local safeEnd=phone and (landscape and h-6 or h-(w>=580 and 228 or 104)) or deck.Position.Y.Offset-9
	if safeEnd-my<216 then my=6 end
	local area=math.max(200,safeEnd-my)
	local available=w-mx*2
	local f=pref/100
	local height=math.min(area,math.floor(529*f))
	local width=math.min(available,math.floor((view=="Shelf" and 765 or 360)*f))
	if state~="Select" then width=math.min(available,math.floor(895*f));height=math.min(area,math.floor(330*f)) end
	local x=math.floor((w-width)/2)
	if not phone and view=="Register" and state=="Select" then
		local q=cells[2].button
		x=math.clamp(math.floor(deck.Position.X.Offset+q.Position.X.Offset+q.Size.X.Offset/2-width/2),mx,w-width-mx)
	end
	local y=math.floor((area-height)/2)+my
	if not phone and state=="Select" then y=safeEnd-height end
	return x,y,width,height,phone
end
local function rebuild()
	panel:ClearAllChildren()
	local x,y,w,h,small=bounds()
	surface.narrow=small;deck.Visible=not small
	box(panel,x,y,w,h)
	panel.BackgroundTransparency=0
	if state=="Select" then renderSelection(w,h) else renderStage(w,h) end
	event()
end
local function switch()
	if not active("Select") then return end
	view=view=="Register" and "Shelf" or "Register";oddsOpen=false;sound(1,.91);rebuild()
end
local function selectRow(i)
	if not active("Select") then return end
	index=i;oddsOpen=false;sound(1,.86+i*.063);rebuild()
end
local function makeList(x,y,w,h)
	local f=Instance.new("ScrollingFrame");f.Name="CaseRows";f.BackgroundTransparency=1;f.BorderSizePixel=0
	f.ScrollingDirection=Enum.ScrollingDirection.Y;f.ScrollBarThickness=4;f.ScrollBarImageColor3=C("66969F")
	f.AutomaticCanvasSize=Enum.AutomaticSize.None;f.Active=true
	f.Parent=panel;box(f,x,y,w,h);return f
end
local function displayOdds(x,y,w,h,shelf)
	local fg=shelf and white or text
	local f=makeList(x,y,w,h);local lh=math.max(27,math.floor((h-32)/4))
	local drawWidth=w-30
	for i,def in ipairs(pool) do
		local slot=frame(f,"OddsLine",shelf and night or paper,1);box(slot,9,lh*(i-1),w-18,lh)
		local artwork=frame(slot,"Thumbnail",ink,1);local k=math.min(56,lh);box(artwork,0,(lh-k)/2,k,k);itemView(artwork,i)
		readout(slot,"Item",def[1],k+4,0,drawWidth-k-48,lh,17,fg,nil,left)
		readout(slot,"Percent",tostring(odds[index][i]).."%",drawWidth-44,0,44,lh,18,shelf and brights[def[2]] or inks[def[2]],Enum.Font.SourceSansBold,right)
	end
	readout(f,"Disclaimer","Sample odds only. The reveal is scripted.",8,lh*4,w-16,26,14,fg)
	f.CanvasSize=UDim2.fromOffset(0,lh*4+28)
end
renderSelection=function(w,h)
	local shelf=view=="Shelf";local fg=shelf and white or text;local bg=shelf and night or paper
	local shade=shelf and C("173444") or C("E9ECEA")
	local rule=shelf and C("315366") or C("D8D3C9")
	panel.BackgroundColor3=bg
	local header=48
	local foot=h<300 and 78 or 88
	local body=h-header-foot
	local rowFont=Enum.Font.Antique
	local sub=shelf and subtle or mid
	local full=w>=425
	readout(panel,"Heading",oddsOpen and "Sample odds" or shelf and (full and "Collector Shelf" or "Cases") or "Cases",12,0,w-152,header,25,fg,rowFont,left)
	local sw=key(panel,"SwitchView",shelf and "Register" or "Shelf",w-137,0,87,48,bg,shelf and green or inks[1],switch,16)
	local cross=key(panel,"CloseCases","",w-48,0,48,48,bg,fg,close)
	for _,a in {-45,45} do local k=frame(cross,"CloseLine",fg,0);box(k,15,23,18,2);k.Rotation=a end
	local r=frame(panel,"HeaderSeam",rule,0);box(r,0,47,w,1)
	if oddsOpen then
		displayOdds(0,header,w,body,shelf)
	elseif not shelf then
		local rows=makeList(0,header,w,body)
		local rh=math.max(48,math.floor(body/7))
		rows.CanvasSize=UDim2.fromOffset(0,7*rh)
		for i,name in ipairs(names) do
			local selectedRow=i==index
			local row=button(rows,name)
			box(row,0,(i-1)*rh,w-4,rh)
			local rest=selectedRow and C("E1EBF2") or bg
			row.BackgroundColor3=rest;row.BackgroundTransparency=0
			local glow=frame(row,"CaseIcon",ink,1)
			local iw=w<320 and 48 or 62;box(glow,6,1,iw,rh-2);buildCase(glow,i,false)
			local lead=iw+10
			readout(row,"Tier",name.." Case",lead,0,w-lead-85,rh,math.floor(21*pref/100),inks[i],rowFont,left)
			readout(row,"MockPrice","("..comma(costs[i])..")",w-83,0,64,rh,18,inks[i],rowFont,right)
			if selectedRow then
				local mark=frame(row,"Selection",inks[i],0);box(mark,0,0,4,rh)
			end
			row.MouseEnter:Connect(function() tween(row,{BackgroundColor3=rest:Lerp(inks[i],.065)},.09) end)
			row.MouseLeave:Connect(function() tween(row,{BackgroundColor3=rest},.13) end)
			row.Activated:Connect(function() selectRow(i) end)
		end
		rows.CanvasPosition=Vector2.new(0,math.clamp((index-.5)*rh-body*.5,0,math.max(0,7*rh-body)))
	else
		local big=w>=510 and body>=160
		local reserve=big and math.floor(w*.395) or 0
		if big then
			local hero=frame(panel,"Exhibit",ink,1)
			box(hero,8,header+4,reserve-16,body-46);buildCase(hero,index,true)
			readout(panel,"Spotlight",names[index].." Case",8,h-foot-43,reserve-16,39,27,brights[index],rowFont)
		end
		local rows=makeList(reserve,header,w-reserve,body)
		local cols=big and 3 or w<344 and 2 or 3
		local count=math.ceil(7/cols)
		local rw=math.floor((w-reserve-4)/cols)
		local rh=math.max(82,math.floor(body/count))
		rows.CanvasSize=UDim2.fromOffset(0,count*rh)
		for i,name in ipairs(names) do
			local col=(i-1)%cols;local line=math.floor((i-1)/cols)
			local rem=math.min(cols,7-line*cols)
			local row=button(rows,name)
			box(row,math.floor((cols-rem)*rw/2)+col*rw,line*rh,rw,rh)
			row.BackgroundTransparency=0;row.BackgroundColor3=i==index and C("254357") or night
			local image=frame(row,"CaseIcon",ink,1);box(image,1,1,rw-2,rh-23);buildCase(image,i,false)
			readout(row,"Tier",name,3,rh-26,rw-6,24,18,brights[i],Enum.Font.SourceSansBold)
			if i==index then local m=frame(row,"Selection",brights[i],0);box(m,3,rh-2,rw-6,2) end
			row.Activated:Connect(function() selectRow(i) end)
		end
		rows.CanvasPosition=Vector2.new(0,math.clamp((math.floor((index-1)/cols)+.5)*rh-body/2,0,math.max(0,rh*count-body)))
	end
	local drawer=frame(panel,"SelectedCase",shade,0);box(drawer,0,h-foot,w,foot)
	local n=names[index]
	local caption=n.."  /  "..(shelf and "Hinge Reveal" or "Ticket Run").."  /  mock"
	readout(drawer,"Collection",caption,10,0,w-20,foot-55,15,fg,Enum.Font.SourceSansSemibold,left)
	local valid=balance>=costs[index]
	local kb=w<320 and 59 or 84
	local preview=key(drawer,"PreviewOpen",valid and "Open for "..comma(costs[index]).." Case-Bux" or "Need "..comma(costs[index]-balance).." more Case-Bux",8,foot-55,w-kb-20,48,valid and green or C("CBD0D2"),C("092D21"),function()
		if active("Select") and balance>=costs[index] then start() end
	end,18)
	preview.Active=valid;preview.Selectable=valid
	local ob=key(drawer,"Odds",oddsOpen and "Back" or "Odds",w-kb-8,foot-55,kb,48,shade,fg,function()
		if active("Select") then oddsOpen=not oddsOpen;rebuild();sound(1,.82) end
	end)
end

local ticket={1,2,4,3,2,1,1,3,4,2,1,2,3,1,2,4,1,1,3,2,1,2,4,1,2}
local winner=19
local currentT=0
local duration=3.25
local function marker(p,x,y,up)
	local back=frame(p,"IndexKey",ink,0)
	box(back,x-6,y-6,12,12);back.Rotation=45
	local tip=frame(back,"Pin",C("FFCE60"),0);box(tip,2,2,8,8)
end
local function previewReel(w,midY,span)
	local mask=frame(panel,"Reel",paper,0);mask.ClipsDescendants=true
	local pitch=math.min(112,math.max(52,math.floor(math.min(w/5.25,span))))
	local function align(q,shrink)
		local width=math.floor(math.min(w,9*pitch)*(1-shrink)+math.min(w,pitch*4.20)*shrink)
		box(mask,math.floor((w-width)/2),math.floor(midY-pitch/2),width,pitch)
	end
	local belt=frame(mask,"Ribbon",paper,0);box(belt,0,0,#ticket*pitch,pitch)
	for j,v in ipairs(ticket) do
		local item=frame(belt,"Preview"..j,j%2==0 and C("ECECE2") or paper,0)
		box(item,(j-1)*pitch,0,pitch,pitch)
		local a=frame(item,"Art",ink,1);box(a,3,3,pitch-6,pitch-8);itemView(a,v)
		local stripe=frame(item,"Rarity",paints[pool[v][2]],0);box(stripe,0,pitch-4,pitch,4)
	end
	marker(panel,math.floor(w/2),math.floor(midY-pitch/2),true)
	marker(panel,math.floor(w/2),math.floor(midY+pitch/2),false)
	local last=0;local lastTime=0
	return function(proportion,finished)
		local a=math.min(proportion/.89,1)
		local shrink=math.clamp((proportion-.91)/.09,0,1)
		align(a,shrink*shrink*(3-2*shrink))
		local p=winner-13*(1-a)^3
		belt.Position=UDim2.new(.5,-math.floor((p-.5)*pitch+.50),0,0)
		local cue=math.floor(p+.5)
		if not finished and last~=cue and os.clock()-lastTime>.069 then sound(1,.83+.035*cue);lastTime=os.clock() end
		last=cue
	end
end
local function transitionMotion(w,ym,room)
	local shell=frame(panel,"Bench",ink,1)
	local sh=math.min(246,room);local sw=math.min(w,sh*1.4)
	box(shell,math.floor((w-sw)/2),math.floor(ym-sh/2),sw,sh)
	local rotate=buildCase(shell,index,true,true)
	local prize=frame(panel,"RisingItem",ink,1)
	itemView(prize,itemIndex);prize.Visible=false
	local released=false
	return function(p,finished)
		local rise=math.clamp((p-.46)/.45,0,1)
		local a=math.clamp((p-.21)/.39,0,1)
		rotate(a*a*(3-2*a))
		local j=math.sin(math.min(p/.18,1)*math.pi)*2
		shell.Position=UDim2.fromOffset((w-sw)/2,ym-sh/2+rise*sh*.20+j)
		shell.Visible=p<.96
		prize.Visible=rise>0
		local size=sh*(.34+.43*rise)
		box(prize,(w-size)/2,ym-size/2+sh*.19-rise*sh*.26,size,size)
		if not finished and p>.21 and not released then sound(2,1.2);released=true end
	end
end
renderStage=function(w,h)
	local shelf=view=="Shelf"
	local brief=h<255
	local running=state=="Opening"
	local q=pool[itemIndex]
	panel.BackgroundTransparency=1
	local inner=math.min(w,math.floor(419*pref/100))
	local offset=math.floor((w-inner)/2)
	local footer=brief and 98 or 111
	local footerY=h-footer
	local headH=48
	local head=frame(panel,"OpeningTitle",night,.04)
	box(head,offset,0,inner,headH)
	local title=state=="Opening" and ("Opening "..names[index]) or state=="Confirm" and "Confirm quicksell" or "Your reward"
	readout(head,"Name",title,9,0,inner-71,headH,22,white,Enum.Font.Antique,left)
	local c=key(head,"CloseCases","",inner-48,0,48,48,night,white,close)
	for _,a in {-45,45} do local k=frame(c,"CloseLine",white,0);box(k,15,23,18,2);k.Rotation=a end
	local mover
	if not shelf then
		mover=previewReel(w,(headH+footerY)/2,math.max(52,footerY-headH-18))
	else
		mover=transitionMotion(w,(headH+footerY)/2,math.max(52,footerY-headH-4))
	end
	local under=frame(panel,"Result",night,.015);box(under,offset,footerY,inner,footer)
	local function revealButtons()
		under:ClearAllChildren()
		local confirm=state=="Confirm"
		local serial=string.format("#%03d",receipt)
		readout(under,"ItemName",q[1].."  "..serial,8,0,inner-16,brief and 23 or 30,21,white,Enum.Font.SourceSansBold)
		local info=confirm and ("Sell for "..q[3].." Case-Bux?  •  No fee  •  Mock") or names[q[2]].."  •  "..q[3].." mock RAP"
		readout(under,"Amount",info,6,brief and 22 or 29,inner-12,brief and 22 or 26,16,brights[q[2]])
		local half=math.floor((inner-20)/2)
		local id=receipt
		if confirm then
			key(under,"CancelSale","Cancel",7,footer-54,half,48,C("244453"),white,function()
				if active("Confirm") and receipt==id then state="Reward";event();revealButtons() end
			end)
			key(under,"ConfirmSale","Quicksell",inner-7-half,footer-54,half,48,C("A6332A"),white,function()
				if active("Confirm") and receipt==id then award("Quicksold") end
			end)
		else
			key(under,"Keep","Keep",7,footer-54,half,48,green,C("08271C"),function()
				if active("Reward") and receipt==id then award("Kept") end
			end)
			key(under,"Quicksell","Quicksell…",inner-7-half,footer-54,half,48,C("244453"),white,function()
				if active("Reward") and receipt==id then state="Confirm";event();revealButtons() end
			end)
		end
		head:FindFirstChild("Name").Text=confirm and "Confirm quicksell" or "Your reward"
	end
	local function landed()
		mover(1,true)
		revealButtons()
	end
	if running then
		readout(under,"Mock","Scripted preview · no charge",8,0,inner-16,footer-58,17,subtle)
		key(under,"Skip","Skip",7,footer-55,inner-14,48,C("224451"),white,function() finish() end)
		update=function(p) mover(p,false) end
		finish=function()
			if not active("Opening") then return end
			halt();state="Reward";currentT=1;event();landed()
			local guard=token;sound(3,1.26)
			task.delay(.108,function() if token==guard and active("Reward") then sound(4,1.67) end end)
		end
		if reduced() then finish() else update(currentT) end
	else
		landed()
	end
end
award=function(disposition)
	if not active("Reward") and not active("Confirm") then return end
	sf:SetAttribute("MockDisposition",disposition.." #"..receipt)
	halt();state="Select";oddsOpen=false;rebuild();sound(3,1.27)
	local line=panel:FindFirstChild("Collection",true)
	if line then line.Text=disposition.."  •  Mock only, no balance change" end
end
start=function()
	if not active("Select") then return end
	halt();receipt+=1;itemIndex=ticket[winner]
	oddsOpen=false;state="Opening";duration=view=="Shelf" and 1.74 or 3.25;currentT=0
	sf:SetAttribute("MockOutcome",pool[itemIndex][1])
	rebuild()
	if not active("Opening") then return end
	sound(2,1.35)
	local stamp=os.clock();local id=token
	animation=RS.RenderStepped:Connect(function()
		if token~=id or not active("Opening") then return end
		currentT=math.min(1,(os.clock()-stamp)/duration)
		if currentT>=1 or reduced() then finish() else update(currentT) end
	end)
end
close=function()
	if not surface.active then return end
	if selected==2 then change(2) else surface.hide() end
end
surface.back=function()
	if state=="Confirm" then state="Reward";rebuild()
	elseif oddsOpen then oddsOpen=false;rebuild()
	else close() end
end
surface.hide=function()
	halt();state="Closed";oddsOpen=false;surface.active=false;surface.narrow=false
	layer.Visible=false;panel:ClearAllChildren();update=nil;lastArea="";event();layout()
end
surface.show=function()
	state="Select";surface.active=true;oddsOpen=false;layer.Visible=true
	lastArea=tostring(root.AbsoluteSize)..":"..pref
	rebuild()
end
surface.reflow=function()
	local k=tostring(root.AbsoluteSize)..":"..pref
	if k~=lastArea then lastArea=k;rebuild() end
end
event()

