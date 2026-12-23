"""Ticket Deck I4. Compose with the independently reviewed overlay, filters and gallery.
Operates on an in-memory I3 client string, never on a place or a game session.
"""
def apply(s):
    def edit(a,b):
        nonlocal s
        if s.count(a)!=1: raise ValueError(('expected exactly 1 anchor',s.count(a),a[:90]))
        s=s.replace(a,b,1)
    def section(a,z,b):
        i=s.index(a)
        j=s.index(z,i+len(a))
        edit(s[i:j],b)
    # The visible color and trim are in a decorative branch. Stock and Reserve
    # retain plain clipping so Roblox can composite the gallery and inspection.
    edit('-- RarityBackdrop / I2 / Ticket Deck','-- RarityBackdrop / I4 / Ticket Deck')
    edit('local function printStock(t,dark)', '''-- Optional rounding applies only to decorative leaves. A UICorner is not a
-- clipping mask for descendants, and the viewport must stay in a sibling branch.
local function soften(t,layer)
	if t.radius>0 then
		local cut=Instance.new("UICorner")
		cut.CornerRadius=UDim.new(0,t.radius);cut.Parent=layer
	end
end
local function printStock(t,dark)''')
    edit('label.Parent=t.root\n\t\t\tt.imprint=label','soften(t,label)\n\t\t\tlabel.Parent=t.root\n\t\t\tt.imprint=label')
    edit('plane=fold(group,"Face",white,.11,-56,cutLight)\n\t\t}', '''plane=fold(group,"Face",white,.11,-56,cutLight)
		}
		soften(t,t.folds.side);soften(t,t.folds.top);soften(t,t.folds.plane)''')
    edit('function Clock:mount(face,tier,id)\n\tlocal t=setmetatable({owner=self,face=face,visible=false},Tile)', '''function Clock:mount(face,tier,id,radius)
	local t=setmetatable({owner=self,face=face,visible=false,radius=radius or 0},Tile)''')
    edit('t.root.ZIndex=1\n\tt.foil=piece(t.root,"Foil",white,0)', '''t.root.ZIndex=1
	if t.radius>0 then
		t.root.BackgroundTransparency=0
		soften(t,t.root)
	end
	t.foil=piece(t.root,"Foil",white,0)
	soften(t,t.foil)''')
    edit('self.aura=piece(self.root,"Iridescence",white,0)','self.aura=piece(self.root,"Iridescence",white,0)\n\t\t\tsoften(self,self.aura)')
    edit('self.face.BackgroundColor3=on and palette[self.tier]:Lerp(white,self.tier==8 and .04 or .09) or palette[self.tier]', '''local color=on and palette[self.tier]:Lerp(white,self.tier==8 and .035 or .072) or palette[self.tier]
	self.face.BackgroundColor3=color
	if self.radius>0 then self.root.BackgroundColor3=color end''')
    edit('local ribbon = stops({{0,1},{.28,.99},{.397,.21},{.468,.77},{.568,0},{.76,.98},{1,1}})', '''local amethyst = stops({{0,1},{.19,1},{.37,.58},{.48,.10},{.59,.56},{.69,.92},{.82,1},{1,1}})
local ribbon = stops({{0,1},{.27,1},{.39,.37},{.452,.88},{.537,.17},{.558,0},{.616,.67},{.76,1},{1,1}})''')
    edit('''{7.05,.231,ivory,28,edge,ivory},
	{7.25,.211,violet,-31,satin,hex("FFF1FF")},
	{6.20,.287,hex("FFF1A1"),24,ribbon,ivory},
	{9.90,.164,silver,21,silverLine,hex("ECF6FF")}''','''{7.05,.246,ivory,28,edge,ivory},
	{7.25,.226,violet,-31,amethyst,hex("FFF1FF")},
	{6.85,.298,hex("FFE991"),24,ribbon,ivory},
	{10.2,.153,silver,21,silverLine,hex("ECF6FF")}''')
    edit('local function sample(t,elapsed)', '''-- Avoid invalidating the display list for sub-byte alpha changes. Slow satin
-- spans several dozen pixels; the narrow premium reflections keep full cadence.
local function sheen(layer,alpha)
	if math.abs(layer.BackgroundTransparency-alpha)>=1/255 then
		layer.BackgroundTransparency=alpha
	end
end
local function sample(t,elapsed)''')
    edit('''local shift=q*2.28-1.14
	t.gradient.Offset=Vector2.new(shift,0)''','''local shift=q*2.28-1.14
	if tier>=5 then shift+=.065*math.sin(6.283185*q) end
	t.gradient.Offset=Vector2.new(shift,0)''')
    edit('t.foil.BackgroundTransparency=1-m[2]*(.71+.29*pulse)', 'sheen(t.foil,1-m[2]*(.72+.28*pulse))')
    edit('t.aura.BackgroundTransparency=1-(tier==6 and .108 or .071)*pulse', 'sheen(t.aura,1-(tier==6 and .083 or .062)*pulse)')
    edit('local span=tier==8 and .32 or .48','local span=tier==8 and .26 or tier==7 and .45 or .36')
    edit('d.BackgroundTransparency=1-(i==1 and .72 or .58)*math.sin(v*math.pi)^2', 'd.BackgroundTransparency=1-(i==1 and .65 or .50)*math.sin(v*math.pi)^2')
    edit('local function pose(t,still)\n\tt.foil.Visible=not still', '''local function pose(t,still)
	t.since=0
	t.foil.Visible=not still''')
    edit('for t in pairs(c.active) do sample(t,delta) end','''for t in pairs(c.active) do
		t.since+=delta
		if t.tier>=5 or t.since>=1/12 then
			sample(t,t.since);t.since=0
		end
	end''')
    edit('local rarityFx=RarityBackdrop.new(reduced)', '''local rarityFx=RarityBackdrop.new(function()
		return reduced() or (RS:IsStudio() and sf:GetAttribute("InventoryBenchFxOff")==true)
	end)''')
    edit('''b.BackgroundColor3=C("52657B");b.BackgroundTransparency=0
		local face=edge(b,"Stock",stock[row.rarity],1,1,s-2,s-2)
		t.face=face
		t.fx=rarityFx:mount(face,row.rarity,row.id)''','''b.BackgroundTransparency=1
		local face=edge(b,"Stock",stock[row.rarity],1,1,s-2,s-2,1)
		t.face=face
		t.fx=rarityFx:mount(face,row.rarity,row.id,math.clamp(math.round(s*.035),3,5))
		rim(t.fx.root,strokeColor,.67)''')
    edit('local minSize=math.max(12,math.floor(maxSize*.82))','local minSize=math.max(13,math.floor(maxSize*.84))')
    edit('px=math.clamp(math.floor(s*.142),12,19)','px=math.clamp(math.round(s*.144),12,19)')
    edit('t.value=line(face,"Value","",3,t.base,d-6,priceH,priceH+2,black,Enum.Font.SourceSansItalic)', 't.value=line(face,"Value","",3,t.base,d-6,priceH,priceH+2,black,body)')
    edit('t.qty=line(face,"Quantity","",16,d-qtyH-2,d-32,qtyH,qtyH+2,black)', 't.qty=line(face,"Quantity","",16,d-qtyH-2,d-32,qtyH,qtyH+1,black,body)')
    edit('''t.value.TextColor3=dark and C("F2F4FF") or C("162031")
		t.qty.TextColor3=dark and snow or black''','''t.value.TextColor3=dark and C("F1F8FF") or C("0D2130")
		t.qty.TextColor3=dark and C("DFE9FA") or C("1D2A3C")''')
    # Keep the approval, lock, stale quote, split stack, cancellation and intent
    # checks intact. The receipt uses the filter popover's optical padding and ink.
    edit('''	showSale=function()
		local d=draft''','''	-- Resolve count / payout / action lanes from the usable board, not the
	-- monitor. In the shortest landscape rectangle the checkbox moves beside
	-- the payout so every input still gets a physical 48px hit region.
	local function amountSheet(view,scalePct,adjustable,confirmation)
		local w=math.min((view.headerW or view.w)-14,math.round(526*scalePct/100))
		local inset=w<320 and 8 or 11
		local maxH=view.h-8
		local stacked=adjustable and w<416
		local row=view.touch and 48 or 44
		local top=row+(stacked and 24 or 0)
		local action=view.touch and 48 or 42
		local check=confirmation and (view.touch and 48 or 33) or 0
		local join=confirmation and maxH-top-action-check<50
		local left=maxH-top-action-(join and 0 or check)
		local pad=math.clamp(math.floor((left-48)/2),0,7)
		local sum=math.min(view.touch and 56 or 60,left-pad*2)
		return {w=w,h=pad*2+top+action+sum+(join and 0 or check),x=inset,y=pad,
			top=top,stacked=stacked,row=row,action=action,check=check,join=join,sum=sum}
	end
	showSale=function()
		local d=draft''')
    section('''		local width=math.min(ui.w-14,math.round(558*pref/100))''','''		local function live()
			return inv.active and pop=="Confirm"''','''		local spec=amountSheet(ui,pref,adjustable,d.confirm)
		local width,height,inset=spec.w,spec.h,spec.x
		local stacked,entryH,action,checkH,join,sumH=spec.stacked,spec.row,spec.action,spec.check,spec.join,spec.sum
		local top=spec.top+spec.y
		local panel=mask("Confirm",width,height)
		if not reduced() then
			local shell=panel.Parent
			local target=shell.Position
			shell.Position=UDim2.fromOffset(target.X.Offset,target.Y.Offset-4)
			tween(shell,{Position=target},.135)
		end
''')
    edit('''local topBar=edge(panel,"AmountBar",ice,0,0,width,top)''','''local innerW=width-inset*2
		local topBar=edge(panel,"AmountBar",snow,inset,spec.y,innerW,spec.top,1)
		edge(panel,"Rule",strokeColor,inset,top,innerW,1,.77)''')
    section('''			local captionW=stacked and width or math.floor(width*.42)''','''			field=Instance.new("TextBox")
			field.Name="Amount"''','''			local captionW=stacked and innerW or math.floor(innerW*.397)
			local y=stacked and 24 or 0
			local x=stacked and 0 or captionW
			local fieldW=innerW-x-3*48-6
			local cap=exact(d.limit)
			if not stacked then
				line(topBar,"AmountTitle","Sell quantity",3,0,x-7,entryH-19,20,mono,bold,left)
			end
			line(topBar,"Product",title.."  ×"..cap,3,stacked and 0 or entryH-20,captionW-7,
				stacked and 24 or 19,stacked and 18 or 16,C("40536E"),body,stacked and center or left)
			local plate=edge(topBar,"AmountField",C("F7FAFF"),x+51,y+5,fieldW,entryH-10)
			easeCorner(plate,5)
			track=rim(plate,primary,.49);track.Name="Track"
''')
    edit('''box(field,x+48,y,fieldW,entryH);field.Parent=topBar
			track=edge(topBar,"Track",blue,x+48,y+entryH-2,fieldW,2)
			field.Focused:Connect(function()
				if not live() then return end''','''field.BackgroundTransparency=1
			box(field,x+51,y,fieldW,entryH);field.Parent=topBar
			field.FocusLost:Connect(function()
				if live() then track.Transparency=.49;plate.BackgroundColor3=C("F7FAFF") end
			end)
			field.Focused:Connect(function()
				if not live() then return end
				track.Transparency=.03;plate.BackgroundColor3=snow''')
    section('''			hit(topBar,"TakeOne"''','''		local span=join and math.floor(width*.55) or width''','''			hit(topBar,"TakeOne","−",x,y,48,entryH,washBlue,function() adjust(-1) end,25,primary,0,"filter")
			hit(topBar,"AddOne","+",x+54+fieldW,y,48,entryH,washBlue,function() adjust(1) end,25,primary,0,"filter")
			hit(topBar,"SellAll","All",innerW-48,y,48,entryH,C("EDF3FF"),function() adjust(0) end,18,primary,0,"filter")
		else
			local titleText=line(topBar,"Product",title,3,0,innerW-6,spec.top,21,mono)
			titleText.TextWrapped=true
		end
''')
    edit('local headline=line(panel,"Total","",3,top,span-6,sumH,width<362 and 26 or 35,black,body)','local headline=line(panel,"Total","",3,top,span-6,sumH,width<362 and 25 or 32,black,body)')
    edit('''local w=join and width-span or width
			local centerX=math.floor(w/2)
			local confirmBox=button(panel,"DontAskAgain")
			box(confirmBox,join and span or 0,join and top or top+sumH,w,checkH)
			local tickX=math.max(3,centerX-73)
			local tick=edge(confirmBox,"Box",mono,tickX,math.floor(checkH/2)-9,18,18)
			local inner=edge(tick,"Interior",snow,2,2,14,14)
			local caption=line(confirmBox,"Caption","Don't ask again",tickX+25,0,w-tickX-29,checkH,18,black,body,left)
			caption.TextWrapped=join''','''local w=join and width-span-3 or math.min(width-8,168)
			local centerX=math.floor(w/2)
			local confirmBox=button(panel,"DontAskAgain")
			box(confirmBox,join and span or math.floor((width-w)/2),
				join and top+math.floor((sumH-checkH)/2) or top+sumH,w,checkH)
			local tickX=math.max(3,centerX-68)
			local tick=edge(confirmBox,"Box",strokeColor,tickX,math.floor(checkH/2)-9,18,18)
			local inner=edge(tick,"Interior",snow,1,1,16,16)
			tick.ZIndex=3;easeCorner(tick,4);easeCorner(inner,3)
			local caption=line(confirmBox,"Caption","Don't ask again",tickX+25,0,w-tickX-29,checkH,17,mono,body,left)
			caption.TextWrapped=join
			tactile(confirmBox,caption,1,3,4,false)''')
    edit('''inner.BackgroundColor3=skipFuture and mono or snow
				if skipFuture then mark(inner,7,7,snow) end''','''tick.BackgroundColor3=skipFuture and primary or strokeColor
				inner.BackgroundColor3=skipFuture and primary or snow
				easeCorner(inner,3)
				if skipFuture then mark(inner,8,8,snow) end''')
    edit('tick.ZIndex=3;easeCorner(tick,4);easeCorner(inner,3)','tick.ZIndex=3;easeCorner(tick,4)')
    edit('''local centerX=math.floor(width/2)
		local armed=false
		local confirm,valid''','''local half=math.floor((innerW-5)/2)
		local leftX,rightX=inset,width-inset-half
		local bottom=height-spec.y-action
		local armed=false
		local confirm,confirmFace,valid''')
    edit('''confirm.BackgroundColor3=enabled and mint or ice''','''confirmFace.BackgroundColor3=enabled and mint or ice''')
    edit('''track.BackgroundColor3=valid and C("3569B3") or trouble''','''track.Color=valid and C("3569B3") or trouble''')
    edit('''headline.TextColor3=valid and black or trouble''','''headline.TextColor3=valid and C("143D34") or trouble''')
    edit('''commit=hit(panel,"ConfirmSale","SELL",multi and 0 or width-centerX,height-action,centerX,action,mint,function()''','''commit,confirmFace=hit(panel,"ConfirmSale","Sell",multi and leftX or rightX,bottom,half,action,mint,function()''')
    edit('''doneSale(q)
			end,21)
			confirm=commit;syncButton()''','''doneSale(q)
			end,20,C("103B27"),0,"menu")
			confirm=commit;syncButton()''')
    edit('''hit(panel,"CancelSale","CANCEL",multi and centerX or 0,height-action,width-centerX,action,coral,dismiss,21)''','''hit(panel,"CancelSale","Cancel",multi and rightX or leftX,bottom,half,action,coral,dismiss,20,C("501D24"),0,"menu")''')
    return s
