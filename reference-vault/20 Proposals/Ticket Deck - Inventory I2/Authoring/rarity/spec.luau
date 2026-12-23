local controller=RarityBackdrop.new(function()return reduced end)
local pool={}
for id=1,72 do
    local face=Instance.new("Frame")
    local tile=controller:mount(face,(id-1)%8+1,id)
    assert(not tile.foil.Visible and not tickFn)
    assert(tile.paper.ClassName==(mode=="fallback" and "Frame" or "ImageLabel"))
    pool[id]=tile
end
assert(plateCount==(mode=="fallback" and 0 or 2))
if mode~="fallback" then
    local function intensity(p,x,y)
        return buffer.readu8(p,4*(math.floor(y*144)*144+math.floor(x*144))+3)
    end
    local light,dark=plateAt[1],plateAt[2]
    assert(intensity(light,.11,.74)>intensity(light,.40,.9))
    assert(intensity(light,.94,.92)>intensity(light,.40,.9))
    assert(intensity(light,.59,.31)>intensity(light,.56,.9))
    assert(intensity(dark,.15,.06)>intensity(dark,.82,.06))
end
for i=1,45 do pool[i]:setVisible(true) end
assert(connects==1 and tickFn)
local prevWrites=writes
local frozen=pool[46].phase
local initial=pool[15].phase
local made=creates
local unique,cycles={},{}
local offset,moved={},{}
for i=1,8 do offset[i]=pool[i].gradient.Offset;cycles[i]=0;unique[i]=false end
local samples=0
local maxMotes=0
for frame=1,60*22 do
    local changed=false
    step(1,1/60)
    local moteCount=0
    for i=1,8 do
        local tile=pool[i]
        local x=tile.gradient.Offset.X
        if tile.gradient.Offset~=offset[i] then
            changed=true
            if x<offset[i].X then cycles[i]+=1 end
            offset[i]=tile.gradient.Offset
            moved[i]=true
        end
        if tile.dots then
            for _,d in ipairs(tile.dots) do
                if d.Visible then
                    unique[i]=true
                    moteCount+=1
                    assert(d.Position.X.Scale>.07 and d.Position.X.Scale<.94)
                    assert(d.Position.Y.Scale>.22 and d.Position.Y.Scale<.75)
                end
            end
        end
    end
    if changed then samples+=1 end
    maxMotes=math.max(maxMotes,moteCount)
end
for i=1,8 do
    assert(moved[i] and cycles[i]>=2,"missing cycle "..i)
    assert(unique[i]==(i>=5),"motes not tiered")
end
assert(samples<=24*22 and samples>=19*22)
assert(pool[46].phase==frozen)
assert(pool[15].phase~=initial)
assert(creates==made,"allocating display objects after mount")
local rate=(writes-prevWrites)/22
reduced=true
step(5,1/60)
for i=1,45 do
    local tile=pool[i]
    assert(not tile.foil.Visible)
    if tile.aura then assert(not tile.aura.Visible) end
    if tile.dots then for _,d in ipairs(tile.dots) do assert(not d.Visible) end end
end
local stat=writes
step(300,1/60)
assert(stat==writes,"visual writes while reduced")
pool[1]:bind(8,88)
pool[1]:hover(true);pool[1]:hover(false)
assert(pool[1].face.BackgroundColor3==RarityBackdrop.Colors[8] and not pool[1].foil.Visible)
reduced=false;step(5,1/60);assert(pool[1].foil.Visible)
for i=1,45 do pool[i]:setVisible(false) end
assert(not tickFn and disconnects==1)
local asleep=writes
step(240,1/60)
assert(asleep==writes)
for i=1,72 do
    local tile=pool[i]
    for tier=1,8 do tile:bind(tier,i*100+tier) end
    tile:setVisible(i<=36)
end
step(15,1/60)
local made2=creates
for i=1,72 do
    local tile=pool[i]
    for tier=1,7 do
        tile:bind(tier,1200+i*100+tier)
        if tier<5 then
            assert(not tile.aura.Visible and not tile.dots[1].Visible and not tile.dots[2].Visible)
        end
    end
end
assert(plateCount==(mode=="fallback" and 0 or 2))
assert(creates==made2, "allocations during post-warmup cross-tier rebinding")
pool[2]:destroy();pool[2]:destroy()
controller:clear()
assert(not next(controller.tiles) and not next(controller.active) and not tickFn and connects==disconnects)
if mode=="control" then assert(tickFn,"negative control: idle clock should not remain subscribed") end
print("tiles",#pool,"seconds",22,"passes",table.concat(cycles,","),"active",45,"samples",samples,"writesPerSecond",math.round(rate),"maxMotesPer8",maxMotes,"plateCount",plateCount,"invisibleWrites",0,"reducedWrites",0,"perFrameInstances",0,"balance",connects-disconnects)
