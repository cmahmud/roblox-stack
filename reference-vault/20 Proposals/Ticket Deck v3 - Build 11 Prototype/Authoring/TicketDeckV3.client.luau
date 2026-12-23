-- Ticket Deck v3: local prototype only. No economy, persistence, remotes, purchases, or new assets.
local Players=game:GetService("Players")
local GuiService=game:GetService("GuiService")
local UIS=game:GetService("UserInputService")
local TS=game:GetService("TweenService")
local ContentProvider=game:GetService("ContentProvider")
local lp=Players.LocalPlayer
local pg=lp:WaitForChild("PlayerGui")
local rgb=Color3.fromRGB
local C=Color3.fromHex
local tone=C("101A24")
local ink=C("08141E")
local white=C("F6F1E7")
local green=C("3DEC9C")
local gold=C("FFD470")
local subtle=C("BED1D4")
local fonts={body=Enum.Font.GothamMedium, bold=Enum.Font.GothamBold, head=Enum.Font.Oswald, number=Enum.Font.Code}
local names={"Click for Case-Bux","Inventory","Cases","Trade","Shop","Upgrades","Marketplace","Rebirth"}
local keys={"Click","Inventory","Cases","Trade","Shop","Upgrades","Marketplace","Rebirth"}
local shorter={"CLICK","INVENTORY","CASES","TRADE","SHOP","UPGRADES","MARKET","REBIRTH"}
local tiny={"CLICK","INV.","CASES","TRADE","SHOP","UPGR.","MARKET","REBIRTH"}
local full={"CLICK","INVENTORY","CASES","TRADE","SHOP","UPGRADES","MARKETPLACE","REBIRTH"}
local colors={green,C("F4B932"),C("FF6D56"),C("42BCFF"),C("A1E463"),C("F878B9"),C("C394FF"),C("43E2CF")}
local notes={
	"See the collection at a glance. The real inventory is not wired in this build.",
	"The seven cases will live here. Opening and rewards are disabled in this prototype.",
	"Compare offers without leaving the world. No trades can be sent or accepted here.",
	"Browse a future storefront. No Robux prompts, purchases or real items.",
	"See where progression will live. This preview does not change click power.",
	"A place for player listings. No buying, selling or balances are connected.",
	"Future rebirth details will appear here. This preview never resets anything."
}
local sf=Instance.new("ScreenGui")
sf.Name="TicketDeckV3"
sf.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets
sf.ResetOnSpawn=false
sf.DisplayOrder=10
sf.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
sf.Parent=pg
pg.ScreenOrientation=Enum.ScreenOrientation.Sensor
sf:SetAttribute("Balance",10000)
sf:SetAttribute("Tix",36)
sf:SetAttribute("Selected","")
sf:SetAttribute("WalletPlacement","Docked")
sf:SetAttribute("SoundEnabled",true)
local repaint={}
local function frame(parent,n,co,alpha)
	local f=Instance.new("Frame")
	f.Name=n;f.BackgroundColor3=co or ink;f.BackgroundTransparency=alpha or 0
	f.BorderSizePixel=0;f.Active=false;f.Parent=parent
	return f
end
local function box(o,x,y,w,h)
	o.Position=UDim2.fromOffset(x,y);o.Size=UDim2.fromOffset(w,h)
end
local function scale(o,x,y,w,h)
	o.Position=UDim2.fromScale(x,y);o.Size=UDim2.fromScale(w,h)
end
local function bar(o,x,y,w,h,c,a)
	local f=frame(o,"Detail",c,a);scale(f,x,y,w,h);return f
end
local function label(parent,n,value,selectedFont,size,col,align)
	local t=Instance.new("TextLabel")
	t.Name=n;t.BackgroundTransparency=1;t.BorderSizePixel=0;t.Active=false
	t.Text=value;t.Font=fonts[selectedFont];t.TextSize=size;t.TextColor3=col or white
	t.TextXAlignment=align or Enum.TextXAlignment.Center
	t.Parent=parent
	return t
end
local function button(parent,n)
	local b=Instance.new("TextButton");b.Name=n;b.BackgroundTransparency=1;b.BorderSizePixel=0
	b.AutoButtonColor=false;b.Text="";b.Active=true;b.Selectable=true;b.Parent=parent;return b
end
local function bevel(parent,color,op)
	local f=frame(parent,"Smoked enamel",color,op)
	f.Size=UDim2.fromScale(1,1)
	local cut=Instance.new("UICorner");cut.CornerRadius=UDim.new(0,4);cut.Parent=f
	return f
end
local function tx(parent,id,x,y,size,p,d,h,i)
	local f=frame(parent,"EtchedArtwork",ink,1);box(f,x,y,size,size)
	local function R(a,b,w,height,cc) return bar(f,a/24,b/24,w/24,height/24,cc or p) end
	local function L(a,b,c,e,w,co)
		local dx,dy=c-a,e-b
		local l=R((a+c)/2,(b+e)/2,math.sqrt(dx*dx+dy*dy)+.45,w,co)
		l.AnchorPoint=Vector2.new(.5,.5);l.Rotation=math.deg(math.atan2(dy,dx))
	end
	if id==1 then
		R(8,6,4,12);R(9,5,2,2,h);R(12,11,3,8);R(15,12,3,8);R(18,14,3,4);L(4,13,10,20,4)
		R(9,16,10,5);R(10,20,8,3,d);R(10,20,8,1,h);R(12,11,1,4,d);R(15,12,1,3,d);L(3,4,6,7,2,h);L(14,6,18,3,2,h)
	elseif id==2 then
		R(8,1,8,3,h);R(10,3,4,2,i);R(5,5,14,16,d);R(7,4,10,2);R(4,7,16,12);R(2,12,2,7,d);R(20,12,2,7,d)
		R(6,7,12,2,h);R(7,12,10,7,i);R(8,15,8,3,d);R(8,13,8,1,h);R(14,13,1,3,h)
	elseif id==3 then
		R(8,2,8,4);R(10,4,4,2,i);R(3,6,18,15,d);R(1,8,22,11);R(3,6,18,2);R(3,7,18,1,h)
		R(1,11,22,2,i);R(3,17,18,2,d);for _,a in ipairs({5,16}) do R(a,10,3,5,i);R(a+1,11,1,3,h) end
	elseif id==4 then
		R(3,6,15,4);R(3,6,13,1,h);L(15,3,21,8,3);L(21,8,15,13,3)
		R(6,14,15,4);R(8,17,13,1,d);L(9,11,3,16,3);L(3,16,9,21,3)
	elseif id==5 then
		R(4,8,16,13,d);R(5,12,14,9);R(7,14,5,4,i);R(14,14,3,7,i);R(4,3,16,4);R(4,3,16,1,h)
		R(2,6,20,4);for _,a in ipairs({3,10,17}) do R(a,9,4,3);R(a,6,4,3,h) end
		R(8,6,2,5,d);R(14,6,2,5,d)
	elseif id==6 then
		for _,a in ipairs({4,12}) do
			L(3,a+8,12,a+1,4,d);L(12,a+1,21,a+8,4,d);L(3,a+6,12,a,4);L(12,a,21,a+6,4);L(5,a+4,12,a-1,1,h)
		end
	elseif id==7 then
		R(7,3,14,17,d);R(7,3,13,15);L(8,5,2,11,4);L(2,11,8,17,4);R(3,8,7,7);R(5,9,4,4,i)
		R(6,10,2,2,h);R(11,12,2,4,i);R(14,9,2,7,i);R(17,6,2,10,i);R(8,3,11,1,h)
	elseif id==8 then
		L(19,8,14,4,3);L(14,4,8,4,3);L(8,4,4,9,3);L(4,9,4,15,3);L(4,15,9,20,3);L(9,20,16,20,3)
		L(16,20,21,15,3,h);R(19,3,3,8);R(14,8,8,3);R(10,9,3,8,h);R(8,12,7,2,h)
	elseif id==9 then
		R(4,3,19,12,d);R(6,3,15,1,h);R(1,7,20,14,d);R(1,6,20,13);R(3,8,16,9,i)
		R(4,9,14,7);R(9,9,4,7,i);R(8,10,6,5,i);R(7,11,8,3,i);R(10,11,2,3,h);R(1,6,20,1,h)
	else
		R(3,5,18,16,d);R(3,4,18,15);R(1,6,22,4);R(1,13,22,4);R(4,4,16,1,h);R(5,8,9,2,i);R(8,10,3,6,i)
		for a=6,15,3 do R(16,a,1.5,2,i) end;R(19,8,1,7,d)
	end
	return f
end
local function art(parent,id,col,ground)
	return tx(parent,id,0,0,24,col,col:Lerp(ink,.60),col:Lerp(white,.52),ground or ink)
end
local root=frame(sf,"SafeCanvas",ink,1);root.Size=UDim2.fromScale(1,1)
local deck=frame(root,"Deck",ink,1);bevel(deck,tone,.54)
bar(deck,.012,.94,.976,.018,C("91A8B3"),.68)
local wal=frame(root,"Wallet",ink,1)
local paper=bevel(wal,C("101B27"),.17)
bar(paper,.035,.05,.93,.024,C("9FB2B1"),.52)
bar(paper,.035,.91,.93,.018,C("6C9D90"),.57)
local workTick={}
for i=1,6 do workTick[i]=bar(wal,.60,.16+i*.098,.004,.046,C("96ADA8"),.19) end
local bill=art(wal,9,green,C("101B27"))
local ticket=art(wal,10,gold,C("101B27"))
local bx=label(wal,"CaseBux","CASE-BUX","bold",10,green,Enum.TextXAlignment.Left)
local ti=label(wal,"Tix","TIX","bold",10,gold,Enum.TextXAlignment.Left)
local bval=label(wal,"Balance","10,000","number",26,white,Enum.TextXAlignment.Right)
local tval=label(wal,"Tickets","36","number",23,gold,Enum.TextXAlignment.Right)
local grip=button(wal,"MoveWallet")
for j=1,3 do bar(grip,.43,.28+j*.10,.14,.062,subtle,.24) end
local credit=label(wal,"Minted","+10","number",16,green);credit.TextStrokeColor3=ink;credit.TextStrokeTransparency=.12;credit.Visible=false
local tray=frame(root,"MenuTray",ink,1);tray.Visible=false
local trayGroup=Instance.new("CanvasGroup");trayGroup.Name="Reveal";trayGroup.BackgroundTransparency=1;trayGroup.Size=UDim2.fromScale(1,1);trayGroup.Parent=tray
local paper2=bevel(trayGroup,C("111D2B"),.06)
local trayRule=bar(paper2,.032,.062,.936,.012,colors[3],0)
local trayK=label(trayGroup,"Kicker","TICKET DECK  /  PREVIEW","bold",9,subtle,Enum.TextXAlignment.Left)
local trayH=label(trayGroup,"Chapter","CASES","head",32,white,Enum.TextXAlignment.Left)
local trayD=label(trayGroup,"Description","","body",13,subtle,Enum.TextXAlignment.Left);trayD.TextWrapped=true;trayD.TextYAlignment=Enum.TextYAlignment.Top
local trayGlyph=frame(trayGroup,"ChapterSeal",ink,1)
local close=button(trayGroup,"Close")
local closeMark=label(close,"Mark","×","bold",23,white);scale(closeMark,0,0,1,1)
local s1=Instance.new("Sound");s1.Name="MintClick";s1.SoundId="rbxasset://sounds/volume_slider.ogg";s1.Volume=.27;s1.PlaybackSpeed=1.18;s1.Parent=sf
local s2=Instance.new("Sound");s2.Name="MenuLatch";s2.SoundId=s1.SoundId;s2.Volume=.15;s2.PlaybackSpeed=.74;s2.Parent=sf
task.spawn(function() pcall(function() ContentProvider:PreloadAsync({s1,s2}) end);sf:SetAttribute("AudioLoaded",s1.IsLoaded and s2.IsLoaded) end)
local lastSound=0
local function play(s)
	if not sf:GetAttribute("SoundEnabled") or os.clock()-lastSound<.07 then return end
	lastSound=os.clock();s.TimePosition=0;s:Play()
end
local function reduced()
	return GuiService.ReducedMotionEnabled or sf:GetAttribute("ReducedMotion")==true
end
local pending=setmetatable({},{__mode="k"})
local function tween(o,props,sec,style)
	local a=pending[o];if a then a:Cancel() end
	if reduced() or sec==0 then for k,v in pairs(props) do o[k]=v end; pending[o]=nil;return end
	a=TS:Create(o,TweenInfo.new(sec,style or Enum.EasingStyle.Quart,Enum.EasingDirection.Out),props);pending[o]=a;a:Play()
end
local cells={}
local selected=0
local walletTop=false
local marker=0
local creditEpoch=0
local balance=10000
local vv=Instance.new("NumberValue");vv.Value=balance
local function comma(v)
	local text=tostring(math.floor(v+.5))
	return (text:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))
end
vv.Changed:Connect(function(v) bval.Text=comma(v);sf:SetAttribute("DisplayedBalance",math.floor(v+.5)) end)
sf:SetAttribute("DisplayedBalance",10000)
local function minted()
	balance+=10;sf:SetAttribute("Balance",balance)
	tween(vv,{Value=balance},.24)
	creditEpoch+=1;local epoch=creditEpoch
	credit.TextTransparency=0;credit.TextStrokeTransparency=.15;credit.Visible=true
	credit.Position=UDim2.new(.24,0,0,-15)
	tween(credit,{Position=UDim2.new(.24,0,0,-25),TextTransparency=1,TextStrokeTransparency=1},.40)
	task.delay(reduced() and .10 or .41,function() if epoch==creditEpoch then credit.Visible=false end end)
	play(s1)
end
local layout
local function settle(i,force)
	local q=cells[i];if not q then return end
	local y=q.press and 3 or q.hover and -2 or 0
	if reduced() then y=0 end
	q.f.BackgroundColor3=i==1 and (q.press and C("23BC79") or q.hover and C("60F3A7") or green) or (selected==i and C("253E50") or tone)
	q.f.BackgroundTransparency=i==1 and 0 or (selected==i and .04 or q.hover and .12 or .29)
	q.rule.Visible=i~=1
	q.rule.Size=UDim2.new(selected==i and .55 or .30,0,0,selected==i and 3 or 2)
	q.rule.Position=UDim2.fromScale(selected==i and .225 or .35,0)
	if force and pending[q.face] then pending[q.face]:Cancel();pending[q.face]=nil end
	tween(q.face,{Position=UDim2.new(0,2,0,2+y)},force and 0 or q.press and .06 or .13)
end
local function change(i)
	local before=selected
	selected=(i==selected) and 0 or i
	sf:SetAttribute("Selected",keys[selected] or "")
	if before>0 then settle(before) end
	if selected>0 then settle(selected) end
	marker+=1;local m=marker
	if selected==0 then
		tween(trayGroup,{GroupTransparency=1,Position=UDim2.fromOffset(0,8)},.14)
		task.delay(reduced() and 0 or .15,function() if marker==m then tray.Visible=false end end)
		return
	end
	trayRule.BackgroundColor3=colors[selected];trayH.Text=names[selected]:upper();trayD.Text=notes[selected-1]
	trayGlyph:ClearAllChildren();art(trayGlyph,selected,colors[selected],C("111D2B"))
	tray.Visible=true;trayGroup.GroupTransparency=1;trayGroup.Position=UDim2.fromOffset(0,11)
	layout()
	tween(trayGroup,{GroupTransparency=0,Position=UDim2.fromOffset(0,0)},.19)
	play(s2)
end
local function typ(input)
	return input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1
end
for i,name in ipairs(keys) do
	local b=button(deck,name)
	local pad=frame(b,"PlungerSocket",C("073F32"),i==1 and .11 or 1)
	local face=frame(b,"MovingFace",ink,1)
	local f=bevel(face,i==1 and green or tone,i==1 and 0 or .29)
	local rule=bar(face,.35,0,.30,.03,colors[i])
	if i==1 then
		bar(face,.07,.050,.86,.017,C("C8F9D7"),.45)
		for j=1,3 do bar(face,.92,.22+j*.14,.016,.062,C("176A4B"),.1) end
	end
	local ic=art(face,i,i==1 and C("134536") or colors[i],i==1 and green or tone)
	local t=label(face,"Title",full[i],"head",13,i==1 and C("0C301F") or white)
	local sub=label(face,"Subtitle",i==1 and "CASE-BUX" or "","head",18,C("0C301F"));sub.Visible=i==1
	local q={button=b,pad=pad,face=face,f=f,rule=rule,ic=ic,title=t,sub=sub}
	cells[i]=q
	b.MouseEnter:Connect(function() if UIS:GetLastInputType()~=Enum.UserInputType.Touch then q.hover=true;settle(i) end end)
	b.MouseLeave:Connect(function() q.hover=false;q.press=false;settle(i) end)
	b.InputBegan:Connect(function(input) if typ(input) then q.press=true;settle(i) end end)
	b.InputEnded:Connect(function(input) if typ(input) then q.press=false;settle(i) end end)
	b.Activated:Connect(function(input)
		sf:SetAttribute("LastInput",input and input.UserInputType.Name or "Unknown")
		q.press=false;settle(i)
		if i==1 then minted() else change(i) end
	end)
end
layout=function()
	local size=root.AbsoluteSize;local w,h=size.X,size.Y
	if w<64 or h<64 then return end
	local portrait=h>w
	local mobile=w<1000
	local landscape=mobile and not portrait
	local two=portrait or (landscape and w<620)
	local rows=two and 2 or 1
	local reserve= portrait and math.clamp(h*.23,108,186) or landscape and 83 or 20
	local height=portrait and 54 or landscape and 48 or 59
	local g=3;local pad=5
	local desired=portrait and (w-18) or landscape and (w-190) or (w-76)
	if two and landscape then desired=w-132 end
	local dx=math.min(1160,desired)
	dx=math.min(w-14,math.max(dx,rows==2 and 211 or 415))
	local dy=rows*(height+g)+2*pad-g
	local xx=math.floor((w-dx)/2);local yy=math.max(70,h-reserve-dy)
	box(deck,xx,yy,dx,dy)
	local n=two and 4 or 8;local useful=dx-2*pad-(n-1)*g
	local primary=two and math.floor(useful/4) or math.floor(useful*(mobile and .148 or .178))
	local qwidth=math.floor((useful-primary)/(n-1))
	for i,q in ipairs(cells) do
		local col=(i-1)%n;local row=math.floor((i-1)/n)
		local x=pad+(col==0 and 0 or primary+g+(col-1)*(qwidth+g))
		local b=col==0 and primary or qwidth
		box(q.button,x,pad+row*(height+g),b,height)
		box(q.pad,3,7,b-6,height-7)
		local fwidth=b-4;local fheight=height-5
		q.face.Size=UDim2.fromOffset(fwidth,fheight)
		local horizontal=not mobile or (i==1 and b>=110)
		if horizontal then
			box(q.ic,10,(fheight-24)/2,24,24)
			box(q.title,42,i==1 and 6 or 0,math.max(5,fwidth-46),i==1 and 19 or fheight)
			box(q.sub,42,24,math.max(5,fwidth-46),22)
			q.title.Text=i==1 and "CLICK FOR" or full[i];q.title.TextXAlignment=Enum.TextXAlignment.Left
			q.sub.TextXAlignment=Enum.TextXAlignment.Left
			q.title.TextSize=i==7 and 13 or 17
			q.sub.TextSize=19
		else
			local ico=i==1 and 16 or 21
			box(q.ic,(fwidth-ico)/2,i==1 and 2 or 6,ico,ico)
			box(q.title,1,i==1 and 16 or fheight-19,fwidth-2,17)
			box(q.sub,1,29,fwidth-2,17)
			q.title.Text=i==1 and (b>=78 and "CLICK FOR" or "CLICK") or (b<66 and tiny[i] or shorter[i])
			q.title.TextXAlignment=Enum.TextXAlignment.Center;q.sub.TextXAlignment=Enum.TextXAlignment.Center
			q.title.TextSize=i==1 and 11 or b<66 and 10 or 12;q.sub.TextSize=12
		end
		settle(i,true)
	end
	local ww=mobile and 232 or 302
	local wh=mobile and 41 or 49
	local wx=walletTop and w-ww-14 or xx+4
	local wy=walletTop and 10 or yy-wh-7
	box(wal,wx,wy,ww,wh)
	local split=math.floor(ww*.60)
	local col=mobile and 22 or 28
	box(bill,10,(wh-col)/2,col,col)
	box(ticket,split+10,(wh-col)/2,col,col)
	box(bx,15+col,4,split-col-20,13)
	box(ti,split+15+col,4,ww-split-col-37,13)
	bval.TextSize=mobile and 21 or 26;tval.TextSize=mobile and 18 or 23
	box(bval,13+col,15,split-col-23,wh-18)
	box(tval,split+17+col,15,ww-split-col-38,wh-18)
	box(grip,ww-24,0,24,wh)
	credit.Size=UDim2.fromOffset(70,20)
	local mw,mh=math.min(w-24,mobile and 248 or 290),mobile and 109 or 120
	local anchor=selected>0 and cells[selected].button.AbsolutePosition.X-deck.AbsolutePosition.X or 3
	local left=math.clamp(xx+anchor+8,12,math.max(12,w-mw-12))
	local top=yy-mh-(walletTop and 9 or wh+14)
	box(tray,left,math.max(12,top),mw,mh)
	box(trayK,15,14,mw-85,12);box(trayH,15,26,mw-85,32);box(trayD,15,66,mw-30,mh-67)
	box(trayGlyph,mw-80,30,24,24);box(close,mw-50,4,48,48)
	sf:SetAttribute("Layout",portrait and "Portrait" or landscape and (two and "Compact landscape" or "Landscape") or "Desktop")
end
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
grip.Activated:Connect(function()
	walletTop=not walletTop
	sf:SetAttribute("WalletPlacement",walletTop and "Upper right" or "Docked")
	layout();play(s2)
end)
close.Activated:Connect(function() if selected>0 then change(selected) end end)
UIS.InputBegan:Connect(function(k,processed)
	if processed then return end
	if k.KeyCode==Enum.KeyCode.Escape and selected~=0 then change(selected)
	elseif k.KeyCode==Enum.KeyCode.M then sf:SetAttribute("SoundEnabled",not sf:GetAttribute("SoundEnabled"))
	elseif k.KeyCode==Enum.KeyCode.W and UIS:IsKeyDown(Enum.KeyCode.LeftAlt) then
		walletTop=not walletTop;sf:SetAttribute("WalletPlacement",walletTop and "Upper right" or "Docked");layout()
	end
end)
local function billboard(who, char)
	local head=char:WaitForChild("Head",12);local hum=char:FindFirstChildOfClass("Humanoid")
	if not head or not head:IsA("BasePart") or who.Character~=char then return end
	if hum then hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
	local tagname="TicketTag_"..who.UserId
	local old=pg:FindFirstChild(tagname);if old then old:Destroy() end
	local q=Instance.new("BillboardGui");q.Name=tagname;q.Size=UDim2.fromOffset(170,45)
	q.StudsOffsetWorldSpace=Vector3.new(0,2.08,0);q.MaxDistance=66;q.AlwaysOnTop=false;q.Adornee=head;q.Parent=pg
	local uname=label(q,"Username","@"..who.Name,"bold",17,white)
	local rap=label(q,"RAP","24,680 RAP","number",14,gold)
	box(uname,0,0,170,25);box(rap,0,23,170,19)
	for _,t in ipairs({uname,rap}) do
		t.TextStrokeColor3=C("07101A");t.TextStrokeTransparency=.10
		local o=Instance.new("UIStroke");o.ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual;o.Color=C("07101A");o.Thickness=1.35;o.Transparency=.12;o.Parent=t
	end
end
local function bind(p)
	p.CharacterAdded:Connect(function(c) task.spawn(billboard,p,c) end)
	p.CharacterRemoving:Connect(function(c)
		local q=pg:FindFirstChild("TicketTag_"..p.UserId);if q and q.Adornee and q.Adornee.Parent==c then q:Destroy() end
	end)
	if p.Character then task.spawn(billboard,p,p.Character) end
end
for _,p in ipairs(Players:GetPlayers()) do bind(p) end
Players.PlayerAdded:Connect(bind)
Players.PlayerRemoving:Connect(function(p) local q=pg:FindFirstChild("TicketTag_"..p.UserId);if q then q:Destroy() end end)
layout()
sf:SetAttribute("Ready",true)

