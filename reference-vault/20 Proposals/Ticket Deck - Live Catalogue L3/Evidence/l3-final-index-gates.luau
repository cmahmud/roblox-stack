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
        local scopes={all=true,limited=true,off_sale=true,historical=true,gear=true}
        function M.criteria(text,scope)
            if not scopes[scope] or type(text)~="string" or #text>120 or not utf8.len(text) or text:find("%c") then return nil end
            text=text:match("^%s*(.-)%s*$")
            if text:match("^%d+$") then
                local id=tonumber(text)
                if assetId(id)~=text then return nil end
                return {key=scope..":"..text,id=id,scope=scope,limited=scope=="limited"}
            end
            return {key=scope..":"..text,keyword=text,scope=scope,limited=scope=="limited"}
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
            if criteria.limited and (conflict or not (limited or unique)) then return nil end
            local label=conflict and "Limited class unverified"
                or (unique and "Limited U" or (limited and "Limited" or (collectible and "Roblox collectible" or "Catalogue reference")))
            local sale=type(row.PriceStatus)=="string" and row.PriceStatus:lower():gsub("[%s_%-]","") or ""
            local offSale=sale=="offsale"
            if criteria.scope=="off_sale" and not offSale then return nil end
            local availability=offSale and "Off sale (reported)" or "Sale status not shown"
            if row.HasResellers==true then availability=availability.." · resale available" end
            return {id=id,name=name,nativeType=kind[2],category=kind[3],status=label,availability=availability,offSale=offSale}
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
table.freeze({id="1045408",name="Teapot Hat",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="1048037",name="Bighead",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1080949",name="Bunny Ears",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1081300",name="Golden Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1082932",name="Traffic Cone",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1098282",name="Lampshade",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1365767",name="Valkyrie Helm",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1563352",name="Green Banded Top Hat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="4765718",name="The Riddling Skull",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="6379764",name="Racing Helmet",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="6512277",name="Tixsplosion",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="9254254",name="Rubber Duckie",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="9255011",name="Silverthorn Antlers",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="10748238",name="Heat Vision Goggles",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="11188705",name="Take a Chance",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="11297746",name="White Ninja Headband of the Unimpeachable Soul",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="11844853",name="Turbo Builders Club Hard Hat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="13334984",name="Summertime 2009 R&R&R",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="13370505",name="Dark Cerulean Crown of Ozymandias",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="14463095",name="Pinstripe Fedora",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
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
table.freeze({id="22151762",name="Heart Hat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="22547617",name="The Crown of Nachos",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="24826737",name="POW! To the Moon! Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="24826800",name="Specular Egg of Red, No Blue",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="24826811",name="Agonizingly Ugly Egg of Screensplat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="24826840",name="Unassuming Egg of Shyness",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="31046644",name="Crown of the Undead Hoard",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="31764774",name="Bone Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="32857966",name="Lightning Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="33810096",name="Mildly Disturbing Mask",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="37182663",name="Vampire Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="42781787",name="Christmas Tree",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="42781797",name="Candy Cane Cap",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="42846005",name="Snowflake Winter Cap",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="44113968",name="Kuddle E. Koala",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="51245998",name="Zipper Cap",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="63239668",name="Bat Tie",nativeType=43,status="Limited",category="Neck",offSale=true,hasResellers=true}),
table.freeze({id="67201186",name="Holiday Starlights Cap",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="67995955",name="Spring into Christmas",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="67996263",name="Deluxe Ninja Swordpack",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="71484026",name="Sinister Branches",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="74174927",name="Panda Knit",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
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
table.freeze({id="89615342",name="Feathered Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="91675439",name="Ultimate Victory",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="96678344",name="LOL Day Cap",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="98347611",name="Kleos Themis",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="100425864",name="Deluxe Game Headset",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="100933389",name="Cataclysmic Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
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
table.freeze({id="121389389",name="Business Cat",nativeType=44,status="Limited",category="Shoulder",offSale=true,hasResellers=true}),
table.freeze({id="128159229",name="Snow Leopard Fedora",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="128217885",name="Fall Fairy",nativeType=44,status="Limited",category="Shoulder",offSale=true,hasResellers=true}),
table.freeze({id="138844851",name="Reindeer Cap",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="140469731",name="Festive Narwhal",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="141740648",name="Starry Sleeping Cap",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="146082923",name="Energy Crown of the Farthest Universe",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="146083020",name="Katana Crown of the Silent Sun",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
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
table.freeze({id="158068226",name="ROBLOX Camo Cap",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="162066057",name="Adurite Antlers",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="166896278",name="Bacon Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="169285139",name="Crown of Fire",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="172309919",name="Workclock Headphones",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="173780221",name="Cookie Clicker Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="173783297",name="SFOTH IV Crown of Fire",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="175134660",name="Rain Bophones",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="184745025",name="Halloween Baseball Cap 2014",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="187483689",name="Pumpkin Piephones",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="190204972",name="Frozen Swordpack",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="193696364",name="Purple Ice Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="193696583",name="Red Ice Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="241670187",name="Broken Tee Vee",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="243009946",name="Ultimate Competition Laser Swordpack",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="243773447",name="May Day Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="250364732",name="Lime Glasses",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="250395444",name="Pink Eye",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="321570512",name="Chill Cap",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="327317662",name="Hanukkah Beanie",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="327318670",name="Blue Top Hat with White Band",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="330295337",name="Frozen Swordpack Crown of the Northern Tundra",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="332744533",name="Super Happy Elf Hat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="334620737",name="Mei Mei’s Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="343585234",name="Periastron Crown",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="385892357",name="Tix Vision Goggles",nativeType=42,status="Off-sale",category="Face accessory",offSale=true,hasResellers=false}),
table.freeze({id="390970950",name="Paper Tix Hat",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="390972175",name="Tickets Tie",nativeType=43,status="Limited",category="Neck",offSale=true,hasResellers=true}),
table.freeze({id="398673908",name="Katana Traveling Pack",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="398674411",name="Black Iron Antlers",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="402757021",name="Recycled Cardboard Scarf",nativeType=43,status="Limited",category="Neck",offSale=true,hasResellers=true}),
table.freeze({id="439944384",name="Summer Bowler",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="450557238",name="8-Bit Clockwork Shades",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="507783603",name="Blue 8-Bit Antlers",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="532181076",name="Shoulder Shark Cat",nativeType=44,status="Limited",category="Shoulder",offSale=true,hasResellers=true}),
table.freeze({id="553970961",name="Green Queen of the Night",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="564449640",name="Beautiful Hair for Beautiful Space People",nativeType=41,status="Limited",category="Hair",offSale=true,hasResellers=true}),
table.freeze({id="928819079",name="Overseer Overload Headphones",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="928908332",name="Black Iron Commando",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="928911381",name="Viridian Animal Hoodie",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="987022351",name="Master of Disguise Mustache",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="1076256148",name="Hela’s Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="1076487699",name="Golden Cobra Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="1180428350",name="Farce of the Federation",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1180428959",name="Gingerbread Visor",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1191112079",name="Blizzard Beast Mode Bandana",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="1191142249",name="Hot Pink Snow Leopard Fedora",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1230403652",name="Camo Commando",nativeType=42,status="Limited U",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="1230404580",name="Back Axe Guitar",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="1241181117",name="Crown of Festive Lights",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="1241181482",name="Festive Bucket",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1380773753",name="Horns of Yesterday, Today",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1483713938",name="Crystal Crown of Silver",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="1556204905",name="Inkwell Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1556235379",name="Teapot Egg",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1609390589",name="Blue Traffic Cone",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1609402609",name="Black Iron Branches",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1665533709",name="DIY Wanwood Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="1678362868",name="Glorious Unicorn Headpiece",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1744233582",name="Mid-Summer Horns",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="1748592345",name="Battle Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="2470750640",name="Infernal Undead Immortal Sword",nativeType=46,status="Limited U",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="2470988022",name="Spider Antlers",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="2470988571",name="Spider Headphones",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="2528066922",name="Catrin Dia de Muertos Mask",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="2528067691",name="Catrina Dia de Muertos Mask",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="2566105661",name="Noob Attack: Laser Scythe Scuffle",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="2620416387",name="Noob Assist: Gingerbread Gratitude",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="2620478831",name="Pizza Bandit",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="2775925454",name="Celtic Knot Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="2830454962",name="Noob Attack: Frozen Crossbow Collision",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="2878664734",name="Noob Assist: Astronaut Action",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="3016210752",name="Rocket Eggscape",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="3016590511",name="Tallaheggsee, Zombie Slayer",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="3016722037",name="Eggcient Woolly Mammoth",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="3064215952",name="Royal Rabbit Ears",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="3267569146",name="Rainbow Pixels Bandana",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="3581868178",name="Goldrow",nativeType=44,status="Limited",category="Shoulder",offSale=true,hasResellers=true}),
table.freeze({id="3798231832",name="Party Unicorn Floatie",nativeType=47,status="Limited",category="Waist",offSale=true,hasResellers=true}),
table.freeze({id="3798239844",name="Frosting Flyers",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="3798243238",name="Party Fedora",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="3798248888",name="Cake Topper",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="3798251754",name="Sugar Shades",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="4390875496",name="Diamond Crystal Circlet",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="4390890198",name="Viridian Domino Crown",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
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
table.freeze({id="5731050224",name="Gold Crown of O’s",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="5731054790",name="Black Iron Crown of O’s",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="6803400584",name="Gucci Spiked Basketball Bag",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="6803401743",name="Gucci Sunglasses with Crystals",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="6803403781",name="Gucci GG Marmont Bag",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="6803404717",name="GucciGhost Bag",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="6803407328",name="Gucci Bloom Perfume",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="6803410579",name="Gucci Wide Brim Felt Hat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="6803412842",name="Gucci Diamond-Framed Sunglasses",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="6803423284",name="Gucci Headband",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="7212291640",name="Royal Crown - KSI",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="7243860174",name="Osiris' Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="7584199117",name="Pumpkin Warrior Helmet",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="7674568912",name="Extreme Snowboarder",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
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
table.freeze({id="14475019074",name="Crown of Winter’s Frost",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="14475021971",name="Blade of Frozen Fury",nativeType=46,status="Limited U",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="14475035016",name="Winter Essentials",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="14524326503",name="Quadri-Skull Aura",nativeType=46,status="Limited U",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="14847637885",name="Spooky Pumpkin Head",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="15121267846",name="Blaring Blue Electric Guitar",nativeType=46,status="Limited U",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="15184919050",name="Blue Back-Strapped Snowboard",nativeType=46,status="Limited U",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="15381472359",name="Solar System Aura",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="16017997575",name="Manly Bee Hat",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="16477149823",name="Gold Clockwork Headphones",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="16491604946",name="Brilliant Unicorn Horn",nativeType=41,status="Limited U",category="Hair",offSale=true,hasResellers=true}),
table.freeze({id="16491634419",name="Striking White Owl Shoulder Pet",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="16820419839",name="Golden Crown of Clovers",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="16897146400",name="Spring Flower Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="16972690019",name="Atomic Blue Hairdo",nativeType=41,status="Limited",category="Hair",offSale=true,hasResellers=true}),
table.freeze({id="17266515535",name="Molten Lava Wings",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="17682484184",name="Extraterrestrial Shades",nativeType=42,status="Limited U",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="17756304457",name="Flaming Pink Horned Helmet",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="18237039997",name="Folded Robux Viking Helmet",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="73544396125434",name="Subspace Tripmine Wings",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="74029346462094",name="Specter Time Fedora",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="75323696152166",name="Crystallized Power Mask",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="76292007466829",name="Dark Guardian Angel",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="83492849231658",name="Sk14r",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="87714679176829",name="A Darker Presence",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="87983592197138",name="Lord of the Buxeration",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="89644207035550",name="Grand Crew Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="90860745406044",name="Golden Liberty Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="94554161324205",name="Crown of Petals",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="95188146402423",name="Striking Grim Reaper",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="98274162219743",name="2027 New Year Royalty Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="98640193201780",name="Crown of the Undisputed",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="102887469225690",name="Blue Inferno Skull",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="103238843491175",name="Tailflipped Hat",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="107334338147739",name="The Requiem",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="107587989163065",name="Boombox Buddy",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="110673146052704",name="Clockwork's Golden Shades",nativeType=42,status="Limited U",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="111971346951906",name="Winter Lodge Snowglobe",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="112243615546468",name="Ice Fire Ram Skull Helm",nativeType=8,status="Limited U",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="113052554269760",name="Entombed Miner's Headlamp",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="113598419875472",name="Helsworn Valkyrie",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="114706745345742",name="Frosty Fedora",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="119040562647325",name="Ember Guardia",nativeType=8,status="Limited",category="Hat",offSale=true,hasResellers=true}),
table.freeze({id="123375593579461",name="Roblox Innovation Awards 24 Ribbon Wings",nativeType=46,status="Limited",category="Back",offSale=true,hasResellers=true}),
table.freeze({id="125267967245744",name="Gem Crown",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="126300691030381",name="Crown of RIVALS",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="126892292563296",name="Bandana From Beyond",nativeType=42,status="Limited",category="Face accessory",offSale=true,hasResellers=true}),
table.freeze({id="130448026520738",name="Disgruntled Sheet Ghost",nativeType=44,status="Limited U",category="Shoulder",offSale=true,hasResellers=true}),
table.freeze({id="131864409972681",name="Deddy Bear Crown - Edgar Allen Crow",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="133276859143098",name="Deddy Bear Crown - Bones",nativeType=8,status="Off-sale",category="Hat",offSale=true,hasResellers=false}),
table.freeze({id="134938511887235",name="Anime Hair",nativeType=41,status="Limited U",category="Hair",offSale=true,hasResellers=true}),
table.freeze({id="136613436441070",name="Roblox Innovation Awards 24 Sparkle Buddy",nativeType=44,status="Limited",category="Shoulder",offSale=true,hasResellers=true}),
})
local foldMap=table.freeze({})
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
  indexById[saved.id]=table.freeze(merged)
 else addIndex(saved) end
end
local indexKey={}
for _,id in ipairs(indexOrder) do
 local r=indexById[id]
 indexKey[id]=folded(r.name.." "..r.category.." "..r.status)
end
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
local PAGE_SIZE=30
local function classMatches(r,which)
 if which=="all" then return true end
 if which=="limited" then return r.status=="Limited" or r.status=="Limited U" end
 if which=="off_sale" then
  if r.offSale~=nil then return r.offSale==true end
  -- Cases explicitly recorded as off-sale in the preserved archive, not inferred from price.
  return r.status=="Off-sale" or r.status=="Roblox collectible · off sale observed"
 end
 if which=="gear" then return r.nativeType==19 end
 return which=="historical" and historySeeds[r.id]~=nil
end
local function indexedRows(criteria)
 local rows={}
 local searchText=folded(criteria.keyword or "")
 local function add(r,key)
  if classMatches(r,criteria.scope) and (criteria.id~=nil or searchText==""
     or key:find(searchText,1,true)
     or (historySeeds[r.id] and folded(historySeeds[r.id]):find(searchText,1,true))) then
   rows[#rows+1]=r
  end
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


local mode,scope,query="archive","all",""
local model,stamp,status=nil,0,""
local calls=0
local function clearSelection()end
local function draw()end
local function runLive() calls+=1;error("Offline index attempted the native query path")end
local rigid={[8]=true,[41]=true,[42]=true,[43]=true,[44]=true,[45]=true,[46]=true,[47]=true}

local function search(advance)
 local crit=A5.criteria(query,scope)
 if not crit then status="Enter a valid accessory name or Roblox asset ID.";draw();return end
 if mode=="archive" then
  if advance then return end
  clearSelection();stamp+=1;model=localModel(crit);status="";draw();return
 end
 if scope=="historical" then
  if advance then return end
  clearSelection();stamp+=1
  model={criteria=crit,head=1,tail=1,page=1,finished=true,pages={historicalRows(crit)}}
  status="Historic reference index · not live coverage";draw();return
 end
 if pending then status="A Roblox lookup is already in progress.";draw();return end
 if advance and (not model or model.criteria.key~=crit.key or model.invalidCursor or model.finished or not model.cursor) then return end
 if not advance then
  if model and not model.invalidCursor and model.criteria.key==crit.key and model.tail>0 and os.clock()-model.lastResult<300 then
   clearSelection();status="";model.page=model.head;draw();return
  end
  clearSelection();stamp+=1;model=A5.new(crit)
 end
 local m=model
 local function retireCursor()
  m.invalidCursor=true
  m.finished=true
  m.cursor=nil
 end
 local went,msg=runLive(function()
  local cursor=m.cursor
  if crit.id then return AvatarEditor:GetBatchItemDetailsAsync({crit.id},Enum.AvatarItemType.Asset),nil,true end
  if advance then
   cursor:AdvanceToNextPageAsync()
  else
   local params=CatalogSearchParams.new()
   local types={}
   for _,name in ipairs(crit.scope=="gear" and {"Gear"} or A5.types) do
    local ok,entry=pcall(function() return Enum.AvatarAssetType[name] end)
    if ok and entry then types[#types+1]=entry end
   end
   params.CreatorType=Enum.CreatorTypeFilter.User;params.CreatorId=1;params.AssetTypes=types
   params.IncludeOffSale=true;params.Limit=30
   params.SalesTypeFilter=crit.limited and Enum.SalesTypeFilter.Collectibles or Enum.SalesTypeFilter.All
   if crit.keyword~="" then params.SearchKeyword=crit.keyword end
   cursor=AvatarEditor:SearchCatalogAsync(params)
  end
  return cursor:GetCurrentPage(),cursor,cursor.IsFinished
 end,function(list,cursor,finished)
  if model~=m then return end
  if not A5.append(m,list) then
   retireCursor();status="Unrecognized Roblox page. Start a fresh browse or search.";return
  end
  m.cursor=cursor;m.finished=finished==true;m.page=m.tail;m.lastResult=os.clock()
  status=""
 end,advance and retireCursor or nil)
 if not went and not advance and m.tail==0 then model=nil end
 status=went and "Looking up official Roblox records…" or msg
 draw()
end
local function switchScope(to)
 if scope==to then return end
 scope=to;stamp+=1;model=nil;clearSelection();status=""
 if mode=="archive" then
  local criteria=A5.criteria(query,scope)
  if criteria then model=localModel(criteria) else status="Enter a valid accessory name or Roblox asset ID." end
 end
 draw()
end
local knownBrandAssets={[10855907451]=true} -- TH Monogram Backpack: metadata only.
local function mediaAllowed(r)
 return r and rigid[r.nativeType] and not knownBrandAssets[tonumber(r.id)]
end
local function catalogueLayout(h,selected,live)
 local short=h<264
 local footer=short and 28 or 40
 local listY=selected and (short and 70 or 94) or (live and (short and 139 or 190) or (short and 69 or 96))
 return {
  short=short,headerH=short and 28 or 41,navY=short and 30 or 46,navH=short and 32 or 40,
  scopeY=short and 65 or 90,scopeH=short and 32 or 44,
  searchY=short and 101 or 140,searchH=short and 34 or 44,
  footer=footer,listY=listY,listH=math.max(0,h-listY-footer-2)
 }
end

assert(#archive==52 and #indexAdditions==292 and #indexOrder==335)
local all=localModel(A5.criteria("","all"))
assert(all.tail==12 and #localPage(all)==30)
local seen={}
for n=1,all.tail do
 all.page=n
 local rows=localPage(all)
 assert(#rows==(n<12 and 30 or 5))
 for _,r in ipairs(rows) do assert(not seen[r.id] and type(r.id)=="string");seen[r.id]=true end
end
assert(indexById["5731050224"] and #indexedRows(A5.criteria("GoLd CrOwn OF O’s","all"))==1)
assert(indexById["98274162219743"] and classMatches(indexById["98274162219743"],"off_sale"))
assert(#indexedRows(A5.criteria("98274162219743","all"))==1 and A5.criteria("098274162219743","all")==nil)
assert(#indexedRows(A5.criteria("98274162219743","limited"))==0 and indexById["98274162219743"].hasResellers==false)
assert(#historicalRows(A5.criteria("","historical"))==25 and #indexedRows(A5.criteria("","historical"))==25)
assert(indexById["10468797"] and #indexedRows(A5.criteria("10468797","gear"))==1 and indexById["10468797"].hasResellers==nil)
assert(#indexedRows(A5.criteria("10468797","limited"))==0 and #indexedRows(A5.criteria("417457461","off_sale"))==0)
assert(not mediaAllowed(indexById["10468797"]) and not mediaAllowed({id="1",nativeType=18}) and not mediaAllowed({id="10855907451",nativeType=46}))
local reseller,off=0,0
for _,r in ipairs(indexAdditions) do
 if r.hasResellers==true then reseller+=1 end
 if r.offSale==true then off+=1 end
end
assert(off==292 and reseller==253)
search(false);assert(#model.full==335 and #localPage(model)==30 and calls==0)
query="9255011";search(false);assert(#model.full==1 and model.full[1].name=="Silverthorn Antlers" and calls==0)
query=""
switchScope("historical");assert(#model.full==25 and calls==0)
switchScope("gear");assert(#model.full==6 and calls==0)
switchScope("off_sale");assert(#model.full>=292 and calls==0)
switchScope("limited");assert(#model.full>=253 and calls==0)
query="definitely no matching name here";search(false);assert(#model.full==0 and model.tail==1 and calls==0)
for _,h in ipairs({141,170,180,190,232,246,263,264,300,390,500}) do
 for _,selected in ipairs({false,true}) do
  local g=catalogueLayout(h,selected,true)
  if g.listH>0 then assert(g.listY+g.listH<=h-g.footer-2) end
  if not selected then assert(g.navY+g.navH<=g.scopeY and g.scopeY+g.scopeH<=g.searchY and g.searchY+g.searchH<=g.listY) end
 end
end
print(("L3 335 unique, 12 pages, 25 Legacy, %d local off-sale, %d classic limited, %d Gear; index calls %d"):format(
 #indexedRows(A5.criteria("","off_sale")),#indexedRows(A5.criteria("","limited")),#indexedRows(A5.criteria("","gear")),calls))
print("L3 exact IDs, case-folded names, strict gear/classic-face/known-brand media gates, and compact geometry passed.")
