-- Reward text and actions are already mounted. A cold hero gets only an
-- image-sized cover; batch rows instead keep their individual lazy placeholders.
local function revealPictures(artRoot,makeVeil)
    local id=receipt
    if not artRoot then
        caseArtTiming.reveal(id,"unavailable",false)
        caseArtTiming.ready(id,"unavailable")
        return
    end
    local thumbs={}
    for _,p in ipairs(artRoot:GetDescendants()) do
        if p:IsA("ImageLabel") and p.Name=="NativeCopyThumbnail" then thumbs[#thumbs+1]=p end
    end
    local function current()
        return sf:GetAttribute("CaseArtReceiptId")==id and receipt==id and artRoot.Parent~=nil
    end
    local function status()
        local unseen=false
        for _,p in ipairs(thumbs) do
            if not p.Parent then return "superseded" end
            if not p.IsLoaded then
                if p.Parent:GetAttribute("ThumbnailState")=="unavailable" then unseen=true else return "pending" end
            end
        end
        return (#thumbs==0 or unseen) and "unavailable" or "ready"
    end
    if not current() then return end
    local old=artRoot:FindFirstChild("ArtworkHydration")
    if old then old:Destroy() end
    local now=status()
    caseArtTiming.reveal(id,now,makeVeil and now=="pending")
    if now~="pending" then caseArtTiming.ready(id,now);return end
    local cover
    if makeVeil and os.clock()<(caseArtTiming.veilDeadline(id) or 0) then
        cover=frame(artRoot,"ArtworkHydration",C("FAF8F4"),0)
        cover.Active=false;cover.ZIndex=12;scale(cover,0,0,1,1)
        local caption=label(cover,"Loading","Loading artwork…","bold",14,mid)
        caption.ZIndex=13;caption.TextWrapped=true;scale(caption,.06,0,.88,1)
    end
    task.spawn(function()
        while current() do
            local state=status()
            if state~="pending" then caseArtTiming.ready(id,state);break end
            if os.clock()>=(caseArtTiming.veilDeadline(id) or 0) then
                caseArtTiming.veilDone(id,"timeout")
                if cover and cover.Parent then cover:Destroy();cover=nil end
            end
            -- An in-place reward remount owns its new cover and observer.
            if cover and not cover.Parent then return end
            task.wait(.03)
        end
        if cover and cover.Parent then cover:Destroy() end
    end)
end
