-- Settings S1, detached native view. Mutates preferences only through ctx.
local function mountSettings(ctx)
    local UIS = game:GetService("UserInputService")
    local GuiService = game:GetService("GuiService")
    local function rgb(v) return Color3.fromHex(v) end
    local C={
        stock=rgb("FCFBF7"), face=rgb("F4F1FC"), ink=rgb("202639"), quiet=rgb("4F546E"),
        edge=rgb("DADCEC"), stroke=rgb("B6B8D7"), good=rgb("235748"), warn=rgb("7B3440"),
        active=rgb("46326F"), lilac=rgb("E6DBFA"), sky=rgb("DCECF8"), yellow=rgb("FAECC2"),
        mint=rgb("D3F2E5"), pink=rgb("F8E3EE"), shadow=rgb("101623"), white=rgb("FFFFFF"),
    }
    local choices={
        {key="General",name="General",short="General",wash=C.lilac},
        {key="Interface",name="Interface",short="Interface",wash=C.sky},
        {key="Audio",name="Audio",short="Audio",wash=C.mint},
        {key="Performance",name="Performance & accessibility",short="Performance",wash=C.yellow},
    }
    local tiers = {"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate","Unobtainable"}
    local tierTone={
        rgb("E3EEF8"),rgb("E3F0CF"),rgb("F7DFDF"),rgb("F6EEC4"),
        rgb("EFE3C5"),rgb("EDDEF7"),rgb("FBE4CD"),rgb("DFE1E8"),
    }
    local titleFace=Enum.Font.GothamBold
    local smallFace=Enum.Font.GothamMedium
    local plainFace=Enum.Font.Gotham
    local mono=Enum.Font.RobotoMono
    local Left,Center,Right=Enum.TextXAlignment.Left,Enum.TextXAlignment.Center,Enum.TextXAlignment.Right
    local U2=UDim2.fromOffset
    local selected=1
    local isOpen=false
    local modalKind=nil
    local px,py,pw,ph=0,0,0,0
    local needsRebuild=true
    local epoch=0
    local updateControls={}
    local drag
    local scroller,modal,modalTitle,modalCopy,modalOK
    local closeButton,feedbackLabel
    local feedbackColor=C.quiet
    local feedback=""
    local previewOutcome=nil
    local render,refresh
    local bodyTop,bodyH,bodyX,bodyW
    local function box(o,x,y,w,h)
        o.Position=U2(x,y)
        o.Size=U2(math.max(0,w),math.max(0,h))
        return o
    end
    local function part(class,host,name,col)
        local o=Instance.new(class)
        o.Name=name
        o.BorderSizePixel=0
        if col then o.BackgroundColor3=col else o.BackgroundTransparency=1 end
        o.Parent=host
        return o
    end
    local function frame(host,name,col,x,y,w,h)
        return box(part("Frame",host,name,col),x,y,w,h)
    end
    local function text(host,name,value,size,col,x,y,w,h,align,face,wrap)
        local o=part("TextLabel",host,name,nil)
        o.Text=value
        o.TextSize=size
        o.Font=face or plainFace
        o.TextColor3=col
        o.TextXAlignment=align or Left
        o.TextYAlignment=Enum.TextYAlignment.Center
        o.TextWrapped=wrap==true
        if not wrap then o.TextTruncate=Enum.TextTruncate.AtEnd end
        return box(o,x,y,w,h)
    end
    local function rule(host,x,y,w)
        return frame(host,"Rule",C.edge,x,y,w,1)
    end
    local function corner(host,name,r,x,y,s,col)
        local o=frame(host,name,col,x,y,s,s)
        o.Rotation=r
        return o
    end
    local function ctrl(host,name,word,col,x,y,w,h,fn,size)
        local o=part("TextButton",host,name,col)
        o.AutoButtonColor=false
        o.Text=word
        o.Font=titleFace
        o.TextSize=size or 13
        o.TextColor3=C.ink
        o.TextWrapped=true
        o.Selectable=true
        local stroke=Instance.new("UIStroke")
        stroke.Name="FocusStroke"
        stroke.Color=C.active
        stroke.Thickness=2
        stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
        stroke.Transparency=1
        stroke.Parent=o
        o.SelectionGained:Connect(function() stroke.Transparency=0 end)
        o.SelectionLost:Connect(function() stroke.Transparency=1 end)
        local over=false
        local function shade(light)
            local playing = ctx.reduced and ctx.reduced()
            if light and not playing then o.BackgroundTransparency=.06
            else o.BackgroundTransparency=0 end
        end
        o.MouseEnter:Connect(function() over=true;shade(true) end)
        o.MouseLeave:Connect(function() over=false;shade(false) end)
        o.MouseButton1Down:Connect(function() shade(true) end)
        o.MouseButton1Up:Connect(function() shade(over) end)
        if fn then
            local ownEpoch=epoch
            local confirm=name=="CancelSettingsConfirm" or name=="ConfirmSettingsChange"
            o.Activated:Connect(function()
                if isOpen and ownEpoch==epoch and ((modalKind~=nil)==confirm) then fn() end
            end)
        end
        return box(o,x,y,w,h)
    end
    local wrapper=frame(ctx.root,"SettingsPanel",nil,0,0,0,0)
    wrapper.Visible=false
    wrapper.Active=true
    wrapper.ClipsDescendants=true
    local function say(value,err)
        feedback=value or ""
        feedbackColor=err and C.warn or C.good
        if feedbackLabel then feedbackLabel.Text=feedback;feedbackLabel.TextColor3=feedbackColor end
    end
    local function sound() if ctx.cue then ctx.cue() end end
    local function get() return ctx.snapshot() or {} end
    local failure={
        ["gamepass-required"]="Skip Animation requires its gamepass.",
        ["choose-max-rap"]="Enter a positive RAP cap first.",
        ["choose-rarities"]="Choose at least one allowed rarity.",
        ["invalid-rap"]="Enter a whole RAP cap between 0 and 9,007,199,254,740,991.",
        ["out-of-range"]="That value is outside the allowed range.",
    }
    local function apply(name,value,announce)
        local isRule=name=="autoSellRarities" or name=="autoSellMaxRap"
        local wasArmed=isRule and get().autoSell==true
        local ok,detail=ctx.update(name,value)
        if isRule or name=="autoSell" then previewOutcome=nil end
        if not ok then
            say(failure[detail] or "That setting couldn't be changed.",true)
        elseif wasArmed and not get().autoSell then
            say("Rule changed. Review it and turn Auto-Sell back on.")
        elseif announce then
            say(announce,false)
        end
        refresh()
        return ok
    end
    local function add(fn) table.insert(updateControls,fn) end
    local function dropDrag()
        if drag and scroller and drag.locked then scroller.ScrollingEnabled=true end
        drag=nil
    end
    local function sliderPosition(d,x)
        local p=d.track.AbsolutePosition.X
        local w=d.track.AbsoluteSize.X
        if w<1 then return end
        local v=d.lo+(d.hi-d.lo)*math.clamp((x-p)/w,0,1)
        v=math.clamp(d.lo+math.round((v-d.lo)/d.step)*d.step,d.lo,d.hi)
        if v~=d.value then
            d.value=v
            apply(d.key,v)
        end
    end
    local function inControls(selection,node)
        return selection and (selection==node or selection:IsDescendantOf(node))
    end
    local function setModal(kind)
        dropDrag()
        modalKind=kind
        if ctx.sf then ctx.sf:SetAttribute("SettingsConfirmation",kind or "None") end
        if not modal then return end
        modal.Visible=kind~=nil
        -- Underlying widgets do not keep gamepad selection in a confirmation.
        if kind then
            if GuiService.SelectedObject and inControls(GuiService.SelectedObject,wrapper) then
                GuiService.SelectedObject=modal:FindFirstChild("CancelSettingsConfirm",true)
            end
        elseif GuiService.SelectedObject and inControls(GuiService.SelectedObject,modal) then
            GuiService.SelectedObject=closeButton
        end
        if not kind then return end
        if kind=="restore" then
            modalTitle.Text="Restore default settings?"
            modalCopy.Text="Resets all four categories, turns Auto-Sell off and restores the default HUD. Progress, inventory and passes stay unchanged."
            modalOK.Text="Restore defaults"
        elseif kind=="autosell" then
            modalTitle.Text="Turn on Auto-Sell preview?"
            modalCopy.Text="Preview when a new reward matches your rarity and per-copy RAP cap. Locked items always stay. Nothing sells in this prototype."
            modalOK.Text="Enable preview"
        else
            local name=choices[selected].name
            modalTitle.Text="Reset "..name.."?"
            modalCopy.Text="Restores this category only. Your other categories stay as they are."
            modalOK.Text="Reset category"
        end
    end
    UIS.InputChanged:Connect(function(input)
        local d=drag
        if not d or not isOpen or modalKind then return end
        local isTouch=d.input.UserInputType==Enum.UserInputType.Touch
        if (isTouch and input~=d.input) or (not isTouch and input.UserInputType~=Enum.UserInputType.MouseMovement) then return end
        if not d.locked then
            local dx=math.abs(input.Position.X-d.start.X)
            local dy=math.abs(input.Position.Y-d.start.Y)
            if dy>7 and dy>dx then dropDrag();return end
            if dx<5 then return end
            d.locked=true
            if scroller then scroller.ScrollingEnabled=false end
        end
        sliderPosition(d,input.Position.X)
    end)
    UIS.InputEnded:Connect(function(input)
        local d=drag
        if not d or input~=d.input then return end
        local isTouch=input.UserInputType==Enum.UserInputType.Touch
        local delta=(input.Position-d.start).Magnitude
        if isTouch and not d.locked and delta<8 then sliderPosition(d,input.Position.X) end
        dropDrag()
    end)
    UIS.InputBegan:Connect(function(input)
        if not isOpen or modalKind or not wrapper.Visible then return end
        local s=GuiService.SelectedObject
        if s and s:IsDescendantOf(wrapper) and s:GetAttribute("AmountSlider") then
            local sign
            if input.KeyCode==Enum.KeyCode.Left or input.KeyCode==Enum.KeyCode.DPadLeft then sign=-1 end
            if input.KeyCode==Enum.KeyCode.Right or input.KeyCode==Enum.KeyCode.DPadRight then sign=1 end
            if sign then
                local key=s:GetAttribute("AmountSlider")
                local val=get()[key]
                if type(val)=="number" then
                    apply(key,math.clamp(val+sign*s:GetAttribute("Step"),s:GetAttribute("Min"),s:GetAttribute("Max")))
                end
            end
        end
    end)
    local function countSelected(t)
        local count=0
        for j=1,#tiers do if t and t[j] then count+=1 end end
        return count
    end
    local function nextRarity(t, j)
        local n={}
        for i=1,#tiers do if t and t[i] then n[i]=true end end
        n[j]=not n[j] or nil
        return n
    end
    local function commas(n)
        local str=string.format("%.0f",math.floor(n or 0))
        local count=0
        return str:reverse():gsub(".",function(c)
            count+=1
            return (count>1 and (count-1)%3==0 and "," or "")..c
        end):reverse()
    end
    local function renderBody(category,host,w)
        local y=1
        local pad=2
        local rightSpace=94
        local function row(name,label,note,h)
            local r=frame(host,name,nil,pad,y,w-pad*2,h)
            local labelW=w-pad*2-rightSpace
            local headY=note and 5 or 3
            text(r,"SettingName",label,15,C.ink,0,headY,labelW,20,Left,titleFace)
            if note then text(r,"SettingDetail",note,12,C.quiet,0,24,labelW,math.max(20,h-28),Left,plainFace,true) end
            rule(r,0,h-1,w-pad*2)
            y+=h
            return r,w-pad*2,h
        end
        local function section(name,desc)
            local r=frame(host,name,nil,pad,y,w-pad*2,desc and 58 or 30)
            text(r,"SectionName",name,15,C.active,0,5,w-pad*2,23,Left,titleFace)
            if desc then text(r,"SectionDetail",desc,12,C.quiet,0,27,w-pad*2,27,Left,plainFace,true) end
            y+=desc and 58 or 30
        end
        local function toggle(key,label,note,check,large)
            local r,rw,rh=row(key,label,note,large and 74 or 58)
            local button=ctrl(r,"SettingsToggle_"..key,"",C.face,rw-80,math.floor((rh-44)/2),80,44,function()
                local s=get()
                if key=="skipAnimation" and not s.skipOwned then
                    say("Skip Animation requires its gamepass.",true)
                    return
                end
                if key=="autoSell" and not s.autoSell then
                    if not (s.autoSellMaxRap and s.autoSellMaxRap>0 and countSelected(s.autoSellRarities)>0) then
                        say("Choose allowed rarities and a positive RAP cap first.",true)
                        return
                    end
                    sound()
                    setModal("autosell")
                    return
                end
                sound()
                apply(key,not s[key])
            end,12)
            local rail=frame(button,"SwitchTrack",C.edge,9,15,27,14)
            local puck=frame(rail,"SwitchPuck",C.white,2,2,10,10)
            local state=text(button,"SwitchState","",11,C.quiet,41,1,38,42,Left,titleFace)
            add(function(s)
                local v=s[key]==true
                local locked=check and not s.skipOwned
                button.BackgroundColor3=v and C.mint or C.face
                rail.Visible=not locked
                state.Position=locked and U2(9,1) or U2(41,1)
                state.Size=U2(locked and 63 or 38,42)
                state.Text=locked and "LOCKED" or v and "ON" or "OFF"
                state.TextColor3=locked and C.active or v and C.good or C.quiet
                rail.BackgroundColor3=v and C.good or C.stroke
                puck.Position=U2(v and 15 or 2,2)
                button:SetAttribute("State",locked and "Locked" or v and "On" or "Off")
            end)
        end
        local function slider(key,label,note,lo,hi,step)
            -- One stable 48px interaction lane. Tap and drag are both available.
            local r=frame(host,key,nil,pad,y,w-pad*2,106)
            local rw=w-pad*2
            text(r,"SettingName",label,15,C.ink,0,6,rw-59,22,Left,titleFace)
            text(r,"SettingDetail",note,12,C.quiet,0,29,rw,22,Left,plainFace,true)
            local readout=text(r,"SettingValue","",14,C.active,rw-58,6,58,22,Right,mono)
            local hit=ctrl(r,"SettingsSlider_"..key,"",C.face,49,52,rw-98,48,nil)
            hit:SetAttribute("AmountSlider",key)
            hit:SetAttribute("Min",lo)
            hit:SetAttribute("Max",hi)
            hit:SetAttribute("Step",step)
            local rail=frame(hit,"Rail",C.edge,9,19,rw-116,6)
            local fill=frame(rail,"Fill",C.active,0,0,0,6)
            local grip=frame(rail,"Grip",C.active,0,-4,4,14)
            local function bump(sign)
                local v=get()[key]
                if type(v)=="number" then sound();apply(key,math.clamp(v+sign*step,lo,hi)) end
            end
            ctrl(r,"SettingsMinus_"..key,"–",C.face,0,52,44,48,function() bump(-1) end,19)
            ctrl(r,"SettingsPlus_"..key,"+",C.face,rw-44,52,44,48,function() bump(1) end,19)
            local ownEpoch=epoch
            hit.InputBegan:Connect(function(input)
                if modalKind or not isOpen or ownEpoch~=epoch then return end
                local isTouch=input.UserInputType==Enum.UserInputType.Touch
                if not isTouch and input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
                if drag then return end
                drag={input=input,start=input.Position,key=key,track=rail,lo=lo,hi=hi,step=step,locked=not isTouch,value=get()[key]}
                if not isTouch then sliderPosition(drag,input.Position.X) end
            end)
            add(function(s)
                local value=tonumber(s[key]) or lo
                local t=math.clamp((value-lo)/(hi-lo),0,1)
                readout.Text=tostring(value).."%"
                local len=math.floor((rw-116)*t)
                box(fill,0,0,len,6)
                box(grip,math.clamp(len-2,0,rw-120),-4,4,14)
                hit:SetAttribute("Value",value)
            end)
            rule(r,0,103,rw)
            y+=107
        end
        local function segmented(key,label,note,values,display)
            local rw=w-pad*2
            local r=frame(host,key,nil,pad,y,rw,95)
            text(r,"SettingName",label,15,C.ink,0,5,rw,22,Left,titleFace)
            text(r,"SettingDetail",note,12,C.quiet,0,28,rw,19,Left,plainFace,true)
            local buttons={}
            local gap=4
            local bw=math.floor((rw-gap*(#values-1))/#values)
            for i,value in ipairs(values) do
                local name=display and display[i] or value
                buttons[i]=ctrl(r,"SettingsOption_"..key.."_"..i,name,C.face,(i-1)*(bw+gap),48,bw,44,function() sound();apply(key,value) end,12)
            end
            add(function(s)
                for i,b in ipairs(buttons) do
                    local picked=s[key]==values[i]
                    b.BackgroundColor3=picked and C.lilac or C.face
                    b.TextColor3=picked and C.active or C.quiet
                    b.Text=(picked and "✓ " or "")..(display and display[i] or values[i])
                    b:SetAttribute("Selected",picked)
                end
            end)
            rule(r,0,95,rw)
            y+=99
        end
        if category=="General" then
            toggle("skipAnimation","Skip Animation","Opens straight to rewards only with the pass.",true,true)
            toggle("saleConfirm","Confirm item sales","Ask first when you sell items manually.")
            toggle("tradeRequests","Incoming trade requests","Preview whether incoming requests would appear.")
            if ctx.previewTrade then
                ctrl(host,"SettingsPreviewTrade","Test mock request",C.sky,pad,y,math.min(171,w-pad*2),44,function()
                    local allowed=ctx.previewTrade()
                    sound()
                    say(allowed and "Preview: request would appear." or "Preview: request blocked.")
                end,13)
                y+=50
            end
            section("Auto-Sell","Off by default. Previews rules on new case rewards, not items in your inventory.")
            toggle("autoSell","Auto-Sell preview","Matches both rarity and per-copy RAP. Locked items are protected.",false,true)
            local r,rw,rh=row("AutoSellCap","Maximum RAP","Per copy, including items exactly at the cap.",72)
            local field=part("TextBox",r,"SettingsAutoSellCap",C.lilac)
            box(field,rw-90,14,90,44)
            field.Font=mono
            field.TextColor3=C.active
            field.TextSize=15
            field.Text=""
            field.PlaceholderText="0"
            field.PlaceholderColor3=C.quiet
            field.ClearTextOnFocus=false
            field.MultiLine=false
            field.TextXAlignment=Center
            local entering=false
            local ownEpoch=epoch
            field.Focused:Connect(function()
                entering=true
                field.Text=tostring(get().autoSellMaxRap or 0)
            end)
            field.FocusLost:Connect(function()
                entering=false
                if not isOpen or modalKind or ownEpoch~=epoch then return end
                local typed=field.Text
                local raw=string.gsub(typed,",","")
                if string.find(typed,",",1,true) and typed~=commas(tonumber(raw) or 0) then
                    say("Use digits only or standard thousands separators.",true);refresh();return
                end
                if raw=="" or not string.match(raw,"^%d+$") or #raw>16 then
                    say("Enter a whole RAP cap of zero or more.",true);refresh();return
                end
                apply("autoSellMaxRap",tonumber(raw) or 0,"RAP cap updated.")
            end)
            add(function(s) if not entering then field.Text=commas(s.autoSellMaxRap) end end)
            local rw2=w-pad*2
            text(host,"RarityLabel","Allowed rarities",15,C.ink,pad,y+6,rw2,24,Left,titleFace)
            local gcols=w<360 and 2 or 4
            local gw=math.floor((rw2-(gcols-1)*5)/gcols)
            local bh=44
            local ry=y+32
            local rarityButtons={}
            for j,name in ipairs(tiers) do
                local xx=pad+(j-1)%gcols*(gw+5)
                local yy=ry+math.floor((j-1)/gcols)*(bh+5)
                rarityButtons[j]=ctrl(host,"SettingsRarity_"..j,name,C.face,xx,yy,gw,bh,function()
                    sound()
                    local s=get()
                    apply("autoSellRarities",nextRarity(s.autoSellRarities,j))
                end,12)
            end
            add(function(s)
                for j,b in ipairs(rarityButtons) do
                    local on=s.autoSellRarities and s.autoSellRarities[j]
                    b.BackgroundColor3=on and tierTone[j] or C.face
                    b.TextColor3=on and C.ink or C.quiet
                    b.Text=(on and "✓ " or "")..tiers[j]
                    b:SetAttribute("Selected",on==true)
                end
            end)
            y=ry+math.ceil(#tiers/gcols)*(bh+5)+5
            local preview=frame(host,"SettingsAutoSellPreview",C.sky,pad,y,rw2,169)
            text(preview,"PreviewTitle","Sale preview",14,C.ink,10,4,rw2-20,22,Left,titleFace)
            local p=text(preview,"PreviewExample","",12,C.ink,10,26,rw2-20,48,Left,plainFace,true)
            local last=text(preview,"RecentOutcome","",11,C.quiet,10,117,rw2-20,48,Left,plainFace,true)
            local function firstRarity(values)
                for j=1,#tiers do if values.autoSellRarities and values.autoSellRarities[j] then return j end end
                return 1
            end
            ctrl(preview,"SettingsPreviewAutoSell","Test sample rules",C.white,10,72,155,44,function()
                local values=get()
                if not ctx.preview then return end
                local rarity=firstRarity(values)
                local cap=values.autoSellMaxRap or 0
                local miss
                for j=1,#tiers do if not values.autoSellRarities[j] then miss=j;break end end
                local function probe(r,rap,lock,protected,tag)
                    local match,why=ctx.preview({rarity=r,unitRap=rap,locked=lock,protected=protected})
                    if ctx.sf then ctx.sf:SetAttribute("SettingsAutoSellTest"..tag,why) end
                    return match
                end
                local locked=probe(rarity,cap,true,false,"Locked")
                local protected=probe(rarity,cap,false,true,"Protected")
                local above=cap<9007199254740991 and probe(rarity,cap+1,false,false,"AboveCap")
                local wrong=miss and probe(miss,cap,false,false,"OtherRarity")
                local match=probe(rarity,cap,false,false,"Match")
                if not values.autoSell then
                    previewOutcome="Preview off. Choose a cap and rarity, then enable it."
                else
                    local over=cap==9007199254740991 and "Above-cap sample skipped at numeric limit."
                        or (above and "Above cap: check failed." or "Above cap: keep.")
                    local other=not miss and "All rarities selected."
                        or (wrong and "Unlisted rarity: check failed." or "Unlisted rarity: keep.")
                    previewOutcome=(match and "Match: would sell." or "Match: keep.")
                        .. ((locked or protected) and " Protection check failed." or " Locked/protected: keep.")
                        .. "\n"..over.." "..other
                end
                sound();refresh()
            end,12)
            add(function(values)
                if countSelected(values.autoSellRarities)==0 or (values.autoSellMaxRap or 0)<=0 then
                    p.Text="Choose rarities and a positive per-copy RAP cap. Nothing will sell."
                else
                    local first=firstRarity(values)
                    p.Text=tiers[first].." at "..commas(values.autoSellMaxRap).." RAP matches both filters. A locked copy stays."
                end
                last.Text=previewOutcome or "Preview only. No item is sold here."
            end)
            y+=177
        elseif category=="Interface" then
            local rw=w-pad*2
            local sample=frame(host,"SettingsHudPreview",C.sky,pad,y,rw,72)
            text(sample,"PreviewLabel","HUD PREVIEW",11,C.quiet,8,3,117,18,Left,titleFace)
            local chip=frame(sample,"HudSample",rgb("162436"),12,27,158,33)
            local strip=frame(chip,"SampleEdge",rgb("44E5C0"),0,31,158,2)
            local number=text(chip,"SampleBalance","Case-Bux  12,000",13,C.white,7,1,144,31,Left,titleFace)
            local percent=text(sample,"PreviewValues","",11,C.quiet,rw-104,3,96,18,Right,mono)
            add(function(s)
                local a=(s.hudTransparency or 20)/100
                local sc=(s.uiScale or 100)/100
                local width=math.round(158*sc)
                local ht=math.round(33*sc)
                box(chip,12,27,width,ht)
                chip.BackgroundTransparency=a
                box(strip,0,ht-2,width,2)
                box(number,7,1,width-12,ht-3)
                number.TextColor3=C.white
                number.TextStrokeColor3=C.shadow
                number.TextStrokeTransparency=.24
                number.TextSize=math.round(13*sc)
                percent.Text=(s.uiScale or 100).."% / "..(s.hudTransparency or 20).."%"
            end)
            y+=75
            slider("uiScale","UI scale","Preview immediately. Settings keeps its readable size.",90,115,1)
            slider("hudTransparency","HUD transparency","Changes the HUD background, never your labels.",0,60,1)
            toggle("overheadRap","Show overhead RAP","See RAP under player names, not in the wallet.",false,true)
            segmented("walletPosition","Wallet position","Place Case-Bux and Tix together.",{"Top center","Docked"},{"Top center","Docked"})
        elseif category=="Audio" then
            slider("masterVolume","Master volume","Controls overall game audio.",0,100,1)
            slider("ambienceVolume","Music & ambience","World music and environmental sounds.",0,100,1)
            slider("uiVolume","Sound effects","Click, menu and reward sounds.",0,100,1)
            slider("radiosVolume","Other players’ radios","Preview the radio mix with a local sample.",0,100,1)
            if ctx.previewAudio then
                local bw=math.floor((w-pad*2-8)/3)
                for i,entry in ipairs({{"ui","SFX sample"},{"ambience","World sample"},{"radios","Radio sample"}}) do
                    ctrl(host,"SettingsPreviewAudio_"..entry[1],entry[2],C.face,pad+(i-1)*(bw+4),y,bw,44,function()
                        if ctx.previewAudio(entry[1]) then
                            say(entry[2].." playing locally. No other-player audio is connected.")
                        end
                    end,12)
                end
                y+=50
            end
        else
            segmented("graphicsPreset","Graphics quality","Game visual effects. Changing an effect makes the preset Custom.",{"Auto","Low","Medium","High"})
            toggle("shadows","Shadows","Toggle decorative world shadows.")
            toggle("particles","Particles","Toggle emitters, beams and trails.")
            toggle("environmentEffects","Environmental effects","Toggle clouds and post-processing effects.",false,true)
            toggle("reducedMotion","Reduced motion","Limits decorative animation. Device reduced motion still applies when this is off.",false,true)
        end
        host.CanvasSize=U2(0,y+6)
    end
    refresh=function()
        if not isOpen or not wrapper.Visible then return end
        local s=get()
        for _,fn in ipairs(updateControls) do fn(s) end
        if ctx.sf then
            ctx.sf:SetAttribute("SettingsCategory",choices[selected].key)
            ctx.sf:SetAttribute("SettingsConfirmation",modalKind or "None")
        end
    end
    local function switch(i)
        if selected==i then return end
        selected=i
        say(nil)
        needsRebuild=true
        dropDrag()
        render()
        sound()
    end
    render=function()
        if pw<1 or ph<1 then return end
        local oldY=(not needsRebuild and scroller) and scroller.CanvasPosition.Y or 0
        updateControls={}
        dropDrag()
        epoch+=1
        wrapper:ClearAllChildren()
        local tight=ph<330
        local wide=pw>=525 and ph>=289
        local first=choices[selected]
        local pad=wide and 14 or 10
        local header=tight and 47 or 54
        local footer=tight and 51 or 55
        local footY=ph-footer
        local footPad=5
        local shadow=frame(wrapper,"SettingsSheetShadow",C.shadow,2,3,pw-2,ph-3)
        shadow.BackgroundTransparency=.68
        local stock=frame(wrapper,"SettingsStock",C.stock,0,0,pw-2,ph-3)
        local shellWidth=pw-2
        local paperEdge=frame(stock,"FoldedStock",first.wash,shellWidth-25,2,23,12)
        paperEdge.Rotation=-37
        paperEdge.BackgroundTransparency=.22
        text(stock,"SettingsTitle","SETTINGS",tight and 24 or 27,C.ink,pad,0,shellWidth-pad-53,header-3,Left,titleFace)
        closeButton=ctrl(stock,"CloseSettings","",C.face,shellWidth-48,1,46,44,function() sound();ctx.close() end)
        for i=1,2 do corner(closeButton,"CloseSlash"..i,i==1 and 45 or -45,15,20,17,C.ink).Size=U2(17,2) end
        rule(stock,0,header-1,shellWidth)
        local navH=0
        if wide then
            local navW=tight and 123 or 153
            local nav=frame(stock,"SettingsNav",C.face,0,header,navW,footY-header)
            local gap=tight and 0 or 4
            local bh=tight and 44 or 46
            for i,q in ipairs(choices) do
                local tab=ctrl(nav,"SettingsTab_"..q.key,q.name,selected==i and q.wash or C.face,7,6+(i-1)*(bh+gap),navW-14,bh,function() switch(i) end,12)
                tab:SetAttribute("Selected",selected==i)
                if selected==i then frame(tab,"ActiveRule",C.active,7,bh-3,navW-28,2) end
            end
            frame(stock,"NavDivider",C.edge,navW,header,1,footY-header)
            bodyX=navW+pad;bodyW=shellWidth-bodyX-pad
        else
            navH=48
            local navW=shellWidth-pad*2
            local gap=3
            local bw=math.floor((navW-gap*3)/4)
            local nav=frame(stock,"SettingsNav",nil,pad,header,navW,navH)
            for i,q in ipairs(choices) do
                local tab=ctrl(nav,"SettingsTab_"..q.key,q.short,selected==i and q.wash or C.face,(i-1)*(bw+gap),2,bw,44,function() switch(i) end,10)
                tab:SetAttribute("Selected",selected==i)
                if selected==i then frame(tab,"ActiveRule",C.active,6,41,bw-12,2) end
            end
            bodyX=pad;bodyW=shellWidth-pad*2
        end
        local noticeH=tight and 17 or 22
        bodyTop=header+navH+noticeH
        bodyH=math.max(0,footY-bodyTop)
        feedbackLabel=text(stock,"SettingsStatus",feedback,12,feedbackColor,bodyX,header+navH+1,bodyW,noticeH-2,Left,smallFace,true)
        if feedback=="" and wide then feedbackLabel.Text=first.name;feedbackLabel.TextColor3=C.quiet end
        scroller=part("ScrollingFrame",stock,"SettingsControls_"..first.key,nil)
        box(scroller,bodyX,bodyTop,bodyW,bodyH)
        scroller.Active=true
        scroller.ScrollingDirection=Enum.ScrollingDirection.Y
        scroller.ScrollBarThickness=4
        scroller.ScrollBarImageColor3=C.stroke
        scroller.VerticalScrollBarInset=Enum.ScrollBarInset.Always
        scroller.CanvasSize=U2(0,0)
        scroller.AutomaticCanvasSize=Enum.AutomaticSize.None
        renderBody(first.key,scroller,bodyW-8)
        scroller.CanvasPosition=Vector2.new(0,oldY)
        local foot=frame(stock,"SettingsFooter",C.stock,0,footY,shellWidth,footer)
        rule(foot,0,0,shellWidth)
        local width=math.min(157,math.floor((shellWidth-2*pad-6)/2))
        ctrl(foot,"SettingsResetCategory","Reset category",C.face,pad,footPad,width,44,function() sound();setModal("category");refresh() end,12)
        ctrl(foot,"SettingsRestoreDefaults","Restore defaults",C.lilac,shellWidth-pad-width,footPad,width,44,function() sound();setModal("restore");refresh() end,12)
        modal=frame(wrapper,"SettingsConfirmation",C.shadow,0,0,pw,ph)
        modal.BackgroundTransparency=.28
        modal.ZIndex=14
        modal.Visible=false
        modal.Active=true
        local hit=box(part("TextButton",modal,"ModalScrim",nil),0,0,pw,ph)
        hit.Text=""
        hit.AutoButtonColor=false
        hit.Active=true
        hit.Selectable=false
        hit.ZIndex=14
        local mw=math.min(408,pw-17)
        local mh=169
        local card=frame(modal,"ConfirmationSheet",C.stock,math.floor((pw-mw)/2),math.max(3,math.floor((ph-mh)/2)),mw,mh)
        card.ZIndex=15
        modalTitle=text(card,"ConfirmationHeading","",17,C.ink,12,5,mw-24,32,Left,titleFace,true)
        modalTitle.ZIndex=16
        modalCopy=text(card,"ConfirmationMessage","",13,C.quiet,12,38,mw-24,68,Left,plainFace,true)
        modalCopy.ZIndex=16
        local cw=math.floor((mw-28)/2)
        local cancel=ctrl(card,"CancelSettingsConfirm","Cancel",C.face,11,113,cw,44,function() sound();setModal(nil);refresh() end,12)
        cancel.ZIndex=16
        modalOK=ctrl(card,"ConfirmSettingsChange","Confirm",C.lilac,mw-cw-11,113,cw,44,function()
            local kind=modalKind
            if not kind then return end
            sound()
            setModal(nil)
            if kind=="restore" then previewOutcome=nil;ctx.reset("All");say("All settings restored to defaults.")
            elseif kind=="category" then previewOutcome=nil;ctx.reset(choices[selected].key);say("Category reset.")
            elseif kind=="autosell" then apply("autoSell",true,"Auto-Sell preview enabled. No items will sell.") end
            refresh()
        end,12)
        modalOK.ZIndex=16
        cancel.NextSelectionRight=modalOK
        modalOK.NextSelectionLeft=cancel
        setModal(modalKind)
        needsRebuild=false
        refresh()
    end
    local api={}
    local deferredLayout
    local function alignFocusedEdit()
        if not isOpen or not scroller or not UIS.OnScreenKeyboardVisible then return end
        local field=UIS:GetFocusedTextBox()
        if not field or not inControls(field,scroller) then return end
        local top=UIS.OnScreenKeyboardPosition.Y
        if top<=0 then return end
        local bottom=math.min(top-6,scroller.AbsolutePosition.Y+scroller.AbsoluteSize.Y)
        local overlap=field.AbsolutePosition.Y+field.AbsoluteSize.Y-bottom
        if overlap>0 and bottom>scroller.AbsolutePosition.Y+18 then
            local limit=math.max(0,scroller.CanvasSize.Y.Offset-scroller.AbsoluteSize.Y)
            local pos=scroller.CanvasPosition
            scroller.CanvasPosition=Vector2.new(pos.X,math.clamp(pos.Y+overlap,0,limit))
        end
    end
    function api.Layout(x,y,w,h)
        local changed=pw~=w or ph~=h
        local edit=UIS:GetFocusedTextBox()
        if changed and isOpen and edit and inControls(edit,wrapper) then
            deferredLayout={x,y,w,h}
            alignFocusedEdit()
            return
        end
        deferredLayout=nil
        px,py,pw,ph=x,y,w,h
        box(wrapper,px,py,pw,ph)
        if isOpen and (changed or needsRebuild) then render() end
    end
    UIS.TextBoxFocusReleased:Connect(function()
        if not deferredLayout then return end
        task.defer(function()
            local requested=deferredLayout
            if requested and isOpen then api.Layout(table.unpack(requested)) end
        end)
    end)
    UIS:GetPropertyChangedSignal("OnScreenKeyboardVisible"):Connect(alignFocusedEdit)
    UIS:GetPropertyChangedSignal("OnScreenKeyboardPosition"):Connect(alignFocusedEdit)

    function api.Open()
        if isOpen then refresh();return end
        isOpen=true
        needsRebuild=true
        wrapper.Visible=true
        if ctx.sf then ctx.sf:SetAttribute("SettingsVisible",true) end
        render()
    end
    function api.Close()
        deferredLayout=nil
        dropDrag()
        setModal(nil)
        if GuiService.SelectedObject and inControls(GuiService.SelectedObject,wrapper) then
            GuiService.SelectedObject=nil
        end
        isOpen=false
        epoch+=1
        wrapper.Visible=false
        if ctx.sf then
            ctx.sf:SetAttribute("SettingsVisible",false)
            ctx.sf:SetAttribute("SettingsConfirmation","None")
        end
    end
    function api.Refresh() refresh() end
    function api.Back()
        if modalKind then setModal(nil);refresh();return true end
        if isOpen then ctx.close();return true end
        return false
    end
    return api
end

