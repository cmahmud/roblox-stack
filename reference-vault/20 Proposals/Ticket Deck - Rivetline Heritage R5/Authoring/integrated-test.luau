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
local game={GetService=function(_,n) if n=="RunService" then return RS end error(n) end}
local timers,now={},0
local function enqueue(delay,fn) table.insert(timers,{atTime=now+delay,fn=fn}) end
local task={spawn=function() end,delay=enqueue,defer=function(fn) enqueue(0,fn) end}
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
	local touch=UIS.TouchEnabled or (not surface.active and not portrait and h<590 and w<1120)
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
-- Industrial Register: local review only. No server calls, purchases, balance mutations, or saved items.
local names={"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate"}
local costs={25,75,150,350,750,1500,3500}
local paints={C("1E70EE"),C("17723F"),C("B52628"),C("E5A512"),C("161E28"),C("6225B3"),C("C84215")}
local inks={C("245A9F"),C("27643B"),C("9D3029"),C("73520C"),C("28201A"),C("633882"),C("8E3D12")}
local brights={C("86BCFF"),C("65E7A4"),C("FF9184"),C("FEE16A"),C("F6C46B"),C("D69CFF"),C("FFAA63")}
local materials={"Timber & pressed steel","Ribbed green enamel","Low-profile courier shell","Armored survey safe","Barrel-lid coffer","Ribbed violet enclosure","Stepped orange strongbox"}
local locks={"Central steel catch","Steel draw latch","Twin quarter-turn clamps","Offset square cam","Brass toggle latch","Quarter-turn brass lock","Twin brass clasps"}
local labels=names
local paper=C("FCF8EF");local night=C("0C1E29");local text=C("192939");local mid=C("465765")
local pool={{"Harbor Cap",1,35},{"Bayside Shades",2,55},{"Coral Headphones",3,80},{"Solar Crown",4,150},
    {"Frostband Visor",5,375},{"Brasswing Mantle",6,750},{"Signal Lantern",7,1250}}
local odds={{53,23,11,6,4,2,1},{40,29,14,7,5,3,2},{28,29,21,10,6,4,2},{20,20,24,17,9,6,4},
    {14,16,20,23,12,9,6},{11,13,17,21,16,13,9},{9,11,14,17,19,17,13}}
local left,right,center=Enum.TextXAlignment.Left,Enum.TextXAlignment.Right,Enum.TextXAlignment.Center
-- Native camera-fit miniatures. All geometry is local and held only while the surface is open.
local function perspective(host,name)
	local v=Instance.new("ViewportFrame");v.Name=name;v.BackgroundTransparency=1;v.BorderSizePixel=0;v.Active=false
	v.Ambient=C("9CAAB5");v.LightColor=C("FFF4DD");v.LightDirection=Vector3.new(.53,-.86,.74)
	scale(v,0,0,1,1);v.Parent=host
	local cam=Instance.new("Camera");cam.FieldOfView=22;cam.Parent=v;v.CurrentCamera=cam
	local base=Instance.new("Model");base.Name="Local miniature";base.Parent=v
	local hinge=Instance.new("Model");hinge.Name="Lid";hinge.Parent=base
	local gates={Instance.new("Model"),Instance.new("Model")};for _,g in gates do g.Parent=base end
	local cf,rot=CFrame.new,CFrame.Angles
	local function part(col,x,y,z,sx,sy,sz,a,onLid,shape,met,movable)
		local q=Instance.new("Part");q.Name=onLid and "Lid detail" or "Enamel"
		q.Anchored=true;q.CastShadow=false;q.CanCollide=false;q.CanTouch=false;q.CanQuery=false
		q.Size=Vector3.new(sx,sy,sz);q.CFrame=cf(x,y,z)*(a or CFrame.identity)
		q.Color=col;q.Material=met and Enum.Material.Metal or Enum.Material.SmoothPlastic
		if shape then q.Shape=shape end
		q.TopSurface=Enum.SurfaceType.Smooth;q.BottomSurface=Enum.SurfaceType.Smooth
		q.Parent=movable and gates[movable] or onLid and hinge or base
		return q
	end
	local function lens(half,center,left)
		local focal=half/math.tan(math.rad(cam.FieldOfView/2))
		local target=Vector3.new(0,center or 0,0)
		cam.CFrame=CFrame.lookAt(target+Vector3.new(left or .46,.34,1).Unit*focal,target)
	end
	return part,lens,hinge,gates,v
end
local function buildCase(host,n,large,animated)
	local P,lens,lid,gates,vp=perspective(host,"CaseModel")
	local v=Vector3.new
	local R=CFrame.Angles
	local paint=paints[n]
	local rail=n>=5 and C("E8A33C") or n==1 and C("634B30") or C("233648")
	local silver=n>=5 and C("D8B468") or C("B1C0CE")
	local light=paint:Lerp(white,.21)
	local dark=paint:Lerp(ink,.47)
	local w=({3.28,3.75,4.38,3.06,4.26,3.70,4.38})[n]
	local h=({2.08,1.44,1.08,2.72,1.58,2.06,1.66})[n]
	local d=({2.56,2.44,2.32,2.25,2.52,2.75,2.67})[n]
	local t=({.45,.5,.32,.46,.91,.76,.78})[n]
	local z=d/2
	local cylinder=Enum.PartType.Cylinder
	local function face(col,x,y,zz,r,l)
		P(col,x,y,zz,l,r,r,R(0,math.pi/2,0),false,cylinder,true)
	end
	local function panel(c,yy,sx,sy,sz,l)
		if n==2 then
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
	local edge=n==6 and w*.393 or w*.407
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
	local ribs=({6,5,9,5,5,6,5})[n]
	local span=n==6 and w*.82 or w-.2
	for j=1,ribs do
		local x=span*((j-.5)/ribs-.5)
		P(j%2==0 and paint or paint:Lerp(ink,.08),x,-h/2,z+.021,span/ribs-.036,h-.23,.115)
	end
	if n==1 then
		for k=1,4 do
			P(paint:Lerp(white,k%2==0 and .12 or .055),0,-k*h/5,z+.065,w-.24,.26,.109)
		end
		P(C("546479"),0,-h*.58,z+.133,w*.79,.22,.14,nil,false,nil,true)
	end
	for _,s in {-1,1} do
		P(rail,s*edge,-h/2,z+.095,n==4 and .34 or .23,h-.025,.19,nil,false,nil,true)
		if n~=5 and n~=6 then
			P(rail,s*edge,.135+t/2,0,.2,t+.04,d+.15,nil,true)
			P(rail,s*edge,.18+t,0,.2,.09,d+.18,nil,true)
		end
		if n~=2 then
			P(paint,s*(w/2+.03),-h/2,0,.09,h-.24,d-.22)
			for _,u in {-1,1} do
				P(rail,s*(w/2+.058),-h/2,u*(z-.12),.16,h,.24)
			end
			P(ink,s*(w/2+.10),-h*.4,0,.10,.36,.88)
			P(silver,s*(w/2+.156),-h*.335,0,.09,.10,.73)
		end
		local x=s*(n==6 and .74 or w*.302)
		local g=s<0 and 1 or 2
		local axle=CFrame.new(x,-.12,z+.185)
		gates[g].WorldPivot=axle
		P(ink,x,-.12,z+.185,.36,.55,.13)
		P(silver,x,-.11,z+.272,.27,.4,.07,nil,false,nil,true,g)
		P(rail,x,-.08,z+.316,.19,.15,.055,nil,false,nil,true,g)
		if large then
			P(white,x,.02,z+.325,.23,.055,.046);face(ink,x,-.22,z+.318,.067,.03)
			for _,y in {-.4,-h+.275} do face(silver,s*edge,y,z+.203,.099,.043) end
		end
	end
	if n==3 then
		face(ink,0,-h*.5,z+.24,1.15,.22);face(silver,0,-h*.5,z+.355,1.02,.1)
		face(rail,0,-h*.5,z+.41,.79,.08);face(dark,0,-h*.5,z+.46,.64,.07)
		for j=0,(n==7 and 2 or 1) do
			P(silver,0,-h*.5,z+.523,.098,.71,.085,R(0,0,j*math.pi/(n==7 and 3 or 2)))
		end
		face(white,0,-h*.5,z+.58,.22,.10)
	elseif n==4 or n==6 then
		local x=n==4 and .64 or 0
		local a=n==6 and .78 or .58
		P(rail,x,-h*.46,z+.2,a,a,.135)
		P(n==6 and C("D8AE6E") or silver,x,-h*.46,z+.30,a*.74,a*.74,.09,R(0,0,math.pi*.25),false,nil,true)
		P(dark,x,-h*.46,z+.365,a*.20,a*.53,.06)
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
		local pivots={gates[1].WorldPivot,gates[2].WorldPivot}
		return function(f)
			local progress=f.lid or 0
			lid:PivotTo(pivot*R(-progress*1.69,0,0))
			lens(half*(1+.25*progress),center+progress*.80,.46-.19*progress)
			for j,g in gates do
				local ds=if j==1 then f.latchA or 0 else f.latchB or 0
				g:PivotTo(pivots[j]*R(-.41*ds,0,0)*CFrame.new(0,.13*ds,.09*ds))
			end
		end,function(pulse,col) vp.LightColor=C("FFF4DD"):Lerp(col,math.clamp(pulse,0,.6)) end
	end
end
local function itemView(host,n)
	local P,lens,_,_,vp=perspective(host,"SampleAccessory")
	vp.Ambient=C("CCD4E0");vp.LightColor=C("FFF2DB")
	local R=CFrame.Angles
	local cylinder=Enum.PartType.Cylinder
	local red=C("F55640");local blue=C("347FF0");local mint=C("32CE9E");local yellow=C("F6C133")
	if n==1 then
		P(C("14315A"),0,-.005,0,2.72,2.08,2.72,nil,false,Enum.PartType.Ball)
		P(blue,0,.052,.027,2.63,1.99,2.64,nil,false,Enum.PartType.Ball)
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
		-- Real chord lengths and slopes keep the padded band continuous at reveal scale.
		local function band(material,rx,ry,thick,depth)
			for j=-6,5 do
				local a=j*math.pi/12
				local b=(j+1)*math.pi/12
				local ax,ay=rx*math.sin(a),ry*math.cos(a)
				local bx,by=rx*math.sin(b),ry*math.cos(b)
				local dx,dy=bx-ax,by-ay
				P(material,(ax+bx)*.5,.08+(ay+by)*.5,0,math.sqrt(dx*dx+dy*dy)+.046,thick,depth,R(0,0,math.atan2(dy,dx)))
			end
		end
		band(ink,1.19,1.54,.21,.44)
		band(red,1.31,1.65,.14,.46)
		for _,s in {-1,1} do
			P(ink,s*.95,-.39,0,.47,1.42,1.19,R(0,0,.20*s),false,cylinder)
			P(red,s*1.23,-.38,0,.40,1.43,1.31,R(0,0,.20*s),false,cylinder)
			P(yellow,s*1.47,-.36,0,.09,.81,.8,R(0,0,.20*s),false,cylinder)
		end
	elseif n==5 then
		-- Frostband visor: one wide pane, jagged frost edge and black backing.
		local frost=C("BFF7FD")
		local teal=C("07506B")
		P(ink,0,0,0,2.70,1.14,.51)
		P(C("239DCC"),0,-.01,.31,2.51,.82,.22)
		P(frost,0,.34,.45,2.47,.14,.10)
		P(C("4BDEEC"),0,-.28,.45,2.46,.07,.09)
		for _,side in {-1,1} do
			P(teal,side*1.22,.03,-.6,.24,.81,1.34,R(0,-side*.29,0))
			P(white,side*.88,.10,.48,.26,.09,.07,R(0,0,.39))
			P(teal,side*.55,-.18,.46,.27,.10,.08,R(0,0,.54))
		end
		P(ink,0,.1,-1.25,2.04,.33,.23)
	elseif n==6 then
		-- Brasswing mantle: wings hold the silhouette at thumbnail size; no text or logo.
		local brass=C("D7A33E")
		local deep=C("482315")
		local cream=C("FFF0A8")
		for _,side in {-1,1} do
			P(deep,side*.97,.08,.02,1.35,.48,.27,R(0,0,side*.57))
			P(brass,side*.93,.19,.16,1.26,.33,.13,R(0,0,side*.57))
			for j=1,4 do
				P(j==1 and cream or brass,side*(.63+.29*j),.10+.17*j,.13-j*.085,.23,.95-.10*j,.17,R(0,0,-side*(.67+j*.11)),false,nil,true)
			end
			P(ink,side*.61,-.17,.07,.70,.21,.22,R(0,0,side*.36))
		end
		P(deep,0,-.01,.2,.70,.83,.35,R(0,0,.785))
		P(C("FA5F6E"),0,.02,.43,.43,.54,.19,R(0,0,.785))
		P(cream,-.08,.18,.55,.11,.14,.06,R(0,0,.785))
	elseif n==7 then
		-- Signal lantern: octagonal cage and loop read completely differently from hats.
		local gold=C("EDAB3C")
		local old=C("55310E")
		P(C("FFC95E"),0,0,0,1.28,1.30,1.28, R(0,0,math.pi/2),false,cylinder)
		P(C("FFF0B3"),0,-.05,.36,1.02,.78,.55,nil,false,Enum.PartType.Ball)
		for _,y in {-.78,.74} do
			P(old,0,y,0,.25,1.70,1.70,R(0,0,math.pi/2),false,cylinder)
			P(gold,0,y+.08,0,.12,1.66,1.66,R(0,0,math.pi/2),false,cylinder)
		end
		for j=1,6 do
			local a=math.pi*j/3
			P(old,math.sin(a)*.71,-.05,math.cos(a)*.71,.14,1.43,.14,nil,false,nil,true)
		end
		P(gold,0,.98,0,.47,.31,.44,nil,false,nil,true)
		P(old,-.23,1.22,0,.14,.41,.21,R(0,0,.24))
		P(old,.23,1.22,0,.14,.41,.21,R(0,0,-.24))
		P(gold,0,1.44,0,.48,.13,.18)

	else
		P(yellow,0,-.49,0,.52,2.54,2.54,R(0,0,math.pi/2),false,cylinder)
		P(C("734515"),0,-.66,0,.16,2.63,2.63,R(0,0,math.pi/2),false,cylinder)
		for j=1,8 do
			local a=j*math.pi/4;local x,z=math.cos(a)*1.0,math.sin(a)*1.0
			P(yellow,x,.18,z,.36,1.13,.36,R(0,-a,0))
			P(red,x,.75,z,.27,.32,.27,R(0,-a,.75))
		end
	end
	lens(n==6 and 2.36 or (n>=5 and 1.90 or 2.02),n==7 and .27 or .13,n==3 and .50 or (n>=5 and .30 or .39))
end


-- Only rebuild artist-authored, locally embedded geometry. No asset reads, external IDs, or uploads.
local caseGeometry,currentWanted,worker=nil,nil,false
local mounts={}
local v3=Vector3.new
local cf=CFrame.new
local function asV(q)
	return q and v3(q[1],q[2],q[3]) or v3(0,0,0)
end
local function meshLoader(module)
	local AS=game:GetService("AssetService")
	local t=require(module)
	local model=Instance.new("Model");model.Name="Industrial authored shell"
	model.WorldPivot=CFrame.identity
	local groupBy={}
	for _,name in {"base","lid","latch1","latch2"} do
		local m=Instance.new("Model");m.Name=name;m.Parent=model
		local p=name=="lid" and asV(t.lidPivot) or asV(t.latchPivots[name])
		m.WorldPivot=cf(p)
		groupBy[name]=m
	end
	local live={}
	local function solid(i,g)
		local em=AS:CreateEditableMesh()
		assert(em,"EditableMesh budget unavailable")
		table.insert(live,em)
		local low=v3(g.v[1],g.v[2],g.v[3])
		local high=low
		for j=1,#g.v,3 do
			low=low:Min(v3(g.v[j],g.v[j+1],g.v[j+2]))
			high=high:Max(v3(g.v[j],g.v[j+1],g.v[j+2]))
		end
		local m=(low+high)*.5
		local positions,verts={},{}
		for j=1,#g.v,3 do
			local v=v3(g.v[j],g.v[j+1],g.v[j+2])-m
			local n=(j+2)/3
			positions[n]=v;verts[n]=em:AddVertex(v)
		end
		local ni,c=1,0
		local sample=g.c[1]
		local id=em:AddColor(rgb(sample[1],sample[2],sample[3]),1)
		for j=1,#g.f,3 do
			if c==sample[4] then
				ni+=1;c=0;sample=g.c[ni];assert(sample,"missing palette range")
				id=em:AddColor(rgb(sample[1],sample[2],sample[3]),1)
			end
			local a,b,d=g.f[j],g.f[j+1],g.f[j+2]
			local dir=(positions[b]-positions[a]):Cross(positions[d]-positions[a])
			if dir.Magnitude>.000001 then
				local n=em:AddNormal(dir.Unit)
				local f=em:AddTriangle(verts[a],verts[b],verts[d])
				em:SetFaceNormals(f,{n,n,n})
				em:SetFaceColors(f,{id,id,id})
			end
			c+=1
		end
		local result,content
		local ok=pcall(function() result,content=AS:CreateDataModelContentAsync(Content.fromObject(em)) end)
		local opaque=ok and result==Enum.CreateContentResult.Success
		local mp=AS:CreateMeshPartAsync(opaque and content or Content.fromObject(em),{CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Precise})
		assert(mp,"MeshPart creation unavailable")
		if opaque then
			em:Destroy();table.remove(live,#live)
		end
		mp.Name=g.k..(g.metal and " alloy" or " enamel")
		mp.Color=Color3.new(1,1,1)
		mp.Material=g.metal and Enum.Material.Metal or Enum.Material.SmoothPlastic
		mp.Anchored=true;mp.CastShadow=false;mp.CanCollide=false;mp.CanTouch=false;mp.CanQuery=false
		mp.Size=mp.MeshSize
		mp.CFrame=cf(m)
		mp.Parent=groupBy[g.k]
	end
	local ok,err=pcall(function() for i,g in ipairs(t.groups) do solid(i,g) end end)
	if not ok then
		model:Destroy();for _,mesh in live do mesh:Destroy() end
		error(err,0)
	end
	return model,t,live
end
local function release(g)
	if not g then return end
	g.model:Destroy()
	for _,mesh in g.live do mesh:Destroy() end
end
local rejects={}
local function forgetMesh()
	currentWanted=nil;table.clear(mounts)
end
local function scheduleMesh(i)
	if not RS:IsStudio() or not script then return end
	currentWanted=i
	if not (caseGeometry and caseGeometry.index==i) then
		for k in mounts do if k~=i then mounts[k]=nil end end
	end
	if worker or rejects[i] or (caseGeometry and caseGeometry.index==i) then return end
	local module=script:FindFirstChild("IndustrialMesh"..i)
	if not module then return end
	worker=true
	sf:SetAttribute("CaseMeshStage","Building local geometry")
	task.spawn(function()
		local ok,model,data,live=pcall(meshLoader,module)
		if ok then
			local entry={index=i,model=model,data=data,live=live}
			if currentWanted==i then
				local old=caseGeometry
				caseGeometry=entry
				local fn=mounts[i];mounts[i]=nil
				if fn then fn(true) end
				release(old)
				sf:SetAttribute("CaseMeshStage","Embedded local geometry")
			else release(entry) end
		else
			rejects[i]=true
			if currentWanted==i then
				sf:SetAttribute("CaseMeshStage","Native fallback")
				sf:SetAttribute("CaseMeshError",tostring(model):sub(1,210))
				local fn=mounts[i];mounts[i]=nil
				if fn then fn(false) end
			end
		end
		worker=false
		if currentWanted and i~=currentWanted then scheduleMesh(currentWanted) end
	end)
end
local function mountAuthored(host,c,i,animated)
	local vp=Instance.new("ViewportFrame");vp.Name="AuthoredCase"
	vp.BackgroundTransparency=1;vp.BorderSizePixel=0;vp.Active=false
	vp.Ambient=C("A2ADBB");vp.LightColor=C("FFF4DD");vp.LightDirection=Vector3.new(.56,-.84,.8)
	scale(vp,0,0,1,1);vp.Parent=host
	local camera=Instance.new("Camera");camera.FieldOfView=25;camera.Parent=vp;vp.CurrentCamera=camera
	local m=c.model:Clone();m.Parent=vp
	local t=c.data
	local lid=m:FindFirstChild("lid");local a=m:FindFirstChild("latch1");local b=m:FindFirstChild("latch2")
	local low,high=asV(t.min),asV(t.max)
	local center=(low+high)*.5
	local dir=v3(.53,.4,-1).Unit
	local fitBasis=CFrame.lookAt(dir,Vector3.zero)
	local tangent=math.tan(math.rad(camera.FieldOfView*.5))
	local corners={}
	for _,x in {low.X,high.X} do for _,y in {low.Y,high.Y} do for _,z in {low.Z,high.Z} do
		table.insert(corners,fitBasis:VectorToObjectSpace(v3(x,y,z)-center))
	end end end
	local localCorners={}
	if animated then
		for name,pair in pairs(t.groupBounds) do
			local aa,bb=asV(pair[1]),asV(pair[2]);local pts={}
			for _,x in {aa.X,bb.X} do for _,y in {aa.Y,bb.Y} do for _,z in {aa.Z,bb.Z} do
				table.insert(pts,v3(x,y,z))
			end end end
			localCorners[name]=pts
		end
	end
	local function cameraFit(transforms)
		local im=host.AbsoluteSize
		local px,py=im.X,im.Y
		if px<2 or py<2 then px,py=host.Size.X.Offset,host.Size.Y.Offset end
		local ax=px>=2 and py>=2 and px/py or 1
		local points,target=corners,center
		if transforms then
			local poses={}
			local lo,hi
			for name,p in pairs(localCorners) do
				local xf=transforms[name] or CFrame.identity
				for _,v in ipairs(p) do
					local q=xf:PointToWorldSpace(v)
					lo=lo and lo:Min(q) or q;hi=hi and hi:Max(q) or q
					table.insert(poses,q)
				end
			end
			target=(lo+hi)*.5
			points=poses
		end
		local d=0
		local wx=transforms and .84 or .875
		local wy=transforms and .80 or .84
		for _,p in ipairs(points) do
			local q=transforms and fitBasis:VectorToObjectSpace(p-target) or p
			d=math.max(d,q.Z+math.abs(q.X)/(tangent*ax*wx),q.Z+math.abs(q.Y)/(tangent*wy))
		end
		camera.CFrame=CFrame.lookAt(target+dir*(d+.035),target)
	end
	local function inspectPose(f)
		local tLid=f.lid or 0
 		local hp=cf(asV(t.lidPivot))
		local hinge=CFrame.Angles(tLid*1.65,0,0)
		local lidDelta=hp*hinge*hp:Inverse()
		lid:PivotTo(hp*hinge)
		local xf={lid=lidDelta}
		for j,model in {a,b} do
			local n=model.Name
			local p=t.latchPivots[n]
			if p then
				local q=if b and t.latchPivots.latch2 then (j==1 and f.latchA or f.latchB) or 0 else math.max((f.latchA or 0)*.37,(f.latchB or 0))
				local angle=math.rad(t.latchDegrees and t.latchDegrees[n] or 55)
				local axis=t.latchAxes and t.latchAxes[n] or "X"
				local motion
				if axis=="Z" then motion=CFrame.Angles(0,0,q*angle)*cf(0,0,-.057*q)
				elseif axis=="Y" then motion=CFrame.Angles(0,q*angle,0)*cf(0,0,-.052*q)
				elseif i==2 then motion=cf(.21*q,-.02*q,-.042*q)*CFrame.Angles(q*.15,0,0)
				elseif i==5 then motion=cf(0,.22*q,-.15*q)*CFrame.Angles(q*.43,0,0)
				elseif i==7 then motion=cf((j==1 and -.15 or .15)*q,.05*q,-.07*q)*CFrame.Angles(q*angle,0,0)
				else motion=cf(0,.045*q,-.055*q)*CFrame.Angles(q*angle,0,0) end
				local pivot=cf(asV(p))*motion
				local world=i==6 and pivot or lidDelta*pivot
				model:PivotTo(world)
				xf[n]=world*cf(asV(p)):Inverse()
			end
		end
		cameraFit(animated and xf or nil)
	end
	inspectPose({})
	if not animated then host:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if vp.Parent then cameraFit() end end) end
	return inspectPose,function(tint,col) vp.LightColor=C("FFF4DD"):Lerp(col,math.clamp(tint,0,.62)) end
end
local catalogIcon
local function mountCase(host,i,animated,prefer,stillRelevant,locked)
	local currentPose={}
	local move,light=function() end,function() end
	local function authored()
		host:ClearAllChildren()
		move,light=mountAuthored(host,caseGeometry,i,animated)
		move(currentPose)
		sf:SetAttribute("CaseModelSource","Authoring mesh")
		sf:SetAttribute("CaseMeshError","")
	end
	local function fallback()
		host:ClearAllChildren()
		local m,l=buildCase(host,i,true,animated)
		if m then move=m end;if l then light=l end
		sf:SetAttribute("CaseModelSource","Native geometry fallback")
		sf:SetAttribute("CaseMeshStage","Native fallback")
	end
	if prefer and caseGeometry and caseGeometry.index==i then
		currentWanted=i
		for k in mounts do if k~=i then mounts[k]=nil end end
		authored()
	elseif not locked and prefer and RS:IsStudio() and script and script:FindFirstChild("IndustrialMesh"..i) and not rejects[i] then
		-- A still of the exact selected case replaces the unrelated primitive proxy during cold load.
		local poster=frame(host,"PreviewPoster",ink,1)
		scale(poster,.19,.17,.62,.58)
		catalogIcon(poster,i)
		local note=label(host,"PreviewStatus","Preparing 3D preview…","body",13,C("CEE0EC"),Enum.TextXAlignment.Center)
		scale(note,.05,.76,.90,.16)
		sf:SetAttribute("CaseModelSource","Authored preview loading")
		mounts[i]=function(available)
			if host.Parent and stillRelevant() then
				if available and caseGeometry and caseGeometry.index==i then authored() else fallback() end
			end
		end
		scheduleMesh(i)
	else
		fallback()
	end
	return function(f) currentPose=f;move(f) end,function(t,c) light(t,c) end
end

local paintedIcons={}
catalogIcon=function(host,i)
	local ei=paintedIcons[i]
	if ei==nil and RS:IsStudio() and script then
		local source=script:FindFirstChild("IndustrialIcon"..i)
		local ok,result=pcall(function()
			assert(source,"No attached art")
			local img=game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(64,52)})
			assert(img,"EditableImage budget unavailable")
			local contents=require(source)
			local written,why=pcall(function()
				img:WritePixelsBuffer(Vector2.new(),Vector2.new(64,52),buffer.fromstring(contents))
			end)
			if not written then img:Destroy();error(why,0) end
			return img
		end)
		ei=ok and result or false
		paintedIcons[i]=ei
	end
	if ei then
		local icon=Instance.new("ImageLabel");icon.Name="AuthoringCaseIcon"
		icon.BackgroundTransparency=1;icon.ImageContent=Content.fromObject(ei)
		icon.ScaleType=Enum.ScaleType.Fit;scale(icon,0,0,1,1);icon.Parent=host
		sf:SetAttribute("CaseIconSource","Authored at 64×52")
	else
		buildCase(host,i,false)
		sf:SetAttribute("CaseIconSource","Simplified native fallback")
	end
end


local OpeningMotion=(function()
-- Ticket Deck / Cases opening: deterministic, presentation only.
local RunService = game:GetService("RunService")
local Motion = {}

-- Times are seconds from confirmed preview. Lid = hinge start; reel = start of belt;
-- lock = winning artwork reaches the fixed pointer; finish = reward handoff.
-- pitch/gain tint local bundled cues only. Mass affects the 3D recoil transform.
local profiles = {
	Common    = {a=.12,b=.23,lid=.28,reel=.64,lock=2.35,finish=2.64,pitch=1.12,mass=.36,mode="paired-catch",heat=.22},
	Uncommon  = {a=.10,b=.29,lid=.32,reel=.69,lock=2.44,finish=2.76,pitch=1.22,mass=.32,mode="offset-catch",heat=.30},
	Rare      = {a=.14,b=.20,lid=.26,reel=.62,lock=2.42,finish=2.75,pitch=1.01,mass=.59,mode="linked-clamps",heat=.40},
	Epic      = {a=.16,b=.30,lid=.34,reel=.75,lock=2.55,finish=2.91,pitch=1.18,mass=.48,mode="rotary-release",heat=.52},
	Legendary = {a=.15,b=.35,lid=.40,reel=.86,lock=2.62,finish=3.04,pitch=.84,mass=.81,mode="heavy-bolt",heat=.62},
	Mythical  = {a=.11,b=.31,lid=.34,reel=.76,lock=2.62,finish=3.03,pitch=1.09,mass=.29,mode="sliding-sleeve",heat=.72},
	Ultimate  = {a=.16,b=.39,lid=.45,reel=.94,lock=2.80,finish=3.23,pitch=.76,mass=1,mode="bilateral-dogs",heat=.77},
}
local order = {"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate"}
local reducedEnd = .20
local minTickInterval = 1/9
local tickGate = .035
local function limit(x) return math.clamp(x,0,1) end
local function ease(x) return x*x*(3-2*x) end
local function smooth(a,b,t) return ease(limit((t-a)/(b-a))) end

local function forTier(tier)
	if typeof(tier) == "number" then return profiles[order[tier]] or profiles.Common end
	return profiles[tier] or profiles.Common
end
function Motion.Profile(tier) return table.clone(forTier(tier)) end
function Motion.Duration(tier,reduced) return if reduced then reducedEnd else forTier(tier).finish end

-- Normalized sample fields: latchA/latchB, latch, lid, lift, reel, landing, settle,
-- light, spark, reward are [0,1]; shake is signed [-1,1]. The reel endpoints are
-- exactly 0 and 1; multiply by current-layout start/end Δ to keep the winner pinned.
-- light is a warm in-case rig intensity, spark only a short masked dust plume.
-- No shader, full-screen flash or camera motion should be attached to either value.
-- "mode" is per-tier creative intent (pivot rig interpretation is a renderer choice).
function Motion.Sample(tier,elapsed,reduced)
	local p=forTier(tier)
	local t=math.max(0,elapsed)
	if reduced then
		local reward=smooth(.085,reducedEnd,t)
		-- Direct still-open pose on alternate static frame; no mechanical transform
		-- interpolation, lift, scroll, brightening, or transient particles.
		return {elapsed=t,latchA=1,latchB=1,latch=1,lid=1,lift=1,reel=1,reelFrame=1,
			landing=1,settle=1,light=0,spark=0,reward=reward,shake=0,mode=p.mode,
			phase=if t>=reducedEnd then "done" else "reduced",reduced=true}
	end
	local a=smooth(p.a,p.a+.065,t)
	local b=smooth(p.b,p.b+.075,t)
	local rawLid=limit((t-p.lid)/(p.reel-p.lid))
	local lid=if p.mode=="heavy-bolt" or p.mode=="bilateral-dogs"
		then ease(rawLid) else 1-(1-rawLid)^2
	local lift=smooth(p.lid+.045,p.reel+.085,t)
	local v=limit((t-p.reel)/(p.lock-p.reel))
	-- Match speeds at the join. Short eased take-up, then a long brake with a
	-- moving final ticket rather than a cubic's near-stationary last third.
	local accel,power=.071,2.06
	local junction=power*accel/(2*(1-accel)+power*accel)
	local reel=if v<accel then junction*(v/accel)^2 else
		1-(1-junction)*(1-(v-accel)/(1-accel))^power
	local landing=smooth(p.lock-.21,p.lock,t)
	local settle=smooth(p.lock,p.finish,t)
	-- Steel catches turn under the key light; a softer warm fill rises as the
	-- lid clears and dies before the reel is fully out. No camera or world FX.
	local key=smooth(p.b-.02,p.b+.06,t)*(1-smooth(p.b+.06,p.b+.17,t))
	local bloom=smooth(p.lid+.015,p.lid+.16,t)*(1-smooth(p.reel-.035,p.reel+.085,t))
	local light=limit(.085*key+(.15+.44*p.heat)*bloom)
	local dust=limit((.53+.53*p.heat)*smooth(p.lid+.04,p.lid+.115,t)*(1-smooth(p.reel-.115,p.reel+.035,t)))
	local n=t-p.b
	local shake=if n<=0 or n>.25 then 0 else p.mass*math.sin(n*38)*math.exp(-n*18)
	return {elapsed=t,latchA=a,latchB=b,latch=(a+b)*.5,lid=lid,lift=lift,reel=reel,reelFrame=v,
		landing=landing,settle=settle,light=light,spark=dust,reward=smooth(p.lock+.035,p.finish,t),
		shake=shake,mode=p.mode,phase=if t>=p.finish then "done" elseif t>=p.lock then
			"settle" elseif t>=p.reel then "reel" elseif t>=p.lid then "hinge" else "latch",reduced=false}
end

-- Begin({tier=string|1..7,reduced=bool,ticks=number,callbacks={
--   frame(frame), sound(cue,pitch,gain), complete(reason), hush()
-- }}) -> controller with :Skip(), :Reduce(), :Cancel(), :LastFrame(), :IsActive()
-- Any orientation/wallet/layout rebuild may reapply controller:LastFrame() to
-- a replacement renderer; never restart the clock, result, or sound sequence.
-- "ticks" = number of center distances crossed from starting item to winner
-- (16 default). No negative drift, no wrap and no fake near-miss.
function Motion.Begin(config)
	local p=forTier(config.tier)
	local cb=config.callbacks
	local ticks=math.clamp(math.floor(config.ticks or 16),1,64)
	local reduced=config.reduced==true
	local life=true
	local conn
	local elapsed=0
	local emitted={}
	local lastTick=-math.huge
	local tickIndex=0
	local lastFrame
	local controller={}
	local function slot(t,id,pitch,gain)
		if elapsed<t or emitted[id] or not life then return end
		emitted[id]=true
		-- Do not play late hinge cues over an already-visible later phase after a
		-- large frame hitch. Actual terminal reward remains correct regardless.
		if elapsed-t<.19 and cb.sound then cb.sound(id,pitch,gain) end
	end
	local function disconnect()
		if conn then conn:Disconnect();conn=nil end
	end
	local function stepFrame(t)
		lastFrame=Motion.Sample(config.tier,t,reduced)
		cb.frame(lastFrame)
		return lastFrame
	end
	local function finish(reason,alreadyFramed)
		if not life then return end
		life=false
		disconnect()
		if reason~="natural" and cb.hush then cb.hush() end
		if not alreadyFramed then stepFrame(Motion.Duration(config.tier,reduced)) end
		cb.complete(reason)
	end
	function controller:Cancel()
		if not life then return end
		life=false
		disconnect()
		if cb.hush then cb.hush() end
	end
	function controller:Skip() finish("skip",false) end
	function controller:Reduce()
		if not life or reduced then return end
		reduced=true
		elapsed=0
		if cb.hush then cb.hush() end
		stepFrame(0)
	end
	function controller:LastFrame() return lastFrame end
	function controller:IsActive() return life end
	local function step(dt)
		if not life then return end
		elapsed+=math.max(0,dt)
		local f=stepFrame(elapsed)
		if not life then return end
		if not reduced then
			slot(p.a,"catchA",p.pitch*1.16,.24)
			slot(p.b,"catchB",p.pitch*.88,.32)
			slot(p.lid+.05,"hinge",p.pitch*.84,.21+p.mass*.14)
			-- The ribbon takes weight just as the lid reaches its stop.
			slot(p.reel-.042,"feed",1.28-p.mass*.18,.15+.12*p.heat)
			local n=math.min(ticks-1,math.floor(f.reel*ticks+.00001))
			if n>tickIndex then
				tickIndex=n -- never replay skipped ticks after a hitch or rAF pause
				if elapsed-lastTick>=minTickInterval and elapsed<p.lock-tickGate and cb.sound then
					lastTick=elapsed
					cb.sound("tick",(1.41-.25*f.reel)*(1+.025*(n%2)),.145+.048*f.reel)
				end
			end
			-- Resolve at exactly the fixed index. The extra upper partial is
			-- reserved for the three brass tiers, never a longer celebration.
			slot(p.lock,"seat",1+.14*p.heat,.37+.06*p.heat)
			if p.heat>=.62 then slot(p.lock+.082,"chord",1.26,.17) end
			slot(p.lock+.143,"accent",if p.heat>=.52 then 1.50 else 1.335,.24+.09*p.heat)
		end
		if f.phase=="done" then finish("natural",true) end
	end
	stepFrame(0)
	if life then conn=(config.clockSignal or RunService.RenderStepped):Connect(step) end
	return controller
end

-- A local cut-up of three bundled, non-spatial samples. The first 20–55ms
-- of the two percussion files are mostly silence. Trim those at the source;
-- no external assets, SoundService mix changes, loops or upload dependencies.
local click="rbxasset://sounds/volume_slider.ogg"
local body="rbxasset://sounds/action_jump_land.mp3"
local pin="rbxasset://sounds/action_jump.mp3"
function Motion.MakeAudio(parent, mutedGetter)
	local api={}
	local destroyed=false
	local generation=0
	local pools={}
	local samples={}
	local function bank(key,asset,n,seek)
		local pack={next=1,voices={},seek=seek}
		for i=1,n do
			local v=Instance.new("Sound")
			v.Name="Cases_"..key..i;v.SoundId=asset;v.Volume=0;v.Parent=parent
			table.insert(pack.voices,v)
		end
		pools[key]=pack
		table.insert(samples,pack.voices[1])
	end
	bank("Steel",pin,3,.057)
	bank("Oak",body,2,.018)
	bank("Bell",click,4,0)
	if ContentProvider then
		task.spawn(function() pcall(function() ContentProvider:PreloadAsync(samples) end) end)
	end
	local function hit(key,rate,gain)
		local pool=pools[key]
		local voice=pool.voices[pool.next]
		pool.next=pool.next%#pool.voices+1
		voice:Stop()
		voice.PlaybackSpeed=math.clamp(rate,.60,2.18)
		voice.Volume=math.clamp(gain,0,.92)
		voice.TimePosition=pool.seek
		voice:Play()
	end
	function api:Stop()
		generation+=1
		for _,pool in pairs(pools) do
			for _,voice in ipairs(pool.voices) do voice:Stop() end
		end
	end
	function api:Play(cue,pitch,gain)
		if destroyed then return end
		if mutedGetter and mutedGetter() then self:Stop();return end
		if cue=="catchA" then
			hit("Steel",pitch*1.40,gain*2.22)
			hit("Bell",pitch*1.04,gain*.36)
		elseif cue=="catchB" then
			hit("Oak",pitch*1.63,gain*1.79)
			hit("Steel",pitch*1.39,gain*2.04)
		elseif cue=="hinge" then
			hit("Oak",pitch,gain*2.3)
		elseif cue=="feed" then
			hit("Steel",pitch*1.25,gain*2.6)
			hit("Bell",pitch*.75,gain*.32)
		elseif cue=="tick" then
			-- Keep the pulse dry. High register and no pitched stock menu
			-- beeps on each ticket; the brass interval belongs to the winner.
			hit("Steel",pitch*1.36,gain*2.83)
		elseif cue=="seat" then
			hit("Oak",1.34,gain*1.83)
			hit("Bell",pitch,gain*.59)
		elseif cue=="chord" or cue=="accent" then
			hit("Bell",pitch,gain*.63)
		elseif cue=="kept" then
			hit("Steel",pitch*1.4,gain*2.08)
			hit("Bell",pitch*.90,gain*.38)
		elseif cue=="sold" then
			-- A two-part cash drawer and high coin reply. No queued sound can
			-- escape a close, a new preview, or a mute/unmute in between.
			hit("Oak",1.8,gain*1.58)
			hit("Bell",pitch*1.335,gain*.52)
			local id=generation
			task.delay(.079,function()
				if destroyed or generation~=id or (mutedGetter and mutedGetter()) then return end
				hit("Bell",pitch*2,gain*.50)
			end)
		end
	end
	function api:Loaded()
		if destroyed then return false end
		for _,voice in ipairs(samples) do if not voice.IsLoaded then return false end end
		return true
	end
	function api:Destroy()
		if destroyed then return end
		self:Stop()
		destroyed=true
		for _,pool in pairs(pools) do
			for _,voice in ipairs(pool.voices) do voice:Destroy() end
		end
		table.clear(pools);table.clear(samples)
	end
	return api
end

return Motion

end)()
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
-- The register grows from the Cases key, not from the middle of the desktop.
-- Use the exact same integer-row plan for sizing and drawing, including after rotation.
local registerInks={C("0B54BA"),C("006D39"),C("BE1C36"),C("875700"),C("1D1620"),C("7720B2"),C("B23707")}
local function registerPlan(w,h)
	local factor=pref/100
	local footer=h<200 and 48 or 56
	local room=math.max(48,h-48-footer)
	local minimum=UIS.TouchEnabled and 48 or 36
	local wanted=math.max(minimum,math.floor(42*factor+.5))
	local wide=w>=504 and room>=144
	local stack=not wide and room>=84+2*minimum
	local reserve=stack and 84 or 0
	local count=math.clamp(math.floor((room-reserve)/minimum),1,#names)
	local step=math.min(wanted,math.floor((room-reserve)/count))
	local listHeight=step*count
	local hero=stack and math.min(math.floor(120*factor+.5),room-listHeight) or 0
	local listWidth=wide and math.floor(w*.475+.5) or w
	return listHeight+hero+48+footer,footer,listWidth,step,count,hero,wide
end
local function registerBounds(w,h,phone,landscape,mx,safeEnd)
	-- Leave the upper-right player list clear on compact views and preserve the
	-- native jump/thumbstick gutters. The very shortest layout keeps two rows.
	local y0=phone and (h<320 and 65 or 72) or 8
	local bottom=landscape and h<320 and h-4 or safeEnd
	if bottom-y0<144 then y0=math.max(4,bottom-144) end
	local width=math.min(w-mx*2,math.floor(580*pref/100+.5))
	local height,_,listWidth=registerPlan(width,bottom-y0)
	local x=math.floor((w-width)/2)
	local y=y0+math.floor((bottom-y0-height)/2)
	if not phone then
		local q=cells[2].button
		local anchor=deck.Position.X.Offset+q.Position.X.Offset+q.Size.X.Offset*.5
		x=math.clamp(math.floor(anchor-listWidth*.5),mx,w-width-mx)
		y=bottom-height
	end
	return x,math.max(0,y),width,height,phone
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
	if not opening then return registerBounds(w,h,phone,landscape,mx,safeEnd) end
	-- A tiny landscape keeps the close control below the native top player overlay.
	if landscape and h<320 and safeEnd>=232 then
		my=math.min(56,safeEnd-200);area=safeEnd-my
	end
	local height=math.min(area,math.floor(385*f))
	local width=math.min(w-mx*2,math.floor(895*f))
	local x=math.floor((w-width)/2)
	local y=math.floor((area-height)/2)+my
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
-- Snap only after the native drag / momentum has settled. One pending timer
-- per list, never a frame loop. A new selection or reflow creates a fresh list.
local function snapList(rows,step,count,total,first)
	local limit=math.max(0,total-count)
	rows.CanvasSize=UDim2.fromOffset(0,total*step)
	rows.ScrollingEnabled=limit>0
	rows.ScrollBarThickness=limit>0 and 5 or 0
	rows.ScrollBarImageTransparency=0
	rows.ClipsDescendants=true
	if limit==0 then return end
	rows.ElasticBehavior=Enum.ElasticBehavior.Never
	local function place(n)
		rows.CanvasPosition=Vector2.new(0,math.clamp(n,0,limit)*step)
	end
	place(first)
	local down,queued,updated=nil,false,0
	local function settleList()
		if not rows.Parent then return end
		local idle=os.clock()-updated
		if idle<.15 then task.delay(.16-idle,settleList);return end
		queued=false
		if down and down.UserInputState~=Enum.UserInputState.End and down.UserInputState~=Enum.UserInputState.Cancel then return end
		local current=rows.CanvasPosition.Y
		local nearest=math.clamp(math.floor(current/step+.5),0,limit)
		if math.abs(current-nearest*step)>.01 then place(nearest) end
	end
	local function moved()
		updated=os.clock()
		if not queued then queued=true;task.delay(.16,settleList) end
	end
	rows.InputBegan:Connect(function(input) if typ(input) then down=input end end)
	rows.InputEnded:Connect(function(input) if input==down then down=nil;moved() end end)
	rows:GetPropertyChangedSignal("CanvasPosition"):Connect(moved)
end
local function displayOdds(x,y,w,h)
	local count=math.clamp(math.floor(h/36),1,#pool)
	local lh=math.min(54,math.floor(h/count))
	local top=math.floor((h-lh*count)*.5)
	local f=makeList(x,y+top,w,lh*count)
	for i,def in ipairs(pool) do
		local slot=edge(f,"OddsLine",paper,0,lh*(i-1),w-5,lh)
		local artwork=frame(slot,"Thumbnail",ink,1);local k=lh-2;box(artwork,6,1,k,k);itemView(artwork,i)
		readout(slot,"Item",def[1],k+16,0,w-k-90,lh,19,text,nil,left)
		readout(slot,"Percent",tostring(odds[index][i]).."%",w-66,0,52,lh,20,registerInks[def[2]],Enum.Font.SourceSansBold,right)
		if i<#pool then edge(slot,"RowSeam",C("D3D1C8"),k+16,lh-1,w-k-30,1,.3) end
	end
	snapList(f,lh,count,#pool,0)
end
local function rowsAt(x,y,w,step,count)
	local rows=makeList(x,y,w,step*count)
	local rw=w-(count<#names and 7 or 0)
	local iw=math.min(math.floor((step-5)*64/52),rw<250 and 47 or 56)
	local leftEdge=iw+14
	local priceWidth=rw<250 and 54 or 61
	local nameWidth=rw-leftEdge-priceWidth-14
	local nameSize=math.clamp(math.floor(26*pref/100+.5),22,math.max(22,math.min(30,math.floor(nameWidth/4.65))))
	for i,name in ipairs(names) do
		local selectedRow=i==index
		local col=registerInks[i]
		local row=button(rows,name);box(row,0,(i-1)*step,rw,step)
		local rest=selectedRow and paper:Lerp(col,.085) or paper
		row.BackgroundColor3=rest;row.BackgroundTransparency=0
		local glow=frame(row,"CaseIcon",ink,1)
		box(glow,8,2,iw,step-4);catalogIcon(glow,i)
		readout(row,"Tier",name.." Case",leftEdge,0,nameWidth,step-1,nameSize,col,Enum.Font.Antique,left)
		readout(row,"MockPrice","("..comma(costs[i])..")",rw-priceWidth-10,0,priceWidth,step,rw<250 and 17 or 19,selectedRow and col or mid,Enum.Font.SourceSansSemibold,right)
		if i<#names then edge(row,"RowSeam",C("D3D1C8"),leftEdge,step-1,rw-leftEdge-10,1,.25) end
		if selectedRow then edge(row,"Selection",col,0,0,4,step) end
		row.MouseEnter:Connect(function() tween(row,{BackgroundColor3=paper:Lerp(col,selectedRow and .11 or .04)},.09) end)
		row.MouseLeave:Connect(function() tween(row,{BackgroundColor3=rest},.13) end)
		row.Activated:Connect(function() selectRow(i) end)
	end
	local first=index-1-math.floor((count-1)/2)
	snapList(rows,step,count,#names,first)
end
local function exhibit(x,y,w,h,wide)
	local well=edge(panel,"Exhibit",C("0E2231"),x,y,w,h,.05)
	local art=frame(well,"SelectedCaseArt",ink,1)
	local title=names[index].." Case"
	if wide then
		-- The short side-by-side view trades secondary copy, never the model.
		local caption=h>=292 and 48 or h>=213 and 28 or 0
		box(art,3,46,w-6,h-46-caption)
		readout(well,"SelectedCaseName",title,12,0,w-60,47,math.floor(30*pref/100+.5),brights[index],Enum.Font.Antique,left)
		if caption==48 then readout(well,"SelectedCaseMaterial",materials[index],8,h-48,w-16,21,17,white) end
		if caption>0 then readout(well,"SelectedCaseLock",locks[index],8,h-26,w-16,20,16,subtle) end
	else
		local aw=math.floor(w*.46)
		local top=math.max(0,math.floor((h-70)/2))
		box(art,2,0,aw-4,h)
		readout(well,"SelectedCaseName",title,aw,top,w-aw-8,28,25,brights[index],Enum.Font.Antique,left)
		if h>=72 then readout(well,"SelectedCaseMaterial",materials[index],aw,top+30,w-aw-8,20,16,white,nil,left) end
		readout(well,"SelectedCaseLock",locks[index],aw,h>=72 and top+50 or top+28,w-aw-8,19,15,subtle,nil,left)
	end
	mountCase(art,index,false,true,function() return active("Select") end)
end
-- On the list-only or odds page a 3D host may have been destroyed while
-- a cold build was in flight. Complete that request without a buried viewport.
local function awaitingModel(i)
	return RS:IsStudio() and script and script:FindFirstChild("IndustrialMesh"..i)
		and not rejects[i] and not (caseGeometry and caseGeometry.index==i)
end
local function prepareWithoutView(i)
	if not RS:IsStudio() or not script then return end
	local function ready()
		if active("Select") and index==i then
			local authored=caseGeometry and caseGeometry.index==i
			sf:SetAttribute("CaseModelSource",authored and "Authoring mesh ready" or "Native geometry fallback")
		end
	end
	mounts[i]=nil
	if awaitingModel(i) then
		sf:SetAttribute("CaseModelSource","Authored preview loading")
		mounts[i]=ready
	else ready() end
	scheduleMesh(i)
end
-- Closing a drawer may defer Destroying signals. Register only one listener
-- for the lifetime of the HUD and find the current drawer at notification time.
local function syncDecision()
	if not active("Select") then return end
	local drawer=panel:FindFirstChild("SelectedCase")
	if not drawer then return end
	local open=drawer:FindFirstChild("PreviewOpen")
	local amount=drawer:FindFirstChild("MockBalance",true)
	if not open or not amount then return end
	local ready=not awaitingModel(index)
	local valid=balance>=costs[index]
	local canOpen=ready and valid
	open.Active=canOpen;open.Selectable=canOpen
	open.BackgroundColor3=canOpen and green or C("CFD6D6")
	local price=comma(costs[index])
	local caption=open:FindFirstChild("Caption")
	caption.Text=not valid and ("Need "..comma(costs[index]-balance).." more Case-Bux")
		or not ready and "Preparing preview…"
		or ("Open for "..price.." Case-Bux")
	amount.Text=amount.Parent==drawer and (compact(balance).." Case-Bux") or ("Mock balance: "..compact(balance))
end
sf:GetAttributeChangedSignal("Balance"):Connect(syncDecision)
sf:GetAttributeChangedSignal("CaseModelSource"):Connect(syncDecision)
local function drawDecision(w,h,fh,wide,listW)
	local drawer=edge(panel,"SelectedCase",C("EDF0E9"),0,h-fh,w,fh)
	local by=(fh-48)/2
	local pad=fh==48 and 0 or 4
	local oddsW=wide and 76 or math.clamp(math.floor(w*.21),56,82)
	local ox=wide and listW-oddsW-pad or w-pad-oddsW
	local ax=wide and listW+pad or pad
	local aw=wide and w-ax-pad or ox-4-ax
	local open=button(drawer,"PreviewOpen")
	box(open,ax,by,aw,48);open.BackgroundTransparency=0
	local cap=readout(open,"Caption","",5,0,aw-10,48,wide and 20 or 18,C("0B3023"),Enum.Font.SourceSansBold)
	open.MouseEnter:Connect(function() if open.Active then tween(open,{BackgroundColor3=C("59E59F")},.09) end end)
	open.MouseLeave:Connect(function() if open.Active then tween(open,{BackgroundColor3=green},.12) end end)
	open.Activated:Connect(function()
		if active("Select") and open.Active and not awaitingModel(index) and balance>=costs[index] then start() end
	end)
	if wide then
		readout(drawer,"MockBalance","",10,by+2,ox-16,24,19,C("145339"),Enum.Font.SourceSansBold,left)
		readout(drawer,"Scope",oddsOpen and "Scripted preview" or "Mock only • No charge",10,by+25,ox-16,19,14,mid,nil,left)
	else
		box(cap,4,0,aw-8,25)
		readout(open,"MockBalance","",4,25,aw-8,20,15,C("114632"))
	end
	syncDecision()
	key(drawer,"Odds",oddsOpen and "Cases" or "Odds",ox,by,oddsW,48,C("D8E3DF"),text,function()
		if active("Select") then oddsOpen=not oddsOpen;rebuild();soundMotion("catchA",.85,.15) end
	end,17)
end
renderSelection=function(w,h)
	panel.BackgroundColor3=paper;panel.BackgroundTransparency=.045
	local _,fh,listW,step,count,hero,wide=registerPlan(w,h)
	local body=h-48-fh
	local stack=hero>0
	local tabbed=not wide and not stack
	local dark=wide and not oddsOpen
	sf:SetAttribute("CaseLayout",wide and "Side by side" or stack and "Stacked" or "Tabbed")
	local title=oddsOpen and (names[index].." odds") or "Cases"
	local headingW=oddsOpen and (w>=418 and w-267 or w-66) or tabbed and w-150 or listW-(wide and 105 or 153)
	readout(panel,"Heading",title,10,0,headingW,47,29,text,Enum.Font.Antique,left)
	if not oddsOpen and not tabbed then
		local rx=listW-(wide and 95 or 143)
		readout(panel,"CaseUnits","Case-Bux",rx,0,85,48,16,mid,Enum.Font.SourceSansSemibold,right)
	elseif oddsOpen then
		if w>=418 then
			readout(panel,"Disclaimer","Sample odds only • Scripted draw",w-257,0,198,48,15,mid,nil,right)
		else
			readout(panel,"Disclaimer","Sample odds only • Scripted draw",10,28,w-66,18,14,mid,nil,left)
			box(panel:FindFirstChild("Heading"),10,0,w-66,28)
		end
	end
	edge(panel,"HeaderSeam",C("B6B0A2"),0,47,dark and listW or w,1,.33)
	if tabbed and not oddsOpen then
		key(panel,"ShowCasePreview",showArt and "Back to list" or "Preview",w-137,0,87,48,paper,registerInks[index],function()
			if active("Select") then showArt=not showArt;rebuild() end
		end,17)
	end
	if oddsOpen then
		prepareWithoutView(index)
		displayOdds(0,48,w,body)
	elseif wide then
		rowsAt(0,48,listW,step,count)
		exhibit(listW,0,w-listW,48+body,true)
	elseif stack then
		exhibit(0,48,w,hero,false)
		rowsAt(0,48+hero,w,step,count)
	elseif showArt then
		exhibit(0,48,w,body,false)
	else
		rowsAt(0,48,w,step,count)
		prepareWithoutView(index)
	end
	cross(panel,"CloseCases",w-48,0,dark and C("182E3A") or paper,dark and white or text,close)
	drawDecision(w,h,fh,wide,listW)
end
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


award=function(disposition,k,source,quoted)
	-- One local acknowledgment per presentation. There is no wallet, inventory,
	-- server or purchase operation. Never use animation completion as a second grant.
	local sale=disposition=="Quicksold"
	if not active(sale and "Confirm" or "Reward") or source~=resultVersion then return end
	if receipt~=k or stampReceipt==k or itemIndex~=ticket[winner] or pool[itemIndex][3]~=quoted then return end
	stampReceipt=k
	local nextState=sale and "Sold" or "Kept"
	state=nextState
	halt()
	sf:SetAttribute("MockDisposition",disposition.." #"..k)
	sf:SetAttribute("MockPayout",sale and quoted or 0)
	soundMotion(sale and "sold" or "kept",1,sale and .43 or .32)
	event();showReward(true)
	task.delay(sale and 1.20 or .70,function()
		if not active(nextState) or receipt~=k or stampReceipt~=k then return end
		state="Select";oddsOpen=false;rebuild()
	end)
end
start=function()
	if not active("Select") then return end
	-- A hidden poster cannot update its source label. Check the actual slot
	-- when returning from Odds or rotating into the short landscape layout.
	if RS:IsStudio() and script and script:FindFirstChild("IndustrialMesh"..index)
		and not rejects[index] and not (caseGeometry and caseGeometry.index==index) then
		if not panel:FindFirstChild("PreviewPoster",true) then
			oddsOpen=false;showArt=true;rebuild()
		end
		return
	end
	-- One scripted fixture for each tier; no random roll or change to balance.
	halt();receipt+=1;itemIndex=index;ticket[winner]=itemIndex
	sf:SetAttribute("MockPayout",0);sf:SetAttribute("CaseCompletion","")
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
	lastArea=tostring(root.AbsoluteSize)..":"..pref..":"..deck.Position.Y.Offset
	rebuild()
end
surface.reflow=function()
	local k=tostring(root.AbsoluteSize)..":"..pref..":"..deck.Position.Y.Offset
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
local function checkFit(title,bx,w,h,native)
 local x,y,bw,bh=unpack(bx)
 expect(x>=0 and y>=0 and (x+bw)<=w and (y+bh)<=h,title..' beyond safe area '..x..','..y..' '..bw..'x'..bh..' in '..w..'x'..h)
 for _,item in native do
  local a,b=item[2][1],item[2][2];local p,q=item[3][1],item[3][2]
  expect(x+bw<=a or y+bh<=b or x>=a+p or y>=b+q,title..' overlaps '..item[1])
 end
end
local profiles={{"720p",{1279,662},false,{}},{"1080p",{1918,1022},false,{}},{"1440p",{2558,1382},false,{}},{"4K",{3837,2102},false,{}},{"ultrawide",{3440,1381},false,{}},{"tablet-P",{767,964},true,{{"JumpButton",{597,754},{120,120}},{"ThumbstickStart",{58,778},{148,148}},{"ThumbstickEnd",{96,816},{72,72}}}},{"tablet-L",{1023,709},true,{{"JumpButton",{853,499},{120,120}},{"ThumbstickStart",{58,523},{148,148}},{"ThumbstickEnd",{96,561},{72,72}}}},{"phone-P",{389,704},true,{{"JumpButton",{294,614},{70,70}},{"ThumbstickStart",{29,611},{74,74}},{"ThumbstickEnd",{48,630},{36,36}}}},{"phone-L",{749,331},true,{{"JumpButton",{654,241},{70,70}},{"ThumbstickStart",{29,238},{74,74}},{"ThumbstickEnd",{48,257},{36,36}}}},{"compact-P",{319,428},true,{{"JumpButton",{224,338},{70,70}},{"ThumbstickStart",{29,335},{74,74}},{"ThumbstickEnd",{48,354},{36,36}}}},{"compact-L",{473,261},true,{{"JumpButton",{378,171},{70,70}},{"ThumbstickStart",{29,168},{74,74}},{"ThumbstickEnd",{48,187},{36,36}}}}}
local tiers={"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate"}
local choices,panes,actions,frames=0,0,0,0
local function geometries(title,w,h,native)
 local p=root:FindFirstChild("CasePanel",true);local x,y,bw,bh=unpack(record(p))
 checkFit(title,{x,y,bw,bh},w,h,native)
 local tar={"PreviewOpen","Odds","CloseCases","Skip","Keep","Quicksell","CancelSale","ConfirmSale","ShowCasePreview"}
 for _,id in tar do
  local button=p:FindFirstChild(id,true)
  if button then expect(button.Size.Y.Offset>=48 and button.Size.X.Offset>=48,title..' undersized '..id) end
 end
end
local function liveSeconds(n)
 for _=1,math.ceil(n*60) do
  RS.RenderStepped:Fire(1/60)
  local work=table.clone(timers);table.clear(timers)
  now+=1/60
  for _,item in work do if item.atTime<=now then item.fn() else table.insert(timers,item) end end
  frames+=1
 end
end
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
  geometries(id..' register',w,h,native)
  attr('CaseView','Industrial Register');panes+=1
  if sf:GetAttribute('CaseLayout')=='Tabbed' then
   hit('ShowCasePreview');expect(root:FindFirstChild('SelectedCaseArt',true),'show art missing')
   geometries(id..' short exhibit',w,h,native);hit('ShowCasePreview');panes+=1
  end
  hit('Odds');attr('CaseOdds',true);hit('Odds');attr('CaseOdds',false)
  for i,name in tiers do hit(name);attr('CaseTier',name);choices+=1 end
  local rid=sf:GetAttribute('CaseReceipt')
  hit('PreviewOpen');mode('Opening');geometries(id..' opening',w,h,native)
  hit('Skip');mode('Reward');attr('CaseCompletion','skip')
  attr('CaseReceipt',rid+1);attr('MockOutcome','Signal Lantern')
  geometries(id..' reveal',w,h,native)
  hit('Keep');hit('Quicksell');mode('Reward');attr('MockDisposition','')
  liveSeconds(.22)
  expect(root:FindFirstChild('Amount',true).Text=='1,250 mock RAP','wrong RAP')
  expect(root:FindFirstChild('ItemName',true).Text=='Signal Lantern','wrong item')
  expect(root:FindFirstChild('ItemName',true).TextTransparency==0,'hidden winner')
  local request=hit('Quicksell');mode('Confirm')
  geometries(id..' quote',w,h,native)
  local old=hit('ConfirmSale');mode('Confirm');attr('MockDisposition','')
  expect(not old.Active and not old.Selectable,'premature arm')
  expect(old.Position.X.Offset+old.Size.X.Offset<request.Position.X.Offset,'short tap can sell')
  expect(root:FindFirstChild('Quote',true).Text=='Sell for 1,250 Case-Bux?','wrong sale quote')
  expect(root:FindFirstChild('Terms',true).Text:find('No fee',1,true),'no fee notice missing')
  hit('CancelSale');mode('Reward');attr('MockDisposition','');attr('MockPayout',0)
  hit('Quicksell');liveSeconds(.29);local sale=hit('ConfirmSale');mode('Confirm')
  liveSeconds(.06);old.Activated:Fire();mode('Confirm');expect(sale.Active and sale.Selectable,'confirm failed to arm')
  sale.Activated:Fire();mode('Sold');sale.Activated:Fire();mode('Sold');attr('MockDisposition','Quicksold #'..tostring(rid+1))
  attr('MockPayout',1250);attr('Balance',10000);attr('Tix',36)
  expect(root:FindFirstChild('Payout',true).Text=='+1,250 Case-Bux','no payout shown')
  expect(root:FindFirstChild('SoldLabel',true).Text=='SOLD','no stamp shown')
  liveSeconds(1.15);mode('Sold');liveSeconds(.10);mode('Select')
  sale.Activated:Fire();mode('Select');attr('MockPayout',1250)
  if sf:GetAttribute('CaseLayout')=='Tabbed' and not root:FindFirstChild('Common',true) then hit('ShowCasePreview') end
  hit('Common');sf:SetAttribute('ReducedMotion',false)
  hit('PreviewOpen');mode('Opening')
  liveSeconds(.15);attr('CasePhase','latch')
  sf:SetAttribute('ReducedMotion',true)
  liveSeconds(.26);mode('Reward')
  local keep=hit('Keep');mode('Kept');keep.Activated:Fire();mode('Kept')
  attr('MockPayout',0);liveSeconds(.74);mode('Select');attr('MockDisposition','Kept #'..tostring(rid+2))
  attr('Balance',10000);attr('Tix',36)
  sf:SetAttribute('ReducedMotion',false)
  hit('PreviewOpen');mode('Opening');hit('CloseCases');mode('Closed')
  local count=calls
  liveSeconds(.10);expect(count==calls,'cancelled audio fired')
  actions+=1
 end end
end
local prizeNames={"Harbor Cap","Bayside Shades","Coral Headphones","Solar Crown","Frostband Visor","Brasswing Mantle","Signal Lantern"}
local values={35,55,80,150,375,750,1250}
local seconds={2.64,2.76,2.75,2.91,3.04,3.03,3.23}
local most=0
for n,name in tiers do
 hit('Cases');hit(name);local rid=sf:GetAttribute('CaseReceipt')
 hit('PreviewOpen');mode('Opening');liveSeconds(.51)
 attr('CasePhase','hinge')
 UIS.TouchEnabled=true;root.AbsoluteSize=Vector2.new(390,730);layout()
 liveSeconds(.72);attr('CasePhase','reel')
 local l=root:FindFirstChild('Ribbon',true)
 local hero=l:FindFirstChild('Preview19');local a=hero:FindFirstChild('Art')
 local v=a:FindFirstChild('SampleAccessory')
 local before=a.Size.X.Offset;local prior=l.Position.X.Offset
 local width=l:FindFirstChild('Preview1').Size.X.Offset
 for j=1,25 do
  local cell=l:FindFirstChild('Preview'..j)
  expect(cell.Size.X.Offset==width and cell.Position.X.Offset==(j-1)*width,'non-contiguous reel')
  expect(cell:FindFirstChild('Rarity').ClassName=='UIGradient','no full-field color')
  expect(cell:FindFirstChild('Art').Size.X.Offset==cell:FindFirstChild('Art').Size.Y.Offset,'squashed art')
 end
 local fc=0
 while sf:GetAttribute('CaseState')=='Opening' and fc<145 do
  liveSeconds(1/60);fc+=1
  expect(l.Position.X.Offset<=prior,'overshoot')
  prior=l.Position.X.Offset
  local d=l.Position.X.Offset+hero.Position.X.Offset+hero.Size.X.Offset/2
  if sf:GetAttribute('CasePhase')=='settle' then expect(math.abs(d)<=.5,'drifting growth') end
  if a.Size.X.Offset>before then
   expect(a.Size.X.Offset==a.Size.Y.Offset,'non-square final art')
   expect(math.abs(d)<=.5,'premature growth')
  end
 end
 local elapsed=(math.ceil(.51*60)+math.ceil(.72*60)+fc)/60
 expect(math.abs(elapsed-seconds[n])<=1/60+.001,'changed duration')
 expect(a.Size.X.Offset>before*1.4,'insufficient hero growth')
 expect(a:FindFirstChild('SampleAccessory')==v,'viewport replaced')
 expect(root:FindFirstChild('ItemName',true).Text==prizeNames[n],'wrong item')
 expect(root:FindFirstChild('Result',true):FindFirstChild('Rarity').Text==name,'wrong rarity')
 expect(root:FindFirstChild('Amount',true).Text==comma(values[n])..' mock RAP','wrong value')
 mode('Reward');attr('CaseReceipt',rid+1);attr('CaseCompletion','natural')
 local strip=root:FindFirstChild("Ribbon",true)
 local item=strip:FindFirstChild("Preview19")
 local offset=strip.Position.X.Offset+item.Position.X.Offset+item.Size.X.Offset/2
 expect(math.abs(offset)<=.5,'winner pointer drift')
 local req=hit('Quicksell');mode('Confirm');liveSeconds(.35)
 local old=root:FindFirstChild('ConfirmSale',true)
 root.AbsoluteSize=Vector2.new(749,331);layout();mode('Confirm');attr('MockOutcome',prizeNames[n])
 old.Activated:Fire();mode('Confirm')
 liveSeconds(.35);hit('ConfirmSale');mode('Sold');attr('MockPayout',values[n])
 expect(root:FindFirstChild('Payout',true).Text=='+'..comma(values[n])..' Case-Bux','quote changed on rotate')
 hit('CloseCases');mode('Closed')
 local audio=calls
 liveSeconds(1.3);mode('Closed');expect(audio==calls,'sold echo after dismiss')
 attr('Balance',10000);attr('Tix',36)
end
sf:SetAttribute('SoundEnabled',false)
local count=calls
hit('Cases');hit('Common');hit('PreviewOpen');liveSeconds(2.72);mode('Reward')
hit('CloseCases');mode('Closed');expect(count==calls,'mute leakage')
-- Reduced motion sale uses the final pose immediately and pays no real currency.
hit('Cases');sf:SetAttribute('ReducedMotion',true);hit('Common');hit('PreviewOpen')
liveSeconds(.24);mode('Reward');attr('MockOutcome','Harbor Cap')
hit('Quicksell');liveSeconds(.34);hit('ConfirmSale');mode('Sold');attr('MockPayout',35)
local still=root:FindFirstChild('SoldStamp',true);expect(still.Rotation==18,'reduced stamp pose')
liveSeconds(1.24);mode('Select');attr('Balance',10000)
hit('CloseCases');mode('Closed')
print('PASSED',actions,'viewport profiles;',panes,'selector paths;',choices,'tier choices;',frames,'frames;',sf:GetAttribute('CaseReceipt'),'mock receipts')
