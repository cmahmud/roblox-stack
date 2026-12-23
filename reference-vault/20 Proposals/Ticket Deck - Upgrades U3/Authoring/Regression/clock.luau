-- This block supersedes only host mocks. Every UI function under test remains unedited.
local tickCallback,oldTick
local game={GetService=function(_,service)
    eq(service,"RunService")
    return {RenderStepped={Connect=function(_,cb)
        expect(tickCallback==nil,"only one active controller")
        tickCallback=cb
        return {Disconnect=function() eq(tickCallback,cb);oldTick=cb;tickCallback=nil end}
    end}}
end}
local ColorSequence={new=function() return {} end}
local ColorSequenceKeypoint=ColorSequence
UDim2.new=function(x,a,y,b) return {X={Scale=x,Offset=a},Y={Scale=y,Offset=b}} end
local function reelStamp() return false end
local reduce=false
local function reduced() return reduce end

