-- Observational only: measure the committed receipt, not image assignment or script boot.
local function makeCaseArtTiming(screen, now)
    local api={}
    local requestId,clickAt,acceptedAt,reelEndedAt,endedAt,revealedAt
    local currentId
    local fields={
        "CaseClickToOpeningMs","CaseAckToOpeningMs","CaseClickToReelMs","CaseAckToReelMs",
        "CaseClickToRewardMs","CaseAckToRewardMs","CaseEndToRewardMs","CaseReelEndToRewardMs",
        "CaseArtPendingAtReveal","CaseArtVeilAtReveal","CaseArtVeilMs",
        "CaseSkipVeilMs","CaseArtRevealMode","CaseArtRevealState","CaseArtVeilEnd","CaseArtLoadedAfterRevealMs",
    }
    local function set(name,value) screen:SetAttribute(name,value) end
    local function interval(t0,t1)
        if t0==nil or t1==nil then return nil end
        return math.max(0,math.round((t1-t0)*1000))
    end
    local openingStarted,reelStarted
    local committedClick
    function api.dispatched(req,idClickAt)
        requestId=req;clickAt=type(idClickAt)=="number" and idClickAt or nil
    end
    function api.accepted(id,req,mode)
        currentId=id;acceptedAt=now();reelEndedAt=nil;endedAt=nil;revealedAt=nil;openingStarted=false;reelStarted=false
        committedClick=req==requestId and clickAt or nil
        for _,name in ipairs(fields) do set(name,nil) end
        set("CaseArtReceiptId",id);set("CaseArtRevealMode",mode);set("CaseArtRevealState","pending")
    end
    function api.opening(id)
        if id~=currentId or openingStarted then return end
        openingStarted=true
        local t=now()
        set("CaseClickToOpeningMs",interval(committedClick,t));set("CaseAckToOpeningMs",interval(acceptedAt,t))
    end
    function api.reel(id)
        if id~=currentId or reelStarted then return end
        reelStarted=true
        local t=now()
        set("CaseClickToReelMs",interval(committedClick,t));set("CaseAckToReelMs",interval(acceptedAt,t))
    end
    function api.reelEnded(id)
        if id==currentId and not reelEndedAt then reelEndedAt=now() end
    end
    function api.ended(id)
        if id==currentId and not endedAt then endedAt=now() end
    end
    function api.reveal(id,status,opaqueVeil)
        if id~=currentId or revealedAt~=nil then return end
        revealedAt=now()
        set("CaseClickToRewardMs",interval(committedClick,revealedAt))
        set("CaseAckToRewardMs",interval(acceptedAt,revealedAt))
        set("CaseEndToRewardMs",interval(endedAt,revealedAt))
        set("CaseReelEndToRewardMs",interval(reelEndedAt,revealedAt))
        set("CaseArtPendingAtReveal",status=="pending")
        set("CaseArtVeilAtReveal",opaqueVeil==true)
    end
    function api.veilDeadline(id)
        if id==currentId and revealedAt~=nil then return revealedAt+1 end
    end
    function api.veilDone(id,reason)
        if id~=currentId or screen:GetAttribute("CaseArtVeilEnd")~=nil then return end
        local visible=screen:GetAttribute("CaseArtVeilAtReveal")
        local ms=visible and interval(revealedAt,now()) or 0
        set("CaseArtVeilMs",ms)
        set("CaseArtVeilEnd",visible and reason or "not-needed")
        if screen:GetAttribute("CaseArtRevealMode")=="skip" then set("CaseSkipVeilMs",ms) end
    end
    function api.ready(id,status)
        if id~=currentId or screen:GetAttribute("CaseArtRevealState")~="pending" then return end
        if status=="superseded" then status="interrupted" end
        api.veilDone(id,status)
        if status=="ready" then set("CaseArtLoadedAfterRevealMs",interval(revealedAt,now())) end
        set("CaseArtRevealState",status)
    end
    return api
end
local caseArtTiming=makeCaseArtTiming(sf,os.clock)
