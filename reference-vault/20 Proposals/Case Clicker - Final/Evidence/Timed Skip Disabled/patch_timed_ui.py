from pathlib import Path
import hashlib, sys, xml.etree.ElementTree as ET

def apply_client(source):
    def patch(old,new):
        nonlocal source
        count=source.count(old)
        assert count==1,(count,old)
        source=source.replace(old,new,1)
    a=source.index("\tfunction NetRE.SkipPrice(")
    b=source.index("\tfunction NetRE.SkipDetails(",a)
    source=source[:a]+'''\tlocal function offers() return clientEntitlements.skipUnlock or {} end
\tlocal function permanentOwned()
\t\treturn offers().owned==true or (clientEntitlements.realPasses or {}).skip==true
\tend
\tlocal function canOffer(plan)
\t\treturn type(plan)=="table" and plan.enabled==true and plan.eligible==true and plan.ready==true and type(plan.priceId)=="number" and plan.priceId>0 and not permanentOwned()
\tend
\tlocal function remaining()
\t\tlocal plan=offers().timed
\t\tif not plan or plan.owned~=true or type(plan.expiresAt)~="number" then return 0 end
\t\tlocal ok,serverNow=pcall(function() return workspace:GetServerTimeNow() end)
\t\tlocal now=if ok and type(serverNow)=="number" then serverNow else os.time()
\t\treturn math.max(0,math.ceil(plan.expiresAt-now))
\tend
\tlocal function duration(seconds)
\t\tif seconds>=86400 then return ("%dd %02dh %02dm left"):format(math.floor(seconds/86400),math.floor(seconds/3600)%24,math.floor(seconds/60)%60) end
\t\treturn ("%02d:%02d:%02d left"):format(math.floor(seconds/3600),math.floor(seconds/60)%60,seconds%60)
\tend
\tlocal function waiting()
\t\tlocal u=offers()
\t\treturn u.waiting==true or (u.timed and u.timed.waiting==true)
\tend
\tfunction NetRE.SkipHasOffers()
\t\treturn canOffer(offers()) or canOffer(offers().timed)
\tend
\tfunction NetRE.WatchSkipStatus(label,fallback)
\t\tlocal function paint()
\t\t\tlocal left=remaining()
\t\t\tif permanentOwned() then label.Text="Permanently unlocked"
\t\t\telseif waiting() and left>0 then label.Text="Unlock pending · "..duration(left)
\t\t\telseif waiting() then label.Text="Waiting for Roblox to confirm"
\t\t\telseif left>0 then label.Text=(if offers().timed.eligible==true then "1-hour access · " else "Skip unavailable · ")..duration(left)
\t\t\telse label.Text=fallback end
\t\t\treturn left
\t\tend
\t\tif paint()>0 and not permanentOwned() then
\t\t\ttask.spawn(function()
\t\t\t\twhile label.Parent and label:IsDescendantOf(game) do task.wait(1);if not (label.Parent and label:IsDescendantOf(game)) or paint()<=0 then break end end
\t\t\tend)
\t\tend
\tend
''' + source[b:]
    patch('lim.MaxSize=Vector2.new(594,526);lim.Parent=host','lim.MaxSize=Vector2.new(594,mayBuy and 552 or 526);lim.Parent=host')
    patch('''local note=label(host,"Explanation","Skip removes the wait, not the case cost. Odds per draw stay the same.",14);note.Position=UDim2.fromOffset(13,35);note.Size=UDim2.new(1,-26,0,35);note.TextWrapped=true''','''local note=label(host,"Explanation",if mayBuy then "Skip removes the wait, not the case cost. A 1-hour unlock adds 60 minutes. Purchases extend time only; the clock runs offline." else "Skip removes the wait, not the case cost. Odds per draw stay the same.",14);note.Position=UDim2.fromOffset(13,35);note.Size=UDim2.new(1,-26,0,mayBuy and 51 or 35);note.TextWrapped=true
\t\tlocal y=if mayBuy then 87 else 71
\t\tlocal footer=if mayBuy then 106 else 80''')
    for old,new in [
        ('12,71);prevCase','12,y);prevCase'),('1,-48,0,71);nextCase','1,-48,0,y);nextCase'),('53,71);caseLabel','53,y);caseLabel'),
        ('13,104);data','13,y+33);data'),('12,140);list','12,y+69);list'),('1,-24,1,-225);list','1,-24,1,-(y+footer+74));list'),
        ('0,12,1,-80);previous','0,12,1,-footer);previous'),('1,-70,1,-80);following','1,-70,1,-footer);following'),('0,73,1,-80);status','0,73,1,-footer);status'),
    ]: patch(old,new)
    a=source.index('\t\tlocal buy=buttonAt(host,"Unlock"')
    b=source.index("\t\tlocal function fetch(",a)
    source=source[:a]+'''\t\tlocal buy=buttonAt(host,"Unlock","");buy.Position=UDim2.new(0,12,1,-42);buy.Size=UDim2.new(.5,-15,0,32);buy.Visible=mayBuy==true
\t\tlocal buyTime=buttonAt(host,"UnlockTimed","");buyTime.Position=UDim2.new(.5,3,1,-42);buyTime.Size=buy.Size;buyTime.Visible=mayBuy==true
\t\tlocal offerState=label(host,"OfferState","",12);offerState.Position=UDim2.new(0,12,1,-72);offerState.Size=UDim2.new(1,-24,0,26);offerState.TextXAlignment=Enum.TextXAlignment.Center;offerState.TextWrapped=true;offerState.Visible=mayBuy==true
\t\tlocal bottom=label(host,"Rounded","Odds shown are rounded and may not total exactly 100%.",12);bottom.Position=buy.Position;bottom.Size=UDim2.new(1,-24,0,32);bottom.TextXAlignment=Enum.TextXAlignment.Center;bottom.Visible=not mayBuy
\t\tlocal version,page,pageCount,token,busy,seenLuck=nil,1,1,0,false,nil
\t\tlocal prompted=false
\t\tlocal offerList={{key="permanent",button=buy},{key="timed",button=buyTime}}
\t\tlocal function alive() return current==gui and gui.Parent~=nil end
\t\tlocal function planFor(offer) return if offer.key=="timed" then offers().timed else offers() end
\t\tlocal function readyOffer(offer)
\t\t\tlocal plan=planFor(offer)
\t\t\treturn mayBuy and not busy and not waiting() and not prompted and version~=nil and canOffer(plan)
\t\t\t\tand plan.priceId==offer.quoteId and type(offer.price)=="number"
\t\tend
\t\tlocal function updateBuy()
\t\t\tlocal own=permanentOwned()
\t\t\tlocal left=remaining()
\t\t\tlocal pending=waiting() or prompted
\t\t\tif own then offerState.Text="Skip is already permanently unlocked."
\t\t\telseif pending and left>0 then offerState.Text="Unlock pending · "..duration(left)
\t\t\telseif pending then offerState.Text="Waiting for Roblox to confirm"
\t\t\telseif left>0 then offerState.Text=(if offers().timed.eligible==true then "1-hour access active · " else "Skip unavailable · ")..duration(left)
\t\t\telse offerState.Text="No active Skip unlock" end
\t\t\tfor _,offer in ipairs(offerList) do
\t\t\t\tlocal isTimed=offer.key=="timed"
\t\t\t\tlocal button=offer.button
\t\t\t\tlocal ok=readyOffer(offer)
\t\t\t\tbutton.Active=ok;button.Selectable=ok;button.Interactable=ok;button.AutoButtonColor=ok;button.BackgroundColor3=if ok then mint else pale
\t\t\t\tbutton.Text=if own then (if isTimed then "1 hour not needed" else "Permanent · owned")
\t\t\t\t\telseif pending then (if isTimed then "1 hour · pending" else "Permanent · pending")
\t\t\t\t\telseif canOffer(planFor(offer)) and offer.price then (if isTimed then (if left>0 then "Add 1 hour · " else "1 hour · ") else "Permanent · ")..tostring(offer.price).." R$"
\t\t\t\t\telseif canOffer(planFor(offer)) and offer.quoting then (if isTimed then "1 hour · checking…" else "Permanent · checking…")
\t\t\t\t\telse (if isTimed then "1 hour · unavailable" else "Permanent · unavailable")
\t\t\tend
\t\tend
\t\tlocal function refreshQuotes()
\t\t\tif not mayBuy then return end
\t\t\tfor _,offer in ipairs(offerList) do
\t\t\t\tlocal plan=planFor(offer)
\t\t\t\tlocal id=if canOffer(plan) then plan.priceId else nil
\t\t\t\tif id~=offer.quoteId then
\t\t\t\t\toffer.quoteId=id;offer.price=nil;offer.quoting=id~=nil
\t\t\t\t\toffer.quoteEpoch=(offer.quoteEpoch or 0)+1;local epoch=offer.quoteEpoch
\t\t\t\t\tif id then task.spawn(function()
\t\t\t\t\t\tlocal v=quote(id)
\t\t\t\t\t\tif alive() and offer.quoteEpoch==epoch then offer.quoting=false;offer.price=v;updateBuy() end
\t\t\t\t\tend) end
\t\t\t\tend
\t\t\tend
\t\tend
''' + source[b:]
    patch('''if type(luck)=="number" and seenLuck~=nil and seenLuck~=luck then fetch(caseId,1) else updateBuy() end''','''refreshQuotes()
\t\t\tif type(luck)=="number" and seenLuck~=nil and seenLuck~=luck then fetch(caseId,1) else updateBuy() end''')
    a=source.index("\t\tbuy.Activated:Connect(function()")
    b=source.index("\t\tfetch(caseId,1)\n\tend",a)
    source=source[:a]+'''\t\tfor _,offer in ipairs(offerList) do
\t\t\toffer.button.Activated:Connect(function()
\t\t\t\tif not alive() or not readyOffer(offer) then return end
\t\t\t\tlocal plan=planFor(offer)
\t\t\t\tlocal shownPrice,shownVersion,requestedId=offer.price,version,offer.quoteId
\t\t\t\tbusy=true;updateBuy()
\t\t\t\ttask.spawn(function()
\t\t\t\t\tlocal confirmed=quote(requestedId)
\t\t\t\t\tif not alive() then return end
\t\t\t\t\tif confirmed~=shownPrice or version~=shownVersion or planFor(offer)~=plan or not canOffer(plan) or waiting() then
\t\t\t\t\t\tbusy=false;offer.price=confirmed;fetch(caseId,page);status.Text="Offer changed. Review the current price and odds.";return
\t\t\t\t\tend
\t\t\t\t\tlocal rf=RemotesFolder:FindFirstChild("RequestSkipPurchase")
\t\t\t\t\tlocal ok,v=false,nil;if rf and rf:IsA("RemoteFunction") then ok,v=pcall(rf.InvokeServer,rf,shownVersion,offer.key) end
\t\t\t\t\tif not alive() then return end;busy=false
\t\t\t\t\tif ok and type(v)=="table" and v.ok then
\t\t\t\t\t\t-- A prompt is not a grant. Leave the odds open behind Roblox's dialog.
\t\t\t\t\t\tif planFor(offer)==plan then
\t\t\t\t\t\t\tprompted=true;task.delay(2,function() if alive() then prompted=false;updateBuy() end end)
\t\t\t\t\t\tend
\t\t\t\t\t\tupdateBuy();return
\t\t\t\t\tend
\t\t\t\t\tversion=nil;status.Text=if ok and type(v)=="table" and type(v.message)=="string" then v.message else "Purchase unavailable. No unlock verified.";updateBuy()
\t\t\t\tend)
\t\t\tend)
\t\tend
\t\trefreshQuotes()
\t\tif mayBuy and (offers().timed or waiting()) then
\t\t\ttask.spawn(function() while alive() do task.wait(1);if alive() then updateBuy() end end end)
\t\tend
''' + source[b:]
    patch('''label.Text=if status=="Owned" or status=="Admin perk" then status else "Details"
            NetRE.SkipPrice(label,unit)''','''label.Text=if status=="Owned" or status=="Admin perk" then status else "Options"''')
    patch('''if item.id=="skip" then isOnSale=type(unlock)=="table" and unlock.enabled==true and unlock.ready==true and unlock.eligible==true and not isOwned end''','''if item.id=="skip" then isOnSale=NetRE.SkipHasOffers() and not isOwned end''')
    patch('''(offer and "Instantly reveal case rewards" or (w>=625 and "Instantly reveal case rewards · Not available yet" or "Not available yet"))''','''(offer and "Instantly reveal case rewards" or (w>=625 and "Instantly reveal case rewards · See options" or "See options"))''')
    patch('''text(p,"Summary","A permanent unlock for instant, back-to-back case openings.",xx+d+7,yy+37,ww-d-7,41,15,muted,body,L,true)
            local own,temp,available=passStatus(item)
            local st=own and "Owned" or temp and "Admin perk" or available and "Available" or "Unavailable"
            local q=text(p,"UnlockState",st,xx,yy+d+2,ww,24,16,ink,bold)
            if available then NetRE.SkipPrice(q," Robux") end''','''text(p,"Summary","Instant case reveals. Unlock permanently or add 60 minutes at a time. Time runs offline.",xx+d+7,yy+34,ww-d-7,45,15,muted,body,L,true)
            local own,temp,available=passStatus(item)
            local st=own and "Permanently unlocked" or temp and "Admin perk" or available and "See current unlock options" or "Unlocks not available yet"
            local q=text(p,"UnlockState",st,xx,yy+math.max(d,80)+2,ww,24,16,ink,bold)
            NetRE.WatchSkipStatus(q,st)''')
    patch('''local controlsY=yy+d+34;local backW=math.floor(ww*.275)''','''local controlsY=yy+math.max(d,80)+34;local backW=math.floor(ww*.275)''')
    patch('''action(p,"SkipUnlockDetails",available and "Odds & purchase details" or "View case odds",xx+backW+5,controlsY,ww-backW-5,view.hit,mint,function()
                NetRE.SkipDetails(p,1,1,available)''','''action(p,"SkipUnlockDetails",available and "Case odds & unlock options" or "Case odds & options",xx+backW+5,controlsY,ww-backW-5,view.hit,mint,function()
                NetRE.SkipDetails(p,1,1,true)''')
    return source

if __name__=="__main__":
    root=Path("~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final")
    place=root/"Studio Test Build/Classic Case RNG - Skip Unlock DISABLED.rbxlx"
    raw=place.read_bytes()
    assert hashlib.sha256(raw).hexdigest()=="26b3b5b72be905e45110251ac0be7efc89ba9c3c384e10b045ee613a2e2a77ad"
    xml=ET.fromstring(raw)
    result=[]
    for item in xml.iter("Item"):
        if item.get("class")!="LocalScript":continue
        props=item.find("Properties")
        if props.findtext("string[@name='Name']")=="TicketDeckV4":
            result.append(props.find("ProtectedString[@name='Source']").text)
    assert len(result)==1
    src=result[0]
    assert hashlib.sha256(src.encode()).hexdigest()=="b1a8841b74fb7269215cfe1bdde59aace626851597c49a88af895cf95ec90308"
    out=apply_client(src)
    dst=Path(__file__).parent/"TicketDeckV4.luau"
    dst.write_text(out)
    print(hashlib.sha256(out.encode()).hexdigest(), dst)
