local function get(n)
    local o=panel:FindFirstChild(n,true)
    expect(o,n.." missing while "..state)
    return o
end
local function click(n)
    local o=get(n)
    expect(o.Active and o.Activated.fn,n.." disabled")
    o.Activated.fn()
end
local function configure(n,case,mode,accel)
    state="Select";instant=mode=="skip";index=case
    upgrade.model.levels.multi=n
    upgrade.model.levels.speed=accel
    balance=n*costs[index]
    reduce=mode=="reduced"
    root.AbsoluteSize.X,root.AbsoluteSize.Y=390,792
    UIS.TouchEnabled=true
    deck.Position.Y.Offset=710
    rebuild()
end
local function rotate()
    root.AbsoluteSize.X,root.AbsoluteSize.Y=844,338
    deck.Position.Y.Offset=256
    rebuild()
end
local function checkAward(n,uid)
    eq(state,"Reward")
    eq(sf.MockQuantity,n)
    eq(sf.MockOpeningCost,costs[index]*n)
    eq(sf.MockUnitValue,pool[uid][3])
    eq(sf.MockValue,pool[uid][3]*n)
    eq(ticket[winner],uid)
    eq(receipt,rolls)
    eq(sf.CaseReceipt,receipt)
    local hero=get("Preview19")
    expect(hero.Visible,"hero visible")
    eq(hero:FindFirstChild("SampleAccessory",true).fixtureItem,uid,"hero model")
end
local natural,quiet,skipped,cancelled,frames=0,0,0,0,0
for _,rate in ipairs({15,24,30,60,144}) do
    for case=1,7 do
        for _,n in ipairs({1,100,1000000,1000000000000}) do
            for _,mode in ipairs({"normal","reduced","skip","cancel"}) do
                local speed=(rate+case+n)%4
                configure(n,case,mode,speed)
                local cueCount=sounds.seat or 0
                local instantCount=sounds.instant or 0
                local oldRolls=rolls
                draw=(rate+case+n)%100+1
                local which=1
                local where=draw
                while where>odds[case][which] do where-=odds[case][which];which+=1 end
                click("PreviewOpen")
                eq(rolls,oldRolls+1)
                if oldTick then oldTick(.5);eq(rolls,oldRolls+1) end
                if mode=="cancel" then
                    eq(state,"Opening")
                    tickCallback(.31)
                    local controller=animation
                    halt()
                    expect(not controller:IsActive())
                    eq(tickCallback,nil)
                    state="Select";rebuild()
                    oldTick(4)
                    eq(state,"Select")
                    eq(rolls,oldRolls+1)
                    eq(sf.MockPayout,0)
                    cancelled+=1
                    continue
                elseif mode=="skip" then
                    eq(tickCallback,nil)
                    eq(animation,nil)
                    eq(sf.CaseCompletion,"instant")
                    eq(sounds.instant,instantCount+1)
                    eq(panel:FindFirstChild("TicketRibbon"),nil)
                    skipped+=1
                else
                    local controller=animation
                    eq(state,"Opening")
                    local f,previous,elapsed=nil,0,0
                    local speedFactor=mode=="reduced" and 1 or 2.8/(2.8-speed*.1)
                    local duration=OpeningMotion.Duration(case,mode=="reduced")/speedFactor
                    local swapped=false
                    while tickCallback do
                        tickCallback(1/rate)
                        elapsed+=1/rate
                        frames+=1
                        expect(elapsed<4,"completion")
                        f=controller:LastFrame()
                        expect(f.reel>=previous and f.reel<=1,"monotone ribbon")
                        previous=f.reel
                        if not swapped and elapsed>=duration*.5 and tickCallback then
                            rotate()
                            swapped=true
                            eq(animation,controller)
                            eq(rolls,oldRolls+1,"no reflow draw")
                        end
                    end
                    expect(swapped)
                    eq(f.reel,1);eq(f.phase,"done")
                    expect(math.abs(duration-elapsed)<=1/rate+1e-6,"bounded by one tick")
                    eq(sf.CaseCompletion,"natural")
                    if mode=="normal" then natural+=1;eq(sounds.seat,cueCount+1)
                    else quiet+=1;eq(sounds.seat or 0,cueCount) end
                end
                checkAward(n,which)
                click("Quicksell")
                eq(state,"Sold")
                eq(sf.MockPayout,pool[which][3]*n)
                eq(get("SoldLabel").Text,"SOLD")
                expect(get("OpenAgain").Active)
                expect(not get("Quicksell").Active)
                if oldTick then oldTick(3) end
                eq(state,"Sold")
                eq(rolls,oldRolls+1)
            end
        end
    end
end
eq(natural,140);eq(quiet,140);eq(skipped,140);eq(cancelled,140);eq(rolls,560)
eq(sounds.sold,420)
print("PASS: checks="..checks.." simulated frames="..frames.." normal="..natural.." reduced="..quiet.." skipped="..skipped.." cancelled="..cancelled.." plays="..rolls.." sell cues="..sounds.sold)

