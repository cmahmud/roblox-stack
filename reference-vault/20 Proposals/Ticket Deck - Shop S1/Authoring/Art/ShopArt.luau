local fallback=(function()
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


end)()

local asset
local failed=false
local function image()
 if asset or failed then return asset end
 local ok,value=pcall(function()
  local enc=game:GetService("EncodingService")
  local raw=enc:DecompressBuffer(enc:Base64Decode(buffer.fromstring([[KLUv/aDAXAEARPECapV/zzwQEAPtWQOZj0OXCKSlIAqKgqJAAUNGREQEA/AAPIDXQyzbxwHPFnewW7yjV3d3dw4cgHMAri8+EmdgQ0DtDMQM2wypYhhU1HAEmekxDGOpGEOYqbhDApNbD5hFWJXvHMDR7wyWvscQNcciEpTn7r1MgejmKiFJrg/UNnTHctxl0W2sSHkNC5Tf0LR8RweED0Et8Kk0DeeSk+BohDk/RyZdDlPqe6Je4XP5cSwOj98oyX57pWzdN2v3Door+FIeiYoXxS08KG3hP2kH36ga9znJsIcRud6FB3UhtaA2jZeOtowroX8Q0rkHIqOnmNq6iq20zxDjfeeu8T18lPcB/DzSJGzTZu4OTmEqqehrQo8jj9PzNYCjt+En+hlA09sQpn7ncH0eHUI6Htk/sa/SrL2Yp+3VRHMvp/5xQMJZIr3XBJ287f3hbJEXrmufmKr6xVHOQ1r6ndIx/MvFsXf+LT1dB+OwdSfWbaznmMtcAGJqCaiVakNGdM2CAswymK/iVgRfwSoHTrg40+vlsoS931zrj9e5AiHyRdtb2/uEtr2ZmbiYk3BK4I/JH0QVO9wl0/tEuT6YajZ2i7ukLJybrNncbpfNkJSycees3Wt/4v49NBfwo7qHT/t4/Klu4jXZeJdchTsh6fhkxKx/5Tn9qg7qQ2Gk28iiEjoKJ6SPeKp6C6+1z1CjO42y33XyJM/0iHolylbbX5lCBenYCJoeh1/ob/B93sae523oeb4G3t7nb+h1HgffTE8R05eo7t3WQH7XGuR3hrVEihwy934j7n1D2t4gH1RlX1F084udi4/M7PtlotlDCZdOmmoXw1UuRAwGC3d6TIEX11RcQZN0bcIdqniCWCq1DCPDVGwhw5otwwOnZAwsnOEOR2EzjKm5Pl06w7vjRSp+cBLwho5zN0Qkv7Fw7I6DXTekIzrhGYrXqNk9CcmSdomS9T3noyu2qpHHh4Qtn2XbLslue4SMNZ/xlSx+4yvZfP7jK9sr2XL3tO276a6i40l5KN5Ud/GjuYfPZOf9EFV8t8islwFCvYksR85RJNGcw4/OL+ggeginrbMQY3uNW+B17hyvs3d5oMT0mTJvd3d1z9Tk2WP36YmJcxfJqNb2QK6srxE8PQ1g6Wlo/kSPow/0M32hps+BqHqrStezkdYeb3X3fa0+Lsgesrn7H7KHfG9PVfd/oaZH1Gw8pKTcKRvXXhm6lyNFB5mzos8T7iKximSo4gpFqeIJN6fiChpKwxZeMtU0jEiicfhKnm0QwF6aDbhNcYYin2sWDoo24aBmDhyUbIF7hgngnV0Qvonl8p8xtAM1srrCsl8EyXqcsNEJVcnu+DoeOz7Cks9stkOyoT/JfvvlZi3eNWvz/nkLeNJcxMJ/1v7dk7bvkq1zx8Ms+1uk19MMsf70hvSdsJ7XdOk4jCoho5uQ0roEWmdvYQb3mrfC18g1vubO8kGLa6OjoyRM3Ctl5tryuBLSUWbu7e2JLi1tP1RJVFRJK/unzNpzcc4ebXp7vLXu9VZ9HFDS8rGW94GuQp53Ovu+UdQTlob+kFLwko7lYzaeHRMw6qZ4N4/Vc/HYHSjWaJivyxWuLlfYRR1XKE2TJ1gGhqGGJwityRNwNLh0ikFEonXgEIOpluGx82xCL2hZA3co2QK3JxgCt2cXhLtTS8GTuKDSP4ytravPGSudUE32RFa0L7qC242v4zvCmh8Zy3ZM2rmD3v5dNBSXMPGou4wfvR08ZWvdEU3Pr6sU+1jf07HsnN7UlnScsJ+/qPp5CqijbzhaOgqsseMQzx3Hue80c4svOhT9EqT6RI+rR6qcfRPSJa2OnyDI2CDH16FZ2Q9JWholcUI5NWmN/ng4HeR2rUKOBzvkgZeTPHrfaMgmEuR6p7H/47y84WXhESf3Hkkodk9AppsKCh31bsbXcyVCfK1eRa97h7DTZZnKuNQxBbT0uMJRilMxBZm1WYYAoOELKZiVayFeYJJNMP00e6AIqBgBeD27COjt3GJwW03NHCeQ9D2IakjXvwAb+mNr2zNl7e5Zu/fSXMKD2gbe0rXui6jk21mKnczv6VdzSEcaD93m6+cSOPlcw4/PZYCSbsKq7DjAca9B+x3HDvJGjKjH+jwVci5TIa8K/ezB406bPL5ENEl7IUdYntb7KK5ex0+j638eXy9rr2RZSXslLdEeZ2Md8rzYIucjHPVxP7THfUjB2d7juRL5n2rtDz0vF69IqffKRLSbEjK9la/GYXekeKvbm4YMX7ddsPA7gt70eEJvmkyBXYgqtuCmSo5JU5svGJ2WO0TotAyTGPGdVAvxhTzz8H004/BlJNuwI8zFAIFeIxAg/PpggF8YCiwaVl93zV7ncwhXD+To+qIIcmpeFMY5klnoNmA6r3GFcxJIOwehhHQVWV5nESb+DXLeg/Ycf2S4+aRG1Ft53r6stcjTXnsftua9l5r3W2nea5EG+eHEyeNPnLpPumQf6BH2PjqI6/MosrZ9GFufg9H1Pj+Or7BtHY2wbaDG1xtJsm+1Wfsx0dyX+V6FFLmiLe8jcy1xea8Y+ArkgamtDzxF/aCn5R8l617pCL4motdH+XR8jdfisHhqtwwXrkZfuFnR66uaZa4+X+hNm2N4Vc0xtallC57psoXIdBmmDnUMk2UKngCkJlPAcSqG0RAKxtDgUu3DSOWaiC/lWggeE0lZvTU7Lu+dQtT7JK6JImHvIux3Fmt7tzHn+CHE0Ss9qg+laXssUiDXytoqFXJrZXWli9yrS5X3VaVDPjUaxMefPHeXMG+vdGl7JMtathDkY+yDINlfuqxtj43yaKNTdy+n2uN6rkHOWFukPXlb5JC3vZ/Mvb9Y2/tBNu/9VnUvKDp6Rs/HN3IiHvLx7Z2GVz89ZLp68OerO1z81a7E6luHr9foC6xsFr5qhvnV5gr3ms1Cr/ocw7s+wxRRn2Fq0+UYSlRyTJzaLANOly9EoZY1nDAdy2BYny8g0AneQHIZJhFCxAMrJlIgWfXScGO8exBX/8PI+qHI2B9RztLeiLLWidOzx6M+P388ChTIqUaFfCoUyE0lGuRWpEN+dUrkWalFfoVa5FanRV5lSuRTpEIuFQrE6cjyNhP3UZ25NzPt8bn1j+e1Anlf7JAf0ha55C3vJyVz7yO+EnleKu0HOzPfuHnYltwU/GRj+ZqEUycVHHoq381X6UzctS7EWeM8nBWOQ1uGs7b9wq1qhulVJVMYkh5TUKfJFQJRxRTMqmQYMiATqGWZmFW3DBI8xR2+luIS38rwCAc3rMSCuAD73Ts9h6rXscj6IEfYH03OPinJ0jb3SJe3V9rU3f0Sp+6dPHcPBerjUKFAjlUq5FimQ86V5j2XKu/PWHvPBtv7uNci15Pl/WEt7xMXcXt/ybl7w1neA6prP2iaekNS0TNaCt4yku2bkGjpHTEOe3firnQjvnbjcDUaw9doGQsxX59lfl5lu9Dbuz5b+GGqeo65zEstY9BCJcv8zKCaL2QQFWtw0QyH+FKCRZAgkd9WZ4T7bh7D1P8srrJvRCkpe6JI2R9V1p4pCTP3SZo8ztTZ406gPy4l+uNfqEIuXhO5HCzvB2t738jjvqaPNuePf3P3vuNt7wNli1xwtfaGqekjkn7+ERPwnJLkkypS/bTw6Gk8GiT+WjfirXEfzvrGQcNd4Tas0RluNRuGq88yMLe6DHOrkivwwqbLMZ2qZguOqeUYONRyBilUswYYp2SZDKzoDA6QjjeobI5NfDHHJUaOxGdMGWh591Ej64ceX280KfsjStozZeKeS3T3bqtBzgc7pK0HO+SDtLyf1L0/abl7v5LH/cbb3g/KEnmgWlbzkaGMl9z0O6Wh2EEFl14aKPT0nYwRd50T0doWwwaz2nbha7aYNZvMrV5li4m57/VZJjddvhCZSo5Bq5YtpKWSYYhOxxYkOB3LyKiaL0QADW/4ao51dsx/Rcyjt2fE5T0kpu59TB69V7ztvWDskAuqwrYTUU/fOJr5ycsdv5QUP5NR7J99P1+9Y/HYOxR/tTPx4a1vG876puGrbhu+bttwNTqD+ixztdnC1WUKt7o8gXdtrkBEXYaJTSVX6FybYSBVzRfkUMkwFnZUzTIpUM8dAgB64qYMbo0dmNh2IyaS74hodsnBq4fuuDnrnQSPvSPxVjkPX7tl+LpNZhUdE3Or2WTu9WrbhXvNhuFWPV+40+YLuqnkGE/Vskxkuhwzd0qOcUolw/CozTEhUs0aHHyGN3w5xyO+mGIR38twiG+l2ocvpdqH75g5bADENRdjoOgQvaboDXcqG4arsmG412iZr9ExV59jYG5VM8ytNsM8Xa5A4VYtVwiSLlswRTXL/I1Vyxaq0ucML1LJFzKs2TYsIBq+cPJJ/mqKRQDgS4m2gQChbCD0Ss0YeFPLMLyqZpgfqeUKp6hkmDtTMUzW6RjmR5VsoUVqWYYAoeILKJ9jD9/Nsojv5ljECWR4ghLK8ImvZLjEdxIc4iup5uE7udbhSwn2AICzbRJeGtjenl8uO8smL1ibsTwtpqJyTiyUkgsOjbxuZ+TkL6MSJNdxIuU2KFZuM+PlNzoGfKeIgRdhZbgUmC/G2SSDTrf5BH7X4M2hMmNvp08f9xKnpi6ON8U/XRl9R44H3+thed+OyQF5SM44RPJLJpK7U+qkNzRLgSmo1gM70K4CfETBEBCAJlcCDHBQ+uqd4bb4GTzN5+gEfp7mbMf8uEmc6wV9v99XIiaNfO/nC4Cj0fi+S+pICAbJm0K1Sh7b6aXgM6i8ThPH+Bx9mn96TN+ohhms9xZrej8B9nYSPjEcuOkXSgMebAvaubfnBS+4s+cB3Ao4LToCeoABBvhsWYHLAgUtKqVcKopKJSTfe7n4fmjEyINWnJzHhcprYuhEUOBKXzLfclNxtHCijs9pRp1PbO2QiliAOm/CnGXq3OXBIo3vVVQ9v/Nh8Lyelu/xoHxPx+R8OiW3H0+JY2GQygKSTwu+jVADKDChdQ7CYs3Pht3lb/o8ryMxfRlgPnidSN/h+fA9joiR87Ag+U8NynPwsPxn6OVMXAO4FlrDzfpc3Lzoc/Tj0d36WjzzlTCrALdxBveaOMXr2EF+KJDzSYij17GJQ/wNtsDHCPPFHScHxVXLWF7abGgHD8ovCxaodpl806rkkU8lJ5RL65pK8R35DgiS05Q4OQ4XLafByeF0tuFddC6+VtjjBW6rqSVG7fX8qKlTRZnduZImuB3Pgu/YaTnezsp35KD8Lifl3pFzUmWHg/LtC1KgogwvdgI0vUnLz+htpv5FGNJY+XKXSt+KA3GyvRcfH/I8jlLpeqBaN1SrubW5vd0OkeaRUCR+XxpeM9b7DRzie+4ebxSoebLM12tBpn5pqK/yOnSNz6ljPBBQC5fn5p5rcVtc0OiXc4O3Zc/lFtdTMJSTb16ZmLzwiOR+bzO+35oAAIdK8X3RCRYs16Fx8J2fA+6TpMCTvC68ynziXXczDj78OVqy6XacWGVl8li8uHbX18vNWr8jxfl8CbOWxdjcz44+XE5nwefo7HRUbpezctPhqPjQ4bCoINuxyUKt7zNu2FmeRq/T1OqB6a5zpM8pY8UrfzyDOY657z11ji/KglQ9n936x8Whtf+iXN+KiVDzYVAnLlt2wKDFdtzSrm25rRXX3qIbvLa8IOzCepZy1DCUf2qZPNKpZIePjdFPiO99JDD5zQwOj9EBD6J64FTiEu+yk/EzQZ23TSY97xPrkOCnjW8pOzeoeNHbQrw9TbSvDU49qi3oQms8hyF14x+Ymu702eOOAqJ7J0v2W5TVPWzE4W84C1roclhuuJoVEHA2Ll80zoIUY3aPKcTo7hhwka9RV9l5nUHST0BWxnTH8tnOR7PdnhfZ80mqkcOCU36qFuFCb4A3+sv8FKPp0TpnL32c93RrIFZ7hS8Es3BZswMGYpZ27S2uyy3ueUG53GI7uwDWdW3l6jKUl36dPLQTy+SSTiQ3xPMZOdsMjBQAeFIIADzIRMl7WuCg0XKdHBAO9KTAodQ6fMvur+ZjRqHbdVKVQT6+jst0fS/N7Zxcjbtg6NrNilf/0ls6lJvQecRyHoMK5x6CcA7D43MRUVy3AYb7zJnvO3iTT5JkjZqSWpJ0jTtZRwN/y2HgcrkclcvhrDwOh+VGz6hE+JJrFIBHYJkhT2OO8jQ2f6CPQZb72PFoDfxYSUunVwn0x6mRv66huByvvPOqxNGDVbL+DVX3krt/apE/TeR3lSNtPZfYkIQHry2PzwoYuPyWrcHJ55bHsmHXVM6KlvI0GcpJO7VQ/uhU0hYsImnX9Yy0yzQjJ5PxPZUE3zdNQHKiCU6+g/Ni5Ts4DQi40BMDj0LjcK04FTd7FHpc5hPXGqyYPVYUT8q+PbP2lm+Ux+FLQW0Fzznb1/fCUTTX0warjlWndJ+xnON89TyGVc9DIOX4CKenu+Aau4wz9HfkBK9EeHkkxM8/Vb4+zKwLdUhVFlAh6WNkpd0txwEMXFgOd7NyN5uVIueZli/4hotRB6azW0Zc5G3U7HEe5y/0Mdj8bnZ4dPZbQMBrzuL9Etbuk5STs25Ij6waOXucwvLXsYPHzWXd7XT3lTx6H8vbvo//u/ePqMr+2Fnrqm0OfBZNwG3ZXhYwsC2Tx+Wxi6zYhYXlq2hmKi8FOzH5pRRJXxDJ4dRsfK+1RMLEyH0mcMHSxkFDQfvGB8J7mgjwIq8Mx3JzUfM1xJ/TaUq9bzAdNpPFbFhHyVjaHX//NBR8Zmyd3AtJzUczgv0qTulTb0xIf0GlcxNJPiBmoJ1vY7b7zdCg5qm0PNkHQwVSJvYFlqoFRJTrilSI5meuwk4XFIC74Sy4200LjcrKuoyDZUUFFZ0OSWD3i7bGyRoWZcEztfGc0nXukOvzCUXPblfpdbI+JaAPrencwLkLLaKLsMLjYfPrXDqk1PeEhc2AO8rdXC/S8HyfqafjRP2Yn9/rzD4PXLbNgNOyQXjtmQEtubbWrOC2ZpcFClwUhFceC1a5a5pZylPFTk7qZXJPrZNPRpV80IjkdDwjF5fRGHnVBCNHKvE9kYqSB704uQ6MlN/MKDjPUAH/iWLgSWMcviX34mJ9NA8n/vyVft1Q1QysCK7zO00VtSU8pqvdHVXbBqluFWf0Jzak54j9vMXUzlVABR3EUdE7KFH9xVj5Nue848ARXoiQ81WW6neBzn5MHeRprrw3c+29ErKVSiUKpMpqNEgdu/dkUttPrZ29D2kAD46uaVG5eYblNtco2CvPKCgxQgqt14X58DXoKn/jDvM0fJ6fIRf5BmbUOAYfmndIajr7irJz3nnuFB/0Z/kkx/S5SHu8bF3kQomid6L7uSSkLBvTG5++nx2XtGnLKactlxkUcNg2ArzVzQEKh30rwF/ZBHD2OcJlzw8YtFx23PJZWbLL2WKWFgVvTVu5KpnKTcFS/rl1ckuqkycmkVxPx8jPNN+bxVDxPZMKkgulMDnOiZPbsFh5Dg2D6/hIOFATA38q63CttwmeFmhTdLrMp/uRdpFhw+C1NLUruq59Ue6Xe4KBgA+1HQw8JWvd8y7Nfl7UOtnf1JNwwHouw4rnIpKIsE6iiuwqwthO0xb4HTvG5+hZXohxfahNXd0fX2OrvUWkoEaD/JiSoqICci3TIF9jLVLkdLBFTvhIqduj95A8/rlO0qMKJp003OGQVQqcbygCg5dpFtxkmgVg8wyDCCSq1HpZgP3umR2Yr9HjvE3f53dyGJ7G5vagutpCTSXS40CKbT5/oFA/dPq22WOTNi355LNklc+WV84uN3jgWo5w2PIAfxUr+Gu45a7glpWvpqlc1Qzlo18m17Qi+WPTyP+ERh6n8z0Yx8i3WHz/ZAIAR0JB8p8UJ89BcfIaGC23sWnwnqQDPnQVwaPEIT62V+PjRJ/XZUbdjzCV7I2u4diymS0Wh8FndG0tn5Idd8xZO73Co6L2YDwpLuI9Zf+OGYt3Q1Lx3xyvnG41Z3SjsNBtYOWcxZPPTSwVJb2E1NdTcKnFIT5o0PNAiKers+wioyJKWlsenbpUWukhUz5+BDkWmZrIz6xEThc7qft3+vjm5S1oqvrCUtIjZi7+0pF80cSppwuH/oo3wYm3xqF4+vzho2kWTolFgLtvSMLtlvOSVKZpEANtx5AVaHqbp7nhITw9opS1Kh0F4iP9IXSOMtuMviAp1f2WvncNl7RlxyaPFaMcNpxyVrWUq89Wfjq2ctCulGdanXxxieR7QCN3yxm5GdaKkS+Z+B7IBMl7bF6ofIaGy3uCJDSNbThYXYuvDdaczVHodZtSgqllX2wVn81jsfhydu6dtnv/tL0NZPT7JKvcHdNu9/Ncuxph1angjH5EJvrNV45L0ITzEUk5zoFI6ByOmp4CC4z8FmdshcfJs/zN3uZ5Bktf2bGztQeSlAXq8WmVrOxhVeRfq6u8X3Pt/ZysLePlJqePPzPytpcI42jnIz8XP4m5d8zDr5MSJh0VUMfVc3IgVjOo2zjcrXImblY4E72laxteIaUSKGBvqADQFGF090xNjutsKJCmTR7qC6GB2GWoj3OUXLHp+z6h79E436PV+J6rxfdXLEbu1OLkOSZIeY8Ml/voQPgO0AH/YWrgUGUc/jXH4meBNC83Aj2db7Trh6vgtjs+mmPJkJWatDveGXjSXMOP8ihsh94Ctj1p/w5aK3hIddztJsGOdtx6mB/UjcZB7yn7+cxX0EswBV3DUBEW2VeMud14QzwNOcfn/H3+R1F9IMbVz/iNngaQtOZv9Dc5iOrzJAb5NL7m+FnF/RKW6O7BqUAO17cYiekJ5Aft8VfqFrmgevaGqKlXHPX8o+XfLyXR33xEuyfg0tV7Ns7eU6Fu4/A2NnPM2MKQqWcIHhbku9QU5eutMml1b9c65O225X2+tO7FE7Q5/kMHEFg4CPija5mKy4qCBS5ZMRw8Bc7NWYCZL2O89xJZ4V8AcnqImxsn0aEA99FQ8sGgkbvClp380s3mezIY3zudKLHT4uQ5OFhuo+PgRlQMfAvt4Wl/NQ5I2pXYqmb3SXWfux1fSrKsNXoSOtgGwsE9zG4M8L168QJTE/SVwSmicIEGDh0MDBohEMDAuR+gKborEHndQoim/1rzPkxNhu2926jm9UzHLmvnjko7d3ZbGeW+FbewtKyhkh14WDFxfavK19mrke6+3f79Bir7LJmrtk8w6rrYC5JDKn1PumWSwnJY9hp7gAvuOZ3q8dS1y/P25XSQc7oO+UF94KruPozZ+hVujvcAZvcOWed7iDI7lY0D7og08lMvduxqWct3/LgcxlLUc44WUf/zlngJyOR+gUjrGmpubiIEAz/f+Cp5qxjJw0Aq3/mJ8COrBt6lJnjjb5JE3wvFOmG6jAx+myXTc3YI1v6oKdP2LNDyroQ0g+PBweCZl3vUzMaD75WLBhIwxKBRovCihnJCDBwiEMTQuSGw8XNHcJN0b2g6u1GZ2Crv5VRfX87U+iTiWRdTjJzUoqiAGbiKH9wPz+pXV5WuzxIjZBfJxH2cKFlf2ykwnYV9TEYpl8mKi8tD406cjJHSVWy0x2sq567gqo+TM13PAg7yHsR2fMMW2zc8jX3qRgKPVI+lpa3HVD70w+LvRISeqz9KND2OtsK3MKN7Ca7zMyRx3UQOnE+1cLlnKaChTawaY9CDcL+C7O5TQCYGWJtxcKPdcPD3tWrRIAELOHLMRlDD526Ahs/tQA0dNwQ5Tm8hHnxUWNlq7+Vm7x+ya7keKQlHyrr2GqvUgltaOuEkeFgj5quwujZr35YGIkQzk+tR9RjI+F7BCv0KTGfHoBT2sBlOIzftQltps8FlA843qLZ6qUrYU12y2Uh/3P8njx8xdsjRnrKHcYd5D2N514BlfgansVvlNHDLKDUWBu3MrQeXkWV2HLnEA/FV3gkJB5vgYazdfQWa3Ul4oQ9Cyus4KwJwzioUky9OCpnJrGqZYIJCp7MSeL3dC6jDjAMH95kNB2IzMZgaonuBGkA3AzeEDgFP1E14yf2nx7NIgXi5xfb+UJb2aZRjc22uuHufzYvw3baSMopK2kr7VuwyVqMjOPpQ71OQrKfCMhvdhSXFvI3DakR9TIUrt1OAUvs6F4yVTzK1XRo0+CSezrciST816Qr7LM5a2SLtl/5oXxTRFchrYPjacRmrqLNb7Ux4ZlVJLdilZcHZe1kwvwGOQ/yPnuSNBDe/hGjXeBu4wts4C+a9xBb5PTMUfsqFcnUiJdFk5iYmu+6Oq27fYTn2IfPQhxxXky5t32QZ+wm62l6mIwbC19TObDS4yWi8dInJII3pebo7RIHvFeBA0y9Z/vjWqZD72d7HU1W9WmVXHO3bMW13/NUH42MFJ4ykpJidtNdsb8Xj28TMvFciv7qdmft2+xL3fgul/ZZj+jJhe4e5Qp+CUxLYvyibvk+DlTRor88N/Jz4OKXlmXu/WCJfv8d/WkndX6hFHuczkOEdg9TZp3ZgPtqF0qDB9cI+3IYNkPE68iLf0rsPw1z1wZM8DrdDvzsNdVDwNacSo+IrX+2eiEq+HabYvfCUXjTOcRqwnquQ4nkGIS2x32gLVAIqHP2KLfPPbhKA8OBpOBz87IaDe2xGg5uwGS+2LcCAzwkkRb0PompS5eyZoLokd++HNw//xin2BnfNW73HCrm8bOSJkeuiyeKwLTgFDeUMDUVlZaUdivaoeampytfZk1F9/PR1SLuNaXkJJ0p7rxgxvlOgOp9CE9pjlMDuZaPBLZ++J20GhnlNh4JUvymS9VFUmbNHO+5nkF8s+0edBnlRzYmw38WIMDAAM3gk2YTjuA3+Z6nQ82GWrR8sk96q/gmR9EJ2hjdTYWjwtOPnU6HajIjnJZyQno6CS3watN9z7E2+h7AU1AeP39xVhj2MU8DNbjygseDl7kBmQ63ibC/nT/Q6g6bXobj+EGTsoThxHdnsj0GqnXAN/iQlJy7fY9mXL0hOUGjVVFbQ0FRYcGsZ3HUc4XeFbKeKVL/+ClP2XZ88rhhLpH1UIO3/lbd/Zu5/Z5r7McrWw3zlfUIV+hFArT2GSexaNwi4JdTIWT/dRLzs0PBMjKmPugLLSgv5V2uRX6kS6VH7oMOuCGSv4trOZOj5q8fUm0VtD3lY23u8VSCvYxXyofLbL8cIcPLHUiw70an3vIVPxKg+lmiP+4p010du5Hmyvk7eMeBmNhw0YPByj9F4eYDsRoTGE2B1x5HneUJT1aPXPp63bj1XI/lvn15wkG2vpI27qG7haYNQflayxHn0gCO5rtvJScrBKScoKmcqKym1s7Ytti2TdTUHkxy9lBUm+153rUK+KmRI+5277V9VkrbIyaG5v3AWeBiuukcgJb6FpbBn0QTgn1kmb2ERj1137HX9yXGy9Vmit1WiPHz82P1a3ZoDBw1mxxDuSGbxrEfUr33OHo81yDuDtM/a+6+L/Gze9s+WoR+L3XirWMLj6dYanOfThfz8DiXVxCM3rBW5/pMY19E8BVxtZoCj4Xh5OVmNBkHEaLwo8JrhQC6FmN19A6/zszD1On2WF0ssioWkRO2heNkeicdtjPnuHMl340hMUFBQUFJQ3l6LnbRPuUoumlVCctRVMZOUFZc2eKWFRcGquQBXOxw8leT6V5exx9KkPdnmbu9vifh4+7BF/jo2720eX99BjPgJVOVbcDK7104BfhrW0m5jwrE41mHlsTZnXzWVyT4V5+yxQG0v1rk+X5/WYcsQzn6JJUu4X9vQ0aGy9/zx97jb5223n9v7w3GqPi0t6KxkBN4ahvBWtZenvVAOmfYS34xpdJwdfX/y9LELxTR1/mMTOWeP+2cz5fFNvaJnci3wviECLq558DIbDj5WwwGqWI0HZglu4MDbDH2OG3KEb6Ns+mNZ0zbvrUEqL7vq9Vw/Ar4rV/LdtxISE5QTk5M1NTSUk7eSDQKNXC3GFvnGEknJYc1OVMThQD+sX0GiPiqy9VWVsd/yxD2gLJHD8v5f7PGDtfIeyWcCDl9yTxNywNbMwJUNgVcKGn1yEOmigTtXhbNAwGEfvLRbFjBwIOGXYw/P81u7HuTi8yARH8YjX5Etxl3NCNxVLOGtaw3eetbyuEoWjvz5jt7gn5ikPIMc71WI4i1z7/u9DnmfqfqElYhoX++wkeKsbiMqXPKKAPfcjwFPm4mQSXYDgtqIq/J94y7zxrFD8zZ9oO8pRH3NDsaHCeqQrJx9+yns3GMdQzwXruQ83EbOA21CUmICTnkt7dprJ1XJzWKMXEcEg9NAocBfSBDBXXQo4DYurFyKz+f7VC818JilwUtbvCIKJ+Jnio5/alQ9lGTrrT5zU1GpjnRMxh7o8PSIWQqcIQzggMwOv5gTuCuagb+2LfBWdPmAw44fPHb80vL1qGNrGRqjz3f8Gm8nM1Ldz6kCeRun6/coIT/IeHdFva1/7sj5qPnD0+AHrhqG4OpwBF+PK9yrZww3K3qDhxv0TKaXUUoB8luPAU8dlsh6ceDYkcnjV/mqPB1mSrSb13eEpKTExOS1tGGUE5TL0oJXPruW8tjUMQ3KaWpQXMXT1UtUoV3EVNkz5Eg6CRwzzsJDAP5EYuSPr7a4tmOWtq14pX07XmEZv7z1jMDlAMl/YkS9FGbsbi5u6KiPV4Hmfny39lfxS4uL2eUKZsNrLmIIdw0/eCv45axqC756dnLLKZIfDpGYlSXqPOgw809Kmpo8/iDAzucgI/+wisI5syAseBChgKfNBPDUswE8jabAU9EK8NQ0Bu402IE7FQyBBd502UMoqJkFCYZNBJDxocnsjuH2ePkbOzJvk8NH+Se8ojD57JaX4ppVIySnFZOQmFx2zeTE5LBparKvZyo3PEJ5jSCe17ghvsiQ9Dh2kp9RBnyJLrZfEKo6iB4df2GCgbvVjDwNZvLZ8bn9QFOuxcccMS+lyf7Upuy5NmEfJtn5tEjHu1kmHvEOSAJtecHZwQsD2fACl9dW1rKUq4qhqFyUSyXljE0pBywyIbnZxsXIo1B8r6Si5DkuUsDCDHGuNJnucS/dOfYs76Eoo9f17KS8cejJ5KFVJy/VUmHwUzEJ9+mYAO5SsgH0lo4lMGR0bACapmYLgI2aObAC1IwCiV7SADJsYCLrnRH3aOMOh+/yRuJH1i3WOCbV9+w1cLjkbHAayVvNSL5aRnL1WMlTwUg+ykVyzM0qkruiqcVQDgUE4jbIfqB3akz9j5/maZQD5z4iq/wMTF6XQIfPp1wsOOrXiUtuAwd/PR9w0D+dk95N8FW3BS7rFuEBaP9D5Yv7jg6PYdpGZmjrNjVEfCiEy/0hECw30IcWLyEQLnxrNEWaYw60fpIpwCtKhgAvKFgBvZ9eBNydXAPcmWIQHC8x72ZW3muB8vjP4w/QESX7L9TGJy82HTGxzA7FwTK+R736krRfXb1IULVIdGRkOAggqHtI+nqILLTnLe/50ruHE709hzG/y2DNfUXY8Guar+1ayzbUYehTgMm80HcxpONzN99jOo2QpaDEmpoR8Moj7ag6Dg8Qh6i1j9gBOhEJB//54NJyIA8ua6APCkx+PCjIM4vRUniWggNm2QNBnmIHvGV2BcAWU6uA25Lq5XN3ZBcT7XEoTdpXoshY1dfwAlqj00z6Fo/LM7/A2u3Xr5FzkXwv5uPAO/gsvcMR1z1csd0IsPN3p7jizdhPGY4ehNnfU5wdr3b4KqTXcpT2UYijRwEG/Agy9FcA/bwu08kLFiV2jXXKhXYyQp/S6/Qsrmm8Od7CTtNtsNDwng4K/vPTYeXO0UGlh0NLTY4OCtrUeEbezEcpJr0gGIzcQoDXjPa6n4ZcX8Ns97ZJKsJ02Le6GPhgju/IyMdiwzinUg7DJ8c3DF29g9X5RYCfryvFxUvt8SuqRNN7BlzknxjVbd4bUyqx9CdGtCgqOt3NyC+tuE7efvVszPljWmBq14Hy2lz/w/oMR19B3xFxwH04KHiODiw8G1bunQ0sah0NLgx2OCgAoxPTKATr0Br1N3mmSSAiR9YTPbb+B9H0Q2egtfBfjM/hfM/qNSI7CwtGwhoYtcBVHFHdwxT5SYOitzvVFWxaIrSSXN296UJpT7V4ehNqgCcxZncSX21fcYT0v/Rq5OsuEtRxAq9kbFX7VeDSW2/4Ok+hB+okatB4zgYG19HQ8p0NK+fZwHLraFjpxcnQgoijQcEJDkwP3SJvjh7nnSQJKxTEuPqgRtbDMKP64brszpPpazkoV299zya5+SnEY3SVn7MD84FrH+/trdSSbL3NXeZzSEW6fmyyR++c1givtrNAYrrbzGlWV1g7pbb1i+Sep1tqeKBWJ/rju9Dj64EcX2E/FMON8RNSyGjxHA4OXH6TgeU3GFZuxAc2GxgA4oBzvI7C07TqgRbXn5HruzmS6UztfqZZV0Ni8DTWGC0ZSbv2NQwPLMWF7Bx/9al7217GKBq8TvW3zkR134up2dtb+yzHNBf6EihN/Y1mpG25tOpFclewNoqpHopHtmL9Cf2pkvVCNt4YH8HN0T/MuHEcHgw4zYWW12BwuW+aCyy9MxdcaGswtBDhbHBpgLNhQY+Mtb6b5u7yqTkQ09/5u7xYYRIamuGa7GQvAfy01qyk3b4cc+BNgJrvsnz92NRHu1P3bodiLmJJup6uHqsT92unQP5eO1Lbe02uvgRY8O4jvt6uwimr7UZD0r5kwhppr2VR2p+PhKuCZi9yuiEXeRgfqWOwGXqLFiNOw8GBguO44PIZDC03bk0GljwaDC06NxoUGMDj4eWbAwQDCS3E5ISwEAvePoepO4Omd45gKeeV4oIQWc+ODk/4KEnJyVnDUG7eg2s9WJooD0xHdg5C1RctrrK/xXn745G9vXimtxejXBVBdtd2CaK6jp4haVcufdumWSPtv4qNjZWJjTy1b4VZT1TrTouEl/rkcaJK24/IQp+CTtM93AB9AhcoLkNEAT6jYcFxYGB5TYaV+0aDy22TYUGRGw0MfuhwYLDH02GBChEJBjNnQXUKM73Um9HrMBNdcS3tcW8cLjpFNlYiNvZqambA0RAhr8WV125zfrNN23t3ZdaufkhRfakrTNp3eeb+bnXIb2bpehTjwjq2q5gKw/pCMYslQxkrSaeWxW1aMTI9/RiiXoWGIKvH1BD9Aw7RQ9iguWlONHAHiXBwC4locB+VaHAzpXi5n1Q4kHNSYaP8l0mi6+3WqfEbPY2f6Gn+Rv+zmPqgNya1vB0ijor1vWzJ12sGvHwoeKutL83ZH/8XZ3lvsM9h+jiCpk9ybJW9/bmdm5b5ehPhwYdIUVX2thmSXz6doJS8mgNwUDnOrIdZNv7L9sjJqHH9nz/Pc2gqO4yfoRusBgH3mA0IN8MR4WgzBByNRkKv2A0CVqZY1Bj7aX6wIt80fJ+3ASQ9zuDpc4AUU0/0ZpSmV/fh6a2Rl5x9wuB9e1/PwurSnK3E5b3tfe/jLO/HnrO34QP9A1t3d0FneaTFNBeaIizq7+ed4h4tE1ZEldnNN0hOySQ75qfim7Z03/HJdS7HuaPZJSYmzNvb49xVfkdq6meeA06+ibBWA+E+wzFAA60XD0pkqOWpO0yJ798Ilj6H8PQ2gYWjp+JTevh/cBfeCjZCYnaSQmtySriZe0GWXmsr7A92yFtPN0/mZB/nT/QKZNmRPwJMeCDBLDDSHqA/zT25k30TYXQf0YU+Cqu0l2usvUzMzEgOezl0zlu6tXsxTl2tc/JxWqC6RpA33haPFFX0cU4BDh6ueXCDaSCQSK14KQAIprEhGqTCqd8pPD3PoeqHEkmP5igVPiQrMFKCRur24WmOW2BxaiBq3M3/UbZIYekb8Mq7AJzEl6BD6xuy3j7Uh/kmx/WpttQocXnfW+58iLErtZdtJK2GkaGczZbJgkvOipn0Tts62PHnPLOutTj2t1DK88kG+ZQnjwsVsb9kWXsbbYiHYrJ5udjmARCiDEVdN4kwu+sUon7HMP3V/wRKns3S6Y5hEEZMzlDa7RU1moPPEc69KqvS9VqYsgeX9nj7f0QfIaLeEHjpfQBQ5BsQ5HUIaoAuxtPAre7ybvXlB0vk6yDn5HHL2t7bPcQW+iOq1j6mMXJJLJK22msMJaW9VlJy2MicvbD4d6Fbxwosuo+h6Y2kNnEfQ/z3LKiZq9kQEOEH0zgoRZQRyrpfoBXVPYnrI7+3E6rH7tiK9k4ukxKTn7TbsycpRseymrx94mwRTkj2mRRT7wjA+F6AKPMTMBK7hZ6kl3GUvHHp5HNtjVGmmXqouT+bAAd2SS6twVBYTNrsMxSSx/aBOGsuH1wX4M11IKJ+qUiSrSIs7ltHKg44gJifKSEyRmF/eurbOruM/iVo01fHRp6SyYbiYI2cv4R9F6ft61afBtKebPuUVf0EsL0zQMX2AhyJXSYHk+eVyRHVUHyK0PJJlLC/Cou8PQVyWWJNhFfbR6BJMqnN2rOzbTSSs8cODitqhaf2xKigR9ahI0nYrxiTOxnQhf8+A3Obg/GZuk+Q7b1pUv2wpNTP52tyErII156ZPCUWVe2AoxkNT3VVRvVRRPZSMGJ9h6Cq7Q4kjT1DkBTkpxUnmIST/eCu5CTJ+iqv3r2zZyzgRYjVkcAC32zGySVLU96WPVNB+RiKrGwYnYa1I7KmKdkB1RZVXmny9S3I6B7eSeBqNTUO1mgeKKnRDHBhJ6mXApDWzUNUNCn7KUW+G67RPHHtfuqGAElbBe0kLS2Qj+tXk6zHwmRf7BP3jLS8oz6OGUnLe7epGDK/CJDEzoGo6mEbI1clN/VCUXk6cO7I9E2Qq5/SAp8CuZ+pyZfKY4Ta30OE1f1DlvkjrtYOBrk0ctKs9uxZCppKionJLNvMxDWM5IxvFtR+uJp2oLYiR/VbkHcOeNpLg3snjQaCAxhuhGQt8DDdK9YCb21PBqa4NXdQWLSREpR2u91OQ2mDK9tc3OtRFKxO7amLS1l7ZYHs7xQmLJWdw1HW1VJcQ8kWLma4uAkoy/vO9uX9P1Xds3WqBR4E2Nw/aJ0vwmrtXTIUPHLpe9OtkpOWlDIVFaikkU8qjZxTav3Vlm2jwMaWmZycNY1YF2JRkXB9dp5y0puWdAyKHkZW2sc6BwxQ4myGAAoyMzpUK9wY3R6iwLenGg0FOwXyLUrIA6aOefLQ+ynji5GTkxUV2lTyAmdjPDzVFZeaaY+L+th9Zu/hriyM9bGZfQOS1oiJ69nr6hqE1/GR/UmK8lL2V5y3Z1MV0m6/hvZotzF5wJ4EmDAEF9tDVMVo8EckLTMV2ZNntjmJ2KCl1yklNmuG0oYdM2m/kp3cdSzM5KtgXiQ/1Ro5aOWe3QrFwDTZfdy4iGS/s5f5Gaiqg28KCNM4aPDgRYJYjQEAgCKmRk8tBRqirwMlqr61/jhZI1flaS7aQYnJSUq7Vs1VDzDtU5Grt7Kc/Vio7h1tee9KpH1bzLuKscwvggxIXKpiKSkssHQ2x3IcfRSs7ctMgzwS97KystbS78z5+hNkxH/4ojsIrraDoFJ7Fo0HWyRnHUNZm0UjU+FaUXIaEwicBYwPPzFBh0tQAoK/wPByIw/fw4likZGViZVcdTSrxLEPnZYlBK6zofgaBn/PlOtGeW5vYjqqrL1PXuV1QCVdjCPhazQDMHjvyVaMFw05miKIcXFDj4KMHN4IZoZumCCtO4irS807pK3L8Yw+aG7fUydvziYmZ22Xy7cVn59iv6vT9nKrQTRlU2Gy3D7hwhHXz2SQPJJpJB12EtsiXvCUwagEsY5iOZ4iIYoYYWSKZoa4AWMRgSwOhkGhkBOVLxvkL0ZNsjSCRoGBAQAACCCCGCAiAAAAACTuwHhhjwHXf4e/srSNS3BYPbMLRWsw//j53vR6GCg6upfvgHRu3yMfHWOkryGnpWOvD29oTOYKVF5LOHa0K7NFeDyjN9vw1u/mf8DxcGrFJnYQrnrbe5oXgtfykt7+t3ID0Vkr4wZFx1Xj5oae8WMiBn1/+cvTNn3JMZeNXtqoo11WEwJ0Q25zsFlFg5ZHeIz1XPyB/vDbjHyftf4MnQfoPbhufIu8B9v13ssZtMG3pwONl+K20wCZHPzP2eCPyUSd9TftGCrrgMsM6LjHfTXuqBl9cQ59fpi4tIrcSjBM+ozR1qPcef0bi/9temF12eAlTEwToTYIzc1O79rS3R78topekDce5i/HL0jq61YHUUJ3fTzhjM1n18yjzEHoj+lb5GiXXof7Tj4r0hYL+i99jmD8Dj81bZBi/AGenePR7i5OTfSUzYalrV+c7g19+l4CL+4ct7JZlSfb0Lz2ZfJz0FqCGMApXtD0SWQ/Et4UeaR+n2nEXVomdWn+LfOHH2VAsGOndljTc+LBNu56VOlhyifi9pB2+O05w8SnTH8x7t20EncXj52+LQN1mk+NMg+03ikA9BeZDJCvguInOt6ELKMny578+vvleD2CP3EaM7+ETkSHYqtrvcGtutdDHDEferdc0Ycze1BFND2atDMOkGm8HjH3veanf0MNYRcJV/7X5MO0fhvANpp2mckUmzh55vyFdOaHvFz7PjB4XLjn/W805/Deb11x/n0SxeoT9iURek2C2974E8Sjv9H6o+Fe468R/lCMOxhoLhsrfJbonLJ5dte1nAIZ7V277Gr08Q/vGdx6IOI56rbqVZj2KVkwobD4a7lRK99+t5OGu+BELlsDfO1Z7evlNIPtZxXzuiZ9A2YVOEM+fN2FTP9WeXEJeLRSp6E5UIzjfRlHTvMejQ2QZw9fyM5fVifTfyx42jxo4Xcobtfq47dxvZP033PHCvQI+PXDGyjHiPzGXoPiV8AUB3h/5nr3y9Fca7Pzy/CN/wxvXh28Bje0vFbPQPQT8qOB9QfCp3GYJ+Eg53PPblMOezgvsizvpNvdrtl1MnGe5E24f1aAqxFs3nMdfeOVbDCH+HZ3o3hW7K6cu3unfswHg9OmPpvRgF2KPDPf+d421u5V50Y4MIKFaX4MQay/VTb9IRtDSH91X61a/1hemgOinkaHVpjmN/iRV7uvprW2XqrJXesV/GU1jn2fPNYvJ/80jNF9tjc7bG3aXgg3o1nse4x2zbTZtp9RVrPmPsYZLTyTw+PUC30STQpMD+Un3WscfZx/3DO4yD2Lx3K9ZaS7iIBm7WMqxT33jwk+L5QVV9hiUA88Pha4PEfdGftt7OqDuR+C6efjsLkPVl+3p1r9Y32VoqiDzrBxUFODxkxP4+esSqtqkMbHX73rjTLkmmae7yij2YtBHnMxH8g0g74f/wA3OqgecZBjllg8cuLwimvltu5nUi8zplmcGNyASSr/yrRBzubgV4kd6bkG7YzL8QyzzlXvDjgWEV7Yjpaz4xrVFdOKiw7FQ3+fvXddjn2LHfcV5Ses+6Zgz1bDPl6jvoDpdajEELmrzyAAqjWp8huE7EX0gAqT+8OumFytpYeG+geLA6YMAT+0UaOFvXXa+BcPr/o73zcA8mfihyn94xpZsdjUhJUL1obl9he7BO9BPTEZW6IjRv3MrmsDMPqtWvjE4/7Wpk3WaJ+qt00H79vEkAyezHqeUV9svoMh0DTxc/vz2tTPzhnWNeCu+UXldH5ZM7Y8axf/2qLX+B7yN644L+l8V/Nb8mKeEv3vMOt9lsAO99/mrowHcU8GeRfss9HqBnj8uMz/9W/XvBfDjsmD+eoj86euX876AW1Hkyv8Vg39fLj9evBgRElG2NMqDbx2JH4YcjK9GT1xyyC6b6aLZXbqbsYy0rinL61eNlqzMn4NrZOPxq/2/ErMJBTb9sB7z932XaL3KON/Ts712i193r1+M2e1jiR/pk97qvuaOYPDOqOOnq3Xx6YvO0fbR3XfvnFo/6X81cD5RXpFoOZAZIyEy7+MOv7wfwt9JEf8iH4vTesQ4eSeOo2GU2jzGqPz6aoNNQPzrtygxXf/T3BZq7DcPgT9+LwIfWbSOK91aHzrWJpGuE1jo8WtP2f8cBPL62PmmUcySvalAZzW7/YZch3eXPZFTmA8AG9F6w7CjMemcfefTT/Tvu8WF+q9TT0Q+8XwcH37FqXRBvkOyrmaFv190YxfhUYD8/2MPJrPeTbGOT8FDZ9ooR0zeafMNpTPd3DjafFlBHk10H4CUlwaxO1+Z1/arUn7X6cRx2Vj45Vs4WjsTFymbghTl3X/yLan+bXixYxeHOxM9yHvOkeej+hGbdpe52m6a7CGe7rC+ERRGlruNG126O8pT1mZjUPvB1Gx+4qOcQFE6/q9Eq3T0slw72B0F3HYTpNrhbOjUny5bZzGhZnArkssfCxc6GOeWGHhr7T2jPUm3zvN4HrRj45Ml0V9LvT6CnZU/CAdr79m9u3MZtB4uf3ahmC4z4LTG37vf9k73ju/hN+j83nF44gOQiOvZ/LygoE72FYONBAKvYi7iMB+xat/tt7j4GNPzFzXqyPTfRbi917zv/bMx7f2WU1akHkC1jCS/qtEsRFLH3UOhtHiM001DmYO9F2buj5ktLonOEjGpjMz8pnrmdO48NZxZNtfD24+Vve/ax5ty0E1/2Ud55vuIU8OZTlP4vqFdFv1HMuMhXjf9aeUpSSPHJry3DPFx52Gif7LOvdhCzWz46lxt07XRqW8IP6K+WtLSnjMTm3aMul5raGVJ+437aYsB5nGA0Hh1ZZrYSTCbXzHlMLvJJwmn1GexYB5OMHEp/kiolvpsO9O43Mw+1YQylZkwEO/drd1F/Kr3esXV6zgI5+AjgPHAJ1DDSGcGzlN7kpyRyvXxnE/7fv05rBv8wOrvvBG8Lznb/j/e7Xa97CNZSdGG93M/exyd7G9DAw82Kcxns6DpG+wtYn3nubZHYih5W7xGUvdNia0DAVm+Z1Oo/n4v2hCMSdmHUOzh99oE6NMumd9nq7vNeiwhElj6UDOUMxd3hXcUwzERZoOW/6rMwjIS1YOgjka/R+I3B/JvcH5nkn4cltFH+rO5ahPE8in07cyl58oP5T77MiGDsTQl+2ZD5bs0C3cOPojInxlJrwDMLTVAWcCrkoO5RyAAQytwK1MZRrzAzI3cc6Wj2MWQodGf4j7hemzic7b/R8n9jfujE/LvxB5tG6h1Szixd7vzrL7mRk9x1B/4rj4CZyaZKdlsxndGbQntmGU7n30dNncI93xGNJU1WW4np1MNA53bXl2PO7zviclj/qU6hqNHTINNaK8wblawL1GRpTi843GuhpZY3wyJnuoA2S03hT7eSz5Gzx7zUWzl960lX/MDlWJAREMwv9dvXpIraZVn2NAC5Bj9A76C9JzKPbzzmlEPxqBD1rw3lz7I/uI5+l2NFQX+b2vuuet1sg8jO0dFE2LUJzH9gOMRrpM9KIKa7BMeXQyCPQdVXwo+Y6MMWoP17SVGk3xnl1fwWntZ3NGBMwznnEbh9vlGoT/pa0q1pD3k3zW+XXvvB5Pu5FhOEPVge2dpbyr9/asd12RGaHFoD8hwOPwvxPMHe3XM/xqn77bDQQ+Eus7uYhS4+Le2wnf/H3p0wBvRj6Pd9PQXnMGo6l9UOtrVF4xaxAdHooPBg7L3TEyEL63ZwITle+fdjAte30sGK4CY3f+mYPmToE1Ny/C18H5R9PiL+vn8vm4d4Hk3sfrUAvRx7n2+4R49naXxZiOxGjQayHcH/l3Ti/upKRmkQu8V8Mzmfb1T+InbNRQ8M/wIbpvCJ/dZcgZ3lgsYH1W8J3pPMvRety6z23VGPyX0+PimeZ+xgHoDC3gy7GxPtc4kC/cOl713payVmaJo2Iwfaz/6L5yUsLBAOOHryevmfv1MN5tlpycG04th9OwGQRwRhLpYJe3EDuGoz6++uqpBj9RMYd7k4u/sFzvydd38AU9VPxgql98jDCP9RjnOLkNNC6883+N7AQ5om/TsnOY2oIDDs16tOA6gWfoLtJufA3ATzWftb/5/Uy9t4bh2Fqse8gD5yF8yG0zjVnwtqt4/fexno8u/7dZXARm3+Ta8U16O8vHk1/PDo5dnCD8Wael3+CdLUcZXvYV5Tr726WT0DXajK//uM2MxnZWq7diSqzjZ6Q35KX+rG6Hieca4CTgmWvOw5C7ol/vBfq1P5Z71ywTq8eCFxRvw3t0zPH86jiYezdeTQlyrTZ9/OvvrQadW7NyIKfO47/zV8v4iDSN75pshSFOlO2LIQ9WB6Iy3y82r6Uc2VrNQtqPiFuCKbjDh61eEXLsXJyDNzs40zh8pXmwzHoCjKf0D5Nnj62fVuziW/Z5nK4sHaA++cz57mWnxa6eVgba6Qbn+0vLkllgeVXl0AB1W4v7B1yfMhWIyjJU9cF/qTqth+j5OytWcinHLRb8qwLuHto/93vN8u7yDplxUc9eXnlwu91x4LMyNPkKtGlFj9CcjMi+xxyWtb+vnQZcLJ6v2W5DOnK8Pcm/o+8j6Qfp+FtXPdzXcvIb7WrtbPIQPhvShdZzbV0Kd7ny8jT/FvysGvMMwYLDvp6yVyttvGzhIcyu3Z+5r2DyW1a7lhlIMU+d1sSVgX3X/e+FxuMSnXPiZzbjalVnQCx5sf1dsl184nfeYKYt9zvf6IOR8NME+m06jFm0wtKQnnmFdxfSbZBqODRY44DTOLENKPzW1tfJr5kdO/YoUSBcuZ65N3csBYr9ed6Mhhldnp6ZNVQ9MwhPyT9wxI1uxg7GlV3u0cNJ/oPZuA17/FcfGTJtOriFCstNjVpPYWbMp+Ha92v1ELp5Uu+RuDXgV+tGox5JBAdBeCGP9+yfSdk21jvBNMufqOSrXf4cf/PidcLoY4R91L5BnTkgs85aMKn75K/mDvO+PfeQb33obsNsOrWdKZqI7YortmfID7cNsbrT/s/sxt0p/3jVz4baohqeYavCQZTLAn9DbIDMP4D0HNce4Eh8fabBnIVhy/wh+ATFsLUbtw21yTDFvcFn69Fe5zVQf3HTuOlljD070Dmu30HuM7b5VPXKpYrrCpaIpnWe7OVGKv+68omPDfbZDg7vwHQdOnDdIThvTpaWra/8Puf71rFXUv/E6h/E2nS4odf++3loNNLMq6nltcXNi/+VX6TYPNNh33KHwOmI8fYvOZrKIPWjyebwaKZpcffR3yU5G3l7BDZr06y2eYNra86KM6SfK4UkMJhc1EDkb5r6jWdFl1hPfB9YWZ3UioXsrgTaDnTb6RP/t7iNf7+Z8XiVPwxVuSxMq2WxgzujfJfBqecxKutbWPyMwTOIb7lXm3CXtpaGdg3dpxVDVxj5WX/LQ4h+v3C3WYH9LRn+2PaZBXkGczRrGUDitfehqnL/BdfcFw0ZWuse4sMLns/VHoZ94vs8+95z+toTr88uXKoONu/CXDXYXHRmSq1lr2a79vDa/eRwbSdAD3yWuedWluXTss5BPuGkoznvcl83Pkvz//HTOB2im3G/xzvU2JkaDSL+5dJjiYz2IbFDS5NPAUi607o/g8rrk9vmyWEK8CyhDunLRFoOHD8oNOeODQ0X0+8n/+4j/B7SydT3X2ZQeRXGeZwPWkcffT1vBy21ySZ0v1F4FtbPquH5gjUf3H1O4/INM2CI4xwFv0/9s+w1PfmgO97M+7181gvtLx3QtIblaM+0/e38TcJdHk2m39ln0Ux7/BkzOniZ92xRoP4Jr++rnRj3B2gHsw899i6TI2NeS26IbxHvfvEaRP01cC9mHYgsuu1uQ8WbDLg2eHvM9MG3VfPzKGNAj2YaX3crZfRG0bheVhB85aIGouwdL50vrXifjRgDs3usw6/QSdanPdp0StocfprwXwLZp+UPsjM58o9gLvM3BKOMvN8rPdHjB+eZGW99Oll+mjeu+fLsZkIW7EbA5xbywbOangbtyFl+OdePLrhrpeudBrg5bHgMDp/v9jP7l3nnNBA96Jh/tvegt+zjheHZsl6969gSyL3yKS0kbVnZn9+wP6Xun2RlP0XTFIah/aKLI6YcBPl9cCej6DX7a1Lj3dYZ8bjr/o9jxf5YOwfVOlrZfML0aorPKKxheBrNkHvZO+KwDwy9MyxOduzjXx6SvZW/tjaR/OVB30HdM3/OfNasO2ReVwjvIxJKc6p0wiCGHk2ksTQGx4/JTl62v31AN0Mmb0Cqxra1Vs1pZXpotZ81HgB8oXEO3fcAqPty9jKwDNz+xM+mb1A3S6P5poEyjtbRzj5Y1j+7ZcilfIb5issQVxmnY3L9G/Onc443/WDFPVR3WPbq2/AxXPW6auBlQuxIeYvXtsgoL6Y3Duez+68Vx9b2zsFw2kKhS+o32nGU5Q3G98xlxIucfGWfi14v5PRvLrWp+AzyzlR2cAcxeA3tDa67Wzmq0kZ5GeXm3NOzpNvzR4/llr3PvDmI1wOI69ewfOryfJjl6E7McvO9EhuuDuYOKXMv4LmPfkY6wix9zvVIRi8AOsYl+ka31CaTnwMtx5D8J4T6sOwGzbRL89F3P2n0y26DND9T/6/6BPI1/APjnlG2d+FnZMHxtLiHfomg1g8bf10fS6OVNDX4PrK9FnGFCd843Rja6oGpbcT7NfHsnclMeLJ7ENifWL7Gy0DAN7FgEOkcncwfWgZ8zjObzxyC2u001ldHHRH1G1Kc4OgrkvUV+oGht0IdtpHtjIFsTx+7gPHx77E6UMxTpwHSK6w+P7FJV9MsGA/NbhTV9IPgfxb5R2RN2M3ksBnrPg8K+30cNvBlRec4zTRJtLdyEC7/1JW2LL9tKLGJyRP+OY35M1hiMoeHJexP8/l71CdPNF3h9ozOZ+xsOis3v+RmWh/rGbpbeF9r7SS+5v4lV12hbGtPJh/7Z8u6K4xrZRtINgZRrk0zjCE12T5tzGAPcQxOz5BT9qfCd13nv3nVpAc/0XX74KVB4MMHxLYZ7pp5MJw98x+mBujjIdPGuPBDbL6SfEX4jOLJP8QGsY+LMTzwbmj55LLJcQPzj/UqWx55/Dl31e0s47cUCc8q066Pmsxno7pI+qZwHnhakTh+xDrJIb78wKM2rsnAcPY4nmCOb7VcC+k5YVtOwsdWMJ+0oSsXrZeHC/2M5TUo0X4maIinJdA58GvS5og+gzk/0Ws7wK9pL7nXZ7h5M+ozdsO8H2i8aX7nNfB5+duE9bLgmKY3xde2ylDT/Ow709GAvGXz8+8+leNsfQ666T7aEJIlxKD81R38KuF+Cvv+rGhqEPlX+9XgSNirnR4F/Dv7w0901TjSNs/RgGM9pj3K5K1PSEcrbuTdd89CJGC3L92rKTwTiYFr34N4LM0WP+abLF2pTWkapuW/ap1WHsXPy3vixTcEGwex02ieqOgzFT6W4U3PLXNDo6UeTOQc9qF9uZGLw8bJVyu3GgO6f+odw+yGO7j2G6ojTss5B4+PXP9NqGPIvXPVcVk8Y7UMvzlnVqYt4Lajbuu/9Xlgq7XL0NOow5pfgO5ip/DZbfrSQwhvSH++7SHvLB2H56R9gzBf2ax49dC96C8n7sSP/TjI57blQdiW4+nYntEo5UGAp+9eZGxc0LWcY8xnnn3e8bAASxRvj/hDbbDdZVtDfINKb0n6OIR/hwwPEbfG9lGT3aCdYXVwko+/H3zlvk68D8iLnJDaUp0aB/yl1eKyVfDbedi9thHaUdtbxvHqtYdhE5nw3sxyXIhzxxFMx5zG9wmmvTfF9Ky5fVNoa+RuWtcKH5s+OwvnaC7h0oDGxBb2Xe3OzQiehRiDmpzWPktdAy3jnzRP2+QxJrM3Q9fQx7R3mcf9sC/p23XNcd7TYhzgfm3x+DN3mrGHQ+Nt4hn4b9juOzLNaavX+7wl285qvYo7mAB/6JDzxPEh0H03EAs2IzAwS+wg+Gw8WmRt2gKX+S+hgXHUpq2XIHkb6ed7+yi/AZ6W7Go8pp9pi97Im1Rx9YA1D/zNv9l880H2Gcc5n4Z6VOPpZqnRsBqOXyf5objzu9xLmS6zZfLfMfOPx+4ac3+vy0g++/Ir2jnquemunWbs/5fvasBeJaZvNMn1mDpu1YY9bZ267pl3Z/7EPJczUe7V/lfT29qtP2WPMFwDXNWeqtan9bXrCbrh2B89dqr5Vq/Ax26cb5FuvtJMZsulV3vW0n8N3Aeg3bzFoBuRkzkFaqswjOlZQH78KGTUqRUGgCkuVvxu5WPbsEqvReOrJiKzlwzOX3Uw8O2KOIzL48qRyCfJaWga52DnlepYd2wMTZ2Fd9/vcBU+ERBea6DRylUqnhG5v7oM6e+alTPmOH2yswx+nDy7rREn9S8d02BIe3aIF9r4T0gfl3a0Zh+j/7AIfvh808yX4Uqw3x1nm+jhB/k+fNaf4ZhLEAwj2hav3U+NS7b9c8U/L2ui7wjLjiczt9B/SPnV0/qtr23gKLsS/Vps6xNQf7Qehj4Y7ES2+WaG2Hutj2Ow7EXTDgcRPmPaPYzDOcNbgPYqHpzfrBzIMV7FGfxrU8strK0X0ynMmYY4g4zRyiemS8IvVsrfH/AYy0mM06h3eNug+kwYXQaY3oLzLoJbQ8LF6BToVVjHdaElr9FPe9P72Tpi6m5rcv0M6S+4Xc/sXmdEWsYPGGY8lj/Cz/vsrqjDXvRO/n/j33VdLUPOnmluEmJglxctPfZhlvCYl0Pt5DAjI5gyeY6389Ny/Ir5wM4ntNzrCjvrjuzWqEte2V/OCzpQm7722eXjwE71l6g+PRnzW4MgVtPcNxj1HeK9xoEMnj9nk07oLcDhT8Ljvvmre2jAt06iP6APgDwFf0vtWtFoa5h6uXSS2fKeSyfuDvlFiGmdt8YB/WdR4o5Vvrw8dX2NsJdnTsJ5IteLW6aBwJSP1r5HUzminvfncfUPv/7o1V9LLnMLf+aM/Uw2dJVW+V2FNkHB4/QSXnNc4rSZ6RfW5aEfj5WNx+TVumNrKxt7NpSp9rjlEDvOK7h8pbiz5AuTv3RmejlNoZP2DAru8G/7P7Z0+1YAReRaU2L2RpfuP8fravltPNesn74MeJ8Zr2m0jsYnLsHgZnEPFX88ze8K3v0HpZewY9kD35XneDkLqxPXzC4dt+X+K7sS729v4zF0Wpd2XxTWBAj0Q++tUOMCMQoB+WdiaC/vBa0O6D9jEOOXGu4os6VpGp2ljdPQHcz1RTn2r2dsBMZZw+wDKTImtyRTr27VWplrZCRfDpvY5YzF0ybWReIN0NXQT02e6snN29x9dyi9DjKOHnzM4527wBd3fs2m89Lr6UmG8c8a/LFtfMJZnffu7vjp1o82Zz7/x1mm1238e7JY9GeNm14uFnfjjXS+uc+/98c7GINpY6QposSzdwMQHwyy6sHySdE3rmOmOryzqzLPGxfnrACCZ/y/uLrMf/wbCMaQ7Xi5p+0Xc1/qrxo0a2IZh2u+W6OZLbBpxZXrjOaybfhVaZAVEFOoHi2kq+zSmxLDWxvTcmLwGfNzV+zhanvVz4L/zn1Gazi1aUx3mu8q/zPq1HAY2hnOsJ/JQ51xBKm95BIYnTt83Lg1n1ma0D//IRScWg8D5Wcfb6/tz34/4Nmw0/zNBIvY2WS8S/75VVT1rawv0p0yHUi9+QRoFNflTIs/4GJY7qTZ+pS3Z3/Bm7wf4Fiva0GnybtmGdbgtVp5a+AfhTyA+H/1/CQ4LQxgWqwl0us7pNH1rp5GlquHHf2G3BV9coMcDX/aG1LDs9PJd1/zPaLLcf3Mgv8e32h7Xaocv/ifhtnms8yamH+2KDxr+8zvaVPq19/KrOiazro06kjEedutP3Qzwe2n4+l1c2j1aXBLPhd9Y4bKveEix4jYNu153SBXyll9fq3y9Pb/OMjPZcGn6VmtWy/LerS54KDf5C/sz1UeQsHdP69TTiwrA7ea562OO2vvuaxd51x1ac3WDJDR6iZzY95Nq7j9TCH9Ku0XfBs27cLh4RTEaZmbSOxiitsoHTzoNLQe/rJf8PNPDdM2ArcUp4nb8d3zs8qgZyV5p+ful9nXXNCP8ZP5HBultp1Fr+BdivZ9n4NNqzCQjb7F+EvNBk+jpsl3pY7g0bnSN+qz5u/vi+yqGLOVH0ZvVx31frC8Bncdnwz/dV5Z4P2Gc8nWn5Jh89cvExg21Q54ZWDmf2XmfL4V9Kt8nrK+mkxt3yrwXHsr9g0k84XHYhbruqp9CZb/vjcXof2SdWa5Ytk2FHf0AKe3Y7xIzrcYO75rHLx2q6ObteBORt3S6NMoHXcD//dw2VPtLev7ql++dKelyFXKP2zkLebjJvGHP30ppsP5yQiDkjT57GHbot8M18xHfdPSZ/BoW2YuY3OLtde0rOUumLlOd3sANWq6HvU9ixqlHdXnlLh/vhXN49hqrNJe34rhV/nqZ1m5dgKKV/q/sm0byL/qY/1MAP8qwX1UsTzA3Mp74a9mh6F82qPkXJ+1lB9ktd5Gzh6CjXdum2ZsIEb/DJ1wfbSJeZgzGsUZlO97ySQtZtNRfP25B2E3M2m0LNBylO59r859HNgr9xlA6jas+yjTvIfgW9f3wpC/gkWnLVdtz35461dSw/o1vgXBtPhrwbc5q6/5SZxqr36gfonxN6ln4NLPSa0AuVcc6vn1n8N1dvVUz/NfCY/op+AFjG+V2RWbr75fwPhXzuAG/rf6cbwA8677LVbnyHqOf7vprlpcGjClnpWSU9CQMTFX60/u4fu9noevXqnty7qvDPEsPgIUfrjMg+Wa3X8JT5N8DtKhFd2o9k8aBXvkfojabf535t+06dlPtODgw74W2qO5fwbRuJu7fN1It1qv4+aDP732E17sxf4yWfu5nn+h7nKH8bbXZMBddlkrvv1SOzH8i2ec+LHzDFaD+8dJ2OvHd4Wj8A37cZckVK1yC5h4AH/+FY1Zovxhobvaztp21raBlhKy1RqWOIsvN/1VeFjJ9wrdnVa8VsEJWuBD+578Vb99UfefUd2V3ivTBLidFY/FmZorwjVxvQL7jfojNa21ZUY5hq/HYfqFMp0YgVt4jEr7UZidcTO8ZreGRijAZRpZA/ly+kDZQ9VmcoD4K0/bdXfGGb3rf+1khlmMaZ8xb21bZ3X07j13frRL9jHX/03Cg5sm/ub6U2zRx12xngqd8Me+V9H7FcEnyQW9gMa5FSstwBztBK7htQ1Y8i6dU60sZX46LGeZq5qtZM7gwBz/ffdQ8aiK+66lltNddT4BtYo8xat7defn9gbUWsC/hfRUSdHRnAE+j0li2qsH79lNgtln1k1GcYIHjwG4TZy1+TbNPRrt1z+T8hj+V+ufn209eq86/+jCYZ1bvzWYTo5Ntl0ln54fN2ONsl5GHsucxc51aG/sKlXN+uyRrcLqK4lvpR9VuAkADwveuflGK3TZsput/x1ogcOSHBjcyx0ewPHVopvuP+YD+CZgvrsqfqXl9wA5K+N1tZ86J+6qHtaGbatuGPRZ+7RYcxD19OkrL4+mdSpyXO+f0C6hmbj/ozWb6vqwt0aMO2D00l0UzDNpLUPP2jSkubOsD+f/qP7yW5bzD/Opb1Jqk13FZoFirEDIQeJXcs96fQGxQuUgM6trwq705uxb9hl6BHu9ZnqVR5BsgOgrwhG73NtO+Cq6K5UcNt1nrGxV8FZst7LvZcU+1sAHuj8sXt7K9Fn98e8vdwt9Pg+7gwlnkFug5hxZ35KDcgrD9u5CfsLX3UfZNx8zsOwhPH7k/OT3Cj7N/DPyvB/7Et5rltv69HGavedw8ug1kVO8du6x2+kP8gFhk+wXWf39zzbJ1q5ykQeo2LwC+gJGjvw0o7tD7+fOT+rvWzZ92Ifen+mw+KrIZNA5tG/cr3h8DHBX0Fmb8IGRXYIFmH+D3njJ3fJzCemi/P77QjQuyuci3kCmrdETWLNm8uMx3qe/jJz/449+uRUESmNMA7cEZ38i9HvW8seQsilB7ivc3vp65Cxel3TKMF/wwK8sVg8A+hTKBuQs4QSmj4W+KtI7gOKyc1mKFA6tMqvJRdA/Nqo/NY8/OQD2ajRX/rG83xXrLsCUvgo/MGXkApQ+phv7AyxtYD2s4w2Mz3Puql95s8B/Paav7FSvphXWQdcfs/1pz5htIW0m/5/zLPqw0sc6HZ+dVd+YHJYmJk9zK1Yn7rs3Xb0PW38/9cDfOC1xKHh62gcjTFMQnhvP6ZTLgUv/WdemOTy1a8T+4nXMrXipqhv6AOdZmccYdsPONP/nfBW9gIlbNPvWyTTMh5azyriA9235ADNdhwbmdS3Pxfpu8fQ62rF+IRtIWN1PTrucmB4z2GN6VXsdvv8+3Le6fWrVLKwz8iSy2bBesdy6Zt0sFvTzCNanZ3k/UY4GPG27jtr19PNHcp7wvgmG93h8f5ugI1Quo2y8JxOm2fpda4ldxO0NcywT9Ss8XrFl7Co9ugKfP/jVEIYv7IrjnqHRd9ALeYin/j/DApg1i2BR91+SwxIeUJPwVfQr7X+AdUzevzrXij6Ne6WK7zWu2LU8du3s7V/RKdmquFVg/+sDvD4s36m3fyyv/o64HYX++qaF+n7wls0zG6hytSy1s7hTnYKvhB9L/a1rWeKg32rzLPc3tBa7glrrvAQ6xHu299TQaZJnjZwDr4AxhvFB1jDWPwrVtG3z9nef+A2orVgN/ywAjrS86js4e6/mQjhy/5A1VuKO3lb3DBOfwnYKV9X2W49NJNk5C8fNBQhLX6mh285Rxi9WxfTabcnrCp9a6vGaxgfwLll2cwYqfnCV2X+MdTtTHB9Q5IhyAeNmw2PktyKrIzj6lVstANrsconWqNpfw1stTBZzoeqX6lXtAynsWdMeV9pkL+UjLFmshvWvESbl5509yx5hhmf22v1lHNzbR/sHG74cL8F3LX2nI/urO5ci433r336Phd8+8jv0uV+VRg3+sV5bR66WdOFiGpt3c5r/ZZt/K3FYq3xGJ90hq0+deX6ymjth0D9tj3V0F6KwjNK99lk0vW+1/rNT9S/7Szp9a9v/Ckecod7/67b/utaunGfQ9CtzuKp5iSUtkZHr44x54cRikYfrUFzaNLjON3GeLPpnxhfhWsIZw31CussWclTBcYft/MIzF2KHCTR+zC96qvJZo2467pQSfYR6+orcL9gaGPou1HCRe8Wj1V1Wear02NVo/gPwKx2svDnaWeNfllvHqj/KbjqWX/I8YXeFW5YgcteK+FbCnzXMX4s6bOVH9SvzC6KbBGmPNf0sCkefZZYN1LhJYeFE+K9NT+bB8Fm+7evEfpF+Zdu/cc/1H8Pv+8KnuzyT7TTW990fmsDPYmUWCuVX+bbgCeTXIts3vZdltRK7TwO82WUJPHsZ3rahXxEnhVvxi+Buauh+hutehtxWwOarRvOnmLtCSt5VsgEbI7D/mhyW74q+YlxvMK51cQt8K1BwBOK3eqPIS7lbaRZf7VUpS9ryF/VfTOvFxMkETzXhrAF6vvUte89K3JwavQdIe2U3kFlLhsA5+de6r6pa1DdP/M9VnsWTE/cBxq5sLRb47HyEH+3GvErB9wYPYaQkY3ULYK6PdZkreyyPVbxntfJortZYfbEZsvMtF0jmVfyq8H6lPoH97EphPcDQV+5WhYONYrvhoq2mB+PvQ2b9EjnTrf8DiBSw/h8oZqFZrTf+FuvkWO8Kpg8xMvNMeL7J8AbOPz+a8NFE8J3We1WtXz0jffVUt+hXWa/ornPGFURcTAt8Y2F5AlQ+kPtBZq3+u7r9WAX3rkeelXkV4Z6oS9YZ3V82Wv+PoPC5P5eBPENOYQtuNtePszIQaKYpRzfj+FbP1E1oK/pVMCzc7K6YiRwBDAv6BYz9AQD3Vv2x+F0LB++qaf7S/MDuX5xeX3D71TdxxhWfFmB9V4K/V7VBrMSmVT9WaKaV/7Lsre91rER9rH9WP4uEaTf2yL4eO2ctWyo8L7mAZ/0qOn7F0PAwbFqkGgHqGn+5QLbVvJZ265MK3D9trTvgWBJBh08zvQbWef1kPS37CJS5/9L6/1CMtfG/FabM7CswuRmyy0gAX02TV+WjNriK1Y/l13AUywZ07XDcUfgmcjvte6OxepBM4Q/cqpMtszzqT4kAzLoVmsV6ifIfr7bjKsofkYpIhyjhWoJpjw9IPB+Wteq4DvmrxMevgvRbHbt19FrduGHlGauVQi+1/afqQEJiKlf8aU+RAbpC+r/3WD8NH+XIVZn2NjOIBLoaEcKyLb3XQdY37qynTvygXL+OR/VRf3ClAVPmRr1XPuTl/cfuznKfQIa38DMFS1r96ozXUkTGwcoPvYrZYuyOfv9lvirJTJLM+Mf1J7GHSz9wbyHLnqUHlvTTLgL1pwLquOKfNxAQ43CtAWUK1BaJi9Xzqf+hV93fgTzPn8a/vx33fv7//49UYDd3d3d3L4C7juE6SsxfzaCM7RLlCfYJ5wnEjHMqdZQ/+dBBbEQD5JuwIl/0SrCIfLKY8nVcIHgHqK5/sFofZQnRFFh1s9fGC5MU8yhn4AyPtRTil1LtBreNXCJtdHcHS1RfTFWNxY7IyOJOws+6FVCBNs3kKtBIriLN5KZFIzlOIaKEEkXahQso1goAgdV29+xhnmjxSmjE2R9r0SRnvf559kCBgjiyBJD/0tHNzTFYK5NX0GrJxSjwFZWr9UOI7V0p0fR4rL8nHT4dqu9dPqwP38Gs7xu65j50A8ERkxQ8s9Kv60amwzucyz6A6an+L1YY9bgQNvhIe5YyboKfUlppO5BVJHSpq7N7pe36ToF5NH42W2OPl0cJV9iztiUw8lkRIZc9E7msGchTmIHcKc5C6GDLRsiiXiY3ILLc7p2+zaPG19sXjQA75S2bHGRs1TO/GJDJDRyglW1dwbjIRCsFXCWK6+0qY3tPMiS9HqkwjzrU3sPgYf7D2mFbAjI+uPPMRPBCI/IX8X7Kt6qZOXmHtNk/nEABlvreOAkUwlcqceI1epaLl2kLvDnp5ZRPYGmqkqhUnr51t/usghWLnUEiuMcFeXMcFJDprGMhEB4cxRgECH8Vc3C3fjWQfCWbUCb1IplZC3RCqUK7gwpJnSpn7+QnBrfIiv56SMFjccts3zWyGrlcq+Ls47BhSTMMfCUlpe81+I52qb6W77Ahgq24z8BIkEN+GkT5LjUw32Amu4esN8BPAcK6uJ0aU2PYhZdqqrmkk4LDfoGOhbh1WhVuvbhjgXl5VTQCrvoV4a1gX14Nvtq14KteC25TuxhMIO2aMGhWyWq7gYaCEpkmYx/1x3U5dzdInZufJFyKpXwzmvIjzeWP8gJe3bNJtlBMAw+BDrtLiLK+QzGqCn/OpW5S8BKE5f0BrLenuHi4OoV8pw7lr9zUfMOUiHPIYr8D2R/sCWeLXVf/aQh1o2cpAwWlc0qoNRdtZU06BPTu7KYU+VysqPEyVeJP8kndhFbISbMeMLhp1oKPWlWR71KsDyLTLQdZIbTYrEtNeVNvcX9MYXY2w5k7MZG8aeUDq9d3/aGbxiKWrIv8IRkHWKIcW9/nCtzD+HIndjmcBT4CBqbSriGlw4U0OPjKTs81TKndAwizQNYXzhbjsMmrVGxy2vlo53qWgCmBYszSxcFOg9/FueKbXgccc2rCN6cenFPd4JxTC35rnj90P9UMFliiIdCwEbJRsth30YkUU1/kuHqkuKNctqMa4MyjhiZcq4V8RVkyt+GP7+KKOCOriB2jjNOx2fAQXGzAnx9ZPwjDEa409zB3lJeAzO8KYNhxOoYEBnAIdIbeABrtGrTmnqJWeCzDU1dX17OkqwwdXOGdooAOCSu2+4aLCfmDF2ole4WmRHGtubo3pgV44xPIH6EeQDH4Hfm0YK7y/MCmrXAxRNfcTVRC9SZqPRPk6onWdDZ5526J63ZM3V25zNxc3bgXomq9qivDn1bK/yMSuxVBpn09vYSr0XAUs1fb3+sLe6Q+vo3a/qVucsQBgLT1Bx1iTsEnfQbUbJeAy+4fuDJlf3ia44dVmClm2IRvMhf9sc2CjPxO0RF2aZTnQ5m3gATZYy90qvBDJpAbKkE4iUKkBieR5OD4MIlBjmITBBKlRYqrd1ITpeyDCEPPwUz1mTCin+2Ifrd5FfdMuLk7tpPhnTyKpsFHu3d9i0YeiyqfnVM+Uc4JSpbbV87+Xo2vFqKtxDOY0Q6BJegUhq5+QLrtEXThfYWtxL00Z79oG4O1LRqc44ZYNXt1jKd5GzwT+uiPTeS/gr0NtxfUesJ6fTWaL9WJa8viS5m3vr+xezyZ19H3kCjc7yjkfUURjgfk4HpCD64X5KCGnpCDCX1EEYDmEHFf0ALvIUXWGznC/igyRZRmbRtI8PI0aG1nUfNcy48IE/ftbIUyj7J58D0h8mfLgt/abr68auVaFGLkXxKKfLab8n9wQJChmP1dHZmCuN1mbVwR42SYsYUXwYH6hScRR0DL7g946Z2F7fizzxV3/KgLHUfU4qSNaQNEOuSK3DRy+7dtRefs2G/dvRrTS5YraNiHD0PTfE6o5HVBIYfjifDgbzsQzt55UAu344DstvOgiI6EsdEj7JP5TMXiOHJ8d7kielwl1TV3666pK0enFtjy9I2DMzYpOIsWwf/tXZPJx1W1NJcvt0N+kI2Hq6x0wZ1FLen69GLqCVgS+wBVc2dADPAayADvFjnJm6xTxR9Vdwyfi5M2LvExboNPSi/90am3zUzFmXmXNumydst8c7Yekq/pTHgQ4Wk3EFrXcCKQ0XAgPNUF3qhxM7ybnm5vc3/21NXl9WTxm7a5I60NndEV7XNuhC+aaTKc3Ef7vLy2sqmTUuS/4ZQ/hJIWe4iVtMFTTcK+SCFjiJD0Cnz1nQEwv28oG3xMXaVqqTAPsBGTiEXnWzU3OAa5o7Nmdg8FHvGuxilZJMnZo4TdHY0GOprOyMlqJEC42AxNhI/NSGgdo5FADpuBwICKTo+Hk6GJQ/rWeCKe7QRvi31xMFVh9W6uLlUVkSDlYayArui63pxc0XawMwP+pkM+CrK7gCu32xbkqt0SXT6cjspTzmAHocW+Cprg05GtL0xB/BqPYmQ9CHbkN6AdnkOZ4GXmJm9PqUuDhCwe3N+HzEpndPUi66qVGbjYTSvfNPXqondHq0yrWEIZ0zvSeelfNCD/konwLpiYB+96eXCvGAm1XTARyFswEbru6krTGi9vzeIc14zB454zbvywOf7TGcdH/L3xMtfiU52puFSHHzWp+hsxpiu+psXJ1RWaqq/lBHLHJ/LLwAt4b9XKR1FWvuVZweF2yhfaQfnK1FjbU8wAbzXp+kPa4h1PdzgjPM0ITEteG6lin7WnWfu70Fnpi0xe5PbaHDCvaafSReU4M1OoMLwNuupcNSPXgpnwrJcI13qB8CwXCZ+B5RIhghYMCIZIOZ/T2T6XYxV6Ha5Cb8NdCX3e2rn2UdTHY7Yo/qaMnwSwjnulCvv6nmoUuMWdIlWfI4b0SRVt35Wre1tizdc/H4/9IpflGHyUQa/Kj+MpP2hn5Sposatsvf1lbfBXial3rcJXqbv8BhGF92A2eBy8zMOZ6r6zBY526+nwwzxVxK0B73NuKr/Vq727Lj/wZbUUwrOrO+Fq150cOZc6c29/40GN9qwbDM+CAfmVS4RbtUh4VYRjNcuEGqyYkBHSuxnJVzsNx7J0C9wq6ARwy8YZcMO6DfDWuQfeWen2R14Ydxy+Y4j++t6qiJDyU3lNnJ27dLVUFn4JpeC+wsFwZcGj8ol6VK5i/nqILLazWKmqWu7auBAJ039IQ/wHNMP//HnerVT3mL033j4xzOOHssO0n8GjfOB70lBPVPISsfax4OOvhB4Ch+lSe50PgzAFZp5qsroF5CwgUHbWQm3P1ppsvXqxtPQ2fp43D6LpbbN3eZy7x7vlMHiplQJQuZWPccY+rjDXxk3I+Gt5/Lk72sfV8bN1qt7RbUVOboEd0OWSHCKKry8R5t1To8G3FOjvo44WUx/TxT5bEQFsPyY+JGlnMktPHJJoEpDx9ILhZqpB4Eo7HA4kNPOaIZ+3eIjiarvLGN7VXa4yaNwpUvRyn1dzJPok+K0aXLnwiOXjTywgb1oB+dPJgpfJOJXjgtdsV4hYUDo20+A4Qz9fUZPdNXOOrzIrll6JEPQraYVv4Iz2BaLE7gXMZDdMX+dl1jsRbipL/qdaHWNylqapp4DZvacvs5NPjgfx9NYZ/GTLafDSKgURTooHY/tWYhv/fW3kaD3iHBAFEBNUPXgpv1yUJftT4dsN1ckb1bLWBMHbgCiQ8KHxmECwGQqylenRuUMkQd0d0GNfiRn6y7yS4umnwsrMnhw7bxeaVbin4aPBj348nAbtdBgq9WOqzp9Z8vmOCwJHpzB4YxOZuP2R6AXj4DhCPl+hOpM7zV9Z5qBn5h3AmrsHNcNbZpA0hl1CZEXZWOfUp15InqKEPsoVT5/mJyWujPu5At86JP42I39Tt/g1Gy7CV9Rl+OZi1yM9F+9YotDrrXkdRiZAcDO9Ii84HSJOL+8kC7cv9XVFffqufNV9jKnD19p+Su5EETojKh2auI5d0gRvpUZWtJVXqwwxWahH0axOQTsGXotryPTgPk9HF9qL/OGzPI0bibV7UIr6y4yHBmyyy4PXGB2dxYYO8maVpiemcg5R/9LnuXi10ivbMjMwPbUMhaswqX9SpQY0Nyn4oxPICYn4NVIqNOAWeBaETdmCGHwvkxNvc+s9w8AtnnUspZSfzYfkax6SGzVtR41i5Xa8BBl7O1X2yuaI/F3olNz/4BQ47dmHlNnnR4G0v0IyDFXzY/uHKKsD1TDQbrFm0/14itavMplLxojpK1UirvJF95w7ylxE2heDon/Bu7zLi1mPhbEVZeQ2a1e5qUWApzhd/cRK7Shfdv8J9DwdKu8ELnD6MF9zV/gzHAkPnRJr0EIuwlyEWDigBdebFDLRu3dMFXQvUjviC6YxXHwYKvTP1XwqjJC8QOMpIYPhkMgd30mRKZ4wWfiCsbHAUVzG6Xm/06tz9tIFxg1As4vCe9YmukBt71Ri9Dk1boR796DFdpqnpfMZNSAPziQ5fcUK7SFy3DJ/cfw0dbEWBs3f51nsJN8ix3gYMh8MD60it1GAiYWRFdDe9ZAPBSPAUU6u1vIeFPj5udPd9uAl4c10RA7ahvCgd7BGz5PrPWtdvxoLs5HVCsNm7vFqrKer/Vi4mshxuWynpK8lCRLFVeghfqbSOG6HGuNoM87SUiKqPR049a3DpkPWrgVFrLNeDoTnyHmnxRMqSv+jB3meO8bj0JW4y4xW2N2IKOTSlpU/CK1eQg6jBHUVrLWH8Gkj1VUb1f0MH+dZ5iDdSHysLRvW5DLAU6K01nihvTd8mI2vOesp+SdaAXmOzQE6UDbH9IHq8r6upYG2YsfPVoCluPEt2Bpfq73xzWEeanBkx1Ma4GufHpKQp/GM3Gk9JSNpPxYMa9oM76MoTdz74U5wOFTSb0Hm3f08S/HoaZro45l2pbE9CWu3xqI+1De5dAh6qcbTW13C3inRxJMGNU/kV/keNbvTNWX4OGgg0YTHhLhSwzvPXubfNFNT12L0NM8i9/iWN8S7tBE+7CcA95zymh0r08aCkVLKJb0UcBBRWylkex8SBK3MnRFk05c5U9ZTgdxu9xLHEZd/dw55Ze3ZWyTVj/4S13WmMu4LH7ffy+NPdWH8V8Sns7pBcMqrDGs+JUfjITkWwVOiYQ3oUmZdyJqiSYlx9HGa50fO3dWN2MyVO+E6AL8dU5u6EJ9k58+Opj9LfGMN/hYmihM/N5oeie7vi1sZGKx9kJFTuYZM/rJkfopV2lPA7k4E6Pm61V82GJa4xq+0GW71ZPjnlIK3cqVAEVZGgjkgReuzR9tSd4YLvsvHyLEFXswHAOdEk9vtdpsBHFsE1McLN5M+6zK1Cj8353tf7rjHP43vXNhd2cdqql1XsOW6fiffBVz5rd7JW9kWeOWVABeO1z4mPuufCilo3AwfSTRY+UNXLjnP3bjP3r27L8oVwPg28yYSnE9Dop5rU/Zyr8LflHTB43qzp71/cxW+lNzcBOAFs2JiU+TzAZFvdrFwmKgrvBsRmgAN3nHFFDbjQ7CReIqIvlv1GKDgqVpf5a9yqdG0IOB1FK4jEqOgNIYQS0+j1/VjQFvzrKCN26Atx+Z11UtTYM6Tt+6IrWVH8vP7nS+P2/3+cb33/T8Wtjt+1d0VR/GIpQGB287VKXBbuwZ+i6fhtnge7tY2B3pQXg0Ago8Jw7CMW2Ir1Kbtg/oOXwKWS87zU9R3r23a4q/dSpx4WuPL28rovG4NE/+9YXphHa8fxmH6FYoM2MJVuJai5rc0UfyMNPd+LGZ8dIKPGt95qrefI8M5L5wEBy7OymVjsOW+9EuFv0BVrfM+b6fa4iaCdbSkuJU4ihrhU9D8ru4RwC1NsRR8tbXrBGgV+Y5sNTAKHIQUV9tBhOkdaOiQ1IW9FvyWUALPNCtoA7NBNqJaQfWJHe7Whl2L+3S/9+EGge/L5vhbbZxw/GxeymnZLNhwBhzwWrYBCNy1cw4c19ZJ0HlCRAJkOzYiDxo5RyOlSdlL2cDRrQoj/tcG6oNzpL4Yh+hjzLC8sfDfh2fBTpzK9OFOnQ9HbrjwIMmC3rcG36yruZooi/+pML6l8I7T6viJ77/G3T7p74un7bH9ds7Cd9kP2tRyzVSQiZWzFHwEjwsAzrIipveiQRPPawV+aOOb6e5X7Cof4m1xMO/nnQEoeCnW6WhnWkHaDAwDZD8BMcb3pLtU3ltTsAjRNIauUauogXOmyU8hVpYNbFvANy1STfu3XB49zt49JiF84zeOWsn2WrgDBhDgtSzaAPDaNgIGuGnZCLhr3zIAz7ZlkINdK2CFNU0AZBJpAsozaYC3jt7liZYmZ2ve1K6Ywot9i3YUmjIvfjzgw4LFeHcjyH9hp8Cu3CJOwkvzZC5Iiorjwzvuq4hR44SstQ8EFLuungFxDhbEhpGjYgLwlqisr2St6Y1+BLEjCggPTzsKfJK0NNSqXP6hWM9LA/9wFvuHE6RDUmBCIzvHz7BJXAupwzfR5N/ftVXoEx3amQIDcXmc0vhBY1CeXYWbAadlE+Aq2C68dl3hK9YW7hUq1i7csmoXhmfXA1DRuhEAErs2YGTla+7mYWxlwtKRQ/tiirA3urJ3rifUkcvkMhyZPMeO8F67kqviobwTMOmifTuXzXNgnWIMNRNNvl0TzABfgco6i8pRoWiLpFoPZK1Fc8Nlz7UQRITM9Dzv8I4TN95RinkZxcUouC4sevTiTZ0PP374MCEG8ufhyq55kAqsa6tGFlbVVDon7/JPVVI3qVBytwFVOAah5ZTzwPE56MOhjmRexBSF/ozZ6i7msxTZUbLeXmM24jpIVGfrNzq8x+X2WLvdMQHVCWJRX6XaJs3eNRQwPqdigg/y3tBx1Al6tFVpHBvn+KWu7xNRwP4OlfRjloiXAkw7kh36T318e0BDZ8s0Y3398FXsjrQi3NaWuZO2aWmVkyssTYEFzzq8iNkix+oJEw++kfniGI0XbgF4YNs39YNBef7byOHAhHt35A87OqoxPg1ThFDfWiWuscbT3XE/3h23y8URVDj6IHbRAG8UjtiAHqBZguLBwQh9b0CbPUZJ0LLzaLJT3a/ButBrcXw83+PP7bax4WaxyoBxLBhXT4FOeZapArfrUhC3DTGFc/zUeMdFjXnoOORu8PtOSx/X+Zh4MckRXYfak7qVYfpYhlHvQjw6WqXU70a1PrgaZnZHFWrHxF07ZaWtmuXt2qkLwrMSKx7FC0xdG6L/xXFabEPzL4hJnNi27cGuYPcllXpw5s1bMHK4b+AB38Wr0GCX/HGiL6j8MRirEOWnicIV8NDfurbdyyitTohrfMriHqyqNHoc9ca/aoPHRYdfvHE29nykmn/bdLzYavB56Yas7myiAdrWPiZ32i3IAhhMGd/tNBl7p6Gt3Y7h0tTMznKUkbHJ+TH+3tDxzeEc54TB46UyeDy0xfAhVdDeL9X0bJyR51q8OxaJtLOf/eZ6bgX4c7VJqNN9Wj2vNIvskizYLilv19hOabs+JYs1N1DDx8vCkNz8bo3Pu8gxehg2Pm8cA/Ivgv8uzCLtwa3puwgdOnClzYMdO5wYsQA3FuvcTa2ZCQ/q8XAdKKHzpI+eM/RyHpYCDnXCYItsjYFubJHoXods38p6bHtVia6nXxUifSzy6W9xnlanA736+kmREB2q5Oh6mLO+vxERwOZTgkaCxetOxn1Ga+POsYPH2XJ1qKXV4tjxtS0uj3ad73G7BKdxqowbvVechf2eqomLmAy81uH6VolmNwte3elu6FB4Of9KPHpbnSgW2Bcr49ZsuO1QXz2/l/4GnlU4UfEyJq874/IthF3ojriwrNiFTZsu7Nlz4EmZt0h84C74Rt7cZM3KZVYvBmA/BNwnTOxBfJCTn3kjcZQttqc4Pb0FRoKfQzC4plnBT6hdmHtjirQjvpa98lbtmMfrcrb3tqMBvE3IAoXD0ZawvBtMxBoLHW+6bexdHh8MPv4k8ecEP6qNH9bG/dUbdzuUeII2Ymzs60xQvu2z8WKUfFcPgk2dqlDqWIVHD1M0Orvz/D9VrpOAFXsjbVov3O4b2/qYq8KJjy1+nKw8Lo3Odu+N0PveALW8L/HfWch6nfWT6ScocX6a+OGsfgk89i4Al51ja6CA3EKQrqec9/NxPKYL3/ky2xLNfZRk63tkPFit/cPT+TYzDFSoo7sZMS3vZ1ApQPf6p2R0rRVGbfD2coWdgXYIvOOeMu6LzvhHadxHkeOnzVFc44axsmfDZPzXIt2rENUONcj1IzujP+HxPKyx6W+cVR8xynXCVjM2XrZbblvbL3HZ2k64CPxrMaPtjM//8ng9jBwzKC/cgpXqvZs+55WUOW+JDe/tq/DeXN+12tKs8toUyhKH8p08lD+VUiZ/3InK6UmDlzdLsl7LBO6nLF/vsyf5mLW/D1xuj0E3ibSihdg9+aHRo8G/L2Z7D5uqYEJi8rrmc1eY4oZbQeOBKm5fNtl3rka4d0myfYpE+mrBoJdFLp1OFOt8p2A/hEVjw7mx2XYnbcF3VBeFbx0ucVljydue/oVxDs/HMH7Mu3At2IVTl+5CM+cuIlFOrHjAiwEnpJVC9gkpeF2PD9DoVW/aL6ISDITjyEhwF5mUt+TAnMVH5ytCP6+h8fAjDw9+NtOpRXKfNd7mnxhJj8VJ63ofnLlDwbOg6f3lq+xTPQescm6S/v591QWJu1ZehQxMTirCpTOpi6VNGBF+r5LKcWtR/rohcWLzDevcSYqNoQXTT4xFi5tjb7rVvRTY763Ei7UyMkUfjCMV9jB2qN64xuVfENOSXZhVfRefOx0ubIjAg/NCFtgVF8N95Lp27nm1KPjZfIJS/pVK+WEw5P8Jrdl4wbJeQNBg3wC1dQ4c0mTXkB67hhBCQC8CIfLBIsgvBg40IvFGgpebl7LCjOU8UJ/kd0Ys2qzxTpXEYdVX7/K3E3ziYH3xDtjH4LF6YxrDfDfOVTuMFFzfHUUqe4wyQ8m0FR7K5N5RwUzHxIjoxQORDAJSQzAC6AH0x2kVyuJXh1GcmpianaChqMGDhy1u/CwMyt/O6Cw98Y7WyzievQweqocxI/LGLeQOg9brxalQJ+5M4MN/IHZ3dWTyxxmrJRoJheQ7KwfcRgWBm6YmxYBb5iTDbTxguJEEC84VaERWJhNqwUi4y9HSVajI/mED1dVajewOOAD1dZenqFMsBe0SYBscj1SoCbo6fLQTR4Sck0/yY7xaVcp3h0mTbryC7DCMTcwcRqQA/iIQRE60c13JdKjLFMF3gpIC9T0PnuSbtLDuNnSh7cfkOAIFDjC1VGhjWiEp0aQiwsukItKDSSXkSikyAziS1tVqjKM9ZU8WqbaTqxvh4pDFBJzXpRFKel8XNkIv/OLxLnz1Dly8GvUXo0IvtmT5MKIBN/57cEc+jBEfN8b7YKdWuuGUb0ODcg4alNSPYKnq1iBB09UlgOK6Biesn/z8fOfEwrVW1M7QyLytJozILkhNT6k6O4qXBiz2HTifvYEGUtwQryPXs6BdaqWgvYJtwU3TDvhSIGWo6tNMc39I6LYKfK8sNGDiC7sYYFAHw458GHegsWCe7M2lR0WacNrM7bzQ1tjlijBQuFtQSQkJSlqPyZOLyYwnFpHbSSUE5G5iCgFyI56TDxmWGj9rdaoz9utMq7gWwjYsD8P48C923+7iVeu9Joqe+4jy3MEEjqtn4ba6L8jkujK57eP2Ea1mwXt8ZJ5i/voGK7cIoMLuCMxj11C1dgemoMLewBLWNQQZvQZEAO4HZNYGFFpJgjrKVNlBdNEdx9yImpko9wWkzv5iJ3nbBIIe5y1ngYOHAQreypL1X3WxxK8U5gHIYoIH4tK4VpzaZ9tMHrygY9UcnYqb+96J9JsQS9xSn70fKgy9zVXZ4Ygu3A3IhEdk5EbjGTE60yFpigEAjCeWESgWkZFHuZTcDHPhSTAGXIYH51KYq3/rvGLDVVrmXLcObq2pfkrdZSPXycGx5a59MI7JLDhOj81Tzl/3iRb7G7z0HoG67RFQsR0Cq7c/oF57A1JjT2Ap61Yg6eoaqEQEIUREMnxErZCARLWQaAAy22XmHvOQYinpfYlaGWkxITe1lDCAcikxwMNUDElNVl1gZW6Olgn3/f8mNxMKCcntZVMB70rGJEKVTIWWErKDAWbOMCNPVW+SJ2hl3CElJreQNUPhZjsUbrEbEwqjWTMmJeoXE5IR8tJKiUmZgVOLSYaoF5IddExJ1BVdJuutuQXkBsiEdBrD1TUE/BxFxFITdORzpJgEbq4aCxhKuGZkSERs0Zg0sZhIcFohYeADztUcIKWujvTLMRrkPCVD4Vc1FxbQ8KgmJJsTNRl9yAcq6jdprZQqtLvc3OjQMa5p3W9FGS6Cx+RiNyIXeWeWTAmKSIoEB1DQMCI/Z4mmrb03Qo4pAOBSNQdciieCn4VQHqV08yOnor9QkaH9BWzOJ+7wS4OaV1O2Xqx09/dkrzDECl+XlOFlOST3oglRT7mEwFK9kJBXSsohTy0lG9AwJEJSfyZYdXeQ3C9WNQB4OmcAd+rp8CShlycdMQldyCx1nfTVa9Jbh6kqO0q6JezuOmzDF+VB3ujv8kmIpEdjyj5LVPdcp8Bf85jFcaMKP2Yt+DUjAVwMh+RaMSGnaplws8qEGFIrIQ2KUEbISCkkZKQQJWSlFRMGTSwlBTy1kHRIx5DAqNl+i2aWCatSLCDGPY7R6fTMAD/rNLDhUUAnXyqauZBS0H2YjN7jBHWalQ/nsn9Ii3gLDU2boSLpnxpRb6aMPRVo7rdMXRyMtTT4hRmrzHrwX1Av/7JBr0i4VAgJf0qZcOyUAqIBSoXkY4nFpOSpxUQCtUwJSxNb32KrcY8WEJD7foxMDAULp6oZ4GqeBY4G4nCpIJQrFTER/dCUnajT7gJG9xgzvc+sCf+TJ/kiwc7QVdvhZ50K/06hP3mpQn17e59GBw/PYmUZ/1TmnnPRsEx4VIgJbwIR4UwnEI6VnkKIMLGUkJtWShZgoHE6t4yo146nr8PnEpObMbzqJsPRPA8czVxJaSfpOmb0Zc5WJydVaX/hkUu8jw9e5IMCOY+0mHolSNcjSaKoPWfuUy+vjDVf744zCh+fkvhOHe3iGfH4pSihX8WsnEj4IxwadZgwQJGHEJEkFZKSCRvMLyZLaXxTMCIlWo17HN8kJSVXU8lcuDrN40AR0s6JnIwelAMzdYIuewcPLDlyipufFyJcUipiJCp6lJxNcaRKFSt0z2KNz2dL45AtPGH0uCmNY9cb9zuDY3zw9fVumYwXATniWolrjxIcu1Mf1bPUpcJBgp4vurq6lROKhCd5eNDAwSWAcB91kKB75GECCaSTCVdLKCEEJJ18GFFSGSEzrZSMQGB2GQHBszXi3BIiiIm7A30sEjJy9NRUVY0Ar8Ip4FM+ENz8w6HlSk0/Sf/JiZr6y3nrIDqw4KDl/abHrjHpMPRFSJCvaNBdFklJSEdBQj+Mras7JEx7ehBPVc+TqPofRaKjIqSkSxZ3+r0YKp4K40vhTtQZPU4qHOOVLGxf+Or6uVHPk0UOPquE3Lce2a869LrUHtKn/nxuFmp1vVOvH6IQ8bv/sW49XQn6O+tIEfU6XWavGtrwgMGDIGBwnwcYOLgRhwhHQvoAAgJCzJQyotiUUvIzBEKETARihGyEQlI+SikpI4Uo+WBaMTHgiaWkR+r8QnJ1t9lqbglpYWYJ0XE+RreEnF9GRF4lM3IrGRKS9NPpmAqvohHgVjgHHO0TwZ2GWL6EtPTzoKe01WfQWm9Bd31Q5yD5Tf7oj/JGUlSbtOqrIcfXIUYhxB6fEqn3UVRtAy2qtoV+Dk8PlJiKeEoEGfuhRxQvomxrjfa25fj6SvjaOGaxjn+KihbT+GIKFbfzvPxaZomDSQI+LYh2pbq8qKcBoW5FmPQwxiYrsR/GpsntLtKKFV41Sb6eRSvtTikh33ngwW8WaPCeBxo8ONGGCBM+hPzoJORJIELeFKLkTSkkZwIxcoxmIRmseimJkG4RWVIpueDEUhJCSR3FItImxRLyeH4ZcZ3g7HJsbpE6v5Dc6DQahsqK5sKzrHwYOBRRiCsZEUUxfQdd9Re010OozZ5CJULEU7LaXqPm96I9xy8JUj6qROjVmHO5OYh9n44maYscWy/k2Hqix9fWDzW6Hkhx9TyGp+8xRP1PYuqBFlcP1Nj6IEfYtpAjin+N5n6O1feBgStg0MDxWuP4n8ET1N5urdn4tExE9onm0BdiA91JL+dbiEE/o2xSf6Vt+s6BvchvLgaLN+Bh5cNhblwOE1MUVMND85ydl/v4uPxIhoEnnZAczWJSweeCKNcMBQtULyZJLRgE4NRCAYT5haRHbC+qJQRRdcbxHbUSAnJHsYTc5haR+05PvYyIPO0yUmJS4VQ0APjU+WfDoYRSznRk8yEmovs4Lb2HZmrrKh88UKkdZmzEadYAnzPHeKKlRNJLRbJe3Wl7hruFWhy1lGlkROQI+1Ni9UGLrLAXanx90qTszZorvgV6e7FR3buxtnhgra6MM+5O8EoXOM5JnOObvsW0B2RVbbNNbJ6rhB7az4RkjwK8+pId0ZvsbISg0uc7sUWGy3Zju72ZnUnw7V8rLDtEgZqen0WDnXIalLKuBQTB2XfbT4XLMhyTLSkYCsNSLiTHUuaXkdvsInLfUi0hUS0sIiNnFxIYkzudnoIpedWMhVvZEHB1DgKX8pHgS0QwRzKqeVFSz4Ggmn5jnjpNlPotZ6+DMIP9JG12lzK8/wjlRR4I6XD05zTnilz1lSqY7I0xFbRYu2dKatoy9T1ba/Dx+GSJX4gb45DANjQng3Gc0Rb4eaYnvob5+LNLRLszjdg6UVzTn/Salt51WPSyxqXHcZ6vPtga9hIpyiwr23LZca4paGPQ+HzvjVHUD+s4vXGOzxMP/3Kun05kC/tKMaMGbvFkWUWPE6Jws4Uq5HADorCjs7JlnrlwbH4puaVcRs4vIiNHv5BcqqVkRoBT3RRwdJPQypeOaI6UxHMhp6TvnKduc656zJnrKGixb0ij4bgV3kgPiYQJrE/bV4Hq/oq0xRMvunSYePhLTMfLatNSzDgdixoPvJ1xQ94aXwS+8UziHS+FseOcL3g8EnjGEWVtn2eC82qVJe7lCHi14dyV7rB+ROf0J76nq/+UjgUodDRIptOZsLofqqLs2SNXrOGy9yJxZ5g4PbBw8TCMxBPzovD6L2nTfzNnLjx5cmFEBUxCMXXOg15gXlywrlgvKF+VLnpbkIW/sUvutyALPdh+KISMoaFtMhyjYyxIvVD4lIyFq2cuPG2T4WYeBw7FdMQU9KEnJZs011vUYwehPnuKTRrfedoCL4TnWNp6rs9a4Rt/u52VcnJyesq0fdPlilmmTM9dtJT6lHgsdi/wl8cdi2PMeGGD9yTwVEtvZpn4syDb04RnpzL8+lPe0qHqcoqOZmk++y6UwugzwXAkDASBoPDykMTsOYSPxQ6aunGIEQMEACCAACCAAAIIEIAEAAAAOZz+ZVU10QAQ/tWxTqv+kmW/7B4LMNFhAoypDKves0X1k+qbV8XH5cpDNPRo9fXw/AFa3Kqvmz1Xrxn4qtHEMvV+cPvaqEhNdMoaQIOhtm4aw8Ow+h2UfuyCzw4gO6FMXkC6DHj7zMdxGJthzcrZ6iyA4///MiRL+fnH5C9qh5vSmRVkHHXWX6V2NTpUdq+4jIZoVU0H6ntpWuJPner///N5VXYqlycAywSedY+HJU31+eUwE3581YfvJPeoIKNmEz6pv0L+FNWuOnIA9Kv8mhXja9c0xY529vkyjFahfaTqosWvNP04+6fQriUfAfGuv2V4AKrbRrfiB/Vil2CzV07/X9StyDuFjZZhDRzge1VdgFfV9BUXA4DZVtC3JD1WufUa9dSztUc1n105MGHT0Dom1l5LTc8+FhhuK/CqP8ZSzK2S+Ko8a9s2btlfcN+wrENoGyl+AKXiAMumd6j7H94Y5zZFHZUNv031TqWfinK6ai2AfFUO1lUt/Are/T/wQ5gDnH8by9ccyj0hH3V0K5m/l8ryHzSNDN3UXqamMmfUOM/+oGM22qpOI3zA/Wsz1b5feeAf8aOzYbeKh+IbTxX1YsgBQP+DvGPf/2vVzDBVf4PWXAWyLD5PC9mqOFWpOoLR+lh7JVwDePx7Dwuhn8XUfHhx1K8MzX3ntQrPB6jcAqYdN05y1sy3gES+XysnzkrQ8X+70t4tGN0E6h/3T4/mVfWmrPvPr0AdIB9vlXRV1bfymCKymkDM4hHbx/zfymumyi6AlddGPl5j+4hImyfse5IlYuNhoDsubvrnXaG8BWIsTQfcnXNv3vZMT/vVXVV/fFg97Uxkr0XuEWxl1rdPhnn7Er0W/izwAUCjAuAIv7I0Px72nYOs6dNLcRiy6/9qyveFNpXeinzA7AEcF8izgDGv6tkqHHeAur3/o2kAoz/hbVp6j+3n/mp32suW9JouBSOTmAI52TjGkzP2UdK+z9J/+dXwXUvTvzcFf/4RvQD5GJOcd6f+/cRoZNqF/UiZjnjr90tDE49fFniVftV0dQOfgKG3LwD82MKxj2L8/yre6lnb+50ylkXvr6QPyEf36z+Vff9qT+Wt0h58ZMNthV9n8lW6qjMA9E+TA9BVy/VV44O+r8+KYd+zeyWy8ZnYnmcGxmrlETJX3pXszjgzXBTN69ycFLF5KCBTX0q+tQ8OP8S9Uf+C6b4rr539RmTaVQENP8MDYA4wZ+I2YA9jiZuv66azApqL7GlI1klFH2dFp/eer8qz7SloW73zWOuLr8xwvMM/jtnaVqJTbVR4hMYdtp5FW/epg3V9SvoU6Vmx6wD4A4hfgHKLC/7V8FFV3ZSav7PgDQM4xHgCSVfIrqeFh5a/F3AW4epVmc0+mX3dVecDuEZ0SvBMEq8N71LkBx7Ge1bfnspz8Mex+FOesw9u6Pz7sLvxH0v+vycrH+M7bx2AW69aYuXim86fcnIORGcKWmGa7HopPQ2c/+znXles/J5uGRXVV6PX/Gvzs3+vuAvcZmNMPlP6o0fiA8Cq9qz0U8Z8OAOAklrZnVWd/wf8quGt9n2V/6rR71OyFSiTYsCPArn/0zRdROwRiN9L+ALpHXYZQ48ZvF2v07i1PDtssEBLl20xix260XDD981uwIcJzDlpwl1jP1AV7kBy7mVC2bf/rJRXkUhfYfRbEWdZHVt34J89fyIcrpO1Lzr+wAOuz8pplqL3l3L9cqUnt09FB7bKu6YcLdHXHjocX7X6LapbQ2x2xxw7v34Tden63ySjsk0OQKBXwVc1t4PbYywovk21zz/XdWQNf2GKc5+8H96VOWxxxU6vAYTL9L1z7xrDhp6l+GtvLPDZPzvMZ819FZJL0+X/pmz58w1qKX+02KoS0qtiblvFvioLr95JRXsDgGuh++IH8cNqGmqXHeaKPO5c8402EPkMZFPhxpbkTQQp071rV/wUyc9oGB3BbAdoB9HL596r7U9dsVk6au3VmrGjs9//89zqWYCtWJzC2J0bugD5AHfAq8I5xMN38K+6F8CX2b36s+hSjBdV4mwFfQ/h87xWL/drd0VvVXq08L4Rw0dc9w5a5MfqVElfU+P+sLPLgy5GeVXX/59YX2XhIjoNirNV7S7nvUzvEblMlSuXzifOs/vz/YshfJnqHjqn79n+fRg1O9iacL6zPxFP7MqlRkUT6Tty5XUJeXr+WOtNaRH9PZhYdmDTLwfnyEDMspCtKwhs63i0x9LNT+ymH/Vjn0I+dWQ/HUOlPTmNx5eMoQMg7oreZ2l/34384HgHE1ywa3qZ1UdwZ8Du1/rNLbwqZ03uOOfZOEXJcYaPFD3/c1t8/6/hsXt7/+iSx71bnrMGi6dk362c48H6VQ4zZ+8m8FV4L/D0XZTlPpz6HiB254/FY5s5VHpqUw8A+rcq8dt+agSDLeb7Wq35nTmBOU9Tyv1An4Nn6SaFhcdJbuUUK/dSc4x5tbvanNvmvZ6N+PZQ48sf3u0sLINJnigQ8Cs5+6dYMYe+LOWjfgNzWelTPCSa743kYY23dJhpNN+uUsz9W6Z/uI+uBblToPySHwzceKX9C8fqyQegvD0p8w8ejt2hEw/6B/EzX8zVtPSeKukwbNvxahqj7DGKmT5B78hfxotjHrYF4LM4c9XVvv+UE/iscYv5/21UgMXgwT3A6Y+ObaU1lfT9n7FWmOn8Ad5L/qr2eanlrLKtqqZpVwC/6tqqzPZVGZ8VxS0vdqPnUSD9O16e+8WF+tRbuAvHzukj+CWa07P8mDyC8VmIucZZS0k/kvo4XHbTMP1sdLhXuO7s0nIvO+lEEdcPi+f2fMlW6eQtKHV1uMVNZXIrTrvv2nPIvkBqx878A09BdRp/Q0P3ofFPtKdtA/uvqoOt6jewp+H8cHBeAX0Lt29CT6kZgnlxUjaP0YzeWX21+wBA8Sq0gvmv9AVYZ5fGI3wPHhDzVfkk8KMtmlxjTpXUWOEu31X571+zeU91AIKpolM5eBUA2Yp8Fcmo8O72fn3oNfue07oFnDbbmsi4GOesObunKdrOH+Zd0HIez6vH8uTZeP//Jyzc4dZ+NuvfIxx08YyrfvzvNDikBHYnL9YLl4Yw5ztYuxx6w1UZGvr1hYpHObQrdPcAHq+x92p1r8IR98Tg+c/Vd21ql0O34EaXtUdgJoQ6W6CY9i24zPnEuc875v6BN0P0+QB0H/KqvJM78qv7tpLKYvxW7Y0mb+XBrjN4Kv8Ax2/6Sy8Q8L8+fUvpnUNSOJOAP43gdRZFCOt5t+Jf5d7luQfQ/F0t7L63r5bPl1/2nPqsokG/mJpMPuAAzr/K/U+WOW77D4Y/5oZ5LsdWfIs72LRrulL+IXO2foK/9v6XnCRuS2+Ufhbgj9xfGcRb00ymT6UydbTc5K7PkvVcupvih2anFNyP1bFUdlDPEtwgrQwCUwh+RWwOv/MDJ5e/XXYI+oQud6cZiga+Zb+HzxxWNPaSmnccz03yLB+thhjP6r1/gT80GhLZppf31XVaxjm11LnF/geeYZJf1f1R7lZ1v2rNI578WfOtjotw2PIdr2VqWsxc9d0UP/dj8fvO8GNHOTj1Z08sdqP4yfSM////T/0Bhd/rAxQfUyWcq3EPIo8Bz7oV7gJp9zZrF3g/pceXadPmbWWKWSC9gP5Me3zpaLnhIXelh6DQRMcHFxcu8aZlsE6kXej06/J6u72bdl/Gw5u7nt+ghdNi8JRPV3kdhy/f8I1n9iry8HlaKofnyma9+kmBxyNQ8Vx8/w/ytxpnjY98lrnMcg5VvG4fcBhX/d2QYcTiL/BF5+K8zr9tlOy07XesafgqeUCy5ln4QevRMqTuoP771Uxr1otfbZuA7fPJcOzs+7Jj8Eig+O4Uj1IGQK6Xm3xxFdCH7rVBwneyQv6fmh+t4b1T6XYOu/b/vM17YG0ie/oUfP7l+sXgLawVZP0d727Es91ZCMt/VbpXRweAtxK/Oxh4/7uI1riQHwYY/ur8sBLXg2IwuS5Y3fc171Oud0CIr/BF2k5HO2eITjv9nWR8jDJvGvbYGx/TW1YnK2cqTbzfiF4IzIt7py6Wj29l/WdS6UbaHop/gq9i/aqQDq+ZtJ01fChewGPW330Cg7CCfbZyXnulvqrzyprWz0bNypxaj9U+nV9wFmrv1x+ZQ8vel1wi4fgCpF/ZzHHnDb0v7eLDX9j1mHnBo8+KHD/A+wJ2EsewbXJW0tW4+jIqmR9t+jkBEa6FnxTGPV3znMfkjy7+Urmk5FdiWpxnV/1Xh1Ms0Tm0Z1LeA5S1y1xrw34IJ/9aC9jOgSJcpRoNnv+clgZJ1J3XEkZDTnB7B+zqLV3+mmKXd9TcF4tW3mveYrUc+WqP9jHKXMf+tav48y8uoY/9h5CD9cVWudoPl18m7Kuy5xzzkXKfNMAbEw7rYnJ2yO1bfqv+PcV7tLnO2Y/0oO2L2UO3Mb25AFTsPzCXMf8AFvD7Z310cxFWY91z4HWaD7NeA86qTqq0xShl31dWEHNghhvN40OorANTi5DF9pVzEu0bK26/Xit2LSvvnGz0BGVcRll8FqvLKK7V+QJ8/6qX7TxstA+qHoFcM+BpaRcb34gT7h/6z2HO4ZxK9IwUr3a94TDv0tF2LI+7yUmncfdh2QELOSGP/zYwvCt2OdYPF9N0ZG+x9oBq6K96sc2ez8Hf9Ro7uex/oOLHXul2ueo8a330/oqyKPlZw6v/fx2gQqaiyWjAYZqyCaPxr8PM8Czx7Y3eP+/RzNTX2jeJN3jcNNZ96PLSIkrcgTBSZn+z3BJAzt/47d3J+BjqKMJaUju7LE9ilxuGAGaTba/RejooeoffwKLI7VL/k+xZyQk/g55W+V3WDyAb2+zUVs7Sf/NfrgVqmriAeCFfGeLPbzMNWqFPjDdEztPoHa7Bg/37O9K98T1eTYvLGga+Beqol2fCyY8cvVeYfVrTb+UZZe8FSt+lZ+W1/jlP37HNZi2ovrH3rPB89fhUDAAxDiCeQ/L2pyKtqrJR0OaAeWKre8EVowPv4qk6ek67onxFPMb1MPh1WMd/vqz9N+TQfl6qbMdTAx8vEnEzEE7uvS+zm8SkY/VPInzeNOcIlD46Wt+V35XHx2TZ/X0Gt+NSVnUyUeNsecKWAOqrbp4mn2B/KuEOY7X3N9w8El8WTA3lLdc05D8J6cMsB5pOwirubN99Jxv+RXk+tnmHT9k1OPj77JSD37ZS4A3y+5TDpqVno2sB5A220yaDnZvWHh2eQ3NXRmxtejyMn/m7Szhs7jN4Wpj/mW3mLgHa0KtKx0M9V61YNpXmWUwXcLfVdGPJx+5VlGtJbzflrSW3dVnL0PSYFm9MjpPeXrb9PLu2akGvny3nSveR6Jwb9aPNwpjoGQfgmPy6QZgMB7beam11/84+01zS/TJjwyd4GOfNdhVzdG96foR4JmRb0T8ruqBoGtrz+yIcF3NOcZc6L3dBMjbebLc6oH/sGf46UXQZ23YmbfkBOnoNOC29PtPW1mauW7jxIQbOM+TT7mmKAf5MmKnEC42vE7mfWXPY3iHKf81ssWlXg3m05BhxloU1zCR/nFt8Y+5WsCNvSYz4Va8+vwQx19MfQxq4+Or1WL0udDuT12l6XlXYjnORFuUV9tK6CSDvEr/C8lWXRHvf5vwZdXKaN7HH3zBBR7iN45btp0PG7TDd6gxpz/z2ZTcSR7SzLYRdpvw1vJas3naOZfBZ20Fovyf990nPsumNSl5vrS3qTxD64BB/wRyEq0jpyU6jDP9aaNALgMWwJJ8Zat6Mm3cY9sVZL/jL+/2b0Vuk8WirGWHvmeth9v1YpW2CeTmB3+AcC+E09phflhU7c/4zadrsQa7gnVwaH1+nWxrj866vrb12bhriy7FthH/Z/V/NYmvt9WuxL5td8uv+MLRdx1k3azWxK4nosyxn7YNTB8daKIOJXyym9/KdvjnqMzOgfmkyrHFPPbBfRlLmEHEMfzPPO7qLdZJr5yVexlsH0Q3tFO6r4Q8FWuxHy2PmDquMYvYLyPfAPAHsmbHp0eSv67aHcDnPCHYTiiXxaLqDc9/981LWvac7jkqOU/8MZp/Ns+0dgADfCb7uSXLtxOXbX1yQ/jYZXCeNdsTe9gAuzWHwujby1qOBjqZ+9vAz4p21N+vIEGD6pk0A3IdwR9N200Dk16nLqvOL06yd8lHj8WVQ/yxnXSKwZaes/GqF/82w5Y0C2l+k58OscJogy5Yw/6vIC+Syh8NtjbYFPBb5BTcMZF63rCRpM3spajhIeT7MeiBsPPw/3rj9mjniMX4Jb4fa9/N2oQNh/2TmZeNg9VHE4vJh9M8tSZaF7P98eaP9x64hLj7kYY58kjakeJFJGdvdQO3PE2OaHmY9/4zepsOC+/8HoQ9DZkzr6mF5oQ7g2MyozabyWiiMi9F+DcHIkJx5q5znTvyOXGHy5LtH03o7f+S+IEeW3uzJjEYzDfD+3eeZ+zVpfCfLOwluJu/uHpDwG5OX4Hu5s/+/Vlu4VXpG6cmU3Y8Q1tteqZHxs6qPLlZ+IFq22bOnzZY0fBjwrLG1EPgX/+ykknoMWxffwax4cV94JPsZWg+33FhnQL79pr0slomQLvYHXj5m++OelJnZst/BvPlZz5w+w70hAEYqc1WO5op8/FkxbX1kJ8rNexnoyWm4+zK7zbi2FPCo4+255O/mNKDlfKTWtftjul1z6KLbQrV55Rnzlvaby2mATONh2RWc+Nuv3OKZack3vNiF1cdifOzgwc8bLt1x7ZcOngXrYkq2zPWPOS2y7hXjasC/XD4d7sHbcz+z4Tc/BVYgc3xErtdtpm8UTuEEr13OImcIIhW/fCyy2aM86t1kxkPWhwQI3Rt9rImZd3j3rzYZHh59sU7jCC9Th5zejn72IXnqt85o6OP9n7ycAr5Dvo7cs7WsB++1bLZsGRp/1+gf5nv09309UbUhYPR0JYRXjgwWP93kC8fiaRfR45oCK/oa7TTgtMRtRSjhIeDMZ/nVWgPzIcWkNmsLS+6+L8LaCMGCM/K8sst1+az2tC/fr9FIcuEwqA8etEMC/qhyCzXaFP371auLNtvcFTMGNH/0FiwfE2Ux4rnqfRe4poDAGrlEAP0gz49EKxlvjxeCHm+PqN6wcuIKe1s8PM5HNm5u2v+DnQzf2WX6qyJcUcSZPVNSFt8m8Kc3P2j5pynOATDavbv72wb3pPbY8d+teJvhknq/DHGi2xSvylV5/Lva7yZfBtuVNI/ZYxv5o3K8uwPq+Nl97N7SkEkinbnu0cI10O1RPz7GIG+d/m9FwHsE0VfHf9b1/u+m53ujz5Df52UwO6dW+NgBhdbos+0POB2UndfwIS273siie09mXBnubD7vw9rPRA1tHlxNw0dh8ONzb/Y9gLH5LdDbIZ6zcJYMpjk9ij1+veP+ATCtTGVo718PFJswpa+cMQcvNnFlTwLfz/BM56xHTlt846GeMP+zV3f9dLMLfMqwkX3zMjGGPOzqfrUmaGuOp7gNibv6/7HV2mVwNTJyVGcMn/R/GedqPUJ6aXsroI/bHnEoDRbrUBpzc9f3ZSocKlQd9jgEEcA8+8wxuNCnofR7suviCb975IKp07LLDn7LZ7cfazfOIeNLmO2jgYNi+3wCO3nXx2N2ohGvJIwygD07O75onS9fcEflMfCNMdfk9OiDYgyXU9fovGOS9zCMtIE/HvLT4LUV5sARhJWxG+4q0/clZHhufLvPza4DVKnPrLtWJIwe1z5Rsr5l/sQy86RcZ2taRWfHtTc4fIx9/Mtfd52S/A14I5N+atNLPGCjnz31g5WtLPvU62NrTvkwMk+odJLWYzKQZU5q1rcL7lPcy0drj54JY34s7kj0E8HHmzWHYYyn342inayHvfd0dTLzGP+OYG39dWtMPDKz9PXRYiQo+K78Ga4uG69Ho9F82kKwbVZYz/xlENaTx0Yy276/IcIwNNR3VzsmnAs7c7j6jga+XqbF/P9+zPshwByoa+gX3FYAuTldcvXz5qeEloXqK4qVoQ8t0fzvOet5510G2db0dvkt0Z9to7mbHneT22inD/z71htiZOYMzDEPHV6Idrk83UQrDtI06zOCC5umHrRrxyQVbOz9qGn1lS/nQFfTkfMpYyUMS8ECJn0HH1wr2Aj4Lto5JEwDRvtELA0Drz4sxAXj5up6DtOshX+5Ndz+7hlyGvHoFZh6J2MPNcuByBOaWMLwsXyr2fXGZYqYlWz/rBo34dBnzyH/GFt8OsTXTL9bzfjc+E2k3hPr7SZzWhgeupVvOI1U3eLd/sITA8PIzmLJp2j+8dB/Jr8rep6eRXrxHGhb6sCPBgB0QFzbTDv/pSdEXq2wq0Kn8XWnj0NTg91DznvV/T8omASGWfb1aMm4t6chXrNPnwTXKyJPSTPuKHrFuz/gf5VfxlxDyJi1It0e2R3P9i/ywk1Z6vLYaJCnTZ4tOWY8iL4OZEPjOjuGf263qUfV82sZ7l0kjTH2Bs55641tpzYW6fet/5N5GejfIKe1Bu4rkCWiv6ZEzdt2eZauh4FOx57fX8bhoy/6K1mMbP7jZpuNgDf9MDEM5nMM+iyagfIyyxfRb3fMjH4GvhkNjQjuDIitqeLBP32KT7/VT1ubtm3kzDKmS6+vdJstWvOZ/VXgly2h5ituZsFqlj7YvDNwZtm98yzr09I55IUUH9RWhdnRo2nsDe4X4Ww+yQC+AXXz/N6wZKulQCeaf14Bb+Avf8Fy28qpb5+zgtOfabADg1xhqoprEHqGf2YSI6E/ANTfvWWPnRc4Dev5+PnKE8JeEOejj+A0H7ZBSdtfPSvOzu+7E/pYl5eXcAZHerrNQY6Wcazl0jMC/ZmmTwzdxIg7CGl9LkxDT64sWHurd6OxC9nZ7FniN3bb+djhGJ8NG0vbHuyaxcP6dwW27rFrH3dpDB5Gxx47pNFoR9/uzw0i3yKMjwpiG6gaQZ+g7zwuMZpQZgdWdKtjK+JHO2+rV1A/8jeSTTvJovHNI/ibuc/il0Hhx1Mvx7YZfgbV15U5ETvywwOYVjpE0mjcGl7XtzoFxg7v45CmFKf5ObSjp/l14hfDTRl3G11Tx5idC9PTEY3Ozr9O9+C9hmwmvKz4+caw2mfrEtlzs+scZK435LL4TI+bdTWnVjqB3rIu7pHwa3h7tVns0cY+87XmID7SCp5S3pd7k9DloU/7Hh/2nPfqKPXDMLu8sm7h3RNAJHdk1J+WzfOt/vYfdmfgU9fSD5HxnoWRBfmNaTitTxZXsnsMe2b83/yM+GYV/qw/NljpzyQ4g3Jo018b+epoyzzP3vdMk66t9JZVBMYP9ncrmWzfbFhCIQshY2fYzGyviu/s4N3hY7CKXzabfiWGFhhhRQaa45Kg16/uCXJNhrmJXO9pf1dP7XKLPyMKy2+cna+lbeOcmT/JOA7l+fY376ljEjvK+2xO9cG1jdmKCza3rVq6L+fZGexu7fvwu88rsmKElaOl/GTQvZt4/KgN1/Lc7FD/9DLfZ/qBur8AnHMkSyp+6LfZpavLYKdxsx1x5vumSO327F7geEPjDLvgxcIWybTL92ba4DI5dsPQ3SFxZsJmfTlUHzPdM2chFLNuVk+LCF7q4L2Lx2z2ut589h5eTr5GTqUAa8cF1yzZuK+L8LkGVoYPOfPNGDtFPsN5SPowshWTnjniudx7U+l+rdPASP/Z/oTPgcZ29OMw936kP5fsXp9mxgkfP1k8yrcjG19G1wDtsXTp5CjxtIDjxvoz3M88zT3LM6iPsWFaydUN5RVODjHo+mMGXdCagssOh+1qLqOmMTs+zoNisuLtkzrW1QoYPp3z0S9w+JXzX43/MG99fHL5CdAxuG9jpzGa4MCMcRg46PE21H+o0aqRqW6Sa8AieZ2ZSWdQKj9aL1W0eca1mZX/UnuG4fei9B1fd7VX0L4E0Yrk3eP6N2Go95HssImGYY/uJckvC/HyYR/5s2r7jHJX/RCUI3HUM+WdY8HA7SxO96N+mlLOIYxZwEeORrD2PGWMa+Y0ODT9WWCD//d4z5I9mMsX/G6IfUL20LHT6zfw3px1WQOBQ8KzK7uIb+3q6JmxNu3HydbXc5+V/+4mPxYqK8yU3cd5eQN69/nfJv584ctziLYs2X/P5i/J3fbR56hft9l+SVxYXLVvqJ/TQGer9dnAXFbTWDvq6Z+p9g9TTPvGc80/y3WYz6gzWI5Pe+T4ZtAznG6lyHNm//VO+Jjb+fmkQ8TBqjPt/IdGwWibf+Z8SIc97be8u7rxbFzJYqTmJgJ4h/rxF/FcjuZyC+6ftimMx+puWj3HTt2Et361S6PuGtnrvE3zHk27tXEBws+Dqt5gvyWelj0jbOf4OexJ4s5rrReGrHx8n4NMbz5ZaeI/u2VQNW0+h80NglbcwxOvBpkT68I3NNP4OuKdj4M6Autp6X5NWbgzSv+B1Q5D6SthUz6WzDfxnI1KYQtp5qpLV7AQZuh76Nim+dHNE3n+7HXWtCSJ84yOTxGA8dhMuQbY9uhoO71ye8Rw2PvDlmirmmZ+Noj3INoln54FXu9lCM4fNZdnyHpuK2/O+Y8JuxnUzznG+j5rbR7eaal9ts2S9LmaZippp8nI/lTpbSbv4sVXO4kdyBj/oPVOU/v7zuQZ1JPtG+ar8/9Ow8vOPVY+GHnD2FFp5WzO5lhfE1nDPO3C4VKu4P8y7e/XMRPS18plU6nXnjA+WlLi69PMOAjGzR520Rq2JO8OUxLfr8Zp+LNhvAMhi7w6nCJ85uax3LsPnTvDAxf0pWfKynyGyxLejOR9mS3jyjN/hs26GTVmOJV01lHMX9Nn2M/+HR1mHWm9i87+YjCj1bLxq3DdD8RsmvnHrbyx/7YF/hX6+3Ab1V0FyoNUA8dr5syy+h5ZFTeR4A18luU1bjOb+jczV2Ya/GjbJ4P2ttbfesW8j/Ka/LtqnBlkr80XjF2tLmPNX6hTzqennyjLLBeHB983yM/eXxzojHvrcMfFUb1YdQY5J5+jP+zUYKZpEOwOXxobrfQsXni6Nk38l99Lux/+7k4/+i0h2xmf7Y8b+DDFip+2PK42Pq+L4V8ti1vn0i9tkmjDbQjhEbUD/4zPMmHOaP5mwuUZNjdHopmU8Eu1HFzZWDFfRP0Z/DOKLwyMmj1zKAZOS9wIOI+IN/8atD6judPCOq3/CiXmG2X8RoAv67lZce+p/R7BEWOgbCV2tQee2aNiaEf69mjPVdk5fJ7GOG246XPi4Of2zf9DOo2+Zpkj/nWgT0kMKtdoVc/iadtXb8+Ki/k6bhA8S469c8Ajavm6TEfzry4PekGLn3+f5a/8Z920uh5AnjY+1dH6NZZWnwbwhjtfPY00DTB8GrYti/mVls8uVprXLSxF7kbGJqjzjwaOmXuK4CfAl0nTQrttUz4WjAwf7u9nyWf7noF0+HB9CCi5D8euWoZYsVkqnKHzjFzbk3xC3D7JffJr1uE0iz+afrK8inJW/cx8arN+s14YECT98VxJtYrb8TctZSTgpjlvRrXbRR2HS09Q06r6sOhgCzX/2cbib9heJSLHbAG+Y4c4zdf+sVlL/Xekaeln65+x8868qunrReQZDMRUurBm81kkJj77aGnnN+xCLy3He4jLaGEtea3tmBqC4JDfhW1EM+65PC533tH2k5P7fAt/nCO4zdtGwCw9VmvFmf+umuUd0teMTD3PWOcsluWdSUx7u6jIgNfwmVT0M/5sxLF/4fGTj8vptSRKfz1Zpof7ePY1LKaLgviZtfnpqXpqu45n6GXsuUUXO5aMXI8/46FVaH+6pv/HOmjvkkiP8WbdTTKnAYZmTSV0gGFMIv5y+hvkNDWNvRaXLTqteMf3kH/v2Q2p1xU90Z9kf48G8DSgH7TuXEpxj75f6x33doXewTDqe4pub1r0aLFjVE+7L12jxQ/pDxPGPbzm4Z5r8Z9fDBO/AXd+bui4Z7lw/tdcYyO+eqfGUDjXhzsZ8EryG6tJNe3jGy48HRTgzTT82bJ+PsTQf+MZAr1DNDNu5Zi8WbiPzz5NspZL/WVGMhsTZUcw2YyzPJ+0HdMb7Xn6IfqL8fPhbgnqzZSeIoptVRebmQ48Gb/E91jduF2111Wf+//6Y6OJCTta7EfY/+er9WE7+78dcjRgG2aAPGbbX9Nfq4ujKRl/fFKobhKOUej0THf6Ktdlir/K07LTO+rknjRuPDfsV/FA6gVAj/b2dvdo/JuWo83laMVvXzeDOdZYS82TVxLfwbMt2JQROu433Fi2cdqXx0QFluOgcIfTZ/tT9y58wNw1g2d1Gf7MhP+dPIHi2fLL4JmT4Nczuv2zyb/KPBf8e4iRf7KQZPzvZahzGOSRTpPxe1Pmwv09JbfFwqGcpg1lDfxQvCSxV/55Yloer2rq8jmwTssdTZxP/nCKS2NxNVXL1070Ge5d66zlb7KfHUXz5YeIkTqNlv8db4cd/kzHR5GediN5YzB5+v1i6PRZxcfO6sr6hfzSR3/n0NPmH9weCuD0gH9L3kprQ/QPo5XBS/18MV0znUPFE/VLOs7tYl/0Yw2am5gfCxm9rzlN83/Q4pJoF7zh98z6pRJupmd9ojO8loGjZ+hF+nxOM0Knrf6qvoz3VjMTWIb7BprGrj9L8C8KsCo5bV0fprA8wPXM7noj/nqICn4TrrazDtFCDN6ftb/hlakxTT80tEfdo/eZ5Q7hFki3qWeXwDLb4W02jyxNOGtNk9Sn7ZrOND9XPWbos/IMT6XiIcmmk7FJOEz7+lro7xHQafQaWXTAZ2nkNo4G036cfQdnaZU8pnx3fJ+mp3htS6sJ9lDxdIh7LDld42XrnsONz7K8TOEN8Yk3HH62OG2euXifQQpPR0sR9d9Xjx18VqDGCA+Mz2H9txpoJ4OFqOZ+cyZ4No2sfZtP8XmYauuaGpvR/43c5LaaZpCWdI5miKdexX1VMW/sCwJNpQmfGg2jaU6dMMXxRO77Y9m/FIyWJfumVT++Zv603SGI1HW0lBv4NH7tDDxkjxdNtvqieSezsQftG6wO/AN1UmKM2OT5V+xgTi7kmhLGOvmZevRciDSrzZXa4z6zHh4U+LvP1iYt8hvpT/sHimkU5BUU35kx55DqAeVNr1kUf5YJi57FntVjdh57qf+KM+xJEvVtbudAsf+8KyOPiGUuwDeh+83tNARcPnvGifU1zIah2a7ynd2zgJ6mdHWPMKynnYpib1emMRll1+eV3PLQBzrCQTRUaNo0KvWETeOlg4P7wRw62jBBl+77+wzg7mCwa//FP23HI3GV07PzcOu7ThiLxY/5HfWrph/ZP5dU3A7zpceOq7ftMt8Mbcv71/SNd3qGj7Yfre/loSEVf0ovVMXjmMN5tP+3Z9rzZ9qbGUdvv2YQO9DvrFFBFHep1531rG/xr2VHFiAz+8/gz5bNWq2Vsn8Hl4+DkxuHM36XwW7m6YPTqnCfJk508SCDnf8mPn5mQPN8qk1sRYp5M+h9WjEHRrfYmr/gR8t/5POhxfeRvCUEr5bi+Pa/AKWjfRyLfbuZdhmu9pZDv4EZB55pHZ/JmunW0QjNxC/AVLlGd/cCh/HbWMZ7rNbc0ZVfv3L74O2xe7ylR3P9HYaxqycsb4g8tmv8+IVppzEc7Orq6P5MmnniXyyBR2SYGQ9cTh33TP4YkdIF7m4DdeoafIMjf/OXSRnaFZjez6EseaeHmdlqH4WXVVsK3hZ+kAkGXtaGz1H2M1Z1NwfOVFqiwYGccdrNd8oT6k91mdyDrb+nBXqSq+Gx9Q7td1ej9ak+IeGXbtYBcof2/PrwOaZW1dsfHnkI3zkEdJobwHzhD8Bb5OkgQtOe/9I/7jLAZyB3zd65ghmPT1rhQdd6drCG06Y7gs/6J6f1stUi6Tv3CejTcfrtGiw4H0HWM7sN++06XmP24IsZ6/8+8X+x0nmoz06hyRVmMbtVf/kPVs6FXCM0ugw6ATPGz7hd/LvdZo7TbTKV7v8vo9VttCe1Tm7UUz4T2WPf8OWfkmaaNPpP969aPjJ8Mnn0AucdO1bjt3ocxMH6XHiwtbNa07laaDT4/C3WnpjajZOsHy46A3gNTjFm+jLCE8dzmaeWvmr9bCyhxiz/QT/DdHhqaaLR1WTi3nAbe2Hd4LN6tqHbtW5bYQo+BZb1BHDB7dq9m5eB05rPQrjj8s0+O0O5pPZ0eN6oQX8xe+2sbiZ3a6KdZfjOvAA2dnV//uYjj3NljFF7dTlD9j81WDkNA+Y6AHdxar33tAfxXubn3TFD+0It53CNNuzz6EzTMoeEYfL1CB9cjlSl32lYxKIldvwNlsNSZh7JtuRnq3/t6rGth7b85xErPe9b1aVDJTXv6LyS2bQX2c9lbcBxpY9dwrKMGs2i5Md5s8NMfFpAPu+CNYfTn3/qmS/a4jKu0+zkP5RwBjmjfYMPV10+OBukGVmACLHZ+dniZ8X16YLz/jsc98ny7dM3VfuQ73B4s1q+HeiZvq+KmoPKU16dk5Gy+v5L/4qN5b1+UwXDhP+3e2ejwWmRvJEZdTXh+ZYZTF1PfDvkKRj6GODVETPZvHGea47Df7G5s1Nl2ArmzIlvA5OvTBzr+xZ+gfidomCNXlrJ1Xrg1UCjSbyj7b1xeocUzOC3AUeARm+1O8o3P0c7arexbc3jq/VlsW0t5mCHfy2PtjqYW08b6wxVP2fyoHaZhBNy20U6Xp7Zzt9DbY5jQ+dTHedDhTUzIm89se93dZ/VaTGCbymm9BKkN9+Vtcd2j6Rs1/T9V8wWN4PbNFjLz2EfaPYY7+WXutPaet5E6hF1+Zvsem3+2HzL2nDrtRPHR7Pssv9cyXX8G5RDmZ2G+GjBpcI9VJ6rgI2WA04kPz9P6sx+m7+3qtgDwV4DyOWwZw7nPvlphJvdBi3o0sB7hWYO5a0YGu266pGep6vD16hsVk9t9P8a0N8gD4E6B1Yuyr2cJA4+xbgiRogDcMk3YeQs3sQkjt9hfBwb15Oz5bqD9xhrf908e4o6FTXQRgtD26afQzbgQczBmB2YViXdpn5tmx5Ty4DcxjN80POucLFp9YRgdUJKPtp/4XRG905fCQ4jq3K6EIeeNTI4FM3Wn8FqovlD59Cs3mz4l6apAek6AMUkpjuMHrf+Wj2uc1jtjVbLYj6+Yq+trerf99F+ZNYV/eesHT1Ld8kX/iG9aaiWT8aKw890TpFsC58Nd6eT4slS3nPAVGTQwZl+Be7XRsX9QM9pq/O3f/6YP9/RJv1ep61bhwLsHNhAS4kJL6Pd/frTMk6Jc+1egzqVwfNjcWY2fQo8DtqIK/qzfecdeByuA17LpBGeAg==]])),Enum.CompressionAlgorithm.Zstd)
  assert(buffer.len(raw)==89280)
  local a=assert(game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(180,124)}))
  a:WritePixelsBuffer(Vector2.zero,Vector2.new(180,124),raw)
  return a
 end)
 if ok then asset=value else failed=true end
 return asset
end
local shop={}
function shop.mount(host,key,z)
 if key=="skip" and image() then
  local a=Instance.new("ImageLabel")
  a.Name="GeneratedSkipArt"
  a.BackgroundTransparency=1
  a.Size=UDim2.fromScale(1,1)
  a.ScaleType=Enum.ScaleType.Fit
  a.ZIndex=z or host.ZIndex
  a.ImageContent=Content.fromObject(asset)
  a.Parent=host
  return a
 end
 return fallback.mount(host,key,z)
end
return table.freeze(shop)
