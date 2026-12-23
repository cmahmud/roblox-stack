local function mountCatalogue(ctx)
    -- Local UI routing only. A single L9 controller owns catalogue state and media.
    local active=false
    local bound=nil
    local watch=nil
    local function resolve()
        if not RS:IsStudio() or game.PlaceId~=0 then return nil,"Catalogue is available only in the local Studio playtest." end
        local host=pg:FindFirstChild("TicketDeckLiveCatalogueL9")
        local route=host and host:FindFirstChild("CCLiveCatalogueRoute")
        if not route or not route:IsA("BindableFunction") then return nil,"Catalogue is not ready. Try again in a moment." end
        if bound~=route then
            if watch then watch:Disconnect() end
            bound=route
            watch=host:GetAttributeChangedSignal("CatalogueOpen"):Connect(function()
                if bound==route and active and host:GetAttribute("CatalogueOpen")==false then
                    active=false
                    ctx.closed()
                end
            end)
        end
        return route
    end
    local function call(route,cmd)
        local ok,done=pcall(route.Invoke,route,cmd)
        return ok and done==true
    end
    return {
        show=function()
            if active then return true end
            local route,reason=resolve()
            if not route or not call(route,"Open") then ctx.unavailable(reason or "Catalogue could not open.");return false end
            active=true;ctx.opened();return true
        end,
        hide=function()
            if not active then return end
            active=false
            if bound and bound.Parent then call(bound,"Hide") end
            ctx.hidden()
        end,
        resize=function() end, -- The independent L9 panel observes its own safe viewport.
        back=function() if active and bound and bound.Parent then call(bound,"Back") end end,
        active=function() return active end,
    }
end
