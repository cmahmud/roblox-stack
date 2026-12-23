local m=ShopModel
local n=0
local function check(expr,label)
    n+=1
    assert(expr,label)
end
local function status(r,ok,expected)
    check(type(r)=="table" and table.isfrozen(r),"frozen reply")
    check(r.ok==ok and r.status==expected,expected.." status got "..tostring(r.status))
    check(type(r.message)=="string" and #r.message>0,"message")
    return r
end
local expected={
    {"skip",1499,1999}, {"unobtainables",499,800}, {"vip",499,800},
    {"double",249,400}, {"radio",249,400}, {"tag",249,400},
    {"luck15",15,nil,900}, {"luck30",25,nil,1800},
    {"bux19",19,nil,nil,1000}, {"bux49",49,nil,nil,3000}, {"bux99",99,nil,nil,7000},
    {"bux249",249,nil,nil,20000}, {"bux499",499,nil,nil,50000},
}
check(table.isfrozen(m) and table.isfrozen(m.byId),"catalog seal")
check(table.concat(m.tabs,"|")=="Gamepasses|Boosts|Case-Bux|Redeem Codes","tab names")
check(#m.passes==6 and #m.boosts==2 and #m.packs==5,"catalog length")
local count=0
for i,g in ipairs({m.passes,m.boosts,m.packs}) do
    check(table.isfrozen(g),"group sealed")
    for _,p in ipairs(g) do
        count+=1
        local e=expected[count]
        check(table.isfrozen(p) and p==m.byId[p.id],"sealed entry")
        check(p.id==e[1] and p.price==e[2] and p.regular==e[3] and p.seconds==e[4] and p.amount==e[5],"catalog mismatch "..p.id)
        check(p.section==m.tabs[i] and p.kind==({"pass","boost","pack"})[i],"section")
        check(#p.name>0 and #p.description>0,"copy")
        check(p.requires==(p.id=="tag" and "vip" or nil),"requires")
    end
end
check(count==13,"all mock products")
local s=m.new()
local other=m.new()
check(s.tag.text=="VIP" and s.tag.color=="FFCC63" and s.tag.chroma==false and table.isfrozen(s.tag),"default tag")
check(not s:owns("vip") and not s:owns("skip"),"no grants")
local function act(model,id,at)
    local p=status(model:preview(id,at),true,"preview")
    check(p.product==m.byId[id] and p.id==id,"preview product")
    return status(model:confirm(p,at),true,"done")
end
-- Guest preview is local; neither buying a tag nor applying one is possible before VIP.
status(s:preview("tag",1),false,"requires_vip")
local preview=status(s:previewTag("  DUSK   4  ","#aB13d7",true),true,"preview")
check(preview.text=="DUSK 4" and preview.color=="AB13D7" and preview.chroma,"tag normalize")
status(s:applyTag("DUSK","FFCC63",true),false,"requires_vip")
check(s.tag.text=="VIP" and s.pending==nil,"guest cannot persist")
local invite=status(s:preview("vip",0),true,"preview")
check(not s:owns("vip"),"preview nonmutating")
status(s:cancel(invite),true,"cancelled")
status(s:confirm(invite,1),false,"stale")
status(s:confirm(nil,1),false,"stale")
local old=s:preview("vip",2)
local new=s:preview("skip",3)
status(s:confirm(old,4),false,"stale")
status(s:confirm(table.clone(new),4),false,"stale")
status(other:confirm(new,4),false,"stale")
status(s:cancel(old),false,"stale")
status(s:confirm(new,4),true,"done")
check(not s:owns("vip") and s:owns("skip") and not other:owns("skip"),"identity, state isolation")
status(s:confirm(new,4),false,"stale")
status(s:preview("skip",5),false,"owned")
local previous=s:preview("radio",6)
status(s:preview("unknown",6),false,"unknown")
status(s:confirm(previous,6),false,"stale")
status(s:preview(nil,7),false,"unknown")
act(s,"vip",10)
status(s:applyTag("DUSK","FFCC63",true),false,"requires_tag")
act(s,"tag",10)
local applied=status(s:applyTag("  Last  Light  ","ff9966",true),true,"saved")
check(s.tag.text=="Last Light" and applied.color=="FF9966" and s.tag.chroma,"local VIP appearance")
local snapshot=s.tag
for _,t in ipairs({""," ","[VIP]","<font>","X\nY","red&blue","😶",string.rep("A",13),string.rep("X",8192)}) do
    status(s:applyTag(t,"112233",false),false,"invalid_tag")
    check(snapshot==s.tag,"bad tag retained earlier")
end
for _,h in ipairs({"11223","1133557","#1122GG"," #112233","1122.3","##112233",""}) do
    status(s:applyTag("VALID",h,false),false,"invalid_color")
end
status(s:applyTag("A_B-12345678","#123abc",false),true,"saved")
check(not s.tag.chroma and s.tag.color=="123ABC","solid style")
act(s,"double",22);act(s,"radio",22);act(s,"unobtainables",22)
for _,p in ipairs(m.passes) do
    check(s:owns(p.id) and not other:owns(p.id),"pass owned for current session only")
    status(s:preview(p.id,22),false,"owned")
end
for _,p in ipairs(m.packs) do
    act(s,p.id,22);act(s,p.id,22)
    check(not s:owns(p.id) and s.balance==nil and s.CaseBux==nil and s.wallet==nil,"no pack credit or permanent pass")
end
check(s:remaining(100)==0,"no active boost")
local boost=s:preview("luck15",100.25)
check(boost.remaining==0 and boost.projected==900 and s:remaining(100.25)==0,"initial forecast")
status(s:confirm(boost,105.75),true,"done")
check(s.expiresAt==1005.75 and s:remaining(106.25)==900 and s:remaining(106.75)==899,"fraction and ceiling")
local extended=s:preview("luck30",125.75)
check(extended.remaining==880 and extended.projected==2680,"extends preview")
local ext=status(s:confirm(extended,151.75),true,"done")
check(ext.remaining==2654 and s.expiresAt==2805.75,"extend at commit not quote")
status(s:confirm(extended,152),false,"stale")
check(s:remaining(2805.749)==1 and s:remaining(2805.75)==0 and s:remaining(3005)==0,"expiry boundary")
local quoted=s:preview("luck15",3005)
status(s:cancel(quoted),true,"cancelled")
check(s:remaining(3006)==0,"cancel boost")
act(s,"luck30",3020)
check(s:remaining(3020)==1800,"start expired boost")
check(s.luck==nil and s.multiplier==nil and other:remaining(3020)==0,"no actual effect or cross-session state")
for _,f in ipairs({{0,"00:00"},{59,"00:59"},{59.01,"01:00"},{3600,"1:00:00"},{3659.2,"1:01:00"},{5400,"1:30:00"},{86410,"24:00:10"}}) do
    check(m.clock(f[1])==f[2],"duration "..f[2])
end
for _,bad in ipairs({-10,math.huge,-math.huge,0/0,false,"500"}) do
    status(s:preview("luck15",bad),false,"invalid_time")
    local b=s:preview("luck15",3021)
    status(s:confirm(b,bad),false,"invalid_time")
    status(s:confirm(b,3021),false,"stale")
end
-- Long mixed burst includes pauses, invalid previews and repeated presses.
local t,expiry=5000,0
local fixture=m.new()
for i=1,1024 do
    t+=(i%13==0 and 40000 or (i%7)*.125)
    local id=i%2==0 and "luck15" or "luck30"
    local r=fixture:preview(id,t)
    local left=math.ceil(math.max(0,expiry-t))
    check(r.projected==left+(i%2==0 and 900 or 1800),"burst prediction")
    if i%11==0 then
        fixture:cancel(r)
    elseif i%3==0 then
        fixture:preview("bad",t)
    else
        local before=fixture.expiresAt
        t+=.0625
        local result=fixture:confirm(r,t)
        expiry=math.max(expiry,t)+(i%2==0 and 900 or 1800)
        check(result.ok and expiry>before and fixture.expiresAt==expiry,"extend not multiply")
    end
    check(not fixture:confirm(r,t).ok and fixture:remaining(t)==math.ceil(math.max(0,expiry-t)),"burst replay")
end
status(s:checkCode(" "),false,"empty")
status(s:redeem("NotReal"),false,"invalid")
status(s:redeem(nil),false,"invalid")
status(s:redeem(string.rep(" ",100).."PIER"),false,"invalid")
local untouched=s.expiresAt
for input,reward in pairs({[" pIeR "]="Pier Pennant",[" BLOOM\n"]="Blossom Trail"}) do
    local sample=status(s:checkCode(input),true,"valid")
    status(s:checkCode(input),true,"valid")
    check(sample.reward==reward,"reward preview")
    local claimed=status(s:redeem(input),true,"redeemed")
    check(claimed.reward==reward and s.expiresAt==untouched,"no real benefit")
    status(s:redeem(input:lower()),false,"used")
    status(other:checkCode(input),true,"valid")
end
check(s.balance==nil and s.inventory==nil and s.luck==nil,"no real systems")
print("PASS Shop S1: "..n.." checks; 13 products; 1024 mixed extension/replay events.")
