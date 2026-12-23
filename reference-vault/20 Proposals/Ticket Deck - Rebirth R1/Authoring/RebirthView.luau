-- Rebirth R1: one faceted slip, one explicit confirmation, one local receipt.
local function mountRebirth(cx)
    local root, sf, deck, slot = cx.root, cx.sf, cx.deck, cx.slot
    local C, frame, label, button, box, scale, tween = cx.color,cx.frame,cx.label,cx.button,cx.box,cx.scale,cx.tween
    local ice, ink, muted = C("FCFCFF"), C("20273A"), C("526278")
    local violet, aubergine = C("D8C0F5"), C("4F326E")
    local gold, bronze = C("FFEAB0"), C("6E4619")
    local line = C("8191AF")
    local left,right=Enum.TextXAlignment.Left,Enum.TextXAlignment.Right
    local state, offer, reward, feedback, renderId = "Closed",nil,nil,nil,0
    local geometry
    local layer=frame(root,"RebirthStudio",ink,1)
    scale(layer,0,0,1,1);layer.ZIndex=12;layer.Visible=false
    local panel=frame(layer,"RebirthPanel",ice,.06)
    panel.Active=true
    local function text(parent,name,stringValue,color,font,size,x,y,w,h,align)
        local t=label(parent,name,stringValue,font,size,color,align)
        t.TextScaled=true;t.TextWrapped=false
        if font=="body" then t.Font=Enum.Font.SourceSansSemibold end
        local limit=Instance.new("UITextSizeConstraint")
        limit.MinTextSize=9;limit.MaxTextSize=size;limit.Parent=t
        box(t,x,y,math.max(w,1),math.max(h,1))
        return t
    end
    local function rect(parent,n,col,x,y,w,h,alpha)
        local o=frame(parent,n,col,alpha or 0)
        box(o,x,y,w,h);return o
    end
    local function round(item,pixels)
        local cr=Instance.new("UICorner");cr.CornerRadius=UDim.new(0,pixels);cr.Parent=item
    end
    local function rule(parent,x,y,w)
        return rect(parent,"Perforation",line,x,y,w,1,.68)
    end
    local function key(parent,n,title,col,fg,x,y,w,enabled,fn,style)
        enabled=enabled==true
        local b=button(parent,n);box(b,x,y,w,48)
        b.Active=enabled;b.Interactable=enabled;b.Selectable=enabled
        local face=rect(b,"Face",enabled and col or C("E7E8EF"),0,4,w,40)
        round(face,5)
        if style~="quiet" and enabled then
            rect(face,"Foot",fg,4,37,w-8,2,.76)
            rect(face,"Highlight",ice,4,1,w-8,1,.33)
        end
        text(face,"Caption",title,fg,"bold",style=="quiet" and 14 or 16,4,0,w-8,39)
        if enabled then
            local hot=false
            local motion=function(down)
                local y=down and 6 or 4
                tween(face,{Position=UDim2.fromOffset(0,y),BackgroundColor3=down and col:Lerp(fg,.075) or hot and col:Lerp(ice,.21) or col},down and .06 or .12)
            end
            b.MouseEnter:Connect(function() hot=true;motion(false) end)
            b.MouseLeave:Connect(function() hot=false;motion(false) end)
            b.InputBegan:Connect(function(input)
                if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then motion(true) end
            end)
            b.InputEnded:Connect(function() motion(false) end)
            local id=renderId
            b.Activated:Connect(function()
                if id~=renderId or not slot.active or not b:IsDescendantOf(panel) then return end
                fn()
            end)
        end
        return b
    end
    local function publish(q)
        sf:SetAttribute("RebirthState",state)
        sf:SetAttribute("RebirthEligible",q~=nil and q.eligible)
        sf:SetAttribute("RebirthWealth",q and q.wealth or 0)
        sf:SetAttribute("RebirthUnlockedRAP",q and q.unlockedRap or 0)
        sf:SetAttribute("RebirthNextWhole",q and q.nextWhole or cx.wholeTix())
        sf:SetAttribute("RebirthPreviewAward",q and q.earnedWhole or 0)
        sf:SetAttribute("RebirthPanelWidth",geometry and geometry.w or 0)
        sf:SetAttribute("RebirthPanelHeight",geometry and geometry.h or 0)
    end
    local function plan()
        local w,h=root.AbsoluteSize.X,root.AbsoluteSize.Y
        local factor=math.clamp(cx.preference()/100,.9,1.15)
        local margin=w<420 and 10 or 16
        local pw=math.max(1,math.floor(math.min(w-2*margin,430*factor)))
        -- CoreUISafeInsets already excludes notches; in landscape protect the
        -- movement/jump side rails even when the dock has to be hidden.
        if h<w and h<445 and w>=498 then pw=math.min(pw,w-176,math.floor(w*.65)) end
        local desired=math.round(226*factor)
        local top=math.max(8,slot.walletBottom+6)
        local bottom=math.min(h-8,deck.Position.Y.Offset-8)
        local narrow=bottom-top<202
        if narrow then bottom=h-8 end
        if bottom-top<202 then top=8 end
        local ph=math.max(1,math.floor(math.min(desired,bottom-top)))
        local y=math.floor(math.clamp(h*.43-ph/2,top,math.max(top,bottom-ph)))
        return {x=math.floor((w-pw)/2),y=y,w=pw,h=ph,narrow=narrow}
    end
    local draw
    local function set(nextState,sound)
        state=nextState;feedback=nil
        if sound then cx.cue(sound) end
        draw()
    end
    local function burst(host,w,h)
        if cx.reduced() then return end
        for i=1,10 do
            local a=i*math.pi*.2
            local r=(i%3)*4+18
            local d=i%4==0 and 5 or 3
            local p=rect(host,"TicketSpark",i%3==0 and violet or gold,math.floor(w*.5),h*.47,d,d)
            p.Rotation=45;p.ZIndex=5
            tween(p,{Position=UDim2.fromOffset(w*.5+math.cos(a)*r*2.25,h*.47+math.sin(a)*r*.95),
                BackgroundTransparency=1,Rotation=90},.32+i*.016)
            task.delay(.52,function() if p.Parent then p:Destroy() end end)
        end
    end
    draw=function(celebrate)
        if not slot.active or not geometry then return end
        renderId+=1
        local g=geometry
        local w,h=g.w,g.h
        local q=state=="Confirm" and offer or cx.snapshot()
        publish(q)
        panel:ClearAllChildren()
        box(panel,g.x,g.y,w,h)
        local paper=cx.paper(panel,w,h,violet)
        local rim=Instance.new("UIStroke");rim.Thickness=1;rim.Color=ink;rim.Transparency=.3;rim.Parent=panel
        round(panel,5)
        local pad=math.min(18,math.max(9,math.floor(w*.042)))
        local header=46
        local foot=h-50
        local mini=w<330
        local w2=w-2*pad
        local leftW=math.min(math.floor(w*.28),108)
        local wallet=button(paper,"RebirthTixExactHit")
        box(wallet,1,0,math.max(leftW+4,56),48)
        cx.ticket(wallet,9,11,22)
        text(wallet,"HeldTix",cx.short(cx.wholeTix()).." Tix",bronze,"bold",mini and 14 or 16,34,2,leftW-31,42,left)
        cx.exact(wallet)
        text(paper,"Title","REBIRTH",ink,"head",mini and 25 or 31,leftW,1,w-leftW*2,32)
        text(paper,"Count","REBIRTHS  "..cx.short(cx.count()),muted,"body",11,leftW,29,w-leftW*2,14)
        local x=key(paper,"CloseRebirth","×",C("F5F3FA"),muted,w-48,0,48,true,cx.close,"quiet")
        x.ZIndex=3
        rule(paper,pad,header,w2)
        if state=="Reward" then
            local available=foot-header
            local badgeH=math.clamp(math.floor(available*.31),20,34)
            local amountH=math.clamp(math.floor(available*.30),20,37)
            local total=badgeH+amountH+22
            local badgeY=header+math.max(2,math.floor((available-total)/2))
            local amountY=badgeY+badgeH+1
            local ticketHost=rect(paper,"GoldFoil",gold,math.floor(w*.5)-19,badgeY,38,badgeH,.03)
            round(ticketHost,5)
            local ticketD=badgeH-6
            cx.ticket(ticketHost,(38-ticketD)/2,3,ticketD)
            local amount=text(paper,"RewardAmount","+"..cx.short(reward.earnedWhole).." Tix",bronze,"head",34,pad,amountY,w2,amountH)
            text(paper,"RewardDetail","Rebirth complete  ·  Locked items kept",muted,"body",14,pad,amountY+amountH,w2,18)
            local bw=math.min(188,w2)
            key(paper,"ContinueRebirth","Continue",violet,aubergine,math.floor((w-bw)/2),foot,bw,true,function()
                reward=nil;set("Preview","tap")
            end)
            if celebrate then
                if not cx.reduced() then
                    ticketHost.Position=UDim2.fromOffset(math.floor(w*.5)-19,badgeY+9)
                    amount.TextTransparency=.6
                    tween(ticketHost,{Position=UDim2.fromOffset(math.floor(w*.5)-19,badgeY)},.22)
                    tween(amount,{TextTransparency=0},.23)
                end
                burst(paper,w,h);cx.rewardCue()
            end
            return
        end
        if state=="Confirm" then
            text(paper,"ConfirmHeading","Rebirth for +"..cx.short(q.earnedWhole).." Tix?",aubergine,"bold",19,pad,header+1,w2,27)
            local sectionY=header+30
            local half=math.floor((w2-10)/2)
            text(paper,"Reset","RESET",C("903D50"),"bold",13,pad,sectionY,half,17,left)
            text(paper,"Keep","KEEP",C("2C6950"),"bold",13,pad+half+10,sectionY,half,17,left)
            text(paper,"ResetWealth","Case-Bux & unlocked items",muted,"body",15,pad,sectionY+17,half,17,left)
            text(paper,"KeepWealth","Locked items & Tix",muted,"body",15,pad+half+10,sectionY+17,half,17,left)
            text(paper,"ResetLevels","Standard upgrades",muted,"body",15,pad,sectionY+34,half,17,left)
            text(paper,"KeepLevels","Permanent upgrades & passes",muted,"body",15,pad+half+10,sectionY+34,half,17,left)
            if foot-sectionY>=67 then
                text(paper,"LockedEquipNote","Locked equipped items stay equipped.",muted,"body",12,pad,foot-16,w2,16)
            end
            local cancel=key(paper,"CancelRebirth","Cancel",C("E7EBF5"),ink,pad,foot,half,true,function()
                offer=nil;set("Preview","tap")
            end,"quiet")
            local confirm=key(paper,"ConfirmRebirth","Confirm rebirth",violet,aubergine,pad+half+10,foot,half,true,function()
                if state~="Confirm" or not offer then return end
                local accepted=cx.commit(offer)
                offer=nil
                if not accepted then
                    state="Preview";feedback="Quote changed"
                    cx.cue("error");draw()
                    return
                end
                reward=accepted;state="Reward"
                draw(true);cx.requestLayout()
            end)
            cancel.NextSelectionRight=confirm;confirm.NextSelectionLeft=cancel
            -- Never preselect the irreversible action for a controller user.
            if cx.gamepadActive() then cx.select(cancel) end
            return
        end
        local y=header+4
        text(paper,"EligibleLabel","ELIGIBLE WEALTH",muted,"bold",12,pad,y,w2*.52,16,left)
        text(paper,"EligibleValue",q and cx.short(q.wealth) or "—",ink,"head",23,pad+w2*.53,y-3,w2*.47,22,right)
        local base=rect(paper,"Progress",C("E1E5EE"),pad,y+21,w2,6,.08);round(base,3)
        local fill=rect(base,"Fill",C("9871CB"),0,0,w2*(q and q.progress or 0),6)
        round(fill,3)
        text(paper,"EligibleSource","Case-Bux + unlocked RAP",muted,"body",13,pad,y+27,w2*.55,17,left)
        local status=feedback or (q and (q.eligible and "Ready  ·  1B minimum" or cx.short(q.shortfall).." to go") or "Preview unavailable")
        text(paper,"ProgressLabel",status,feedback and C("903D50") or aubergine,"bold",12,pad+w2*.55,y+27,w2*.45,17,right)
        local yieldY=y+48
        local banner=rect(paper,"ProjectedTicket",gold,pad,yieldY,w2,24,.12)
        round(banner,4)
        cx.ticket(banner,6,3,18)
        text(banner,"YieldLabel","PROJECTED TIX",bronze,"bold",12,28,0,w2*.50-28,23,left)
        text(banner,"Yield",q and "+"..cx.short(q.earnedWhole) or "—",bronze,"head",22,w2*.51,0,w2*.49-7,23,right)
        local gap=foot-yieldY-24
        if gap>=14 then
            text(paper,"ScopeNote","Resets cash, unlocked items & standard upgrades.",muted,"body",12,pad,yieldY+25,w2,14,left)
        end
        if gap>=26 then
            text(paper,"KeepNote","Keeps locked items, Tix, permanent upgrades & passes.",muted,"body",12,pad,yieldY+38,w2,14,left)
        end
        local can=q and q.eligible and q.spendable
        local bw=math.min(211,w2)
        local verb=can and "Rebirth" or (q and q.eligible and "Amount out of range" or "Requires 1B wealth")
        key(paper,"PreviewRebirth",verb,violet,aubergine,math.floor((w-bw)/2),foot,bw,can,function()
            local fresh=cx.snapshot()
            if not fresh or not fresh.eligible or not fresh.spendable then draw();return end
            offer=fresh;set("Confirm","tap")
        end)
    end
    slot.reflow=function(force,celebrate)
        if not slot.active then return end
        local nextG=plan()
        local old=geometry
        geometry=nextG;slot.panelY=nextG.y;slot.narrow=nextG.narrow
        deck.Visible=not nextG.narrow
        if force or not old or old.w~=nextG.w or old.h~=nextG.h then draw(celebrate)
        else box(panel,nextG.x,nextG.y,nextG.w,nextG.h) end
    end
    slot.walletFits=function(y) cx.wallet.Visible=slot.walletBottom>0 and y>=slot.walletBottom end
    slot.show=function()
        slot.active=true;state="Preview";offer=nil;reward=nil;feedback=nil
        layer.Visible=true;geometry=nil
        slot.reflow(true)
    end
    slot.hide=function()
        slot.active=false;slot.narrow=false;slot.panelY=nil;layer.Visible=false
        state="Closed";offer=nil;reward=nil;feedback=nil;geometry=nil;renderId+=1
        panel:ClearAllChildren();publish(nil)
    end
    slot.back=function()
        if state=="Confirm" then offer=nil;set("Preview","tap")
        elseif state=="Reward" then reward=nil;set("Preview","tap")
        else cx.close() end
    end
    slot.refresh=function()
        if slot.active and state=="Preview" then draw() end
    end
    publish(nil)
end
