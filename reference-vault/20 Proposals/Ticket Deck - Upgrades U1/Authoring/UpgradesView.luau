-- U1 • one faceted paper register. Spends are simulated by the injected local fixture.
local function mountUpgrades(ctx)
    local sf,model,TS=ctx.sf,ctx.model,ctx.TS
    local frame,box,button=ctx.frame,ctx.box,ctx.button
    local C,offset=Color3.fromHex,UDim2.fromOffset
    local ink,muted,leaf,rust=C("223048"),C("445570"),C("086140"),C("9B2744")
    local white,cloud=C("FFFFFF"),C("D9E2EF")
    local bold,body=Enum.Font.SourceSansBold,Enum.Font.SourceSansSemibold
    local left,center,right=Enum.TextXAlignment.Left,Enum.TextXAlignment.Center,Enum.TextXAlignment.Right
    -- Video 8, 3:31: tinted ink has a consistent job, even without the artwork.
    local swatches={
        click={C("086341"),C("A0E9BE")},
        luck={C("93410E"),C("FFCAA1")},
        speed={C("105C9D"),C("A8DCFF")},
        slots={C("A12863"),C("FFC0DF")},
        multi={C("844907"),C("FFDA80")},
    }
    local function fmt(n) return ctx.fmt and ctx.fmt(n) or tostring(n) end
    local function reduced() return sf:GetAttribute("ReducedMotion")==true end
    local function cue(kind)
        if not sf:GetAttribute("SoundEnabled") then return end
        if ctx.sound then ctx.sound(kind) else ctx.play(kind=="success" and ctx.s1 or ctx.s2) end
    end
    local function smooth(obj,values,t)
        if reduced() or not TS then
            for k,v in pairs(values) do obj[k]=v end
        else
            TS:Create(obj,TweenInfo.new(t,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),values):Play()
        end
    end
    local function attr(k,v)
        k="Upgrades"..k
        if sf:GetAttribute(k)~=v then sf:SetAttribute(k,v) end
    end
    local function tint(p,n,c,a,r)
        local f=frame(p,n,c,a)
        if r then
            local cut=Instance.new("UICorner")
            cut.CornerRadius=UDim.new(0,r);cut.Parent=f
        end
        return f
    end
    local function fill(p,n,c,a,r)
        local f=tint(p,n,c,a,r)
        f.Size=UDim2.fromScale(1,1)
        return f
    end
    local function text(p,n,s,c,align,font)
        local t=ctx.label(p,n,s,"bold",18,c,align or center)
        t.Font=font or bold
        t.TextScaled=true;t.TextWrapped=false
        local bounds=Instance.new("UITextSizeConstraint")
        bounds.MinTextSize=8;bounds.MaxTextSize=18;bounds.Parent=t
        return t
    end
    local function typebox(t,x,y,w,h,sz)
        t.UITextSizeConstraint.MaxTextSize=math.max(9,math.round(sz))
        box(t,math.round(x),math.round(y),math.max(1,math.floor(w)),math.max(1,math.floor(h)))
    end
    local panel=tint(ctx.root,"UpgradesPanel",ink,1)
    panel.Visible=false;panel.Active=true;panel.ZIndex=13
    local api={Panel=panel}
    local shadow=tint(panel,"PaperShadow",ink,.82,7)
    local paper=ctx.facetPaper and ctx.facetPaper(panel,1,1,C("A9BAE2")) or tint(panel,"CutPaper",white,.04)
    local function corner(o)
        local round=Instance.new("UICorner")
        round.CornerRadius=UDim.new(0,5);round.Parent=o
    end
    corner(paper)
    local prism=paper:FindFirstChild("Prism")
    if prism then corner(prism) end
    local pic=text(panel,"Title","UPGRADES",ink,left,Enum.Font.Oswald)
    local face=Font.fromEnum(Enum.Font.Oswald);face.Weight=Enum.FontWeight.Bold;pic.FontFace=face
    local status=text(panel,"Feedback","Preview only",muted,center,body)
    status.TextWrapped=true
    local close=button(panel,"CloseUpgrades")
    local closeTint=fill(close,"Hover",C("E2D2D3"),1,5)
    for j=1,2 do
        local line=tint(close,"Cross",ink,0,1)
        line.AnchorPoint=Vector2.new(.5,.5);line.Position=UDim2.fromScale(.5,.5)
        line.Size=UDim2.new(.39,0,0,3);line.Rotation=j==1 and 45 or -45
    end
    close.MouseEnter:Connect(function() smooth(closeTint,{BackgroundTransparency=.36},.15) end)
    close.MouseLeave:Connect(function() smooth(closeTint,{BackgroundTransparency=1},.12) end)
    close.Activated:Connect(function()
        if not panel.Visible then return end
        cue("tap")
        if ctx.close then ctx.close() else api.Close() end
    end)
    local scroll=Instance.new("ScrollingFrame")
    scroll.Name="UpgradesScroll";scroll.BorderSizePixel=0;scroll.BackgroundTransparency=1
    scroll.Active=true;scroll.ClipsDescendants=true
    scroll.ScrollBarThickness=4;scroll.ScrollBarImageColor3=C("637A98")
    scroll.ScrollingDirection=Enum.ScrollingDirection.Y
    scroll.Parent=panel
    local groups={}
    for i,g in ipairs({"Standard","Permanent"}) do
        local sheet=tint(scroll,g,i==1 and C("CFEFE3") or C("FFE6A7"),.20,3)
        local col=i==1 and C("125946") or C("72430B")
        groups[i]={sheet=sheet,title=text(sheet,"Group",g,col,left),amount=text(sheet,"Wallet","",col,right)}
    end
    local function pointer(input)
        return input and (input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch)
    end
    local rows,version,epoch,hits={},0,0,0
    local info="Preview only"
    local function normal()
        status.Text=info;status.TextColor3=muted
    end
    local function notice(s,color)
        epoch+=1
        local token=epoch
        status.Text=s;status.TextColor3=color
        task.delay(1.8,function() if epoch==token and panel.Parent then normal() end end)
    end
    local function illuminate(r)
        local lift=r.down and 2 or r.hot and -1 or 0
        if reduced() or r.max then lift=0 end
        local tone=r.max and cloud or r.warn and C("F9DCE1") or r.color
        if not r.max then
            if r.down then tone=tone:Lerp(ink,.10)
            elseif r.hot then tone=tone:Lerp(white,.28) end
        end
        smooth(r.face,{BackgroundColor3=tone,Position=offset(1,3+lift)},r.down and .065 or .14)
    end
    function api.Refresh()
        for _,r in ipairs(rows) do
            local item=r.item
            local q=model:quote(item.id)
            r.max=q.reason=="max";r.warn=q.reason=="insufficient"
            groups[item.permanent and 2 or 1].amount.Text=fmt(q.balance).." "..item.currency
            r.level.Text="Lv. "..fmt(q.level)
            r.now.Text=q.current;r.after.Text=q.next;r.nextMark.Visible=not r.max
            r.note.Text=q.note or ""
            r.note.TextColor3=(item.id=="speed" and sf:GetAttribute("SkipAnimation")) and rust or muted
            r.caption.Text=r.max and "MAXED" or "Upgrade"
            r.caption.TextColor3=r.max and muted or r.warn and rust or ink
            r.cost.Text=r.max and "" or fmt(q.cost).." "..item.currency
            r.cost.TextColor3=r.warn and rust or ink
            r.action.Interactable=not r.max;r.action.Selectable=not r.max;r.action.Active=not r.max
            r.action:SetAttribute("State",q.reason or "ready")
            r.action:SetAttribute("Currency",item.currency)
            r.action:SetAttribute("Cost",q.cost)
            r.action:SetAttribute("Level",q.level)
            r.caption.Size=r.max and UDim2.fromScale(1,1) or UDim2.new(1,-8,.53,0)
            r.caption.Position=r.max and offset(0,0) or offset(4,1)
            if r.max then r.hot=false;r.down=false end
            illuminate(r)
        end
    end
    local function try(r)
        local id=r.item.id
        local ok,q=model:buy(id)
        api.Refresh()
        local action=ok and "upgraded" or q.reason or "busy"
        attr("LastItem",id);attr("LastResult",action)
        if ok then
            hits+=1;attr("PurchaseCount",hits)
            cue("success")
            notice(r.item.title.."  ·  Lv. "..fmt(q.level),leaf)
        elseif q.reason=="insufficient" then
            cue("error")
            notice("Need "..fmt(q.shortfall).." more "..r.item.currency,rust)
        else return end
        if reduced() then return end
        -- Lift the earned art and roll the new figure into place, never the tap target.
        r.flash.BackgroundColor3=ok and r.color or C("FFABBD")
        r.flash.BackgroundTransparency=.42
        smooth(r.flash,{BackgroundTransparency=1},.50)
        if ok then
            r.art.Position=offset(0,-6)
            smooth(r.art,{Position=offset(0,0)},.30)
            r.now.TextTransparency=.66
            smooth(r.now,{TextTransparency=0},.19)
        end
    end
    for i,item in ipairs(model.items) do
        local id=item.id
        local colors=swatches[id]
        local row=tint(scroll,"Row_"..id,white,1)
        local r={item=item,row=row,color=colors[2],hot=false,down=false}
        rows[i]=r
        r.flash=fill(row,"ReceiptLight",colors[2],1,3)
        r.base=tint(row,"Artwork",white,1)
        r.art=fill(r.base,"Plate",white,1)
        ctx.UpgradesArt.mount(r.art,id,2)
        r.title=text(row,"Name",item.title,colors[1],left)
        r.level=text(row,"Level","",muted,right)
        r.now=text(row,"Current","",ink,left,body)
        r.nextMark=tint(row,"To",ink,1)
        for j=1,2 do
            local chevron=tint(r.nextMark,"Stroke",muted,0,1)
            chevron.AnchorPoint=Vector2.new(.5,.5);chevron.Position=UDim2.fromScale(.50,j==1 and .31 or .69)
            chevron.Size=UDim2.new(.61,0,0,2);chevron.Rotation=j==1 and 43 or -43
        end
        r.after=text(row,"Next","",colors[1],left)
        r.note=text(row,"Note","",muted,left,body)
        r.rule=tint(row,"Separator",C("889BB6"),.67)
        r.rule.Visible=i<4
        local b=button(row,"Upgrade_"..id)
        r.action=b
        local under=tint(b,"Edge",colors[1],.64,4)
        under.Size=UDim2.new(1,-2,1,-6);under.Position=offset(1,5)
        r.face=tint(b,"Face",r.color,0,4)
        r.face.Position=offset(1,3);r.face.Size=UDim2.new(1,-2,1,-6)
        r.caption=text(r.face,"Action","Upgrade",ink)
        r.cost=text(r.face,"Cost","",ink,center,body)
        r.cost.Position=UDim2.new(0,4,.50,0);r.cost.Size=UDim2.new(1,-8,.46,0)
        b.MouseEnter:Connect(function()
            if not r.max and game:GetService("UserInputService"):GetLastInputType()~=Enum.UserInputType.Touch then
                r.hot=true;illuminate(r)
            end
        end)
        b.MouseLeave:Connect(function() r.hot=false;r.down=false;illuminate(r) end)
        local origin,dragged,launch,scrollY
        b.InputBegan:Connect(function(input)
            if not pointer(input) or r.max then return end
            origin=input.Position;dragged=false;scrollY=scroll.CanvasPosition.Y;launch=version
            r.down=true;illuminate(r)
        end)
        b.InputEnded:Connect(function(input)
            if not pointer(input) then return end
            if origin and ((origin-input.Position).Magnitude>13 or math.abs(scroll.CanvasPosition.Y-scrollY)>5) then dragged=true end
            r.down=false;illuminate(r)
        end)
        b.Activated:Connect(function(input)
            if not panel.Visible or r.max then return end
            if pointer(input) and origin and (launch~=version or dragged or math.abs(scroll.CanvasPosition.Y-scrollY)>5) then return end
            try(r)
        end)
    end
    local old
    function api.Layout(a,b,c,d,e)
        local x,y,w,h
        if a==api then x,y,w,h=b,c,d,e else x,y,w,h=a,b,c,d end
        x,y,w,h=math.round(x),math.round(y),math.floor(w),math.floor(h)
        if w<220 or h<109 then return end
        local pref=ctx.scalePercent and ctx.scalePercent() or sf:GetAttribute("UIScale") or 100
        local key=string.format("%d/%d/%d/%d/%d",x,y,w,h,pref)
        if key==old then return end
        old=key;version+=1
        local factor=math.clamp(math.max(w/608,pref/100),.9,2.3)
        local narrow=w<410
        local snug=w<355
        local short=h<341
        local compact=narrow or short
        local function px(n) return math.round(n*factor) end
        local pad=math.max(5,math.round(math.min(w*.023,px(13))))
        local top=math.max(48,px(46))
        local band=math.clamp(px(24),22,58)
        local viewport=h-top-math.max(3,px(5))
        local base=math.max(narrow and 62 or 54,px(compact and 54 or 57))
        local extra=math.max(16,px(17))
        local spare=viewport-(2*band+5*base+2*extra)
        base+=math.clamp(math.floor(spare/5),0,px(10))
        local used=2*band+5*base+2*extra
        local scrolling=used>viewport
        local sw=w-2*pad
        local rw=sw-(scrolling and 7 or 0)
        local sx=scroll.CanvasPosition.Y
        box(panel,x,y,w,h);box(shadow,-2,2,w+4,h+2);box(paper,0,0,w,h)
        local titleW=math.min(px(138),math.floor(.35*w))
        typebox(pic,pad,0,titleW,top,px(narrow and 22 or 26))
        local closeW=math.max(48,px(44))
        box(close,w-closeW-1,0,closeW,top)
        typebox(status,pad+titleW,1,w-closeW-titleW-pad-5,top-2,px(narrow and 15 or 17))
        info=narrow and "Preview only" or "Preview only  ·  Mock prices"
        if sf:GetAttribute("UpgradesState")~="Open" or status.Text:sub(1,7)=="Preview" then normal() end
        box(scroll,pad,top,sw,viewport)
        scroll.ScrollBarThickness=scrolling and 4 or 0
        scroll.ScrollingEnabled=scrolling
        scroll.CanvasSize=offset(0,used);scroll.CanvasPosition=Vector2.new(0,math.clamp(sx,0,math.max(0,used-viewport)))
        local ty=0
        for i,r in ipairs(rows) do
            if i==1 or i==5 then
                local g=groups[i==1 and 1 or 2]
                box(g.sheet,0,ty,rw,band)
                typebox(g.title,8,0,rw*.45-8,band,px(17))
                typebox(g.amount,math.floor(rw*.45),0,rw*.55-8,band,px(17))
                ty+=band
            end
            local note=r.item.id=="speed" or r.item.id=="multi"
            local rh=base+(note and extra or 0)
            box(r.row,0,ty,rw,rh)
            local actionW=math.max(78,math.min(math.floor(rw*(narrow and .29 or .30)),px(139)))
            local actionH=math.max(48,math.min(rh-4,px(54)))
            local rightX=rw-actionW-(narrow and 0 or 4)
            box(r.action,rightX,math.floor((rh-actionH)/2),actionW,actionH)
            r.caption.UITextSizeConstraint.MaxTextSize=px(narrow and 17 or 19)
            r.cost.UITextSizeConstraint.MaxTextSize=px(narrow and 15 or 17)
            local art=math.min(rh-4,math.max(35,math.min(math.floor(.16*rw),px(59))))
            local ax=narrow and 0 or px(4)
            if narrow then art=math.min(art,rh-19) end
            local artY=narrow and math.floor((rh-15-art)/2) or math.floor((rh-art)/2)
            box(r.base,ax,artY,art,art)
            local artColumn=math.min(math.floor(.16*rw),px(59))
            local textX=ax+artColumn+(snug and 3 or narrow and 7 or px(12))
            local tw=rightX-textX-(snug and 4 or narrow and 7 or px(14))
            local lineH=math.min(math.floor((base-3)/2),px(narrow and 22 or 25))
            local y0=math.floor((base-2*lineH)/2)
            local lw=math.min(math.floor(tw*.28),px(62))
            typebox(r.title,textX,y0,narrow and tw or tw-lw-4,lineH,px(narrow and 19 or 22))
            if narrow then
                r.level.TextXAlignment=center
                typebox(r.level,0,rh-17,artColumn,16,px(14))
            else
                r.level.TextXAlignment=right
                typebox(r.level,textX+tw-lw,y0,lw,lineH,px(16))
            end
            local gap=math.min(px(24),math.floor(tw*.13))
            local leftW=math.min(math.floor((tw-gap)/2),px(101))
            local arrow=math.max(9,math.min(gap-2,px(15)))
            local y1=y0+lineH
            typebox(r.now,textX,y1,leftW,lineH,px(narrow and 16 or 19))
            box(r.nextMark,textX+leftW+math.floor((gap-arrow)/2),y1+math.floor((lineH-arrow)/2),arrow,arrow)
            typebox(r.after,textX+leftW+gap,y1,tw-leftW-gap,lineH,px(narrow and 16 or 19))
            if note then
                typebox(r.note,textX,y1+lineH,tw,extra,px(narrow and 14 or 16))
            else
                r.note.Visible=false
            end
            box(r.rule,0,rh-1,rw,1)
            ty+=rh
        end
        attr("ContentHeight",used);attr("ViewportHeight",viewport);attr("Scrollable",scrolling)
    end
    function api.Open()
        version+=1;epoch+=1
        panel.Visible=true;scroll.CanvasPosition=Vector2.zero
        attr("State","Open");normal();api.Refresh()
    end
    function api.Close()
        version+=1;epoch+=1
        panel.Visible=false
        for _,r in ipairs(rows) do r.hot=false;r.down=false end
        attr("State","Closed")
    end
    attr("State","Closed");attr("PurchaseCount",0)
    return api
end
