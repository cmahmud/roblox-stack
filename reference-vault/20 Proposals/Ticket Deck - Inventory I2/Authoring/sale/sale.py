"""I2 sale UI patch. Applies to the embedded I1 client (not its assembly generators)."""


def apply(s):
    def once(old, new):
        nonlocal s
        assert s.count(old) == 1, old
        s = s.replace(old, new, 1)

    # Certain gallery layouts render the caption in a different source block.
    s = s.replace('saleConfirmEnabled() and "SELL" or "SELL 1"', '(row.quantity>1 or saleConfirmEnabled()) and "SELL" or "SELL 1"')
    s = s.replace('("Sell "..#ids)', '("Sell "..compact(eligible.quantity))')
    once('\tlocal function dropPopup()\n', r'''	local draft
	local function clearDraft()
		draft=nil
		tag("SaleMode","");tag("OfferQuantity",0);tag("OfferTotal",0)
		tag("OfferValid",false);tag("OfferLimit",0)
	end
	local function dropPopup()
		if draft then clearDraft() end
''')
    once('\t\tresetSelection();pop=nil;offer=nil;skipFuture=false', '\t\tif draft then clearDraft() end\n\t\tresetSelection();pop=nil;offer=nil;skipFuture=false')
    a = s.index('\tshowSale=function()\n', s.index('local function installInventory()'))
    b = s.index('\tlocal function header()', a)
    return s[:a] + r'''	-- I2: the amount sheet is a quantity picker, not a second confirmation.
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
''' + s[b:]
