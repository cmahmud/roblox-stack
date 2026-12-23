-- Ticket Deck / Shop S1. Local presentation only.
-- The same art, I4 faceted stock, native type and audio settings follow every route.
return function(ctx, Model, Art)
    local surface, sf, root = ctx.surface, ctx.sf, ctx.root
    local session = Model.new()
    local rgb, rect = Color3.fromHex, UDim2.fromOffset
    local ink, muted, white = rgb("233044"), rgb("435773"), rgb("FFFFFF")
    local sea, mint, shell, peach = rgb("16583F"), rgb("90E7AE"), rgb("DDE9FF"), rgb("FFD7AB")
    local rule, danger = rgb("A7B9D0"), rgb("992B3A")
    local bold, body, display = Enum.Font.SourceSansBold, Enum.Font.SourceSansSemibold, Enum.Font.Oswald
    local headFont = Font.fromEnum(display)
    headFont.Weight = Enum.FontWeight.Bold
    local L, R, M = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right, Enum.TextXAlignment.Center
    local tabNames = {"TabPasses","TabBoosts","TabBux","TabCodes"}
    local tabTints = {rgb("FFBCB7"),rgb("BCDBFF"),mint,rgb("DECAFF")}
    local tints = {
        skip="B6DEFF", unobtainables="D7C5FD", vip="FFE698", double="B1EBBD", radio="B7DEFF",
        tag="FFC5D4", luck15="BDEDD9", luck30="C6DAFF", bux19="D1F6E1", bux49="C0E9FD",
        bux99="D7D5FF", bux249="FFE4B3", bux499="FFD4D5",
    }
    local summaries = {
        unobtainables="Eligible case drops", vip="Tag, lounge & R15", double="2x per click",
        radio="In-game stations", tag="Requires VIP",
    }
    local state, tab, receipt, product, fromEditor = "Closed", 1, nil, nil, false
    local hint, bad = nil, false
    local cachedArea, view, panel, scroll, redraw
    local draft, codeText, codeResult = nil, "", nil
    local bookmarks, timeLabel, boostLabel, timerLabel = {}, nil, nil, nil
    local liveTag, tagHue, timerConn, lastTick = nil, 0, nil, -1
    local function attr(key,v)
        key = "Shop"..key
        if sf:GetAttribute(key)~=v then sf:SetAttribute(key,v) end
    end
    local function report(action)
        local owned={}
        for _,item in ipairs(Model.passes) do if session:owns(item.id) then table.insert(owned,item.id) end end
        attr("OwnedCount",#owned)
        attr("S1Owned",table.concat(owned,","))
        attr("S1Tab",Model.tabs[tab]);attr("S1Product",product and product.id or "")
        attr("S1State",state)
        attr("State",state)
        attr("Section",Model.tabs[tab])
        attr("Product",product and product.id or "")
        if action then attr("LastAction",action) end
    end
    local function money(n)
        local s=tostring(n)
        local first=#s%3
        if first==0 then first=3 end
        local result=s:sub(1,first)
        for p=first+1,#s,3 do result..=","..s:sub(p,p+2) end
        return result
    end
    local function dims(o,x,y,w,h)
        o.Position=rect(math.round(x),math.round(y))
        o.Size=rect(math.max(1,math.floor(w)),math.max(1,math.floor(h)))
        return o
    end
    local function rounded(o,r)
        local c=Instance.new("UICorner")
        c.CornerRadius=UDim.new(0,r or 4)
        c.Parent=o
    end
    local function rim(o,c,a)
        local s=Instance.new("UIStroke")
        s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
        s.Color=c or rule
        s.Thickness=1
        s.Transparency=a or .25
        s.Parent=o
        return s
    end
    local function box(p,n,x,y,w,h,col,a,r)
        local v=Instance.new("Frame")
        v.Name=n
        v.BackgroundColor3=col or white
        v.BackgroundTransparency=a or (col and 0 or 1)
        v.BorderSizePixel=0
        dims(v,x,y,w,h)
        if r then rounded(v,r) end
        v.Parent=p
        return v
    end
    local function text(p,n,value,x,y,w,h,sz,col,f,align,wrap)
        local t=Instance.new("TextLabel")
        t.Name=n
        t.BackgroundTransparency=1
        t.BorderSizePixel=0
        t.Text=tostring(value)
        t.TextColor3=col or ink
        t.TextXAlignment=align or M
        t.Font=f or bold
        if f==display then t.FontFace=headFont end
        t.TextSize=sz
        t.TextScaled=true
        t.TextWrapped=wrap==true
        local bound=Instance.new("UITextSizeConstraint")
        bound.MinTextSize=math.min(10,sz)
        bound.MaxTextSize=sz
        bound.Parent=t
        dims(t,x,y,w,h)
        t.Parent=p
        return t
    end
    local function art(p,key,x,y,d)
        local shellArt=box(p,"Art_"..key,x,y,d,d)
        Art.mount(shellArt,key,2)
        return shellArt
    end
    local function paper(p,w,h,accent)
        local v=ctx.facetPaper and ctx.facetPaper(p,w,h,accent) or box(p,"CutPaper",0,0,w,h,white)
        rounded(v,5)
        local cut=v:FindFirstChild("Prism")
        if cut then rounded(cut,5) end
        return v
    end
    local function pulse(v,x,y,amt)
        if not ctx.reduced() then
            v.Position=rect(x,y+amt)
            ctx.tween(v,{Position=rect(x,y)},.185,Enum.EasingStyle.Quint)
        end
    end
    local function interactive(p,n,x,y,w,h,fn)
        local pane=panel
        local b=Instance.new("TextButton")
        b.Name=n
        b.AutoButtonColor=false
        b.Text=""
        b.BackgroundTransparency=1
        b.BorderSizePixel=0
        b.Active=true
        b.Selectable=true
        dims(b,x,y,w,h)
        b.Parent=p
        local tint=box(b,"Feedback",1,1,w-2,h-2,rgb("305992"),1,5)
        tint.ZIndex=12
        local down, hot, dragStart=false,false,nil
        local function glow()
            if b.Parent then ctx.tween(tint,{BackgroundTransparency=down and .85 or hot and .927 or 1},down and .055 or .105) end
        end
        b.MouseEnter:Connect(function()
            if not view.touch then hot=true;glow() end
        end)
        b.MouseLeave:Connect(function() down=false;hot=false;glow() end)
        local function pointer(input)
            return input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1
        end
        b.InputBegan:Connect(function(input)
            if pointer(input) then
                down=true
                dragStart=scroll and b:IsDescendantOf(scroll) and scroll.CanvasPosition.Y or nil
                glow()
            end
        end)
        b.InputEnded:Connect(function(input) if pointer(input) then down=false;glow() end end)
        b.Activated:Connect(function(input)
            if not surface.active or not b.Parent or panel~=pane then return end
            down=false;glow()
            if input and pointer(input) and dragStart and scroll and math.abs(scroll.CanvasPosition.Y-dragStart)>6 then return end
            fn()
        end)
        return b
    end
    local function action(p,n,label,x,y,w,h,color,fn)
        local b=interactive(p,n,x,y,w,h,fn)
        local inset=view.touch and 4 or 2
        local face=box(b,"Face",1,inset,w-2,h-2*inset,color,0,5)
        rim(face,rgb("405774"),.76)
        local cap=text(b,"Caption",label,5,0,w-10,h,18,ink)
        return b,cap,face
    end
    local function field(p,n,initial,placeholder,x,y,w,h,update,enter)
        local boxFrame=box(p,n.."Field",x,y+2,w,h-4,white,0,5)
        local stroke=rim(boxFrame,rule,.14)
        local input=Instance.new("TextBox")
        input.Name=n
        input.ClearTextOnFocus=false
        input.MultiLine=false
        input.Text=initial
        input.PlaceholderText=placeholder
        input.TextColor3=ink
        input.PlaceholderColor3=muted
        input.TextXAlignment=L
        input.Font=bold
        input.TextSize=19
        input.BackgroundTransparency=1
        input.BorderSizePixel=0
        dims(input,8,0,w-16,h-4)
        input.Parent=boxFrame
        local pane=panel
        input.Focused:Connect(function()
            stroke.Color=rgb("3265AA")
            stroke.Thickness=2
        end)
        input:GetPropertyChangedSignal("Text"):Connect(function()
            if panel==pane and surface.active then update(input.Text) end
        end)
        input.FocusLost:Connect(function(submit)
            if not surface.active or panel~=pane then return end
            stroke.Color=rule;stroke.Thickness=1
            if submit and enter then enter() end
        end)
        return input
    end

    -- Width and height are logical units. Center from the *physical* safe canvas
    -- to keep the wallet, touch overlays and the desktop dock outside the sheet.
    local stage=box(root,"ShopS1",0,0,1,1)
    stage.Size=UDim2.fromScale(1,1)
    stage.ZIndex=12
    stage.Visible=false
    local function area()
        local size=root.AbsoluteSize
        local W,H=math.floor(size.X),math.floor(size.Y)
        local touch=ctx.UIS.TouchEnabled or W<650 or (W<940 and H<420)
        local land=touch and W>H and H<505
        local hide=touch or H<420
        local top=math.max(surface.walletBottom or 0,land and 22 or touch and 68 or 12)
        local bottom=not hide and ctx.deck.Position.Y.Offset-10 or (land or not touch) and H-7 or H-(W>=580 and 195 or 108)
        if bottom-top<245 then bottom=H-5;top=math.max(3,math.min(top,bottom-245));hide=true end
        local sides=land and math.max(7,math.min(107,math.floor((W-290)/2))) or 8
        local factor=math.clamp(ctx.scale()/100,.9,1.15)
        local density=touch and 1 or math.clamp(math.min(W/1450,H/820),1,1.85)
        local s=factor*density
        if touch then s=math.min(s,math.max(.90,(W-2*sides)/300),math.max(.90,(bottom-top)/239)) end
        local w=math.min(828,math.floor((W-2*sides)/s))
        local h=math.min(touch and not land and 534 or 419,math.floor((bottom-top)/s))
        local gap=w<490 and 9 or 13
        local hit=touch and math.max(48,math.ceil(48/s)) or 42
        local row=land or h<289 or w>=526
        local header=row and hit+4 or 2*hit+1
        local x=math.floor((W-w*s)/2)
        local y=math.floor(top+(bottom-top-h*s)/2)
        -- In short landscape the player list overlays the top-right corner of
        -- the safe canvas. Move only the header controls; retain both thumb gutters.
        local lane=land and y<85 and math.ceil(math.max(0,math.min(174,math.ceil(W*.24))-(W-x-w*s)+10)/s) or 0
        return {w=w,h=h,x=x,y=y,s=s,gap=gap,touch=touch,hide=hide,hit=hit,row=row,header=header,lane=lane,
            bodyW=w-gap*2-7,bodyH=h-header-6}
    end
    local function fingerprint()
        return tostring(root.AbsoluteSize)..":"..ctx.scale()..":"..ctx.deck.Position.Y.Offset..":"..tostring(ctx.UIS.TouchEnabled)..":"..surface.walletBottom
    end
    local function bookmark()
        if scroll and state=="Browse" then bookmarks[tab]=scroll.CanvasPosition.Y end
    end
    local function cancel()
        if receipt then session:cancel(receipt) end
        receipt=nil;product=nil
    end
    local function exitPreview()
        cancel()
        state=fromEditor and "Tag" or "Browse"
        hint=nil;bad=false;fromEditor=false
    end
    local function switch(i)
        bookmark();cancel()
        state="Browse";tab=i;hint=nil;bad=false;fromEditor=false
        ctx.play("tap")
        redraw(true,"Section")
    end
    local function pick(item)
        bookmark()
        hint=nil;bad=false
        if item.id=="tag" and state~="Tag" then
            draft=table.clone(session.tag)
            state="Tag"
            ctx.play("open")
            redraw(true,"Customize")
            return
        end
        fromEditor=state=="Tag"
        product=item;state="Preview"
        receipt=session:preview(item.id,os.clock())
        ctx.play("open")
        redraw(true,"Preview")
    end
    local function confirm()
        if not receipt or not receipt.ok then return end
        local reply=session:confirm(receipt,os.clock())
        receipt=nil
        exitPreview()
        hint=reply.message;bad=not reply.ok
        ctx.play(reply.ok and "success" or "error")
        redraw(true,reply.status)
    end
    local function back()
        if state=="Preview" then exitPreview()
        elseif state=="Tag" then state="Browse";draft=nil;hint=nil;bad=false
        else ctx.play("close");ctx.close();return end
        ctx.play("tap")
        redraw(true,"Back")
    end

    -- One clear path per product: the whole illustration, copy and amount
    -- share a hit target. None of the displayed prices represent an old sale.
    local function header(p)
        local w,h,hit=view.w,view.header,view.hit
        local single=view.row
        local leading=single and view.lane>0
        local hasTitle=not leading and (not single or w>=502)
        local x=leading and hit+3 or hasTitle and single and (w>=670 and 105 or 68) or 5
        local tabs=leading and (w-x-view.lane-3) or single and (w-hit-x-7) or (w-x-5)
        local y=single and 1 or hit-1
        if hasTitle then
            text(p,"Heading","SHOP",13,0,(single and x or 78)-15,hit,w>=670 and 29 or 24,ink,display,L)
        end
        if not single then
            text(p,"Mode","Preview only  ·  No charge",78,0,w-hit-83,hit,15,muted,body,R)
        end
        local function updateTab(i)
            return function()
                if state=="Browse" and tab==i then
                    ctx.play("tap")
                    scroll.CanvasPosition=Vector2.new(0,0)
                else switch(i) end
            end
        end
        local shortNames=tabs*view.s<309
        local weights=shortNames and {0,.24,.46,.76,1} or {0,.285,.465,.697,1}
        local labels=shortNames and {"Passes","Boosts","Case-Bux","Codes"} or Model.tabs
        for i,name in ipairs(labels) do
            local u,v=math.floor(weights[i]*tabs),math.floor(weights[i+1]*tabs)
            local width=v-u
            local b=interactive(p,tabNames[i],x+u,y,width,hit,updateTab(i))
            local active=i==tab
            if active then
                local f=box(b,"Active",2,4,width-4,hit-8,tabTints[i],.05,4)
                rim(f,ink,.84)
            end
            local cap=text(b,"Caption",name,3,0,width-6,hit,w<480 and 17 or 19,active and ink or muted,bold)
            if i==2 then
                boostLabel={caption=cap,w=width-6,h=hit,clock=text(b,"TabClock","",3,math.floor(hit/2),width-6,hit/2-3,14,sea)}
            end
        end
        local b=interactive(p,"CloseShop",leading and 1 or w-hit-2,0,hit,hit,function()
            ctx.play("close");ctx.close()
        end)
        for _,a in ipairs({45,-45}) do
            local l=box(b,"Cross",(hit-19)/2,(hit-3)/2,19,3,ink,0,2);l.Rotation=a
        end
        box(p,"Spine",view.gap,h-1,w-view.gap*2,1,rule,.36)
    end
    local function ticket(p,n,x,y,w,h,item)
        local t=paper(p,w,h,rgb(tints[item.id]))
        t.Name=n
        t.Position=rect(x,y)
        t.BackgroundColor3=white:Lerp(rgb(tints[item.id]),item.id=="skip" and .83 or .64)
        t.BackgroundTransparency=.045
        local shade=t:FindFirstChild("Prism")
        if shade then shade.ImageTransparency=.4 end
        return t
    end
    local function amount(p,item,x,y,w,h,large)
        local owned=session:owns(item.id)
        local wr=large and 34 or 27
        local foot=item.regular and not owned and 18 or 0
        local yy=y+math.floor((h-wr-foot)/2)
        local b=box(p,"PriceTicket",x,yy,w,wr,owned and shell or mint,.02,4)
        rim(b,owned and rule or sea,.72)
        if owned then
            local d=math.min(w*.25,wr-3)
            art(b,"owned",3,(wr-d)/2,d)
            text(b,"Owned",item.id=="tag" and "Edit tag" or "Owned",d+4,0,w-d-8,wr,large and 19 or 16,ink)
        else
            text(b,"Price",money(item.price).." Robux",4,0,w-8,wr,large and 22 or 17,sea)
            if item.regular then
                text(p,"Regular","Proposed "..money(item.regular),x,yy+wr+1,w,foot,large and 16 or 14,muted,body)
            end
        end
    end
    local function productHost(p,item,x,y,w,h)
        return interactive(p,"Product_"..item.id,x,y,w,h,function() pick(item) end)
    end
    local function flagship(p,w,h,y)
        local item=Model.passes[1]
        local b=productHost(p,item,0,y,w,h)
        ticket(b,"Flagship",1,2,w-2,h-5,item)
        local wide=w>=468
        local d=math.min(h-2,math.floor(w*(wide and .225 or .24)))
        local offset=wide and math.floor(w*.043) or 3
        local x=d+offset+(wide and 14 or 3)
        local rw=wide and math.min(154,math.floor(w*.25)) or math.min(103,math.floor(w*.29))
        local right=w-rw-(wide and offset or 6)
        local tw=right-x-(wide and 16 or 4)
        local mark=art(b,item.id,offset,(h-d)/2,d)
        pulse(mark,offset,math.floor((h-d)/2),5)
        local title=wide and 34 or 23
        local caption=wide and "Go straight to your reward. No reel, no wait." or "Skip every opening animation."
        local th=wide and 43 or 32
        local bh=wide and 28 or 34
        local yy=math.floor((h-th-bh)/2)
        text(b,"Name",item.name,x,yy,tw,th,title,rgb("113665"),display,L)
        text(b,"Benefit",caption,x,yy+th,tw,bh,wide and 18 or 15,rgb("294464"),body,L,not wide)
        amount(b,item,right,0,rw,h,wide)
    end
    local function tile(p,item,x,y,w,h)
        local b=productHost(p,item,x,y,w,h)
        local pass=item.kind=="pass"
        local foot=pass and 51 or 37
        local pic=math.min(h-foot-46,w-4)
        local shape=ticket(b,"Tint",0,2,w,pic,item)
        local d=math.min(w-6,pic+3)
        art(b,item.id,(w-d)/2,0,d)
        local ty=pic+4
        text(b,"Name",pass and item.name or money(item.amount),1,ty,w-2,23,pass and 19 or 22,pass and ink or sea)
        text(b,"Benefit",pass and summaries[item.id] or "Case-Bux",1,ty+22,w-2,19,16,
            item.id=="tag" and rgb("8B3652") or muted,body)
        amount(b,item,math.floor(w*.065),ty+42,math.floor(w*.87),foot,false)
    end
    local function strip(p,item,x,y,w,h)
        local b=productHost(p,item,x,y,w,h)
        local pack=item.kind=="pack"
        local d=math.min(h-6,math.floor(w*.21))
        ticket(b,"Tint",2,(h-d)/2,d,d,item)
        art(b,item.id,2,(h-d)/2,d)
        local right=math.min(114,math.floor(w*.3))
        local left=d+10
        local tw=w-left-right-10
        local heading=pack and money(item.amount).." Case-Bux" or item.name
        local sub=pack and item.name or summaries[item.id]
        text(b,"Name",heading,left,h/2-23,tw,25,20,pack and sea or ink,bold,L)
        text(b,"Benefit",sub,left,h/2+1,tw,20,16,item.id=="tag" and rgb("8B3652") or muted,body,L)
        amount(b,item,w-right-3,0,right,h,false)
        box(b,"Fold",0,h-1,w,1,rule,.61)
    end
    local function catalog(p,w,h)
        local pass=tab==1
        local items=pass and Model.passes or Model.packs
        local full=w>=601 and h+view.notice>=(pass and 300 or 206)
        local wide=w>=626
        local note=pass and "Launch preview  ·  Proposed regular prices  ·  No charge"
            or "Sample Case-Bux amounts  ·  No charge or balance changes"
        -- Keep status in sight even after opening a product at the end of a long list.
        local noteH=view.notice-2
        local nx,ny=view.gap+2,view.header+3
        if hint then
            local t=text(panel,"Feedback",hint,nx,ny,w-4,noteH,17,bad and danger or sea)
            pulse(t,nx,ny,3)
        else
            text(panel,"PriceNote",note,nx,ny,w-4,noteH,16,muted,body)
        end
        local y=0
        if pass then
            local fh=full and math.clamp(math.floor((h-y)*.35),90,117) or (w>=435 and 86 or 89)
            flagship(p,w,fh,y);y+=fh+5
        end
        local first=pass and 2 or 1
        if full then
            local cellH=math.min(pass and 222 or 252,h-y-3)
            local gap=math.clamp(math.floor(w*.014),7,13)
            local step=(w+gap)/5
            local sy=y+math.max(0,math.floor((h-y-cellH-3)/2))
            for i=first,#items do
                local x=math.floor((i-first)*step)
                tile(p,items[i],x,sy,math.floor((i-first+1)*step)-gap-x,cellH)
            end
            return sy+cellH+2
        end
        local cols=wide and 2 or 1
        local stripH=math.clamp(math.floor((h-y)/(cols==2 and 3 or 5)),66,92)
        local gap=cols>1 and 16 or 0
        local cw=math.floor((w-gap)/cols)
        for i=first,#items do
            local ix=i-first
            strip(p,items[i],(ix%cols)*(cw+gap),y+math.floor(ix/cols)*stripH,cw,stripH)
        end
        return y+math.ceil((#items-first+1)/cols)*stripH+2
    end

    local function boosts(p,w,h)
        local wide=w>=426
        local yy=math.max(2,math.floor((h-319)/2))
        local ph=wide and math.clamp(h-yy-82,129,227) or math.clamp(math.floor((h-yy-87)/2),92,134)
        local cw=wide and math.min(289,math.floor((w-13)/2)) or math.min(406,w-2)
        local first=math.floor((w-(wide and 2*cw+13 or cw))/2)
        timeLabel=text(p,"LuckCountdown","",0,yy,w,30,23,ink,bold)
        text(p,"ExtensionRule",hint or "Extra time adds up. Luck stays at 2x.",0,yy+29,w,23,17,hint and sea or muted,body)
        yy+=56
        for i,item in ipairs(Model.boosts) do
            local x=first+(wide and (i-1)*(cw+13) or 0)
            local y=yy+(wide and 0 or (i-1)*(ph+6))
            local b=productHost(p,item,x,y,cw,ph)
            ticket(b,"Boost",1,2,cw-2,ph-4,item)
            local minutes=math.floor(item.seconds/60)
            if wide and ph>=163 then
                local d=ph-82
                art(b,item.id,(cw-d)/2,1,d)
                text(b,"Minutes",minutes.." minutes",3,d+1,cw-6,30,23,ink)
                amount(b,item,(cw-126)/2,d+31,126,43,false)
            else
                local d=math.min(cw*.35,ph-10)
                art(b,item.id,7,(ph-d)/2,d)
                local right=cw-d-20
                text(b,"Minutes",minutes.." minutes",d+9,ph/2-33,right,30,22,ink)
                amount(b,item,d+9+(right-math.min(right,118))/2,ph/2,math.min(right,118),31,false)
            end
        end
        local endY=yy+(wide and ph or 2*ph+6)
        text(p,"PreviewNote","Timer preview only  ·  No change to odds",0,endY,w,24,15,muted,body)
        return endY+25
    end

    local function preview(p,w,h)
        local item=product
        local hit=view.hit
        local full=w>=444
        local stageW=math.min(594,w-2)
        local x=math.floor((w-stageW)/2)
        local areaH=math.clamp(h-hit-48,full and 101 or 137,full and 209 or 219)
        local y=math.max(2,math.floor((h-areaH-hit-43)/2))
        local d=math.min(areaH-3,math.floor(stageW*(full and .355 or .325)))
        local picture=art(p,item.id,x,(y+(areaH-d)/2),d)
        pulse(picture,x,math.round(y+(areaH-d)/2),7)
        local left=x+d+9
        local tw=stageW-d-11
        local title=item.kind=="boost" and ("2x Luck · "..(item.seconds/60).." min")
            or item.kind=="pack" and (money(item.amount).." Case-Bux") or item.name
        local center=y+math.floor(areaH/2)
        local titleH=full and 33 or 29
        local descH=full and 44 or 55
        local base=center-math.floor((titleH+descH+28)/2)
        text(p,"PreviewTitle",title,left,base,tw,titleH,full and 28 or 23,ink,display,L)
        local line=receipt.status=="owned" and "Owned in this preview" or money(item.price).." Robux"
        text(p,"PreviewPrice",line,left,base+titleH,tw,26,22,sea,bold,L)
        text(p,"PreviewBenefit",item.description,left,base+titleH+27,tw,descH,18,muted,body,L,true)
        local yy=y+areaH
        local aside="Preview only. No Robux charged."
        if item.regular and receipt.ok then aside="Proposed regular: "..money(item.regular).." Robux. No charge." end
        local note=text(p,"PreviewNote",aside,x,yy,stageW,32,16,muted,body)
        if item.seconds then timerLabel=note end
        yy+=34
        local half=math.floor((stageW-8)/2)
        local primary=item.kind=="boost" and "Preview timer" or item.kind=="pack" and "Preview pack" or "Preview ownership"
        action(p,"PreviewCancel",receipt.ok and "Cancel" or "Back",x,yy,receipt.ok and half or stageW,hit,shell,back)
        if receipt.ok then
            action(p,"PreviewConfirm",primary,x+half+8,yy,stageW-half-8,hit,mint,confirm)
        end
        return yy+hit+3
    end

    local function tagPreview(p,w,h)
        local hit=view.hit
        local cols=w>=458
        local width=math.min(488,w-4)
        local left=math.floor((w-width)/2)
        local layout=cols and 3 or 4
        local room=h-layout*hit-53
        local ph=math.clamp(room,60,115)
        local y=math.max(2,math.floor((h-(layout*hit+ph+52))/2))
        local card=box(p,"TagSample",left,y,width,ph,rgb("1D3148"),.01,5)
        local d=math.min(ph-6,width*.24)
        art(card,"tag",3,(ph-d)/2,d)
        liveTag=text(card,"SampleText","",d+8,ph/2-27,width-d-16,31,25,white,bold,L)
        text(card,"SampleName","HarborGuide",d+8,ph/2+3,width-d-16,23,19,white,body,L)
        local right=left+width
        local yy=y+ph+3
        local swatches,chromeCaption,chromeFace,status={},nil,nil,nil
        local function applyColor()
            if not liveTag or not liveTag.Parent then return end
            liveTag.TextColor3=draft.chroma and not ctx.reduced()
                and Color3.fromHSV(tagHue,.47,1) or rgb(draft.color)
        end
        local function update()
            local res=session:previewTag(draft.text,draft.color,draft.chroma)
            liveTag.Text="["..(res.ok and res.text or "VIP").."]"
            applyColor()
            if chromeCaption then
                chromeCaption.Text=draft.chroma and "Chroma on" or "Chroma off"
                chromeFace.BackgroundColor3=draft.chroma and rgb("E3CBFF") or shell
            end
            for i,r in ipairs(swatches) do
                local picked=Model.colors[i]==draft.color and not draft.chroma
                r.Color=picked and ink or rule
                r.Transparency=picked and 0 or .55
                r.Thickness=picked and 2 or 1
            end
            local vip,tag=session:owns("vip"),session:owns("tag")
            local need=not vip and "Requires VIP first, then Custom Tag." or not tag and "VIP ready. Preview Custom Tag to save."
                or "Local tag preview only."
            status.Text=not res.ok and res.message or hint or need
            status.TextColor3=(not res.ok or bad) and danger or hint and sea or muted
            attr("TagValid",res.ok);attr("Chroma",draft.chroma)
        end
        local function apply()
            local valid=session:previewTag(draft.text,draft.color,draft.chroma)
            if not valid.ok then
                ctx.play("error");update();return
            end
            if not session:owns("vip") then pick(Model.byId.vip);return end
            if not session:owns("tag") then pick(Model.byId.tag);return end
            local result=session:applyTag(draft.text,draft.color,draft.chroma)
            hint=result.message;bad=not result.ok
            ctx.play(result.ok and "success" or "error")
            update();report(result.status)
            pulse(status,left,status.Position.Y.Offset,3)
        end
        field(p,"TagInput",draft.text,"Your tag",left,yy,width,hit,function(value)
            draft.text=value;hint=nil;bad=false;update()
        end)
        yy+=hit+2
        local sw=cols and width-118 or width
        local split=not cols and math.floor(sw/#Model.colors)<hit
        if split then sw=width-104 end
        local step=sw/(split and 3 or #Model.colors)
        for i,c in ipairs(Model.colors) do
            local index=split and (i-1)%3 or i-1
            local b=interactive(p,"TagSwatch"..i,left+math.floor(index*step),yy+(split and i>3 and hit or 0),math.floor(step),hit,function()
                draft.color=c;draft.chroma=false;hint=nil;bad=false
                ctx.play("tap");update()
            end)
            local size=math.floor(math.min(32,step-8,hit-8))
            local chip=box(b,"Ink",(step-size)/2,(hit-size)/2,size,size,rgb(c),0,6)
            swatches[i]=rim(chip,rule,.55)
        end
        if not cols then yy+=hit end
        local toggle,cap,face=action(p,"TagChroma","Chroma",split and right-100 or cols and right-113 or left,
            split and yy-hit/2 or yy,split and 100 or cols and 113 or width,hit,shell,function()
            draft.chroma=not draft.chroma;hint=nil;bad=false;ctx.play("tap");update()
        end)
        chromeCaption,chromeFace=cap,face
        yy+=hit+1
        status=text(p,"TagStatus","",left,yy,width,33,17,muted,body,M,true)
        yy+=35
        local backW=math.floor(width*.32)
        action(p,"TagBack","Back",left,yy,backW,hit,shell,back)
        local title=not session:owns("vip") and "Preview VIP" or not session:owns("tag") and "Preview Custom Tag" or "Apply preview"
        action(p,"TagApply",title,left+backW+7,yy,width-backW-7,hit,mint,apply)
        update()
        return yy+hit+4
    end

    local function codes(p,w,h)
        local wide=w>=472
        local hit=view.hit
        local width=math.min(630,w-3)
        local colWidth=wide and math.floor(width*.63) or width
        local left0=math.floor((w-width)/2)
        local left=left0+width-colWidth
        local minH=hit*2+92
        local d=wide and math.min(width-colWidth-10,math.max(90,h-14)) or math.clamp(h-minH-15,42,128)
        local top=math.max(2,math.floor((h-minH-(wide and 0 or d+5))/2))
        local y=top+(wide and 0 or d+5)
        local ax=wide and left0 or math.floor((w-d)/2)
        local ay=wide and math.max(1,math.floor((h-d)/2)) or top
        local codeArt=art(p,"redeem",ax,ay,d)
        local giftArt=art(p,"gift",ax,ay,d)
        local entry,caption,feedback
        local function sync(result)
            codeResult=result
            local win=result.status=="redeemed"
            local good=win or result.status=="valid"
            local neutral=result.status=="empty"
            codeArt.Visible=not good
            giftArt.Visible=good
            feedback.Text=neutral and "Try a sample code below." or result.message
            feedback.TextColor3=neutral and muted or good and sea or danger
            caption.Text=win and "Previewed" or "Redeem"
            attr("CodeState",result.status)
            attr("S1CodeStatus",result.status)
            if win then
                pulse(giftArt,ax,ay,7)
                pulse(feedback,left,feedback.Position.Y.Offset,4)
            end
        end
        local function redeem()
            local result=session:redeem(codeText)
            ctx.play(result.ok and "success" or "error")
            sync(result);report(result.status)
        end
        local cw=math.min(113,math.floor(colWidth*.335))
        text(p,"CodeTitle","Redeem Codes",left,y,colWidth,33,27,ink,display,L)
        y+=37
        entry=field(p,"CodeInput",codeText,"Enter code",left,y,colWidth-cw-8,hit,function(v)
            codeText=v;sync(session:checkCode(v))
        end,redeem)
        local submit,cap=action(p,"CodeRedeem","Redeem",left+colWidth-cw,y,cw,hit,mint,redeem)
        caption=cap
        y+=hit
        feedback=text(p,"CodeMessage","",left,y,colWidth,32,18,muted,bold,L,true)
        y+=34
        local half=math.floor((colWidth-7)/2)
        local function fill(s)
            ctx.play("tap")
            entry.Text=s
            codeText=s
            sync(session:checkCode(s))
        end
        action(p,"CodeExample","Try PIER",left,y,half,hit,shell,function() fill("PIER") end)
        action(p,"CodeExampleBloom","Try BLOOM",left+half+7,y,colWidth-half-7,hit,rgb("E8D9FF"),function() fill("BLOOM") end)
        y+=hit
        text(p,"CodeNote","Cosmetic previews only. Nothing is added.",left,y,colWidth,23,15,muted,body,L)
        sync(codeResult or session:checkCode(codeText))
        return math.max(ay+d,y+24)
    end

    local function tickClock(force)
        local remaining=session:remaining(os.clock())
        if remaining==lastTick and not force then return end
        lastTick=remaining
        local clock=Model.clock(remaining)
        if boostLabel then
            local item=boostLabel
            item.clock.Visible=remaining>0
            item.clock.Text=clock
            dims(item.caption,3,remaining>0 and 1 or 0,item.w,remaining>0 and item.h/2 or item.h)
        end
        if timeLabel then
            timeLabel.Text=remaining>0 and ("2x Luck  ·  "..clock.." left") or "2x Luck"
        end
        if timerLabel and receipt and product and product.seconds then
            timerLabel.Text="Time after preview: "..Model.clock(remaining+product.seconds)..". No charge."
        end
        attr("LuckSeconds",remaining);attr("S1BoostRemaining",remaining)
    end
    local function clearPanel()
        local before=panel
        panel=nil;scroll=nil
        liveTag=nil;boostLabel=nil;timeLabel=nil;timerLabel=nil
        if before then before:Destroy() end
    end
    local sections={catalog,boosts,catalog,codes}
    redraw=function(animate,reason)
        if not surface.active then return end
        local size=root.AbsoluteSize
        if size.X<245 or size.Y<187 then return end
        clearPanel()
        view=area();cachedArea=fingerprint()
        surface.narrow=view.hide
        ctx.deck.Visible=not view.hide
        surface.panelY=view.y
        if surface.walletFits then surface.walletFits(view.y) end
        local w,h,g=view.w,view.h,view.gap
        panel=box(stage,"ShopPanel",view.x,view.y,w,h)
        panel.Active=true
        local scale=Instance.new("UIScale");scale.Scale=view.s;scale.Parent=panel
        for r=3,1,-1 do
            box(panel,"Elevation",-r,2-r,w+2*r,h+2*r,ink,.965-r*.012,5+r)
        end
        local backing=paper(panel,w,h,tabTints[tab])
        rim(backing,ink,.53)
        header(panel)
        view.notice=state=="Browse" and (tab==1 or tab==3) and (view.row and 29 or 27) or 0
        view.bodyH-=view.notice
        local inner=Instance.new("ScrollingFrame")
        inner.Name="ShopScroll"
        inner.Active=true
        inner.BorderSizePixel=0
        inner.BackgroundTransparency=1
        inner.ClipsDescendants=true
        inner.ScrollingDirection=Enum.ScrollingDirection.Y
        inner.ScrollBarThickness=4
        inner.ScrollBarImageColor3=rgb("677F9F")
        dims(inner,g,view.header+1+view.notice,w-2*g,view.bodyH)
        inner.Parent=panel
        scroll=inner
        local draw=state=="Preview" and preview or state=="Tag" and tagPreview or sections[tab]
        local body=box(inner,"Page",0,0,view.bodyW,view.bodyH)
        local used=math.ceil(draw(body,view.bodyW,view.bodyH))
        body.Size=rect(view.bodyW,used)
        inner.CanvasSize=rect(0,used)
        local sy=state=="Browse" and bookmarks[tab] or 0
        if sy>0 then inner.CanvasPosition=Vector2.new(0,math.min(sy,math.max(0,used-view.bodyH))) end
        if animate then
            if reason=="Open" then pulse(panel,view.x,view.y,7)
            else pulse(body,0,0,4) end
        end
        attr("ContentHeight",used);attr("ViewportHeight",view.bodyH)
        tickClock(true)
        report(reason)
    end
    surface.show=function()
        if surface.active then return end
        surface.active=true;stage.Visible=true
        state="Browse";hint=nil;bad=false
        redraw(true,"Open")
        local elapsed=0
        timerConn=ctx.RS.RenderStepped:Connect(function(dt)
            if not surface.active then return end
            elapsed+=dt
            if elapsed<.05 then return end
            elapsed=0
            tickClock(false)
            if liveTag and draft and draft.chroma then
                if ctx.reduced() then
                    liveTag.TextColor3=rgb(draft.color)
                else
                    tagHue=(os.clock()/7)%1
                    liveTag.TextColor3=Color3.fromHSV(tagHue,.47,1)
                end
            end
        end)
    end
    surface.hide=function()
        if not surface.active then return end
        bookmark();cancel()
        if timerConn then timerConn:Disconnect();timerConn=nil end
        surface.active=false;surface.narrow=false;surface.panelY=nil
        stage.Visible=false;state="Closed";fromEditor=false;draft=nil
        clearPanel()
        cachedArea=nil
        report("Close")
        ctx.requestLayout()
    end
    surface.reflow=function()
        if not surface.active or cachedArea==fingerprint() then return end
        local focused=ctx.UIS:GetFocusedTextBox()
        local name=focused and panel and focused:IsDescendantOf(panel) and focused.Name or nil
        local y=scroll and scroll.CanvasPosition.Y or 0
        bookmark();redraw(false,nil)
        if panel and name then
            local input=panel:FindFirstChild(name,true)
            local current=panel
            task.defer(function()
                if input and current==panel and surface.active and not ctx.UIS:GetFocusedTextBox() then
                    scroll.CanvasPosition=Vector2.new(0,y)
                    input:CaptureFocus()
                end
            end)
        end
    end
    surface.back=back
    attr("S1CodeStatus","empty");attr("S1BoostRemaining",0)
    report("Ready")
    return surface
end

