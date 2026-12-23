"""Client presentation patch for the approved, SHA-verified v2.3.2 place."""
from pathlib import Path
import re
ROOT=Path(__file__).resolve().parent
def one(text,a,b):
    if text.count(a)!=1: raise ValueError("Shop anchor count changed: "+repr(a[:130]))
    return text.replace(a,b,1)
def apply(sources):
    keys=[k for k in sources if k.endswith("/TicketDeckV4")]
    assert len(keys)==1
    key=keys[0]; h=sources[key]
    i=h.index('Model.passes = {'); j=h.index('Model.boosts = {',i)
    section=h[i:j]
    section,n=re.subn(r', price=\d+', '', section); assert n==6
    h=h[:i]+section+h[j:]
    quote_factory=(ROOT/"shop_quotes.luau").read_text()
    h=one(h,'    local bookmarks={}\n    local liveTag', '''    local bookmarks={}
'''+quote_factory+'''    local store=game:GetService("MarketplaceService")
    local bindings={}
    local quotes
    local function paintPrices(id)
        for label,binding in pairs(bindings) do
            if not label.Parent then bindings[label]=nil
            elseif binding.id==id then
                local value=quotes.get(id)
                label.Text=(value~=nil and tostring(value)..binding.unit or "—").." · "..binding.status
            end
        end
    end
    quotes=buildPassQuotes(function(id)
        local info=store:GetProductInfoAsync(id,Enum.InfoType.GamePass)
        return info and info.PriceInRobux
    end,task.spawn,task.delay,paintPrices)
    local function bindPrice(label,item,unit,status)
        if item.kind~="pass" or item.offSale then return end
        local id=clientEntitlements.passIds and clientEntitlements.passIds[item.id]
        label.TextScaled=true;label.Text="— · "..status
        if type(id)~="number" or id<=0 then return end
        bindings[label]={id=id,unit=unit,status=status}
        paintPrices(id);quotes.request(id)
    end
    local function openPrices()
        quotes.open()
        for _,item in ipairs(Model.passes) do
            if not item.offSale then quotes.request(clientEntitlements.passIds and clientEntitlements.passIds[item.id]) end
        end
    end
    local function canOfferPlus()
        local ok,value=pcall(function() return lp.HasRobloxSubscription end)
        return ok and value==false
    end
    local plusPromptTime=-math.huge
    local plusConn
    local liveTag''')
    a='''        if item.kind=="pass" and item.price>0 then
            labelText=tostring(item.price).." R$ · "..(isOwned and "Owned" or isOnSale and "Available" or "Off sale")
        end
'''
    h=one(h,a,'')
    h=one(h,'        if item.kind=="pass" and item.price>0 then priceLabel.TextScaled=true end','        bindPrice(priceLabel,item," R$",isOwned and "Owned" or isOnSale and "Available" or "Off sale")')
    h=one(h,'''        if item.kind=="pass" and item.price>0 then
            line=tostring(item.price).." Robux · "..(isOwned and "Owned" or isOnSale and "Available" or "Off sale")
        end
        text(p,"PreviewPrice",line,left,base+titleH,tw,23,20,isOwned and sea or muted,bold,L)''','''        local detailsPrice=text(p,"PreviewPrice",line,left,base+titleH,tw,23,20,isOwned and sea or muted,bold,L)
        bindPrice(detailsPrice,item," Robux",isOwned and "Owned" or isOnSale and "Available" or "Off sale")''')
    h=one(h,'    local function clearPanel()\n        table.clear(glints);','    local function clearPanel()\n        table.clear(bindings)\n        table.clear(glints);')
    h=one(h,'''        body.Size=rect(view.bodyW,used)
        inner.CanvasSize=rect(0,used)''','''        if state=="Browse" and tab==1 and canOfferPlus() then
            local footH=view.touch and view.hit or 31
            local footW=math.min(139,view.bodyW-6)
            local b=interactive(body,"GetRobloxPlus",math.floor((view.bodyW-footW)/2),used+3,footW,footH,function()
                if not canOfferPlus() or os.clock()-plusPromptTime<5 then return end
                plusPromptTime=os.clock()
                pcall(function() store:PromptRobloxSubscriptionPurchase(lp) end)
            end)
            text(b,"Caption","Get Roblox Plus",2,0,footW-4,footH,15,link,Enum.Font.SourceSansSemibold)
            used+=footH+6
        end
        body.Size=rect(view.bodyW,used)
        inner.CanvasSize=rect(0,used)''')
    h=one(h,'''        surface.active=true;stage.Visible=true
        state="Browse";hint=nil;bad=false''','''        surface.active=true;stage.Visible=true
        openPrices()
        -- Subscription and personalized prices can change while the Shop is open.
        local ok,signal=pcall(function() return lp:GetPropertyChangedSignal("HasRobloxSubscription") end)
        if ok then
            plusConn=signal:Connect(function()
                openPrices()
                if surface.active then bookmark();redraw(false,"SubscriptionUpdate") end
            end)
        end
        state="Browse";hint=nil;bad=false''')
    h=one(h,'''        bookmark();cancel()
        if renderConn then renderConn:Disconnect();renderConn=nil end''','''        bookmark();cancel()
        quotes.close()
        if plusConn then plusConn:Disconnect();plusConn=nil end
        if renderConn then renderConn:Disconnect();renderConn=nil end''')
    sources[key]=h
    return sources
