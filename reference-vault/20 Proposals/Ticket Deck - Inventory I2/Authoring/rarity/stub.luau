-- Detached driver and property simulation. All color, sequence, buffer and
-- vector functions are Luau runtime values. No actual Studio pixels/input.
local tickFn, connects, disconnects, writes, creates, plateCount, plateAt, now, reduced = nil,0,0,0,0,0,{},0,false
local Service={RenderStepped={}}
function Service.RenderStepped:Connect(fn)
    assert(not tickFn,"duplicate clock")
    connects+=1;tickFn=fn
    return {Disconnect=function()assert(tickFn);tickFn=nil;disconnects+=1 end}
end
local function step(n,dt)
    for i=1,n do
        now+=dt
        if tickFn then tickFn(dt) end
    end
end
local AssetService={}
function AssetService:CreateEditableImage(options)
    assert(mode~="fallback","Simulate unavailable image")
    assert(options.Size==Vector2.new(144,144))
    local image={}
    function image:WritePixelsBuffer(pos,size,b)
        assert(pos.X==0 and pos.Y==0 and size==options.Size)
        assert(buffer.len(b)==4*144*144)
        plateCount+=1;plateAt[plateCount]=b
    end
    function image:Destroy() end
    return image
end
local Content={fromObject=function(img)return img end}
local game={GetService=function(_,name)
    if name=="AssetService" then return AssetService end
    if name=="RunService" then return Service end
    error("unexpected service")
end}
local Instance={}
function Instance.new(className)
    creates+=1
    local data={ClassName=className,Visible=true,children={}}
    local obj=setmetatable({},{
        __index=data,
        __newindex=function(_,k,v)
            if k=="Parent" then table.insert(v.children,_) end
            if k=="BackgroundTransparency" then assert(v>=0 and v<=1) end
            writes+=1;data[k]=v
        end
    })
    function obj:Destroy()
        if self.dead then return end
        self.dead=true
        for _,child in ipairs(self.children) do child:Destroy() end
    end
    return obj
end
