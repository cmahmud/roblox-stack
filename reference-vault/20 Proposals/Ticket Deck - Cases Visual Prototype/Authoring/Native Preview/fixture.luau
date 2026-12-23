-- Isolated mock UI state test. No world, Roblox sessions, network or actual rendering.
local function signal()
 local s={handlers={}}
 function s:Connect(fn) table.insert(self.handlers,fn);return {Disconnect=function()table.clear(self.handlers)end} end
 function s:Fire(...) for _,fn in self.handlers do fn(...) end end
 return s
end
local calls=0
local Obj={}
function Obj:Clone() return self.instance.new('Sound') end
function Obj:Play() calls+=1 end
function Obj:Stop() end
function Obj:PivotTo(x) self.pivot=x end
function Obj:GetPropertyChangedSignal(k) return signal() end
function Obj:GetAttributeChangedSignal(k) return signal() end
function Obj:SetAttribute(k,v) self.attrs[k]=v end
function Obj:GetAttribute(k) return self.attrs[k] end
function Obj:ClearAllChildren() table.clear(self.children) end
function Obj:FindFirstChild(key,rec)
 for _,v in self.children do if v.Name==key then return v end end
 if rec then for _,v in self.children do local t=v:FindFirstChild(key,true);if t then return t end end end
end
local Instance={}
function Instance.new(c,parent)
 local o=setmetatable({instance=Instance,ClassName=c,Name=c,attrs={},children={},Activated=signal(),MouseEnter=signal(),MouseLeave=signal(),InputBegan=signal(),InputEnded=signal(),Changed=signal(),Visible=true,Position=UDim2.fromOffset(0,0),Size=UDim2.fromOffset(0,0),AbsolutePosition=Vector2.new(0,0),AbsoluteSize=Vector2.new(1279,662)},{
 __index=Obj,__newindex=function(a,k,v) rawset(a,k,v); if k=='Parent' and v then table.insert(v.children,a) end end})
 o.Parent=parent;return o
end
local pg=Instance.new("PlayerGui")
local UIS={TouchEnabled=false,InputBegan=signal()}
local GuiService={ReducedMotionEnabled=false}
local TS={}
function TS:Create(obj,props,goal) return {Play=function()for k,v in goal do obj[k]=v end end,Cancel=function()end}end
local TweenInfo={new=function()return {} end}
local RS={IsStudio=function()return false end,RenderStepped=signal()}
local timers={}
local task={spawn=function() end,delay=function(a,f)table.insert(timers,f)end}
local rgb=Color3.fromRGB
local C=Color3.fromHex
local tone=C("101E2B")
local ink=C("08141E")
local white=C("F6F1E7")
local green=C("42DB8F")
local gold=C("FFD079")
local subtle=C("BED1D4")
local fonts={body=Enum.Font.GothamMedium,bold=Enum.Font.GothamBold,head=Enum.Font.Oswald,number=Enum.Font.GothamBold}
local premium={}
premium.Weight=Enum.FontWeight.Bold
local names={"Click for Case-Bux","Cases","Inventory","Trade","Shop","Upgrades","Marketplace","Rebirth"}
local keys={"Click","Cases","Inventory","Trade","Shop","Upgrades","Marketplace","Rebirth"}
local shorter={"CLICK","CASES","INVENTORY","TRADE","SHOP","UPGRADES","MARKET","REBIRTH"}
local tiny={"CLICK","CASES","INV.","TRADE","SHOP","UPGR.","MARKET","REBIRTH"}
local full={"CLICK","CASES","INVENTORY","TRADE","SHOP","UPGRADES","MARKETPLACE","REBIRTH"}
local colors={green,C("FF6D56"),C("F4B932"),C("42BCFF"),C("A1E463"),C("F878B9"),C("C394FF"),C("43E2CF")}
local notes={
	"Demo only.",
	"The collection is a separate design review. No inventory data is stored.",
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
	id = id==2 and 3 or id==3 and 2 or id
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
local grip=button(root,"SettingsGear")
local gearFill=bevel(grip,C("102431"),.12)
local gear=frame(grip,"MachinedGear",ink,1);box(gear,12,12,24,24)
for k=0,3 do
	local t=bar(gear,.422,0,.156,1,subtle);t.Rotation=k*45
end
local function disc(size,col)
	local h=bar(gear,(1-size)/2,(1-size)/2,size,size,col)
	local u=Instance.new("UICorner");u.CornerRadius=UDim.new(1,0);u.Parent=h
end
disc(.76,subtle);disc(.42,tone);disc(.22,green)
grip.MouseEnter:Connect(function() gearFill.BackgroundColor3=C("275565") end)
grip.MouseLeave:Connect(function() gearFill.BackgroundColor3=C("102431") end)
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
local soundOpt,_,soundText=drawOptButton(opts,"Sound")
local motionOpt,_,motionText=drawOptButton(opts,"Motion")
local surface={active=false,narrow=false}
sf:SetAttribute("ReducedMotion",false)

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
	if before==2 and surface.hide then surface.hide() end
	if selected==2 and surface.show then
		tray.Visible=false;surface.show();layout();play(s2);return
	end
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
	local ww=math.min(w-78,math.floor((touch or portrait) and (274*factor) or (324*factor)))
	local wh=math.max(45,math.floor((touch and 45 or 52)*factor))
	local dockWalletY=yy-wh-9
	local usableTop=touch and (portrait and 54 or 38) or 8
	local topAllowed=not landscape or h>=350
	local effectiveTop=walletTop and topAllowed
	local wx=effectiveTop and math.floor((w-ww-54)/2) or math.min(xx+4,w-ww-60)
	local wy=effectiveTop and usableTop or dockWalletY
	box(wal,wx,math.max(4,wy),ww,wh)
	local low=landscape and h<375
	local shortSettings=opts.Visible and (yy<266 or (landscape and h<560))
	wal.Visible=not (low and tray.Visible) and not surface.active and not shortSettings
	deck.Visible=not shortSettings and not (surface.active and surface.narrow)
	grip.Visible=wal.Visible

	sf:SetAttribute("ResolvedWallet",effectiveTop and "Top center" or "Docked")
	local split=math.floor(ww*.534)
	local col=math.min(31,math.floor(wh*.58))
	box(bill,9,(wh-col)/2,col,col);box(ticket,split+8,(wh-col)/2,col,col)
	for _,line in ipairs(workTick) do line.Position=UDim2.new(0,split, line.Position.Y.Scale,0) end
	box(bx,13+col,4,split-col-17,13);box(ti,split+13+col,4,ww-split-col-18,13)
	bval.TextSize=math.min(touch and 24 or 27,math.max(17,math.floor((split-col-21)*.29)))
	tval.TextSize=math.min(touch and 20 or 23,math.max(15,math.floor((ww-split-col-20)*.32)))
	box(bval,13+col,15,split-col-22,wh-16)
	box(tval,split+13+col,15,ww-split-col-18,wh-16)
	tval.TextScaled=true
	bval.TextScaled=true
	bLimit.MaxTextSize=bval.TextSize
	tLimit.MaxTextSize=tval.TextSize
	box(grip,wx+ww+6,math.max(4,wy+math.floor((wh-48)/2)),48,48)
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
	local ow,oh=math.min(316,w-16),184
	local ox=math.clamp(wx+ww+54-ow,8,math.max(8,w-ow-8))
	local oy=effectiveTop and wy+wh+7 or wy-oh-7
	if shortSettings then
		ox=math.floor((w-ow)/2);oy=math.max(5,math.floor((h-oh)/2))
		if landscape then ow=math.min(ow,math.max(240,w-212));ox=math.floor((w-ow)/2) end
	end
	box(opts,ox,math.max(5,oy),ow,oh)
	box(optTitle,11,3,ow-20,17)
	local cw=math.floor((ow-24)/3)
	for j,k in ipairs(szButtons) do box(k[1],10+(j-1)*(cw+2),22,cw,48);k[2].BackgroundColor3=pref==k[4] and C("235E53") or C("173441") end
	local half=math.floor((ow-22)/2)
	box(relocate,10,74,half,48);box(soundOpt,12+half,74,half,48)
	box(motionOpt,10,126,half,48);box(done,12+half,126,half,48)
	relText.Text=walletTop and "Dock wallet" or low and "Top if it fits" or "Top wallet"
	soundText.Text=sf:GetAttribute("SoundEnabled") and "Sound: on" or "Sound: off"
	motionText.Text=reduced() and "Less motion" or "Full motion"
	motionText.TextSize=ow<282 and 11 or 13
	if surface.active and surface.reflow then surface.reflow() end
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
motionOpt.Activated:Connect(function()
	sf:SetAttribute("ReducedMotion",not sf:GetAttribute("ReducedMotion"));layout()
end)
soundOpt.Activated:Connect(function() sf:SetAttribute("SoundEnabled",not sf:GetAttribute("SoundEnabled"));layout();play(s2) end)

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
	if surface.active and (k.KeyCode==Enum.KeyCode.Escape or k.KeyCode==Enum.KeyCode.ButtonB) then surface.back()
	elseif k.KeyCode==Enum.KeyCode.Escape and opts.Visible then opts.Visible=false;layout()
	elseif k.KeyCode==Enum.KeyCode.Escape and selected~=0 then change(selected)
	elseif k.KeyCode==Enum.KeyCode.M then sf:SetAttribute("SoundEnabled",not sf:GetAttribute("SoundEnabled"));layout()
	elseif k.KeyCode==Enum.KeyCode.W and UIS:IsKeyDown(Enum.KeyCode.LeftAlt) then
		toggleWallet()
	end
end)
local function mountMockCases()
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
-- Native camera-fit miniatures. All geometry is local and held only while the surface is open.
local function perspective(host,name)
	local v=Instance.new("ViewportFrame");v.Name=name;v.BackgroundTransparency=1;v.BorderSizePixel=0;v.Active=false
	v.Ambient=C("ACB3BE");v.LightColor=C("FFF3DE");v.LightDirection=Vector3.new(-.52,-.86,-.75)
	scale(v,0,0,1,1);v.Parent=host
	local cam=Instance.new("Camera");cam.FieldOfView=22;cam.Parent=v;v.CurrentCamera=cam
	local base=Instance.new("Model");base.Name="Local miniature";base.Parent=v
	local hinge=Instance.new("Model");hinge.Name="Lid";hinge.Parent=base
	local cf,rot=CFrame.new,CFrame.Angles
	local function part(col,x,y,z,sx,sy,sz,a,onLid,shape,met)
		local q=Instance.new("Part");q.Name=onLid and "Lid detail" or "Enamel"
		q.Anchored=true;q.CastShadow=false;q.CanCollide=false;q.CanTouch=false;q.CanQuery=false
		q.Size=Vector3.new(sx,sy,sz);q.CFrame=cf(x,y,z)*(a or CFrame.identity)
		q.Color=col;q.Material=met and Enum.Material.Metal or Enum.Material.SmoothPlastic
		if shape then q.Shape=shape end
		q.TopSurface=Enum.SurfaceType.Smooth;q.BottomSurface=Enum.SurfaceType.Smooth
		q.Parent=onLid and hinge or base
		return q
	end
	local function lens(half,center,left)
		local focal=half/math.tan(math.rad(cam.FieldOfView/2))
		local target=Vector3.new(0,center or 0,0)
		cam.CFrame=CFrame.lookAt(target+Vector3.new(left or .46,.34,1).Unit*focal,target)
	end
	return part,lens,hinge
end
local function buildCase(host,n,large,animated)
	local P,lens,lid=perspective(host,"CaseModel")
	local v=Vector3.new
	local R=CFrame.Angles
	local paint=paints[n]
	local rail=n>=5 and C("E8A33C") or n==1 and C("925224") or C("233648")
	local silver=n>=5 and C("FFD276") or C("CAD8E1")
	local light=paint:Lerp(white,.21)
	local dark=paint:Lerp(ink,.47)
	local w=({3.5,4,4.75,3.05,4.15,3.35,4.55})[n]
	local h=({1.99,1.61,1.14,2.36,1.85,2.03,1.62})[n]
	local d=({2.5,2.17,2.15,2.03,2.48,2.70,2.6})[n]
	local t=({.45,.5,.32,.46,.91,.76,.78})[n]
	local z=d/2
	local cylinder=Enum.PartType.Cylinder
	local function face(col,x,y,zz,r,l)
		P(col,x,y,zz,l,r,r,R(0,math.pi/2,0),false,cylinder,true)
	end
	local function panel(c,yy,sx,sy,sz,l)
		if n==6 then
			P(c,0,yy,0,sx*.7,sy,sz,nil,l)
			P(c,0,yy,0,sx,sy,sz*.62,nil,l)
			for _,s in {-1,1} do for _,u in {-1,1} do
				P(c,s*sx*.365,yy,u*sz*.32,sx*.246,sy,sz*.162,R(0,s*u*.75,0),l)
			end end
		else P(c,0,yy,0,sx,sy,sz,nil,l) end
	end
	panel(dark,-h/2,w,h,d)
	panel(rail,-h+.02,w+.09,.16,d+.09)
	panel(ink,0,w+.08,.12,d+.08)
	panel(silver,.10,w+.105,.074,d+.105,true)
	local edge=n==6 and w*.255 or w*.407
	if n==5 then
		for j=-4,4 do
			local a=math.rad(j*16)
			P(paint,0,.12+t*math.cos(a),z*math.sin(a),w,.19,.47,R(a,0,0),true)
			for _,sign in {-1,1} do
				P(rail,sign*edge,.12+(t+.105)*math.cos(a),(z+.10)*math.sin(a),.245,.18,.47,R(a,0,0),true)
			end
		end
		P(paint,0,.35,0,w,.46,d*.935,nil,true)
		P(paint,0,.62,0,w,.38,d*.70,nil,true)
	elseif n==7 or n==6 then
		for j=1,3 do
			panel(j==2 and rail or paint,.13+t*(j-.5)/3,w*(1-.091*(j-1)),t/3+.01,d*(1-.055*(j-1)),true)
		end
		if n==7 then
			for _,s in {-1,1} do P(rail,s*w*.386,.58,0,.53,.85,d+.04,R(0,0,s*.34),true) end
		end
	else
		panel(paint,t/2+.13,w,t,d,true)
		if n==3 then panel(silver,.13+t,w+.04,.12,d+.055,true) end
		if n==2 then
			for _,s in {-1,1} do P(rail,s*w*.435,.46,0,.43,.50,d+.06,R(0,0,s*.21),true) end
		end
	end
	-- Front ribs and side armor
	local ribs=n==1 and 6 or n==3 and 9 or 5
	local span=n==6 and w*.68 or w-.2
	for j=1,ribs do
		local x=span*((j-.5)/ribs-.5)
		P(j%2==0 and paint or paint:Lerp(ink,.08),x,-h/2,z+.021,span/ribs-.036,h-.23,.115)
	end
	if n==1 then
		for _,k in {-1,1} do
			P(rail,0,k*(h/2-.17)-h/2,z+.12,w,.22,.14)
			P(C("B76A31"),0,-h/2,z+.134,w*.85,.188,.125,R(0,0,k*.45))
		end
	end
	for _,s in {-1,1} do
		P(rail,s*edge,-h/2,z+.095,n==4 and .34 or .23,h-.025,.19,nil,false,nil,true)
		if n~=5 and n~=6 then
			P(rail,s*edge,.135+t/2,0,.2,t+.04,d+.15,nil,true)
			P(rail,s*edge,.18+t,0,.2,.09,d+.18,nil,true)
		end
		if n~=6 then
			P(paint,s*(w/2+.03),-h/2,0,.09,h-.24,d-.22)
			for _,u in {-1,1} do
				P(rail,s*(w/2+.058),-h/2,u*(z-.12),.16,h,.24)
			end
			P(ink,s*(w/2+.10),-h*.4,0,.10,.36,.88)
			P(silver,s*(w/2+.156),-h*.335,0,.09,.10,.73)
		end
		local x=s*(n==6 and .74 or w*.302)
		P(ink,x,-.12,z+.185,.36,.55,.13)
		P(silver,x,-.11,z+.272,.27,.4,.07,nil,false,nil,true)
		P(rail,x,-.08,z+.316,.19,.15,.055)
		if large then
			P(white,x,.02,z+.325,.23,.055,.046);face(ink,x,-.22,z+.318,.067,.03)
			for _,y in {-.4,-h+.275} do face(silver,s*edge,y,z+.203,.099,.043) end
		end
	end
	if n==4 or n==7 then
		face(ink,0,-h*.5,z+.24,1.15,.22);face(silver,0,-h*.5,z+.355,1.02,.1)
		face(rail,0,-h*.5,z+.41,.79,.08);face(dark,0,-h*.5,z+.46,.64,.07)
		for j=0,(n==7 and 2 or 1) do
			P(silver,0,-h*.5,z+.523,.098,.71,.085,R(0,0,j*math.pi/(n==7 and 3 or 2)))
		end
		face(white,0,-h*.5,z+.58,.22,.10)
	else
		local a=n==6 and .80 or .56
		P(rail,0,-h*.52,z+.26,a,a,.135,R(0,0,math.pi*.25))
		P(n==6 and C("DC8FFF") or silver,0,-h*.52,z+.35,a*.66,a*.66,.09,R(0,0,math.pi*.25))
		P(dark,0,-h*.52,z+.41,a*.26,a*.26,.06,R(0,0,math.pi*.25))
	end
	if n~=5 then
		for _,s in {-1,1} do P(rail,.52*s,t+.31,0,.17,.37,.25,nil,true) end
		P(silver,0,t+.49,0,1.2,.15,.245,nil,true)
		P(ink,0,t+.48,0,.78,.20,.28,nil,true)
	end
	local pivot=CFrame.new(0,.038,-z)
	lid.WorldPivot=pivot
	local half=math.max((w*.58+1.02)*.82,(h+t+.61)*.56+.33)
	local center=(t+.34-h)*.5
	lens(half,center)
	if animated then
		return function(progress)
			lid:PivotTo(pivot*R(-progress*1.69,0,0))
			lens(half*(1+.22*progress),center+progress*.81,.46-.21*progress)
		end
	end
end
local function itemView(host,n)
	local P,lens=perspective(host,"SampleAccessory")
	local R=CFrame.Angles
	local cylinder=Enum.PartType.Cylinder
	local red=C("F55640");local blue=C("347FF0");local mint=C("32CE9E");local yellow=C("F6C133")
	if n==1 then
		P(blue,0,0,0,2.65,2.07,2.65,nil,false,Enum.PartType.Ball)
		P(C("184682"),0,-.24,0,.42,2.7,2.7,R(0,0,math.pi/2),false,cylinder)
		P(blue,0,-.38,1.11,.205,2.57,2.22,R(0,0,math.pi/2),false,cylinder)
		P(yellow,0,.99,0,.28,.18,.28)
		P(white,0,.18,1.29,.46,.46,.10,R(0,0,.785))
	elseif n==2 then
		for _,s in {-1,1} do
			P(ink,s*.825,0,0,1.50,1.12,.31,R(0,0,s*.09))
			P(mint,s*.825,.035,.17,1.25,.85,.1,R(0,0,s*.09))
			P(white,s*.825,.24,.24,.75,.1,.085,R(0,0,s*.09))
			P(ink,s*1.46,.34,-.70,.19,.26,1.56)
		end
		P(ink,0,.19,.035,.6,.27,.29)
	elseif n==3 then
		for j=-5,5 do
			local a=j*math.pi/10
			P(ink,math.sin(a)*1.19,.08+math.cos(a)*1.54,0,.21,.55,.44,R(0,0,-a))
			P(red,math.sin(a)*1.31,.08+math.cos(a)*1.65,0,.14,.55,.46,R(0,0,-a))
		end
		for _,s in {-1,1} do
			P(ink,s*.95,-.39,0,.47,1.42,1.19,R(0,0,.20*s),false,cylinder)
			P(red,s*1.23,-.38,0,.40,1.43,1.31,R(0,0,.20*s),false,cylinder)
			P(yellow,s*1.47,-.36,0,.09,.81,.8,R(0,0,.20*s),false,cylinder)
		end
	else
		P(yellow,0,-.49,0,.52,2.54,2.54,R(0,0,math.pi/2),false,cylinder)
		P(C("B77314"),0,-.66,0,.16,2.60,2.60,R(0,0,math.pi/2),false,cylinder)
		for j=1,8 do
			local a=j*math.pi/4;local x,z=math.cos(a)*1.0,math.sin(a)*1.0
			P(yellow,x,.18,z,.36,1.13,.36,R(0,-a,0))
			P(red,x,.75,z,.27,.32,.27,R(0,-a,.75))
		end
	end
	lens(2.24,.13,n==3 and .54 or .40)
end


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


end
mountMockCases()
layout()
sf:SetAttribute("Ready",true)


local function expect(v,msg)if not v then error(msg,2)end end
local function hit(name)
 local b=root:FindFirstChild(name,true);expect(b and b.Activated,'missing '..name)
 b.Activated:Fire({UserInputType=Enum.UserInputType.MouseButton1})
 return b
end
local function attr(key,eq)expect(sf:GetAttribute(key)==eq,key..' expected '..tostring(eq)..' got '..tostring(sf:GetAttribute(key))) end
local function mode(value)attr('CaseState',value) end
local function record(b) return {b.Position.X.Offset,b.Position.Y.Offset,b.Size.X.Offset,b.Size.Y.Offset} end
local function checkFit(title,box,w,h,native)
 local x,y,bx,by=unpack(box)
 expect(x>=0 and y>=0 and (x+bx)<=w and (y+by)<=h,title..' beyond safe area '..x..','..y..' '..bx..'x'..by..' in '..w..'x'..h)
 for _,item in native do
  local a,b=item[2][1],item[2][2];local p,q=item[3][1],item[3][2]
  expect(x+bx<=a or y+by<=b or x>=a+p or y>=b+q,title..' overlaps '..item[1])
 end
end
local profiles={{"720p",{1279,662},false,{}},{"1080p",{1918,1022},false,{}},{"1440p",{2558,1382},false,{}},{"4K",{3837,2102},false,{}},{"ultrawide",{3440,1381},false,{}},{"tablet-P",{767,964},true,{{"JumpButton",{597,754},{120,120}},{"ThumbstickStart",{58,778},{148,148}},{"ThumbstickEnd",{96,816},{72,72}}}},{"tablet-L",{1023,709},true,{{"JumpButton",{853,499},{120,120}},{"ThumbstickStart",{58,523},{148,148}},{"ThumbstickEnd",{96,561},{72,72}}}},{"phone-P",{389,704},true,{{"JumpButton",{294,614},{70,70}},{"ThumbstickStart",{29,611},{74,74}},{"ThumbstickEnd",{48,630},{36,36}}}},{"phone-L",{749,331},true,{{"JumpButton",{654,241},{70,70}},{"ThumbstickStart",{29,238},{74,74}},{"ThumbstickEnd",{48,257},{36,36}}}},{"compact-P",{319,428},true,{{"JumpButton",{224,338},{70,70}},{"ThumbstickStart",{29,335},{74,74}},{"ThumbstickEnd",{48,354},{36,36}}}},{"compact-L",{473,261},true,{{"JumpButton",{378,171},{70,70}},{"ThumbstickStart",{29,168},{74,74}},{"ThumbstickEnd",{48,187},{36,36}}}}}
local configurations,actions=0,0
for _,profile in profiles do
 local id,wh,touch,native=unpack(profile);local w,h=unpack(wh)
 UIS.TouchEnabled=touch;root.AbsoluteSize=Vector2.new(w,h)
 for _,scale in {90,100,115} do for _,top in {false,true} do
  walletTop=top;pref=scale;layout()
  checkFit(id..' gear',record(grip),w,h,native);checkFit(id..' wallet',record(wal),w,h,native)
  hit('SettingsGear');expect(opts.Visible,'settings missing')
  checkFit(id..' settings',record(opts),w,h,native)
  hit('Done');expect(not opts.Visible,'settings should close')
  hit('Cases');mode('Select')
  local function panelFit(which)
   local box=record(root:FindFirstChild('CasePanel',true))
   checkFit(id..' '..which,box,w,h,native)
  end
  for n=1,2 do
   panelFit('selector');hit('Odds');attr('CaseOdds',true);hit('Odds');attr('CaseOdds',false)
   hit('Ultimate');attr('CaseTier','Ultimate');hit('Common');attr('CaseTier','Common')
   local rid=sf:GetAttribute('CaseReceipt');local button=hit('PreviewOpen');mode('Opening');panelFit('opening')
   button.Activated:Fire();attr('CaseReceipt',rid+1)
   hit('Skip');mode('Reward');hit('Quicksell');mode('Confirm');hit('CancelSale');mode('Reward')
   hit('Quicksell');local sale=hit('ConfirmSale');mode('Select');sale.Activated:Fire();mode('Select')
   sf:SetAttribute('ReducedMotion',true);hit('PreviewOpen');mode('Reward');attr('MockOutcome','Coral Headphones');hit('Keep');mode('Select')
   sf:SetAttribute('ReducedMotion',false)
   attr('Balance',10000);attr('Tix',36)
   hit('SwitchView');actions+=1
  end
  hit('PreviewOpen');mode('Opening');hit('CloseCases');mode('Closed')
  local count=calls
  for _,f in timers do f() end;table.clear(timers)
  expect(count==calls,'cancelled audio fired')
  configurations+=1
 end end
end
print('PASSED',configurations,'configurations',actions,'view paths',sf:GetAttribute('CaseReceipt'),'mock receipts')
