-- Daily lives outside the navigation rail. Wallet credit comes only from StateDelta.
(function()
	local paper, textInk, muted, mint, plum = C("FCFBF6"), C("213348"), C("46576B"), C("A6ECC5"), C("DCCDFB")
	local last, arrived, sending, withheld = nil, 0, false, false
	local toastUntil, toastText, lastCellKey = 0, "", ""
	local chip=button(root,"DailyButton")
	chip.ZIndex=18;chip.AnchorPoint=Vector2.new(1,0);chip.BackgroundColor3=plum;chip.BackgroundTransparency=.09
	local function round(o,r) local u=Instance.new("UICorner");u.CornerRadius=UDim.new(0,r);u.Parent=o end
	round(chip,4)
	local chipText=label(chip,"Title","DAILY","head",16,textInk)
	chipText.Size=UDim2.fromScale(1,1)
	local badge=frame(chip,"Claimable",C("36865D"),0);round(badge,5);box(badge,3,3,8,8)
	local backdrop=button(root,"DailyDismiss")
	backdrop.BackgroundTransparency=.92;backdrop.BackgroundColor3=textInk
	backdrop.ZIndex=82;backdrop.Size=UDim2.fromScale(1,1);backdrop.Visible=false
	local panel=frame(root,"DailyRewards",paper,.02)
	panel.BackgroundColor3=paper;panel.ZIndex=83;panel.Visible=false;panel.Active=true
	panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.48);round(panel,5)
	local border=Instance.new("UIStroke");border.Thickness=1;border.Color=C("A3B0BD");border.Parent=panel
	local scaling=Instance.new("UIScale");scaling.Parent=panel
	local strip=frame(panel,"CalendarRibbon",plum,.08)
	crease(strip,19,.77,C("F0E9FC"),plum)
	local title=label(panel,"Title","DAILY REWARDS","head",23,textInk,Enum.TextXAlignment.Left)
	local streak=label(panel,"Streak","", "bold",12,muted,Enum.TextXAlignment.Left)
	local close=button(panel,"Close");close.BackgroundColor3=C("E3E7EB");close.BackgroundTransparency=.18;round(close,3)
	local closeText=label(close,"Glyph","×","bold",20,textInk);closeText.Size=UDim2.fromScale(1,1)
	local cards={}
	for i,value in ipairs(NetProtocol.DailyCaseBux) do
		local t=frame(panel,"Day"..i,C("E4EBF0"),.08);round(t,3)
		local d=label(t,"Day","DAY "..i,"bold",11,muted)
		d.Size=UDim2.new(1,0,.40,0)
		local amount=label(t,"CaseBux","", "head",17,textInk)
		amount.Text=compact(value);amount.Position=UDim2.fromScale(0,.37);amount.Size=UDim2.new(1,0,.58,0)
		local rule=frame(t,"ClaimMarker",C("43795E"),0)
		rule.Position=UDim2.new(0,0,1,-3);rule.Size=UDim2.new(1,0,0,3)
		cards[i]={tile=t,rule=rule,day=d}
	end
	local info=label(panel,"Reward","", "bold",12,muted,Enum.TextXAlignment.Left)
	info.TextWrapped=true
	local claim=button(panel,"Claim");claim.BackgroundTransparency=0;round(claim,4)
	local claimText=label(claim,"Action","CLAIM", "head",17,textInk);claimText.Size=UDim2.fromScale(1,1)
	local function draw()
		local ready=last~=nil
		local now=ready and math.floor(last.serverUnix+math.max(0,os.clock()-arrived)) or 0
		local day,available,current,step,amount=NetProtocol.dailyView(ready and last.lastDay or -1, ready and last.streak or 0,now)
		available=ready and available
		badge.Visible=available
		chip.Visible=ready and not withheld and not panel.Visible
		if not panel.Visible then return end
		local key=tostring(step)..":"..tostring(available)
		if key~=lastCellKey then
			lastCellKey=key
			for i,q in ipairs(cards) do
				local filled=i<step or (i==step and not available)
				q.tile.BackgroundColor3=(i==step and available) and C("B0E8D0") or i==7 and C("F9E1AB") or filled and C("D9E7DD") or C("E6EBF1")
				q.rule.Visible=filled or i==step
				q.rule.BackgroundColor3=filled and C("539076") or C("68589A")
				q.day.Text="DAY "..i..(filled and " ✓" or "")
			end
		end
		streak.Text=string.format("%d-day streak  ·  Case-Bux",current)
		claim.Active=available and not sending and not resyncLocked
		claim.Selectable=claim.Active
		claim.BackgroundColor3=claim.Active and mint or C("E1E5E9")
		claimText.Text=sending and "COLLECTING…" or available and "CLAIM" or "COLLECTED"
		local left=math.max(0,((ready and math.max(day,last.lastDay) or day)+1)*86400-now)
		local formatted=string.format("%d:%02d:%02d",math.floor(left/3600),math.floor(left/60)%60,left%60)
		if os.clock()<toastUntil then info.Text=toastText
		elseif available then info.Text="Today: +"..compact(amount).." Case-Bux"
		else info.Text="Next claim in "..formatted end
	end
	local function show(v)
		panel.Visible=v;backdrop.Visible=v;lastCellKey=""
		draw()
	end
	settings.dailyState=function(s)
		if type(s.serverUnix)~="number" or type(s.streak)~="number" or type(s.lastDay)~="number" then return end
		last=s;arrived=os.clock();draw()
	end
	settings.dailyLayout=function(w,h,blocked)
		withheld=blocked
		if blocked and panel.Visible then show(false) end
		local scaleValue=math.clamp((settings.model:get("uiScale") or 100)/100,.9,1.15)
		local W=math.min(394,math.max(160,(w-16)/scaleValue))
		local H=214
		local applied=math.min(scaleValue,math.max(.35,(h-12)/H))
		scaling.Scale=applied;panel.Size=UDim2.fromOffset(W,H)
		chip.Position=UDim2.new(1,-7,0,w<450 and 31 or 6)
		chip.Size=UDim2.fromOffset(math.round(62*scaleValue),math.round(34*scaleValue))
		box(strip,1,1,W-2,37);box(title,12,0,W-72,37);box(close,W-43,2,40,34)
		box(streak,12,39,W-24,21)
		local col=(W-24-3*5)/4
		for i,q in ipairs(cards) do
			local row=i>4 and 1 or 0
			local colId=(i-1)%4
			local span=i==7 and 2*col+5 or col
			box(q.tile,12+colId*(col+5),63+row*47,span,43)
		end
		box(info,12,160,W-141,44);box(claim,W-124,160,112,43)
		draw()
	end
	claim.Activated:Connect(function()
		if not claim.Active or sending or not panel.Visible or not last or resyncLocked then return end
		local _,can=NetProtocol.dailyView(last.lastDay,last.streak,math.floor(last.serverUnix+math.max(0,os.clock()-arrived)))
		if not can then return end
		sending=true;draw()
		sendIntent("ClaimDaily",{}, {callback=function(ack)
			sending=false
			if ack.ok and ack.code~=NetProtocol.Codes.DUPLICATE_IGNORED then
				toastText=last and last.paid and ("Collected +"..compact(last.paid).." Case-Bux!") or "Daily reward collected!";toastUntil=os.clock()+2
				if panel.Visible then
					play(s1)
					if not reduced() then
						info.TextTransparency=.45
						tween(info,{TextTransparency=0},.18)
					end
				end
			elseif not ack.ok then
				toastText=ack.message or "Not collected.";toastUntil=os.clock()+3
			end
			draw()
		end})
	end)
	chip.Activated:Connect(function()
		if not withheld and last then play(s2);show(true) end
	end)
	close.Activated:Connect(function() show(false) end)
	backdrop.Activated:Connect(function() show(false) end)
	settings.dailyLayout(root.AbsoluteSize.X,root.AbsoluteSize.Y,false)
	task.spawn(function()
		while sf.Parent do task.wait(1); if sf.Parent and last then draw() end end
	end)
end)()

