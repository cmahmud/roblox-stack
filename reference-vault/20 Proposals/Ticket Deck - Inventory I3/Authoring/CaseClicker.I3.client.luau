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
local green=C("88E5A6")
local gold=C("FFD079")
local subtle=C("BED1D4")
local fonts={body=Enum.Font.GothamMedium,bold=Enum.Font.GothamBold,head=Enum.Font.Oswald,number=Enum.Font.GothamBold}
local premium=Font.fromEnum(Enum.Font.Oswald)
premium.Weight=Enum.FontWeight.Bold
local names={"Click for Case-Bux","Cases","Inventory","Trade","Shop","Market","Rebirth","Upgrades"}
local keys={"Click","Cases","Inventory","Trade","Shop","Marketplace","Rebirth","Upgrades"}
local glyphs={1,3,2,4,5,7,8,6}
local tiny={"CLICK","CASES","INV.","TRADE","SHOP","MARKET","REBIRTH","UPGR."}
local full={"CLICK","CASES","INVENTORY","TRADE","SHOP","MARKET","REBIRTH","UPGRADES"}
-- R8: the pocket-sized sky case, cornflower pack and tangerine market
-- of videos 7–9. Map by destination rather than by historical button index.
local colors={green,C("73CEFF"),C("90ABFF"),C("7BEDFF"),C("FF9488"),C("FFAC6C"),C("CAA0FF"),C("DEC6A5")}
local notes={
	"Demo only.",
	"Preview your mock collection. No inventory data is stored.",
	"Compare offers without leaving the world. No trades can be sent or accepted here.",
	"Browse a future storefront. No Robux prompts, purchases or real items.",
	"A place for player listings. No buying, selling or balances are connected.",
	"Future rebirth details will appear here. This preview never resets anything.",
	"See where progression will live. This preview does not change click power."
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
sf:SetAttribute("WalletPlacement","Top center")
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
	id=glyphs[id] or id
	return tx(parent,id,0,0,24,col,col:Lerp(ink,.60),col:Lerp(white,.52),ground or ink)
end
local root=frame(sf,"SafeCanvas",ink,1);root.Size=UDim2.fromScale(1,1)
-- Ticket Deck hitboxes are fixed. Ink labels sit on the same stock as their icons.
local deck=frame(root,"Deck",ink,1);bevel(deck,tone,.70)
local fields=colors
local function crease(f,angle,cut,light,shade)
	local g=Instance.new("UIGradient")
	g.Rotation=angle
	g.Color=ColorSequence.new({
		ColorSequenceKeypoint.new(0,light),ColorSequenceKeypoint.new(cut,light),
		ColorSequenceKeypoint.new(cut+.008,shade),ColorSequenceKeypoint.new(1,shade)
	})
	g.Parent=f
end
bar(deck,.012,.952,.976,.020,C("96B2BC"),.60)
local function enamel(f,top,base,bottom)
	local g=Instance.new("UIGradient")
	g.Rotation=90;g.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,top),ColorSequenceKeypoint.new(.23,base),ColorSequenceKeypoint.new(1,bottom)})
	g.Parent=f
	return g
end
local wal=frame(root,"Wallet",ink,1)
-- Videos 7–9: amount first. The Case-Bux + Tix pair owns the centerline.
-- Our etched banknote occupies the historical + position; it is not a purchase.
local function currencyPaper(n,opacity)
	local paper=frame(wal,n,C("FFFFFF"),opacity)
	local round=Instance.new("UICorner")
	round.CornerRadius=UDim.new(.5,0);round.Parent=paper
	return paper
end
local cashPaper=currencyPaper("CaseBux",.12)
local tixPaper=currencyPaper("Tix",.16)
local bill=tx(wal,9,0,0,28,C("20C379"),C("087354"),C("B0F4BB"),C("064637"))
local ticket=tx(wal,10,0,0,28,C("FFBE39"),C("9E550C"),C("FFE89E"),C("694311"))
local bval=label(wal,"Balance","10,000","number",25,C("10382D"))
local tval=label(wal,"Tickets","36","number",21,C("64390A"))
local function fitCaption(t)
	t.TextScaled=true
	local limit=Instance.new("UITextSizeConstraint")
	limit.MinTextSize=9;limit.MaxTextSize=32;limit.Parent=t
	return limit
end
for _,t in ipairs({bval,tval}) do t.Font=Enum.Font.SourceSansBold;t.TextWrapped=false end
local bLimit,tLimit=fitCaption(bval),fitCaption(tval)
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
local optScroll=Instance.new("ScrollingFrame");optScroll.Name="Controls";optScroll.Active=true
optScroll.BackgroundTransparency=1;optScroll.BorderSizePixel=0;optScroll.ScrollBarThickness=3
optScroll.ScrollBarImageColor3=C("93B2C8");optScroll.ScrollingDirection=Enum.ScrollingDirection.Y;optScroll.Parent=opts
local optTitle=label(optScroll,"Kicker","SETTINGS  /  HUD SCALE","bold",12,green,Enum.TextXAlignment.Left)
local szButtons={}
local pref=100
local function drawOptButton(parent,n)
	local b=button(parent,n)
	local fill=bevel(b,C("173441"),.02)
	local t=label(b,"Caption",n,"bold",13,white);scale(t,0,0,1,1)
	return b,fill,t
end
for i,n in ipairs({90,100,115}) do local b,f,t=drawOptButton(optScroll,tostring(n).."%");szButtons[i]={b,f,t,n} end
local relocate,_,relText=drawOptButton(optScroll,"Move wallet")
local done=drawOptButton(optScroll,"Done")
local soundOpt,_,soundText=drawOptButton(optScroll,"Sound")
local motionOpt,_,motionText=drawOptButton(optScroll,"Motion")
local confirmOpt,confirmFill,confirmText=drawOptButton(optScroll,"SaleConfirmation")
local confirmSales=true
local function saleConfirmEnabled() return confirmSales end
local function setSaleConfirmEnabled(enabled)
	confirmSales=enabled==true
	sf:SetAttribute("ConfirmSales",confirmSales)
end
setSaleConfirmEnabled(true)
local surface={active=false,narrow=false,walletBottom=0}
local inventorySurface={active=false,narrow=false,walletBottom=0}
surface.walletFits=function(panelY)
	surface.panelY=panelY
	wal.Visible=surface.walletBottom>0 and panelY>=surface.walletBottom
end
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
local walletTop=true
local marker=0
local creditEpoch=0
local balance,tickets=10000,36
local MAX=9007199254740991
local vv=Instance.new("NumberValue");vv.Value=balance
-- R8: one notation for every counter, quote, quantity, receipt and overhead.
-- Slice digits instead of dividing by powers: 999,999,999 must never read 1B.
local function compact(v)
	if type(v)~="number" or v~=v or math.abs(v)==math.huge then return "—" end
	local negative=v<0 and "-" or ""
	local value=math.floor(math.abs(v))
	local digits=tostring(value)
	if value<1000 then return negative..digits end
	if value<1e6 then return negative..digits:sub(1,-4)..","..digits:sub(-3) end
	local base,power=digits:match("^([%d%.]+)[eE]%+?(%d+)$")
	local exponent=power and tonumber(power) or #digits-1
	if base then digits=base:gsub("%.","") end
	local suffix={"M","B","T","QD","QN","SX","SP","OC","NO","DC","UD","DD","TD","QDD","QND","SXD","SPD","OCD","NOD","VG"}
	local unit=suffix[math.floor(exponent/3)-1]
	local n=unit and (exponent%3)+1 or 1
	digits=digits.."00"
	local fraction=digits:sub(n+1,n+2):gsub("0+$","")
	return negative..digits:sub(1,n)..(fraction=="" and "" or "."..fraction)..(unit or "e"..exponent)
end
local comma=compact
local function updateBalance(v)
	local shown=math.max(0,math.floor(v))
	bval.Text=compact(shown);sf:SetAttribute("DisplayedBalance",shown)
end
vv.Changed:Connect(updateBalance)
updateBalance(10000)
local function minted()
	-- Larger Studio display fixtures are read-only: +10 is not exact above the safe integer limit.
	if balance>=MAX then return end
	local add=math.min(10,MAX-balance)
	if add==0 then return end
	balance+=add;sf:SetAttribute("Balance",balance)
	if balance>=1e12 then tween(vv,{Value=balance},0) else tween(vv,{Value=balance},.24) end
	creditEpoch+=1;local epoch=creditEpoch
	credit.Text="+"..compact(add)
	credit.TextTransparency=0;credit.TextStrokeTransparency=.15;credit.Visible=true
	-- Top-center feedback travels away from CoreUI. Never send it into a modal.
	if surface.active or inventorySurface.active then credit.Visible=false end
	local top=sf:GetAttribute("ResolvedWallet")=="Top center"
	local x=math.floor((cashPaper.Size.X.Offset-credit.Size.X.Offset)/2)
	local y=top and wal.Size.Y.Offset or -21
	credit.Position=UDim2.fromOffset(x,y)
	if not reduced() then tween(credit,{Position=UDim2.fromOffset(x,y+(top and 13 or -13)),TextTransparency=1,TextStrokeTransparency=1},.43) end
	task.delay(reduced() and .18 or .44,function() if epoch==creditEpoch then credit.Visible=false end end)
	play(s1)
end
local layout
local function settle(i,force)
	local q=cells[i];if not q then return end
	local y=q.press and (i==1 and 5 or 3) or q.hover and -2 or 0
	if reduced() then y=0 end
	q.f.BackgroundColor3=i==1 and (q.press and C("C1E8CD") or q.hover and C("F0FFF2") or C("FFFFFF")) or (q.press and fields[i]:Lerp(ink,.06) or (q.hover or selected==i) and fields[i]:Lerp(C("FFFFFF"),.17) or fields[i])
	q.f.BackgroundTransparency=(i==1 or q.press or selected==i) and 0 or q.hover and .025 or .07
	q.rule.Visible=i~=1
	if i~=1 then
		q.inlay.BackgroundTransparency=selected==i and .52 or q.hover and .47 or .28
		q.rule.BackgroundColor3=selected==i and C("FFFFFF") or colors[i]:Lerp(C("FFFFFF"),.48)
		q.rule.Size=UDim2.new(1,0,0,selected==i and 3 or 2)
		q.rule.Position=UDim2.fromOffset(0,0)
		q.index.Visible=selected==i
	end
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
	local beforeSurface=before==2 and surface or before==3 and inventorySurface
	local nextSurface=selected==2 and surface or selected==3 and inventorySurface
	if beforeSurface and beforeSurface.hide then beforeSurface.hide() end
	if nextSurface and nextSurface.show then
		tray.Visible=false;nextSurface.show();layout();play(s2);return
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
	if i==1 then enamel(f,C("AEF4BC"),C("89EBA8"),C("5ED099")) end
	local rule=bar(face,.35,0,.30,.03,colors[i])
	if i==1 then
		bar(face,.048,.050,.902,.021,C("DBFFE4"),.31)
		bar(face,.07,.91,.86,.023,C("0A6249"),.18)
		for j=1,3 do bar(face,.92,.22+j*.14,.016,.062,C("176A4B"),.1) end
	end
	local inlay=frame(face,"IconSeat",i==1 and C("145744") or fields[i],i==1 and .13 or .24)
	local index=bar(face,.25,.968,.50,.032,ink,0)
	index.Visible=false
	local ic
	if i==1 then
		ic=art(face,i,C("D6F8E7"),C("19594A"))
	else
		crease(inlay,146,.40,C("FFFFFF"),C("F0F4FC"))
		local glyph=glyphs[i]
		-- A small, hue-matched cut edge keeps ivory pictograms legible on the lighter stock.
		local shadow=fields[i]:Lerp(ink,.66)
		ic=tx(face,glyph,0,0,24,C("F8FCFF"),shadow,C("FFFFFF"),fields[i]:Lerp(ink,.83))
	end
	local t=label(face,"Title",full[i],"head",13,i==1 and C("0C301F") or ink)
	local sub=label(face,"Subtitle",i==1 and "CASE-BUX" or "","head",18,C("0C301F"));sub.Visible=i==1
	if i~=1 then t.Font=Enum.Font.SourceSansBold end
	local q={button=b,pad=pad,face=face,f=f,rule=rule,ic=ic,title=t,sub=sub,inlay=inlay,index=index,
		legend=fitCaption(t),subLegend=i==1 and fitCaption(sub) or nil}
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
	-- Use the same compact threshold as Cases, independent of whether a panel is open.
	local touch=UIS.TouchEnabled or h<420 or w<650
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
		local desc=b<67 and tiny[i] or full[i]
		if i~=1 then
			-- Use the full island of colour, rather than a small icon within an icon.
			local textH=math.clamp(math.floor(fheight*.365+.5),15,21)
			local capH=fheight-textH
			local sizeIcon=math.min(capH-4,fwidth-6,math.floor(33*factor+.5))
			box(q.inlay,0,2,fwidth,capH-2)
			box(q.ic,math.floor((fwidth-sizeIcon)/2),2+math.floor((capH-2-sizeIcon)/2),sizeIcon,sizeIcon)
			box(q.title,1,capH-1,fwidth-2,textH)
			q.title.Text=desc
			q.legend.MaxTextSize=math.min(textH,math.floor(18*factor+.5))
		elseif not stack then
			local torso=math.min(math.floor(31*factor+.5),fheight-8,math.floor(fwidth*.29))
			local usable=math.min(fwidth-13,math.floor(116*factor+.5))
			local lx=math.max(5,math.floor((fwidth-usable)/2))
			box(q.inlay,lx-2,(fheight-torso-6)/2,torso+4,torso+6)
			box(q.ic,lx,(fheight-torso)/2,torso,torso)
			local tx=lx+torso+7
			local titleH=math.floor(fheight*.39)
			box(q.title,tx,2,fwidth-tx-7,titleH)
			box(q.sub,tx,titleH+2,fwidth-tx-7,fheight-titleH-5)
			q.title.Text="CLICK FOR";q.legend.MaxTextSize=math.floor(14*factor+.5)
			q.subLegend.MaxTextSize=math.floor(20*factor+.5)
			q.title.TextXAlignment=Enum.TextXAlignment.Left;q.sub.TextXAlignment=Enum.TextXAlignment.Left
		else
			local keySize=math.min(23,fheight-25)
			local lineH=math.floor((fheight-keySize-2)*.46)
			box(q.inlay,(fwidth-keySize-6)/2,1,keySize+6,keySize+3)
			box(q.ic,(fwidth-keySize)/2,2,keySize,keySize)
			box(q.title,1,keySize+2,fwidth-2,lineH)
			box(q.sub,1,keySize+2+lineH,fwidth-2,fheight-keySize-2-lineH)
			q.title.Text=b>=72 and "CLICK FOR" or "CLICK"
			q.title.TextXAlignment=Enum.TextXAlignment.Center;q.sub.TextXAlignment=Enum.TextXAlignment.Center
			q.legend.MaxTextSize=math.min(lineH,13);q.subLegend.MaxTextSize=math.min(16,lineH+2)
		end
		settle(i,true)
	end
	-- SafeCanvas excludes the native top bar. Keep a separate right-hand lane
	-- for the player list and a 48px gear near the dock, not on the currency.
	local low=landscape and h<375
	local shortSettings=opts.Visible and (yy<298 or (landscape and h<560))
	local effectiveTop=walletTop or yy<72
	local wh=math.clamp(math.floor((touch and 26 or 33)*factor+.5),24,touch and (portrait and w<432 and 26 or 30) or (w<680 and 34 or 38))
	local th=wh-3
	-- Use a symmetric gutter even on split screens. Compress the artwork
	-- before the figures. A large Tix sample never pushes Case-Bux off-axis.
	local gap=4
	local cashW=math.round(wh*3.74)
	local tixW=math.round(th*(2.32+math.max(0,#tval.Text-2)*.35))
	local lane=math.min(170,math.max(84,math.ceil(w*.24)))
	local available=effectiveTop and math.max(150,w-2*lane) or w-68
	if cashW+tixW+gap>available then
		local share=math.round((available-gap)*cashW/(cashW+tixW))
		cashW=math.clamp(share,math.floor((available-gap)*.50),math.floor((available-gap)*.61))
		tixW=available-gap-cashW
	end
	local ww=cashW+gap+tixW
	local wx=xx+4
	local wy=yy-54+math.floor((48-wh)/2)
	if effectiveTop then
		wx=math.floor((w-ww)/2)
		wy=1
		-- Roblox reports the unoccupied top bar in CoreUISafeInsets coordinates.
		-- Only move above 0 when the entire centered group fits; on portrait
		-- phones stay directly below the toolbar, not in its right-hand gap.
		if GuiService.TopbarInset then
			local barArea=GuiService:GetInsetArea(Enum.ScreenInsets.TopbarSafeInsets)
			if barArea and barArea.Min.X+5<=wx and wx+ww+5<=barArea.Max.X
				and barArea.Height>=wh+6 and barArea.Max.Y<=0 then
				wy=math.floor((barArea.Min.Y+barArea.Max.Y-wh)/2)
			end
		end
	else
		wx=math.max(6,math.min(wx,w-ww-60))
		if landscape and h<=425 then wx=7 end
	end
	box(wal,wx,wy,ww,wh)
	local inset=math.min(cashW,tixW)<73 and 3 or 5
	local billSize=math.min(wh-4,math.max(14,cashW-2*inset-59))
	local stubSize=math.min(th-4,math.max(14,tixW-2*inset-#tval.Text*7-2))
	local stubX=cashW+gap
	local stubY=math.floor((wh-th)/2)
	box(cashPaper,0,0,cashW,wh)
	box(tixPaper,stubX,stubY,tixW,th)
	box(bill,cashW-billSize-inset,math.floor((wh-billSize)/2),billSize,billSize)
	box(ticket,stubX+tixW-stubSize-inset,stubY+math.floor((th-stubSize)/2),stubSize,stubSize)
	box(bval,inset+2,0,cashW-billSize-2*inset-3,wh)
	box(tval,stubX+inset+1,stubY,tixW-stubSize-2*inset-2,th)
	bLimit.MaxTextSize=math.floor(wh*.87+.5)
	tLimit.MaxTextSize=math.floor(th*.83+.5)
	local gx,gy=effectiveTop and xx+3 or wx+ww+6,yy-54
	if effectiveTop and not touch and xx>=65 then
		gx=xx-55;gy=yy+math.floor((dy-48)/2)
	end
	box(grip,gx,math.max(0,gy),48,48)
	credit.Size=UDim2.fromOffset(72,21)
	surface.walletBottom=effectiveTop and math.max(1,wy+wh+5) or 0
	inventorySurface.walletBottom=surface.walletBottom
	local modal=surface.active and surface or inventorySurface.active and inventorySurface
	if modal then credit.Visible=false end
	if not surface.active then surface.panelY=nil end
	if not inventorySurface.active then inventorySurface.panelY=nil end
	wal.Visible=not modal and not shortSettings and not (low and tray.Visible)
	deck.Visible=not shortSettings and not (modal and modal.narrow)
	grip.Visible=not modal and not shortSettings and not tray.Visible
	sf:SetAttribute("ResolvedWallet",effectiveTop and "Top center" or "Docked")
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
	local ow,oh=math.min(330,w-16),math.min(236,h-16)
	local ox=math.clamp(gx,8,math.max(8,w-ow-8))
	local oy=yy-oh-61
	if shortSettings then
		ox=math.floor((w-ow)/2);oy=math.max(5,math.floor((h-oh)/2))
		if landscape then ow=math.min(ow,math.max(240,w-212));ox=math.floor((w-ow)/2) end
	end
	box(opts,ox,math.max(5,oy),ow,oh)
	box(optScroll,0,0,ow,oh)
	optScroll.CanvasSize=UDim2.fromOffset(0,236)
	optScroll.ScrollingEnabled=oh<236
	box(optTitle,11,3,ow-20,17)
	local cw=math.floor((ow-26)/3)
	for j,k in ipairs(szButtons) do box(k[1],10+(j-1)*(cw+2),22,cw,48);k[2].BackgroundColor3=pref==k[4] and C("235E53") or C("173441") end
	local half=math.floor((ow-26)/2)
	box(relocate,10,74,half,48);box(soundOpt,12+half,74,half,48)
	box(motionOpt,10,126,half,48);box(confirmOpt,12+half,126,half,48)
	box(done,10,178,ow-24,48)
	confirmText.Text=confirmSales and "Confirm sales: on" or "Confirm sales: off"
	confirmText.TextSize=ow<300 and 11 or 13
	confirmFill.BackgroundColor3=confirmSales and C("235E53") or C("173441")
	relText.Text=walletTop and "Dock wallet" or "Top wallet"
	soundText.Text=sf:GetAttribute("SoundEnabled") and "Sound: on" or "Sound: off"
	motionText.Text=reduced() and "Less motion" or "Full motion"
	motionText.TextSize=ow<282 and 11 or 13
	if modal and modal.reflow then
		modal.reflow()
		if modal.panelY and modal.walletFits then modal.walletFits(modal.panelY) end
	end
	sf:SetAttribute("Layout",portrait and "Portrait 4×2" or landscape and (two and "Compact landscape 4×2" or "Landscape rail") or "Desktop rail")
	sf:SetAttribute("DockWidth",dx)
	sf:SetAttribute("UIScale",pref)
end
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
if GuiService.TopbarInset then GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(layout) end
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

confirmOpt.Activated:Connect(function()
	setSaleConfirmEnabled(not saleConfirmEnabled());layout();play(s2)
end)
done.Activated:Connect(function() opts.Visible=false;layout();play(s2) end)
for _,k in ipairs(szButtons) do k[1].Activated:Connect(function() pref=k[4];layout();play(s2) end) end
if RS:IsStudio() then
	-- Diagnostics are available only in local Studio. Not an economy API.
	local function checks()
		local v=sf:GetAttribute("QA_Bux");local t=sf:GetAttribute("QA_Tix")
		if type(v)=="number" and v==v and v>=0 and v<math.huge then
			balance=math.floor(v);sf:SetAttribute("Balance",balance);tween(vv,{Value=balance},0)
		end
		if type(t)=="number" and t==t and t>=0 and t<math.huge then
			tickets=math.floor(t);sf:SetAttribute("Tix",tickets);tval.Text=compact(tickets)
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
	local modal=surface.active and surface or inventorySurface.active and inventorySurface
	if modal and modal.back and (k.KeyCode==Enum.KeyCode.Escape or k.KeyCode==Enum.KeyCode.ButtonB) then modal.back()
	elseif k.KeyCode==Enum.KeyCode.Escape and opts.Visible then opts.Visible=false;layout()
	elseif k.KeyCode==Enum.KeyCode.Escape and selected~=0 then change(selected)
	elseif k.KeyCode==Enum.KeyCode.M then sf:SetAttribute("SoundEnabled",not sf:GetAttribute("SoundEnabled"));layout()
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
	local rap=label(q,"RAP",compact(24680).." RAP","number",14,gold)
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
local InventoryModel=(function()
-- Inventory I2: local visual fixtures only; replay starts from the same set.
-- Each row is one stack. Its lock and equip preview apply to that stack.
local InventoryModel = {}
InventoryModel.__index = InventoryModel

-- Name, local art silhouette, rarity, quantity, value each, locked, equipped.
-- First set deliberately agrees with the original seven mock Case results.
local fixtures = {
    {"Harbor Cap",       1,1,18,       35},
    {"Bayside Shades",   2,2,11,       55},
    {"Coral Headphones", 3,3, 5,       80},
    {"Solar Crown",      4,4, 4,      150},
    {"Frostband Visor",  5,5, 3,      375},
    {"Brasswing Mantle", 6,6, 2,      750,true},
    {"Signal Lantern",   7,7, 1,    1_250},
    {"Willow Cap",       1,2,24,      120},
    {"Quarry Shades",    2,1, 9,       45},
    {"Tide Headphones",  3,4, 3,    2_700},
    {"Ember Crown",      4,7, 1,  837_500,true},
    {"Gullwing Visor",   5,3, 6,      840},
    {"Cobalt Mantle",    6,5, 2,   35_900},
    {"Vale Lantern",     7,6, 1,  131_500},
    {"Port Cap",         1,1,14,       25},
    {"Pier Shades",      2,4, 5,    1_500},
    {"Mist Headphones",  3,2, 8,      325,false,true},
    {"Gale Crown",       4,6, 1,  182_500,true},
    {"Drift Visor",      5,3, 5,    1_025},
    {"Twilight Mantle",  6,7, 1,1_425_000},
    {"Aurora Lantern",   7,5, 3,   27_500},
}

-- Local art variants, not a catalog fetch or an item generator for live use.
-- One pigment per collection (HSV degrees, saturation %, value %).
local colors = {
    {"Eclipse",244,22,94}, {"Spruce",153,72,63}, {"Cherry",348,83,97},
    {"Dusk",268,70,88}, {"Mariner",212,91,87}, {"Saffron",39,95,99},
    {"Beryl",143,54,90}, {"Foxfire",14,87,96}, {"Opal",186,25,100},
    {"Plum",309,70,67}, {"Arcade",332,88,98}, {"Honey",47,83,96},
    {"Lagoon",179,74,79}, {"Sage",109,29,72}, {"Orchid",284,56,93},
    {"Timber",5,56,65}, {"Glass",201,50,99}, {"Pine",134,69,55},
    {"Rust",19,79,69}, {"Bloom",334,51,99}, {"Wisp",86,49,99},
    {"Fable",254,76,96}, {"Cinder",5,92,87}, {"Rill",192,95,89},
    {"Snow",213,10,98}, {"Echo",226,41,78}, {"Maple",26,91,95},
    {"Spear",169,67,63}, {"Indigo",230,84,78}, {"Moss",79,71,70},
    {"Vesper",278,78,65}, {"Kelpie",168,82,93}, {"Glade",120,53,91},
    {"Pearl",32,14,99}, {"Reef",8,66,100}, {"Ivy",145,94,71},
    {"Lapis",223,79,99}, {"Aster",295,65,87}, {"Pebble",21,32,73},
    {"Lime",77,93,97}, {"Dawn",344,40,97}, {"Onyx",217,33,39},
    {"Violet",273,90,89}, {"Dune",49,42,86}, {"Lake",199,82,82},
}
local styles={"Cap","Shades","Headphones","Crown","Visor","Mantle","Lantern"}
local samplePrices={25,80,175,450,1400,2800,7200,38500}
-- Hand-picked edges. Avoid multiplying two stress values into a rounded double.
local stressRows={
    [36]={987_654_321_098,35},
    [109]={1,1_800_000_000_000_000},
    [132]={999_999,555},
    [181]={4,999_999},
    [219]={1_000_000,95},
    [244]={1,1_000_000},
    [301]={5,999_999_999},
    [331]={10_111_222,9_999_900},
}
local function buildFixtures(stress)
    local rows=table.create(#fixtures+#colors*#styles)
    for id,f in ipairs(fixtures) do
        rows[id]={
            id=id, name=f[1], art=f[2], rarity=f[3], quantity=f[4], value=f[5],
            locked=f[6]==true, equipped=f[7]==true, recent=id,
        }
    end
    for i,pigment in ipairs(colors) do
        for j=1,#styles do
            local id=#fixtures+(i-1)*#styles+j
            local art=(j+2)%#styles+1
            local rarity=(i*3+j*5-1)%8+1
            local quantity=id%5==0 and 1 or (id*31)%63+2
            local value=samplePrices[rarity]+(id*17)%41*5
            local edge=stress and stressRows[id]
            if edge then quantity,value=edge[1],edge[2] end
            rows[id]={
                id=id, name=pigment[1].." "..styles[art], art=art, rarity=rarity,
                quantity=quantity, value=value, locked=id%17==0, equipped=false,
                hue=pigment[2]/360, sat=pigment[3]/100, bright=pigment[4]/100,
                -- The seven newest I1 samples and a silver showcase lead the grid.
                recent=id==22 and 14.5 or 22-id,
            }
        end
    end
    local total=0
    for _,row in ipairs(rows) do
        row.search=string.lower(row.name)
        total+=row.quantity*row.value
    end
    -- All per-stack and aggregate mock quotes must remain exact integers.
    assert(total<=9_007_199_254_740_991, "Sample inventory exceeds exact RAP range")
    return rows
end

function InventoryModel.new(stress)
    return setmetatable({
        rows=buildFixtures(stress==true), selected=nil, picked={},
        _version=0, _quotes=setmetatable({}, {__mode="k"}),
    },InventoryModel)
end

function InventoryModel:get(id)
    return self.rows[id]
end

function InventoryModel:totals()
    local total, count, distinct = 0, 0, 0
    for _, row in pairs(self.rows) do
        total += row.value * row.quantity
        count += row.quantity
        distinct += 1
    end
    return total, count, distinct
end

local function matches(row, filter)
    if filter == nil or filter == "All" then return true end
    if filter == "Equipped" then return row.equipped end
    if filter == "Duplicates" then return row.quantity > 1 end
    if filter == "Locked" then return row.locked end
    if filter == "Unlocked" then return not row.locked end
    return row.rarity == filter
end
local function rank(row, sort)
    if sort == "Quantity" then return row.quantity end
    if sort == "Value" or sort == "Lowest" then return row.value end
    if sort == "RAP" then return row.value * row.quantity end
    if sort == "Name" then return row.name end
    return row.recent
end

function InventoryModel:visible(query, sort, filter)
    -- Literal terms in any order. Deduplicate repeated words, and exit early:
    -- no display name is longer than two words of 10 characters each.
    local terms,result={},{}
    local used={}
    for term in string.gmatch(string.lower(query or ""),"%S+") do
        if #term>21 then return result end
        if not used[term] then
            used[term]=true
            table.insert(terms,term)
        end
    end
    for _,row in pairs(self.rows) do
        if matches(row,filter) then
            local found=true
            for _,term in ipairs(terms) do
                if not string.find(row.search,term,1,true) then found=false;break end
            end
            if found then table.insert(result,row) end
        end
    end
    table.sort(result, function(a,b)
        local x, y = rank(a,sort), rank(b,sort)
        if x == y then return a.id > b.id end
        if sort == "Name" or sort == "Lowest" then return x < y end
        return x > y
    end)
    return result
end

function InventoryModel:select(id)
    if id ~= nil and not self.rows[id] then return false end
    self.selected = id
    return true
end
function InventoryModel:pick(id)
    if not self.rows[id] then return false end
    self.picked[id] = not self.picked[id] or nil
    return self.picked[id] == true
end
function InventoryModel:picks()
    local ids = {}
    for id in pairs(self.picked) do
        if self.rows[id] then table.insert(ids, id) end
    end
    table.sort(ids)
    return ids
end
function InventoryModel:clear()
    table.clear(self.picked)
end
function InventoryModel:pickAll(visibleRows)
    for _, row in ipairs(visibleRows) do
        if self.rows[row.id] then self.picked[row.id] = true end
    end
end

function InventoryModel:lock(ids, locked)
    local changed = 0
    if type(locked) ~= "boolean" then return changed end
    for _, id in ipairs(ids) do
        local row = self.rows[id]
        if row and row.locked ~= locked then
            row.locked = locked
            changed += 1
        end
    end
    if changed > 0 then self._version += 1 end
    return changed
end

function InventoryModel:equip(id)
    local row = self.rows[id]
    if not row then return false end
    row.equipped = not row.equipped
    return row.equipped
end

function InventoryModel:unequipAll()
    local changed = 0
    for _, row in pairs(self.rows) do
        if row.equipped then
            row.equipped = false
            changed += 1
        end
    end
    return changed
end

-- Quotes freeze the exact visible decision. A delayed modal can never
-- apply to a different selection or expand after an unlock. Never charge.
function InventoryModel:quote(ids, singleCount)
    local quoted, amounts, seen = {}, {}, {}
    local total, quantity, locked = 0, 0, 0
    if singleCount ~= nil and (#ids ~= 1 or type(singleCount) ~= "number"
        or singleCount < 1 or singleCount % 1 ~= 0) then
        ids = {}
    end
    for _, id in ipairs(ids) do
        local row = self.rows[id]
        if row and not seen[id] then
            seen[id] = true
            if row.locked then
                locked += 1
            elseif singleCount == nil or singleCount <= row.quantity then
                local count = singleCount or row.quantity
                amounts[id] = count
                table.insert(quoted, id)
                total += count * row.value
                quantity += count
            end
        end
    end
    local q = table.freeze({
        ids=table.freeze(quoted), quantity=quantity, total=total, locked=locked,
    })
    self._quotes[q] = {version=self._version, amounts=amounts}
    return q
end

function InventoryModel:sell(q)
    local pending = self._quotes[q]
    if not pending then return false, "Invalid quote" end
    self._quotes[q] = nil
    if pending.version ~= self._version then return false, "Selection changed" end
    if q.quantity == 0 then return false, "No unlocked items" end
    -- Validate the entire batch before mutating any row. Confirmation
    -- preferences bypass only the prompt, never these checks.
    local total = 0
    for _, id in ipairs(q.ids) do
        local row, count = self.rows[id], pending.amounts[id]
        if not row or row.locked or count > row.quantity then
            return false, "Selection changed"
        end
        total += count * row.value
    end
    if total ~= q.total then return false, "Selection changed" end
    for _, id in ipairs(q.ids) do
        local row = self.rows[id]
        row.quantity -= pending.amounts[id]
        self.picked[id] = nil
        if row.quantity == 0 then
            self.rows[id] = nil
            if self.selected == id then self.selected = nil end
        end
    end
    self._version += 1
    return true, total
end
return InventoryModel

end)()
local function mountMockCases()
-- Industrial Register: local review only. No server calls, purchases, balance mutations, or saved items.
local names={"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate"}
local costs={25,75,150,350,750,1500,3500}
local paints={C("1E70EE"),C("17723F"),C("B52628"),C("E5A512"),C("161E28"),C("6225B3"),C("C84215")}
local inks={C("245A9F"),C("27643B"),C("9D3029"),C("73520C"),C("28201A"),C("633882"),C("8E3D12")}
local brights={C("86BCFF"),C("65E7A4"),C("FF9184"),C("FEE16A"),C("F6C46B"),C("D69CFF"),C("FFAA63")}
local materials={"Timber & pressed steel","Ribbed green enamel","Low-profile courier shell","Armored survey safe","Barrel-lid coffer","Ribbed violet enclosure","Stepped orange strongbox"}
local locks={"Central steel catch","Steel draw latch","Twin quarter-turn clamps","Offset square cam","Brass toggle latch","Quarter-turn brass lock","Twin brass clasps"}
local paper=C("FCF8EF");local night=C("0C1E29");local text=C("192939");local mid=C("465765")
local pool={{"Harbor Cap",1,35},{"Bayside Shades",2,55},{"Coral Headphones",3,80},{"Solar Crown",4,150},
    {"Frostband Visor",5,375},{"Brasswing Mantle",6,750},{"Signal Lantern",7,1250}}
local odds={{53,23,11,6,4,2,1},{40,29,14,7,5,3,2},{28,29,21,10,6,4,2},{20,20,24,17,9,6,4},
    {14,16,20,23,12,9,6},{11,13,17,21,16,13,9},{9,11,14,17,19,17,13}}
local left,right,center=Enum.TextXAlignment.Left,Enum.TextXAlignment.Right,Enum.TextXAlignment.Center
-- Native camera-fit miniatures. All geometry is local and held only while the surface is open.
local function perspective(host,name,reuse)
	local v=reuse or Instance.new("ViewportFrame");v.Name=name;v.BackgroundTransparency=1;v.BorderSizePixel=0;v.Active=false
	v.Ambient=C("9CAAB5");v.LightColor=C("FFF4DD");v.LightDirection=Vector3.new(.53,-.86,.74)
	if not reuse then scale(v,0,0,1,1);v.Parent=host end
	local cam=v.CurrentCamera or Instance.new("Camera")
	if not reuse then cam.FieldOfView=22;cam.Parent=v;v.CurrentCamera=cam end
	local base=v:FindFirstChild("Local miniature")
	if base then base:ClearAllChildren()
	else base=Instance.new("Model");base.Name="Local miniature";base.Parent=v end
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
local function itemView(host,n,reuse)
	local P,lens,_,_,vp=perspective(host,"SampleAccessory",reuse)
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
	return vp
end


-- Measured, normalized opaque silhouette of each local fixture at its
-- itemView pose and 22° lens: cx, cy, width, height. Includes the visor arms,
-- wing tips, loop and brim. Re-measure these if the geometry or camera changes.
local prizeBounds={
	{.4447,.5671,.7867,.6148},{.5477,.5093,.8283,.4047},
	{.5037,.4634,.7750,.7728},{.5000,.5419,.6423,.5874},
	{.5448,.5279,.8086,.4161},{.5303,.4706,.8612,.3859},
	{.5000,.5255,.4576,.7102},
}
local function fitPrize(vp,i,width,height,cx,cy,slipSize,t)
	local b=prizeBounds[i]
	if not b then return end
	local side=math.min(width*.90/b[3],height*.90/b[4])
	-- Interpolate the actual pixel span, not a zoom factor on an expanding
	-- frame. This keeps both axes inside the mask all the way through settle.
	if slipSize then side=slipSize+(side-slipSize)*t end
	side=math.round(side)
	box(vp,math.round((cx or width*.5)-b[1]*side),math.round((cy or height*.5)-b[2]*side),side,side)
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
		local wx=transforms and .953 or .875
		local wy=transforms and .948 or .84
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
	local accel,power=.119,2.18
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
-- }}) -> controller with :Reduce(), :Cancel(), :LastFrame(), :IsActive()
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
			slot(p.reel-.042,"feed",1.35-p.mass*.32,.16+.115*p.heat)
			local n=math.min(ticks-1,math.floor(f.reel*ticks+.00001))
			if n>tickIndex then
				tickIndex=n -- never replay skipped ticks after a hitch or rAF pause
				if elapsed-lastTick>=minTickInterval and elapsed<p.lock-tickGate and cb.sound then
					lastTick=elapsed
					cb.sound("tick",(1.49-.37*f.reel)*(1+.015*(n%2)),.143+.061*f.reel)
				end
			end
			-- Resolve at exactly the fixed index. The extra upper partial is
			-- reserved for the three brass tiers, never a longer celebration.
			local root=if p.mode=="heavy-bolt" then .90 elseif p.mode=="sliding-sleeve" then 1.15 elseif p.mode=="bilateral-dogs" then 1.0 else 1+.08*p.heat
			slot(p.lock,"seat",root,.37+.06*p.heat)
			if p.heat>=.62 then
				slot(p.lock+.078,"chord",root*(p.mode=="sliding-sleeve" and 1.20 or 1.25),.19)
				if p.mode=="bilateral-dogs" then slot(p.lock+.24,"crown",root*2,.15) end
			end
			slot(p.lock+.151,"accent",root*(p.heat>=.52 and 1.50 or 1.335),.24+.09*p.heat)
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
		elseif cue=="chord" or cue=="accent" or cue=="crown" then
			hit("Bell",pitch,gain*.63)
		elseif cue=="instant" then
			hit("Steel",1.88,gain*.84)
			hit("Bell",pitch,gain*.76)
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
-- Session-only Skip Animation bypasses the whole opening. Reduced Motion is separate.
local instant=false
local quantity=1
local function quote() return pool[itemIndex][3]*quantity end
sf:SetAttribute("SkipAnimation",instant)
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
-- R6: cut-paper cases. Facets are generated once at runtime from an original
-- layout. No external image IDs, network calls or repeated pixel work per frame.
local registerInks={C("0753BB"),C("006638"),C("BC1236"),C("875300"),C("1A1425"),C("7613BB"),C("B22F06")}
local sheet=C("FFFFFE")
local prism
local function facetPaper(parent,w,h,accent)
    local host=edge(parent,"CutPaper",sheet,0,0,w,h,.075)
    if prism==nil then
        local img
        local ok=pcall(function()
            local size=Vector2.new(360,240)
            img=game:GetService("AssetService"):CreateEditableImage({Size=size})
            assert(img,"No paper budget")
            local buf=buffer.create(360*240*4)
            -- Irregular folds pick up more shade at the right edge. The field
            -- behind the center stays lighter so a dark model separates from it.
            local pts={
                {{0,0},{59,0},{147,0},{229,0},{308,0},{360,0}},
                {{0,47},{29,64},{162,60},{265,44},{319,26},{360,18}},
                {{0,143},{79,109},{140,124},{221,98},{309,84},{360,109}},
                {{0,202},{52,173},{123,200},{226,165},{286,179},{360,167}},
                {{0,240},{37,240},{156,240},{198,240},{285,240},{360,240}}}
            local tones={
                {12,27,3,15, 6,0,26,12,61,16},
                {9,15,1,5, 2,0,6,38,45,76},
                {14,33,5,2, 1,7,17,4,16,41},
                {41,22,26,7, 4,1,2,8,32,7}}
            local function facet(a,b,c,v)
                if v==0 then return end
                if a[2]>b[2] then a,b=b,a end
                if b[2]>c[2] then b,c=c,b end
                if a[2]>b[2] then a,b=b,a end
                local function at(p,q,y) return p[1]+(q[1]-p[1])*(y+.5-p[2])/(q[2]-p[2]) end
                local value=0xFFFFFF+v*16777216
                for y=a[2],c[2]-1 do
                    local u=at(a,c,y)
                    local l=y<b[2] and at(a,b,y) or at(b,c,y)
                    local x0,x1=math.round(math.min(u,l)),math.round(math.max(u,l))
                    for x=x0,x1-1 do buffer.writeu32(buf,(y*360+x)*4,value) end
                end
            end
            for j=1,4 do
                local band=tones[j]
                for i=1,5 do
                    local a,b,c,d=pts[j][i],pts[j][i+1],pts[j+1][i+1],pts[j+1][i]
                    if (i+j)%3==0 then a,b,c,d=b,c,d,a end
                    facet(a,b,c,band[i*2-1]);facet(c,d,a,band[i*2])
                end
            end
            img:WritePixelsBuffer(Vector2.new(),size,buf)
        end)
        if not ok and img then img:Destroy() end
        prism=ok and img or false
        sf:SetAttribute("CasePaper",prism and "Local facets" or "Flat paper")
    end
    if prism then
        local cuts=Instance.new("ImageLabel");cuts.Name="Prism"
        cuts.BackgroundTransparency=1;cuts.ImageContent=Content.fromObject(prism)
        cuts.ImageColor3=C("687D91"):Lerp(accent or C("687D91"),.23)
        cuts.Size=UDim2.fromScale(1,1);cuts.Parent=host
    end
    return host
end
local function registerPlan(w,h)
	local factor=pref/100
	local footer=h<200 and 48 or 56
	local room=math.max(48,h-48-footer)
	local minimum=UIS.TouchEnabled and 48 or 36
	local wanted=math.max(minimum,math.floor(40*factor+.5))
	local wide=w>=504 and room>=144
	local stack=not wide and room>=84+2*minimum
	local reserve=stack and 84 or 0
	local count=math.clamp(math.floor((room-reserve)/minimum),1,#names)
	local step=math.min(wanted,math.floor((room-reserve)/count))
	local listHeight=step*count
	local hero=stack and math.min(math.floor(120*factor+.5),room-listHeight) or 0
	local listWidth=wide and math.max(188,math.floor(w*.368+.5)) or w
	return listHeight+hero+48+footer,footer,listWidth,step,count,hero,wide
end
local function registerBounds(w,h,phone,landscape,mx,safeEnd)
	-- Leave the upper-right player list clear on compact views and preserve the
	-- native jump/thumbstick gutters. The very shortest layout keeps two rows.
	local y0=phone and (h<320 and 65 or 72) or 8
	local bottom=landscape and h<320 and h-4 or safeEnd
	if bottom-y0<144 then y0=math.max(4,bottom-144) end
	local width=math.min(w-mx*2,math.max(504,math.floor(530*pref/100+.5)))
	local height,_,listWidth=registerPlan(width,bottom-y0)
	local x=math.floor((w-width)/2)
	local y=y0+math.floor((bottom-y0-height)/2)
	if not phone then
		local axis=math.floor((w-width-listWidth)/2)
        -- Center the selected case on the same axis as the arriving reel.
        x=math.clamp(axis,mx,w-width-mx)

		y=math.min(bottom-height,y+3)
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
	-- CoreUISafeInsets are already removed from root. The broad stage is
	-- merely a transparent layout envelope; only the physical case fills it.
	local top=math.max(surface.walletBottom or 0,phone and (h<320 and 65 or 72) or 8)
	if safeEnd-top<168 then top=math.max(4,safeEnd-168) end
	local height=math.min(safeEnd-top,math.round(378*f))
	local width=2*math.floor(math.min(w-mx*2,1390*f)/2)
	local x=math.floor((w-width)/2)
	local y=math.clamp(math.round(.38*h-height*.5-25),top,safeEnd-height)
	return x,y,width,height,phone
end
local renderSelection
local function rebuild()
	panel:ClearAllChildren();applyFrame=nil
	local x,y,w,h,small=bounds()
	surface.narrow=small;deck.Visible=not small
	box(panel,x,y,w,h)
	if surface.walletFits then surface.walletFits(y) end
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
		local slot=edge(f,"OddsLine",sheet,0,lh*(i-1),w-5,lh,.48)
		local artwork=frame(slot,"Thumbnail",ink,1);local k=lh-2;box(artwork,6,1,k,k);itemView(artwork,i)
		readout(slot,"Item",def[1],k+16,0,w-k-90,lh,19,text,nil,left)
		readout(slot,"Percent",tostring(odds[index][i]).."%",w-66,0,52,lh,20,registerInks[def[2]],Enum.Font.SourceSansBold,right)
		if i<#pool then edge(slot,"RowSeam",C("70869B"),k+16,lh-1,w-k-30,1,.73) end
	end
	snapList(f,lh,count,#pool,0)
end
local function rowsAt(x,y,w,step,count,wide)
    local rows=makeList(x,y,w,step*count)
    local rw=w-(count<#names and 7 or 0)
    local iw=math.min(math.floor((step-4)*64/52),52)
    local leftEdge=iw+12
    local priceWidth=wide and 0 or math.clamp(math.floor(w*.24),56,90)
    local nameWidth=rw-leftEdge-priceWidth-10
    local nameSize=math.clamp(math.floor(21*pref/100+.5),18,25)
    for i,name in ipairs(names) do
        local on=i==index
        local col=registerInks[i]
        local row=button(rows,name);box(row,0,(i-1)*step,rw,step)
        local rest=on and sheet:Lerp(brights[i],.46) or sheet
        row.BackgroundColor3=rest;row.BackgroundTransparency=on and .015 or .23
        local glow=frame(row,"CaseIcon",ink,1)
        box(glow,6,2,iw,step-4);catalogIcon(glow,i)
        local word=readout(row,"Tier",string.upper(name),leftEdge,0,nameWidth,step-1,nameSize,on and ink or col,Enum.Font.Oswald,left)
        if on then
            word.FontFace=premium
            edge(row,"Selection",col,0,0,4,step)
            local notch=edge(row,"Tab",sheet,rw-7,math.floor(step*.5)-4,8,8)
            notch.Rotation=45
        end
        if not wide then
            readout(row,"MockPrice","("..comma(costs[i])..")",rw-priceWidth-10,0,priceWidth,step,20,on and ink or mid,Enum.Font.SourceSansSemibold,right)
        end
        row.MouseEnter:Connect(function() tween(row,{BackgroundColor3=on and rest:Lerp(sheet,.23) or sheet:Lerp(brights[i],.12)},.09) end)
        row.MouseLeave:Connect(function() tween(row,{BackgroundColor3=rest},.13) end)
        row.Activated:Connect(function() selectRow(i) end)
    end
    local first=index-1-math.floor((count-1)/2)
    snapList(rows,step,count,#names,first)
end
local function exhibit(x,y,w,h,wide)
    local well=edge(panel,"Exhibit",sheet,x,y,w,h,1)
    local art=frame(well,"SelectedCaseArt",ink,1)
    local title=names[index].." Case"
    local col=registerInks[index]
    local cost=comma(costs[index]).." CASE-BUX"
    if wide then
        local priceH=h>=258 and 31 or 0
        box(art,4,46,w-8,h-46-priceH)
        readout(well,"SelectedCaseName",title,48,0,w-96,46,math.floor(34*pref/100+.5),col,Enum.Font.Antique,center)
        if priceH>0 then
            readout(well,"MockPrice",cost,6,h-priceH,w-12,priceH,22,C("09583F"),Enum.Font.SourceSansBold)
        end
    else
        local aw=math.floor(w*.49)
        local top=math.max(0,math.floor((h-60)/2))
        box(art,2,0,aw-4,h)
        readout(well,"SelectedCaseName",title,aw,top,w-aw-8,32,29,col,Enum.Font.Antique,left)
        readout(well,"MockPrice",cost,aw,top+33,w-aw-8,24,18,C("09583F"),Enum.Font.SourceSansBold,left)
    end
    mountCase(art,index,false,true,function() return active("Select") end)
    local preparing=art:FindFirstChild("PreviewStatus")
    if preparing then preparing.TextColor3=mid end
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
	local ready=instant or not awaitingModel(index)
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
    local drawer=edge(panel,"SelectedCase",sheet,0,h-fh,w,fh,.3)
    local by=(fh-48)/2
    local pad=fh==48 and 0 or 4
    local oddsW=wide and 61 or math.clamp(math.floor(w*.21),56,82)
    local ox=wide and listW-oddsW-pad or w-pad-oddsW
    local ax=wide and listW+pad or pad
    local aw=wide and w-ax-pad or ox-4-ax
    local open=button(drawer,"PreviewOpen")
    box(open,ax,by,aw,48);open.BackgroundTransparency=0
    edge(open,"Light",sheet,0,0,aw,2,.43)
    edge(open,"Foot",C("084B25"),0,45,aw,3,.41)
    local cap=readout(open,"Caption","",5,0,aw-10,46,wide and 23 or 19,C("082D1E"),Enum.Font.SourceSansBold)
    open.MouseEnter:Connect(function() if open.Active then tween(open,{BackgroundColor3=C("ABF1C3")},.09) end end)
    open.MouseLeave:Connect(function() if open.Active then tween(open,{BackgroundColor3=green},.12) end end)
    open.Activated:Connect(function()
        if active("Select") and open.Active and (instant or not awaitingModel(index)) and balance>=costs[index] then start() end
    end)
    if wide then
        readout(drawer,"MockBalance","",6,by+1,ox-10,24,17,C("09583F"),Enum.Font.SourceSansBold,left)
        readout(drawer,"Scope","Mock · no charge",6,by+25,ox-10,18,14,mid,nil,left)
    else
        box(cap,4,0,aw-8,25)
        readout(open,"MockBalance","",4,24,aw-8,19,15,C("114632"))
    end
    syncDecision()
    local btn=key(drawer,"Odds",oddsOpen and "Cases" or "Odds",ox,by,oddsW,48,C("D5E9F7"),C("153654"),function()
        if active("Select") then oddsOpen=not oddsOpen;rebuild();soundMotion("catchA",.85,.15) end
    end,18)
    edge(btn,"Foot",C("244666"),0,45,oddsW,3,.66)
end
renderSelection=function(w,h)
    panel.BackgroundColor3=sheet;panel.BackgroundTransparency=.19
    local _,fh,listW,step,count,hero,wide=registerPlan(w,h)
    local body=h-48-fh
    local stack=hero>0
    local tabbed=not wide and not stack
    local split=wide and not oddsOpen
    sf:SetAttribute("CaseLayout",wide and "Side by side" or stack and "Stacked" or "Tabbed")
    facetPaper(panel,w,h,paints[index])
    local outline=Instance.new("UIStroke")
    outline.Thickness=2;outline.Transparency=.16;outline.Color=C("162332")
    outline.LineJoinMode=Enum.LineJoinMode.Miter;outline.Parent=panel
    local title=oddsOpen and (names[index].." odds") or "CASES"
    if not oddsOpen then
        local rightEdge=wide and listW-5 or tabbed and w-119 or w-51
        local sw=math.min(151,math.floor(rightEdge*.64))
        local sx=math.max(61,rightEdge-sw)
        sw=rightEdge-sx
        readout(panel,"Heading",title,5,0,sx-9,47,sx<83 and 22 or 27,text,Enum.Font.SourceSansBold,center)
        local toggle=button(panel,"SkipAnimation");box(toggle,sx,0,sw,48)
        local chip=edge(toggle,"Switch",sheet,0,9,sw,30)
        local tagW=sw<107 and 30 or 35
        local desc=readout(chip,"Caption",sw<110 and "Instant" or "Skip animation",2,0,sw-tagW-5,30,17,text,Enum.Font.SourceSansSemibold)
        local tag=edge(chip,"Status",sheet,sw-tagW-3,4,tagW,22)
        local flag=readout(tag,"State","",1,0,tagW-2,22,15,text,Enum.Font.SourceSansBold)
        local function paintSwitch()
            chip.BackgroundColor3=instant and C("C8F7D9") or C("E3EBF2")
            desc.TextColor3=instant and C("134D36") or C("2A445A")
            tag.BackgroundColor3=instant and C("176742") or C("455E74")
            flag.TextColor3=sheet;flag.Text=instant and "ON" or "OFF"
        end
        paintSwitch()
        toggle.Activated:Connect(function()
            if not active("Select") or panel:FindFirstChild("SkipAnimation")~=toggle then return end
            instant=not instant;sf:SetAttribute("SkipAnimation",instant)
            paintSwitch();syncDecision();soundMotion("catchA",instant and 1.24 or .89,.13)
        end)
    else
        readout(panel,"Heading",title,10,0,w>=418 and w-267 or w-66,47,26,text,Enum.Font.SourceSansBold,left)
        if w>=418 then
            readout(panel,"Disclaimer","Sample odds only • Scripted draw",w-257,0,198,48,15,mid,nil,right)
        else
            readout(panel,"Disclaimer","Sample odds only • Scripted draw",10,28,w-66,18,14,mid,nil,left)
            box(panel:FindFirstChild("Heading"),10,0,w-66,28)
        end
    end
    if tabbed and not oddsOpen then
        key(panel,"ShowCasePreview",showArt and "List" or "Preview",w-117,0,68,48,sheet,registerInks[index],function()
            if active("Select") then showArt=not showArt;rebuild() end
        end,17)
    end
    if oddsOpen then
        prepareWithoutView(index)
        displayOdds(0,48,w,body)
    elseif wide then
        rowsAt(0,48,listW-2,step,count,true)
        exhibit(listW,0,w-listW,48+body,true)
        edge(panel,"RegisterRule",C("334450"),listW-2,9,2,h-fh-10,.23)
    elseif stack then
        exhibit(0,48,w,hero,false)
        rowsAt(0,48+hero,w,step,count,false)
    elseif showArt then
        exhibit(0,48,w,body,false)
    else
        rowsAt(0,48,w,step,count,false)
        prepareWithoutView(index)
    end
    cross(panel,"CloseCases",w-48,0,C("F8F9FA"),text,close)
    drawDecision(w,h,fh,wide,listW)
end
-- One unbroken path: actuate actual hardware, open lid, feed the ribbon, settle the winner.
local ticket={1,2,4,3,2,1,7,3,4,2,5,2,3,1,6,4,1,2,3,1,4,2,3,1,2}
local resultVersion,stampReceipt,noAskReceipt=0,0,nil
local winner=19
local function nextSample(chain)
	-- Seven local previews and a demo stack size, not an RNG or inventory count.
	receipt+=1
	itemIndex=chain and (itemIndex%#pool+1) or index
	quantity=chain and (quantity%3+1) or 1
	ticket[winner]=itemIndex
	sf:SetAttribute("MockOutcome",pool[itemIndex][1])
	sf:SetAttribute("MockUnitValue",pool[itemIndex][3])
	sf:SetAttribute("MockQuantity",quantity)
	sf:SetAttribute("MockValue",quote())
	sf:SetAttribute("MockPayout",0);sf:SetAttribute("MockDisposition","")
	sf:SetAttribute("CaseCompletion",instant and "instant" or "")
end
local function instantCue()
	-- One short, pooled confirmation; no latch, reel, delayed chord or sound gate.
	soundMotion("instant",({1,1.12,1.25,1.335,1.50,1.665,1.875})[itemIndex],.21)
end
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
-- R8 keeps the historical contiguous fields. Leave only a small ramp so
-- crops read as a moving run of colored paper, not seven pools of neon light.
-- These are UI pigments, not the separate authored case paints.
local fields={
	{"788EFF","829EFF","778BFA"}, {"74E2AC","86EBB9","70DBA6"},
	{"FF8986","FF9592","FB807D"}, {"FFD458","FFE07A","F8CB53"},
	{"35384C","474A61","34374A"}, {"CD83FC","D58BFF","C97AF5"},
	{"FF9E55","FFAF69","FD9749"},
}
-- Two fine, backlit brass pins. At lock the tips take the last 2–3px
-- of travel inward; there is no fake bounce or second pass through the prize.
local function marker(p,above,chip,lip)
	local pin=frame(p,above and "TopPin" or "BottomPin",C("543C0C"),0)
	local brass=frame(pin,"Brass",C("FFCB17"),0)
	local burnish=frame(pin,"Glint",C("FFF7AD"),.16)
	local span=chip>=90 and 6 or 4
	pin.Visible=false
	return function(mx,y,k,landing)
		local reach=math.round(k*(lip+math.round(chip*(.115+.027*landing))))
		pin.Visible=reach>=4
		if not pin.Visible then return end
		local overlap=math.round(k*lip)
		box(pin,mx-span/2,above and y-overlap or y+overlap-reach,span,reach)
		box(brass,1,1,span-2,reach-2)
		box(burnish,1,1,1,reach-2)
	end
end

-- Static reel stamps are rendered from the exact same native preview solids
-- and camera; the winner remains the original live 3D viewport throughout.
local reelInk
local function reelStamp(host,i)
 if reelInk==nil then
  local created
  local ok=pcall(function()
   local size=Vector2.new(560,80)
   created=game:GetService("AssetService"):CreateEditableImage({Size=size})
   assert(created,"No editable reel-art budget")
   local palette="1411210f6522120b5fa6a4ff6e4f1efde65f290f161616972263ae09dacb9cfe68621706a8602a9ace6531f2221b1462512c10a01d5e97fc2a94acfe539ed5fed94c3665a96427f9196066fe9e672967045f64045a321166a3222508cf993067a5905dfe286cd50b152223e4dd4f37a8ff5b58030b345570ae852a97e3ac2ff8492016f497bac2ffa95d20149da499ffa4d2d7fed1992fa60b135e0ed2ae65fe2357a9a2b4882a6e2358a968e5a93513b3921e0f2a69c860aca95903ab3a2d5ec6b988fe0c3050a3d65b60ff1a31a4042c6ccb975a6269ff06455d64ec373705ffffff01228c6cfe3eb7c3ff072042ed07ffff015458aa04fff87c04c43d33fca63d45fea08128f3ffaf5903f0e92a0ae2d1914ba3382bd7a80851058f7849ff9b35299b6a6a6a02d8cc9905dcd3c7ff0548609d12493ffea49968b288a5a67f99cccc05e8d795b0b1e2b10a988b65654d78b5ff6e4716a0e2c377fe256bd4e0c3b884b43f3fff046699660596bec47f55d40006007f00026d451546e8ac407fc034344d00ff00015555ff03cebd855a99ff000500000000040b13fc07121afdcc992cfe2c6bcafe269b77fe11294afeaf852bfd46280cfd1a769afecd4634fdbc9126fe341b0cfd3174d8fed4a52bfe347be3ffa67b2dfdba4130fdd5a44cfe0a3753fdaf3c2efdff000001f1533cfc133766fe2963bafc3a82eaffe44d39fd583411fb3b220afc0610197d85691dfd050c137b97772efe90b8bcfe255aacfd3636000487632afe165547feb9b7afff091a2efc643b11fd8e3328fd094259fdc58b30fd9ac3c7ff0114120d29a880fe0000ff010b233bfd2aa27dfeffff0001702a24fcca9c48fec8bab2ff855d27fe050d14837b5a27fe7b641bfccc973008288aa9fe38a6b2fe55000003166b8ffd44260b7c5598adff237b9cfe2c96aeff69350105199973ffaa555503215299fe351a0f4908363609040c14480c4a64feba9449feb83b340ac34954fefd5841fe3326060c040c14b500336704875b1efe2a15040fbb4650ff0b364a0ecb34320697663006381b0eb5af7e2e0a542522fe"
   local runs=table.concat({
   "ff65ff65ff65ff65ff65ff65ff65ff65ff658c65027a01aa03bb026501bb027aff65ff652365017a01aa01bb0c65013701bb017aff65ff651e65017a01b1046502040410020a011002040465017aff65ff651a65017a01b1026501b10210011b046f057b026f011b011001bb0265011cff65ff651765017a01b1026501b101090176036f027602790276046f017f027b016f011b01040165027aff65ff65176501b101130176016f0376056f027602790276016f037f027b01100265011cff65ff651265017a010101b101090176016f0176016f017601790176018e01bf03980279026f0376016f037f027b011b01040165017aff65ff651065017a016501160176016f0176026f018e017102670566026701bf01980179026f0276016f037f027b0110016501b1017aff652a65012e019f012e0797d865020101460109036f018e017105660467056601710179016f0276016f037f016f017b011b016501bbff65ff650c65020101460109026f0179017102660267016601670166029c0184019c0266026702660167018e016f0376016f017f026f017b0110016501bbff6527650108012b0317042b029f012b0142d565017a010101460109026f0179017101660267036601840565019201650184019c01660167026601710179016f0276016f017f016f017f017b0110016501bbff65256501bc01650117026805900368012901650108d265017a011c01b10109016f0176016f017101660167046601ae0a6501ae01b5016702660167018e016f0276016f017f016f027f01100165011cff652465011c01ac011101900175076c0190010901b4d36501aa01650109016f0176016f017101660167046601ae0d650182016601670266018e016f0176016f027f016f027f0104016501b1ff65226501b4010c026d017506900168017501030180016d01a4d165011c01650122016f0176016f017101660167046601ae0f6501ae01b501670266018e016f0176016f027f016f017b010a013701b1017a3065047a0965057add6501880165010c016d0181016d010301090129011e012901090117010c0171026d01050165018844650597866501aa01650145026f017101660167046601ae126501b50167016601670179016f0176016f027f016f017b011b016501aa2f6501b112650101dc6501880165010b036d01710665010b026d0181010b016501883f6502940106015a076503948165011c01650122026f018e0166016704660184146501b5016701660171026f0176046f017f0104017a011c2665017a0665017a01650104011c02040865011c040401bb0765027ad66501b4046d01a4019701b402650101036d017101b83d650294020605650143022b019f013e0465021901947e65",
	"01aa01650145026f01710166016704661565019201660167016601710376046f010a016501aa2465017a01370265017a0365017a01650110047b01040165017a0365017a01650137057b012f016501aa03650104026501b1017a6d65012e019f012e646501b4046d0105012201be012c019f0108036d017101b83b650194010604650206012d014f01250473011f014e0119013d01060465011901947a65011c01650122026f018e0666019c166501ae0166016701660198016f0179056f01040165011c2265017a026501040265017a01650100012c0101016f01b3027b01b301100165010403650122017a0110057b0148019f011602650104016501b101bb0265017a7065017a6065019701080101010c03710103046801b70171016d0181010501080101019737650106019402650206012a0134036901020168027002680118015403690134012d011903650106019432650100456501aa01650145016f01760171016601670366011a0192176501ae0366018e016f0176046f010a016501aa216501010165011c0110017f011b01aa037a01650120018e037b01b3011b021c036501040165011001b3037b016f018e0265017a01bb01650110026f011001010165017a6965010401650129015f01170265019f5b650197012e019f046501a403b705680189026d018101840465019f012e01973165029402650119012a026902720169017201690b72017402720134012d0106026501337665017a0165012f026f0198016601670466010019650184016701660171016f0176056f01040165011c1f65020101aa0109017b017f017b011b010101650192011e019b0198016f02b3027f01370165017a0165017a0204011b037f017b0179011101250101017a01650110036f017f011b02b1017a2465011404b63e65017a01970122016c02680125019f0265012e5765012e0565022b019f011e01680290026c0390026c01030171011e012b019f012b0565012e2e65013d0265012a013406691372016901340126026501262e650282010b4365013701650113016f0179016701660167046601001a65016601670166018e016f0176046f010a016501aa1e65017a016501aa0109016f0179016f017f017b011b011c01bc0183016c0175018e016f010a011101750125019f01040165019f016501170175019b0111010a017601110168016c0122017a0110066f011b016501be676501bc01650113016c0275026801170108016501973865017a1b65010401970265012b0217012504680a6c01030171046801250217012b0265019701042b650194016501060128066916720174017d0128286501000565019c046701844165027a01bb0109016f017901670566019c1b65018401670166",
	"0171016f0176056f01040165011c1c65027a01460148016f02760179016f017f017b0110016501090183016c0168017003730168019f01650197019f0165011e017302680170016c0170026c012b01010179066f017f01600165011621650214053601143d6501aa01be0109016c0375016c017301250117016501be017a3465019701be1b6501970265011701250268011f046801900a6c019d019b0568011f026801250117026501972865013c01140165012a07691a72017c010b246501920565018203670366019c4165017a016501460176016f019801660167046601ae1c65016601670166018e016f0176046f010a010401aa017a1b6501040165011b010a036f0276016f01110109016501090183016c01730568019f01650197019f016501290168016c02700168036c01040108019e019b0176010a036f017f010a0117017a01422165013c018f03af01780192056501003765010801be0113011e016c0375016c0268011e0165019f0197316501aa017a026501bc01be1865011c01650113012509680190096c03750a68012501130165011c266502140126012806690b720a740872017c010501b621650105016701050182010b0182036705660184416501160165012f026f01bf01660167046601001c650184016701660171016f0176056f01040165017a1a6501970161012c0170010a013f026f010a011101850170011e01650109019e016c03730368019f01650197019f0165012901680570016c0141016501080183029e016c010a0179016f017f017b011b017a01041e65020b0192011d048f01782e650114016501ad02b601140b65017a0165010801090175016c0275036c01290165012c01972d6501970108036501be0113016c011e016501bc1565017a013801080175011f09680190096c0175018501900a68011f017501080138017a2465012602140128066909720f740672017d016b013101261e6501ae0a6705660184036501002a6501001265013701650113016f01790167056601b501921d650366018e016f0176046f0110016501161a6501970265010a013f056f017501700109016501090111030a0190016801730168019f01650197019f01650129016801700268040a011001220283019b0476016f027f0122016501011b6501ae01050867018c01050182019c048201ae01920165029201001f650114136501aa010401650113026c0375026801170265027a2d65010801130109046c012c0165017a146501a80165010b016c0a680690046c017501900c68019001a4016501a823650126021401280169017d04690972127404720174010d016b013101261d65019c01670366096701660167019c01922c6501050167010501841065017a0116",
	"0109016f01790167056601841e6501840167016601bf016f0176046f0110016501371b6501430110013f066f013f0175011e01650109017b037f017b016f0190017301be01650197019f0165012902680175016f04b3017b0122019e019b05790176016f017b011b0104027a1865019201820a6701660d6701050182019c048201650492010014650136024c0136014c0136016501260c65012201650113026c0375016c01680125019f0265013826650208026501be01090175036c0275016c011e020814650100016501820180016c20680190018d010b01650188226501940165010601280169017d05690872147404720187026b013101261c6501840467056609670105018201ae0192266501050367016601920e65017a016501b10176016f019801660167046601ae1f65026601670376036f011b0104017a1965017a01650122026f013f046f020a0190011e0165011001b3047b017901110173019f01650197019f01650129016801700198017901b3037b01b30110019e01850111030a0376016f017b01100165011618650105266701050182019c048201650492010005650136014c05af017801ba0e650122016501be0109016c01750168026c0199010701510142012e0138246501bc0265010801090175036c04750168011e01be01aa166501b80271010301751c68016c01b7016d017101b424650126010001280169017d05690872167404720178026b0131012601ad1a650184016701390196016a018a0112011a02670566096701050282016502001e6501050367026601920e65017a016501b10176016f01bf01660167046601921f6501b50266018e016f0176046f01040165017a1a650108018301760111056802730109017a011b057b02790175014301650197019f01650129017301110198018e047b01b3011b0103016c016801700268026c01700275015c0165017a1865018401670a662867010501820105019c0131058f037801ba0f6501aa016501bc01090275019001990130020701510165014a0d6501a2126501490165012e01080165011301250141036c0175046c0175011e0122016501aa166501b80471018001030189026c12680290017501b70103016d0171028101b4236501330165011d037d05690872177403720178036b011d016501ad196501840167036a02930196026a0212011a026705660967019c018201051982019c018201050367036601920e65017a016501b10176016f01bf01660167046620650184016701660198016f0176046f0110016501bb1a6501080183019e016c017302680173036801130165057b016f017901760190014301650197019f0165011701680175018e0198016f01b3027b01b3017b019e01850168016c",
	"0570026c01220165017a1865019c0167056606670b6622670195018f057801ba1065010801650109016c0275016c01990130020701440165014a0d6501011465010001130175026c0475026c011e011301221a6501b807710181016d018d030302b70189016c0390018905b70103036d01710181036d018101b422650114013c0126010d037d04690972177401720174017d056b0126016501141865019c018c086a029302960112028a018c016706660367016621670366019c0f65017a016501160279016701660167026602670105010b01921d6501ae026601710376036f011b017a01bb1a6501080183019e016c0173046801730168011e0125017b017f037b016f01110168017001bc0165017a019f01650117016c018501750111017902b3017b02b3010a014101680670026c01be0165017a186501840166016701660167018c0c6606670c66156701660195018f0378018f0131016501b60e65012201650113016c0475016c01990127020701440165014a086501a2016501b401ac016501010d650138013e01650163015101130109056c0175026c011e0129036501be0104186501b8047105810771046d0181017103810171096d018101b4226501140165011a0287017d056908720b74027e0b7401720174010d056b013b01650114176501ad0166018a0196046a02a9056a01960293016a01960112028a018c02670466016711660b6702660267036601ae0f650116017a012f026f016703660667010501ae01921a6501000266016701790276036f017601040165017a196501220183019e016c017304680173016c0170010a0179017b027f016f010a0168016c017501be0165017a019f01650117016c0103018301410190027f017b01760179010a016c01680670026c01be0165017a166501000165010b0102010f010202a0010d01af011201af018f01af0195026603670b6607670c66096701660195018f0378018f011d016501b60d65017a016501010189016c0675016c0177020701440165014a086501b8010c016d0100016501880b650149013e0165014e020701770185016c019d0189036c011e01290265017a01be017a1a65010001bd04710581196d010501b4216501140165010001780287017d056908720774087e0a7401720178066b012601650114166501ad0166018a0193026a028602020296016a02a9056a01960293016a0193011201660167036610670e66016703660184106501040165011001b3027b0176011a0a67019c1965019201b50266018e016f0176026f0176017901b10165017a18650108016501090183016c01730668046c0111019b01110170036c01be0165017a019f01650117016c019e02830168021101680370016c01680670",
	"026c01be0165017a166501500165014f0324039102240191030f020201a502a0011204af018f016701660267018c0c6606670966016701660195018f0378018f011d016501b60d65018801650105016d019b016c0675016c0199020701440165012e04650188016501ac0171026d01200165015d0a65013e01080165014e0107012701b00275016c0189016d0175016c01290265019701aa1e6501b8018104710581176d010501882265011401b6011a017c0287017d0569097205740b7e06740172017e01ab076b013b01ad0114166501ad0166018a0193026a049a018b0107018602020193019603a9046a0196018a01660167016601670166018a01930d6a01960112078a0112018a0167066601b501920f65017a0204011b01b3027b016f0a67036601ae186501840167016601bf016f0476017901b10165017a18650108016501130183016c01730668016c0268017003680170036c01be0165017a019f01650117016c019e0283016805730168016c01680670026c01be0165017a166501500165015b0191078601210391022404910224030f020201a502a0010d01af011201af018f01af0195016604670b66036703660195018f0378018f011d016501b60e6501b8037101030175016c0575026c0156010701440165013802650188016501ac03710120016d010c0a650142016501520158013001b00575016c0180012001150165010801aa20650101026d038103710281146d0180016d018125650100018c016b0187027d0669087204740c7e057401720174017d096b0100176501ad0166018a0193026a02020123028b049a0107018b010201860102046a0196014d016603670166018a01930e6a01960893016a01670566011a116501040165011001b3037b01bf096705661965026601670179016f047901160165017a18650108016501130183016c017305680173011e017001680570036c012c019f0104029f0125016c019e0283056801730168016c01680670026c012c0165017a166501500165014f019101860121059101210b8602910121022404910224040f020203a0011202af018f01af019501660367018c0366016702660195018f0378018f011d016501b60e65010801b801bd027101800189016c0675016c017701070153026501b4016501ac05710120016d010c086501bc01650152015801180875016c016d01710101010821650101026d0181010301890103019d0180066d01810771016d0180066d0185016d018101b4226501ad0165010b0195016b0287027d0569087204740d7e03740172017e017d0a6b011d016501ad156501ad0166018a0193026a02a9036a0202038b029a01070123046a0196018a01660167016601670166018a0193176a0139",
	"0167056601001065011c017a010401b3037b0176016608670666018411650482019c018201050167016601670179016f047901a20165017a18650108016501130183016c01730668016c0770036c05650117016c019e0283056801730168016c01680670016c011e01bc0108176501ad0165010b01a6010d01a005a5058605910321018601210886029101210324039102240191030f020203a0010d011201950166016701660195018f0378018f011d016501b610650100010b0371019b016c07750173014701050100016501ac0271019801b902710220016d010c056501aa013e01650153021801850875016c019d017101a40165018820650101026d0181010302850218016c01b0019d0171016d018101030789016c01770299026d01810180019d0181016d01b8226501ad01650105016b018c017c037d056909720374047e010f017e010f067e02740172017e017d0b6b0131016501ad156501ad0166018a0193076a02a9026a0302018b0123056a011a01660167016601670166011a086a0c96056a0167046601ae1165011c0165010a01b3037b016f018e01bf07670666019c0f6501000867026601670179027602790176012f0165011618650108016501130183016c01730668016c0770036c01250117022501170125016c019e0283056801730168016c016807700129016501bc176501ad0165010b016e010d056e01a3016e04a605a5010205860591022102860121088601210391022403910124010f0178016601670166016b0478018f011d016501b6126501ac037101800175016c0675016c0175016d01050271016d01b2013201b902710220016d010c0188010801a80104026501090185016c0875026c018901800171016d01ac016501081f650101026d018101030385016c011801b0019d0171016d0171018901270277042703770199026d0171019b01890171016d01b823650100018c0295016b0187027d066901720169010f014b0121015702720374037e050f047e0374017e017d0d6b0100166501ad0166018a01930b6a03a9076a0167016601670166016701660167036a01a90102019a0e8b056a0167036601841165011c01650110067b01b3016f0667076601840f65011a0b670179016f017602790176017901040165017a17650108016501130183016c01730668016c0770036c051f01730185019e0283056801730168016c01680670016c011e016501bc176501ad01650105016e010d046e01a60102012301a5096e05a605a50586012105910321098601a50178016602670578018f0131016501b6116501000165010001bd027101800189016c06750168019d0271012002320140013201b902710220016d010c036501130109016c0875026c0189",
	"0180037101200115016501081f650101010c016d018101030385026c01b0019d0171016d0171019b0177019908770199026d017102890171016d01b823650100018c0395017c037d0669010f018b0107014b010f03720274037e050f047e0174017e017201ab01780d6b0100166501ad0166018a0193156a0167016601670166016701660167036a01a90102019a028b0b9a018b056a01670366126501040165011b077b01bf0667076601840c6501260165010b0767016601bf036f017f016f01760379016f01130165011617650108016501130183016c01730668016c0770036c06730185019e0283056801730168016c01680570026c0129016501bc176501260165010b046e01020123028b01070123136e04a6016e01a005a505860591022101a50178016602670578018f011d016501b6126501a201650100010b0371019b016c05750180027101bf011801070127013201b9013201b902710220016d010b012c0109026c0775026c01890180057101bd21650188016501a4016d018101030385026c01b0019d0171016d0171019b0177019908770199026d017102890171016d01b823650100028c0195016b018c017c0187027d0469010f019a028b0107014b037202740d7e017d0178026b01780c6b0100166501ad0166018a0193146a013901670366011a01660167086a0c02056a016703661165017a01650104017f017b017f047b01760667086601840c6501000165010507670166018e017b037f02760379027601b10165017a16650108016501130183016c01730668016c0770036c0673016c019e0283056801730168016c01680570026c0129016501bc176501940165013c036e01a6018b0107019a018b02021e6e05a605a50102018601a0017801660267067801ba186501ac0371011a0175016c0175016c0103011a0171019801b2013201270130013202b9013201b903710120019b0175016c0775026c01890180057101bd01ac01650108206501880165010c016d018101030385026c01b0019d0171016d0171019b0177019908770199026d017102890171016d01b823650100028c0295016b0195016b010d0469010f019a048b0107012104720274087e017401690112026b01780d6b01950100166501ad0166018a0193136a0196013901670366019c011a0167086a0ca9056a016703660184106501bb01650110017b057f017b01bf016605670866019c0d6501920967016f047f027601790376016f012f016501161665010801040113011101830768016c0770036c0673016c019e0283056801730168017501680570026c0129010401bc1765019401650114046e010201230102266e02a601a3036e01a6016e017801660267067801ba17650100016501b8",
	"01bd017101660167019d016c02750180012002b20140023201b901b202b90132018e03710189016c0775016c01890180057101bd01ac24650188016501a4016d018101030385026c01b0019d0171016d0171019b0177019908770199026d017102890171016d01b823650100038c0195046b017c0187010d0154019a068b0107010f016905720274027e027201ab017c0178016b02780e6b01950100166501ad0166018a0196136a019601390167036602840167196a01670366019c106501bb017a011b017b026f027f017b016f0667096601840e6508670171016f037f016f02760479013f010901bb01aa017a156501080165010901110183076801730770036c0673016c019e02830768016c0670026c011e016501bc1765019401650106296e02a601020123019a0123056e01a3016702660167067801ba186501a2026501ac01710167016601030175016c0175017101bf02b201b904b201b901b20132019803710189016c0475016c01850103057101bd01ac036501a222650188016501a4016d0181018001890285026c01b0019d0171016d0171019b0177019908770199026d017102890171016d01b823650100038c0295046b018c0135019a088b014b010f016904740272017d01ab017c0178016b04780f6b01950100166501ad016601120193136a0196013901670366018401820166018a0193176a011a01660167016601840f65017a016501b1066f017b018e0166056709660c65010001650182046701660198017f026f047f016f027601790111010a0211017901160165017a146501420165012b016c019e0183076801730770036c0673016c019e02830668017301680670026c0168012b01650142196501af010e0c6e010d196e0102028b039a018b01a6046e01a30167026601670578011d1d6501ac01bd0171016601810185016c019b017101bf03b903b202b901b201980271011a0103016c0275016c018501030167047101bd01ac036501a224650188016501a4026d0181010302850118016c01b0019d0171016d0171019b0177019908770199026d017102890171016d01b82265010001260105028c0295036b013b0112019a028b019a0307019a028b019a01210169010d03ab0378016b0578116b0105016501ad16650167014d0112026a019301960f6a0196013901670366018401820166018a0193166a0193018a01660167016601840f65017a01650104066f017f01bf016604670a6601920b65010001650105046701660198017b067f016f01760179010a011f01680270010a012f016501221465012e012c011f0170019e0183076801730770036c0673016c019e02830668017301680670016c01750173011f012c012e1965018f010d0a6e010d016e",
	"0112018f01a3176e01a6018b019a018b0123010201a6056e01a30167026601670378013101ba1d650100026501bd027101670189010301660171012001b201b902b201b902b201bf0371010301850175016c0185010301670266027101bd01ac036501a226650188016501a4026d0181014701180147016c011801b0019d0171016d0171019b0177019908770199026d017102890171018101b82165013d01060165010b048c0195046b01230107019a012303350123029a018b01070123066b0478146b011d016501b61565019c016702660167011a028a026a019601930b6a0196013901670366010001820166018a0193166a0196018a01660167016601840f6501bb01650110076f017101660467096601b501000d65018205670179017b016f057f0276017901680173026c017001680109016501bc136501970165012c0173016c019e0183076801730770036c0673016c019e02830668017301680670016c017501700173019f016501971865018f01a00a6e0112018f0278018f156e010d026e0202096e01a30167026601670278011d026501141d6501a2026501ac0471016601670171014001b202b902b201bf037101670189016c01850103016701660167027101bd01ac036501a228650188016501a4026d01810147022301b0016c01b0019d0171016d0171019b0177019908770199026d017102890171018101b41f6501060194026501190131048c0295026b0195016b01230135013b018c023b016b0135039a01231c6b018c016b011d016501b6156501ae01b5016705660267028a036a01930196066a0196018a016601670266016501050166018a0193166a0196018a01660167016601840f6501bb01650109066f017901660567096601840e6501820567016f067f016f017601790176011f0173016c027001680109017a01bc136501970165012c01730168019e0183076801730770036c0673016c019e02830668017301680670026c01680173012c016501971565013c01650114010e013a02a1013a01a104a7016e047801af01a3146e01a301120d6e01a3016702660167013101ba23650101016501ac01bd0120011a0192018401050171014002b201b901bf03710167016601810103016701660371010c0115036501a22a650188016501a4026d018101350218012302b0019d0171016d0171019b01770199027701270156030701270199026d017102890171018101b41d650119013c0265012d01340172010d026b038c0395096b013b0135018b01351e6b017c011d016501b61765019201ae01820105026704660267011a018a0112026a01930196026a0196014d0166016702660100010b0166018a0193166a0196018a01660167016601840f6501160165",
	"012f016f0276036f018e05670a660f6501820567016f017f066f01760179010a011f0168016c0170016c0170011101160165017a14650192016c011f0185019e076801730770036c0673016c019e02830668017301680670016c0170011f017001010165017a1565013c0165011401a605a10302010f010e01120178011201a004a7010d0f6e01a301af027801120c6e01a301670366026501ad23650100026501050100036501ac01710240047101ac01b50105019c02710120017101bd01ac036501a22c650188016501a4036d0135031801230199019d0171016d0171019b01770199017707070199026d017102890171018101b41c65013d0265012d013403720169036b0195028c02952a6b027c011d016501b61b650192016501820105026705660167011a028a026a010e018a016601670266016501380166018a0196166a0196018a01660167016601840f6501160165012f017602790276016f01bf0166016701660267096601b50f6501820567086f01760179010a011f0570017501220165017a14650101019e017001730185026806730770036c0673016c019e0283076803730468017001730168016c01080165017a18650178040e01a001a703a001a1020e01a1010e0302010f040e013a04a701a0016e010d026e01a301af047801af0c6e01a3016701660167019c276501a2056501b4016501ac047101bd01b80465011a017101bd01ac036501a22e650188016501a4036d0103031801230130019d0171016d0171019b0277070701300199026d0171019b01890171010501b41b6501060165012d01340272036901720187056b0195028c0195256b0178027c0178017c0131016501b61f650192016502820105016705660267018a0195016601670266016501920166018c176a0196018a01660167016601840f6501160165012f01760479016f01bf016601670c6601840f6501820567086f01760179010a011f0670012c016501971465010801030183016c09730770036c0673016c019e0283076808730170016c017501430165017a1765010001670195048f01a3016e02a3016e02a0010d01a001a702a001a705a10202010e0102013a030e013a010e0278018f0112016e020d0b6e01a301670166016701842965018804650188016501bd027101bd01a201650100016501b40165010001ac036501a230650188016501a4036d01030147031801b0019d0171016d0171019b0177012702300407013001270199026d0171019b01890171010b01650188196501060165012d0272066901720187036b0178056b03951e6b0178057c0178017c011d016501b62465019201ae01820105026704660167026601b501650192026601120a6a09930196026a0193018a0166",
	"0167016601840f6501160165012f05790176016d0e66106501820567086f01760179010a011f0670016401650197126501a201650115019e02830185017007730770036c06730170029e01830768067301680170026c0175015e016501a21865018401b50466038c01670195048f01a3016e02a3016e030e01a001a702a001a705a10102021201a1023a010e01a1013a01a104a7010d046e01a301670166016701842f650188010002bd01a2096501a232650188016501a4036d010302850118016c01b0019d0171016d0171019b0177019901270530012301770199026d0171019b0189017101050165018818650162016501190172096901720169010d0178026b0178017c02781d6b0178087c0178017c016b01262a65010001ae018201b5046701b50265019203660967011a098a0112026a0196018a01660167016601840f650116016501480179028e0379016d0d66018410650182036701660167086f01760179010a017305700168011301650122126501a80165010c019e018301110285016c0170016804730770026c016807730170019e01830768047302680170046c010c016501a81a6503ba010b0384019c0566038c01670195048f01a3016e01a3016e040e01a004a705a1010e0302010f020e01a1010f01a701a301670166016701843a6502a234650188016501a4036d01030285026c01b0019d0171016d0171019b017701990277042702770199026d0171019b01890181010c019701881865013d0106015701720b6901720169010d017c036b0178067c01780d6b0278016b0178087c0178077c011d016501262d650100016502840365019201660267146604670366019c0f6501a20165012f058e0179016d0d66116501050367016601670176076f01760179010a0173057001680109016501bc126501a801650115019e0183011103850175026c017002680173046801700168016c01680973016801850168077305680270026c01750115016501a82265010001ba010001ba010b0384019c05660167038c038f01780112016e03a3040e01a001a702a002a704a101a701a3018c01660167019c706501880165010c036d01030285026c01b0019d0171016d0171019b0177019908770199026d0171019d019b0181010b016501b417650194016501190f69017201690187010d01af017c0178026b197c0178027c010d0187010d047c0178011d3765010002840382019c0182019c04660b67076601ae1065014901650120018e0145028e0179016d0c660184116501ae046701660198086f0179010a0173057001680113016501bc126501a8016501150103018301110385066c02700468127309680270026c01830115016501a82b65010002ba010001820184019c",
	"018401b50566028c0167018c038f01780112016e03a3040e02a00112036601ae70650188016501a4036d01030285026c01b0019d0171016d0171019b01770199087701890171016d0171019d018901710155013801080197186501ba017d01720f69027202690187020d037c08780d7c02ab0187026901720169037c0131011d016501ad3f65089201650384018201840182019c01820105036601b511650149017a01010498028e0c6613650366016701660198076f017601790111067001680109016501bc126501880165010b018d018301110385086c03701c680170036c010301a4016501a8346503ba01ad0184019c0184019c0666028c0167018c038f01780112016e019501660167011a7365010c036d01030285026c01b0019d0171016d0171019b01770199087701890171016d0171019d01890171016c01090165013e1965010d017213690372036908ab027c08ab036902720469017d017c0131011d01ad016501b6526502920100156501010115010c0298018e01710a6601ae126501920366016701660198016f0976026c0470016801130165012c1265018801650105016d010301830385076c03701c680370016c01030180010c016501883c65010001ba010001ba010b01820284019c05660167018c0166016701660100706501080165011301b70181026d01030285026c01b0019d0171016d0171019b01770199087701890171016d0171019d0170019001680190011501650108166501330194012801690172186908720269087209690187011d036501146a65010103650115010c019801790171086601b51465019c046601710a760175016c0270016c0170017501bc0165017a126501a20165010b0181016d018001830185016c0175066c03701e680185018d016d018001154765010001ba010001ba010b01820184018201b50166716501a80165015501b70371019d0285026c01b0019d0171016d0171019b01770199087701890171016d0171019d0468010c016501a8166501330165012a010d0187336901ab0159016501336e65010103650101012f0248019c056601b51565018405660179017606790176017901110185016c0170016c0170011101160165017a15650105036d01030183076c03701c68017501030380010c016501014f65019271650188016501a401b7019b01b7019b018501890185016c011801b0019d0171016d0171019b01770199087701890171016d0171019d0168019001680175010b016501881665013301650128020d01873069017d018701280114013d0194706501a201010665018401b501660184176504660167087903760183014101680270011101160165017a15650188056d010301830175016c0470016c02701568",
	"0273016801700183010305800101c3650100016501840180016801730268016c01850141011801b0019d0171016d0171019b01770199087701890171016d017101030368018d010b01650188166501330165012a040d01872d69017d0287012a01650114746501010165018804650192186501b504660198087903760103017501700111017901220165017a1565018801b4010c0180046d0180010301830185026c106806730268016c018301b7018d0480018d010c01010188c36501000165010b01710180016c0368036c01b0019d0171016d017101890177019907770127019b0171018101710175011f019001030171010b01650188176501330165012a0187010d02ab0287017d2869027d0387012a01650106946501840466017108790676016f0109017a011618650100010c016d0380036d0180028d0383016c0f6803830103018d0180016d0380028d0180010c0188c565010001650105027101810103016c036801900168019d0171016d0171019d0177019906770268017502b70103019001b7016d0171016d0105016501881765019401140106012a010d0787027d2269047d0187017d0128016501149665056601980179068e0676016f0113016501161a65010101a4010c0780036d0e8d0103018d0680048d010c01150101c76501000165010b047101810103011101900168011f0189026d018101750c68017501b7016d0171036d010b016501881b65012a0b87017d1d69077d01280106013d0194966501ae04660120078e0179067601b10165017a1965018803650115010c1880068d0280010c011503650188c86501b8037101810371016d02030111016c027501680890017502b7026d0171046d018101b41c6501330165010601280b87077d1569047d0169017d012a016501140194986501b504660198018e0145058e0476016f011101bb01aa1c650188036502010115010c0380068d01800e8d010c01150201036501a8cb6501ac0371048102710181026d01800a6d01710181076d010b1e65011902650106012a01280187027d04870d7d1369017d01280106016501949b650184036601710798018e0376016f0116016501aa1e6501080188046503010315010c0115010c018d0380028d010c0115010c03150301046501a80108ce6501ac0171018102710381026d0181016d0181126d010b20650194013303650106012a0128017d018702690b7d106901720169017d0134012d010602650106a1650115010c0698018e0176016f012f016501aa236501a801880965010801a8020101a80108096502a8d1650188016501ac01bd0681146d010c010b0165018821650194010604650119012a012d0128037d0569017d0a69047203690134022d010603650133",
	"0194a4650116050101b802b101650101296505a8086505a8d76501a20265010b01050281146d010c0115026501a225650194010605650306022a0128012a01280169027d08690134042d0219046502060194a46501a20a650104ff65196501b4010b01a401050e6d010c01a4011501b403650101296501940106011901060865021907060119010607650106011901060194b065027aff65186501a201880465010102b408a403010465018801a22f65039401060119010601190c650106031901060294ff65d16501a201881065018801a23a650b94ff65de650888ff65ff65ff65ff65ff65ff65ff65ff65ff65ff65ff65ff65ff65ff65ff658365",
   })
   local bytes=buffer.create(179200)
   local offset=0
   for j=1,#runs,4 do
    local count=tonumber(string.sub(runs,j,j+1),16)
    local start=tonumber(string.sub(runs,j+2,j+3),16)*8+1
    local r,g,b,a=tonumber(string.sub(palette,start,start+1),16),tonumber(string.sub(palette,start+2,start+3),16),tonumber(string.sub(palette,start+4,start+5),16),tonumber(string.sub(palette,start+6,start+7),16)
    local rgba=r+g*256+b*65536+a*16777216
    for k=1,count do buffer.writeu32(bytes,offset,rgba);offset+=4 end
   end
   assert(offset==buffer.len(bytes),"Reel atlas length")
   created:WritePixelsBuffer(Vector2.zero,size,bytes)
  end)
  if not ok and created then created:Destroy() end
  reelInk=ok and created or false
 end
 if not reelInk then return false end
 local print=Instance.new("ImageLabel")
 print.Name="AccessoryStamp"
 print.BackgroundTransparency=1
 print.ImageRectSize=Vector2.new(80,80)
 print.ImageRectOffset=Vector2.new((i-1)*80,0)
 print.ImageContent=Content.fromObject(reelInk)
 scale(print,0,0,1,1)
 print.Parent=host
 return true
end

local framing={
		{1.13,.055,-.068},{1.055,-.043,-.005},{1.11,-.006,.037},
		{1.34,0,-.044},{1.095,-.04,-.025},{1.045,-.031,.031},{1.21,0,-.026},
	}
local function makeRibbon(p,w,room,middle,chip,lip)
	local group=frame(p,"TicketRibbon",night,1)
	scale(group,0,0,1,1)
	group.Visible=false
	local full=math.min(w,10*chip)
	local mx=math.floor(w/2)
	-- Live hero and atlas share their reel crop. Only the centered winner
	-- grows to fill the wider area revealed when the ticket unfolds.
	local mask=frame(group,"Reel",night,1);mask.ClipsDescendants=true
	local belt=frame(mask,"Ribbon",night,1)
	box(belt,0,0,#ticket*chip,chip)
	local hero,heroArt,lens
	local slips={};local visible={}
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
		slip.ClipsDescendants=true
		box(art,0,0,chip,chip)
		local stamp = j~=winner and reelStamp(art,i)
		if not stamp then itemView(art,i) end
		local image=art:FindFirstChild(stamp and "AccessoryStamp" or "SampleAccessory")
		local cfg=framing[i]
		local zoom=cfg[1]
		scale(image,.5-(.5-cfg[2])*zoom,.5-(.5-cfg[3])*zoom,zoom,zoom)
		slip.Visible=false
		if j==winner then
			hero,heroArt=slip,art
			lens=art:FindFirstChild("SampleAccessory")
			slip.ZIndex=2
		end
	end
	local upper,lower=marker(group,true,chip,lip),marker(group,false,chip,lip)
	local center=(winner-.5)*chip
	local finalSize=math.min(room,middle)
	-- Everything in this closure runs on the original physical-opening clock.
	-- The ticket itself becomes the reveal; there is no cloned prize viewport.
	return function(f,feed,t,midY)
		group.Visible=feed>0 or t>0
		if not group.Visible then return 0 end
		local r=f.reel or 0
		local open=feed*(1-t)
		local rw=math.round((full+(middle-full)*t)*(.17+.83*feed))
		local rh=math.round((chip+(room-chip)*t)*(.32+.68*feed))
		local clipY=math.round(midY-rh/2)
		box(mask,math.round((w-rw)/2),clipY,rw,rh)
		local pos=(5.5+(winner-6)*r)*chip
		local shift=math.round(pos)
		belt.Position=UDim2.new(.5,-shift,.5,-chip/2)
		local grow=math.round((middle-chip)*t/2)
		local heroW=chip+2*grow
		if t>0 then
			local art=math.round(chip+(finalSize-chip)*t)
			box(hero,center-heroW/2,-math.round((rh-chip)/2),heroW,rh)
			box(heroArt,math.round((heroW-art)/2),math.round((rh-art)/2),art,art)
			hero.BackgroundTransparency=t
			if lens then
				fitPrize(lens,itemIndex,middle,room,art*.5,art*.5,chip*framing[itemIndex][1],t)
				lens.LightDirection=Vector3.new(.53-.63*t,-.86,.74+.19*t)
				lens.Ambient=C("CCD4E0"):Lerp(C("ADBCCD"),t*.70)
			end
		end
		-- Explicit culling for the clip window: off-screen ViewportFrames must not
		-- depend on ancestor clipping to avoid allocating render passes.
		local edgeL,edgeR=shift-rw*.5,shift+rw*.5
		for j,slip in ipairs(slips) do
			local left=(j-1)*chip
			if j~=winner and t>0 then left+=j>winner and grow or -grow end
			local seen
			if j==winner and t>0 then
				seen=true
			else
				seen=t<1 and left<edgeR and left+chip>edgeL
				if seen and t>0 then slip.Position=UDim2.fromOffset(left,0) end
			end
			if visible[j]~=seen then visible[j]=seen;slip.Visible=seen end
		end
		local stick=math.clamp((open-.65)/.35,0,1)
		upper(mx,clipY,stick,f.landing or 0);lower(mx,clipY+rh,stick,f.landing or 0)
		return rw
	end
end
renderStage=function(w,h)
	panel.BackgroundColor3=night;panel.BackgroundTransparency=1
	local fscale=pref/100
	-- The owner's #9 05:00 frame: a 238x124 slip, x=.50, y=.358.
	-- On a phone, preserve 48px activation areas and steal width before
	-- reducing the name or turning the buttons into a second row.
	local desired=math.clamp(root.AbsoluteSize.X*.385,430,534)*fscale
	local middle=2*math.floor(math.min(w,desired,h*1.92)/2)
	local ox=math.floor((w-middle)/2)
	local footerH=52
	local prizeH=math.min(h,math.max(183,math.round(middle/1.92)))
	local brief=prizeH<=203 or middle<355
	local headH=math.clamp(math.round(prizeH*.321),54,85)
	local room=prizeH-headH-footerH
	local aim=math.round((root.AbsoluteSize.Y+52)*.38-52)-panel.Position.Y.Offset
	local prizeY=math.clamp(math.round(aim-headH-room*.5),0,h-prizeH)
	local midY=prizeY+headH+room*.5
	local y=prizeY+headH+room
	local c=brights[index]
	local metal=index>=5 and (({C("E7A816"),C("9341EA"),C("F57717")})[index-4]) or paints[index]
	local chip=2*math.floor(math.max(36,math.min(w/(w<520 and 4.25 or 7.58),room*.91))/2)
	local lip=math.max(3,math.round(chip*.055))
	local paperH=h-footerH-4
	local housing=edge(panel,"PrizeHousing",C("FFFFFF"),ox,0,middle,paperH,.035)
	local paperFace=facetPaper(housing,middle,paperH,metal)
	scale(paperFace,0,0,1,1)
	local rim=Instance.new("UIStroke")
	rim.Color=C("162332");rim.Transparency=.12;rim.Thickness=2
	rim.LineJoinMode=Enum.LineJoinMode.Miter;rim.Parent=housing
	local top=edge(panel,"OpeningTitle",night,ox,prizeY,middle,headH,1)
	local cap=math.floor((headH-2)*.309)
	local nameH=math.floor((headH-2)*.365)
	local amountH=headH-2-cap-nameH
	local titleInset=middle<345 and 34 or 44
	local kicker=readout(top,"Unboxed","",titleInset,2,middle-titleInset*2,cap,cap,text,Enum.Font.SourceSansBold)
	local itemName=readout(top,"ItemName","",titleInset,2+cap,middle-titleInset*2,nameH,nameH,C("233140"),Enum.Font.SourceSansBold)
	local amountLabel=readout(top,"Amount","",4,2+cap+nameH,middle-8,amountH,amountH,C("076B33"),Enum.Font.SourceSansBold)
	local function resetTitle()
		local entry=pool[itemIndex]
		kicker.Text="YOU UNBOXED.."
		-- Rebind ink on every repeated draw. No text naming a tier, no glow
		-- that could reveal the result in advance during an ordinary opening.
		itemName.TextColor3=registerInks[entry[2]]
		if not active("Opening") then rim.Color=registerInks[entry[2]] end
		itemName.Text=entry[1].." (×"..compact(quantity)..")"
		amountLabel.RichText=true;amountLabel.TextColor3=C("066F35")
		amountLabel.Text=comma(quote())..' mock CASE-BUX'
	end
	resetTitle()
	-- Give the hardware the space formerly used by the tier title.
	local bx,by,bw,bh=ox+1,6,middle-2,paperH-12
	local bench
	if not instant then
		bench=frame(panel,"ModelBench",ink,1)
		box(bench,bx,by,bw,bh)
	end
	local isOpening=active("Opening")
	local pose,setLight
	if isOpening then pose,setLight=mountCase(bench,index,true,true,function() return active("Opening") end,true) end
	local renderRibbon=not instant and makeRibbon(panel,w,room,middle,chip,lip)
	local particles=not instant and glowFx(panel,metal,index)
	local swapPrize
	if instant then
		local oldTitle=panel:FindFirstChild("Name")
		if oldTitle then oldTitle.Visible=false end
		box(housing,ox,prizeY,middle,prizeH)
		local hero=frame(panel,"Preview"..winner,ink,1)
		hero.ClipsDescendants=true
		box(hero,ox,prizeY+headH,middle,room)
		local art=frame(hero,"Art",ink,1)
		local size=math.min(room,middle)
		box(art,math.round((middle-size)/2),math.round((room-size)/2),size,size)
		local vp,shown
		swapPrize=function()
			if shown==itemIndex then return end
			shown=itemIndex
			-- One synchronous rebind. Same ViewportFrame, camera and card,
			-- with exactly the winning crop and key light of a normal opening.
			vp=itemView(art,itemIndex,vp)
			fitPrize(vp,itemIndex,middle,room,size*.5,size*.5)
			vp.LightDirection=Vector3.new(-.10,-.86,.93)
			vp.Ambient=C("CCD4E0"):Lerp(C("ADBCCD"),.70)
		end
	end
	local footer=edge(panel,"Result",night,ox,y,middle,footerH,1)
	local phaseLabel
	local dismiss=cross(panel,"CloseCases",ox+middle-48,prizeY,C("FAFAFA"),text,close)
	dismiss.BackgroundTransparency=1
	local closeLines=dismiss:GetChildren()
	local function apply(f)
		local reveal=f.reduced and (f.reward>.5 and 1 or 0) or (f.settle or 0)
		local open=f.reduced and reveal or math.clamp((f.reelFrame or 0)/.125,0,1)
		local feed=open*open*(3-2*open)
		local moving=feed<1 and reveal==0
		bench.Visible=moving
		if moving and pose then
			local j=math.round((f.shake or 0)*(1+index*.41))
			local pulse=f.light or 0
			box(bench,bx+j,by+math.round(bh*.05*feed),bw,bh)
			local art=bench:FindFirstChild("AuthoredCase") or bench:FindFirstChild("CaseModel")
			if art then
				art.ImageTransparency=feed
				art.Ambient=C("9AA7B8"):Lerp(metal:Lerp(white,.64),pulse*.9)
				art.LightDirection=Vector3.new(.56-pulse*1.15,-.84-.17*pulse,.8+.18*pulse)
			end
			pose(f)
			setLight(pulse,c:Lerp(white,.35))
		end
		-- Feed the belt out of the hinge and fold the *same* white facets to
		-- a narrow raceway. The winner settles on that axis, not a new panel.
		local reelY=math.round((by+bh*.5)*(1-feed)+midY*feed)
		local rw=renderRibbon(f,feed,reveal,reelY)
		local raceH=chip+2*lip
		local raceY=midY-raceH*.5
		local paperY=math.round(raceY*feed*(1-reveal)+prizeY*reveal)
		local extent=math.round((paperH+(raceH-paperH)*feed)*(1-reveal)+prizeH*reveal)
		local span=math.max(middle,rw)
		box(housing,math.round((w-span)/2),paperY,span,extent)
		rim.Thickness=feed==1 and reveal<.5 and 1 or 2
		if reveal>0 then particles(f,w*.5,midY,math.min(room*1.4,bw),room)
		else particles(f,bx+bw*.5,by+bh*.55,bw,bh) end
		top.Visible=reveal>0
		itemName.TextTransparency=1-math.clamp((reveal-.30)/.58,0,1)
		kicker.TextTransparency=1-math.clamp((reveal-.19)/.65,0,1)
		amountLabel.TextTransparency=1-math.clamp((reveal-.40)/.54,0,1)
		if reveal<1 and active("Opening") then
			box(footer,ox,h-footerH,middle,footerH)
			dismiss.BackgroundTransparency=.18;dismiss.BackgroundColor3=night
			box(dismiss,ox+middle-48,h-footerH+2,48,48)
			if phaseLabel and feed>.52 then phaseLabel.Text="Preview only  ·  No charge" end
		else
			box(footer,ox,y,middle,footerH)
			dismiss.BackgroundTransparency=1
			box(dismiss,ox+middle-48,prizeY,48,48)
		end
		for _,line in closeLines do
			if line.Name=="CloseLine" then line.BackgroundColor3=reveal<1 and white or text end
		end
	end
	-- Reuse the artwork through confirmation. Narrow it only as needed to
	-- expose a separate, full-height checkbox target beside the accessory.
	local function result(fresh)
		footer:ClearAllChildren();phaseLabel=nil
		resultVersion+=1
		local k,token=receipt,resultVersion
		local entry=pool[itemIndex]
		local value,amount=quote(),comma(quote())
		local confirm=state=="Confirm"
		local checkW=math.clamp(math.floor(middle*.49),124,186)
		local b=prizeBounds[itemIndex]
		local area=math.min(math.ceil(room*b[3]/b[4]),middle-checkW-2*math.ceil(middle*.05)-8)
		local checkX=math.floor((middle+area+8-checkW)*.5)
		local hero=panel:FindFirstChild("Preview"..winner,true)
		local model=hero and hero:FindFirstChild("SampleAccessory",true)
		if model then
			local s=math.min(room,middle)
			if confirm then
				-- Leave a gutter on either side of the centered confirmation pair.
				fitPrize(model,itemIndex,area,room,s*.5+checkX-8-area*.5-middle*.5,s*.5)
			elseif instant then
				-- The instant viewport is retained when cancelling a sale.
				fitPrize(model,itemIndex,middle,room,s*.5,s*.5)
			end
		end
		local sold,kept,equipped=state=="Sold",state=="Kept",state=="Equipped"
		-- The heading owns the amount and quantity. Restore it in place on
		-- cancel and reflow, without remounting the chosen object.
		resetTitle()
		local dollars=C("056436")
		local function valid(expected)
			return active(expected) and receipt==k and resultVersion==token and stampReceipt~=k
				and footer.Parent==panel and itemIndex==ticket[winner] and entry==pool[itemIndex] and value==quote()
		end
		if sold or kept or equipped then
			local title=sold and ("+"..amount.." CASE-BUX") or equipped and "EQUIPPED" or "KEPT"
			local note=sold and "Mock sale  ·  Balance unchanged" or equipped and "Preview only  ·  Avatar unchanged" or "Preview only  ·  Nothing saved"
			if sold then
				-- The quote becomes one green payout below the artwork. Leave
				-- the accessory, name, and quantity exactly where they were.
				amountLabel.Text=""
				local shift=math.floor(amountH*.5)
				box(kicker,titleInset,2+shift,middle-titleInset*2,cap)
				box(itemName,titleInset,2+cap+shift,middle-titleInset*2,nameH)
			end
			local topH=math.min(31,footerH-20)
			local line=readout(footer,"Payout",title,8,0,middle-16,topH,brief and 25 or 29,dollars,Enum.Font.SourceSansBold)
			readout(footer,"ReceiptNote",note,7,topH-1,middle-14,footerH-topH-1,brief and 16 or 17,C("364654"))
			if equipped then
				-- Fit the prize to a temporary block bust *inside its own viewport*.
				-- The avatar, Backpack, item data and wallet are never touched.
				local target=panel:FindFirstChild("Preview"..winner,true)
				local vp=target and target:FindFirstChild("SampleAccessory",true)
				if vp and vp.CurrentCamera and not vp:FindFirstChild("PreviewFitting") then
					scale(vp,0,0,1,1) -- Uncrop the reel for the fitted mannequin.
					local bust=Instance.new("Model");bust.Name="PreviewFitting";bust.Parent=vp
					local function block(color,x,y,z,sx,sy,sz,tilt,round)
						local p=Instance.new("Part");p.Name="Display block"
						p.Anchored=true;p.CastShadow=false;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
						p.Size=Vector3.new(sx,sy,sz)
						if round then p.Shape=Enum.PartType.Cylinder end
						p.CFrame=CFrame.new(x,y,z)*CFrame.Angles(0,0,tilt or 0)
						p.Color=color;p.Material=Enum.Material.SmoothPlastic
						p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=bust
					end
					-- Center of head, radius, camera half-height, gaze target for
					-- each local fixture. Front points toward +Z in this viewport.
					local fit=({
						{0,-1.24,0,1.04,2.60,-.96}, {0,-.51,-1.28,1.21,2.55,-.94},
						{0,-.22,0,1.00,2.56,-.48}, {0,-1.45,0,1.10,2.62,-1.08},
						{0,-.51,-1.10,1.08,2.42,-.82}, {0,1.02,-.74,.64,2.35,-.02},
						{-2,2.17,-.66,.95,3.06,.78},
					})[itemIndex]
					local x,hy,z,u=fit[1],fit[2],fit[3],fit[4]
					local face=C("F7CA54")
					local jersey=C("1878C4")
					local function piece(col,dx,dy,dz,dxs,dys,dzs,a,cyl)
						block(col,x+dx*u,hy+dy*u,z+dz*u,dxs*u,dys*u,dzs*u,a,cyl)
					end
					piece(face,0,0,0,1.87,2,2,math.pi/2,true)
					for _,side in {-1,1} do
						piece(ink,side*.32,.12,.958,.105,.225,.073)
						piece(ink,side*.255,-.35,.972,.203,.07,.07,side*.47)
						piece(jersey,side*1.61,-1.87,-.10,.77,1.72,1.09)
					end
					piece(ink,0,-.393,1,.39,.072,.05)
					piece(jersey,0,-2.20,-.1,2.36,2.40,1.23)
					piece(C("104F98"),0,-1.095,-.1,1.31,.25,1.32)
					if itemIndex==7 then
						-- The lantern hangs from the raised hand, not the head.
						piece(face,1.94,-.80,.69,.82,.59,.69)
						piece(jersey,1.65,-1.29,.45,.60,.99,.61,-.4)
					end
					local cam=vp.CurrentCamera
					local focus=Vector3.new(x*.53,fit[6],z*.55)
					local eye=Vector3.new(.28,.165,1).Unit*(fit[5]/math.tan(math.rad(cam.FieldOfView/2)))
					cam.CFrame=CFrame.lookAt(focus+eye,focus)
				end
			end
			if sold then
				-- A coral overprint on the existing hero, not a replacement
				-- image. Fit the rotated box even in the shallowest landscape.
				local width=math.floor(math.min(middle*.44,room*1.04,215))
				local height=math.clamp(math.floor(width*.239),16,49)
				local cy=prizeY+headH+room*.5
				local stamp=edge(panel,"SoldStamp",C("CE3538"),math.round((w-width)*.5),math.round(cy-height*.5),width,height)
				stamp.ZIndex=7;stamp.Rotation=45
				local mark=readout(stamp,"SoldLabel","SOLD",0,0,width,height,math.floor(height*1.02),C("FFFFFF"),Enum.Font.SourceSansBold)
				scale(mark,.025,0,.95,1)
				if fresh and not reduced() then
					local pos,size=stamp.Position,stamp.Size
					local sw,sh=math.round(width*1.11),math.round(height*1.11)
					box(stamp,math.round((w-sw)*.5),math.round(cy-sh*.5),sw,sh)
					stamp.Rotation=36;stamp.BackgroundTransparency=.26
					tween(stamp,{Position=pos,Size=size,Rotation=45,BackgroundTransparency=0},.14)
					if middle>=352 then
						-- Keep the payout numerals steady and clear even on a
						-- dropped frame. The little brass flecks carry the motion.
						for i=1,3 do
							local fleck=edge(footer,"Change",i==2 and C("F99C1E") or C("EBC13A"),middle-54,23,5,8)
							fleck.Rotation=13*i
							tween(fleck,{Position=UDim2.fromOffset(middle-49+i*10,3+2*i*i),Rotation=i*71,BackgroundTransparency=1},.25+i*.075)
						end
					end
				end
			end
			if fresh and not reduced() then
				local pos=line.Position
				line.Position=UDim2.fromOffset(8,-5);line.TextTransparency=.4
				tween(line,{Position=pos,TextTransparency=0},.19)
			end
			return
		end
		-- Keep the slim 2019/20 action strip, independent of its full 48px
		-- touch target. Dark ink preserves legibility on lightly dyed stock.
		local faceH=math.clamp(math.round((headH+room+footerH)*.115),UIS.TouchEnabled and 33 or 27,38)
		local cy=math.floor((48-faceH)/2)+2
		local function action(n,title,x,width,bg,fg,fn,sz)
			local b=button(footer,n)
			box(b,x,math.floor((footerH-48)/2),width,48)
			local face=edge(b,"Face",bg,0,cy,width,faceH)
			edge(face,"KeyEdge",ink,0,faceH-2,width,2,.79)
			local cap=readout(b,"Caption",title,2,cy-1,width-4,faceH,sz,fg,Enum.Font.SourceSansBold)
			local over=false
			local function touch(pressed)
				local off=pressed and not reduced() and 2 or 0
				local nextColor=pressed and bg:Lerp(ink,.085) or over and bg:Lerp(sheet,.16) or bg
				tween(face,{Position=UDim2.fromOffset(0,cy+off),BackgroundColor3=nextColor},pressed and .055 or .105)
				tween(cap,{Position=UDim2.fromOffset(2,cy-1+off)},pressed and .055 or .105)
			end
			b.MouseEnter:Connect(function() over=true;if b.Active then touch(false) end end)
			b.MouseLeave:Connect(function() over=false;if b.Active then touch(false) end end)
			b.InputBegan:Connect(function(input)
				if b.Active and (input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch) then touch(true) end
			end)
			b.InputEnded:Connect(function() if b.Active then touch(false) end end)
			b.Activated:Connect(fn)
			return b,face
		end
		local inset=math.clamp(math.floor(middle*.033),5,23)
		local gap=math.clamp(math.floor((middle-252)*.064+4),4,27)
		local half=math.floor((middle-2*inset-gap)/2)
		local keySize=math.clamp(math.floor(faceH*.76),18,25)
		local onColor=ink
		if confirm then
			kicker.Text="MOCK SALE  ·  100% RAP  ·  NO FEE"
			amountLabel.Text='<font color="#6B1E29">Sell for </font><font color="#056436">'..amount..' CASE-BUX</font><font color="#6B1E29">?</font>'
			-- A request to stop asking is local to this quote. Do not change
			-- Settings until an armed, current sale is actually accepted.
			local noAsk,armed=noAskReceipt==k,false
			local check=button(footer,"DontAskAgain")
			box(check,checkX,-math.floor(room/2)-24,checkW,48)
			local tile=edge(check,"CheckBox",C("314B5F"),0,14,20,20)
			local clear=edge(tile,"Unchecked",sheet,2,2,16,16)
			local tickA=edge(tile,"Tick",white,3,10,8,3);tickA.Rotation=44
			local tickB=edge(tile,"Tick",white,7,8,12,3);tickB.Rotation=-48
			local label=readout(check,"Caption","Don't ask again",26,4,checkW-26,24,brief and 16 or 19,text,Enum.Font.SourceSansBold,left)
			readout(check,"Hint","Change in Settings",26,25,checkW-26,17,brief and 13 or 15,mid,Enum.Font.SourceSansSemibold,left)
			local function paintCheck()
				check:SetAttribute("Checked",noAsk)
				clear.Visible=not noAsk;tickA.Visible=noAsk;tickB.Visible=noAsk
				tile.BackgroundColor3=noAsk and C("126748") or C("314B5F")
				label.TextColor3=noAsk and C("105C41") or text
			end
			paintCheck()
			check.Activated:Connect(function()
				if not valid("Confirm") or check.Parent~=footer then return end
				noAsk=not noAsk;noAskReceipt=noAsk and k or nil;paintCheck()
				soundMotion("catchA",noAsk and 1.16 or .91,.11)
			end)
			-- The entire SELL hit area maps to CANCEL (left). Confirm is
			-- across the divide on the right, delayed, and receipt-bound.
			action("CancelSale","CANCEL",inset,half,C("D1E0EC"),C("142E42"),function()
				if not valid("Confirm") then return end
				state="Reward";event();showReward()
			end,keySize)
			local danger=C("FF7977")
			local sell,face=action("ConfirmSale","CONFIRM SALE",middle-inset-half,half,danger,onColor,function()
				if valid("Confirm") and armed then award("Quicksold",k,token,value,noAsk) end
			end,keySize)
			sell.Active=false;sell.Selectable=false;face.BackgroundColor3=C("D7C5C4")
			task.delay(.32,function()
				if not valid("Confirm") or sell.Parent~=footer then return end
				armed=true;sell.Active=true;sell.Selectable=true
				tween(face,{BackgroundColor3=danger},.08)
			end)
		else
			local function ready() return valid("Reward") end
			local costOK=balance>=costs[index]
			local side=half-gap
			local againW=math.clamp(math.round(side*.56),48,math.max(48,side-48))
			local equipW=math.clamp(math.round(side*.535),48,math.max(48,side-48))
			local rightStart=middle-inset-half
			local repeatLabel=if not costOK then "LOW FUNDS" elseif againW<96 then "OPEN" else "OPEN AGAIN"
			local again=action("OpenAgain",repeatLabel,inset,againW,costOK and C("7EBEFF") or C("CCD5DC"),onColor,function()
				if not ready() or balance<costs[index] or (not instant and awaitingModel(index)) then return end
				stampReceipt=k
				sf:SetAttribute("MockReopenFrom",k)
				if instant then
					-- No rebuild, close, yield, debounce, replay or animation controller.
					-- Keep the four buttons, keyboard focus, title and stage mounted.
					nextSample(true)
					resultVersion+=1
					k,token=receipt,resultVersion
					entry=pool[itemIndex];value=quote();amount=comma(value)
					swapPrize();resetTitle();event();instantCue()
					return
				end
				state="Select";start()
			end,keySize)
			again.Active=costOK;again.Selectable=costOK
			action("Quicksell",saleConfirmEnabled() and "SELL…" or "SELL",inset+againW+gap,side-againW,C("FF8C86"),onColor,function()
				if not ready() then return end
				if saleConfirmEnabled() then
					noAskReceipt=nil
					state="Confirm";event();showReward()
				else
					award("Quicksold",k,token,value)
				end
			end,keySize)
			action("Equip","EQUIP",rightStart,equipW,C("92D29D"),onColor,function()
				if ready() then award("Equipped",k,token,value) end
			end,keySize)
			action("Keep","KEEP",rightStart+equipW+gap,side-equipW,C("CFBBF6"),onColor,function()
				if ready() then award("Kept",k,token,value) end
			end,keySize)
		end
	end
	showReward=function(fresh)
		if instant then swapPrize()
		else apply(latest or OpeningMotion.Sample(index,OpeningMotion.Duration(index,false),false)) end
		result(fresh)
	end
	if isOpening then
		-- The single register switch bypasses the whole sequence. No in-flight skip.
		local band=edge(footer,"OpeningKey",night,0,2,middle-52,48,.18)
		phaseLabel=readout(band,"Phase",locks[index],6,0,middle-64,48,brief and 16 or 19,white,Enum.Font.SourceSansSemibold)
		applyFrame=apply
		apply(latest or OpeningMotion.Sample(index,0,reduced()))
	else
		showReward()
	end
end


award=function(disposition,k,source,quoted,noAsk)
	-- One local acknowledgment per presentation. There is no wallet, inventory,
	-- server or purchase operation. Never use animation completion as a second grant.
	local sale=disposition=="Quicksold"
	local confirmed=sale and state=="Confirm"
	if sale and not confirmed and saleConfirmEnabled() then return end
	if not active(confirmed and "Confirm" or "Reward") or source~=resultVersion then return end
	if receipt~=k or stampReceipt==k or itemIndex~=ticket[winner] or quote()~=quoted then return end
	stampReceipt=k
	if confirmed and noAsk then setSaleConfirmEnabled(false) end
	local nextState=sale and "Sold" or disposition=="Equipped" and "Equipped" or "Kept"
	state=nextState
	halt()
	sf:SetAttribute("MockDisposition",disposition.." #"..k)
	sf:SetAttribute("MockPayout",sale and quoted or 0)
	soundMotion(sale and "sold" or "kept",disposition=="Equipped" and 1.27 or 1,sale and .43 or .32)
	event();showReward(true)
	task.delay(sale and 1.20 or disposition=="Equipped" and 1.10 or .70,function()
		if not active(nextState) or receipt~=k or stampReceipt~=k then return end
		state="Select";oddsOpen=false;rebuild()
	end)
end
start=function()
	if not active("Select") or balance<costs[index] then return end
	if instant then
		halt();sf:SetAttribute("MockReopenFrom",0)
		nextSample(false)
		oddsOpen=false;state="Reward"
		rebuild();instantCue()
		return
	end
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
	local again=sf:GetAttribute("MockReopenFrom")==receipt and receipt~=0
	halt();nextSample(false)
	if not again then sf:SetAttribute("MockReopenFrom",0) end
	oddsOpen=false;state="Opening"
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

-- Inventory I2. Video 7/8's compact paper gallery and fixed footer, with a
-- denser grid and selection actions kept clear of the accessory silhouettes.
local RarityBackdrop=(function()
-- RarityBackdrop / I2 / Ticket Deck
-- One paper pattern, eight treatments. No assets to upload. A shared clock
-- drives only on-screen stock; no perpetual tweens, per-card events or tasks.
local RarityBackdrop = {}
local Service = game:GetService("RunService")
local Tile = {}
local Clock = {}
Tile.__index = Tile
Clock.__index = Clock
local hex = Color3.fromHex
local white = hex("FFFFFF")
local full = UDim2.fromScale(1,1)
local palette = {
	hex("8EBEF0"), hex("93D6A6"), hex("F2989D"), hex("F4D987"),
	hex("D8BE7D"), hex("C4A2EB"), hex("F4AF78"), hex("17181D")
}
RarityBackdrop.Colors = palette
local ivory, gold, violet, silver = hex("FFFADE"), hex("FFE59B"), hex("ECD6FF"), hex("C9D7FA")
-- Shadow and light are drawn into shared local plates only once, not per item.
-- The main fold intersects the side return at 34% across and 53% down.
local plates = {}
local function plate(dark)
	local id = dark and 2 or 1
	if plates[id]~=nil then return plates[id] end
	local image
	local ok = pcall(function()
		local n = 144
		local dim = Vector2.new(n,n)
		image = assert(game:GetService("AssetService"):CreateEditableImage({Size=dim}))
		local pixels = buffer.create(n*n*4)
		for iy=0,n-1 do
			local y = (iy+.5)/n
			for ix=0,n-1 do
				local x = (ix+.5)/n
				local u,v = x-.34,y-.53
				local under = v>=0
				local spine = u + (under and .45 or .52)*v
				local left = v > .74*u and spine<0
				local right = x+.59*y>1.31
				local shine = math.max(0,1-2.6*(x-.59)^2-2.4*(y-.31)^2)^2
				local depth
				if left or right then
					depth = (dark and -.29 or -.134) + .031*shine
				else
					local flap = spine<0
					if dark then
						depth = (flap and .125 or under and .075 or .01) + .067*shine
					else
						depth = (flap and .078 or under and 0 or .027) + .133*shine
					end
				end
				local rgb = depth<0 and (dark and 0x090505 or 0x23160E) or 0xFFFFFF
				buffer.writeu32(pixels,4*(iy*n+ix),rgb+16777216*math.round(math.abs(depth)*255))
			end
		end
		image:WritePixelsBuffer(Vector2.new(0,0),dim,pixels)
		plates[id] = {image=image,content=Content.fromObject(image)}
	end)
	if not ok then
		if image then image:Destroy() end
		plates[id]=false
	end
	return plates[id]
end
local function piece(parent,name,c,opacity)
	local f=Instance.new("Frame")
	f.Name=name
	f.Size=full
	f.BorderSizePixel=0
	f.BackgroundColor3=c
	f.BackgroundTransparency=1-opacity
	f.Active=false
	f.Parent=parent
	return f
end
local function stops(points)
	local keys=table.create(#points)
	for k,p in ipairs(points) do
		keys[k]=NumberSequenceKeypoint.new(p[1],p[2])
	end
	return NumberSequence.new(keys)
end
-- No image memory/permission? Preserve the angled cuts rather than reverting
-- to flat swatches. These gradients remain stationary, including at low motion.
local cutEdges = stops({{0,0},{.252,0},{.259,1},{.779,1},{.786,0},{1,0}})
local cutTop = stops({{0,.10},{.362,.12},{.37,.72},{.64,.84},{1,1}})
local cutLight = stops({{0,1},{.64,1},{.65,.46},{1,.02}})
local function fold(p,n,tint,opacity,angle,mask)
	local layer=piece(p,n,tint,opacity)
	local cut=Instance.new("UIGradient")
	cut.Rotation=angle
	cut.Transparency=mask
	cut.Parent=layer
	return layer
end
local function printStock(t,dark)
	local image=plate(dark)
	if image then
		if not t.imprint then
			local label=Instance.new("ImageLabel")
			label.Name="PaperCut"
			label.Size=full
			label.BackgroundTransparency=1
			label.BorderSizePixel=0
			label.Active=false
			label.Parent=t.root
			t.imprint=label
		end
		t.imprint.ImageContent=image.content
		t.imprint.Visible=true
		if t.folds then t.folds.group.Visible=false end
		return t.imprint
	end
	if not t.folds then
		local group=piece(t.root,"PaperCut",white,0)
		t.folds={
			group=group,
			side=fold(group,"Return",hex("0E1623"),.15,31,cutEdges),
			top=fold(group,"Fold",white,.12,28,cutTop),
			plane=fold(group,"Face",white,.11,-56,cutLight)
		}
	end
	t.folds.side.BackgroundTransparency=dark and .62 or .85
	t.folds.top.BackgroundTransparency=dark and .87 or .88
	t.folds.plane.BackgroundTransparency=dark and .895 or .89
	t.folds.group.Visible=true
	if t.imprint then t.imprint.Visible=false end
	return t.folds.group
end
-- Per-tier material recipe: seconds per pass, opacity, tint, angle, profile,
-- particle tint. The two-strand foil belongs only to the highest gold stock.
local satin = stops({{0,1},{.19,1},{.50,0},{.81,1},{1,1}})
local edge = stops({{0,1},{.29,1},{.46,.65},{.515,0},{.62,.87},{1,1}})
local ribbon = stops({{0,1},{.28,.99},{.397,.21},{.468,.77},{.568,0},{.76,.98},{1,1}})
local silverLine = stops({{0,1},{.32,1},{.47,.80},{.528,0},{.62,.86},{.76,1},{1,1}})
local materials = {
	{9.35,.080,hex("E1F1FF"),25,satin},
	{8.75,.102,hex("E8FFF2"),29,satin},
	{8.05,.117,hex("FFF2E7"),22,satin},
	{7.50,.144,hex("FFFEE3"),24,edge},
	{7.05,.231,ivory,28,edge,ivory},
	{7.25,.211,violet,-31,satin,hex("FFF1FF")},
	{6.20,.287,hex("FFF1A1"),24,ribbon,ivory},
	{9.90,.164,silver,21,silverLine,hex("ECF6FF")}
}
local function motes(p)
	local dots={}
	for i=1,2 do
		local d=piece(p,"Mote"..i,white,0)
		d.Visible=false
		d.Size=UDim2.fromOffset(i==1 and 3 or 2,i==1 and 3 or 2)
		d.AnchorPoint=Vector2.new(.5,.5)
		local round=Instance.new("UICorner")
		round.CornerRadius=UDim.new(.5,0)
		round.Parent=d
		dots[i]=d
	end
	return dots
end
local function sample(t,elapsed)
	local tier,m=t.tier,t.material
	t.phase=(t.phase+elapsed/m[1])%1
	local q=t.phase
	local shift=q*2.28-1.14
	t.gradient.Offset=Vector2.new(shift,0)
	if m[6] then
		local pulse=.5+.5*math.sin(6.283185*(q*2+t.seed))
		t.foil.BackgroundTransparency=1-m[2]*(.71+.29*pulse)
		if tier==6 or tier==7 then
			t.aura.BackgroundTransparency=1-(tier==6 and .108 or .071)*pulse
		end
		for i,d in ipairs(t.dots) do
			local p=(q*2 + i*.417 + t.seed)%1
			local span=tier==8 and .32 or .48
			if p<span then
				local v=p/span
				local x=(i==1 and .131 or .800)+.071*t.seed
				local y=(i==1 and .70 or .47)-.164*v+.031*t.seed
				d.Position=UDim2.fromScale(x,y)
				d.BackgroundTransparency=1-(i==1 and .72 or .58)*math.sin(v*math.pi)^2
				if not d.Visible then d.Visible=true end
			elseif d.Visible then d.Visible=false end
		end
	end
end
local function pose(t,still)
	t.foil.Visible=not still
	if t.aura then t.aura.Visible=not still and (t.tier==6 or t.tier==7) end
	if t.dots then for _,d in ipairs(t.dots) do d.Visible=false end end
	if not still then sample(t,0) end
end
function Tile:hover(on)
	if self.dead then return end
	self.face.BackgroundColor3=on and palette[self.tier]:Lerp(white,self.tier==8 and .04 or .09) or palette[self.tier]
end
function Tile:bind(tier,id)
	if self.dead or (self.tier==tier and self.id==id) then return end
	local m=assert(materials[tier],"Unknown rarity stock")
	if not self.paper or (self.tier==8)~=(tier==8) then
		self.paper=printStock(self,tier==8)
	end
	self.tier,self.id,self.material=tier,id,m
	-- A deterministic phase per stack avoids a synchronized grid-wide flash.
	local seed=tonumber(id)
	if not seed then
		seed=0
		for i=1,#id do seed=(seed*31+string.byte(id,i))%10007 end
	end
	self.seed=(seed*.61803398875)%1
	self.phase=(self.seed+.071*tier)%1
	self:hover(false)
	self.foil.BackgroundColor3=m[3]
	self.foil.BackgroundTransparency=1-m[2]
	self.gradient.Rotation=m[4]
	self.gradient.Transparency=m[5]
	if tier==6 or tier==7 then
		if not self.aura then
			self.aura=piece(self.root,"Iridescence",white,0)
			self.aura.ZIndex=2
		end
		self.aura.BackgroundColor3=tier==6 and hex("A54DFE") or gold
	end
	if m[6] then
		self.dots=self.dots or motes(self.root)
		for _,d in ipairs(self.dots) do d.BackgroundColor3=m[6];d.ZIndex=3 end
	end
	pose(self,not self.visible or self.owner.isReduced())
end
local tickInterval=1/24
local function step(c,dt)
	c.elapsed+=dt
	if c.elapsed<tickInterval then return end
	local delta=c.elapsed
	c.elapsed=0
	local still=c.isReduced()
	if still~=c.still then
		c.still=still
		for t in pairs(c.active) do pose(t,still) end
	end
	if still then return end
	for t in pairs(c.active) do sample(t,delta) end
end
function Tile:setVisible(visible)
	if self.dead or self.visible==visible then return end
	self.visible=visible
	local c=self.owner
	if visible then
		c.active[self]=true
		local still=c.isReduced()
		if still~=c.still then
			c.still=still
			for other in pairs(c.active) do pose(other,still) end
		else
			pose(self,still)
		end
		if not c.connection then
			c.elapsed=0
			c.connection=Service.RenderStepped:Connect(function(dt) step(c,dt) end)
		end
	else
		c.active[self]=nil
		pose(self,true)
		self:hover(false)
		if not next(c.active) and c.connection then
			c.connection:Disconnect()
			c.connection=nil
		end
	end
end
function Tile:destroy()
	if self.dead then return end
	self:setVisible(false)
	self.dead=true
	self.owner.tiles[self]=nil
	self.root:Destroy()
end
function Clock:mount(face,tier,id)
	local t=setmetatable({owner=self,face=face,visible=false},Tile)
	t.root=piece(face,"RarityStock",white,0)
	t.root.ZIndex=1
	t.foil=piece(t.root,"Foil",white,0)
	t.foil.ZIndex=2
	t.gradient=Instance.new("UIGradient")
	t.gradient.Name="Catchlight"
	t.gradient.Parent=t.foil
	self.tiles[t]=true
	t:bind(tier,id)
	return t
end
function Clock:clear()
	for t in pairs(self.tiles) do t:destroy() end
end
function RarityBackdrop.new(isReduced)
	return setmetatable({active={},tiles={},elapsed=0,isReduced=isReduced,still=isReduced()},Clock)
end
return RarityBackdrop

end)()
local function installInventory()
	local rarityFx=RarityBackdrop.new(reduced)
	local function stressOn() return RS:IsStudio() and sf:GetAttribute("InventoryStress")==true end
	local stress=stressOn()
	local data=InventoryModel.new(stress)
	local inv=inventorySurface
	local stage=frame(root,"InventoryStudio",ink,1)
	stage.Visible=false;stage.ZIndex=12;scale(stage,0,0,1,1)
	local board=frame(stage,"InventoryPanel",C("253042"),1)
	board.Active=true
	local mono=C("293340")
	local black=C("131B2A")
	local snow=C("FFFFFF")
	local coral=C("FF9488")
	local blue=C("96AFED")
	local mint=C("84E4A0")
	local ice=C("E4EBF4")
	local bold,body=Enum.Font.SourceSansBold,Enum.Font.SourceSansSemibold
	local stock=RarityBackdrop.Colors
	local ownNames={"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate","Unobtainable"}
	local variant1={C("35AE78"),C("39B5E4"),C("107CB3"),C("FF663B"),C("ED566B"),C("3F8AFF"),C("AB82FF")}
	local variant2={C("F3685B"),C("F6BC53"),C("AE90FB"),C("BF72FF"),C("57BCA4"),C("FF965A"),C("56DFDF")}
	local order={"Recent","Name","Quantity","Value","Lowest","RAP"}
	local headings={Recent="Recent",Name="Name",Quantity="Amount",Value="Highest price",Lowest="Lowest price",RAP="Stack RAP"}
	local filters={"All","Equipped","Locked","Unlocked","Duplicates",1,2,3,4,5,6,7,8}
	local query,sortBy,filter="","Recent","All"
	local multi,pop,offer,skipFuture=false,nil,nil,false
	local ui,vis,tiles={},{},{}
	local area,msgSerial="",0
	local paint,construct,showSale,showList,ask,refresh,selectRow,notice,exitBulk,doneSale
	local lastGalleryTick=-math.huge
	local function sound(cue)
		cue=cue or "tick"
		if cue=="sold" then soundMotion("sold",1.12,.49)
		elseif cue=="amount" or cue=="tick" or cue=="select" or cue=="filter" then
			local now=os.clock()
			if now-lastGalleryTick<.052 then return end
			lastGalleryTick=now
			local pitch=cue=="amount" and 1.25 or cue=="filter" and 1.04 or 1.12
			soundMotion("tick",pitch,.31)
		elseif cue=="kept" then soundMotion("kept",1.15,.38)
		else soundMotion(cue,1.08,.31) end
	end
	local function tag(name,value)
		if sf:GetAttribute("Inventory"..name)~=value then sf:SetAttribute("Inventory"..name,value) end
	end
	local function report(action)
		local total,count,kinds=data:totals()
		tag("State",not inv.active and "Closed" or pop or (multi and "Bulk") or (data.selected and "Item") or "Browse")
		tag("RAP",total);tag("Quantity",count);tag("Distinct",kinds)
		tag("Visible",#vis);tag("Selected",data.selected or 0);tag("Picked",#data:picks())
		tag("Sort",sortBy);tag("Filter",tostring(filter))
		if action then tag("LastAction",action) end
	end
	local function line(parent,name,title,x,y,w,h,sz,fg,fn,align)
		local t=readout(parent,name,title,x,y,w,h,sz,fg or ink,fn or bold,align or center)
		t.TextWrapped=false
		return t
	end
	-- I3: preserve the faceted stock, light paper and three historical control
	-- colors. Let a single tint follow input rather than recoloring each label.
	local strokeColor=C("526B8B")
	local primary=C("294E9A")
	local washBlue=C("DDE9FF")
	local function easeCorner(o,round)
		local cut=Instance.new("UICorner")
		cut.CornerRadius=UDim.new(0,round);cut.Parent=o
	end
	local function rim(o,col,a)
		local line=Instance.new("UIStroke")
		line.Color=col;line.Thickness=1;line.Transparency=a
		line.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;line.Parent=o
		return line
	end
	local function lift(host,x,y,w,h,r)
		-- Local translucent penumbra; no external shadow texture or blur.
		for i=3,1,-1 do
			local s=edge(host,"Shade",ink,x-i,y-i+2,w+i*2,h+i*2,.975-.016*(4-i))
			easeCorner(s,r+i)
		end
	end
	local function tactile(b,label,padX,padY,r,light)
		local w,h=b.Size.X.Offset,b.Size.Y.Offset
		local wash=edge(b,"FeedbackWash",light and snow or primary,padX,padY,w-padX*2,h-padY*2,1)
		easeCorner(wash,r)
		wash.ZIndex=2
		if label then label.ZIndex=3 end
		local hot,down=false,false
		local rest
		local function sync()
			if not b.Parent then return end
			if not b.Active then hot=false;down=false end
			local t=down and .055 or hot and .10 or .15
			tween(wash,{BackgroundTransparency=down and .80 or hot and .90 or 1},t)
			if label and label.Parent then
				rest=rest or label.Position
				local p=down and not reduced() and UDim2.fromOffset(rest.X.Offset,rest.Y.Offset+1) or rest
				tween(label,{Position=p},t)
			end
		end
		b.MouseEnter:Connect(function()
			if UIS:GetLastInputType()~=Enum.UserInputType.Touch then hot=true;sync() end
		end)
		b.MouseLeave:Connect(function() hot=false;down=false;sync() end)
		b.InputBegan:Connect(function(input) if typ(input) then down=true;sync() end end)
		b.InputEnded:Connect(function(input)
			if not typ(input) then return end
			down=false
			if input.UserInputType==Enum.UserInputType.Touch then hot=false end
			sync()
		end)
		b:GetPropertyChangedSignal("Active"):Connect(function() if not b.Active then sync() end end)
	end
	local function hit(parent,name,title,x,y,w,h,bg,fn,sz,fg,alpha,style)
		local b=button(parent,name);box(b,x,y,w,h)
		local padX,padY=0,0
		local radius=style=="menu" and 4 or 5
		local face=b
		if parent==ui.foot or style=="menu" or style=="filter" then
			-- Keep the full target on touch even when the visible key is smaller.
			padX=style=="menu" and 1 or 2
			padY=style=="menu" and 2 or math.max(3,math.floor((h-math.min(42,math.max(32,h*.76)))/2))
			face=edge(b,"Surface",bg,padX,padY,w-padX*2,h-padY*2,alpha or 0)
		else
			b.BackgroundColor3=bg;b.BackgroundTransparency=alpha or 0
		end
		easeCorner(face,radius)
		if style=="filter" or (parent==ui.foot and not style) then rim(face,strokeColor,.72) end
		local label=line(b,"Caption",title,4,0,math.max(1,w-8),h,sz or 18,fg or black)
		tactile(b,label,padX,padY,radius,fg==snow)
		b.Activated:Connect(function()
			if inv.active and b.Active and b.Parent and b:IsDescendantOf(board) then fn() end
		end)
		return b,face
	end
	local function mark(parent,cx,cy,col)
		local a=edge(parent,"Check",col,cx-7,cy+1,7,3);a.Rotation=43
		local b=edge(parent,"Check",col,cx-4,cy-1,12,3);b.Rotation=-47
	end
	local function padlock(p,s)
		local lock=edge(p,"LockMark",ink,s-17,s-17,13,14,1)
		local loop=edge(lock,"Bow",black,2,0,9,8)
		edge(loop,"Hole",C("FFEBA5"),2,2,5,5)
		local base=edge(lock,"Body",black,0,5,13,9)
		edge(base,"Brass",C("FFCA47"),1,1,11,7)
		edge(base,"Keyhole",black,5,2,3,5)
		return lock
	end

	-- Keep the camera and immutable silhouette measurements from the award
	-- view. Cache original paint so a recycled tile never inherits a tint.
	local function drawArt(t,row,w,h)
		if t.art~=row.art then
			t.art=row.art
			t.vp=itemView(t.preview,row.art,t.vp)
			t.paint={}
			for _,part in ipairs(t.vp:GetDescendants()) do
				if part:IsA("BasePart") then
					local _,sat,luma=part.Color:ToHSV()
					if sat>.28 and luma>.63 then
						table.insert(t.paint,{part,part.Color,luma>.93 and sat<.53 and .42 or .82})
					end
				end
			end
		end
		local color
		if row.hue then color=Color3.fromHSV(row.hue,row.sat,row.bright)
		elseif row.id>7 then color=(row.id>14 and variant2 or variant1)[row.art] end
		for _,v in ipairs(t.paint) do
			v[1].Color=color and v[2]:Lerp(color,v[3]) or v[2]
		end
		fitPrize(t.vp,row.art,w,h)
	end
	-- Cache native label measurements per gallery size. TextScaled may
	-- silently wrap and then clip the second word at small tile widths.
	local okText,metric=pcall(function() return game:GetService("TextService") end)
	local function titleFit(t,name,s)
		ui.titles=ui.titles or {}
		local spec=ui.titles[name]
		local width=s-6
		if not spec then
			local function span(value,px)
				if okText then
					return metric:GetTextSize(value,px,bold,Vector2.new(4096,128)).X
				end
				return math.ceil(#value*px*.54)
			end
			local maxSize=t.titleH
			local minSize=math.max(12,math.floor(maxSize*.82))
			local px=maxSize
			while px>minSize and span(name,px)>width-2 do px-=1 end
			local two=span(name,px)>width-2
			if two then
				px=math.clamp(math.floor(s*.142),12,19)
				for word in name:gmatch("%S+") do
					while px>10 and span(word,px)>width-2 do px-=1 end
				end
			end
			spec={px=px,two=two,h=two and px*2+1 or t.titleH}
			ui.titles[name]=spec
		end
		t.title.TextScaled=false
		t.title.TextSize=spec.px
		t.title.TextWrapped=spec.two
		box(t.title,2,1,width,spec.h)
		t.title.Text=name
		return spec.h
	end
	local function tileFor(row)
		local s=ui.side
		local t={serial=0}
		local b=button(ui.list,"Reserve");box(b,0,0,s,s)
		t.button=b
		b.Visible=false;b.ClipsDescendants=true
		b.BackgroundColor3=C("52657B");b.BackgroundTransparency=0
		local face=edge(b,"Stock",stock[row.rarity],1,1,s-2,s-2)
		t.face=face
		t.fx=rarityFx:mount(face,row.rarity,row.id)
		local d=s-2
		local titleH=math.clamp(math.round(s*.166),15,24)
		local priceH=math.clamp(math.round(s*.134),13,21)
		local qtyH=math.clamp(math.round(s*.122),14,20)
		t.titleH=titleH
		t.base=d-priceH-qtyH-2
		t.preview=edge(face,"Accessory",ink,0,0,1,1,1)
		t.preview.ClipsDescendants=true
		t.title=line(face,"ItemName","",3,1,d-6,titleH,titleH+1,black)
		t.title.ClipsDescendants=true
		t.value=line(face,"Value","",3,t.base,d-6,priceH,priceH+2,black,Enum.Font.SourceSansItalic)
		t.qty=line(face,"Quantity","",16,d-qtyH-2,d-32,qtyH,qtyH+2,black)
		t.lock=padlock(face,d)
		t.worn=edge(face,"Equipped",C("075843"),4,d-17,14,14)
		mark(t.worn,7,7,snow)
		for _,child in ipairs({t.preview,t.title,t.value,t.qty,t.lock,t.worn}) do child.ZIndex=3 end
		t.edge=edge(b,"Selection",ink,0,0,s,s,1);t.edge.ZIndex=4
		for _,v in ipairs({{1,1,s-2,2},{1,s-3,s-2,2},{1,1,2,s-2},{s-3,1,2,s-2}}) do
			edge(t.edge,"Ring",snow,v[1],v[2],v[3],v[4])
		end
		t.picked=edge(t.edge,"Picked",C("1467BC"),0,0,s,3)
		local began
		b.InputBegan:Connect(function(input)
			if typ(input) and ui.list and b.Parent==ui.list and b.Visible and inv.active and not pop then
				began={serial=t.serial,offset=ui.list.CanvasPosition.Y,action=ui.actions,point=input.Position}
			end
		end)
		b.MouseEnter:Connect(function()
			if not pop and b.Visible and UIS:GetLastInputType()~=Enum.UserInputType.Touch then
				t.fx:hover(true)
				if not reduced() then tween(t.preview,{Position=UDim2.fromOffset(2,t.y-1)},.09) end
			end
		end)
		b.MouseLeave:Connect(function()
			if b.Visible and b.Parent==ui.list and t.y then
				t.fx:hover(false)
				tween(t.preview,{Position=UDim2.fromOffset(2,t.y)},.105)
			end
		end)
		b.Activated:Connect(function(input)
			-- A pointer can begin on one stack and release on a recycled slot.
			local token=began;began=nil
			if input and typ(input) then
				if not token or token.serial~=t.serial or token.action~=ui.actions or b.Parent~=ui.list or not ui.list then return end
				if math.abs(token.offset-ui.list.CanvasPosition.Y)>3 then return end
				if input.Position and token.point and (input.Position-token.point).Magnitude>12 then return end
			end
			local r=t.row
			if inv.active and not pop and b.Visible and b.Parent==ui.list and r and tiles[r.id]==t and data:get(r.id)==r then
				selectRow(r.id)
			end
		end)
		ui.pool+=1
		return t
	end
	local function bindTile(t,row)
		local s=ui.side
		local dark=row.rarity==8
		local b=t.button
		t.serial+=1
		if t.row then t.fx:bind(row.rarity,row.id) end
		t.row=row
		b.Name="Item"..row.id
		b:SetAttribute("ItemId",row.id);b:SetAttribute("Accessory",row.name)
		b:SetAttribute("Value",row.value);b:SetAttribute("Rarity",row.rarity)
		t.title.TextColor3=dark and snow or black
		t.value.TextColor3=dark and C("F2F4FF") or C("162031")
		t.qty.TextColor3=dark and snow or black
		t.value.Text=compact(row.value)
		local th=titleFit(t,row.name,s)
		t.y=th+1
		local h=t.base-t.y
		tween(t.preview,{Position=UDim2.fromOffset(2,t.y)},0)
		t.preview.Size=UDim2.fromOffset(s-6,h)
		drawArt(t,row,s-6,h)
	end
	local function badge(t,row)
		local picked=multi and data.picked[row.id] or false
		local on=picked or data.selected==row.id
		t.button.BackgroundColor3=on and C("1057A4") or C("52657B")
		t.edge.Visible=on
		t.picked.Visible=picked;t.lock.Visible=row.locked;t.worn.Visible=row.equipped
		t.qty.Text="×"..compact(row.quantity)
		t.button:SetAttribute("Equipped",row.equipped);t.button:SetAttribute("Locked",row.locked)
		t.button:SetAttribute("Picked",picked);t.button:SetAttribute("Quantity",row.quantity)
		t.button:SetAttribute("Selected",on)
	end

	-- The action deck rides on the selected tile's canvas coordinates, never
	-- on a pooled slot or in the sorting bar. A touch target can overhang a
	-- small tile slightly; clamp to the content so edge items stay tappable.
	local syncActions
	local function actionBounds(t)
		local size=math.max(ui.side,ui.touch and 100 or 0)
		local inset=math.floor((ui.side-size)/2)
		local x=math.clamp(t.button.Position.X.Offset+inset,0,ui.gridW-size)
		local y=math.clamp(t.button.Position.Y.Offset+inset,0,ui.maxScroll+ui.gridH-size)
		return x,y,size
	end
	local function dropActions()
		local panel=ui.actions
		if not panel then return end
		local focus=GuiService.SelectedObject
		local owner=ui.actionOwner
		ui.actions=nil;ui.actionOwner=nil
		if focus and focus:IsDescendantOf(panel) then
			local tile=tiles[owner.id]
			if tile and tile.button.Visible and tile.button.Parent==ui.list and not pop and data.selected~=owner.id then
				GuiService.SelectedObject=tile.button
			else
				GuiService.SelectedObject=nil
			end
		end
		panel:Destroy()
	end
	-- Virtualize the *visible* rectangle, including the first/last partial
	-- row. No loops, viewports or background clocks per inventory record.
	local function refreshWindow(force)
		local list=ui.list
		if not list or not ui.index or ui.changing or not inv.active then return end
		local pos=math.clamp(list.CanvasPosition.Y,0,ui.maxScroll)
		local first=math.floor((pos+ui.gap)/ui.pitch)*ui.cols+1
		local last=math.min(#vis,math.ceil((pos+ui.gridH)/ui.pitch)*ui.cols)
		if not force and first==ui.first and last==ui.last then syncActions();return end
		ui.first=first;ui.last=last
		local spare=ui.spare
		for id,t in pairs(tiles) do
			local n=ui.index[id]
			if not n or n<first or n>last then
				t.serial+=1
				t.fx:hover(false);t.fx:setVisible(false)
				t.button.Visible=false;t.button.Name="Reserve"
				tween(t.preview,{Position=UDim2.fromOffset(2,t.y)},0)
				tiles[id]=nil
				table.insert(spare,t)
			end
		end
		for k=first,last do
			local row=vis[k]
			local t=tiles[row.id]
			if not t then
				local n=#spare
				for i=n,1,-1 do
					if spare[i].art==row.art then n=i;break end
				end
				t=n>0 and table.remove(spare,n) or tileFor(row)
				bindTile(t,row)
				tiles[row.id]=t
				t.fx:setVisible(true)
				t.button.Visible=true
				badge(t,row)
			elseif force then badge(t,row) end
			if t.index~=k then
				t.index=k
				t.button.Position=UDim2.fromOffset(((k-1)%ui.cols)*ui.pitch,math.floor((k-1)/ui.cols)*ui.pitch)
			end
		end
		syncActions()
		tag("Pool",ui.pool);tag("InView",math.max(0,last-first+1))
	end
	local function resetSelection()
		data:select(nil);data:clear();multi=false
	end
	notice=function(value,ok)
		msgSerial+=1
		local token=msgSerial
		local banner=ui.toast
		banner.Text=value
		banner.BackgroundColor3=ok and C("0A5541") or C("68223B")
		banner.Visible=true
		local x,y,w=ui.x,ui.gridY,ui.gridW
		local a=ui.actions
		if a and a.Position.Y.Offset-ui.list.CanvasPosition.Y<31 then
			if a.Position.Y.Offset-ui.list.CanvasPosition.Y+a.Size.Y.Offset<=ui.gridH-31 then
				y+=ui.gridH-27
			else
				local l,r=a.Position.X.Offset,ui.gridW-a.Position.X.Offset-a.Size.X.Offset
				w=math.max(l,r)-3
				if r>=l then x+=ui.gridW-w end
				if w<115 then banner.Text=ok and (value:match("^%S+") or value) or "Locked" end
			end
		end
		box(banner,x,y+4,w,27)
		tween(banner,{Position=UDim2.fromOffset(x,y)},.13)
		task.delay(1.25,function()
			if msgSerial==token and inv.active and banner==ui.toast then banner.Visible=false end
		end)
	end
	local draft
	local function clearDraft()
		draft=nil
		tag("SaleMode","");tag("OfferQuantity",0);tag("OfferTotal",0)
		tag("OfferValid",false);tag("OfferLimit",0)
	end
	local function dropPopup()
		if draft then clearDraft() end
		pop=nil;offer=nil;skipFuture=false
		ui.shade:ClearAllChildren();ui.shade.Visible=false
		ui.search.TextEditable=true
		ui.list.ScrollingEnabled=true
	end
	exitBulk=function()
		resetSelection();paint(false);sound("tick")
	end
	local function chooseFilter(v)
		if pop~="Filter" then return end
		dropPopup();filter=v;resetSelection();paint(true);sound("filter")
	end
	local function chooseSort(v)
		if pop and pop~="Sort" then return end
		if pop then dropPopup() end
		sortBy=v;resetSelection();paint(true);sound("filter")
	end
	local function openBulk(which)
		if pop then return end
		resetSelection();multi=true
		if which=="All" then data:pickAll(vis) end
		if which=="Duplicates" then
			for _,r in ipairs(vis) do if r.quantity>1 then data:pick(r.id) end end
		end
		paint(false);sound("tick")
	end
	local function toggleLock(ids)
		if pop or #ids==0 then return end
		local locked=true
		for _,id in ipairs(ids) do if not data:get(id).locked then locked=false;break end end
		local count=data:lock(ids,not locked)
		paint(false);sound(locked and "catchB" or "catchA")
		report(locked and "Unlocked" or "Locked")
		if count>0 then notice((locked and "UNLOCKED   " or "LOCKED   ")..(#ids==1 and data:get(ids[1]).name or compact(count).." stacks"),true) end
	end
	local function equip(id)
		if pop or id~=data.selected then return end
		local worn=data:equip(id);paint(false);sound(worn and "kept" or "tick")
		report(worn and "Equipped" or "Unequipped")
		notice((worn and "EQUIPPED   " or "UNEQUIPPED   ")..data:get(id).name,true)
	end
	local function unequipAll()
		if pop then return end
		local count=data:unequipAll();resetSelection();paint(false)
		report("UnequipAll");sound("tick")
		notice(count>0 and ("UNEQUIPPED   "..compact(count)) or "Nothing equipped",true)
	end
	-- Only one four-way menu exists. The dismiss corner reuses the same
	-- artwork, tint and aspect-aware camera; the other three are live actions.
	local function soften(part,r)
		local round=Instance.new("UICorner")
		round.CornerRadius=UDim.new(0,r);round.Parent=part
	end
	local function actionIcon(parent,name,color,state)
		local function rect(x,y,w,h,angle)
			local d=edge(parent,"Ink",color,x,y,w,h)
			if angle then d.Rotation=angle end
			return d
		end
		if name=="Sell" then
			-- Angled price tag with an eyelet.
			local tag=rect(3,4,12,10,-34);soften(tag,2)
			edge(tag,"Eye",black,2,4,2,2)
			edge(tag,"Fold",black,8,1,1,8,.47)
		elseif name=="Equip" then
			-- Clothes hanger. A worn piece is indicated by a check.
			if state then
				mark(parent,9,8,color)
			else
				rect(6,1,5,2);rect(10,2,2,3);rect(8,4,3,2,-30);rect(8,5,2,4)
				rect(1,9,9,2,-34);rect(8,9,9,2,34);rect(1,12,16,2)
			end
		else
			local head=state and 7 or 4
			rect(head,2,9,2);rect(head,3,2,5);rect(head+7,3,2,state and 2 or 5)
			local pad=rect(2,7,14,9);soften(pad,2)
			edge(pad,"Keyhole",black,6,2,2,5)
		end
	end
	local function itemActions(t,row,x,y,size,enter,focusName)
		local id,serial=row.id,t.serial
		local list=ui.list
		local owner={id=id,serial=serial,equipped=row.equipped,locked=row.locked,version=data._version}
		local panel=edge(list,"TileActions",black,x,y,size,size)
		ui.actions=panel;ui.actionOwner=owner
		panel.ZIndex=8;panel.Active=true
		panel:SetAttribute("ItemId",id);panel:SetAttribute("Accessory",row.name)
		soften(panel,5)
		local ring=Instance.new("UIStroke")
		ring.Thickness=1;ring.Color=snow;ring.Transparency=.16;ring.Parent=panel
		local function current()
			return inv.active and not pop and not multi and data.selected==id
				and ui.list==list and ui.actions==panel and panel.Parent==list
				and tiles[id]==t and t.serial==serial and t.row==row
				and t.button.Visible and data:get(id)==row and owner.version==data._version
				and row.equipped==owner.equipped and row.locked==owner.locked
		end
		local half=math.floor((size-4)/2)
		local keys={}
		local function key(name,col,r,title,accent,state,fn)
			local tx=col==0 and 1 or half+3
			local ty=r==0 and 1 or half+3
			local w=col==0 and half or size-tx-1
			local h=r==0 and half or size-ty-1
			local b=button(panel,name);box(b,tx,ty,w,h)
			keys[name]=b
			local picture=name=="DismissItem"
			local color=picture and accent or black:Lerp(accent,state and .18 or .085)
			b.BackgroundColor3=color;b.BackgroundTransparency=0
			soften(b,4)
			local sign,baseline
			if picture then
				local art=edge(b,"ActionAccessory",ink,1,11,w-2,h-12,1)
				art.ClipsDescendants=true
				drawArt({preview=art},row,w-2,h-12)
				local cross=edge(b,"Caption",black,0,0,12,12,.13)
				cross.ZIndex=4;soften(cross,3)
				for _,angle in {-45,45} do edge(cross,"Line",snow,2,5,8,2).Rotation=angle end
			else
				local fs=math.clamp(math.floor(w*.34),14,19)
				local glyph=math.clamp(math.floor(h*.39),16,24)
				local gap=h<44 and 0 or 2
				local top=math.floor((h-glyph-gap-fs-1)/2)
				local icon=edge(b,"Symbol",ink,math.floor((w-glyph)/2),top,glyph,glyph,1)
				local zoom=Instance.new("UIScale");zoom.Scale=glyph/18;zoom.Parent=icon
				actionIcon(icon,name,accent,state)
				baseline=top+glyph+gap
				sign=line(b,"Caption",title,1,baseline,w-2,fs+1,fs,accent)
			end
			local hot,press=false,nil
			local function shade(down)
				if not current() then return end
				local tone=down and (picture and accent:Lerp(black,.13) or color:Lerp(accent,.15)) or hot and color:Lerp(snow,.09) or color
				tween(b,{BackgroundColor3=tone},down and .052 or .098)
				if sign then
					tween(sign,{Position=UDim2.fromOffset(1,baseline+(down and not reduced() and 1 or 0))},.085)
				end
			end
			if sign and enter and not reduced() then
				sign.Position=UDim2.fromOffset(1,baseline+3)
				tween(sign,{Position=UDim2.fromOffset(1,baseline)},.13)
				b.BackgroundColor3=black;tween(b,{BackgroundColor3=color},.12)
			end
			b.MouseEnter:Connect(function() hot=UIS:GetLastInputType()~=Enum.UserInputType.Touch;shade(false) end)
			b.MouseLeave:Connect(function() hot=false;shade(false) end)
			b.InputBegan:Connect(function(input)
				if typ(input) and current() then
					local duplicate=press and not press.released and input.UserInputType==Enum.UserInputType.Touch
					press={kind=input.UserInputType,point=input.Position,offset=list.CanvasPosition.Y,duplicate=duplicate}
					shade(true)
				end
			end)
			b.InputEnded:Connect(function(input)
				if typ(input) and press then press.released=true;shade(false) end
			end)
			b.Activated:Connect(function(input)
				local down=press;press=nil
				if not current() or not b.Active or b.Parent~=panel then return end
				if input and typ(input) then
					if not down or down.duplicate or down.kind~=input.UserInputType or math.abs(down.offset-list.CanvasPosition.Y)>3 then return end
					if input.Position and down.point and (input.Position-down.point).Magnitude>12 then return end
				end
				fn()
			end)
			return b
		end
		local dismiss=key("DismissItem",0,0,"",stock[row.rarity],false,function() selectRow(id) end)
		local wear=key("Equip",1,0,row.equipped and "Unequip" or "Equip",mint,row.equipped,function() equip(id) end)
		local sale=key("Sell",0,1,row.locked and "Locked" or ((row.quantity>1 or saleConfirmEnabled()) and "Sell" or "Sell 1"),
			row.locked and C("B3BDC9") or coral,false,function()
			if row.locked then sound("hinge");notice("Unlock this stack before selling.",false);report("Protected");return end
			ask({id},1)
		end)
		local latch=key("Lock",1,1,row.locked and "Unlock" or "Lock",C("FFDD88"),row.locked,function() toggleLock({id}) end)
		dismiss.NextSelectionRight=wear;dismiss.NextSelectionDown=sale
		wear.NextSelectionLeft=dismiss;wear.NextSelectionDown=latch
		sale.NextSelectionUp=dismiss;sale.NextSelectionRight=latch
		latch.NextSelectionUp=wear;latch.NextSelectionLeft=sale
		if focusName or GuiService.SelectedObject==t.button then GuiService.SelectedObject=keys[focusName] or wear end
	end
	syncActions=function()
		local id=data.selected
		local t=id and not multi and not pop and tiles[id]
		if not t or not t.button.Visible or t.row~=data:get(id) then dropActions();return end
		local x,y,size=actionBounds(t)
		local offset=ui.list.CanvasPosition.Y
		if y<offset-.5 or y+size>offset+ui.gridH+.5 then dropActions();return end
		local row,owner,prev=t.row,ui.actionOwner,ui.actions
		local same=owner and owner.id==id and owner.serial==t.serial
		if same and owner.version==data._version and owner.equipped==row.equipped and owner.locked==row.locked
			and prev.Position.X.Offset==x and prev.Position.Y.Offset==y then return end
		local focus=GuiService.SelectedObject
		local retain=same and focus and focus.Parent==prev and focus.Name
		dropActions()
		itemActions(t,row,x,y,size,not same,retain)
	end
	local function footer()
		local p,w,h=ui.foot,math.max(ui.gridW,198),ui.footH
		p:ClearAllChildren()
		if multi then
			local ids=data:picks()
			local locked=#ids>0
			for _,id in ipairs(ids) do if not data:get(id).locked then locked=false;break end end
			local narrow=w<395
			local all=(#ids==#vis and #vis>0)
			local eligible=data:quote(ids)
			local sale=narrow and ("Sell "..compact(eligible.quantity)) or ("Sell "..compact(eligible.quantity).."   ·   "..compact(eligible.total))
			local cuts={0,.225,.467,.79,1}
			if w<260 then cuts={0,49.1/w,98.1/w,1-49/w,1} end
			local function segment(n,title,i,col,fn,enabled)
				local l,r=math.floor(w*cuts[i]),math.floor(w*cuts[i+1])
				local b=hit(p,n,title,l,0,r-l-(r-l>48 and 1 or 0),h,enabled and col or ice,fn,18,enabled and black or C("4D5F75"))
				b.Active=enabled;b.Selectable=enabled
			end
			segment("PickAll",all and "Clear" or (narrow and "All" or "Select all"),1,blue,function()
				if pop or not multi then return end
				if all then data:clear() else data:pickAll(vis) end
				paint(false);sound("tick")
			end,#vis>0)
			segment("BulkLock",locked and "Unlock" or "Lock",2,C("FFDB7E"),function()
				if not pop and multi then toggleLock(data:picks()) end
			end,#ids>0)
			segment("BulkSell",eligible.quantity==0 and #ids>0 and "Locked" or sale,3,coral,function()
				if not pop and multi then ask(data:picks(),nil) end
			end,eligible.quantity>0)
			segment("DoneBulk","Done",4,mint,function() if not pop then exitBulk() end end,true)
			return
		end
		if ui.collapsed then
			local a=math.floor(w*.35);local b=math.floor(w*.32)
			local sort=hit(p,"Sort",sortBy=="Recent" and "Sort by" or headings[sortBy],0,0,a,h,blue,function()
				if not pop then showList("Sort") end
			end,18)
			if a>=96 then
				box(sort.Caption,6,0,a-28,h)
				for j=0,1 do
					local arm=edge(sort,"Chevron",mono,a-21+5*j,math.floor(h/2),8,2)
					arm.Rotation=j==0 and 42 or -42;arm.ZIndex=3
				end
			end
			hit(p,"UnequipAll","Unequip all",a,0,b,h,mono,unequipAll,17,snow)
			hit(p,"Bulk","Select",a+b,0,w-a-b,h,coral,function() openBulk() end,18)
			return
		end
		-- The single-row footer never becomes an item inspector. One press
		-- still applies any desktop sort or begins either selection shortcut.
		local split=math.floor(w*.49)
		local midW=math.floor(w*.145)
		local startX=split+midW
		local endW=w-startX
		local py=math.max(3,math.floor((h-math.min(42,math.max(32,h*.76)))/2))
		local function rail(x,wide,name,title,col,head)
			local band=edge(p,name,col,x+2,py,wide-4,h-2*py)
			easeCorner(band,5);rim(band,strokeColor,.74)
			local l=line(band,"Heading",title,2,0,head-4,h-2*py,15,mono,Enum.Font.Oswald)
			l.FontFace=premium
			edge(band,"Rule",mono,head-2,6,1,math.max(1,h-2*py-12),.72)
		end
		local sortHead=math.clamp(math.floor(w*.058),38,66)
		local pickHead=math.clamp(math.floor(w*.068),46,76)
		rail(0,split,"SortStripe","SORT",C("CADCFF"),sortHead)
		rail(startX,endW,"SelectStripe","SELECT",C("FFBAAC"),pickHead)
		local sortCuts={0,.18,.34,.46,.66,.86,1}
		local labels={"Recent","Name","Qty","Price","Price","RAP"}
		for i,v in ipairs(order) do
			local l=sortHead+math.floor((split-sortHead)*sortCuts[i])
			local r=sortHead+math.floor((split-sortHead)*sortCuts[i+1])
			local chosen=sortBy==v
			local fg=chosen and snow or black
			local b=hit(p,"Sort"..v,labels[i],l,0,r-l,h,chosen and primary or blue,
				function() chooseSort(v) end,17,fg,chosen and 0 or 1,"segment")
			if i==4 or i==5 then
				local width=r-l
				box(b.Caption,2,0,width-16,h)
				local x,y=width-12,math.floor(h/2)
				local d=i==4 and 1 or -1
				local stem=edge(b,"Stem",fg,x,y-5,2,10);stem.ZIndex=3
				for side=-1,1,2 do
					local tip=edge(b,"Wing",fg,x-2+side*2,y+2*d,6,2)
					tip.Rotation=-side*d*44;tip.ZIndex=3
				end
			end
		end
		hit(p,"UnequipAll","Unequip all",split,0,midW,h,mono,unequipAll,17,snow)
		local cuts={0,.328,.765,1}
		for i,d in ipairs({{"Bulk","Choose",nil},{"PickDuplicates","Duplicates","Duplicates"},{"SelectAll","All","All"}}) do
			local l=pickHead+math.floor((endW-pickHead)*cuts[i])
			local r=pickHead+math.floor((endW-pickHead)*cuts[i+1])
			hit(p,d[1],d[2],startX+l,0,r-l,h,coral,
				function() openBulk(d[3]) end,17,black,1,"segment")
		end
	end
	local function fitScroll(id)
		local k=ui.index[id]
		if not k then return end
		local side=math.max(ui.side,ui.touch and 100 or 0)
		local y=math.floor((k-1)/ui.cols)*ui.pitch+math.floor((ui.side-side)/2)
		y=math.clamp(y,0,ui.maxScroll+ui.gridH-side)
		local top=ui.list.CanvasPosition.Y
		if y<top then top=y elseif y+side>top+ui.gridH then top=y+side-ui.gridH end
		ui.list.CanvasPosition=Vector2.new(0,math.clamp(top,0,ui.maxScroll))
		refreshWindow(false)
	end
	selectRow=function(id)
		if pop or not ui.index[id] then return end
		ui.toast.Visible=false
		if multi then data:pick(id)
		elseif data.selected==id and ui.actions then data:select(nil)
		else data:select(id) end
		-- Selection does not invalidate the current search, order or RAP.
		-- Avoid a whole-inventory sort on every tap in a bulk selection.
		refreshWindow(true);if multi then footer() end;report()
		if data.selected then fitScroll(id) end
		sound("select")
	end
	paint=function(toTop)
		local old=ui.list.CanvasPosition.Y
		ui.changing=true
		vis=data:visible(query,sortBy,filter)
		ui.index={}
		for k,row in ipairs(vis) do ui.index[row.id]=k end
		if data.selected and not ui.index[data.selected] then data:select(nil) end
		for id in pairs(data.picked) do if not ui.index[id] then data.picked[id]=nil end end
		local stackHeight=math.max(0,math.ceil(#vis/ui.cols)*ui.pitch-ui.gap)
		ui.maxScroll=math.max(0,stackHeight-ui.gridH)
		ui.list.CanvasSize=UDim2.fromOffset(0,stackHeight)
		ui.list.CanvasPosition=Vector2.new(0,toTop and 0 or math.clamp(old,0,ui.maxScroll))
		ui.changing=false
		refreshWindow(true)
		ui.empty.Visible=(#vis==0)
		local total,count=data:totals()
		ui.emptyText.Text=count>0 and "No matches" or "Inventory empty"
		ui.reset.Visible=count>0
		ui.rap.Text=(ui.w<330 and "RAP\n" or "RAP  ")..compact(total)
		ui.clear.Visible=#query>0
		ui.fitHeader()
		ui.filter.Caption.Text=filter=="All" and "Filter" or (type(filter)=="number" and ownNames[filter] or filter)
		if ui.w<330 then
			local short={Duplicates="Dupes",Equipped="Worn",Unlocked="Open",[8]="Unobt.",[5]="Legend.",[2]="Uncom."}
			ui.filter.Caption.Text=short[filter] or ui.filter.Caption.Text
		end
		ui.filter.Caption.TextColor3=filter==8 and snow or black
		ui.filterFace.BackgroundColor3=type(filter)=="number" and stock[filter] or filter=="All" and ice or blue
		for _,part in ipairs(ui.sliders) do part.BackgroundColor3=filter==8 and snow or mono end
		footer();report()
	end
	local function mask(kind,width,height)
		pop=kind
		dropActions()
		ui.search:ReleaseFocus()
		ui.search.TextEditable=false
		ui.list.ScrollingEnabled=false
		local shade=ui.shade;shade:ClearAllChildren();shade.Visible=true
		shade.ZIndex=20
		local x,y=math.floor((ui.w-width)/2),math.floor((ui.h-height)/2)
		local picker=kind~="Confirm"
		if picker and not ui.touch and kind=="Filter" and ui.h>height+ui.top+10 then
			x=math.clamp(ui.filterRight-width,6,ui.w-width-6)
			y=ui.top+2
		end
		shade.BackgroundTransparency=picker and .75 or .56
		lift(shade,x,y,width,height,6)
		local backdrop=edge(shade,"WindowRim",C("6F829D"),x-1,y-1,width+2,height+2)
		backdrop.Active=true
		local window=edge(backdrop,"Window",snow,1,1,width,height)
		window.Active=true
		easeCorner(backdrop,7);easeCorner(window,6)
		if picker and not reduced() then
			backdrop.Position=UDim2.fromOffset(x-1,y-5)
			tween(backdrop,{Position=UDim2.fromOffset(x-1,y-1)},.135)
		end
		report();return window
	end
	local function dismiss()
		if not inv.active or not pop then return end
		dropPopup();paint(false);sound("tick")
		if data.selected then fitScroll(data.selected) end
	end
	showList=function(kind,quiet)
		local byStock=kind=="Filter"
		local width=math.min(ui.w-16,byStock and 464 or 310)
		local broad=byStock and width>=412
		local pitch=ui.touch and 48 or math.clamp(math.round(33*pref/100),30,39)
		local heading=ui.touch and 48 or 38
		local n=byStock and (broad and 5 or 7) or 3
		local group=byStock and not broad and 22 or 0
		local canvasH=n*pitch+group
		local height=math.min(ui.h-12,heading+canvasH+6)
		local panel=mask(kind,width,height)
		line(panel,"Title",byStock and "Filter inventory" or "Sort by",13,0,width-heading-18,heading,21,mono,bold,left)
		local close=hit(panel,"DismissList","",width-heading-2,0,heading,heading,ice,dismiss,17,black,1,"menu")
		for _,a in {-45,45} do
			local arm=edge(close,"Cross",mono,math.floor(heading/2)-8,math.floor(heading/2)-1,16,2)
			arm.Rotation=a;arm.ZIndex=3
		end
		edge(panel,"Rule",strokeColor,11,heading-1,width-22,1,.77)
		local scrolling=Instance.new("ScrollingFrame")
		scrolling.Name="Choices";box(scrolling,6,heading,width-12,height-heading-5)
		scrolling.BackgroundTransparency=1;scrolling.BorderSizePixel=0;scrolling.ClipsDescendants=true
		scrolling.ScrollBarThickness=4;scrolling.ScrollBarImageColor3=strokeColor
		scrolling.ScrollingDirection=Enum.ScrollingDirection.Y;scrolling.Active=true;scrolling.Parent=panel
		scrolling.CanvasSize=UDim2.fromOffset(0,canvasH)
		local ww=width-12-(canvasH>height-heading-5 and 6 or 0)
		local split=math.floor(ww*.316)
		if broad then
			edge(scrolling,"Rule",strokeColor,split+4,7,1,canvasH-14,.76)
			line(scrolling,"Rarity","Rarity",split+19,0,ww-split-24,pitch,16,C("455E82"),bold,left)
		elseif byStock then
			line(scrolling,"Rarity","Rarity",8,3*pitch,ww-12,group,15,C("455E82"),bold,left)
			edge(scrolling,"Rule",strokeColor,60,3*pitch+math.floor(group/2),ww-69,1,.76)
		else
			edge(scrolling,"Rule",strokeColor,math.floor(ww/2),6,1,canvasH-12,.79)
		end
		for i,v in ipairs(byStock and filters or order) do
			local rarity=type(v)=="number"
			local name=byStock and (rarity and ownNames[v] or v=="All" and "All items" or v) or headings[v]
			local l,y,r=0,0,ww
			if rarity then
				local sx=broad and split+10 or 0
				local half=math.floor((ww-sx)/2)
				local col=broad and math.floor((v-1)/4) or (v-1)%2
				l=sx+col*half;r=l+half
				y=(broad and 1+(v-1)%4 or 3+math.floor((v-1)/2))*pitch+group
			elseif byStock and broad then
				y=(i-1)*pitch;r=split
			elseif byStock and i==1 then
				r=ww
			else
				local k=i-(byStock and 2 or 1)
				local col=k%2
				l=math.floor(ww*col/2);r=math.floor(ww*(col+1)/2)
				y=(math.floor(k/2)+(byStock and 1 or 0))*pitch
			end
			local active=byStock and filter==v or not byStock and sortBy==v
			local width=r-l
			local btn=hit(scrolling,kind..v,name,l,y,width,pitch,washBlue,
				function() if byStock then chooseFilter(v) else chooseSort(v) end end,
				17,active and C("153F89") or mono,active and 0 or 1,"menu")
			local indent=rarity and (width<130 and 22 or 28) or 9
			local tail=active and 23 or 6
			box(btn.Caption,indent,0,width-indent-tail,pitch)
			btn.Caption.TextXAlignment=left;btn.Caption.Font=active and bold or body
			local cy=math.floor(pitch/2)
			if rarity then
				local size=width<130 and 11 or 14
				local chip=edge(btn,"Swatch",stock[v],indent-size-5,cy-math.floor(size/2),size,size)
				easeCorner(chip,3);rim(chip,black,.76);chip.ZIndex=3
				local shine=edge(chip,"Fold",snow,1,1,size-2,math.floor(size*.35),v==8 and .73 or .52)
				easeCorner(shine,2)
			end
			if active then
				local check=edge(btn,"Current",primary,width-24,cy-9,18,18,1)
				check.ZIndex=3;mark(check,9,9,primary)
			end
		end
		if not quiet then sound("tick") end
	end
	doneSale=function(q)
		if not inv.active or not q or q~=offer then return end
		offer=nil
		local wasConfirmed=pop=="Confirm"
		local trusted=wasConfirmed and skipFuture
		local ok,amount=data:sell(q)
		if wasConfirmed then dropPopup() end
		if ok and trusted then setSaleConfirmEnabled(false) end
		resetSelection();paint(false)
		if not ok then
			report("Declined");notice("Not sold. Check the selection.",false);sound("hinge")
			return
		end
		local credit="SOLD   +"..compact(amount).." CASE-BUX"
		if q.locked>0 then credit=credit.."   ·   "..compact(q.locked).." locked" end
		tag("LastPayout",amount);tag("LastSoldQuantity",q.quantity)
		tag("LastSkippedLocks",q.locked);report("Sold")
		notice(credit,true);sound("sold")
	end
	-- I2: the amount sheet is a quantity picker, not a second confirmation.
	-- The text stays exact (including while rotating); only labels abbreviate.
	local function digits(n) return string.format("%.0f",n) end
	local function exact(n)
		local t=digits(n):reverse():gsub("(%d%d%d)","%1,"):reverse()
		return (t:gsub("^,",""))
	end
	local function parseAmount(raw,limit)
		-- Don't silently turn e.g. -2 into 2, or 1.5 into 15.
		if #raw<1 or #raw>16 or not raw:match("^%d+$") then return nil end
		local n=tonumber(raw)
		if n and n>=1 and n<=limit and n<=9007199254740991 then return n end
		return nil
	end
	showSale=function()
		local d=draft
		if not d or not offer or offer.quantity<1 then return end
		local single=d.row
		local adjustable=single and d.limit>1
		local width=math.min(ui.w-14,math.round(558*pref/100))
		local stacked=adjustable and width<404
		local entryH=ui.touch and 48 or 44
		local action=ui.touch and 48 or 40
		local checkH=d.confirm and (ui.touch and 48 or 35) or 0
		local maxH=ui.h-8
		local top=entryH+(stacked and 28 or 0)
		local join=checkH>0 and maxH-top-action-checkH<48
		local sumH=math.min(ui.touch and 59 or 65,maxH-top-action-(join and 0 or checkH))
		local height=top+action+sumH+(join and 0 or checkH)
		local panel=mask("Confirm",width,height)
		local function live()
			return inv.active and pop=="Confirm" and draft==d and panel:IsDescendantOf(board)
		end
		local function unchanged()
			return d.version==data._version and (not single or
				(data:get(single.id)==single and not single.locked and single.quantity==d.limit and single.value==d.value))
		end
		local topBar=edge(panel,"AmountBar",ice,0,0,width,top)
		local title=single and single.name or compact(offer.quantity)..(offer.quantity==1 and " item" or " items")
		if offer.locked>0 then
			title=title.."  ·  "..compact(offer.locked)..(offer.locked==1 and " locked stack excluded" or " locked stacks excluded")
		end
		local field,track
		local update
		if adjustable then
			local captionW=stacked and width or math.floor(width*.42)
			local y=stacked and 28 or 0
			local x=stacked and 0 or captionW
			local fieldW=width-x-3*48-1
			local cap=exact(d.limit)
			if not stacked then
				line(topBar,"AmountTitle","AMOUNT",3,0,x-6,top-19,21,black)
			end
			line(topBar,"Product",title.."   ×"..cap,4,stacked and 0 or top-20,captionW-8,stacked and 28 or 19,stacked and 18 or 16,mono,body)
			field=Instance.new("TextBox")
			field.Name="Amount";field.ClearTextOnFocus=false;field.MultiLine=false
			field.Text=d.text;field.PlaceholderText="Qty";field.Font=bold
			field.BackgroundColor3=snow;field.BorderSizePixel=0;field.TextColor3=black
			field.PlaceholderColor3=C("49586B");field.TextXAlignment=center;field.ClipsDescendants=true
			box(field,x+48,y,fieldW,entryH);field.Parent=topBar
			track=edge(topBar,"Track",blue,x+48,y+entryH-2,fieldW,2)
			field.Focused:Connect(function()
				if not live() then return end
				task.defer(function()
					if live() and field:IsFocused() then
						field.CursorPosition=#field.Text+1;field.SelectionStart=1
					end
				end)
			end)
			-- Neither Return, focus loss nor a quantity change commits the sale.
			field:GetPropertyChangedSignal("Text"):Connect(function()
				if live() and field.Text~=d.text then update() end
			end)
			local function adjust(delta)
				if not live() or not unchanged() then return end
				local n=parseAmount(field.Text,d.limit)
				local nextN=delta==0 and d.limit or (n and math.clamp(n+delta,1,d.limit) or 1)
				local text=digits(nextN)
				if field.Text==text then return end
				field.Text=text
				if d.text~=field.Text then update() end
				sound("amount")
			end
			hit(topBar,"TakeOne","−",x,y,48,entryH,blue,function() adjust(-1) end,26)
			hit(topBar,"AddOne","+",x+48+fieldW,y,48,entryH,blue,function() adjust(1) end,26)
			hit(topBar,"SellAll","All",width-48,y,48,entryH,C("B7CEF5"),function() adjust(0) end,20)
		else
			local titleText=line(topBar,"Product",title,6,0,width-12,top,21,black)
			titleText.TextWrapped=true
		end
		local span=join and math.floor(width*.55) or width
		local headline=line(panel,"Total","",3,top,span-6,sumH,width<362 and 26 or 35,black,body)
		local detail=line(panel,"ExactPayout","",3,top+sumH-17,span-6,16,15,C("365B57"),body)
		if d.confirm then
			local w=join and width-span or width
			local centerX=math.floor(w/2)
			local confirmBox=button(panel,"DontAskAgain")
			box(confirmBox,join and span or 0,join and top or top+sumH,w,checkH)
			local tickX=math.max(3,centerX-73)
			local tick=edge(confirmBox,"Box",mono,tickX,math.floor(checkH/2)-9,18,18)
			local inner=edge(tick,"Interior",snow,2,2,14,14)
			local caption=line(confirmBox,"Caption","Don't ask again",tickX+25,0,w-tickX-29,checkH,18,black,body,left)
			caption.TextWrapped=join
			local function applyTick()
				inner:ClearAllChildren()
				inner.BackgroundColor3=skipFuture and mono or snow
				if skipFuture then mark(inner,7,7,snow) end
				confirmBox:SetAttribute("Checked",skipFuture)
			end
			applyTick()
			confirmBox.Activated:Connect(function()
				if not live() then return end
				skipFuture=not skipFuture;applyTick();sound("tick")
			end)
		end
		local centerX=math.floor(width/2)
		local armed=false
		local confirm,valid
		local function syncButton()
			local enabled=armed and valid
			confirm.Active=enabled;confirm.Selectable=enabled
			confirm.BackgroundColor3=enabled and mint or ice
			confirm.Caption.TextColor3=enabled and black or C("516276")
		end
		update=function()
			if not live() then return end
			if field then
				d.text=field.Text
				field.TextSize=math.clamp(math.floor((field.Size.X.Offset-6)*1.87/math.max(1,#d.text)),10,24)
			end
			local n=field and parseAmount(d.text,d.limit)
			local stale=not unchanged()
			valid=not stale and (not field or n~=nil)
			if valid and field then
				local nextOffer=data:quote({single.id},n)
				valid=nextOffer.quantity==n and nextOffer.total==d.value*n
				if valid then offer=nextOffer end
			end
			local q=offer
			local full=valid and q.total>=1000000
			local trouble=C("972336")
			if field then
				field.TextColor3=valid and black or trouble
				track.BackgroundColor3=valid and C("3569B3") or trouble
			end
			headline.TextColor3=valid and black or trouble
			headline.Text=valid and ("Total CASE-BUX: "..compact(q.total))
				or (stale and "Stack changed. Cancel and retry." or ("Enter 1 to "..exact(d.limit)))
			headline.TextWrapped=join
			headline.Size=UDim2.fromOffset(span-6,sumH-(full and 17 or 0))
			detail.Text=full and exact(q.total) or "";detail.Visible=full
			tag("SaleMode",d.confirm and "Confirm" or "Quantity")
			tag("OfferValid",valid);tag("OfferQuantity",valid and q.quantity or 0)
			tag("OfferTotal",valid and q.total or 0);tag("OfferLimit",d.limit)
			-- A release begun on an earlier quote cannot sell an edited quantity.
			-- Replace only the action, never the focused field or the amount sheet.
			if confirm then confirm:Destroy() end
			local shown=field and field.Text
			local commit
			commit=hit(panel,"ConfirmSale","SELL",multi and 0 or width-centerX,height-action,centerX,action,mint,function()
				if not live() or not valid or not armed or commit~=confirm or offer~=q then return end
				if not unchanged() or (field and (field.Text~=shown or parseAmount(shown,d.limit)~=q.quantity)) then
					update();return
				end
				doneSale(q)
			end,21)
			confirm=commit;syncButton()
		end
		update()
		task.delay(.28,function()
			if live() then armed=true;syncButton() end
		end)
		hit(panel,"CancelSale","CANCEL",multi and centerX or 0,height-action,width-centerX,action,coral,dismiss,21)
	end
	ask=function(ids,amount)
		if pop or not inv.active or #ids==0 then return end
		local q=data:quote(ids,amount)
		if q.quantity==0 then notice("Unlock selected items to sell.",false);sound("hinge");report("Protected");return end
		offer=q;skipFuture=false
		local row=#ids==1 and data:get(ids[1]) or nil
		local confirm=saleConfirmEnabled()
		if not confirm and (not row or row.quantity==1) then doneSale(q);return end
		draft={row=row,version=data._version,limit=row and row.quantity or 0,value=row and row.value or 0,
			confirm=confirm,text=digits(q.quantity)}
		showSale();sound("feed")
	end
	local function header()
		local p=ui.sheet
		local w,h=ui.w,ui.top
		local closeW=48
		local tiny=w<280
		local filterW=w>=540 and 124 or w>=500 and 102 or tiny and 48 or w<330 and 54 or 74
		local rapW=w>=540 and 156 or w>=360 and 99 or tiny and 48 or w<330 and 56 or 83
		local titleW=w>=512 and math.floor(math.min(153,w*.21,w-rapW-filterW-closeW-122)) or 0
		local sw=w-titleW-rapW-filterW-closeW-(tiny and 4 or 14)
		if titleW>0 then
			local heading=line(p,"Title","INVENTORY",ui.x,0,titleW-ui.x-5,h,math.clamp(h-16,21,29),mono,Enum.Font.Oswald,left)
			heading.FontFace=premium
		end
		local leftX=titleW+(tiny and 2 or 4)
		local sy=math.max(3,math.floor((h-math.min(42,math.max(32,h*.76)))/2))
		local field=edge(p,"SearchPaper",snow,leftX,sy,sw,h-2*sy,.035)
		easeCorner(field,5)
		local ring=rim(field,strokeColor,.50)
		local dim=C("506886")
		local clearW=ui.touch and 48 or 36
		local indent=sw>=146 and 31 or tiny and 2 or 6
		if indent>10 then
			local cy=math.floor((h-2*sy)/2)
			local lens=edge(field,"Glass",dim,10,cy-7,10,10,1)
			easeCorner(lens,5)
			local loop=rim(lens,dim,0);loop.Thickness=1.65
			local grip=edge(field,"Stem",dim,18,cy+4,7,2);grip.Rotation=44
		end
		local search=Instance.new("TextBox")
		search.Name="Search";search.ClearTextOnFocus=false;search.Text=query;search.MultiLine=false
		search.BackgroundTransparency=1;search.BorderSizePixel=0;search.TextColor3=ink
		search.PlaceholderColor3=C("4F6076");search.PlaceholderText=sw>=188 and "Search accessories" or "Search"
		search.Font=body;search.TextSize=sw<114 and 15 or 18
		search.TextXAlignment=left;search.ClipsDescendants=true;search.Parent=field
		local function fieldFit()
			box(search,indent,-sy,sw-indent-(tiny and 1 or 2)-(#query>0 and clearW or 0),h)
		end
		fieldFit()
		local function closeKey(n,x,wide,sz)
			local b=button(p,n);box(b,x,0,wide,h)
			tactile(b,nil,math.floor((wide-26)/2),math.floor((h-26)/2),5,false)
			for _,a in {-45,45} do
				local bar=edge(b,"Cross",mono,math.floor((wide-sz)/2),math.floor(h/2)-1,sz,2)
				bar.Rotation=a;bar.ZIndex=3
			end
			return b
		end
		local erase=closeKey("ClearSearch",leftX+sw-clearW,clearW,13)
		erase.Activated:Connect(function()
			if not pop and inv.active and search==ui.search then search.Text="" end
		end)
		search:GetPropertyChangedSignal("Text"):Connect(function()
			if not inv.active or pop or search~=ui.search then return end
			query=search.Text
			fieldFit();resetSelection();paint(true)
		end)
		search.Focused:Connect(function()
			if pop or search~=ui.search then search:ReleaseFocus();return end
			tween(ring,{Color=primary,Thickness=1.7,Transparency=.04},.1)
		end)
		search.FocusLost:Connect(function()
			if ring.Parent then tween(ring,{Color=strokeColor,Thickness=1,Transparency=.50},.14) end
		end)
		local fx=leftX+sw+(tiny and 1 or 4)
		local filterKey,face=hit(p,"Filter","Filter",fx,0,filterW,h,ice,function()
			if not pop then showList("Filter") end
		end,18,black,0,"filter")
		ui.filterFace,ui.filterRight,ui.sliders=face,fx+filterW,{}
		if filterW>=100 then
			local cy=math.floor(h/2)
			for k=1,2 do
				local y=cy+(k==1 and -5 or 3)
				local strip=edge(filterKey,"Rail",mono,12,y,15,2)
				local thumb=edge(filterKey,"Knob",mono,k==1 and 15 or 21,y-2,3,6)
				strip.ZIndex=3;thumb.ZIndex=3
				table.insert(ui.sliders,strip);table.insert(ui.sliders,thumb)
			end
			box(filterKey.Caption,30,0,filterW-37,h)
		end
		local rap=line(p,"TotalRAP","",fx+filterW+(tiny and 1 or 3),0,rapW-(tiny and 0 or 4),h,w<330 and 15 or 21,C("115047"))
		local close=closeKey("CloseInventory",w-closeW,closeW,19)
		close.Activated:Connect(function()
			if inv.active and not pop and close.Parent then change(3) end
		end)
		ui.search,ui.rap,ui.filter,ui.clear=search,rap,filterKey,erase
		ui.fitHeader=fieldFit
	end
	local function geometry(W,H)
		local factor=pref*.01
		local touch=UIS.TouchEnabled or W<650 or (H<420 and W<940)
		local hideDock=touch or H<420
		local land=touch and W>H and (H<500 or W>=700)
		local sides=land and (H>550 and 210 or 105) or 6
		sides=math.max(2,math.min(sides,math.floor((W-264)/2)))
		local top=math.max(inv.walletBottom or 0,touch and (H<320 and 60 or 68) or 76)
		local stop=not hideDock and deck.Position.Y.Offset-9 or ((land or not touch) and H-6 or H-(W>=580 and 208 or 108))
		if stop-top<210 then top=math.max(2,stop-210) end
		if stop-top<198 then stop=H-3;top=math.max(2,stop-210) end
		local rim=W<500 and 3 or 4
		-- In a very short split view reserve two complete 48pt targets.
		if touch and stop-top<199+rim*2 then
			stop=H;top=math.max(2,H-199-rim*2)
		end
		local room=stop-top-rim*2
		local density=touch and 1 or math.clamp(W/1470,1,1.7)
		local head=touch and 48 or math.round(41*factor*math.sqrt(density))
		local foot=touch and 48 or math.round(50*factor*math.sqrt(density))
		local usable=room-head-foot-3
		local preferred=math.round((touch and 91 or 98)*factor*density)
		local gap=math.clamp(math.floor(preferred*.037),3,6)
		local maxW=W-2*(sides+rim)
		local gutter=math.clamp(math.floor(maxW*.019),12,29)
		local inner=maxW-2*gutter
		local floorSize=touch and 81 or 84
		local cols=math.clamp(math.floor((inner+gap)/(math.max(floorSize,preferred*.922)+gap)),2,10)
		if not touch and W>=960 then cols=math.max(cols,9) end
		if W<430 and inner>=331 and factor<=1 then cols=4 end
		if W<=370 and inner>=249 then cols=math.max(3,cols) end
		local available=math.floor((inner+gap)/cols)-gap
		local side=math.min(available,usable,math.max(preferred,math.floor(available*.97)))
		-- Cap ultra-wide stock at ten columns. Scale artwork with the panel,
		-- not the full width of the monitor, so the world stays visible.
		if cols==10 then side=math.min(side,math.max(84,preferred)) end
		if usable<2*side+gap and usable>=2*floorSize+gap then side=math.floor((usable-gap)/2) end
		if not touch and usable<3*side+2*gap and usable>=3*math.max(84,math.floor(side*.90))+2*gap then side=math.floor((usable-2*gap)/3) end
		local pitch=side+gap
		local gridW=pitch*cols-gap
		local maxRows=touch and (land and 3 or 5) or 4
		local gridH=math.min(usable,maxRows*pitch-gap)
		if gridH>=3*pitch-gap and not touch then gridH=math.min(gridH,math.floor((gridH+gap)/pitch)*pitch-gap) end
		local ww=math.min(maxW,math.max(247,gridW+gutter*2))
		local hh=head+gridH+3+foot
		local x=math.floor((W-ww)/2)-rim
		local y=math.floor(top+(stop-top-hh)/2)-rim
		return {touch=touch,hideDock=hideDock,cols=cols,side=side,pitch=pitch,gap=gap,top=head,footH=foot,gridY=head,
			gridW=gridW,gridH=gridH,w=ww,h=hh,x=math.floor((ww-gridW)/2),
			left=x,upper=y,rim=rim,collapsed=touch or gridW<640,pool=0,spare={}}
	end
	local function fingerprint()
		return tostring(root.AbsoluteSize)..":"..pref..":"..deck.Position.Y.Offset..":"..tostring(UIS.TouchEnabled)..":"..inv.walletBottom
	end
	inv.walletFits=function(panelY)
		inv.panelY=panelY
		wal.Visible=inv.walletBottom>0 and panelY>=inv.walletBottom
	end
	construct=function(enter)
		local W,H=math.floor(root.AbsoluteSize.X),math.floor(root.AbsoluteSize.Y)
		if W<260 or H<210 then return end
		area=fingerprint()
		local oldItem=ui.list and math.floor(ui.list.CanvasPosition.Y/ui.pitch)*ui.cols or 0
		rarityFx:clear()
		msgSerial+=1
		tiles={}
		ui=geometry(W,H)
		local x,y,r,w,h=ui.left,ui.upper,ui.rim,ui.w,ui.h
		inv.narrow=ui.hideDock;deck.Visible=not ui.hideDock;inv.walletFits(y)
		board:ClearAllChildren()
		box(board,x,y,w+r*2,h+r*2)
		lift(board,r,r,w,h,5)
		-- Keep shape and stroke beside, never above, the pooled ViewportFrames.
		-- Studio's compositor can blank clipped descendants of decorated hosts.
		local backing=edge(board,"PaperEdge",mono,r-1,r-1,w+2,h+2,.23)
		easeCorner(backing,5)
		local backdrop=facetPaper(board,w,h,blue)
		local facets=backdrop:FindFirstChild("Prism")
		if facets then easeCorner(facets,5) end
		backdrop.Position=UDim2.fromOffset(r,r);ui.sheet=backdrop
		header()
		local list=Instance.new("ScrollingFrame");list.Name="Items"
		local extra=math.max(7,w-ui.x-ui.gridW-5)
		box(list,ui.x,ui.gridY,ui.gridW+extra,ui.gridH)
		list.Active=true;list.ClipsDescendants=true
		list.BackgroundTransparency=1;list.BorderSizePixel=0;list.ScrollBarThickness=6
		list.ScrollBarImageColor3=C("455C77");list.ScrollBarImageTransparency=.12
		list.ScrollingDirection=Enum.ScrollingDirection.Y
		list.ElasticBehavior=Enum.ElasticBehavior.Never
		list.CanvasSize=UDim2.fromOffset(0,0)
		list.Parent=backdrop
		ui.list=list
		list:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			if list==ui.list and inv.active then
				if ui.toast and not ui.changing then ui.toast.Visible=false end
				refreshWindow(false)
			end
		end)
		local footW=math.max(ui.gridW,198)
		ui.foot=edge(backdrop,"Controls",snow,math.floor((w-footW)/2),ui.gridY+ui.gridH+3,footW,ui.footH,1)
		local empty=edge(backdrop,"Empty",ink,ui.x,ui.gridY,ui.gridW,ui.gridH,1)
		ui.empty=empty
		local ey=math.floor((ui.gridH-79)/2)
		ui.emptyText=line(empty,"Message","No matches",0,ey,ui.gridW,31,22,mono)
		ui.reset=hit(empty,"ResetSearch","Show all",math.floor((ui.gridW-132)/2),ey+31,132,48,blue,function()
			if pop then return end
			filter="All";query="";ui.search.Text="";resetSelection();paint(true);sound()
		end,19)
		ui.shade=button(backdrop,"Scrim");ui.shade.Visible=false;box(ui.shade,0,0,w,h)
		ui.shade.BackgroundColor3=black;ui.shade.BackgroundTransparency=.56
		ui.shade.Selectable=false
		ui.shade.Activated:Connect(function() if inv.active and pop then dismiss() end end)
		ui.toast=line(backdrop,"Feedback","",ui.x,ui.gridY,ui.gridW,27,18,snow)
		easeCorner(ui.toast,4);ui.toast.BackgroundTransparency=.035;ui.toast.ZIndex=18;ui.toast.Visible=false
		paint(false)
		if oldItem>0 then
			ui.list.CanvasPosition=Vector2.new(0,math.clamp(math.floor(oldItem/ui.cols)*ui.pitch,0,ui.maxScroll))
			refreshWindow(false)
		end
		if data.selected then fitScroll(data.selected) end
		if pop=="Confirm" then showSale() elseif pop then showList(pop,true) end
		tag("Columns",ui.cols);tag("TileSize",ui.side)
		if enter and not reduced() then
			board.Position=UDim2.fromOffset(x,y+6);tween(board,{Position=UDim2.fromOffset(x,y)},.145)
		end
	end
	inv.show=function()
		if stress~=stressOn() then stress=stressOn(); data=InventoryModel.new(stress) end
		inv.active=true;stage.Visible=true
		construct(true)
	end
	inv.reflow=function()
		if inv.active and area~=fingerprint() then construct(false) end
	end
	inv.hide=function()
		inv.active=false;inv.narrow=false;stage.Visible=false;inv.panelY=nil
		if draft then clearDraft() end
		resetSelection();pop=nil;offer=nil;skipFuture=false
		msgSerial+=1;query="";filter="All";sortBy="Recent";area=""
		rarityFx:clear();tag("Pool",0);tag("InView",0)
		tiles={};ui={};vis={}
		board:ClearAllChildren();audio:Stop();report();layout()
	end
	inv.back=function()
		if not inv.active then return end
		if pop then dismiss()
		elseif multi or data.selected then exitBulk()
		elseif query~="" then ui.search.Text=""
		else change(3) end
	end
	report("Ready")
end
installInventory()
surface.reflow=function()
	local k=tostring(root.AbsoluteSize)..":"..pref..":"..deck.Position.Y.Offset
	if k~=lastArea then lastArea=k;rebuild() end
end
event()


end
mountMockCases()
layout()
sf:SetAttribute("Ready",true)
