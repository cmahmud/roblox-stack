-- One unbroken path: actuate actual hardware, open lid, feed the ribbon, settle the winner.
local ticket={1,2,4,3,2,1,1,3,4,2,1,2,3,1,2,4,1,1,3,2,1,2,4,1,2}
local winner=19
local function glowFx(p,c,intensity,count)
	local fx={}
	for j=1,count do
		local dot=frame(p,"Outwash",c,1)
		dot.Rotation=(j*43)%90;dot.Visible=false
		fx[j]=dot
	end
	return function(mut,mx,my)
		local visible=not mut.reduced and mut.spark>.02
		for j,dot in fx do
			dot.Visible=visible
			if visible then
				local s=(j-1)/(count-1)
				local t=math.clamp(mut.lid*.8+mut.lift*.2,0,1)
				local h=(math.sin(j*6.41)*.5+.5)
				local x=mx+(s-.5)*(10+t*(71+h*88)*intensity)
				local y=my-(11+h*(20+24*t))*t
				local r=j%3==0 and 4 or 2.4
				box(dot,math.floor(x),math.floor(y),r,r)
				dot.BackgroundTransparency=math.clamp(1-mut.spark*(.61+.39*h),.1,.98)
			end
		end
	end
end
local function marker(p,x,y,above)
	local back=edge(p,above and "TopPin" or "BottomPin",night,x-5,y-5,10,10)
	back.Rotation=45
	edge(back,"Brass",C("FFCE60"),1,1,8,8)
end
local function makeRibbon(p,w,midY,room)
	local group=frame(p,"TicketRibbon",night,1)
	scale(group,0,0,1,1)
	local chip=math.min(112,math.max(39,math.floor(math.min(w/5.15,room))))
	local mask=frame(group,"Reel",C("112735"),.17);mask.ClipsDescendants=true
	local pull=(math.min(w-4,9*chip)-math.min(w-4,chip*4.35))
	local belt=frame(mask,"Ribbon",paper,0);box(belt,0,0,#ticket*chip,chip)
	for j,item in ticket do
		local slip=edge(belt,"Preview"..j,j%2==0 and C("ECECE2") or paper,(j-1)*chip,0,chip,chip,.01)
		edge(slip,"Seam",C("CDCDC1"),chip-1,0,1,chip,.18)
		local art=frame(slip,"Art",ink,1);box(art,3,3,chip-6,chip-8);itemView(art,item)
		edge(slip,"Rarity",paints[pool[item][2]],0,chip-5,chip,5)
	end
	marker(group,math.floor(w/2),math.floor(midY-chip/2),true)
	marker(group,math.floor(w/2),math.floor(midY+chip/2),false)
	return function(f)
		local r=f.reel or 0
		group.Visible=f.phase=="reel" or f.phase=="settle" or f.phase=="done" or (f.reduced and f.reward>.5)
		if not group.Visible then return end
		local tight=f.settle or 0
		local emerge=f.reduced and 1 or math.clamp((f.reelFrame or 0)*16,0,1)
		emerge=emerge*emerge*(3-2*emerge)
		local rw=math.floor((math.min(w-4,9*chip)-pull*tight)*(.55+.45*emerge))
		box(mask,math.floor((w-rw)/2),math.floor(midY-chip/2),rw,chip)
		local loc=6+(winner-6)*r
		belt.Position=UDim2.new(.5,-math.floor((loc-.5)*chip+.50),0,0)
		local a=belt:FindFirstChild("Preview"..winner)
		a.BackgroundColor3=paper:Lerp(brights[pool[ticket[winner]][2]],tight*.24)
	end
end
renderStage=function(w,h)
	panel.BackgroundColor3=night;panel.BackgroundTransparency=1
	local brief=h<283
	local middle=math.min(w,math.floor(435*pref/100))
	local ox=math.floor((w-middle)/2)
	local footerH=brief and 96 or 109
	local y=h-footerH
	local headH=48
	local room=y-headH
	local top=edge(panel,"OpeningTitle",night,ox,0,middle,48,.075)
	local header=readout(top,"Name",names[index].." Case",13,0,middle-69,48,24,white,Enum.Font.Antique,left)
	cross(top,"CloseCases",middle-48,0,night,white,close)
	local bed=edge(panel,"ModelStage",night,math.floor(w*.13),headH,w-math.floor(w*.26),room,.25)
	local bx,by,bw,bh=math.floor(w*.14),headH+1,w-math.floor(w*.28),room-2
	local bench=frame(panel,"ModelBench",ink,1)
	box(bench,bx,by,bw,bh)
	local isOpening=active("Opening")
	local pose,setLight=mountCase(bench,index,true,true,function() return active("Opening") end, true)
	local splashes={6,7,8,9,11,13,15}
	local c=brights[index]
	local particles=glowFx(panel,c,.52+index*.06,splashes[index])
	local renderRibbon=makeRibbon(panel,w,headH+room/2,math.max(39,room-17))
	local footer=edge(panel,"Result",night,ox,y,middle,footerH,.055)
	local phaseLabel
	local function apply(f)
		local merge=not f.reduced and f.phase=="reel" and (f.reelFrame or 0)<.0625
		local moving=f.phase=="latch" or f.phase=="hinge" or merge or (f.reduced and f.reward<=.5)
		bed.Visible=moving;bench.Visible=moving
		if moving then
			local j=math.floor((f.shake or 0)*(1+index*.46)+.5)
			local out=merge and math.clamp((f.reelFrame or 0)*16,0,1) or 0
			local yield=out*out*(3-2*out)
			box(bench,bx+j,by+math.floor(room*.15*yield),bw,bh)
			bed.BackgroundTransparency=.25+.75*yield
			local art=bench:FindFirstChild("AuthoredCase") or bench:FindFirstChild("CaseModel")
			if art then art.ImageTransparency=yield end
			pose(f)
			setLight((f.light or 0),c)
		end
		particles(f,w/2,headH+room*.56)
		renderRibbon(f)
		if phaseLabel then
			local nextLabel=f.phase=="latch" and locks[index] or f.phase=="hinge" and "Lid release" or "Scripted preview · no charge"
			if phaseLabel.Text~=nextLabel then phaseLabel.Text=nextLabel end
		end
	end
	local function result()
		footer:ClearAllChildren();phaseLabel=nil
		local entry=pool[itemIndex]
		local confirm=state=="Confirm"
		header.Text=confirm and "Confirm quicksell" or "Reward"
		local qname=entry[1]
		local serial=string.format("  #%03d",receipt)
		readout(footer,"ItemName",qname..serial,9,0,middle-18,brief and 23 or 30,22,white,Enum.Font.SourceSansBold)
		local info=confirm and ("Sell for "..entry[3].." Case-Bux?  •  Mock") or labels[entry[2]].."  •  "..entry[3].." mock RAP"
		readout(footer,"Amount",info,8,brief and 21 or 28,middle-16,brief and 21 or 25,16,brights[entry[2]])
		local half=math.floor((middle-24)/2)
		local k=receipt
		if confirm then
			key(footer,"CancelSale","Cancel",8,footerH-53,half,48,C("244453"),white,function()
				if active("Confirm") and receipt==k then state="Reward";event();showReward() end
			end)
			key(footer,"ConfirmSale","Quicksell",middle-8-half,footerH-53,half,48,C("A6332A"),white,function()
				if active("Confirm") and receipt==k then award("Quicksold") end
			end)
		else
			key(footer,"Keep","Keep",8,footerH-53,half,48,green,C("08271C"),function()
				if active("Reward") and receipt==k then award("Kept") end
			end)
			key(footer,"Quicksell","Quicksell…",middle-8-half,footerH-53,half,48,C("244453"),white,function()
				if active("Reward") and receipt==k then state="Confirm";event();showReward() end
			end)
		end
	end
	showReward=function()
		apply(latest or OpeningMotion.Sample(index,OpeningMotion.Duration(index,false),false))
		result()
	end
	if isOpening then
		phaseLabel=readout(footer,"Phase",locks[index],8,0,middle-16,brief and 38 or 42,17,subtle)
		key(footer,"Skip","Skip",8,footerH-53,middle-16,48,C("244453"),white,function() if animation then animation:Skip() end end)
		applyFrame=apply
		apply(latest or OpeningMotion.Sample(index,0,reduced()))
	else
		showReward()
	end
end

