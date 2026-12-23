-- Ticket Deck v4: local prototype only. No economy, persistence, remotes, purchases, or new assets.
local Players=game:GetService("Players")
local GuiService=game:GetService("GuiService")
local UIS=game:GetService("UserInputService")
local TS=game:GetService("TweenService")
local RS=game:GetService("RunService")
local ContentProvider=game:GetService("ContentProvider")
local lp=Players.LocalPlayer
local pg=lp:WaitForChild("PlayerGui")
local rgb=Color3.fromRGB
local C=Color3.fromHex
local tone=C("101E2B")
local ink=C("08141E")
local white=C("F6F1E7")
local green=C("42DB8F")
local gold=C("FFD079")
local subtle=C("BED1D4")
local fonts={body=Enum.Font.GothamMedium,bold=Enum.Font.GothamBold,head=Enum.Font.Oswald,number=Enum.Font.GothamBold}
local premium=Font.fromEnum(Enum.Font.Oswald)
premium.Weight=Enum.FontWeight.Bold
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
sf.Name="TicketDeckV4"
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
	if selectedFont=="head" then t.FontFace=premium end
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
	elseif id==9 then -- mint bundles, split cornerstone, two raised edge lines
		R(5,3,18,12,d);R(6,3,15,1,h);R(3,6,19,13,d);R(1,7,20,14,d);R(1,7,20,12,p)
		R(3,9,16,8,i);R(4,10,14,6,d);L(11,9,16,12,2,h);L(16,12,11,15,2,p);L(11,15,6,12,2,p);L(6,12,11,9,2,h)
		R(10,11,2,3,h);R(1,7,20,1,h);R(4,11,2,1,h);R(17,13,2,1,h)
	else -- collector ticket: edge notches, sunburst stamp and perforated stub
		R(3,5,18,16,d);R(3,4,18,15,p);R(1,6,22,4,p);R(1,13,22,4,p);R(4,4,16,1,h)
		L(6,12,12,12,2,i);L(9,8,9,16,2,i);L(6,9,12,15,1,i);L(12,9,6,15,1,i)
		for a=6,15,3 do R(16,a,1.5,2,i) end;R(19,7,1,8,d)
	end
	return f
end
local function art(parent,id,col,ground)
	return tx(parent,id,0,0,24,col,col:Lerp(ink,.60),col:Lerp(white,.52),ground or ink)
end
local root=frame(sf,"SafeCanvas",ink,1);root.Size=UDim2.fromScale(1,1)
local deck=frame(root,"Deck",ink,1);bevel(deck,tone,.64)
bar(deck,.012,.952,.976,.020,C("96B2BC"),.60)
local function enamel(f,top,base,bottom)
	local g=Instance.new("UIGradient")
	g.Rotation=90;g.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,top),ColorSequenceKeypoint.new(.23,base),ColorSequenceKeypoint.new(1,bottom)})
	g.Parent=f
	return g
end
local wal=frame(root,"Wallet",ink,1)
local paper=bevel(wal,C("FFFFFF"),.14)
enamel(paper,C("25414A"),C("122733"),C("0B1B28"))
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
local bLimit=Instance.new("UITextSizeConstraint",bval);bLimit.MinTextSize=10
local tLimit=Instance.new("UITextSizeConstraint",tval);tLimit.MinTextSize=10
local grip=button(wal,"Options")
for j=1,3 do bar(grip,.42,.27+j*.10,.12,.057,subtle,.18) end
local opts=frame(root,"HUDOptions",ink,1);opts.Visible=false
bevel(opts,C("0B1D28"),.09)
local optTitle=label(opts,"Kicker","HUD SCALE","bold",12,green,Enum.TextXAlignment.Left)
local szButtons={}
local pref=100
local function drawOptButton(parent,n)
	local b=button(parent,n)
	local fill=bevel(b,C("173441"),.02)
	local t=label(b,"Caption",n,"bold",13,white);scale(t,0,0,1,1)
	return b,fill,t
end
for i,n in ipairs({90,100,115}) do local b,f,t=drawOptButton(opts,tostring(n).."%");szButtons[i]={b,f,t,n} end
local relocate,_,relText=drawOptButton(opts,"Move wallet")
local done=drawOptButton(opts,"Done")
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
local s1=Instance.new("Sound");s1.Name="MintClick";s1.SoundId="rbxasset://sounds/volume_slider.ogg";s1.Volume=.38;s1.PlaybackSpeed=1.14;s1.Parent=sf
local s2=Instance.new("Sound");s2.Name="MenuLatch";s2.SoundId=s1.SoundId;s2.Volume=.23;s2.PlaybackSpeed=.82;s2.Parent=sf
task.spawn(function() pcall(function() ContentProvider:PreloadAsync({s1,s2}) end);sf:SetAttribute("AudioLoaded",s1.IsLoaded and s2.IsLoaded) end)
local lastSound=0
local function play(s)
	if not sf:GetAttribute("SoundEnabled") or os.clock()-lastSound<.07 then return end
	lastSound=os.clock()
	if s==s1 then s.PlaybackSpeed=1.10+((sf:GetAttribute("Balance") or 0)%60)/300 end
	s.TimePosition=0;s:Play()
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
local balance,tickets=10000,36
local MAX=9007199254740991
local vv=Instance.new("NumberValue");vv.Value=balance
local function comma(v)
	local text=tostring(math.floor(v+.5))
	return (text:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))
end
local function compact(v,shortWallet)
	v=math.clamp(math.floor(v),0,MAX)
	if v<(shortWallet and 10000 or 1000000) then return comma(v) end
	for _,unit in ipairs({{1e15,"Q"},{1e12,"T"},{1e9,"B"},{1e6,"M"},{1e3,"K"}}) do
		local mag,tag=unit[1],unit[2]
		if v>=mag then
			local s=string.format(v>=100*mag and "%.1f" or "%.2f",math.floor(v/mag*100)/100)
			return (s:gsub("(%..-)0+$","%1"):gsub("%.$",""))..tag
		end
	end
	return comma(v)
end
local function updateBalance(v)
	local shown=math.clamp(math.floor(v),0,MAX)
	bval.Text=compact(shown);sf:SetAttribute("DisplayedBalance",shown)
end
vv.Changed:Connect(updateBalance)
updateBalance(10000)
local function minted()
	local add=math.min(10,MAX-balance)
	if add==0 then return end
	balance+=add;sf:SetAttribute("Balance",balance)
	if balance>=1e12 then tween(vv,{Value=balance},0) else tween(vv,{Value=balance},.24) end
	creditEpoch+=1;local epoch=creditEpoch
	credit.Text="+"..add
	credit.TextTransparency=0;credit.TextStrokeTransparency=.15;credit.Visible=true
	credit.Position=UDim2.new(.26,0,0,-16)
	if not reduced() then tween(credit,{Position=UDim2.new(.26,0,0,-31),TextTransparency=1,TextStrokeTransparency=1},.43) end
	task.delay(reduced() and .18 or .44,function() if epoch==creditEpoch then credit.Visible=false end end)
	play(s1)
end
local layout
local function settle(i,force)
	local q=cells[i];if not q then return end
	local y=q.press and (i==1 and 5 or 3) or q.hover and -2 or 0
	if reduced() then y=0 end
	q.f.BackgroundColor3=i==1 and (q.press and C("C1E8CD") or q.hover and C("F0FFF2") or C("FFFFFF")) or (selected==i and C("284654") or tone)
	q.f.BackgroundTransparency=i==1 and 0 or (selected==i and .02 or q.hover and .12 or .27)
	if q.index then q.index.BackgroundTransparency=selected==i and .01 or q.hover and .12 or .41 end
	q.rule.Visible=i~=1
	q.rule.Size=UDim2.new(selected==i and .55 or .30,0,0,selected==i and 3 or 2)
	q.rule.Position=UDim2.fromScale(selected==i and .225 or .35,0)
	if force and pending[q.face] then pending[q.face]:Cancel();pending[q.face]=nil end
	tween(q.face,{Position=UDim2.new(0,2,0,2+y)},force and 0 or q.press and .055 or .15)
end
local function change(i)
	opts.Visible=false
	local before=selected
	selected=(i==selected) and 0 or i
	sf:SetAttribute("Selected",keys[selected] or "")
	if before>0 then settle(before) end
	if selected>0 then settle(selected) end
	marker+=1;local m=marker
	if selected==0 then
		tween(trayGroup,{GroupTransparency=1,Position=UDim2.fromOffset(0,8)},.14)
		task.delay(reduced() and 0 or .15,function() if marker==m then tray.Visible=false;layout() end end)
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
	local pad=frame(b,"PlungerSocket",C("075545"),i==1 and .04 or 1)
	if i==1 then bevel(pad,C("104B3E"),0);bar(pad,.03,.86,.94,.10,C("153E36"),0) end
	local face=frame(b,"MovingFace",ink,1)
	local f=bevel(face,i==1 and white or tone,i==1 and 0 or .27)
	if i==1 then enamel(f,C("73EEA6"),C("3DD28B"),C("20915F")) end
	local rule=bar(face,.35,0,.30,.03,colors[i])
	if i==1 then
		bar(face,.048,.050,.902,.021,C("DBFFE4"),.31)
		bar(face,.07,.91,.86,.023,C("0A6249"),.18)
		for j=1,3 do bar(face,.92,.22+j*.14,.016,.062,C("176A4B"),.1) end
	end
	local inlay=frame(face,"IconSeat",i==1 and C("145744") or C("182632"),i==1 and .13 or .22)
	local index=bar(face,.34,0,.32,.03,colors[i],.55)
	local ic=art(face,i,i==1 and C("D6F8E7") or colors[i],i==1 and C("19594A") or tone)
	local t=label(face,"Title",full[i],"head",13,i==1 and C("0C301F") or white)
	local sub=label(face,"Subtitle",i==1 and "CASE-BUX" or "","head",18,C("0C301F"));sub.Visible=i==1
	local q={button=b,pad=pad,face=face,f=f,rule=rule,ic=ic,title=t,sub=sub,inlay=inlay,index=index}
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
	local size=root.AbsoluteSize
	local w,h=math.floor(size.X),math.floor(size.Y)
	if w<260 or h<210 then return end
	local portrait=h>w
	local touch=UIS.TouchEnabled or (not portrait and h<590 and w<1120)
	local landscape=not portrait and touch
	local factor=pref/100
	local two=portrait or (landscape and w<430)
	local rows=two and 2 or 1
	local reserve=portrait and math.clamp(math.floor(h*.24),138,243) or landscape and (h>550 and math.max(224,math.floor(h*.323)) or math.clamp(math.floor(h*.31),108,148)) or 21
	-- One row when it fits; 4x2 portrait/compact landscape. Height never shrinks below 48.
	local height=math.max(48,math.floor((portrait and 55 or landscape and 48 or 62)*factor+.5))
	local g=w<600 and 3 or landscape and 4 or math.floor(6*factor+.5)
	local pad=landscape and 5 or 6
	local margins=portrait and 10 or landscape and (two and 62 or 104) or 20
	local cap=math.floor((portrait and 530 or landscape and 790 or 900)*factor+.5)
	cap=math.min(cap,portrait and 570 or landscape and 835 or 1010)
	local dx=math.min(w-2*margins,cap)
	local needed=two and (48*4+3*g+2*pad) or (48*8+7*g+2*pad+10)
	if dx<needed then dx=math.min(w-12,needed) end
	local dy=rows*height+(rows-1)*g+2*pad
	local xx=math.floor((w-dx)/2)
	local yy=math.max(48,h-reserve-dy)
	box(deck,xx,yy,dx,dy)
	local n=two and 4 or 8
	local useful=dx-2*pad-(n-1)*g
	local primary=two and math.floor(useful/4) or math.min(useful-48*7,math.floor(useful*(landscape and .158 or .17)))
	local Q=math.floor((useful-primary)/(n-1))
	for i,q in ipairs(cells) do
		local col=(i-1)%n;local row=math.floor((i-1)/n)
		local x=pad+(col==0 and 0 or primary+g+(col-1)*(Q+g))
		local b=col==0 and primary or Q
		box(q.button,x,pad+row*(height+g),b,height)
		box(q.pad,2,6,b-4,height-6)
		local fwidth=b-4;local fheight=height-8
		q.face.Size=UDim2.fromOffset(fwidth,fheight)
		local stack=i~=1 or b<113
		local desc=i==7 and (b<91 and "MARKET" or "MARKETPLACE") or (b<60 and tiny[i] or full[i])
		local ico=math.min(math.floor((landscape and 23 or 29)*factor+.5),fheight-22)
		local torso=math.max(17,ico)
		if not stack then
			local usable=math.min(fwidth-15,112)
			local lx=math.max(5,math.floor((fwidth-usable)/2))
			box(q.inlay,lx-2,(fheight-torso-6)/2,torso+4,torso+6)
			box(q.ic,lx,(fheight-torso)/2,torso,torso)
			local tx=lx+torso+7
			box(q.title,tx,4,math.max(54,fwidth-tx-5),20)
			box(q.sub,tx,21,math.max(54,fwidth-tx-5),23)
			q.title.Text="CLICK FOR";q.title.TextSize=math.floor(13*factor+.5)
			q.sub.TextSize=math.floor(19*factor+.5)
			q.title.TextXAlignment=Enum.TextXAlignment.Left;q.sub.TextXAlignment=Enum.TextXAlignment.Left
		else
			local keySize=i==1 and math.clamp(torso-4,15,23) or torso
			local ky=i==1 and 3 or 6
			box(q.inlay,(fwidth-keySize-6)/2,ky-1,keySize+6,keySize+3)
			box(q.ic,(fwidth-keySize)/2,ky,keySize,keySize)
			box(q.title,1,i==1 and fheight-23 or fheight-17,fwidth-2,i==1 and 11 or 16)
			box(q.sub,1,fheight-13,fwidth-2,14)
			q.title.Text=i==1 and (b>=72 and "CLICK FOR" or "CLICK") or desc
			q.title.TextXAlignment=Enum.TextXAlignment.Center;q.sub.TextXAlignment=Enum.TextXAlignment.Center
			q.title.TextSize=i==1 and 10 or b<60 and 10 or b<79 and 12 or math.min(16,math.floor(14*factor+.5))
			q.sub.TextSize=12
		end
		settle(i,true)
	end
	local ww=math.min(w-24,math.floor((touch or portrait) and (274*factor) or (324*factor)))
	local wh=math.max(45,math.floor((touch and 45 or 52)*factor))
	local dockWalletY=yy-wh-9
	local usableTop=touch and (portrait and 54 or 38) or 8
	local topAllowed=not landscape or h>=350
	local effectiveTop=walletTop and topAllowed
	local wx=effectiveTop and math.floor((w-ww)/2) or xx+4
	local wy=effectiveTop and usableTop or dockWalletY
	box(wal,wx,math.max(4,wy),ww,wh)
	local low=landscape and h<375
	wal.Visible=not (low and (opts.Visible or tray.Visible))
	sf:SetAttribute("ResolvedWallet",effectiveTop and "Top center" or "Docked")
	local split=math.floor(ww*.534)
	local col=math.min(31,math.floor(wh*.58))
	box(bill,9,(wh-col)/2,col,col);box(ticket,split+8,(wh-col)/2,col,col)
	for _,line in ipairs(workTick) do line.Position=UDim2.new(0,split, line.Position.Y.Scale,0) end
	box(bx,13+col,4,split-col-17,13);box(ti,split+13+col,4,ww-split-col-45,13)
	bval.TextSize=math.min(touch and 24 or 27,math.max(17,math.floor((split-col-21)*.29)))
	tval.TextSize=math.min(touch and 20 or 23,math.max(15,math.floor((ww-split-col-47)*.32)))
	box(bval,13+col,15,split-col-22,wh-16)
	box(tval,split+13+col,15,ww-split-col-40,wh-16)
	tval.TextScaled=true
	bval.TextScaled=true
	bLimit.MaxTextSize=bval.TextSize
	tLimit.MaxTextSize=tval.TextSize
	box(grip,ww-36,0,36,wh)
	credit.Size=UDim2.fromOffset(83,22)
	local mw=math.min(w-24,touch and 246 or 298)
	local mh=low and math.min(90,yy-8) or touch and 108 or 116
	trayD.TextSize=low and 11 or 13
	if selected>0 then trayD.Text=low and "Design preview only. Gameplay is not connected." or notes[selected-1] end
	local anchor=selected>0 and cells[selected].button.AbsolutePosition.X-deck.AbsolutePosition.X or 3
	local left=math.clamp(xx+anchor+7,12,math.max(12,w-mw-12))
	local top=yy-mh-(low and 6 or effectiveTop and 9 or wh+16)
	box(tray,left,math.max(6,top),mw,mh)
	box(trayK,15,11,mw-88,15);box(trayH,15,25,mw-90,32);box(trayD,15,low and 57 or 63,mw-30,math.max(17,mh-(low and 59 or 65)))
	box(trayGlyph,mw-86,29,24,24);box(close,mw-49,5,48,48)
	local ow,oh=low and math.min(w-24,426) or 256,low and 70 or 124
	local ox=math.clamp(wx+ww-ow,12,math.max(12,w-ow-12))
	local oy=effectiveTop and wy+wh+7 or wy-oh-7
	if oy+oh>yy-6 then oy=wy-oh-7 end
	box(opts,ox,low and math.max(4,yy-oh-5) or math.max(4,oy),ow,oh)
	box(optTitle,13,5,200,16)
	for j,k in ipairs(szButtons) do box(k[1],12+(j-1)*79,26,74,43);k[2].BackgroundColor3=pref==k[4] and C("235E53") or C("173441") end
	if low then
		local cw=math.floor((ow-25)/5)
		for j,k in ipairs(szButtons) do box(k[1],11+(j-1)*cw,21,cw-3,44) end
		box(relocate,11+3*cw,21,cw-3,44);box(done,11+4*cw,21,cw-3,44)
	else
		box(relocate,12,75,146,42);box(done,165,75,79,42)
	end
	relText.Text=low and (walletTop and "Dock" or "Top") or (walletTop and "Dock wallet" or "Top center wallet")
	sf:SetAttribute("Layout",portrait and "Portrait 4×2" or landscape and (two and "Compact landscape 4×2" or "Landscape rail") or "Desktop rail")
	sf:SetAttribute("DockWidth",dx)
	sf:SetAttribute("UIScale",pref)
end
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
local function toggleWallet()
	walletTop=not walletTop
	sf:SetAttribute("WalletPlacement",walletTop and "Top center" or "Docked")
	layout();play(s2)
end
grip.Activated:Connect(function()
	if selected>0 then change(selected) end
	opts.Visible=not opts.Visible
	layout();play(s2)
end)
relocate.Activated:Connect(toggleWallet)
done.Activated:Connect(function() opts.Visible=false;layout();play(s2) end)
for _,k in ipairs(szButtons) do k[1].Activated:Connect(function() pref=k[4];layout();play(s2) end) end
if RS:IsStudio() then
	-- Diagnostics are available only in local Studio. Not an economy API.
	local function checks()
		local v=sf:GetAttribute("QA_Bux");local t=sf:GetAttribute("QA_Tix")
		if type(v)=="number" and v==v and v>=0 and v<=MAX then
			balance=math.floor(v);sf:SetAttribute("Balance",balance);tween(vv,{Value=balance},0)
		end
		if type(t)=="number" and t==t and t>=0 and t<=MAX then
			tickets=math.floor(t);sf:SetAttribute("Tix",tickets);tval.Text=compact(tickets,true)
		end
		local p=sf:GetAttribute("QA_Scale");if p==90 or p==100 or p==115 then pref=p end
		local m=sf:GetAttribute("QA_Wallet");if m=="Top" or m=="Docked" then walletTop=m=="Top" end
		layout()
	end
	for _,k in ipairs({"QA_Bux","QA_Tix","QA_Scale","QA_Wallet"}) do sf:GetAttributeChangedSignal(k):Connect(checks) end
end
close.Activated:Connect(function() if selected>0 then change(selected) end end)
UIS.InputBegan:Connect(function(k,processed)
	if processed then return end
	if k.KeyCode==Enum.KeyCode.Escape and opts.Visible then opts.Visible=false;layout()
	elseif k.KeyCode==Enum.KeyCode.Escape and selected~=0 then change(selected)
	elseif k.KeyCode==Enum.KeyCode.M then sf:SetAttribute("SoundEnabled",not sf:GetAttribute("SoundEnabled"))
	elseif k.KeyCode==Enum.KeyCode.W and UIS:IsKeyDown(Enum.KeyCode.LeftAlt) then
		toggleWallet()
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

