-- Exercise the shipped rebuild dispatcher, stage prefix and picker paint, with fake GUI nodes.
local src = require("./place_sources")["StarterPlayer/StarterPlayerScripts/TicketDeckV4"]
local function cut(a,b)
    local i=assert(src:find(a,1,true),a)
    local j=assert(src:find(b,i+#a,true),b)
    return src:sub(i,j-1)
end
local dispatcher=cut("local function rebuild()", "local function selectRow(")
local prefix=cut("renderStage=function(w,h)", "\tlocal fscale=pref/100")
local pickPaint=src:match("(panel%.BackgroundColor3=sheet;panel%.BackgroundTransparency=%.015)")
local registerPaint=src:match("(panel%.BackgroundColor3=sheet;panel%.BackgroundTransparency=%.19)")
assert(pickPaint and registerPaint)
local function scenario(stage, w, h, skip)
    local panel={children={}, BackgroundTransparency=0}
    function panel:ClearAllChildren() table.clear(self.children) end
    local env={panel=panel, sheet="white",night="night",surface={},deck={},pref=100,
        caseArt={park=function() end, anchor=function() end},
        caseThumbWarm={select=function() end},index=1, event=function() end,
        bounds=function() return 0,0,w,h,w<800 end,
        box=function() end}
    env.batchSummary=function(width,height)
        assert(panel.BackgroundTransparency==1, "picker background visible while summary mounted")
        assert(#panel.children==0, "picker or reel still mounted")
        local bw=math.min(width,550)
        panel.children[1]={name="BatchResults", width=bw, x=math.floor((width-bw)/2), h=height}
    end
    local f=assert(loadstring([[
        local function renderQuantity()
            ]]..pickPaint..[[
            panel.children[1]="QuantityPicker"
        end
        local function renderSelection()
            ]]..registerPaint..[[
            panel.children[1]="CaseRows"
        end
    ]]..stage..[[
        panel.children[1]="NonBatchStage"
        end
    ]]..dispatcher.."return rebuild"))
    setfenv(f,setmetatable(env,{__index=getfenv()}))
    local rebuild=f()
    local function mount(state, receipt)
        env.state=state;env.serverLastReceipt=receipt
        rebuild()
    end
    mount("Quantity");assert(panel.children[1]=="QuantityPicker" and panel.BackgroundTransparency==.015)
    if not skip then
        mount("Opening");assert(panel.BackgroundTransparency==1 and panel.children[1]=="NonBatchStage")
    end
    local function batch(id)
        mount("Reward",{id=id,groups={{1,1},{2,1}}})
        local c=panel.children[1]
        assert(#panel.children==1 and c.name=="BatchResults" and math.abs(w-(2*c.x+c.width))<=1)
    end
    batch(1);batch(2) -- Affordable Open Again keeps current quantity; no picker.
    mount("Select");assert(panel.children[1]=="CaseRows" and panel.BackgroundTransparency==.19)
    mount("Quantity");assert(panel.children[1]=="QuantityPicker" and panel.BackgroundTransparency==.015)
    batch(3);mount("Quantity");assert(panel.children[1]=="QuantityPicker" and panel.BackgroundTransparency==.015)
end
for _,size in ipairs({{1920,1080},{2560,1440},{390,844},{844,390}}) do
    scenario(prefix,size[1],size[2],true)
    scenario(prefix,size[1],size[2],false)
end
-- Recreate the old ordering verbatim; the Skip direct path must fail.
local i=assert(prefix:find("\tpanel.BackgroundColor3=night;panel.BackgroundTransparency=1\n",1,true))
local first=prefix:find("\n",1,true)
local finish=assert(prefix:find("\n",i,true))
assert(i==first+1)
local old=prefix:sub(1,first)..prefix:sub(finish+1)..prefix:sub(i,finish)
local ok, err=pcall(scenario,old,2560,1440,true)
assert(not ok and tostring(err):find("picker background visible",1,true))
print("Multi-Open GUI PASS: 4 viewport dimensions x Skip/normal, old picker children cleared, hidden parent, repeat, closure, quantity repaint, failing v2.3.3 order")
local batchUI=cut("local function batchSummary(w,h)", "renderStage=function(w,h)")
local singleUI=cut("local function action(n,title,x,width,bg,fg,fn,sz)", "\t\tlocal inset=")
local buttonUI=cut("local function rewardAction(", "local function batchSummary(w,h)")
assert(batchUI:find("local btn=rewardAction(",1,true) and singleUI:find("return rewardAction(",1,true))
assert(buttonUI:find('"KeyEdge"',1,true) and buttonUI:find("b.InputBegan:Connect",1,true))
assert(batchUI:find('footerAction("SellResults","SELL ALL",1,C("FF8C86")',1,true))
assert(batchUI:find('queueBatchAction(r,"Sell",nil)',1,true))
assert(batchUI:find('queueBatchAction(r,"Sell",g[1])',1,true))
assert(batchUI:find('queueBatchAction(r,nextWear,g[1])',1,true))
assert(batchUI:find('surface.repeatCase("Reward",id)',1,true))
print("Shared reward button renderer and batch transaction dispatch PASS")
