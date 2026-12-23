-- Ticket Deck Shop S1 · manual vector fallback, not GPT Image.
-- Self-contained Roblox GUI. No asset IDs, image loaders, services, motion loops or input handlers.
local ShopArt = {}

local INK = "20374A"
local BRASS = "A66232"
local GOLD = "F4BB52"
local CREAM = "FFE3A3"
local PAPER = "FFF8DB"
local BLUE = "1D7FD0"
local SKY = "8FEAFF"
local ICE = "D5F5FF"
local TEAL = "13736E"
local GREEN = "49B86A"
local MINT = "C0F987"
local PURPLE = "70498D"
local LILAC = "C4A0E5"
local BERRY = "823F61"
local CORAL = "E6847D"

-- All coordinates have a 100-unit design box. Shapes sit above their own
-- mounts only. Keep mounting hosts square (ShopView already does).
local function canvas(host,key,baseZ)
    local root=Instance.new("Frame")
    root.Name="CollectorArt_"..key
    root.Size=UDim2.fromScale(1,1)
    root.BackgroundTransparency=1
    root.BorderSizePixel=0
    root.Active=false
    root.Selectable=false
    root.ZIndex=baseZ
    root.Parent=host
    local level=baseZ
    local function shape(x,y,w,h,fill,r,angle,alpha)
        level+=1
        local f=Instance.new("Frame")
        f.Name="Plate"
        f.AnchorPoint=Vector2.new(.5,.5)
        f.Position=UDim2.fromScale(x/100,y/100)
        f.Size=UDim2.fromScale(w/100,h/100)
        f.Rotation=angle or 0
        f.ZIndex=level
        f.Active=false
        f.Selectable=false
        f.BorderSizePixel=0
        f.BackgroundColor3=Color3.fromHex(fill)
        f.BackgroundTransparency=alpha or 0
        if r and r>0 then
            local corner=Instance.new("UICorner")
            corner.CornerRadius=UDim.new(math.min(.5,r/math.min(w,h)),0)
            corner.Parent=f
        end
        f.Parent=root
        return f
    end
    local a={}
    a.root=root
    a.rect=shape
    a.dot=function(x,y,d,fill,alpha)
        return shape(x,y,d,d,fill,d/2,0,alpha)
    end
    a.line=function(x1,y1,x2,y2,w,col,alpha)
        local dx,dy=x2-x1,y2-y1
        local dist=math.sqrt(dx*dx+dy*dy)
        return shape((x1+x2)/2,(y1+y2)/2,dist+w,w,col,w/2,math.deg(math.atan2(dy,dx)),alpha)
    end
    a.spark=function(x,y,d,col)
        shape(x,y,d,d,col,1,45)
        shape(x,y,d/3,d*1.95,col,d/6)
        shape(x,y,d*1.95,d/3,col,d/6)
    end
    function a.shadow(x,y,w)
        shape(x,y,w,9,INK,4.5,0,.85)
    end
    function a.rim(x,y,w,h,r,outline,fill,high,angle)
        shape(x,y,w,h,outline,r,angle)
        shape(x,y-.85,w-4,h-4,fill,math.max(0,r-1),angle)
        if high then
            shape(x,y-(h-4)/2+2,w-2*r-1,1.6,high,.8,angle,.12)
        end
    end
    function a.coin(x,y,d,outer,middle,mark)
        a.dot(x,y,d,outer)
        a.dot(x,y-1,d*.81,middle)
        a.dot(x,y-2,d*.59,mark,.35)
        a.line(x-d*.13,y+1,x+d*.10,y-2,math.max(1.3,d*.075),outer,.1)
    end
    function a.check(x,y,d,col)
        a.line(x-d*.46,y,x-d*.12,y+d*.30,d*.20,col)
        a.line(x-d*.12,y+d*.30,x+d*.52,y-d*.38,d*.20,col)
    end
    return a
end

local builders={}

builders.skip=function(a)
    a.shadow(51,85,74)
    -- Two offset blue gate leaves and gold crown controls: recognizable at dock scale.
    a.rect(42,54,63,52,"192D54",10,-8)
    a.rim(51,51,68,54,10,"192D54",BLUE,SKY)
    a.rect(51,53,56,38,"194B8A",5)
    a.rect(51,51,52,32,"2376C0",4)
    a.line(18,52,18,63,2.4,SKY)
    a.line(85,53,85,65,2.4,"2C61AE")
    a.rim(40,20,28,11,4,"263F68",GOLD,CREAM)
    a.rim(76,24,12,8,3,"263F68",ICE,nil)
    for i=0,1 do
        local x=38+18*i
        a.line(x,39,x+10,50,5.8,ICE)
        a.line(x+10,50,x,61,5.8,ICE)
    end
    a.rect(81,73,20,10,GOLD,3)
    a.rect(81,71.8,16,2,CREAM,1)
    a.spark(16,30,5,"5CB9EF")
    a.spark(88,20,4,"86D5E8")
end

builders.unobtainables=function(a)
    a.shadow(50,87,64)
    a.rect(50,52,53,53,"312940",9,45)
    a.rect(50,48,48,48,"5A457B",8,45)
    a.rect(50,48,38,38,"2D3149",6,45)
    a.rect(50,48,32,32,"182236",4,45)
    a.rect(50,50,5,31,"8294B5",2,45)
    a.rect(52,46,4,31,"C5C0D8",2,45,.26)
    a.dot(50,46,17,"B3C6DD")
    a.dot(50,48,14,"212B42")
    a.rect(50,57,8,11,"212B42",3)
    a.line(28,45,50,25,2.5,LILAC)
    a.line(50,74,69,55,2.2,"9586B5")
    a.spark(77,29,6,"A390C4")
    a.spark(76,69,4,"718BAF")
end

builders.vip=function(a)
    a.shadow(50,82,65)
    a.dot(50,51,66,"694E57")
    a.dot(50,49,60,BRASS)
    a.dot(50,47,55,"F9C75C")
    a.dot(50,47,46,"C98A3D")
    a.dot(50,47,43,"70442C")
    a.rect(50,55,38,9,CREAM,4)
    a.rect(35,43,10,24,GOLD,4,-19)
    a.rect(65,43,10,24,GOLD,4,19)
    a.rect(50,42,11,27,CREAM,4)
    a.dot(49.5,30,6,PAPER)
    a.dot(31,32,5,CREAM)
    a.dot(69,32,5,CREAM)
    a.rect(50,59,23,2,GOLD,1)
    a.spark(79,26,5,CREAM)
    a.spark(22,69,4,"FFF1AE")
end

builders.double=function(a)
    a.shadow(50,83,67)
    a.rim(41,46,52,38,6,"224F55","4CB373",MINT,-16)
    a.rim(55,57,57,40,7,"193B48","28735B","BDF892",-12)
    a.rect(55,56,47,31,"56BE70",4,-12)
    a.rect(56,56,36,24,"93DE79",4,-12)
    for i=-1,1,2 do a.dot(54+i*18,56-i*3,3,"FAF7C0") end
    a.line(43,52,53,62,3.4,TEAL); a.line(53,51,42,63,3.4,TEAL)
    a.line(58,51,61,48,3.2,TEAL); a.line(61,48,67,48,3.2,TEAL)
    a.line(67,48,69,52,3.2,TEAL); a.line(69,52,59,62,3.2,TEAL)
    a.line(59,62,69,62,3.2,TEAL)
    a.spark(78,32,6,"F0CB65"); a.spark(19,65,4,"8DE398")
end

builders.radio=function(a)
    a.shadow(51,83,72)
    a.line(60,53,76,20,3.6,"254B67")
    a.dot(77,19,5,SKY)
    a.rim(48,38,30,17,5,"294C69",SKY,nil)
    a.rect(48,37,23,10,"3B6D94",3)
    a.rim(49,58,66,40,8,"1B415E","397DA8",ICE)
    a.rect(49,55,54,25,"255276",4)
    a.dot(36,57,24,"9FE8F4")
    a.dot(36,57,19,"214C67")
    a.dot(36,57,12,"5089A5")
    a.dot(36,57,4,SKY)
    a.rect(63,53,14,5,"9CF2E2",2)
    a.rect(62,62,13,3,"6AA4C4",1.5)
    a.dot(70,62,3,CREAM)
    a.spark(86,28,4,SKY)
end

builders.tag=function(a)
    a.shadow(53,85,70)
    a.rim(49,51,68,37,8,BERRY,CORAL,"FFD8BB",-14)
    a.rect(52,48,48,28,"F0AD9A",4,-14)
    a.dot(24,57,12,"8C4B69")
    a.dot(24,56,7,"FFD5C6")
    a.line(38,61,44,42,3.1,BERRY)
    a.line(44,42,53,58,3.1,BERRY)
    a.line(41,54,51,52,2.9,BERRY)
    a.dot(63,49,11,BERRY)
    a.dot(63,49,5,"F0AD9A")
    a.line(69,44,70,54,3.1,BERRY)
    a.line(59,69,81,50,5,"974F72")
    a.line(63,66,78,53,3,CREAM)
    a.spark(80,30,5,"DF7EA1")
end

local function pocketWatch(a,base,glint,deep,extended)
    a.shadow(50,86,67)
    a.rim(50,19,24,10,4,deep,base,glint)
    a.rect(49,24,10,8,deep,3)
    if extended then
        a.dot(75,31,11,deep)
        a.dot(75,30,6,glint)
    end
    a.dot(50,54,60,deep)
    a.dot(50,52,54,base)
    a.dot(50,52,46,deep,.35)
    a.dot(50,52,40,"F9FAEA")
    for i=0,3 do
        local theta=i*math.pi/2
        a.dot(50+math.cos(theta)*16,52+math.sin(theta)*16,3.2,deep,.06)
    end
    a.line(50,52,48,39,3,deep)
    a.line(50,52,61,extended and 52 or 59,3,deep)
    a.dot(50,52,5,base)
    for i=0,3 do
        local theta=i*math.pi/2+.79
        a.dot(72+math.cos(theta)*6,69+math.sin(theta)*6,10,base)
    end
    a.dot(72,69,6,glint)
    a.line(71,71,66,80,3,deep)
    a.spark(23,34,extended and 6 or 5,base)
end

builders.luck15=function(a)
    pocketWatch(a,"51B880","CDFFB9","265856",false)
end
builders.luck30=function(a)
    pocketWatch(a,"73A6E7","E5F0DA","344F8E",true)
end

builders.bux19=function(a)
    a.shadow(49,82,63)
    a.rim(47,52,45,29,4,"2B6756","ACDB6E",MINT,-18)
    a.rim(51,56,47,31,5,"23495A","4DB77B","B3F8A5",8)
    a.rect(51,54,37,21,"91DF83",3,8)
    a.rim(51,55,10,31,2,"397E59","E5E4A3",nil,8)
    a.coin(70,65,20,BRASS,GOLD,CREAM)
    a.spark(21,46,5,MINT)
end

builders.bux49=function(a)
    a.shadow(51,84,67)
    for i=0,2 do
        a.rim(51-3*i,62-i*11,57,23,5,"266671",({"63B495","54BF9E","70D8AC"})[i+1],"D0F6B9",-10)
        a.rect(50-3*i,61-i*11,11,21,"D9EBA9",2,-10)
    end
    a.rim(51,49,45,18,3,"307A71","76CAA6",nil,-10)
    a.rect(49,49,13,27,"F3E6AF",2,-10)
    a.coin(76,67,19,BRASS,GOLD,CREAM)
    a.spark(73,30,5,"55AECA")
end

builders.bux99=function(a)
    a.shadow(49,87,63)
    a.rim(51,39,30,20,5,"49365D",LILAC,"EAE0F5")
    a.dot(51,62,46,"423A57")
    a.dot(51,60,42,"8064A9")
    a.rect(51,62,43,29,"8064A9",11)
    a.rect(51,63,29,16,"A78ECC",5,-7)
    a.rect(51,43,32,8,GOLD,3)
    a.line(54,45,64,53,2.6,GOLD)
    a.coin(50,61,19,TEAL,"78CBA3","DAEAAB")
    a.coin(74,72,20,BRASS,GOLD,CREAM)
    a.spark(24,36,5,"9B7EC6")
end

builders.bux249=function(a)
    a.shadow(49,85,73)
    a.rim(50,57,68,40,8,"4D4A4C",BRASS,CREAM)
    a.rim(50,43,66,21,7,"6F4A3B",GOLD,CREAM)
    a.rect(50,57,65,4,"5B514A",1)
    a.rect(28,56,8,34,"DD9751",2)
    a.rect(72,56,8,34,"DD9751",2)
    a.rect(28,47,4,17,CREAM,2)
    a.rect(72,47,4,17,CREAM,2)
    a.rim(50,57,22,18,4,"5F4B46","FFD484",PAPER)
    a.dot(50,56,6,"775B4D")
    a.rect(50,61,3,7,"775B4D",1.5)
    a.coin(16,72,19,BRASS,GOLD,CREAM)
    a.spark(78,27,6,"E9AB53")
end

builders.bux499=function(a)
    a.shadow(50,88,75)
    -- Reserve has an upright safe silhouette, a heavy chamfer and three spokes.
    a.rim(50,53,59,64,10,"55465A","B96152",nil)
    a.rim(46,54,53,61,8,"59425F","B86562","F5A389")
    a.rim(43,52,43,46,6,"744A68","DE9877","FFD5A4")
    a.rect(62,40,8,11,BRASS,2)
    a.rect(62,65,8,11,BRASS,2)
    a.dot(42,52,27,"735464")
    a.dot(42,51,22,GOLD)
    a.dot(42,51,15,"9C6C5F")
    for i=0,2 do
        local theta=(i*2*math.pi/3)-math.pi/2
        a.line(42,51,42+math.cos(theta)*8.5,51+math.sin(theta)*8.5,2.9,CREAM)
    end
    a.dot(42,51,5,PAPER)
    a.coin(71,79,19,BRASS,GOLD,PAPER)
    a.coin(83,70,16,BRASS,GOLD,CREAM)
    a.spark(76,29,6,CREAM)
end

builders.redeem=function(a)
    a.shadow(50,83,75)
    a.rim(50,54,74,42,8,BERRY,"CB715A",nil,-9)
    a.rim(48,46,74,42,8,"713F61",GOLD,CREAM,-9)
    a.rect(47,45,62,32,"FFD68B",5,-9)
    a.rect(36,46,22,17,"B96760",3,-9)
    a.rect(36,46,11,11,"FFE3A4",2,36)
    for i=0,4 do
        a.dot(59+math.floor(i*.84),33+i*5,2.4,"B2785B")
    end
    for i=0,2 do a.rect(69+3.5*i,43-i*.5,1.8,13,BERRY,0,-9) end
    a.spark(80,22,5,"E48A61")
    a.spark(17,68,4,"EDB658")
end

builders.gift=function(a)
    a.shadow(50,85,69)
    a.rim(43,28,17,13,6,TEAL,CREAM,nil,27)
    a.rim(58,26,17,13,6,TEAL,CREAM,nil,-35)
    a.rim(51,58,59,44,7,"345370","4DADA9",nil)
    a.rect(50,65,51,19,"3A938D",3)
    a.rim(51,41,66,17,6,"345370","70C4BE","BBF2DF")
    a.rect(51,58,10,41,GOLD,2)
    a.rect(48.8,58,2.5,39,CREAM,1)
    a.dot(51,41,12,CREAM)
    a.spark(83,30,5,"CB985B")
    a.spark(18,61,4,"68CABA")
end

builders.owned=function(a)
    a.dot(50,51,76,"226B51")
    a.dot(50,48,66,"5BC790")
    a.dot(50,48,51,"277C62")
    a.check(49,49,34,"E6FFB9")
end

function ShopArt.mount(host,key,zIndex)
    local art=canvas(host,key,zIndex or 2)
    local make=builders[key]
    if make then make(art) end
    return art.root
end

return table.freeze(ShopArt)

