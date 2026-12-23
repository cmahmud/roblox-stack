-- The scene's four faces are physical, interactive surfaces. Page six entries at a time rather than mounting 200 portraits.
local players=game:GetService("Players")
local user=players.LocalPlayer
local playerGui=user:WaitForChild("PlayerGui")
local http=game:GetService("HttpService")
local source=game:GetService("ReplicatedStorage"):WaitForChild("CCGlobalRanks",30)
if not source then return end
local paper=Color3.fromRGB(245,244,238)
local ink=Color3.fromRGB(44,47,53)
local quiet=Color3.fromRGB(93,96,99)
local defs={
	Cash={"CASE-BUX",Color3.fromRGB(116,181,140)},
	RAP={"INVENTORY RAP",Color3.fromRGB(103,156,193)},
	Rebirths={"REBIRTHS",Color3.fromRGB(174,140,200)},
	Tix={"TIX",Color3.fromRGB(219,173,90)},
}
local bindings={}
local function make(class,parent,props)
	local i=Instance.new(class)
	for k,v in pairs(props) do i[k]=v end
	i.Parent=parent
	return i
end
local function label(parent,t,x,y,w,h,size,font,color,align)
	return make("TextLabel",parent,{Text=t,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),TextSize=size,
		Font=font,TextColor3=color,TextXAlignment=align or Enum.TextXAlignment.Left,BackgroundTransparency=1,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function rect(p,x,y,w,h,c)
	return make("Frame",p,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=c,BorderSizePixel=0})
end
local function format(s)
	if #s<7 then
		local q=s:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
		return q
	end
	local group=math.floor((#s-1)/3)
	local digits=#s-group*3
	local tail=s:sub(digits+1,digits+1)
	return s:sub(1,digits)..(tail~="0" and "."..tail or "")..({"K","M","B","T","QD","QN"})[group]
end
local function attach(part)
	if not part:IsA("BasePart") or not defs[part.Name] or not part.Parent or part.Parent.Name~="CC23RankFaces" then return end
	local stat=part.Name
	if bindings[part] then return end
	local title,accent=defs[stat][1],defs[stat][2]
	local gui=make("SurfaceGui",playerGui,{Name="CC23Rank_"..stat,Adornee=part,Face=Enum.NormalId.Front,CanvasSize=Vector2.new(620,660),
		LightInfluence=0.12,Brightness=1.4,MaxDistance=75,AlwaysOnTop=false,Active=true,ResetOnSpawn=false})
	local canvas=rect(gui,0,0,620,660,paper);canvas.ClipsDescendants=true
	local top=rect(canvas,0,0,620,108,Color3.fromRGB(45,54,62))
	rect(top,0,0,12,108,accent)
	local facet=rect(top,525,-103,150,225,Color3.fromRGB(65,75,83));facet.Rotation=36
	label(top,"SIGNAL PIER  /  RECORDS",26,8,400,32,22,Enum.Font.GothamMedium,Color3.fromRGB(225,228,228))
	label(top,title,23,38,570,60,47,Enum.Font.Highway,Color3.fromRGB(255,255,252))
	local slots={}
	for index=1,6 do
		local row=rect(canvas,0,113+(index-1)*78,620,77,index%2==0 and Color3.fromRGB(235,235,230) or paper)
		local mark=rect(row,0,0,7,77,accent)
		local rank=label(row,"",16,0,57,77,26,Enum.Font.GothamBold,quiet,Enum.TextXAlignment.Center)
		local head=make("ImageLabel",row,{Position=UDim2.fromOffset(82,7),Size=UDim2.fromOffset(63,63),BackgroundTransparency=1})
		local who=label(row,"",157,0,280,77,32,Enum.Font.Highway,ink)
		local num=label(row,"",437,0,158,77,29,Enum.Font.GothamBold,ink,Enum.TextXAlignment.Right)
		slots[index]={row,mark,rank,head,who,num}
	end
	local empty=label(canvas,"",16,250,588,90,27,Enum.Font.GothamMedium,quiet,Enum.TextXAlignment.Center)
	local bar=rect(canvas,0,585,620,75,Color3.fromRGB(221,223,219))
	local status=label(bar,"",20,7,282,61,25,Enum.Font.Highway,ink)
	local function button(t,x)
		return make("TextButton",bar,{Text=t,Position=UDim2.fromOffset(x,7),Size=UDim2.fromOffset(78,59),Font=Enum.Font.GothamBold,
			TextSize=28,TextColor3=ink,BackgroundColor3=paper,BorderSizePixel=0,AutoButtonColor=true})
	end
	local prev=button("‹",309);local indicator=label(bar,"1 / 1",387,6,127,60,25,Enum.Font.GothamBold,ink,Enum.TextXAlignment.Center)
	local nextPage=button("›",517)
	local page,rows=1,{}
	local function paint()
		local pages=math.max(1,math.ceil(#rows/6));page=math.clamp(page,1,pages)
		local state=source:GetAttribute(stat.."State") or "Loading"
		for i,v in ipairs(slots) do
			local idx=(page-1)*6+i;local entry=rows[idx]
			v[1].Visible=entry~=nil
			if entry then
				local id=tonumber(entry.id)
				v[2].Visible=id==user.UserId
				v[1].BackgroundColor3=id==user.UserId and paper:Lerp(accent,.28) or (i%2==0 and Color3.fromRGB(235,235,230) or paper)
				v[3].Text=tostring(idx);v[5].Text=entry.n;v[6].Text=format(entry.v)
				local uri=id and id>0 and ("rbxthumb://type=AvatarHeadShot&id="..entry.id.."&w=150&h=150") or ""
				if v[4].Image~=uri then v[4].Image=uri end
			else v[4].Image="" end
		end
		empty.Visible=#rows==0
		empty.Text=state=="Loading" and "Gathering the rankings…" or ((state=="Global" or state=="Studio session") and "No ranks recorded yet" or "Rankings will refresh shortly")
		status.Text=state=="Global" and "GLOBAL  /  TOP 50" or state
		prev.Active=page>1;prev.TextTransparency=page>1 and 0 or .55
		nextPage.Active=page<pages;nextPage.TextTransparency=page<pages and 0 or .55
		indicator.Text=tostring(page).." / "..tostring(pages)
	end
	local function reload()
		local raw=source:GetAttribute(stat)
		if raw then
			local ok,value=pcall(function() return http:JSONDecode(raw) end)
			if ok and type(value)=="table" then rows=value end
		end
		paint()
	end
	prev.Activated:Connect(function() if page>1 then page-=1;paint() end end)
	nextPage.Activated:Connect(function() if page*6<#rows then page+=1;paint() end end)
	local valueConn=source:GetAttributeChangedSignal(stat):Connect(reload)
	local stateConn=source:GetAttributeChangedSignal(stat.."State"):Connect(paint)
	bindings[part]=function()
		valueConn:Disconnect();stateConn:Disconnect();gui:Destroy();bindings[part]=nil
	end
	reload()
end
-- The plaza is anchored but can stream out. Keep no object connections or UI for streamed-out faces.
workspace.DescendantAdded:Connect(attach)
workspace.DescendantRemoving:Connect(function(d) local dispose=bindings[d]; if dispose then dispose() end end)
local hall=workspace:FindFirstChild("CCWorld04EastHall")
local folder=hall and hall:FindFirstChild("CC23RankFaces")
if folder then for _,p in ipairs(folder:GetChildren()) do attach(p) end end

