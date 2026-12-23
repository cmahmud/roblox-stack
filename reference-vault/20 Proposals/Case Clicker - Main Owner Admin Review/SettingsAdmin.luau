        do
            local admin=lp.UserId==876031042 and pg:FindFirstChild("CCOwnerAdmin")
            if admin and admin:IsA("RemoteFunction") then
                ctrl(stock,"OwnerAdminLaunch","ADMIN",C.yellow,shellWidth-132,4,77,38,function()
                    if stock:FindFirstChild("OwnerAdminPanel") then return end
                    local shade=frame(stock,"OwnerAdminPanel",C.stock,0,0,shellWidth,ph-3)
                    shade.ZIndex=20
                    shade.Active=true
                    local title=text(shade,"Title","Owner Admin",17,C.ink,10,5,shellWidth-90,30,Left,titleFace)
                    title.ZIndex=23
                    local back=ctrl(shade,"Back","Back",C.lilac,shellWidth-76,5,64,30,function() shade:Destroy() end,12)
                    back.ZIndex=23
                    local status=text(shade,"Status","Choose a player in this server.",12,C.ink,10,78,shellWidth-20,42,Left,smallFace)
                    status.ZIndex=23;status.TextWrapped=true
                    local function invoke(...)
                        local ok,a,b=pcall(admin.InvokeServer,admin,...)
                        if not ok then return false,"Request failed." end
                        return a,b
                    end
                    local list=Instance.new("ScrollingFrame")
                    list.Name="AdminBody";list.Position=UDim2.fromOffset(8,126)
                    list.Size=UDim2.new(1,-16,1,-130);list.BackgroundTransparency=1;list.ScrollBarThickness=6
                    list.CanvasSize=UDim2.new();list.AutomaticCanvasSize=Enum.AutomaticSize.Y
                    list.ZIndex=21;list.Parent=shade
                    local width=math.max(205,shellWidth-30)
                    local selected,pending,body,busy
                    local setupPlayers,showFields
                    local function reset()
                        if body then body:Destroy() end
                        list.CanvasPosition=Vector2.zero
                        body=Instance.new("Frame")
                        body.Name="Rows";body.BackgroundTransparency=1;body.Size=UDim2.new(1,0,0,0)
                        body.AutomaticSize=Enum.AutomaticSize.Y;body.ZIndex=22;body.Parent=list
                        local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,4);layout.Parent=body
                    end
                    local function row(name)
                        local f=frame(body,name,C.face,0,0,width,36);f.ZIndex=22;return f
                    end
                    local function note(v)
                        if status.Parent then status.Text=tostring(v) end
                    end
                    local function cancel()
                        pending=nil
                        local old=shade:FindFirstChild("ApplyReviewed")
                        if old then old:Destroy() end
                    end
                    local function preview(id,key,val)
                        if busy then return end
                        cancel()
                        busy=true
                        local ok,value=invoke("prepare",id,key,val)
                        busy=false
                        if not shade.Parent then return end
                        if not ok then note(value);return end
                        pending=value.token
                        note(value.summary)
                        local c=ctrl(shade,"ApplyReviewed","Confirm edit",C.mint,shellWidth-133,39,121,33,function()
                            if not pending or busy or selected~=id then return end
                            local token=pending
                            cancel();busy=true
                            local success,message=invoke("commit",token)
                            busy=false
                            if shade.Parent then note(message or (success and "Applied." or "Edit rejected.")) end
                        end,12)
                        c.ZIndex=23
                    end
                    showFields=function(id,name)
                        if busy then return end
                        cancel();selected=id;busy=true
                        local ok,result=invoke("read",id)
                        busy=false
                        if not shade.Parent then return end
                        if not ok then note(result);return end
                        reset()
                        note("Editing @"..name..". Review and confirm each change.")
                        local pretty={balance="Case-Bux",tix="Whole Tix",fraction="Tix billionths",rebirths="Rebirths",click="Click Power",luck="Case Luck",speed="Opening Speed",slots="Trading Slots",multi="Multi-Open",charges="Bonus charges",clicks="Lifetime clicks",opens="Lifetime opens",sales="Lifetime sales",Health="Health",MaxHealth="Max health",WalkSpeed="Walk speed",JumpPower="Jump power",JumpHeight="Jump height"}
                        for _,key in ipairs({"balance","tix","fraction","rebirths","click","luck","speed","slots","multi","charges","clicks","opens","sales","Health","MaxHealth","WalkSpeed","JumpPower","JumpHeight"}) do
                            local value=result.fields[key]
                            if value~=nil then
                                local f=row(key);local x=math.floor(width*.42)
                                local l=text(f,"Field",pretty[key],12,C.ink,6,0,x-8,36,Left,smallFace);l.ZIndex=23
                                local box=Instance.new("TextBox");box.Name="Value";box.Text=tostring(value);box.ClearTextOnFocus=false
                                box.Font=mono;box.TextSize=12;box.TextColor3=C.ink;box.BackgroundColor3=C.white
                                box.Position=U2(x,3);box.Size=U2(width-x-70,30);box.ZIndex=23;box.Parent=f
                                local edit=ctrl(f,"Review","Review",C.lilac,width-66,3,61,30,function() preview(id,key,tonumber(box.Text)) end,12)
                                edit.ZIndex=23
                            end
                        end
                        local f=row("ActualPasses");local pass={}
                        for _,p in ipairs({{"skip","Skip"},{"vip","VIP"},{"radio","Radio"},{"tag","Tag"}}) do
                            if result.passes[p[1]] then pass[#pass+1]=p[2] end
                        end
                        local l=text(f,"Passes","Real passes: "..(#pass>0 and table.concat(pass,", ") or "None"),12,C.ink,6,0,width-12,36,Left,smallFace)
                        l.ZIndex=23;l.TextWrapped=true
                    end
                    setupPlayers=function()
                        if busy then return end
                        cancel();selected=nil;busy=true
                        local ok,rows=invoke("list")
                        busy=false
                        if not shade.Parent then return end
                        if not ok then note(rows);return end
                        reset();note("Choose a loaded player in this server.")
                        for _,pl in ipairs(rows) do
                            local f=row("Player_"..pl.id)
                            local b=ctrl(f,"Select","@"..pl.name,C.lilac,0,0,width,35,function() showFields(pl.id,pl.name) end,13)
                            b.ZIndex=23
                        end
                    end
                    local players=ctrl(shade,"Players","Players / refresh",C.lilac,10,39,127,33,setupPlayers,12)
                    players.ZIndex=23
                    setupPlayers()
                end,12)
            end
        end
