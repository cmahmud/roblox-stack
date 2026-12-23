from pathlib import Path
import hashlib
home=Path.home()/'ROBLOX/Project Knowledge/20 Proposals'
old=home/'Ticket Deck v3 - Build 11 Prototype/Authoring/TicketDeckV3.client.luau'
a=old.read_text()
def rep(x,y):
 global a
 assert a.count(x)==1,(x[:100],a.count(x))
 a=a.replace(x,y,1)
def span(x,y,new):
 global a
 start=a.index(x);end=a.index(y,start);a=a[:start]+new+a[end:]
rep('local TS=game:GetService("TweenService")','local TS=game:GetService("TweenService")\nlocal RS=game:GetService("RunService")')
rep('sf.Name="TicketDeckV3"','sf.Name="TicketDeckV4"')
rep('local fonts={body=Enum.Font.GothamMedium, bold=Enum.Font.GothamBold, head=Enum.Font.Oswald, number=Enum.Font.Code}','''local fonts={body=Enum.Font.GothamMedium,bold=Enum.Font.GothamBold,head=Enum.Font.Oswald,number=Enum.Font.GothamBold}
local premium=Font.fromEnum(Enum.Font.Oswald)
premium.Weight=Enum.FontWeight.Bold''')
rep('t.Text=value;t.Font=fonts[selectedFont];t.TextSize=size;t.TextColor3=col or white','''t.Text=value;t.Font=fonts[selectedFont];t.TextSize=size;t.TextColor3=col or white
	if selectedFont=="head" then t.FontFace=premium end''')
rep('local tone=C("101A24")','local tone=C("101E2B")')
rep('local green=C("3DEC9C")','local green=C("42DB8F")')
rep('local gold=C("FFD470")','local gold=C("FFD079")')
rep('local deck=frame(root,"Deck",ink,1);bevel(deck,tone,.54)\nbar(deck,.012,.94,.976,.018,C("91A8B3"),.68)','''local deck=frame(root,"Deck",ink,1);bevel(deck,tone,.64)
bar(deck,.012,.952,.976,.020,C("96B2BC"),.60)
local function enamel(f,top,base,bottom)
	local g=Instance.new("UIGradient")
	g.Rotation=90;g.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,top),ColorSequenceKeypoint.new(.23,base),ColorSequenceKeypoint.new(1,bottom)})
	g.Parent=f
	return g
end''')
rep('local paper=bevel(wal,C("101B27"),.17)','local paper=bevel(wal,C("FFFFFF"),.14)\nenamel(paper,C("25414A"),C("122733"),C("0B1B28"))')
span('elseif id==9 then','\n\tend\n\treturn f','''elseif id==9 then -- mint bundles, split cornerstone, two raised edge lines
		R(5,3,18,12,d);R(6,3,15,1,h);R(3,6,19,13,d);R(1,7,20,14,d);R(1,7,20,12,p)
		R(3,9,16,8,i);R(4,10,14,6,d);L(11,9,16,12,2,h);L(16,12,11,15,2,p);L(11,15,6,12,2,p);L(6,12,11,9,2,h)
		R(10,11,2,3,h);R(1,7,20,1,h);R(4,11,2,1,h);R(17,13,2,1,h)
	else -- collector ticket: edge notches, sunburst stamp and perforated stub
		R(3,5,18,16,d);R(3,4,18,15,p);R(1,6,22,4,p);R(1,13,22,4,p);R(4,4,16,1,h)
		L(6,12,12,12,2,i);L(9,8,9,16,2,i);L(6,9,12,15,1,i);L(12,9,6,15,1,i)
		for a=6,15,3 do R(16,a,1.5,2,i) end;R(19,7,1,8,d)''')
rep('local grip=button(wal,"MoveWallet")','local grip=button(wal,"Options")')
rep('for j=1,3 do bar(grip,.43,.28+j*.10,.14,.062,subtle,.24) end','''for j=1,3 do bar(grip,.42,.27+j*.10,.12,.057,subtle,.18) end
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
local done=drawOptButton(opts,"Done")''')
rep('s1.Volume=.27;s1.PlaybackSpeed=1.18','s1.Volume=.38;s1.PlaybackSpeed=1.14')
rep('s2.Volume=.15;s2.PlaybackSpeed=.74','s2.Volume=.23;s2.PlaybackSpeed=.82')
rep('lastSound=os.clock();s.TimePosition=0;s:Play()','''lastSound=os.clock()
	if s==s1 then s.PlaybackSpeed=1.10+((sf:GetAttribute("Balance") or 0)%60)/300 end
	s.TimePosition=0;s:Play()''')
rep('local balance=10000','local balance,tickets=10000,36\nlocal MAX=9007199254740991')
span('vv.Changed:Connect','local layout','''local function compact(v)
	v=math.clamp(math.floor(v),0,MAX)
	if v<1000000 then return comma(v) end
	for _,unit in ipairs({{1e15,"Q"},{1e12,"T"},{1e9,"B"},{1e6,"M"}}) do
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
''')
rep('q.f.BackgroundColor3=i==1 and (q.press and C("23BC79") or q.hover and C("60F3A7") or green) or (selected==i and C("253E50") or tone)','''q.f.BackgroundColor3=i==1 and (q.press and C("C1E8CD") or q.hover and C("F0FFF2") or C("FFFFFF")) or (selected==i and C("284654") or tone)''')
rep('q.f.BackgroundTransparency=i==1 and 0 or (selected==i and .04 or q.hover and .12 or .29)','''q.f.BackgroundTransparency=i==1 and 0 or (selected==i and .02 or q.hover and .12 or .27)
	if q.index then q.index.BackgroundTransparency=selected==i and .01 or q.hover and .12 or .41 end''')
rep('local y=q.press and 3 or q.hover and -2 or 0','local y=q.press and (i==1 and 5 or 3) or q.hover and -2 or 0')
rep('q.rule.Visible=i~=1','q.rule.Visible=i~=1')
rep('tween(q.face,{Position=UDim2.new(0,2,0,2+y)},force and 0 or q.press and .06 or .13)','tween(q.face,{Position=UDim2.new(0,2,0,2+y)},force and 0 or q.press and .055 or .15)')
rep('local function change(i)\n\tlocal before=selected','local function change(i)\n\topts.Visible=false\n\tlocal before=selected')
rep('local pad=frame(b,"PlungerSocket",C("073F32"),i==1 and .11 or 1)','''local pad=frame(b,"PlungerSocket",C("075545"),i==1 and .04 or 1)
	if i==1 then bevel(pad,C("104B3E"),0);bar(pad,.03,.86,.94,.10,C("153E36"),0) end''')
rep('local f=bevel(face,i==1 and green or tone,i==1 and 0 or .29)','''local f=bevel(face,i==1 and white or tone,i==1 and 0 or .27)
	if i==1 then enamel(f,C("73EEA6"),C("3DD28B"),C("20915F")) end''')
rep('bar(face,.07,.050,.86,.017,C("C8F9D7"),.45)','''bar(face,.048,.050,.902,.021,C("DBFFE4"),.31)
		bar(face,.07,.91,.86,.023,C("0A6249"),.18)''')
rep('local ic=art(face,i,i==1 and C("134536") or colors[i],i==1 and green or tone)','''local inlay=frame(face,"IconSeat",i==1 and C("145744") or C("182632"),i==1 and .13 or .22)
	local index=bar(face,.34,0,.32,.03,colors[i],.55)
	local ic=art(face,i,i==1 and C("D6F8E7") or colors[i],i==1 and C("19594A") or tone)''')
rep('local q={button=b,pad=pad,face=face,f=f,rule=rule,ic=ic,title=t,sub=sub}','local q={button=b,pad=pad,face=face,f=f,rule=rule,ic=ic,title=t,sub=sub,inlay=inlay,index=index}')
span('layout=function()','root:GetPropertyChangedSignal', '''layout=function()
	local size=root.AbsoluteSize
	local w,h=math.floor(size.X),math.floor(size.Y)
	if w<260 or h<210 then return end
	local portrait=h>w
	local touch=UIS.TouchEnabled or (not portrait and h<590 and w<1120)
	local landscape=not portrait and touch
	local factor=pref/100
	local two=portrait or (landscape and w<500)
	local rows=two and 2 or 1
	local reserve=portrait and math.clamp(math.floor(h*.215),128,188) or landscape and math.clamp(math.floor(h*.27),90,126) or 21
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
	local yy=math.max(58,h-reserve-dy)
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
	box(wal,wx,wy,ww,wh)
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
	local mh=touch and 108 or 116
	local anchor=selected>0 and cells[selected].button.AbsolutePosition.X-deck.AbsolutePosition.X or 3
	local left=math.clamp(xx+anchor+7,12,math.max(12,w-mw-12))
	local top=yy-mh-(effectiveTop and 9 or wh+16)
	box(tray,left,math.max(6,top),mw,mh)
	box(trayK,15,11,mw-88,15);box(trayH,15,25,mw-90,32);box(trayD,15,63,mw-30,mh-65)
	box(trayGlyph,mw-86,29,24,24);box(close,mw-49,5,48,48)
	local ow,oh=256,124
	local ox=math.clamp(wx+ww-ow,12,math.max(12,w-ow-12))
	local oy=effectiveTop and wy+wh+7 or wy-oh-7
	if oy+oh>yy-6 then oy=wy-oh-7 end
	box(opts,ox,math.max(4,oy),ow,oh)
	box(optTitle,13,5,200,16)
	for j,k in ipairs(szButtons) do box(k[1],12+(j-1)*79,26,74,43);k[2].BackgroundColor3=pref==k[4] and C("235E53") or C("173441") end
	box(relocate,12,75,146,42);box(done,165,75,79,42)
	relText.Text=walletTop and "Dock wallet" or "Top center wallet"
	sf:SetAttribute("Layout",portrait and "Portrait 4×2" or landscape and (two and "Compact landscape 4×2" or "Landscape rail") or "Desktop rail")
	sf:SetAttribute("DockWidth",dx)
	sf:SetAttribute("UIScale",pref)
end
''')
span('grip.Activated:Connect','close.Activated:Connect','''local function toggleWallet()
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
done.Activated:Connect(function() opts.Visible=false;play(s2) end)
for _,k in ipairs(szButtons) do k[1].Activated:Connect(function() pref=k[4];layout();play(s2) end) end
if RS:IsStudio() then
	-- Diagnostics are available only in local Studio. Not an economy API.
	local function checks()
		local v=sf:GetAttribute("QA_Bux");local t=sf:GetAttribute("QA_Tix")
		if type(v)=="number" and v==v and v>=0 and v<=MAX then
			balance=math.floor(v);sf:SetAttribute("Balance",balance);tween(vv,{Value=balance},0)
		end
		if type(t)=="number" and t==t and t>=0 and t<=MAX then
			tickets=math.floor(t);sf:SetAttribute("Tix",tickets);tval.Text=compact(tickets)
		end
		local p=sf:GetAttribute("QA_Scale");if p==90 or p==100 or p==115 then pref=p end
		local m=sf:GetAttribute("QA_Wallet");if m=="Top" or m=="Docked" then walletTop=m=="Top" end
		layout()
	end
	for _,k in ipairs({"QA_Bux","QA_Tix","QA_Scale","QA_Wallet"}) do sf:GetAttributeChangedSignal(k):Connect(checks) end
end
''')
rep('walletTop=not walletTop;sf:SetAttribute("WalletPlacement",walletTop and "Upper right" or "Docked");layout()','toggleWallet()')
rep('if k.KeyCode==Enum.KeyCode.Escape and selected~=0 then change(selected)','if k.KeyCode==Enum.KeyCode.Escape and opts.Visible then opts.Visible=false\n\telseif k.KeyCode==Enum.KeyCode.Escape and selected~=0 then change(selected)')
rep('q.Name=tagname;q.Size','q.Name=tagname;q.Size')
# Keep prototype identity in markup so the assembly verifier can check exact resulting Source.
a=a.replace('-- Ticket Deck v3:','-- Ticket Deck v4:').replace('local repaint={}\n','')
# Adjust exact-number threshold safely in the narrowest wallet and size; six digits remain exact for Bux if available, smaller tickets abbreviate earlier.
rep('local function compact(v)','local function compact(v,shortWallet)')
rep('if v<1000000 then return comma(v) end','if v<(shortWallet and 10000 or 1000000) then return comma(v) end')
rep('{1e9,"B"},{1e6,"M"}}','{1e9,"B"},{1e6,"M"},{1e3,"K"}}')
rep('tval.Text=compact(tickets)','tval.Text=compact(tickets,true)')
p=Path(__file__).parent
local=(p/'TicketDeckV4.client.luau')
local.write_text(a)
build=home/'Deepways Polish - World Build 11/Case Clicker - Deepways Polish World Build 11.rbxlx'
prior=home/'Ticket Deck v3 - Build 11 Prototype/Case Clicker - Ticket Deck v3 Playtest.rbxlx'
project=home/'Ticket Deck v4 - Build 11 Prototype'
out=project/'Case Clicker - Ticket Deck v4 Playtest.rbxlx'
b=build.read_bytes();v=prior.read_bytes()
sha=lambda x:hashlib.sha256(x).hexdigest()
assert sha(b)=='403609ba4f88b240feaad3ff42c3c1a6d73ffa20046e459e8cca6d6db120b173'
assert sha(v)=='a9d674d4e04444b5a893777ba61e1f863c70dfe01ad6aa0f4e573921d51c57f8'
assert (project/'Backups/Build 11 - pre-v4.rbxlx').read_bytes()==b
assert (project/'Backups/Ticket Deck v3 - pre-v4.rbxlx').read_bytes()==v
key=b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'
i=v.index(key); j=v.index(b'</Item>',i)+len(b'</Item>')
assert v.count(key)==1 and b'TicketDeckV3' in v[i:j]
g=v[i:j];k=g.index(b'<![CDATA[')+len(b'<![CDATA['); l=g.index(b']]>',k)
n=(g[:k]+a.encode()+g[l:]).replace(b'<string name="Name">TicketDeckV3</string>',b'<string name="Name">TicketDeckV4</string>',1)
new=v[:i]+n+v[j:]
assert new.replace(n,g,1)==v
out.write_bytes(new)
print('Wrote only TicketDeckV4 script, all other place bytes retained:',sha(new))

