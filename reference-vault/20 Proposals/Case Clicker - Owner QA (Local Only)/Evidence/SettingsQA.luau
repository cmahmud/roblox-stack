        do
            local qRemote=game:GetService("RunService"):IsStudio() and game.PlaceId==0 and game.GameId==0 and lp.UserId==876031042 and pg:FindFirstChild("CCPrivateOwnerQA")
            if qRemote and qRemote:IsA("RemoteFunction") then
                ctrl(stock,"OwnerQALaunch","QA",C.yellow,shellWidth-109,4,54,38,function()
                    local shade=frame(stock,"OwnerQAPanel",C.stock,0,0,shellWidth,ph-3)
                    shade.ZIndex=20;shade.Active=true
                    local title=text(shade,"OwnerQATitle","OWNER QA  •  LOCAL ONLY",17,C.ink,12,3,shellWidth-96,28,Left,titleFace)
                    title.ZIndex=22
                    local quit=ctrl(shade,"CloseOwnerQA","Back",C.lilac,shellWidth-76,5,64,30,function() shade:Destroy() end,12);quit.ZIndex=22
                    local feedback=text(shade,"OwnerQAStatus","Changes reset when Play stops.",12,C.good,12,31,shellWidth-24,23,Left,smallFace);feedback.ZIndex=22
                    local list=Instance.new("ScrollingFrame");list.Name="OwnerQAFields";list.Position=UDim2.fromOffset(8,57)
                    list.Size=UDim2.new(1,-16,1,-63);list.BackgroundTransparency=1;list.ScrollBarThickness=6
                    list.CanvasSize=UDim2.new();list.AutomaticCanvasSize=Enum.AutomaticSize.Y;list.ZIndex=21;list.Parent=shade
                    local order=Instance.new("UIListLayout");order.Padding=UDim.new(0,4);order.Parent=list
                    local width=math.max(250,shellWidth-29)
                    local function row(name)
                        local f=frame(list,name,C.face,0,0,width,35);f.ZIndex=22;return f
                    end
                    local function label(f,name)
                        local l=text(f,"Label",name,12,C.ink,8,0,math.floor(width*.43)-10,35,Left,smallFace);l.ZIndex=23
                    end
                    local function input(f,hint,x,w,value)
                        local b=Instance.new("TextBox");b.Name=hint;b.PlaceholderText=hint;b.Text=value==nil and "" or tostring(value)
                        b.Position=UDim2.fromOffset(x,3);b.Size=UDim2.fromOffset(w,29);b.BackgroundColor3=C.white
                        b.TextColor3=C.ink;b.TextSize=13;b.Font=mono;b.ClearTextOnFocus=false;b.ZIndex=23;b.Parent=f;return b
                    end
                    local busy=false
                    local function send(k,v,num)
                        if busy then return false,nil end
                        busy=true
                        local ok,a,b=pcall(qRemote.InvokeServer,qRemote,k,v,num)
                        busy=false
                        if feedback.Parent then
                            feedback.Text=ok and type(b)=="string" and b or (ok and a and "Local test session only." or "Could not apply.")
                            feedback.TextColor3=ok and a and C.good or C.warn
                        end
                        return ok and a,b
                    end
                    local ok,current=send("read")
                    current=ok and type(current)=="table" and current or {}
                    local fields={
                        {"Case-Bux","balance"},{"Whole Tix","tix"},{"Tix fraction (billionths)","fraction"},
                        {"Rebirth count","rebirths"},{"Click Power","click"},{"Case Luck (0–100)","luck"},
                        {"Opening Speed (0–50)","speed"},{"Trading Slots (0–1)","slots"},{"Multi-Open (1+)","multi"},
                        {"Q3 bonus charges","charges"},{"Lifetime clicks","clicks"},{"Lifetime opens","opens"},{"Lifetime sales","sales"},
                        {"Health","health"},{"Max health","maxHealth"},{"Walk speed","walk"},{"Jump power","jumpPower"},{"Jump height","jumpHeight"},
                    }
                    for _,pair in ipairs(fields) do
                        local name,k=pair[1],pair[2];local f=row("QA_"..k);label(f,name)
                        local x=math.floor(width*.43)
                        local b=input(f,"Whole number",x,width-x-74,current[k])
                        local apply=ctrl(f,"Set_"..k,"Set",C.mint,width-67,3,62,29,function() send(k,tonumber(b.Text)) end,12);apply.ZIndex=23
                    end
                    for _,pair in ipairs({{"Skip Animation","skip"},{"VIP","vip"},{"Radio","radio"},{"Custom Tag (needs VIP)","tag"}}) do
                        local name,k=pair[1],pair[2];local f=row("QA_pass_"..k);label(f,name)
                        local on=current["pass_"..k]==true
                        local b
                        b=ctrl(f,"Toggle_"..k,on and "Simulated ON" or "OFF",C.yellow,math.floor(width*.43),3,math.floor(width*.52),29,function()
                            if send("pass_"..k,not on) then on=not on;if b.Parent then b.Text=on and "Simulated ON" or "OFF" end end
                        end,12);b.ZIndex=23
                    end
                    local f=row("QA_AddItem");label(f,"Add test item")
                    local x=math.floor(width*.40)
                    local id=input(f,"Asset ID",x,math.floor(width*.33),4773591735)
                    local quantity=input(f,"Qty",math.floor(width*.75),math.floor(width*.11),1)
                    local add=ctrl(f,"QA_Add","Add",C.mint,math.floor(width*.88),3,math.floor(width*.115),29,function() send("item",tonumber(id.Text),tonumber(quantity.Text)) end,11);add.ZIndex=23
                    local bottom=row("QA_ResetRow")
                    local arm=false
                    local clear
                    clear=ctrl(bottom,"QA_Empty","Empty test inventory",C.pink,6,3,math.floor(width*.54),29,function()
                        if arm then send("empty",true);arm=false;if clear.Parent then clear.Text="Empty test inventory" end
                        else arm=true;clear.Text="Confirm empty test inventory" end
                    end,11);clear.ZIndex=23
                    local respawn=ctrl(bottom,"QA_Respawn","Respawn",C.sky,math.floor(width*.61),3,math.floor(width*.34),29,function() send("respawn",true) end,11);respawn.ZIndex=23
                end,12)
            end
        end
