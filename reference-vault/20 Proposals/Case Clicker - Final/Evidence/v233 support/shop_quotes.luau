-- v2.3.3: local read-only, player-specific price quotes. Never an entitlement or sale flag.
local function buildPassQuotes(fetch, spawnWork, later, notify)
    local entries = {}
    local epoch, active = 0, false
    local request
    request = function(id)
        if not active or type(id) ~= "number" or id<=0 or id%1~=0 then return end
        local e = entries[id]
        if not e then e = {}; entries[id] = e end
        if e.pending or e.asked==epoch then return end
        local generation = epoch
        e.asked=generation; e.pending=true
        spawnWork(function()
            local function attempt(n)
                if not active or generation~=epoch then
                    e.pending=false
                    if active then request(id) end
                    return
                end
                local ok, value = pcall(fetch,id)
                if generation~=epoch or not active then
                    e.pending=false
                    if active then request(id) end
                    return
                end
                if ok and type(value)=="number" and value>=0 and value<math.huge and value%1==0 then
                    e.value=value; e.pending=false; notify(id)
                else
                    e.value=nil; notify(id)
                    if n<3 then later(n==1 and .8 or 2,function() attempt(n+1) end)
                    else e.pending=false end
                end
            end
            attempt(1)
        end)
    end
    return {
        open=function() epoch+=1; active=true end,
        close=function() epoch+=1; active=false end,
        request=request,
        get=function(id) local e=id and entries[id]; return e and e.value end,
    }
end
-- End v2.3.3 quote factory
