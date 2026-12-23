local function glowFx(p,c,n)
	-- A few directional filings follow the physical hinge and the metal catches.
	-- Upper tiers get distinct brass / amethyst / copper reflections on the winning beat.
	local grains={}
	local count=({6,7,8,9,12,14,16})[n]
	local glint=if n==5 then C("E79D13") elseif n==6 then C("AC53FA") else C("FF8B16")
	for j=1,count do
		local t=j*.618034%1
		local hot=n>=5 and j%3==1
		local hue=hot and glint or c:Lerp(white,t*.32)
		local flake=frame(p,"Outwash",hue,1)
		flake.Visible=false
		grains[j]={dot=flake,k=t,side=j%2==0 and 1 or -1,hot=hot,delay=(j%4)*.047}
	end
	return function(f,mx,my,width,height)
		local s=f.settle or 0
		local wink=not f.reduced and s>0 and s<1 and n>=5
		local spark=not f.reduced and (f.spark or 0)>.005
		local d=math.min(width*.76,height)
		for j,g in ipairs(grains) do
			local dot,h,side=g.dot,g.k,g.side
			dot.Visible=not not (spark or wink and g.hot)
			if dot.Visible then
				local t=math.clamp(((wink and s or f.lift)-g.delay)/(1-g.delay),0,1)
				local x=mx+d*side*(.035+.10*h+(.15+.18*h)*(2*t-t*t))
				local y=my-d*((.25+.26*(1-h))*t-.12*t*t)
				local l=math.clamp(math.round(d*(g.hot and .016 or .012)),2,4)
				local a=math.clamp(f.spark*(.77+.21*h)*math.min(1,t*8),0,.94)
				if wink then
					x=mx+d*side*(.34+.12*t)
					y=my+d*((h-.5)*.64-.06*t)
					a=.92*math.sin(t*math.pi)
				end
				box(dot,math.round(x),math.round(y),l,l+math.round((g.hot and 2.3 or 1)*l*(1-t)))
				dot.Rotation=side*(18+38*h+53*t)
				dot.BackgroundTransparency=1-a
			end
		end
	end
end
-- The colored stock is continuous, with a shallow light band behind each miniature.
local fields={
	{"1A86EE","54BCFF","1678DE"}, {"09A867","46E8A5","05985C"},
	{"ED2450","FF7076","D61B35"}, {"FFA710","FFE65A","F19C07"},
	{"111827","505277","151D2A"}, {"7626D3","B779FF","7829D8"},
	{"EA4B0D","FFAB39","DC4A10"},
}
local function marker(p,above)
	local pin=frame(p,above and "TopPin" or "BottomPin",C("6A4715"),0)
	local brass=frame(pin,"Brass",C("FFCE22"),0)
	pin.Visible=false
	return function(mx,y,reach)
		pin.Visible=reach>=6
		if not pin.Visible then return end
		box(pin,mx-3,above and y-reach+4 or y-4,6,reach)
		box(brass,1,1,4,reach-2)
	end
end
local function makeRibbon(p,w,midY,room,middle)
	local group=frame(p,"TicketRibbon",night,1)
	scale(group,0,0,1,1)
	group.Visible=false
	local chip=2*math.floor(math.clamp(math.min(w/4.80,room*.64,125*pref/100),36,150)/2)
	local finalSize=math.floor(math.min(middle,room)*.995)
	local full=math.min(w,9*chip)
	local mx=math.floor(w/2)
	local mask=frame(group,"Reel",night,1);mask.ClipsDescendants=true
	local belt=frame(mask,"Ribbon",night,1)
	box(belt,0,0,#ticket*chip,chip)
	local hero,heroArt,lens
	local slips={}
	for j,draw in ipairs(ticket) do
		local i=draw
		-- Leave the outcome untouched; avoid twins immediately flanking it.
		if j~=winner and i==itemIndex and math.abs(j-winner)<=2 then i=j==20 and 3 or 1+(i+j)%7 end
		local palette=fields[pool[i][2]]
		local slip=edge(belt,"Preview"..j,C("FFFFFF"),(j-1)*chip,0,chip,chip)
		slips[j]=slip
		local pigment=Instance.new("UIGradient")
		pigment.Name="Rarity"
		pigment.Rotation=80
		pigment.Color=ColorSequence.new({
			ColorSequenceKeypoint.new(0,C(palette[1])),
			ColorSequenceKeypoint.new(.42,C(palette[2])),
			ColorSequenceKeypoint.new(1,C(palette[3])),
		})
		pigment.Parent=slip
		local art=frame(slip,"Art",ink,1)
		box(art,1,1,chip-2,chip-2);itemView(art,i)
		if j==winner then
			hero,heroArt=slip,art
			lens=art:FindFirstChild("SampleAccessory")
			slip.ZIndex=2
		end
	end
	local upper,lower=marker(group,true),marker(group,false)
	local reach=math.floor((room-chip)/2)+2
	local center=(winner-.5)*chip
	-- No change of viewport at the payout. The paper, center point and artwork stay put.
	return function(f,feed,t)
		group.Visible=feed>0 or t>0
		if not group.Visible then return 0 end
		local r=f.reel or 0
		local open=feed*(1-t)
		local rw=math.round((full+(middle-full)*t)*(.17+.83*feed))
		local rh=math.round((chip+(room-chip)*t)*(.32+.68*feed))
		local clipY=math.round(midY-rh/2)
		box(mask,math.round((w-rw)/2),clipY,rw,rh)
		local pos=(5.5+(winner-6)*r)*chip
		belt.Position=UDim2.new(.5,-math.round(pos),.5,-chip/2)
		local grow=math.round((middle-chip)*t/2)
		local heroW=chip+2*grow
		if t>0 then
			local art=math.round(chip-2+(finalSize-chip+2)*t)
			box(hero,center-heroW/2,-math.round((rh-chip)/2),heroW,rh)
			box(heroArt,math.round((heroW-art)/2),math.round((rh-art)/2),art,art)
			hero.BackgroundTransparency=t
			-- Departing tickets slide apart rather than showing through the winner.
			for j,slip in ipairs(slips) do
				if j~=winner then
					slip.Visible=t<1 and math.abs(j-winner)<=5
					if slip.Visible then slip.Position=UDim2.fromOffset((j-1)*chip+(j>winner and grow or -grow),0) end
				end
			end
			if lens then
				lens.LightDirection=Vector3.new(.53-.63*t,-.86,.74+.19*t)
				lens.Ambient=C("CCD4E0"):Lerp(C("ADBCCD"),t*.70)
			end
		end
		local stick=math.round(reach*open)
		upper(mx,clipY,stick);lower(mx,clipY+rh,stick)
		return math.max(0,rw-middle)
	end
end
renderStage=function(w,h)
	panel.BackgroundColor3=night;panel.BackgroundTransparency=1
	local brief=h<283
	local middle=math.min(w,math.floor(435*pref/100))
	local ox=math.floor((w-middle)/2)
	local footerH=brief and 84 or 94
	local y=h-footerH
	local headH=brief and 48 or 60
	local room=y-headH
	local c=brights[index]
	local metal=index>=5 and (({C("E7A816"),C("9341EA"),C("F57717")})[index-4]) or paints[index]
	local housing=edge(panel,"PrizeHousing",C("FFFFFF"),ox,0,middle,h,.04)
	local paperFace=facetPaper(housing,middle,h,metal)
	scale(paperFace,0,0,1,1)
	local top=edge(panel,"OpeningTitle",night,ox,0,middle,headH,1)
	local header=readout(top,"Name",names[index].." Case",47,1,middle-94,headH-3,brief and 27 or 36,registerInks[index],Enum.Font.SourceSansBold)
	local cap=brief and 16 or 20
	local kicker=readout(top,"Unboxed","YOU UNBOXED...",47,1,middle-94,cap,cap,C("334052"),Enum.Font.SourceSansBold)
	local itemName=readout(top,"ItemName",pool[itemIndex][1],45,cap,middle-90,headH-cap,brief and 28 or 37,C("0F1F2D"),Enum.Font.SourceSansBold)
	itemName.TextTransparency=1;kicker.TextTransparency=1
	local dismiss=cross(top,"CloseCases",middle-48,0,C("A0253D"),C("FFFFFF"),close)
	local bed=edge(panel,"ModelStage",metal,ox,headH,middle,room,1)
	local bx,by,bw,bh=ox+1,headH,middle-2,room
	local bench=frame(panel,"ModelBench",ink,1)
	box(bench,bx,by,bw,bh)
	local isOpening=active("Opening")
	local pose,setLight
	if isOpening then pose,setLight=mountCase(bench,index,true,true,function() return active("Opening") end,true) end
	local renderRibbon=makeRibbon(panel,w,headH+room/2,room,middle)
	local particles=glowFx(panel,metal,index)
	local footer=edge(panel,"Result",night,ox,y,middle,footerH,1)
	local phaseLabel
	local function apply(f)
		local reveal=f.reduced and (f.reward>.5 and 1 or 0) or (f.settle or 0)
		local open=f.reduced and reveal or math.clamp((f.reelFrame or 0)/.125,0,1)
		local feed=open*open*(3-2*open)
		local moving=feed<1 and reveal==0
		bed.Visible=moving;bench.Visible=moving
		if moving and pose then
			local j=math.round((f.shake or 0)*(1+index*.41))
			local pulse=f.light or 0
			box(bench,bx+j,by+math.round(room*.05*feed),bw,bh)
			bed.BackgroundTransparency=1
			local art=bench:FindFirstChild("AuthoredCase") or bench:FindFirstChild("CaseModel")
			if art then
				art.ImageTransparency=feed
				art.Ambient=C("9AA7B8"):Lerp(metal:Lerp(white,.64),pulse*.9)
				art.LightDirection=Vector3.new(.56-pulse*1.15,-.84-.17*pulse,.8+.18*pulse)
			end
			pose(f)
			setLight(pulse,c:Lerp(white,.35))
		end
		local extra=renderRibbon(f,feed,reveal)
		box(housing,math.floor((w-middle-extra)/2),0,middle+extra,h)
		particles(f,bx+bw*.5,by+bh*.55,bw,bh)
		header.TextTransparency=math.clamp(reveal*4,0,1)
		itemName.TextTransparency=1-math.clamp((reveal-.18)/.60,0,1)
		kicker.TextTransparency=1-math.clamp((reveal-.15)/.55,0,1)
		if phaseLabel then
			local nextLabel=feed<.34 and locks[index] or "Preview only  ·  No charge"
			if phaseLabel.Text~=nextLabel then phaseLabel.Text=nextLabel end
			phaseLabel.TextTransparency=reveal
		end
	end
