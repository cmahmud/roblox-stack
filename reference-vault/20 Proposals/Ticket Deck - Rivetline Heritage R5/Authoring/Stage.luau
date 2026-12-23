-- One unbroken path: actuate actual hardware, open lid, feed the ribbon, settle the winner.
local ticket={1,2,4,3,2,1,7,3,4,2,5,2,3,1,6,4,1,2,3,1,4,2,3,1,2}
local resultVersion,stampReceipt,blockedSkip=0,0,0
local winner=19
local function glowFx(p,c,intensity,count)
	-- Deterministic pooled metal glints and short-lived dust; directly linked
	-- to lid travel. A rebuilt safe-area surface gets the same pose and flecks.
	local fx={}
	local gold=C("FFE1A0")
	for j=1,count do
		local grain=(j*.618034)%1
		local side=if j%2==0 then 1 else -1
		local hot=count>=11 and j%3==1
		local color=if hot then gold else c:Lerp(white,.24+.45*grain)
		local dot=frame(p,"Outwash",color,1)
		dot.Visible=false
		fx[j]={dot=dot,grain=grain,side=side,hot=hot,delay=(j%4)*.054}
	end
	local activeFx=false
	return function(f,mx,my,width,height)
		local visible=not f.reduced and f.spark>.008
		if not visible and not activeFx then return end
		activeFx=visible
		local d=math.max(1,math.min(width*.71,height))
		for j,grain in ipairs(fx) do
			local dot=grain.dot
			local t=math.clamp((f.lift-grain.delay)/(1-grain.delay),0,1)
			dot.Visible=visible and t>0
			if dot.Visible then
				local h,side=grain.grain,grain.side
				local spread=(.14+.26*h)*intensity
				local x=mx+d*side*(.034+.06*h+spread*(2*t-t*t))
				local y=my-d*((.28+.32*(1-h))*t-.12*t*t)
				local r=math.clamp(math.floor(d*(grain.hot and .017 or .011)+.5),1,4)
				local tail=math.floor((.45+intensity)*r*(1-t))
				box(dot,math.round(x),math.round(y),r,r+tail)
				dot.Rotation=side*(12+39*h+73*t)
				dot.BackgroundTransparency=1-math.clamp(f.spark*(.72+.28*h)*math.min(1,t*7),0,.89)
			end
		end
	end
end
-- Only original local stand-ins. Each bearing color fills its whole square; the
-- spotlight is a slight value change, not a white tile with a colored outline.
local fields={
	{"1486EB","64C4FF","1570D9"}, {"0CA05E","4ED990","029251"},
	{"CD2648","FA6D74","C21C39"}, {"E4860B","FFDC5C","E4850B"},
	{"111926","454056","121822"}, {"7720CC","C472FF","6422C4"},
	{"DA4B0C","FF9944","CF3B0F"},
}
local function marker(p,above)
	local pin=frame(p,above and "TopPin" or "BottomPin",ink,0)
	local brass=frame(pin,"Brass",C("FFDE5C"),0)
	pin.Visible=false
	return function(mx,y,reach)
		pin.Visible=reach>=5
		if not pin.Visible then return end
		box(pin,mx-3,above and y-reach+6 or y-6,6,reach)
		box(brass,1,1,4,reach-2)
	end
end
local function makeRibbon(p,w,midY,room,middle)
	local group=frame(p,"TicketRibbon",night,1)
	scale(group,0,0,1,1)
	group.Visible=false
	local chip=2*math.floor(math.clamp(math.min(w/5.14,room*.65,114*pref/100),36,136)/2)
	local finalSize=math.floor(math.min(middle,room)*.97)
	local full=math.min(w-4,9*chip)
	local ox=math.floor((w-middle)/2)
	local mx=math.floor(w/2)
	local y=math.floor(midY-room/2)
	local housing=edge(group,"PrizeHousing",night,ox,y,middle,room,.24)
	local mask=frame(group,"Reel",night,0);mask.ClipsDescendants=true
	local belt=frame(mask,"Ribbon",night,1)
	box(belt,0,0,#ticket*chip,chip)
	local hero,heroArt
	for j,i in ipairs(ticket) do
		local tier=pool[i][2]
		local palette=fields[tier]
		local slip=edge(belt,"Preview"..j,C("FFFFFF"),(j-1)*chip,0,chip,chip)
		local pigment=Instance.new("UIGradient")
		pigment.Name="Rarity"
		pigment.Rotation=73
		pigment.Color=ColorSequence.new({
			ColorSequenceKeypoint.new(0,C(palette[1])),
			ColorSequenceKeypoint.new(.43,C(palette[2])),
			ColorSequenceKeypoint.new(1,C(palette[3])),
		})
		pigment.Parent=slip
		local art=frame(slip,"Art",ink,1)
		box(art,2,2,chip-4,chip-4);itemView(art,i)
		if j==winner then
			hero,heroArt=slip,art
			slip.ZIndex=2
		end
	end
	local upper,lower=marker(group,true),marker(group,false)
	local reach=math.clamp(math.floor((room-chip)/2)+4,10,36)
	local center=(winner-.5)*chip
	-- The fixed index is the center, including while the aperture contracts.
	-- Enlarge this very same viewport after lock; never remount the winning art.
	return function(f)
		group.Visible=f.phase=="reel" or f.phase=="settle" or f.phase=="done" or (f.reduced and f.reward>.5)
		if not group.Visible then return end
		local r=f.reel or 0
		local t=if r>=1 then (f.settle or 0) else 0
		local emerge=f.reduced and 1 or math.clamp((f.reelFrame or 0)*16,0,1)
		emerge=emerge*emerge*(3-2*emerge)
		housing.BackgroundTransparency=1-.76*emerge
		local rw=math.floor((full+(middle-full)*t)*(.55+.45*emerge)+.5)
		local rh=math.floor(chip+(room-chip)*t+.5)
		local clipY=math.floor(midY-rh/2)
		box(mask,math.floor((w-rw)/2),clipY,rw,rh)
		local pos=(5.5+(winner-6)*r)*chip
		belt.Position=UDim2.new(.5,-math.floor(pos+.5),.5,-chip/2)
		if t>0 then
			local heroW=math.floor(chip+(middle-chip)*t+.5)
			local art=math.floor(chip-4+(finalSize-chip+4)*t+.5)
			box(hero,center-math.floor(heroW/2),-math.floor((rh-chip)/2),heroW,rh)
			box(heroArt,math.floor((heroW-art)/2),math.floor((rh-art)/2),art,art)
		end
		local stick=math.floor((reach+(f.landing or 0)*3)*(1-t))
		upper(mx,clipY,stick);lower(mx,clipY+rh,stick)
	end
end
renderStage=function(w,h)
	panel.BackgroundColor3=night;panel.BackgroundTransparency=1
	local brief=h<283
	local middle=math.min(w,math.floor(435*pref/100))
	local ox=math.floor((w-middle)/2)
	local footerH=brief and 84 or 94
	local y=h-footerH
	local headH=48
	local room=y-headH
	local top=edge(panel,"OpeningTitle",night,ox,0,middle,48,.075)
	local header=readout(top,"Name",names[index].." Case",13,0,middle-69,48,29,brights[index],Enum.Font.Antique,left)
	local itemName=readout(top,"ItemName",pool[itemIndex][1],12,0,middle-66,48,34,white,Enum.Font.Antique,left)
	itemName.TextTransparency=1
	cross(top,"CloseCases",middle-48,0,night,white,close)
	local bed=edge(panel,"ModelStage",night,ox,headH,middle,room,.25)
	local bx,by,bw,bh=ox+1,headH+1,middle-2,room-2
	local bench=frame(panel,"ModelBench",ink,1)
	box(bench,bx,by,bw,bh)
	local isOpening=active("Opening")
	local pose,setLight
	if isOpening then pose,setLight=mountCase(bench,index,true,true,function() return active("Opening") end, true) end
	local splashes={6,7,8,9,11,13,15}
	local c=brights[index]
	local particles=glowFx(panel,c,.52+index*.06,splashes[index])
	local renderRibbon=makeRibbon(panel,w,headH+room/2,room,middle)
	local footer=edge(panel,"Result",night,ox,y,middle,footerH,.055)
	local phaseLabel
	local function apply(f)
		local merge=not f.reduced and f.phase=="reel" and (f.reelFrame or 0)<.0625
		local moving=f.phase=="latch" or f.phase=="hinge" or merge or (f.reduced and f.reward<=.5)
		bed.Visible=moving;bench.Visible=moving
		if moving then
			-- The case sinks only a few pixels behind the arriving ribbon.
			-- Both ease over the same first 1/16 of the reel, never in series.
			local j=math.round((f.shake or 0)*(1+index*.41))
			local out=merge and math.clamp((f.reelFrame or 0)*16,0,1) or 0
			local fade=out*out*(3-2*out)
			local pulse=f.light or 0
			box(bench,bx+j,by+math.round(room*.052*fade),bw,bh)
			bed.BackgroundTransparency=.25+.75*fade
			bed.BackgroundColor3=night:Lerp(c,pulse*.21)
			local art=bench:FindFirstChild("AuthoredCase") or bench:FindFirstChild("CaseModel")
			if art then
				art.ImageTransparency=fade
				art.Ambient=C("A2ADBB"):Lerp(c:Lerp(white,.57),pulse*.88)
				art.LightDirection=Vector3.new(.56-pulse*.8,-.84-.17*pulse,.80+.07*pulse)
			end
			pose(f)
			setLight(pulse,c:Lerp(white,.35))
		end
		particles(f,bx+bw*.50,by+bh*.55,bw,bh)
		renderRibbon(f)
		local reveal=f.reduced and (f.reward>.5 and 1 or 0) or (f.settle or 0)
		header.TextTransparency=math.clamp(reveal*4,0,1)
		itemName.TextTransparency=1-math.clamp((reveal-.25)/.55,0,1)
		if phaseLabel then
			local nextLabel=f.phase=="latch" and locks[index] or f.phase=="hinge" and "Lid release" or "Scripted preview · no charge"
			if phaseLabel.Text~=nextLabel then phaseLabel.Text=nextLabel end
		end
	end
	local function result(fresh)
		footer:ClearAllChildren();phaseLabel=nil
		resultVersion+=1
		local k,token=receipt,resultVersion
		local entry=pool[itemIndex]
		local value,amount=entry[3],comma(entry[3])
		local confirm=state=="Confirm"
		local sold,kept=state=="Sold",state=="Kept"
		local serial=string.format("  #%03d",k)
		itemName.Text=entry[1]..((confirm or sold or kept) and serial or "")
		local details=footerH-54
		local half=math.floor((middle-21)/2)
		local function valid(expected)
			return active(expected) and receipt==k and resultVersion==token and stampReceipt~=k
		end
		if sold or kept then
			local line=readout(footer,"Payout",sold and ("+"..amount.." Case-Bux") or "Kept",8,5,middle-16,brief and 35 or 44,brief and 29 or 36,green,Enum.Font.SourceSansBold)
			readout(footer,"ReceiptNote",sold and "Mock sale  ·  Balance unchanged" or "Preview only  ·  No item added",7,brief and 39 or 48,middle-14,26,17,subtle)
			if sold then
				-- A single ink stamp crosses the lower third. It never replaces the item.
				local width=math.floor(math.min(middle*.66,room*.90+32,227))
				local height=math.clamp(math.floor(width*.242),22,48)
				local stamp=edge(panel,"SoldStamp",C("B72135"),math.floor((w-width)/2),headH+math.floor(room*.60-height/2),width,height)
				stamp.Rotation=18
				local mark=readout(stamp,"SoldLabel","SOLD",4,0,width-8,height,math.floor(height*.92),C("FFFFFF"),Enum.Font.Oswald)
				mark.FontFace=premium
				if fresh and not reduced() then
					local pos,size=stamp.Position,stamp.Size
					box(stamp,math.floor((w-width*1.18)/2),headH+math.floor(room*.55-height*.59),width*1.18,height*1.18)
					stamp.Rotation=9
					tween(stamp,{Position=pos,Size=size,Rotation=18},.155)
				end
			end
			if fresh and not reduced() then
				local pos=line.Position
				line.Position=UDim2.fromOffset(8,12);line.TextTransparency=.65
				tween(line,{Position=pos,TextTransparency=0},.20)
			end
			return
		end
		local function action(n,title,x,bg,fg,fn)
			local b=key(footer,n,title,x,footerH-53,half,48,bg,fg,fn,21)
			edge(b,"Face",white,0,0,half,1,.67)
			edge(b,"KeyEdge",ink,0,45,half,3,.66)
			return b
		end
		if confirm then
			local amountH=brief and 16 or 21
			readout(footer,"Quote","Sell for "..amount.." Case-Bux?",6,0,middle-12,amountH,brief and 17 or 20,white,Enum.Font.SourceSansBold)
			readout(footer,"Terms","Mock payout  ·  100% RAP  ·  No fee",6,amountH-1,middle-12,details-amountH+1,brief and 13 or 15,subtle)
			local armed=false
			local danger=C("AF2634")
			-- Confirm is opposite the request, disabled until after the double-tap window.
			local sell=action("ConfirmSale","Confirm",7,danger,white,function()
				if valid("Confirm") and armed then award("Quicksold",k,token,value) end
			end)
			sell.Active=false;sell.Selectable=false;sell.BackgroundTransparency=.62
			task.delay(.32,function()
				if not valid("Confirm") or sell.Parent~=footer or footer.Parent~=panel then return end
				armed=true;sell.Active=true;sell.Selectable=true
				tween(sell,{BackgroundTransparency=0},.08)
			end)
			action("CancelSale","Cancel",middle-7-half,C("305669"),white,function()
				if not valid("Confirm") then return end
				state="Reward";event();showReward()
			end)
		else
			readout(footer,"Rarity",labels[entry[2]],12,0,half-6,details,brief and 20 or 25,brights[entry[2]],Enum.Font.Antique,left)
			readout(footer,"Amount",amount.." mock RAP",half+7,0,middle-half-19,details,brief and 19 or 22,gold,Enum.Font.SourceSansBold,right)
			action("Keep","Keep",7,green,C("08271C"),function()
				if valid("Reward") and blockedSkip~=k then award("Kept",k,token,value) end
			end)
			action("Quicksell","Quicksell…",middle-7-half,C("234555"),white,function()
				if not valid("Reward") or blockedSkip==k then return end
				state="Confirm";event();showReward()
			end)
		end
	end
	showReward=function(fresh)
		apply(latest or OpeningMotion.Sample(index,OpeningMotion.Duration(index,false),false))
		result(fresh)
	end
	if isOpening then
		local k=receipt
		phaseLabel=readout(footer,"Phase",locks[index],8,0,middle-16,footerH-54,17,subtle)
		key(footer,"Skip","Skip",8,footerH-53,middle-16,48,C("244453"),white,function()
			if active("Opening") and receipt==k and animation and footer.Parent==panel then
				blockedSkip=k
				task.delay(.20,function() if blockedSkip==k then blockedSkip=0 end end)
				animation:Skip()
			end
		end,20)
		applyFrame=apply
		apply(latest or OpeningMotion.Sample(index,0,reduced()))
	else
		showReward()
	end
end

