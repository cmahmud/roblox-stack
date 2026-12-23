
local function get(n)
    local o=panel:FindFirstChild(n,true)
    expect(o~=nil,n.." missing while "..state)
    return o
end
local function click(n)
    local o=get(n)
    expect(o.Active and o.Activated.fn,n.." disabled")
    o.Activated.fn()
end
local function reward()
    eq(state,"Reward")
    eq(sf.CaseState,state)
    eq(sf.CaseReceipt,receipt)
    eq(sf.MockPayout,0)
    eq(sf.MockValue,pool[itemIndex][3]*quantity)
    eq(sf.MockQuantity,quantity)
    eq(sf.MockUnitValue,pool[itemIndex][3])
    eq(sf.MockOutcome,pool[itemIndex][1])
    eq(ticket[winner],itemIndex)
    eq(rolls,legacy and 0 or receipt,"one roll per accepted opening")
    if not legacy then eq(sf.MockOpeningCost,costs[index]*quantity) end
    expect(not panel:FindFirstChild("SoldStamp"))
    local name=get("ItemName")
    expect(string.find(name.Text,pool[itemIndex][1],1,true)~=nil,"name")
    local totalText=get("Amount").Text
    if not legacy then
        expect(string.find(totalText,compact(sf.MockUnitValue),1,true)~=nil,"unit RAP "..totalText)
        expect(string.find(totalText,compact(sf.MockValue),1,true)~=nil,"stack RAP "..totalText)
    end
    if instant then eq(get("SampleAccessory").fixtureItem,itemIndex) end
end
local function finish()
    if not instant then
        eq(state,"Opening")
        local a=animation
        eq(a.tier,index)
        a.callbacks.frame({phase="Wind-up",reelFrame=0,settle=0})
        a.callbacks.frame({phase="Roll",reelFrame=.55,settle=.10})
        a.callbacks.frame({phase="Reward",reelFrame=1,settle=1})
        a.callbacks.complete("done")
        a.callbacks.complete("stale")
        eq(sf.CaseCompletion,"done","retired completion")
    else
        eq(state,"Reward")
        eq(sf.CaseCompletion,"instant")
    end
    reward()
end
local function selectRowForTest(n,tier,speed)
    index=tier
    upgrade.model.levels.multi=n-(legacy and 1 or 0)
    instant=speed
    state="Select"
    balance=costs[tier]*n
    rebuild()
end
local function begin(n,tier,speed)
    selectRowForTest(n,tier,speed)
    local open=get("PreviewOpen")
    expect(open.Active)
    local before=receipt
    if not legacy then
        eq(sf.MockNextCost,balance)
        eq(sf.MockCanAfford,true)
        balance-=1
        open.Activated.fn()
        eq(receipt,before,"stale quote guard")
        syncDecision()
        eq(sf.MockCanAfford,false,"affordable guard")
        expect(not open.Active)
        start()
        eq(receipt,before,"insufficient: start guard")
        eq(rolls,before,"no draw on insufficient")
        balance+=1
        syncDecision()
        expect(open.Active)
    end
    local old=started
    click("PreviewOpen")
    eq(started,old+(instant and 0 or 1))
    eq(receipt,before+1)
    finish()
end
local function sold()
    eq(sf.MockPayout,pool[itemIndex][3]*quantity,"stack payout")
    eq(state,"Sold")
    eq(sf.CaseState,"Sold")
    eq(get("SoldLabel").Text,"SOLD")
    expect(string.find(get("Payout").Text,compact(sf.MockPayout),1,true)~=nil)
    expect(get("OpenAgain").Active)
    for _,name in ipairs({"Quicksell","Equip","Keep"}) do
        expect(not get(name).Active)
        expect(not get(name).Activated.fn)
    end
end
local count,cycles,minW,minH,smallestHeading=0,0,1e6,1e6,1e6
local function boundsCheck()
    eq(state,"Reward")
    local row=get("Result")
    local x0=0
    for _,n in ipairs({"OpenAgain","Quicksell","Equip","Keep"}) do
        local btn=get(n)
        minW=math.min(minW,btn.w)
        minH=math.min(minH,btn.h)
        expect(btn.w>=48 and btn.h>=48,"48 pixels for "..n.." "..btn.w.."x"..btn.h)
        expect(x0<=btn.x and btn.x+btn.w<=row.w,"no overlapping or cropped buttons")
        x0=btn.x+btn.w
    end
    expect(panel.y+row.y+row.h<=root.AbsoluteSize.Y,"crop Y")
    expect(panel.x+row.x+row.w<=root.AbsoluteSize.X,"crop X")
    local title=get("OpeningTitle")
    for _,n in ipairs({"ItemName","Amount","Unboxed"}) do
        local line=get(n)
        expect(line.y>=0 and line.y+line.h<=title.h,"title line in bounds")
        smallestHeading=math.min(smallestHeading,line.h)
    end
    expect(title.y+title.h<row.y,"preview height")
    expect(get("CloseCases").y+48<=row.y,"close above footer")
    count+=1
end
local devices={{1280,720},{1920,1080},{2560,1440},{3840,2160},{3440,1440},{1024,768,true},{768,1024,true},{320,568,true},{568,320,true},{375,667,true},{667,375,true},{390,844,true},{844,390,true},{430,932,true},{932,430,true},{280,653,true},{653,280,true}}
for i,d in ipairs(devices) do
    root.AbsoluteSize.X=d[1]
    root.AbsoluteSize.Y=d[2]-52
    deck.Position.Y.Offset=root.AbsoluteSize.Y-82
    UIS.TouchEnabled=d[3] or false
    for _,scaleValue in ipairs({90,100,115}) do
        pref=scaleValue
        for _,skipMode in ipairs({true,false}) do
            for _,n in ipairs({1,2,100,1000,1000000,1000000000000}) do
                draw=(i*7+n*13+pref)%100+1
                begin(n,(i+pref+n)%7+1,skipMode)
                boundsCheck()
                local price=balance
                local stale=get("Quicksell").Activated.fn
                local repeatOld=get("OpenAgain").Activated.fn
                local r0,v0=receipt,resultVersion
                award("Quicksold",r0-1,v0,quote())
                award("Quicksold",r0,v0-1,quote())
                award("Quicksold",r0,v0,quote()+1)
                eq(state,"Reward","reject stale receipts")
                if not legacy then
                    balance-=1
                    repeatOld()
                    eq(receipt,r0,"guard full cost on repeat")
                    eq(rolls,r0)
                    balance+=1
                end
                click("Quicksell")
                sold()
                local triggered=sounds.sold
                stale();repeatOld()
                eq(receipt,r0)
                eq(sounds.sold,triggered,"reject duplicate sell")
                rebuild()
                sold()
                draw=101-draw
                click("OpenAgain")
                eq(receipt,r0+1)
                finish()
                stale()
                eq(state,"Reward","old sell stale")
                if skipMode then
                    eq(panel:FindFirstChild("ModelBench"),nil)
                    local heading=get("OpeningTitle")
                    local button1=get("OpenAgain")
                    draw=1
                    click("OpenAgain")
                    reward()
                    eq(receipt,r0+2)
                    eq(get("OpeningTitle"),heading,"mounted title")
                    eq(get("OpenAgain"),button1,"mounted controls")
                end
                if i%2==1 then click("Keep");eq(state,"Kept") else click("Equip");eq(state,"Equipped") end
                eq(sf.MockPayout,0)
                flush()
                eq(state,"Select")
                eq(balance,price,"mock-only")
                cycles+=1
            end
        end
    end
end
confirms=true
begin(100,2,true)
click("Quicksell")
eq(state,"Confirm")
click("DontAskAgain")
local staleConfirmation=get("ConfirmSale").Activated.fn
staleConfirmation()
eq(state,"Confirm","arming delay")
click("CancelSale")
flush()
eq(confirms,true,"cancel preserves preferences")
click("Quicksell")
click("DontAskAgain")
flush()
click("ConfirmSale")
sold()
eq(confirms,false,"confirmed opt-out")
click("OpenAgain")
reward()
staleConfirmation()
eq(state,"Reward")
for j=1,200 do
    local prev=receipt
    click("Quicksell")
    sold()
    draw=j%100+1
    click("OpenAgain")
    eq(receipt,prev+1)
    reward()
end
eq(started,count/2*2,"only normal openings animate")
eq(rolls,legacy and 0 or receipt,"all receipts")
eq(tix,36)
print("PASS: checks="..checks.." layouts="..count.." cycles="..cycles.." rapid=200 receipts="..receipt.." RNG="..rolls.." normal="..started.." sales="..sounds.sold.." minButtons="..minW.."x"..minH.." minTitleLineH="..smallestHeading)

