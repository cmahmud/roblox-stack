local BatchRender=(function()
__VIEW__
end)()
local function refreshBatch(w,h)
    local visibleBatch=batch
    if not visibleBatch or not active("Reward") then return end
    local currentReceipt,currentVersion=receipt,visibleBatch.version
    sf:SetAttribute("CaseLayout","Batch receipt")
    local function changed()
        local groups=visibleBatch.groups
        local sold=visibleBatch.sold
        local payout=visibleBatch.payout
        sf:SetAttribute("MockBatchSold",sold)
        sf:SetAttribute("MockBatchGroups",#groups)
        sf:SetAttribute("MockPayout",payout)
        sf:SetAttribute("MockBatchSelected",batchSelection)
        event()
        refreshBatch(w,h)
    end
    local function sellBatch(group,confirmed,noAsk)
        local delta,units=Batch.sell(batch,currentReceipt,currentVersion,group)
        if units<=0 then return end
        if confirmed and noAsk then setSaleConfirmEnabled(false) end
        local paid=if group then "Sold 1  +"..compact(delta) else "Sold "..compact(units).."  +"..compact(delta)
        batchFeedback=paid
        sf:SetAttribute("MockDisposition",group and "Batch sold one" or "Batch sold all")
        soundMotion("sold",1,.43)
        changed()
    end
    BatchRender({panel=panel,batch=batch,pool=pool,selected=batchSelection,caseName=names[index],
        pref=pref,touch=UIS.TouchEnabled,instant=instant,reduced=reduced(),facetPaper=facetPaper,
        itemView=itemView,format=compact,canOpen=canBuyBatch() and (instant or not awaitingModel(index)),
        feedback=batchFeedback,confirm=batchOffer and batchOffer.action,noAsk=batchOffer and batchOffer.noAsk,
        onAction=function(action,group)
            if not active("Reward") or batch~=visibleBatch or receipt~=currentReceipt or batch.version~=currentVersion then return end
            if action=="close" then close();return end
            if batchOffer then
                local offer=batchOffer
                if action=="dontAsk" then
                    offer.noAsk=not offer.noAsk
                    changed()
                elseif action=="cancel" then
                    batchOffer=nil;changed()
                elseif action=="confirm" and offer.receipt==currentReceipt and offer.version==currentVersion and os.clock()>=offer.arm then
                    batchOffer=nil;sellBatch(offer.group,true,offer.noAsk)
                end
                return
            end
            if action=="select" and batch.groups[group] then
                batchSelection=group;changed()
            elseif action=="sell" or action=="sellAll" then
                if action=="sell" then
                    group=batchSelection
                    local entry=batch.groups[group]
                    if not entry or entry.sold>=entry.count then return end
                else group=nil end
                if batchKept or batch.sold>=quantity then return end
                if saleConfirmEnabled() then
                    batchOffer={action=action,group=group,receipt=currentReceipt,version=currentVersion,noAsk=false,arm=os.clock()+.22}
                    changed()
                else sellBatch(group,false,false) end
            elseif action=="equip" and not batchKept then
                if Batch.equip(batch,currentReceipt,currentVersion,batchSelection) then
                    local entry=batch.groups[batchSelection]
                    batchFeedback=(entry.equipped and "Equipped • " or "Unequipped • ")..pool[entry.id][1]
                    sf:SetAttribute("MockDisposition",entry.equipped and "Batch equipped preview" or "Batch unequipped preview")
                    soundMotion("kept",1.27,.32);changed()
                end
            elseif action=="keep" and not batchKept then
                if Batch.keep(batch,currentReceipt,currentVersion) then
                    batchKept=true
                    batchFeedback="Kept "..compact(quantity-batch.sold).." • mock only"
                    sf:SetAttribute("MockDisposition","Batch kept")
                    soundMotion("kept",1,.32);changed()
                end
            elseif action=="again" and canBuyBatch() and (instant or not awaitingModel(index)) then
                sf:SetAttribute("MockReopenFrom",receipt)
                if instant then
                    nextSample(true)
                    refreshBatch(w,h);event();instantCue()
                else state="Select";start() end
            end
        end},w,h)
end
