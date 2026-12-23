-- Trusted local event/instance doubles. Deliberately no DataModel or VM access.
local function signal()
    local s={fns={}}
    function s:Connect(fn)
        table.insert(self.fns,fn)
        local fns=self.fns
        return {Disconnect=function()
            local i=table.find(fns,fn)
            if i then table.remove(fns,i) end
        end}
    end
    function s:fire(...)
        for _,f in ipairs(table.clone(self.fns)) do f(...) end
    end
    return s
end
local now=0
local os={clock=function() return now end}
local Font={fromEnum=function() return {} end}
local task={defer=function(cb) cb() end}
local focus=nil
local Obj={}
function Obj:SetAttribute(k,v) self.attrs[k]=v end
function Obj:GetAttribute(k) return self.attrs[k] end
function Obj:GetPropertyChangedSignal(k)
    self.props[k]=self.props[k] or signal()
    return self.props[k]
end
function Obj:FindFirstChild(n,recursive)
    for _,o in ipairs(self.children) do
        if o.Name==n then return o end
        if recursive then
            local c=o:FindFirstChild(n,true)
            if c then return c end
        end
    end
end
function Obj:IsDescendantOf(o)
    local p=self.Parent
    while p do
        if p==o then return true end
        p=p.Parent
    end
    return false
end
function Obj:CaptureFocus() focus=self;self.Focused:fire() end
function Obj:Destroy()
    if self==focus then focus=nil end
    if self.Parent then
        local i=table.find(self.Parent.children,self)
        if i then table.remove(self.Parent.children,i) end
    end
    self.Parent=nil
    for _,c in ipairs(table.clone(self.children)) do c:Destroy() end
end
local Instance={}
function Instance.new(className)
    local obj={ClassName=className,Name=className,children={},attrs={},props={},Visible=true,
        Size=UDim2.fromOffset(0,0),Position=UDim2.fromOffset(0,0),CanvasPosition=Vector2.new(0,0)}
    for _,n in ipairs({"Focused","FocusLost","Activated","InputBegan","InputEnded","MouseEnter","MouseLeave"}) do obj[n]=signal() end
    return setmetatable(obj,{
        __index=function(t,k) if k=="Text" then return t._text end;return Obj[k] end,
        __newindex=function(t,k,v)
            if k=="Text" then
                if t._text~=v then rawset(t,"_text",v);if t.props.Text then t.props.Text:fire() end end
            else
                rawset(t,k,v);if k=="Parent" and v then table.insert(v.children,t) end
            end
        end,
    })
end
local model=(function()
-- MODEL_HERE
end)()
local mount=(function()
-- VIEW_HERE
end)()
local fixtures={
    {1223,559,false}, {389,704,true}, {749,331,true}, {320,490,true}, {568,268,true},
    {768,868,true}, {1194,755,true}, {1920,1012,false}, {3840,2100,false}, {944,486,false},
    {844,390,true},{1024,600,false},{1450,730,false},{480,850,true},{667,306,true}
}
local checks,actions,sizes,panels,laneChecks,guardChecks=0,0,0,0,0,0
local small={}
for _,fixture in ipairs(fixtures) do
    for _,pref in ipairs({90,100,115}) do
        local W,H,touch=table.unpack(fixture)
        local tag=W.."x"..H.."@"..pref
        local function verify(v,msg) checks+=1;assert(v,tag.." "..msg) end
        now=0
        local reduce=false
        local sf=Instance.new("ScreenGui")
        local root=Instance.new("Frame")
        local deck=Instance.new("Frame")
        local surface={walletBottom=31}
        local events=signal()
        local ctx={sf=sf,root=root,deck=deck,surface=surface,RS={RenderStepped=events},
            close=function() surface.hide() end, UIS={TouchEnabled=touch,GetFocusedTextBox=function()return focus end},
            scale=function()return pref end,reduced=function()return reduce end,
            tween=function(o,goals)for k,v in pairs(goals) do o[k]=v end end,
            play=function(_)end,requestLayout=function()end}
        local function resize(w,h)
            root.AbsoluteSize=Vector2.new(w,h);deck.Position=UDim2.fromOffset(0,h-76)
        end
        resize(W,H)
        local function find(n)
            local v=root:FindFirstChild(n,true)
            verify(v,"missing "..n)
            return v
        end
        local function checkattr(n,val)
            verify(sf.attrs["Shop"..n]==val,n.." expected "..tostring(val)..", got "..tostring(sf.attrs["Shop"..n]))
        end
        local function layout()
            local panel=find("ShopPanel")
            panels+=1
            local x0,y0=panel.Position.X.Offset,panel.Position.Y.Offset
            local k=panel:FindFirstChild("UIScale").Scale
            local w,h=panel.Size.X.Offset,panel.Size.Y.Offset
            verify(x0>=0 and y0>=0 and x0+w*k<=W+1 and y0+h*k<=H+1,"outside canvas")
            verify(surface.narrow~=deck.Visible,"stale dock")
            verify(not deck.Visible or y0+h*k<deck.Position.Y.Offset,"overlaps dock")
            local function walk(v)
                if not v.Visible then return end
                local width,height=v.Size.X.Offset,v.Size.Y.Offset
                if v.ClassName=="ScrollingFrame" then height=v.CanvasSize.Y.Offset end
                local btns={}
                for _,c in ipairs(v.children) do
                    local x,y,bw,bh=c.Position.X.Offset,c.Position.Y.Offset,c.Size.X.Offset,c.Size.Y.Offset
                    if c.ClassName=="TextButton" then
                        verify(x>=-1 and x+bw<=width+1 and y>=-1 and y+bh<=height+1,"overflow "..c.Name.." bounds "..x..","..y.." size "..bw..","..bh.." in "..width..","..height)
                        for _,b in ipairs(btns) do
                            verify(x+bw<=b[1]+1 or y+bh<=b[2]+1 or x>=b[1]+b[3]-1 or y>=b[2]+b[4]-1,"intersection "..b[5].." "..c.Name)
                        end
                        table.insert(btns,{x,y,bw,bh,c.Name})
                        if touch and W>H and H<505 and v==panel then
                            local safe=W-math.min(174,math.ceil(W*.24))
                            verify((x+bw)*k+x0<=safe-8,"top-right conflict "..c.Name)
                            laneChecks+=1
                        end
                        if touch and (bw*k<43.95 or bh*k<43.95) then small[c.Name]=math.floor(math.min(bw,bh)*k) end
                    end
                    if c.ClassName=="TextLabel" or c.ClassName=="TextBox" then
                        verify(x>=-2 and x+bw<=width+2 and y>=-2 and y+bh<=height+2,
                            "label "..c.Name.." overflow in "..v.Name.." x"..x.." y"..y.." w"..bw.." h"..bh.." ("..width..","..height..")")
                    end
                    walk(c)
                end
            end
            walk(panel)
        end
        local function press(n)
            local v=find(n)
            v.Activated:fire()
            actions+=1
            layout()
            return v
        end
        mount(ctx,model,{mount=function(p,key,z) assert(key and z and p)end})
        surface.show();layout();checkattr("State","Browse")
        local item=find("Product_skip")
        local list=find("ShopScroll")
        if list.CanvasSize.Y.Offset>list.Size.Y.Offset+20 then
            local touchInput={UserInputType=Enum.UserInputType.Touch}
            item.InputBegan:fire(touchInput)
            list.CanvasPosition=Vector2.new(0,20)
            item.InputEnded:fire(touchInput)
            item.Activated:fire(touchInput)
            checkattr("State","Browse")
            item.InputBegan:fire(touchInput)
            item.InputEnded:fire(touchInput)
            item.Activated:fire(touchInput)
            checkattr("State","Preview")
            surface.back();checkattr("State","Browse")
            verify(find("ShopScroll").CanvasPosition.Y==20,"scroll offset ignored")
            guardChecks+=1
        end
        for _,id in ipairs({"skip","unobtainables","vip","double","radio"}) do
            press("Product_"..id)
            checkattr("State","Preview");checkattr("Product",id)
            press("PreviewCancel");checkattr("OwnedCount",0)
        end
        press("Product_tag")
        checkattr("State","Tag")
        find("TagInput").Text="<tag>"
        press("TagApply");checkattr("State","Tag");checkattr("TagValid",false)
        find("TagInput").Text="Pixel 101"
        find("TagInput"):CaptureFocus()
        resize(H,W);surface.reflow()
        verify(find("TagInput").Text=="Pixel 101" and find("TagInput")==focus,"tag rotation")
        resize(W,H);surface.reflow();focus=nil
        press("TagSwatch4");press("TagChroma")
        now=1;events:fire(.1)
        reduce=true;events:fire(.1)
        verify(find("SampleText").TextColor3==Color3.fromHex(model.colors[4]),"static chroma")
        reduce=false
        press("TagApply");checkattr("Product","vip")
        local old=press("PreviewConfirm");old.Activated:fire();checkattr("OwnedCount",1)
        press("TagApply");checkattr("Product","tag")
        press("PreviewConfirm");checkattr("OwnedCount",2)
        press("TagApply");checkattr("LastAction","saved")
        press("TagBack");press("Product_tag")
        verify(find("TagInput").Text=="Pixel 101","tag retained")
        press("TagBack")
        for _,id in ipairs({"skip","unobtainables","double","radio"}) do press("Product_"..id);press("PreviewConfirm") end
        checkattr("OwnedCount",6)
        press("Product_vip");verify(not root:FindFirstChild("PreviewConfirm",true),"owned repurchase");surface.back()
        press("TabBoosts");press("Product_luck15");press("PreviewConfirm");checkattr("LuckSeconds",900)
        now+=10;events:fire(.1);checkattr("S1BoostRemaining",890)
        press("Product_luck30");press("PreviewConfirm");checkattr("LuckSeconds",2690)
        press("Product_luck30");press("PreviewCancel");checkattr("LuckSeconds",2690)
        press("TabBux")
        for _,id in ipairs({"bux19","bux49","bux99","bux249","bux499"})do press("Product_"..id);press("PreviewConfirm")end
        press("TabCodes");find("CodeInput").Text="bad";press("CodeRedeem");checkattr("S1CodeStatus","invalid")
        press("CodeExample");press("CodeRedeem");checkattr("S1CodeStatus","redeemed")
        press("CodeRedeem");checkattr("S1CodeStatus","used")
        press("CodeExampleBloom");find("CodeInput").FocusLost:fire(true);checkattr("CodeState","redeemed")
        press("TabPasses");press("Product_skip");find("CloseShop").Activated:fire()
        checkattr("State","Closed");verify(#events.fns==0,"timer leaked")
        now+=3000;surface.show();checkattr("LuckSeconds",0);surface.hide()
        sizes+=1
    end
end
for k,m in pairs(small)do print("touch minimum below 44",k,m)end
print("view checks",checks,"actions",actions,"layouts",panels,"devices/scales",sizes,"header rights",laneChecks,"scrolling devices",guardChecks)

