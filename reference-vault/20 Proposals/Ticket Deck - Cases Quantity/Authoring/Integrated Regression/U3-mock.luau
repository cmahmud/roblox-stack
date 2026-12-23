local legacy=false
local sf={}
function sf:GetAttribute(k) return self[k] end
function sf:SetAttribute(k,v) self[k]=v end
local root={AbsoluteSize={X=1280,Y=668}}
local deck={Position={Y={Offset=602}}}
local surface={active=true,walletBottom=36}
local UIS={TouchEnabled=false}
local ink,mid,white,night,text,green,left,center=C(),C(),C(),C(),C(),C(),"L","C"
local Enum={Font={},LineJoinMode={},UserInputType={}}
local function signal()
    return {Connect=function(self,cb) self.fn=cb end}
end
local Node={}
Node.__index=Node
local function frame(parent,name)
    local o=setmetatable({Name=name,Parent=parent,children={},Active=true,Visible=true,MouseEnter=signal(),MouseLeave=signal(),InputBegan=signal(),InputEnded=signal(),Activated=signal()},Node)
    if parent and parent.children then table.insert(parent.children,o) end
    return o
end
function Node:SetAttribute(k,v) self[k]=v end
function Node:GetChildren() return self.children end
function Node:FindFirstChild(n,deep)
    for _,child in ipairs(self.children) do
        if child.Name==n then return child end
        if deep then local f=child:FindFirstChild(n,true);if f then return f end end
    end
end
function Node:ClearAllChildren()
    for _,child in ipairs(self.children) do child.Parent=nil end
    self.children={}
end
function Node:Destroy()
    if self.Parent then table.remove(self.Parent.children,table.find(self.Parent.children,self));self.Parent=nil end
end
local function box(o,x,y,w,h)
    o.Position={X={Offset=x},Y={Offset=y}}
    o.Size={X={Offset=w},Y={Offset=h}}
    o.x,o.y,o.w,o.h=x,y,w,h
end
local function scale() end
local function button(p,n) return frame(p,n) end
local function label(p,n,v)
    local o=frame(p,n)
    o.Text=v;return o
end
local Instance={new=function() return frame(nil,"") end}
local Vector3={new=function() return {} end}
local UDim2={fromOffset=function(x,y) return {X={Offset=x},Y={Offset=y}} end}
local function tween(o,props) for k,v in pairs(props) do o[k]=v end end
local delayed={}
local task={defer=function(cb) cb() end,delay=function(_,cb) table.insert(delayed,cb) end}
local function flush()
    local batch=delayed;delayed={}
    for _,cb in ipairs(batch) do cb() end
end
local function facetPaper(...) return {} end
local function mountCase() return nil end
local function itemView(parent,i,v)
    v=v or frame(parent,"SampleAccessory")
    v.fixtureItem=i;return v
end
local function makeRibbon(p)
    local h=frame(p,"Preview19")
    itemView(h,sf.MockOutcome)
    return function() return 0 end
end
local function glowFx() return function() end end
local waiting=false
local function awaitingModel() return waiting end
local RS={IsStudio=function() return false end}
local started=0
local OpeningMotion={Begin=function(o)
    started+=1
    function o:Cancel() self.cancelled=true end
    return o
end,Sample=function() return {reelFrame=1,settle=1} end,Duration=function() return 3 end}
local sounds={}
local audio={Loaded=function() return true end,Play=function(_,cue) sounds[cue]=(sounds[cue] or 0)+1 end,Stop=function() end}
local confirms=false
local function saleConfirmEnabled() return confirms end
local function setSaleConfirmEnabled(x) confirms=x end
local function reduced() return false end
local draw,rolls=1,0
local Random={new=function() return {NextInteger=function(_,a,b)
    eq(a,1);eq(b,100);rolls+=1;return draw
end} end}
local pref,balance,tix=100,10000,36
local upgrade={model=Model.new({
    get=function(currency) return currency=="Tix" and tix or balance end,
    set=function(currency,v) if currency=="Tix" then tix=v else balance=v end end,
    skip=function() return sf.SkipAnimation end
})}

