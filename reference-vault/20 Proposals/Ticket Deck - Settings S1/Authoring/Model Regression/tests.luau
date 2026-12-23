local requests, checks = 0, 0
local function eq(got,want,label)
    assert(got==want, label .. " actual=" .. tostring(got) .. " expected=" .. tostring(want))
    checks+=1
end
local function row(r,rap,locked,protected)
    return {rarity=r,[RAPKEY]=rap,locked=locked,protected=protected}
end
local function same(a,b,label)
    for k,v in pairs(a) do
        if type(v)=="table" then for n=1,8 do eq(v[n],b[k][n],label .. " rarity") end
        else eq(v,b[k],label .. "." .. k) end
    end
    for k in pairs(b) do eq(a[k]~=nil,true,label .. " field " .. k) end
end

local s=Settings.new()
eq(s:get("skipOwned"),false,"fresh unowned")
eq(s:get("skipAnimation"),false,"fresh skip disabled")
eq(s:get("saleConfirm"),true,"restore protected manual sales")
eq(s:get(AUTO),false,"fresh Auto-Sell off")
eq(s:get("autoSellMaxRap"),0,"fresh no RAP threshold")
eq(next(s:get("autoSellRarities")),nil,"no preselected rarities")
eq(s:set("skipAnimation",true),false,"unowned Skip blocked")
eq(s:set("skipAnimation",false),true,"unowned can leave off")
eq(s:set("skipOwned",true),false,"ordinary settings cannot grant entitlement")
eq(s:setSkipOwned("true"),false,"malformed grant blocked")
eq(s:setSkipOwned(true),true,"mock ownership bridge")
eq(s:get("skipAnimation"),false,"ownership grant does not turn Skip on silently")
eq(s:set("skipAnimation",true),true,"owned Skip can turn on")
eq(s:setSkipOwned(false),true,"mock entitlement disappears")
eq(s:get("skipAnimation"),false,"expired ownership forces Skip off")
eq(s:setSkipOwned(true),true,"mock grant again")
eq(s:get("skipAnimation"),false,"no automatic rearm")

local old=s:snapshot()
eq(table.isfrozen(old),true,"snapshot frozen")
eq(table.isfrozen(old.autoSellRarities),true,"nested filter frozen")
eq(s:set("rebirthConfirm",false),false,"Rebirth confirmation not a preference")
eq(s:set("saleConfirm",false),true,"manual Don't ask again updates session")
eq(s:get("saleConfirm"),false,"Settings sees opt-out")
eq(old.saleConfirm,true,"old snapshot not mutated")
eq(s:set("saleConfirm",1),false,"invalid boolean refused")
eq(s:get("saleConfirm"),false,"invalid boolean did not mutate")
eq(s:set("walletPosition","Docked"),true,"legacy wallet placement")
eq(s:set("walletPosition","Off"),false,"unknown wallet position refused")
eq(s:set(GFX,"Impossible"),false,"unknown graphics mode refused")
eq(s:set(GFX,"High"),true,"known graphics intensity accepted"); eq(s:set(GFX,"Custom"),true,"manual overrides can be labeled Custom")

eq(s:set(AUTO,true),false,"rule not armed without positive per-item maximum")
eq(s:set("autoSellMaxRap","00035"),true,"exact pasted RAP value")
eq(s:get("autoSellMaxRap"),35,"canonical mock threshold")
eq(s:set(AUTO,true),false,"rule not armed without rarity")
eq(s:set("autoSellRarities",{["1"]=true}),false,"string rarity key denied")
eq(s:set("autoSellRarities",{[1]="yes"}),false,"string marker denied")
eq(s:set("autoSellRarities",{[1]=false}),false,"only explicitly checked values accepted")
eq(s:set("autoSellRarities",{[9]=true}),false,"out-of-domain rarity denied")
local supplied={true,[5]=true}
eq(s:set("autoSellRarities",supplied),true,"configure explicit allowlist")
supplied[1],supplied[6]=nil,true
eq(s:get("autoSellRarities")[1],true,"copied explicit early rarity")
eq(s:get("autoSellRarities")[6],nil,"mutating caller can't append rarity")
eq(s:set(AUTO,true),true,"valid rule may arm")
local armedState=s:snapshot()
eq(s:set("autoSellRarities",{true,[5]=true}),true,"unchanged allowlist write is no-op")
eq(s:get(AUTO),true,"semantic no-op keeps rule")
eq(s:set("autoSellMaxRap",35),true,"unchanged RAP is no-op")
eq(s:get(AUTO),true,"threshold no-op leaves ON")
eq(s:shouldAutoSell(row(1,35,false,false)),true,"inclusive threshold")
eq(s:shouldAutoSell(row(5,0,false,false)),true,"explicit rare and zero-value eligible")
eq(s:shouldAutoSell(row(5,36,false,false)),false,"one RAP over safeguard")
eq(s:shouldAutoSell(row(2,1,false,false)),false,"RARITY and threshold not OR")
eq(s:shouldAutoSell(row(5,1,true,false)),false,"locked protected")
eq(s:shouldAutoSell(row(5,1,false,true)),false,"other protection")
eq(s:shouldAutoSell(row(5,1,nil,false)),false,"unknown lock state refuses")
eq(s:shouldAutoSell(row(5,1,false,nil)),false,"unknown protection refuses")
eq(s:shouldAutoSell(row(5,"35",false,false)),false,"malformed asset value")
eq(s:shouldAutoSell(row(1,math.huge,false,false)),false,"non-finite asset value")
same(s:snapshot(),armedState,"Auto-Sell predicate never mutates preferences")
local ok,_,changed=s:set("autoSellMaxRap",36)
eq(ok,true,"threshold edit accepted")
eq(changed.autoSellMaxRap,true,"threshold change exposed")
eq(changed[AUTO],true,"disarm emitted")
eq(s:get(AUTO),false,"valid threshold change disarms")
eq(s:shouldAutoSell(row(5,1,false,false)),false,"no proposed sale on changed rule")
eq(s:set(AUTO,true),true,"explicit re-arm")
eq(s:set("autoSellRarities",{[8]=true}),true,"fresh allowlist")
eq(s:get(AUTO),false,"valid allowlist replacement disarms")
eq(s:set(AUTO,true),true,"explicitly enable Unobtainable mock test")
eq(s:shouldAutoSell(row(8,1,false,true)),false,"protected Unobtainable cannot sell")
eq(s:shouldAutoSell(row(8,1,false,false)),true,"explicitly opted into unprotected rare")
local perCopy=row(8,36,false,false); perCopy.quantity=100
eq(s:shouldAutoSell(perCopy),true,"rule is per-copy, not combined stack")

local MAX=9007199254740991
for _,bad in ipairs({0/0,math.huge,-math.huge,-1,1.5,MAX+1,{},true,""," ","-1","12.0","1e4","+1","100,000","9007199254740992"}) do
    local prior=s:snapshot()
    eq(Settings.parseRap(bad),nil,"invalid digits/precision")
    eq(s:set("autoSellMaxRap",bad),false,"invalid threshold rejected")
    same(s:snapshot(),prior,"invalid writes safe")
end
eq(Settings.parseRap("000000"),0,"zero means no rule")
eq(Settings.parseRap("9007199254740991"),MAX,"MAX exact text")
eq(s:set("autoSellMaxRap",MAX),true,"MAX exact threshold")
eq(s:get(AUTO),false,"MAX change disarms")
eq(s:set(AUTO,true),true,"user explicitly granted broad threshold")
eq(s:shouldAutoSell(row(8,MAX,false,false)),true,"MAX exact item")
eq(s:shouldAutoSell(row(8,MAX+1,false,false)),false,"inexact RAP rejects")
eq(s:shouldAutoSell(row(8,-1,false,false)),false,"negative RAP rejects")
eq(s:shouldAutoSell(row(8,1.5,false,false)),false,"fractional RAP rejects")
eq(s:set("uiScale",89),false,"minimum protects accessibility")
eq(s:set("uiScale",116),false,"maximum protects accessibility")
eq(s:set("uiScale",88.5),false,"only whole percentages")
eq(s:set("uiScale",90),true,"minimum scale")
eq(s:set("uiScale",115),true,"maximum scale")
eq(s:set(TRANS,60),true,"maximum transparency")
eq(s:set(TRANS,61),false,"excess transparency blocked")
eq(s:set("masterVolume",0),true,"mute all")
eq(s:set(SFX,43),true,"partial effect level")
eq(s:set(RADIO,85),true,"separate radio")
eq(s:set("ambienceVolume",65),true,"separate ambience")
eq(s:set(SFX,101),false,"100 audio maximum")
eq(s:set("reducedMotion",true),true,"motion preference")
eq(s:set("skipAnimation",true),true,"owned Skip setting")
eq(s:set(TRADE,false),true,"incoming trades toggle tracked only")
eq(s:reset("Audio"),true,"category reset")
eq(s:get("masterVolume"),100,"audio restored")
eq(s:get(SFX),100,"UI-effects restored")
eq(s:get(RADIO),100,"radio restored")
eq(s:get("ambienceVolume"),100,"ambience restored")
eq(s:get("uiScale"),115,"interface unaffected")
eq(s:get("reducedMotion"),true,"accessibility unaffected")
eq(s:get(AUTO),true,"unrelated reset no riskier rule")
eq(s:reset("Interface"),true,"interface reset")
eq(s:get("uiScale"),100,"scale restore fallback")
eq(s:get("walletPosition"),"Top center","placement defaults")
eq(s:get(TRANS),20,"transparency returns to styling baseline")
eq(s:reset("General"),true,"general reset")
eq(s:get(AUTO),false,"reset cannot arm")
eq(s:get("saleConfirm"),true,"sale protection reenabled")
eq(s:get(TRADE),true,"incoming trades preference reset")
eq(s:get("skipAnimation"),false,"Skip preference resets off")
eq(s:get("skipOwned"),true,"owned pass preserved")
eq(s:get("autoSellMaxRap"),0,"threshold cleared")
eq(next(s:get("autoSellRarities")),nil,"allowlist cleared")
eq(s:reset("Performance"),true,"performance category")
eq(s:get(GFX),"Auto","graphics default")
eq(s:get("reducedMotion"),false,"motion default")
eq(s:reset("garbage"),false,"unrecognized category cannot reset")
eq(s:resetAll(),true,"Restore Defaults")
for k,v in pairs(Settings.defaults) do
    if type(v)=="table" then eq(next(s:get(k)),nil,"empty table default")
    else eq(s:get(k),v,k .. " default") end
end
eq(s:get("skipOwned"),true,"Restore Defaults does not remove entitlement")
local init=Settings.new({skipOwned=false,initial={[AUTO]=true,autoSellMaxRap=25,autoSellRarities={true},skipAnimation=true,uiScale=110}})
eq(init:get(AUTO),false,"never enable from seed")
eq(init:get("uiScale"),110,"known seed setting imported")
eq(init:get("skipAnimation"),false,"seed cannot bypass ownership")
eq(init:shouldAutoSell(row(1,10,false,false)),false,"seed cannot sell")
eq(s:get("uiScale"),100,"new session isolated")

-- All eight rarities, all 256 allowlists, threshold boundaries and each
-- protection combination. Independent pure rule oracle -- no GUI or wallet.
for mask=0,255 do
    local fresh=Settings.new()
    local eligible={}
    for rarity=1,8 do if bit32.band(mask,bit32.lshift(1,rarity-1))~=0 then eligible[rarity]=true end end
    eq(fresh:set("autoSellRarities",eligible),true,"author allowlist")
    for _,t in ipairs({0,1,500,MAX}) do
        eq(fresh:set("autoSellMaxRap",t),true,"valid exact threshold")
        eq(fresh:set(AUTO,true),t>0 and mask~=0,"arming oracle")
        for rarity=1,8 do
            for _,v in ipairs({0,t,math.min(t+1,MAX),MAX}) do
                for lock=0,1 do for protect=0,1 do
                    local actual=fresh:shouldAutoSell(row(rarity,v,lock==1,protect==1))
                    local expected=t>0 and bit32.band(mask,bit32.lshift(1,rarity-1))~=0 and v<=t and lock==0 and protect==0
                    eq(actual,expected,"conjunction")
                    requests+=1
                end end
            end
        end
    end
end
print("SETTINGS_S1_OK",checks,"assertions;",requests,"Auto-Sell rule probes; no gameplay mutation")
