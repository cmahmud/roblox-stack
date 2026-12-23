    local A5 = (function()
        local M={}
        local kinds={
            {"Hat",8,"Hat"},{"Face",18,"Classic face"},{"Gear",19,"Legacy gear (reference only)"},
            {"HairAccessory",41,"Hair"},{"FaceAccessory",42,"Face accessory"},
            {"NeckAccessory",43,"Neck"},{"ShoulderAccessory",44,"Shoulder"},
            {"FrontAccessory",45,"Front"},{"BackAccessory",46,"Back"},{"WaistAccessory",47,"Waist"},
            {"TShirtAccessory",64,"Layered T-shirt"},{"ShirtAccessory",65,"Layered shirt"},
            {"PantsAccessory",66,"Layered pants"},{"JacketAccessory",67,"Jacket"},
            {"SweaterAccessory",68,"Sweater"},{"ShortsAccessory",69,"Shorts"},
            {"LeftShoeAccessory",70,"Left shoe"},{"RightShoeAccessory",71,"Right shoe"},
            {"DressSkirtAccessory",72,"Dress or skirt"},{"EyebrowAccessory",76,"Eyebrow"},
            {"EyelashAccessory",77,"Eyelash"},{"DynamicHead",79,"Dynamic head"},
            {"FaceMakeup",88,"Face makeup"},{"LipMakeup",89,"Lip makeup"},{"EyeMakeup",90,"Eye makeup"},
        }
        local byName={}
        M.types={}
        for i,kind in ipairs(kinds) do
            M.types[i]=kind[1]
            byName[kind[1]]=kind
        end
        local function assetId(n)
            if type(n)~="number" or n<=0 or n>=9007199254740992 or n~=math.floor(n) then return nil end
            return string.format("%.0f",n)
        end
        local scopes={all=true,limited=true,limited_u=true,off_sale=true,historical=true,gear=true}
        function M.criteria(text,scope)
            if not scopes[scope] or type(text)~="string" or #text>120 or not utf8.len(text) or text:find("%c") then return nil end
            text=text:match("^%s*(.-)%s*$")
            if text:match("^%d+$") then
                local id=tonumber(text)
                if assetId(id)~=text then return nil end
                return {key=scope..":"..text,id=id,scope=scope,limited=(scope=="limited" or scope=="limited_u")}
            end
            return {key=scope..":"..text,keyword=text,scope=scope,limited=(scope=="limited" or scope=="limited_u")}
        end
        function M.parse(row,criteria)
            if type(row)~="table" or row.ItemType~="Asset" or row.CreatorType~="User" or row.CreatorTargetId~=1 then return nil end
            local id=assetId(row.Id)
            if not id or (criteria.id and row.Id~=criteria.id) then return nil end
            local kind=byName[row.AssetType]
            if not kind or (criteria.scope=="gear" and kind[2]~=19) or criteria.scope=="historical" then return nil end
            local name=row.Name
            if type(name)~="string" or #name>320 or not utf8.len(name) or name:find("%c") or not name:find("%S") then return nil end
            local limited,unique,collectible=false,false,false
            local restrictions=row.ItemRestrictions
            if type(restrictions)=="table" then
                for i=1,math.min(48,#restrictions) do
                    local flag=restrictions[i]
                    limited=limited or flag=="Limited"
                    unique=unique or flag=="LimitedUnique"
                    collectible=collectible or flag=="Collectible"
                end
            end
            local conflict=limited and unique
            if (criteria.scope=="limited" and (not limited or unique))
                or (criteria.scope=="limited_u" and (not unique or limited)) then return nil end
            local label=conflict and "Limited class unverified"
                or (unique and "Limited U" or (limited and "Limited" or (collectible and "Roblox collectible" or "Catalogue reference")))
            local sale=type(row.PriceStatus)=="string" and row.PriceStatus:lower():gsub("[%s_%-]","") or ""
            local offSale=sale=="offsale"
            if criteria.scope=="off_sale" and not offSale then return nil end
            local availability=offSale and "Off sale (reported)" or "Sale status not shown"
            if row.HasResellers==true then availability=availability.." · resale available" end
            return {id=id,name=name,nativeType=kind[2],category=kind[3],status=label,availability=availability,offSale=offSale,nativeVerified=true}
        end
        function M.new(criteria)
            return {criteria=criteria,head=1,tail=0,pages={},seen={},seenRing={},seenIndex=1,finished=false,advanced=false}
        end
        function M.append(state,rows)
            if type(rows)~="table" then return nil end
            local clean={}
            for i=1,math.min(#rows,30) do
                local row=M.parse(rows[i],state.criteria)
                if row and not state.seen[row.id] then
                    local at=state.seenIndex
                    local old=state.seenRing[at]
                    if old then state.seen[old]=nil end
                    state.seenRing[at]=row.id
                    state.seenIndex=at%4096+1
                    state.seen[row.id]=true
                    clean[#clean+1]=row
                end
            end
            state.tail=state.tail+1
            state.pages[state.tail]=clean
            if state.tail-state.head>=6 then
                state.pages[state.head]=nil
                state.head=state.head+1
            end
            return clean
        end
        function M.block(err)
            local s=tostring(err):lower()
            if s:find("429",1,true) or s:find("too many requests",1,true) or s:find("throttl",1,true) then return "throttle" end
            if s:find("401",1,true) or s:find("403",1,true) or s:find("unauthorized",1,true) or s:find("forbidden",1,true) then return "denied" end
            return "other"
        end
        return M
    end)()
local archive=table.freeze({
table.freeze({id="1365767",name="Valkyrie Helm",category="Avatar accessory",status="Limited",nativeType=8}),
table.freeze({id="628771505",name="Black Iron Horns",category="Avatar accessory",status="Limited U",nativeType=8}),
table.freeze({id="172309919",name="Workclock Headphones",category="Avatar accessory",status="Off-sale",nativeType=8}),
table.freeze({id="10468797",name="Ban Hammer",category="Gear",status="Historical gear",nativeType=19}),
table.freeze({id="1029025",name="Classic ROBLOX Fedora",category="Avatar accessory",status="Classic hat",nativeType=8}),
table.freeze({id="10476359",name="Paper Hat",category="Avatar accessory",status="Classic Roblox accessory",nativeType=8}),
table.freeze({id="11884330",name="Nerd Glasses",category="Avatar accessory",status="Classic Roblox accessory",nativeType=42}),
table.freeze({id="1285307",name="Sparkle Time Fedora",category="Hat",status="Limited",nativeType=8}),
table.freeze({id="21070012",name="Dominus Empyreus",category="Hat",status="Limited U",nativeType=8}),
table.freeze({id="31101391",name="Dominus Infernus",category="Hat",status="Limited U",nativeType=8}),
table.freeze({id="20573078",name="Shaggy",category="Hair",status="Limited",nativeType=41}),
table.freeze({id="1028606",name="Red Baseball Cap",category="Hat",status="Limited",nativeType=8}),
table.freeze({id="1230406650",name="Goldlika: Genius",category="Neck",status="Limited U",nativeType=43}),
table.freeze({id="628803591",name="Wanwood Round Shades",category="Face accessory",status="Limited U",nativeType=42}),
table.freeze({id="10855907451",name="TH Monogram Backpack",category="Back",status="Limited",nativeType=46}),
table.freeze({id="2528067691",name="Catrina Dia de Muertos Mask",category="Face accessory",status="Limited",nativeType=42}),
table.freeze({id="107334338147739",name="The Requiem",category="Back",status="Limited",nativeType=46}),
table.freeze({id="103851361938518",name="Tereggcotta Flower Pot",category="Waist",status="Limited",nativeType=47}),
table.freeze({id="99742784495587",name="Tortegga",category="Shoulder",status="Limited",nativeType=44}),
table.freeze({id="112278583934553",name="Holo Vestiges",category="Shoulder",status="Limited U",nativeType=44}),
table.freeze({id="103271384871218",name="Plus-Enhanced Wrenchpack",category="Back",status="Off-sale",nativeType=46}),
table.freeze({id="93251876472765",name="Plus Days-igner Shades",category="Face accessory",status="Off-sale",nativeType=42}),
table.freeze({id="109199573202904",name="WASD Necklace",category="Neck",status="Off-sale",nativeType=43}),
table.freeze({id="417457461",name="ROBLOX 'R' Baseball Cap",category="Hat",status="Catalogue item",nativeType=8}),
table.freeze({id="6590454426",name="Paw Lapel Pin",category="Front",status="Off-sale",nativeType=45}),
table.freeze({id="1213426586",name="Frozen Hair for Cold People",category="Hair",status="Off-sale",nativeType=41}),
table.freeze({id="98253569",name="Plad's ROBLOX Tablet",category="Gear",status="Limited U",nativeType=19}),
table.freeze({id="97886188",name="TheGamer101's ROBLOX Tablet",category="Gear",status="Limited U",nativeType=19}),
table.freeze({id="99254437",name="Scython's ROBLOX Tablet",category="Gear",status="Limited U",nativeType=19}),
table.freeze({id="264611665",name="Black Iron Domino Crown of Interns",category="Hat",status="Historic program",nativeType=8}),
table.freeze({id="1235488",name="Clockwork's Headphones",category="Hat",status="Limited",nativeType=8}),
table.freeze({id="1323384",name="The Ice Crown",category="Hat",status="Limited",nativeType=8}),
table.freeze({id="193659065",name="Golden Antlers",category="Hat",status="Limited",nativeType=8}),
table.freeze({id="1055296",name="Teapot Turret",category="Hat",status="Off-sale",nativeType=8}),
table.freeze({id="89171071",name="Boss White Hat",category="Hat",status="Off-sale",nativeType=8}),
table.freeze({id="48545806",name="Dominus Frigidus",category="Hat",status="Limited U",nativeType=8}),
table.freeze({id="1031429",name="Domino Crown",category="Hat",status="Limited",nativeType=8}),
table.freeze({id="382881117",name="Tix Wings",category="Back",status="Off-sale",nativeType=46}),
table.freeze({id="6845619373",name="Sparks' Winner Wings",category="Back",status="Historic program",nativeType=46}),
table.freeze({id="169602388",name="Intern Racing Chair 2014",category="Gear",status="Historic gear",nativeType=19}),
table.freeze({id="72082328",name="Red Sparkle Time Fedora",category="Hat",status="Limited U",nativeType=8}),
table.freeze({id="5731050224",name="Gold Crown of O’s",category="Hat",status="Historic program",nativeType=8}),
table.freeze({id="383223827",name="Eggmin Bunny Ears",category="Hat",status="Off-sale",nativeType=8}),
-- Owner-supplied historical footage IDs, independently matched against official Roblox metadata.
table.freeze({id="9255011",name="Silverthorn Antlers",category="Hat",status="Limited",nativeType=8}),
table.freeze({id="147144571",name="Bombastic Antlers",category="Hat",status="Limited",nativeType=8}),
table.freeze({id="628769409",name="Adurite Bowler",category="Hat",status="Limited U",nativeType=8}),
table.freeze({id="76059498",name="Dark Knight Helmet",category="Hat",status="Roblox collectible · off sale observed",nativeType=8}),
table.freeze({id="17173720",name="Frenemy",category="Shoulder",status="Off-sale",nativeType=44}),
table.freeze({id="162067148",name="Dominus Astra",category="Hat",status="Limited U",nativeType=8}),
table.freeze({id="1158416",name="Eerie Pumpkin Head",category="Hat",status="Limited",nativeType=8}),
table.freeze({id="68603324",name="Venomshank",category="Gear",status="Limited U",nativeType=19}),
table.freeze({id="76063110",name="White Assassin Hood",category="Hat",status="Roblox collectible · off sale observed",nativeType=8}),
})
-- Bounded official Roblox metadata observations; never embedded images or game inventory.
local indexAdditions=table.freeze({
table.freeze({id="1028606",name="Red Baseball Cap",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1031429",name="Domino Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Domino Crown"}),
table.freeze({id="1045408",name="Teapot Hat",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="1048037",name="Bighead",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1080949",name="Bunny Ears",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1081300",name="Golden Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1082932",name="Traffic Cone",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1098282",name="Lampshade",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1235488",name="Clockwork's Headphones",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Clockwork"}),
table.freeze({id="1272714",name="Wanwood Antlers",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Antlers"}),
table.freeze({id="1285307",name="Sparkle Time Fedora",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="1365767",name="Valkyrie Helm",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Valkyrie"}),
table.freeze({id="1563352",name="Green Banded Top Hat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="4765718",name="The Riddling Skull",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="6379764",name="Racing Helmet",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="6512277",name="Tixsplosion",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="9254254",name="Rubber Duckie",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="9255011",name="Silverthorn Antlers",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Antlers"}),
table.freeze({id="10748238",name="Heat Vision Goggles",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="11188705",name="Take a Chance",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="11297746",name="White Ninja Headband of the Unimpeachable Soul",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="11748356",name="Clockwork's Shades",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true,iconicFamily="Clockwork"}),
table.freeze({id="11844853",name="Turbo Builders Club Hard Hat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="13334984",name="Summertime 2009 R&R&R",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="13370505",name="Dark Cerulean Crown of Ozymandias",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="14463095",name="Pinstripe Fedora",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="15364198",name="Iron Valkyrie",nativeType=8,status="Catalogue reference",category="Hat",offSale=false,hasResellers=false,iconicFamily="Valkyrie"}),
table.freeze({id="15857936",name="Tee Vee",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="15929967",name="Blue Plaid Fedora",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="16412796",name="Sk9r Boi",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="17408283",name="Outrageous Builders Club Hard Hat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="18174901",name="Guardia in Exile",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="19027209",name="Perfectly Legitimate Business Hat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="19264500",name="LOL Elf",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="19398258",name="Swordpack",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="20011925",name="Oozing Oscar",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="20573078",name="Shaggy",nativeType=41,status="Limited",category="Hair",offSale=true,hasResellers=true}),
table.freeze({id="20945159",name="Chill Classic",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="21070012",name="Dominus Empyreus",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Dominus"}),
table.freeze({id="22151762",name="Heart Hat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="22547617",name="The Crown of Nachos",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="23634704",name="Ornate Valkyrie",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Valkyrie"}),
table.freeze({id="24826737",name="POW! To the Moon! Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="24826800",name="Specular Egg of Red, No Blue",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="24826811",name="Agonizingly Ugly Egg of Screensplat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="24826840",name="Unassuming Egg of Shyness",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="25701131",name="Platinum Sparkle Time Top Hat",nativeType=8,status="Catalogue reference",category="Hat",offSale=false,hasResellers=false,iconicFamily="Sparkle Time"}),
table.freeze({id="31046644",name="Crown of the Undead Hoard",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="31101391",name="Dominus Infernus",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Dominus"}),
table.freeze({id="31764774",name="Bone Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="32857966",name="Lightning Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="33810096",name="Mildly Disturbing Mask",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="37182663",name="Vampire Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="41856876",name="Reindeer Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="42211680",name="Red Domino Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Domino Crown"}),
table.freeze({id="42781787",name="Christmas Tree",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="42781797",name="Candy Cane Cap",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="42846005",name="Snowflake Winter Cap",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="44113968",name="Kuddle E. Koala",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="48545806",name="Dominus Frigidus",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Dominus"}),
table.freeze({id="51245998",name="Zipper Cap",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="58809024",name="\"Like Clockwork\" Top Hat",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Clockwork"}),
table.freeze({id="62149557",name="Silver Masked Valkyrie",nativeType=8,status="Catalogue reference",category="Hat",offSale=false,hasResellers=false,iconicFamily="Valkyrie"}),
table.freeze({id="63043890",name="Purple Sparkle Time Fedora",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="63239668",name="Bat Tie",nativeType=43,status="Limited",category="Neck",offSale=true,hasResellers=true}),
table.freeze({id="64444871",name="Dominus Messor",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Dominus"}),
table.freeze({id="67201186",name="Holiday Starlights Cap",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="67995955",name="Spring into Christmas",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="67996263",name="Deluxe Ninja Swordpack",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="68258723",name="Bluesteel Domino Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Domino Crown"}),
table.freeze({id="71484026",name="Sinister Branches",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="72082328",name="Red Sparkle Time Fedora",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="74174927",name="Panda Knit",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="74214775",name="Valkyrie 3000",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Valkyrie"}),
table.freeze({id="76692077",name="Futuristic Egg of Antigravity",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="76692143",name="Chaos Canyon Sugar Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="76692331",name="Ethereal Ghost Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="76692350",name="Self Replicating Egg of Grey Goo",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="76692381",name="Hyperactive Egg of Hyperactivity",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="76692407",name="The Last Egg of 2012",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="76692437",name="Combo Egg of Trolllolol",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="76692515",name="Molten Meteoric Core Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="76692532",name="Office Professional Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="76692611",name="Sword Fight on the Heights Sugar Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="76692739",name="Subterranean Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="76692831",name="Vampiric Egg of Twilight",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="88885069",name="Lord of the Federation",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Federation"}),
table.freeze({id="89615342",name="Feathered Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="91675439",name="Ultimate Victory",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="96103379",name="Dominus Vespertilio",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Dominus"}),
table.freeze({id="96678344",name="LOL Day Cap",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="98347611",name="Kleos Themis",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="100425864",name="Deluxe Game Headset",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="100427922",name="Starry Rune Antlers",nativeType=8,status="Catalogue reference",category="Hat",offSale=false,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="100929604",name="Green Sparkle Time Fedora",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="100933389",name="Cataclysmic Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="100981923",name="Candy Cane Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="101081303",name="Reindeer Antlers",nativeType=8,status="Catalogue reference",category="Hat",offSale=false,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="102607079",name="Builderman Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="102611450",name="Cannonical Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="102611668",name="Chocolate Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="102617886",name="Eggo-trip",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="102618732",name="Full Moon Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="102631707",name="Eggrachnophobia",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="106713287",name="Watermelon",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="108150260",name="Tiger Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="110705572",name="Outrageous Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="110706148",name="Deviled Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="110706539",name="Supersonic Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="110706992",name="GGE",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="119916949",name="Midnight Blue Sparkle Time Fedora",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="121389389",name="Business Cat",nativeType=44,status="Limited",category="Shoulder",offSale=true,hasResellers=true}),
table.freeze({id="128158708",name="Duke of the Federation",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Federation"}),
table.freeze({id="128159229",name="Snow Leopard Fedora",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="128206992",name="Blue Ninja Sword Pack",nativeType=46,status="Off-sale",category="Back",offSale=true,hasResellers=false,iconicFamily="Sword Pack"}),
table.freeze({id="128217885",name="Fall Fairy",nativeType=44,status="Limited",category="Shoulder",offSale=true,hasResellers=true}),
table.freeze({id="136802923",name="Bluesteel Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="138844851",name="Reindeer Cap",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="138932314",name="Dominus Aureus",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Dominus"}),
table.freeze({id="140469731",name="Festive Narwhal",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="141740648",name="Starry Sleeping Cap",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="145310594",name="Sparkle Time Cheese Hat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="146082923",name="Energy Crown of the Farthest Universe",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="146083020",name="Katana Crown of the Silent Sun",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="146134358",name="Earl of the Federation",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Federation"}),
table.freeze({id="147144571",name="Bombastic Antlers",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Antlers"}),
table.freeze({id="147180077",name="Teal Sparkle Time Fedora",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="148791559",name="Antenna Antlers",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Antlers"}),
table.freeze({id="148793084",name="Sparkle Time Sapphire Top Hat",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Sparkle Time"}),
table.freeze({id="151784526",name="Sparkle Time Traffic Cone",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="151789690",name="DIY Dominus Empyreus",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Dominus"}),
table.freeze({id="152980324",name="Basic Egg 2014",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="152980413",name="Egg of Friendship",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="152980428",name="Egg of Life",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="152980442",name="Egg of Luck",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="152980450",name="Egg of Time",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="152980589",name="Bellegg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="152980734",name="Poached Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="152980772",name="Egg of Frost",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="152980777",name="Luregg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="152980783",name="Malicious Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="153563520",name="Egg of Flawless Teamwork",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="153563851",name="Ruby Fabergé Egg of Sparkle Time",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="153563878",name="Sapphire Fabergé Egg of Sparkle Time",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Sparkle Time"}),
table.freeze({id="153837367",name="Sparkle Time Bunny Ears",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Sparkle Time"}),
table.freeze({id="158068226",name="ROBLOX Camo Cap",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="162066057",name="Adurite Antlers",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Antlers"}),
table.freeze({id="162067148",name="Dominus Astra",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=false,iconicFamily="Dominus"}),
table.freeze({id="166896278",name="Bacon Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="169285139",name="Crown of Fire",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="172309919",name="Workclock Headphones",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="173624651",name="Gold Sparkle Time Banded Boss White Hat",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Sparkle Time"}),
table.freeze({id="173780221",name="Cookie Clicker Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="173783297",name="SFOTH IV Crown of Fire",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="175134660",name="Rain Bophones",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="184745025",name="Halloween Baseball Cap 2014",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="187483689",name="Pumpkin Piephones",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="188003914",name="Countess of the Federation",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Federation"}),
table.freeze({id="189963816",name="Festive Sword Valkyrie",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Valkyrie"}),
table.freeze({id="190204972",name="Frozen Swordpack",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="193297883",name="Golden Deluxe Sword Pack",nativeType=46,status="Off-sale",category="Back",offSale=true,hasResellers=false,iconicFamily="Sword Pack"}),
table.freeze({id="193659065",name="Golden Antlers",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Antlers"}),
table.freeze({id="193696364",name="Purple Ice Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="193696583",name="Red Ice Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="207207782",name="Lady of the Federation",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=false,iconicFamily="Federation"}),
table.freeze({id="215751161",name="Orange Sparkle Time Fedora",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="227694941",name="Viridian Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="232489854",name="Rainbow Omega Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="232492903",name="DIY Clockwork",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Clockwork"}),
table.freeze({id="241670187",name="Broken Tee Vee",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="241671883",name="Sparkle Time Chicken",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="241671974",name="Sparkle Time Propeller Beanie",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Sparkle Time"}),
table.freeze({id="243009946",name="Ultimate Competition Laser Swordpack",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="243773447",name="May Day Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="250364732",name="Lime Glasses",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="250395444",name="Pink Eye",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="250395631",name="Dominus Rex",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Dominus"}),
table.freeze({id="259423244",name="Black Sparkle Time Fedora",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="264611665",name="Black Iron Domino Crown of Interns",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Domino Crown"}),
table.freeze({id="273968642",name="Sparkle Time Yum Phones",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="286524574",name="Bombastic Clockwork Shades",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true,iconicFamily="Clockwork"}),
table.freeze({id="293316452",name="Archduke of the Federation",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Federation"}),
table.freeze({id="306567281",name="Otherworldly Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="311450131",name="Sparkle Time Classic Pumpkin",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="321570512",name="Chill Cap",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="327317662",name="Hanukkah Beanie",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="327318670",name="Blue Top Hat with White Band",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="330233827",name="Opened Luxurious Sparkle Time Gift of the Creator",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Sparkle Time"}),
table.freeze({id="330295337",name="Frozen Swordpack Crown of the Northern Tundra",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="332744533",name="Super Happy Elf Hat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="334106334",name="Adurite Clockwork Shades",nativeType=42,status="Off-sale",category="Face accessory",offSale=true,hasResellers=false,iconicFamily="Clockwork"}),
table.freeze({id="334107132",name="Wanwood Clockwork Shades",nativeType=42,status="Off-sale",category="Face accessory",offSale=true,hasResellers=false,iconicFamily="Clockwork"}),
table.freeze({id="334107275",name="Sparkle Time Clockwork Shades",nativeType=42,status="Off-sale",category="Face accessory",offSale=true,hasResellers=false,iconicFamily="Clockwork"}),
table.freeze({id="334620737",name="Mei Mei’s Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="334663683",name="Pink Sparkle Time Fedora",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="335080779",name="Dominus Pittacium",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Dominus"}),
table.freeze({id="343585234",name="Periastron Crown",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="383071536",name="Tix Domino Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Domino Crown"}),
table.freeze({id="385892357",name="Tix Vision Goggles",nativeType=42,status="Off-sale",category="Face accessory",offSale=true,hasResellers=false}),
table.freeze({id="390970950",name="Paper Tix Hat",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="390972175",name="Tickets Tie",nativeType=43,status="Limited",category="Neck",offSale=true,hasResellers=true}),
table.freeze({id="391934091",name="DIY Deadly Dark Dominus",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Dominus"}),
table.freeze({id="398673908",name="Katana Traveling Pack",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="398674411",name="Black Iron Antlers",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Antlers"}),
table.freeze({id="402303179",name="Fool of the Federation",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Federation"}),
table.freeze({id="402757021",name="Recycled Cardboard Scarf",nativeType=43,status="Limited",category="Neck",offSale=true,hasResellers=true}),
table.freeze({id="435115951",name="Blue Sparkle Time Bowler",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="439944384",name="Summer Bowler",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="439984665",name="Duchess of the Federation",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Federation"}),
table.freeze({id="439985494",name="Sparkle Time Happy Time Magic Flower Hat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="450557238",name="8-Bit Clockwork Shades",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true,iconicFamily="Clockwork"}),
table.freeze({id="477860473",name="BIG: Silverthorn Antlers",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Antlers"}),
table.freeze({id="492856464",name="Autumn Rune Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="493476042",name="Sky Blue Sparkle Time Fedora",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="507783603",name="Blue 8-Bit Antlers",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Antlers"}),
table.freeze({id="525262123",name="Darkseed Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="527365852",name="Dominus Praefectus",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Dominus"}),
table.freeze({id="532181076",name="Shoulder Shark Cat",nativeType=44,status="Limited",category="Shoulder",offSale=true,hasResellers=true}),
table.freeze({id="553970961",name="Green Queen of the Night",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="564449640",name="Beautiful Hair for Beautiful Space People",nativeType=41,status="Limited",category="Hair",offSale=true,hasResellers=true}),
table.freeze({id="583153791",name="Sparkle Time Santa Hat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="628778816",name="Sparkle Time Emerald Top Hat",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=false,iconicFamily="Sparkle Time"}),
table.freeze({id="833772219",name="Amethyst Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="835065728",name="Clockwork Heartphones",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Clockwork"}),
table.freeze({id="878889105",name="Archduchess of the Federation",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Federation"}),
table.freeze({id="915273312",name="Leafy Antlers of Spring Past",nativeType=8,status="Catalogue reference",category="Hat",offSale=false,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="928819079",name="Overseer Overload Headphones",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="928840419",name="Orinthian Valkyrie",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Valkyrie"}),
table.freeze({id="928908332",name="Black Iron Commando",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="928911381",name="Viridian Animal Hoodie",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="968187321",name="Frozen Antlers of Everfrost",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="968191151",name="Clockwork's Goddess Gazers",nativeType=42,status="Off-sale",category="Face accessory",offSale=true,hasResellers=false,iconicFamily="Clockwork"}),
table.freeze({id="987022351",name="Master of Disguise Mustache",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="1016143686",name="White Sparkle Time Fedora",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="1076256148",name="Hela’s Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="1076487699",name="Golden Cobra Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="1149614877",name="Leafy Antlers of Autumn",nativeType=8,status="Catalogue reference",category="Hat",offSale=false,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="1180419124",name="Disgraced Baron of the Federation",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Federation"}),
table.freeze({id="1180419690",name="Disgraced Baroness of the Federation",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Federation"}),
table.freeze({id="1180428350",name="Farce of the Federation",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Federation"}),
table.freeze({id="1180428959",name="Gingerbread Visor",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1180433861",name="Sparkle Time Valkyrie",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="1191112079",name="Blizzard Beast Mode Bandana",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="1191142249",name="Hot Pink Snow Leopard Fedora",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1230403652",name="Camo Commando",nativeType=42,status="Limited U",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="1230404580",name="Back Axe Guitar",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="1230405253",name="Red Clockwork Headphones",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Clockwork"}),
table.freeze({id="1241181117",name="Crown of Festive Lights",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="1241181482",name="Festive Bucket",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1340199684",name="Duke of the Fallen Federation",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Federation"}),
table.freeze({id="1380773753",name="Horns of Yesterday, Today",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1402432199",name="Violet Valkyrie",nativeType=8,status="Catalogue reference",category="Hat",offSale=false,hasResellers=false,iconicFamily="Valkyrie"}),
table.freeze({id="1483713938",name="Crystal Crown of Silver",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="1483720409",name="Dominus Venari",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Dominus"}),
table.freeze({id="1483721076",name="Dominus Claves",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Dominus"}),
table.freeze({id="1556204905",name="Inkwell Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1556235379",name="Teapot Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1560601706",name="Counterfeit Domino Crown",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Domino Crown"}),
table.freeze({id="1609390589",name="Blue Traffic Cone",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1609402609",name="Black Iron Branches",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1665533709",name="DIY Wanwood Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="1678362868",name="Glorious Unicorn Headpiece",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1743903423",name="Blue Clockwork Headphones",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Clockwork"}),
table.freeze({id="1744233582",name="Mid-Summer Horns",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1748592345",name="Battle Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="1772330359",name="Desert Hipster Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="2222372594",name="Red 8-Bit Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="2226807244",name="Sparkle Time Wizard",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Sparkle Time"}),
table.freeze({id="2470750640",name="Infernal Undead Immortal Sword",nativeType=46,status="Limited U",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="2470988022",name="Spider Antlers",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Antlers"}),
table.freeze({id="2470988571",name="Spider Headphones",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="2528066922",name="Catrin Dia de Muertos Mask",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="2528067691",name="Catrina Dia de Muertos Mask",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="2535465367",name="Crescendo Sword Pack",nativeType=46,status="Off-sale",category="Back",offSale=true,hasResellers=false,iconicFamily="Sword Pack"}),
table.freeze({id="2566105661",name="Noob Attack: Laser Scythe Scuffle",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="2606189336",name="Holiday Clockwork Top Hat",nativeType=8,status="Catalogue reference",category="Hat",offSale=false,hasResellers=false,iconicFamily="Clockwork"}),
table.freeze({id="2606192523",name="Festive Domino Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Domino Crown"}),
table.freeze({id="2610274621",name="Minerva Bright - Valkyrie Helmet",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Valkyrie"}),
table.freeze({id="2620416387",name="Noob Assist: Gingerbread Gratitude",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="2620416949",name="Ornamental Antlers",nativeType=8,status="Catalogue reference",category="Hat",offSale=false,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="2620478831",name="Pizza Bandit",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="2775925454",name="Celtic Knot Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="2830437685",name="Emerald Valkyrie",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Valkyrie"}),
table.freeze({id="2830454962",name="Noob Attack: Frozen Crossbow Collision",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="2846112424",name="Toothy Deer Man Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="2878664734",name="Noob Assist: Astronaut Action",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="2907634574",name="Valkyrie of the Splintered Skies - Battle Helm",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Valkyrie"}),
table.freeze({id="3016210752",name="Rocket Eggscape",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="3016590511",name="Tallaheggsee, Zombie Slayer",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="3016722037",name="Eggcient Woolly Mammoth",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="3064215952",name="Royal Rabbit Ears",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="3087133362",name="Spring Sparrow Antlers",nativeType=8,status="Catalogue reference",category="Hat",offSale=false,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="3154654707",name="Deadly Dark Dominus",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Dominus"}),
table.freeze({id="3210251129",name="Butterfly Antlers of Spring",nativeType=8,status="Catalogue reference",category="Hat",offSale=false,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="3258555272",name="Red Sparkle Time Lobster Person - Hat",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Sparkle Time"}),
table.freeze({id="3267569146",name="Rainbow Pixels Bandana",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="3339374070",name="Midnight Rune Antlers",nativeType=8,status="Catalogue reference",category="Hat",offSale=false,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="3581868178",name="Goldrow",nativeType=44,status="Limited",category="Shoulder",offSale=true,hasResellers=true}),
table.freeze({id="3756449844",name="Leafy Antlers of Passing Summer",nativeType=8,status="Catalogue reference",category="Hat",offSale=false,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="3757859488",name="Mossy Forest Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="3798231832",name="Party Unicorn Floatie",nativeType=47,status="Limited",category="Waist",offSale=true,hasResellers=true}),
table.freeze({id="3798239844",name="Frosting Flyers",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="3798243238",name="Party Fedora",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="3798248888",name="Cake Topper",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="3798251754",name="Sugar Shades",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="4255053867",name="Dominus Formidulosus",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Dominus"}),
table.freeze({id="4390875496",name="Diamond Crystal Circlet",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="4390890198",name="Viridian Domino Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Domino Crown"}),
table.freeze({id="4390891467",name="Ice Valkyrie",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Valkyrie"}),
table.freeze({id="4390896732",name="Viscount of the Federation",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Federation"}),
table.freeze({id="4390900302",name="Viscountess of the Federation",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Federation"}),
table.freeze({id="4645923308",name="Antlers of Andromeda",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="4655005217",name="Antlers of Undead Wrath",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="4750565659",name="Crown of Knowledge",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="4771629993",name="Deteggctive W. Wolf",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="4771632715",name="Eggmunition",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="4771699155",name="Egg of Hidden Treasures",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="4773569689",name="Epic Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="4773579034",name="Brainfreeze Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="4773588762",name="Despacitegg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="4773591735",name="Saber Boss Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="4786869155",name="Eggraging Shark of the Sea",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="4786877411",name="Tiny Tank Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="4786883113",name="Fried Chicken Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="4790783586",name="Mecha Domino Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Domino Crown"}),
table.freeze({id="4823483603",name="Springtime's Overgrown Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="4845676403",name="Fancy Fruit Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="4845677558",name="Fine Fruit Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="4845678759",name="Fun Fruit Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="5731050224",name="Gold Crown of O’s",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="5731053584",name="Sparkle Time Crown of O’s",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Sparkle Time"}),
table.freeze({id="5731054790",name="Black Iron Crown of O’s",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="5944296869",name="Antlers of Honor",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="5944298026",name="Golden Antlers of Honor",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="6678240424",name="Shard of Valkyrie, the Admins",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Valkyrie"}),
table.freeze({id="6678250213",name="Shard of Valkyrie, the Video Stars",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Valkyrie"}),
table.freeze({id="6678252156",name="Shard of Valkyrie, the Developers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Valkyrie"}),
table.freeze({id="6678254237",name="Shard of Valkyrie, the MVPs",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Valkyrie"}),
table.freeze({id="6803400584",name="Gucci Spiked Basketball Bag",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="6803401743",name="Gucci Sunglasses with Crystals",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="6803403781",name="Gucci GG Marmont Bag",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="6803404717",name="GucciGhost Bag",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="6803407328",name="Gucci Bloom Perfume",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="6803410579",name="Gucci Wide Brim Felt Hat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="6803412842",name="Gucci Diamond-Framed Sunglasses",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="6803423284",name="Gucci Headband",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="6845626233",name="Valkyrie of the Metaverse",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Valkyrie"}),
table.freeze({id="7212291640",name="Royal Crown - KSI",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="7243860174",name="Osiris' Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="7584199117",name="Pumpkin Warrior Helmet",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="7674568912",name="Extreme Snowboarder",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="7781687598",name="Valiant Valkyrie of Testing",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Valkyrie"}),
table.freeze({id="7850869479",name="Fuzzy Fox Earmuffs",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="8763364938",name="Super Bowl LVI Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="8769466816",name="Vans x The North Face Goggles",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="9648618235",name="Pay Phone",nativeType=46,status="Limited U",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="9650895151",name="Gold Pilot Wings - Tate McRae",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="9731852643",name="Brown Gucci Blondie Bag (1.0)",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="9731869178",name="Brown Gucci Blondie Bag (3.0)",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="10159600649",name="8-Bit Royal Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="10159606132",name="8-Bit Extra Life",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="10159610478",name="8-Bit HP Bar",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="10159617728",name="8-Bit Tabby Cat",nativeType=44,status="Limited",category="Shoulder",offSale=true,hasResellers=true}),
table.freeze({id="10159622004",name="8-Bit Roblox Coin",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="10370321127",name="White Fedora - George Ezra",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="10467139030",name="Joaquin's Guitar",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="10648308393",name="Pencil Sword Pack",nativeType=46,status="Off-sale",category="Back",offSale=true,hasResellers=false,iconicFamily="Sword Pack"}),
table.freeze({id="10787163819",name="Sword Pack - The Chainsmokers",nativeType=46,status="Off-sale",category="Back",offSale=true,hasResellers=false,iconicFamily="Sword Pack"}),
table.freeze({id="10855907451",name="TH Monogram Backpack",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="10998685236",name="Wings of Shadow",nativeType=46,status="Limited U",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="11235114092",name="TH Calavera Bag",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="11386269063",name="Autumn Leaf Blower Backpack",nativeType=46,status="Limited U",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="11453295585",name="Murder Mystery 2 - Knife Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="11700905898",name="Forever 21 Princess Anime Tassled Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="11702988918",name="Crown of Courage",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="11821652461",name="Queen's Winter Tiara - Mariah Carey",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="12272008275",name="Gold Crown with Sapphire",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="12716490360",name="Man City Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="13241836994",name="Verdant Crown",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="13753760092",name="Puffy Puffer Fish",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="14205006559",name="Royal Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="14226673054",name="Fall Foliage Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="14475019074",name="Crown of Winter’s Frost",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="14475021971",name="Blade of Frozen Fury",nativeType=46,status="Limited U",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="14475035016",name="Winter Essentials",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="14524326503",name="Quadri-Skull Aura",nativeType=46,status="Limited U",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="14565851673",name="Dominus Azurelight",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Dominus"}),
table.freeze({id="14565909491",name="Dominus Desperationis",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Dominus"}),
table.freeze({id="14847637885",name="Spooky Pumpkin Head",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="15121267846",name="Blaring Blue Electric Guitar",nativeType=46,status="Limited U",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="15184919050",name="Blue Back-Strapped Snowboard",nativeType=46,status="Limited U",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="15381472359",name="Solar System Aura",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="16017997575",name="Manly Bee Hat",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="16477149823",name="Gold Clockwork Headphones",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true,iconicFamily="Clockwork"}),
table.freeze({id="16491604946",name="Brilliant Unicorn Horn",nativeType=41,status="Limited U",category="Hair",offSale=true,hasResellers=true}),
table.freeze({id="16491634419",name="Striking White Owl Shoulder Pet",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="16820419839",name="Golden Crown of Clovers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="16897146400",name="Spring Flower Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="16972690019",name="Atomic Blue Hairdo",nativeType=41,status="Limited",category="Hair",offSale=true,hasResellers=true}),
table.freeze({id="17266515535",name="Molten Lava Wings",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="17517206952",name="Timeless Valkyrie - Helm",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Valkyrie"}),
table.freeze({id="17682484184",name="Extraterrestrial Shades",nativeType=42,status="Limited U",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="17756304457",name="Flaming Pink Horned Helmet",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="18237039997",name="Folded Robux Viking Helmet",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="73544396125434",name="Subspace Tripmine Wings",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="74029346462094",name="Specter Time Fedora",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="75183834214625",name="Starry Deer Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="75323696152166",name="Crystallized Power Mask",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="76292007466829",name="Dark Guardian Angel",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="77081656866194",name="Droid Satellite Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="82762961686618",name="Sakura Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="83492849231658",name="Sk14r",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="86606739959735",name="Luminary of the Federation",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Federation"}),
table.freeze({id="87714679176829",name="A Darker Presence",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="87983592197138",name="Lord of the Buxeration",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="89644207035550",name="Grand Crew Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="90860745406044",name="Golden Liberty Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="91535358583798",name="Silver RIVALS Domino Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Domino Crown"}),
table.freeze({id="92362988495368",name="Viridian Clockwork Shades",nativeType=42,status="Off-sale",category="Face accessory",offSale=true,hasResellers=false,iconicFamily="Clockwork"}),
table.freeze({id="94554161324205",name="Crown of Petals",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="95188146402423",name="Striking Grim Reaper",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="95607843117050",name="Scorched Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="98274162219743",name="2027 New Year Royalty Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="98640193201780",name="Crown of the Undisputed",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="98828730899067",name="Dominus Infinitum",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Dominus"}),
table.freeze({id="99550579072279",name="Purple Clockwork Headphones",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Clockwork"}),
table.freeze({id="102887469225690",name="Blue Inferno Skull",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="103238843491175",name="Tailflipped Hat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="107334338147739",name="The Requiem",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="107587989163065",name="Boombox Buddy",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="108175120851911",name="All-Seeking Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="110673146052704",name="Clockwork's Golden Shades",nativeType=42,status="Limited U",category="Face accessory",offSale=true,hasResellers=true,iconicFamily="Clockwork"}),
table.freeze({id="111971346951906",name="Winter Lodge Snowglobe",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="112243615546468",name="Ice Fire Ram Skull Helm",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="113052554269760",name="Entombed Miner's Headlamp",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="113598419875472",name="Helsworn Valkyrie",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true,iconicFamily="Valkyrie"}),
table.freeze({id="113972925332607",name="Droid Antenna Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="114706745345742",name="Frosty Fedora",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="117286647479630",name="Noir Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="119040562647325",name="Ember Guardia",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="120775589983394",name="Golden RIVALS Domino Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Domino Crown"}),
table.freeze({id="122594155726839",name="Purple Clockwork Shades",nativeType=42,status="Off-sale",category="Face accessory",offSale=true,hasResellers=false,iconicFamily="Clockwork"}),
table.freeze({id="123100016173083",name="Dowager of the Federation",nativeType=8,status="Limited U",category="Hat",offSale=false,hasResellers=true,iconicFamily="Federation"}),
table.freeze({id="123375593579461",name="Roblox Innovation Awards 24 Ribbon Wings",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="125267967245744",name="Gem Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="126300691030381",name="Crown of RIVALS",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="126892292563296",name="Bandana From Beyond",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="128304149850143",name="Platinum Domino Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Domino Crown"}),
table.freeze({id="128739664413207",name="Fractured Domino Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Domino Crown"}),
table.freeze({id="130448026520738",name="Disgruntled Sheet Ghost",nativeType=44,status="Limited U",category="Shoulder",offSale=true,hasResellers=true}),
table.freeze({id="131864409972681",name="Deddy Bear Crown - Edgar Allen Crow",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="133276859143098",name="Deddy Bear Crown - Bones",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="134938511887235",name="Anime Hair",nativeType=41,status="Limited U",category="Hair",offSale=true,hasResellers=true}),
table.freeze({id="135157786044861",name="Blanc Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="135628289488276",name="Candy Corn Rune Antlers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Antlers"}),
table.freeze({id="136613436441070",name="Roblox Innovation Awards 24 Sparkle Buddy",nativeType=44,status="Limited",category="Shoulder",offSale=true,hasResellers=true}),
table.freeze({id="138759427949615",name="Huntmaster of the Federation",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false,iconicFamily="Federation"}),
})
local foldMap=table.freeze({[201]="é"})
local function folded(str)
 if utf8.len(str)==#str then return str:lower() end
 local out={}
 for _,c in utf8.codes(str) do
  out[#out+1]=c<128 and string.char(c):lower() or foldMap[c] or utf8.char(c)
 end
 return table.concat(out)
end
local indexById,indexOrder={},{}
local function addIndex(r)
 indexById[r.id]=r
 indexOrder[#indexOrder+1]=r.id
end
for _,r in ipairs(indexAdditions) do addIndex(r) end
for _,saved in ipairs(archive) do
 local observation=indexById[saved.id]
 if observation then
  local merged=table.clone(saved)
  -- The historic lane keeps its prior titles and provenance notes. The local
  -- market filter uses the type/class and sale observation from the vetted sample.
  merged.status=observation.status
  merged.offSale=observation.offSale
  merged.hasResellers=observation.hasResellers
  merged.iconicFamily=observation.iconicFamily
  indexById[saved.id]=table.freeze(merged)
 else addIndex(saved) end
end
local indexKey={}
for _,id in ipairs(indexOrder) do
 local r=indexById[id]
 indexKey[id]=folded(r.name.." "..r.category.." "..r.status.." "..(r.iconicFamily or ""))
end
local savedIdentities={}
for _,r in ipairs(archive) do savedIdentities[r]=true end
for _,r in pairs(indexById) do savedIdentities[r]=true end
table.freeze(savedIdentities)
table.sort(indexOrder,function(a,b)
 local ak,bk=indexKey[a],indexKey[b]
 if ak~=bk then return ak<bk end
 return tonumber(a)<tonumber(b)
end)

local historySeeds=table.freeze({
 ["1365767"]="Corroborated catalog history",["1029025"]="Corroborated catalog history",
 ["20573078"]="Corroborated catalog history",["2528067691"]="Corroborated catalog history",
 ["10468797"]="Curated historical gear reference",["98253569"]="Curated prize gear reference",
 ["97886188"]="Curated prize gear reference",["99254437"]="Curated prize gear reference",
 ["264611665"]="Curated intern program reference",["383223827"]="Curated historical event reference",
 ["172309919"]="Original footage · V7 10:10",["9255011"]="Original footage · V7 10:10",
 ["147144571"]="Original footage · V7 10:10",["628769409"]="Original footage · V7 10:10",
 ["76059498"]="Original footage · V7 10:10",["17173720"]="Original footage · V7 13:53",
 ["48545806"]="Original footage · V6 01:15 and 01:44",
 ["21070012"]="Original footage · V6 01:44",["31101391"]="Original footage · V6 01:44",
 ["1031429"]="Original footage · V6 01:44",["72082328"]="Original footage · V6 01:44",
 ["162067148"]="Curated official accessory reference",["1158416"]="Curated official accessory reference",
 ["68603324"]="Curated historical gear reference",["76063110"]="Curated official accessory reference",
})
local PAGE_SIZE=16
local documentedSavedPrimaryOff=table.freeze({
 -- Direct official item receipts in the L2 evidence: primary off sale, not a resale or ownership claim.
 ["10468797"]=19,["98253569"]=19,["383223827"]=8,
})
local roleRefs=table.freeze({
 ["10468797"]={19,"Admin reference","admin"},
 ["264611665"]={8,"Staff program","staff"},
 ["169602388"]={19,"Staff program","staff"},
 ["98253569"]={19,"Contest prize","prize"},
 ["97886188"]={19,"Contest prize","prize"},
 ["99254437"]={19,"Contest prize","prize"},
 ["383223827"]={8,"Event reference","event"},
})
local function roleFor(r)
 local role=roleRefs[r.id]
 return role and role[1]==r.nativeType and role or nil
end
local function classMatches(r,which)
 if which=="all" then return true end
 if which=="limited" then return r.status=="Limited" end
 if which=="limited_u" then return r.status=="Limited U" end
 if which=="off_sale" then
  if r.offSale~=nil then return r.offSale==true end
  -- Cases explicitly recorded as off-sale in the preserved archive, not inferred from price.
  return r.status=="Off-sale" or r.status=="Roblox collectible · off sale observed"
   or (savedIdentities[r] and documentedSavedPrimaryOff[r.id]==r.nativeType)
 end
 if which=="gear" then return r.nativeType==19 end
 return which=="historical" and historySeeds[r.id]~=nil
end
local function indexedRows(criteria)
 local rows={}
 local searchText=folded(criteria.keyword or "")
 local function add(r,key)
  local match
  if searchText=="iconic" and criteria.id==nil then
   match=r.iconicFamily~=nil
  elseif searchText=="admin" and criteria.id==nil then
   local role=roleFor(r)
   match=role~=nil and role[3]=="admin"
  else
   match=criteria.id~=nil or searchText=="" or key:find(searchText,1,true)
    or (historySeeds[r.id] and folded(historySeeds[r.id]):find(searchText,1,true))
    or (roleFor(r) and roleFor(r)[2]:lower():find(searchText,1,true))
  end
  if classMatches(r,criteria.scope) and match then rows[#rows+1]=r end
 end
 if criteria.id~=nil then
  local id=string.format("%.0f",criteria.id)
  local r=indexById[id]
  if r then add(r,indexKey[id]) end
 else
  for _,id in ipairs(indexOrder) do add(indexById[id],indexKey[id]) end
 end
 return rows
end
local function localModel(criteria)
 local full=indexedRows(criteria)
 return {criteria=criteria,indexed=true,full=full,head=1,tail=math.max(1,math.ceil(#full/PAGE_SIZE)),page=1,finished=true}
end
local function localPage(model)
 local rows={}
 local start=(model.page-1)*PAGE_SIZE+1
 for i=start,math.min(start+PAGE_SIZE-1,#model.full) do rows[#rows+1]=model.full[i] end
 return rows
end
local function liveSlice(model)
 local full=model.pages[model.page] or {}
 local count=math.max(1,math.ceil(#full/PAGE_SIZE))
 local offset=(math.clamp(model.slice or 1,1,count)-1)*PAGE_SIZE
 local rows={}
 for i=offset+1,math.min(offset+PAGE_SIZE,#full) do rows[#rows+1]=full[i] end
 return rows,count
end
local function historyModel(criteria,rows)
 return {criteria=criteria,indexed=true,full=rows,head=1,tail=math.max(1,math.ceil(#rows/PAGE_SIZE)),page=1,finished=true}
end
local function historicalRows(criteria)
 local rows={}
 local key=(criteria.keyword or ""):lower()
 for _,r in ipairs(archive) do
  if historySeeds[r.id] and ((criteria.id~=nil and tonumber(r.id)==criteria.id)
    or (criteria.id==nil and (key=="" or r.name:lower():find(key,1,true) or r.category:lower():find(key,1,true)
        or historySeeds[r.id]:lower():find(key,1,true)))) then
   rows[#rows+1]=r
  end
 end
 return rows
end

local function catalogueLayout(h,selected,live)
 local short=h<340
 local footer=short and 28 or 40
 local listY=selected and (short and 70 or 94) or (live and (short and 139 or 190) or (short and 69 or 96))
 return {
  short=short,headerH=short and 28 or 41,navY=short and 30 or 46,navH=short and 32 or 40,
  scopeY=short and 65 or 90,scopeH=short and 32 or 44,
  searchY=short and 101 or 140,searchH=short and 34 or 44,
  footer=footer,listY=listY,listH=math.max(0,h-listY-footer-2)
 }
end
local function scopeGeometry(w,h,g)
 local compact=w<400
 local wrap=compact and not g.short and g.listH>=85
 local cols=wrap and 3 or 6
 local gap=4
 local scroll=compact and not wrap
 local each=scroll and 68 or math.floor((w-20-(cols-1)*gap)/cols)
 local extra=wrap and g.scopeH+gap or 0
 return {cols=cols,gap=gap,scroll=scroll,each=each,extra=extra,span=each*cols+gap*(cols-1),
  searchY=g.searchY+extra,listY=g.listY+extra,listH=math.max(0,g.listH-extra)}
end
local function cardGeometry(width,listH,short)
 local gap=8
 local cols=width>=810 and 5 or width>=600 and 4 or width>=430 and 3 or width>=264 and 2 or 1
 local cw=math.floor((width-4-(cols-1)*gap)/cols)
 local art=math.max(48,cw-12)
 if short then art=math.min(art,math.clamp(listH-82,54,86)) end
 -- Below 120px of chip space, two short chips may require independent lines.
 -- Reserve all three lines so Off Sale, a role chip, and the access line never overlap.
 local ch=art+(cw-16<120 and 134 or 112)
 return cols,gap,cw,art,ch
end
local function badgeGeometry(width,tags)
 local x,row=0,0
 local layouts={}
 for _,tag in ipairs(tags) do
  local w=math.min(tag[2],width)
  if x>0 and x+w>width then x=0;row+=1 end
  layouts[#layouts+1]={x,row,w}
  x+=w+4
 end
 return layouts,row+1
end

local rigid={[8]=true,[41]=true,[42]=true,[43]=true,[44]=true,[45]=true,[46]=true,[47]=true}

local knownBrandAssets={[10855907451]=true} -- TH Monogram Backpack: metadata only.
local function mediaAllowed(r)
 return r and rigid[r.nativeType] and not knownBrandAssets[tonumber(r.id)]
end
local function gridMediaAllowed(r)
 if not mediaAllowed(r) or not (savedIdentities[r] or r.nativeVerified==true) then return false end
 if type(r.id)~="string" or not r.id:match("^[1-9]%d*$") then return false end
 local id=tonumber(r.id)
 return id~=nil and id<9007199254740992 and id==math.floor(id) and string.format("%.0f",id)==r.id
end
local function badges(r)
 local out={}
 if r.status=="Limited" then out[#out+1]={"Limited",54,"DDF3E5","205A36"} end
 if r.status=="Limited U" then out[#out+1]={"Limited U",62,"D7EEE8","134B45"} end
 if r.offSale==true or (r.offSale==nil and classMatches(r,"off_sale")) then
  out[#out+1]={"Off Sale",54,"E8EDF3","3E4C60"}
 end
 local role=roleFor(r)
 if role then
  if role[3]=="admin" then out[#out+1]={role[2],95,"FFEDCE","623D00"}
  elseif role[3]=="staff" then out[#out+1]={role[2],92,"E5E7F9","3C4083"}
  elseif role[3]=="prize" then out[#out+1]={role[2],80,"FFF0D7","664000"}
  else out[#out+1]={role[2],94,"E9EDF5","3A4A63"} end
 end
 return out
end


local function restore(scrollKey,thisKey,oldY,listRestore,selected)
 local oldScroll=oldY and {CanvasPosition={Y=oldY}} or nil
 local oldAt=scrollKey==thisKey and oldScroll and oldScroll.CanvasPosition.Y or 0
 if not selected and listRestore then
  if listRestore.key==thisKey then oldAt=listRestore.y end
  listRestore=nil
 end

 return oldAt,listRestore
end
local function record(id) return indexById[id] end
local function names(tags)
 local out={}
 for _,item in ipairs(tags) do out[item[1]]=true end
 return out
end
assert(#indexOrder==489 and #historicalRows(A5.criteria("","historical"))==25)
local full=localModel(A5.criteria("","all"))
assert(full.tail==31)
local seen={}
for p=1,full.tail do
 full.page=p;local rows=localPage(full)
 assert(#rows==(p<31 and 16 or 9))
 for _,r in ipairs(rows) do assert(not seen[r.id]);seen[r.id]=true end
end
local native=A5.new(A5.criteria("","all"))
local rows={}
for i=1,30 do
 rows[i]={Id=1000000+i,Name="Sample "..i,ItemType="Asset",CreatorType="User",CreatorTargetId=1,
 AssetType="Hat",ItemRestrictions=i%2==0 and {"Limited"} or {"LimitedUnique"},PriceStatus="Off Sale"}
end
assert(#A5.append(native,rows)==30);native.page=1
local first,slices=liveSlice(native);assert(#first==16 and slices==2 and first[16].id=="1000016")
native.slice=2
local last=liveSlice(native);assert(#last==14 and last[1].id=="1000017" and last[14].id=="1000030")
local blank={pages={{}},page=1}
local b,c=liveSlice(blank);assert(#b==0 and c==1)
assert(gridMediaAllowed(first[1]) and gridMediaAllowed(record("1365767")))
assert(not gridMediaAllowed({id="1365767",nativeType=8}) and not gridMediaAllowed({id="00001",nativeType=8,nativeVerified=true}))
assert(not gridMediaAllowed(record("10468797")) and not gridMediaAllowed(record("10855907451")))
assert(not gridMediaAllowed({id="1000001",nativeType=18,nativeVerified=true}))
local roles={}
for _,id in ipairs({"10468797","264611665","169602388","98253569","97886188","99254437","383223827"}) do
 roles[#roles+1]=record(id)
end
local admin=names(badges(record("10468797")))
assert(admin["Admin reference"] and admin["Off Sale"] and not admin["Contest prize"])
local prize=names(badges(record("98253569")))
assert(prize["Limited U"] and prize["Off Sale"] and prize["Contest prize"] and not prize["Admin reference"])
assert(names(badges(record("264611665")))["Staff program"] and names(badges(record("383223827")))["Event reference"])
local onlyAdmin=indexedRows(A5.criteria("Admin","all"))
assert(#onlyAdmin==1 and onlyAdmin[1].id=="10468797")
local key="archive:all:all:Dominus/2/1"
local offset,state=restore("detail",key,10,{key=key,y=287},false)
assert(offset==287 and state==nil)
offset,state=restore("detail",key,10,{key=key.."-old",y=287},false)
assert(offset==0 and state==nil)
offset,state=restore("detail","detail",102,{key=key,y=287},true)
assert(offset==102 and state~=nil)
for _,vw in ipairs({160,240,280,300,320,360,390,540,749,1024,1440}) do
 for _,vh in ipairs({170,240,331,360,500,844}) do
  local w,h=math.min(902,vw-18),math.min(vw<530 and 696 or 644,vh-29)
  local ordinary=catalogueLayout(h,false,true)
  local scope=scopeGeometry(w,h,ordinary)
  assert(scope.listH==0 or scope.listY+scope.listH<=h-ordinary.footer-2)
  local cols,gap,cw,art,ch=cardGeometry(w-20,scope.listH,ordinary.short)
  assert(2+(cols-1)*(cw+gap)+cw<=w-20)
  if vw==320 then assert(cols==2 and cw-16==119) end
  if vw==749 and vh==331 then
   assert(ordinary.short and art+52+18<=scope.listH,"short landscape first badge visible")
  end
  for _,r in ipairs(roles) do
   local tags=badges(r)
   local spots=badgeGeometry(cw-16,tags)
   for i,spot in ipairs(spots) do
    assert(spot[1]+spot[3]<=cw-16)
    assert(art+52+spot[2]*21+18<=ch-20,"badge overlaps game access")
    assert(spot[3]>=tags[i][2]-1,"label slot narrower than its measured minimum")
   end
  end
 end
end
print("L5 489 / 31 local pages / 16 max native tile URIs per mount; live page slices 16 + 14 preserve all 30 records.")
print("PASS: source + tile checks, Gear/classic-face/known-brand no media, separate badges/admin shortlist, 320px 3-chip bounds, 749x331 badge visibility, and exact Back offset restoration.")
