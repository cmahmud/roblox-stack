return {["ServerScriptService/Config/PoolRegistry"]=[==[
-- ServerScriptService/Config/PoolRegistry.luau
-- Server-only reward pool loader. Mirrors OfficialRegistry from TicketDeckV4.
-- NEVER replicate to clients (hidden odds).
local PoolRegistry = {}

-- v2.3.1: a retired draw ticket is reassigned inside its own rarity; owned item
-- records are immutable. Nil/false/ID are distinct: ordinary/hold/reassigned.
local DRAW_REDIRECT = table.freeze({
	[1081240] = 1032641, -- Got Milk Visor
	[1532388] = 17173665, -- Legendary Egg of Gygax
	[5785985] = 34111862, -- Rusty Tetramino of Competence
	[5786026] = 119085466, -- Silver Tetramino of Accomplishment
	[5786047] = 15727771, -- Gold Tetramino of Mastery
	[22823649] = 78621687, -- Kindergarten Cop
	[24830979] = 153028352, -- Blue Fabergé Egg
	[24832618] = 26943415, -- Red Fabergé Egg
	[24832637] = 250395444, -- Green Fabergé Egg
	[31149244] = 226189986, -- Golden Fabergé Egg of Hivemind
	[31149956] = 94266158, -- Hot Pink Fabergé Egg
	[65417509] = 62679779, -- Level Up Troll - Level Up Prize
	[76692101] = 76692291, -- Charles Babbage Fabergé Egg
	[76692318] = 3267569146, -- Azurewrath Fabergé Egg
	[76692582] = 153581866, -- Ruby Filigree Fabergé Egg
	[93716784] = 133360542, -- Jack O' The Mist - A Target Exclusive
	[102614621] = 76692143, -- Dreamweaver Fabergé Egg
	[102618069] = 138932273, -- Royal Fabergé Egg
	[110705006] = 119040562647325, -- Regal Dragon Fabergé Egg
	[115363212] = 2316714645, -- The Maker Fedora
	[151787490] = 72082097, -- Brilliant Samurai
	[152980504] = 331486631, -- Aqua Fabergé Egg of Never-ending Winter
	[152980562] = 1016167673, -- Elegant Fabergé Egg of Fancy Times
	[152980754] = 398673908, -- Black Iron Fabergé Egg
	[152980818] = 74939534, -- Gilded Fabergé Egg of Bygone Days
	[153563851] = 11188705, -- Ruby Fabergé Egg of Sparkle Time
	[154818967] = 293316320, -- Bay Area Maker Top Hat 2014
	[173780221] = 2397732794, -- Cookie Clicker Crown
	[244097060] = 169284783, -- Maker Wrench Pack 2015
	[928819079] = 136171998, -- Overseer Overload Headphones
	[6803404717] = 24826640, -- GucciGhost Bag
	[6807139994] = 250364732, -- GucciGhost Bag
	[8763364938] = 96678344, -- Super Bowl LVI Crown
	[8785277745] = 1744071203, -- Cincinnati Bengals Super Bowl LVI Helmet
	[8785294898] = 1241183979, -- Los Angeles Rams Super Bowl LVI Helmet
	[10159872338] = 250394348, -- BURBERRY LOLA BAG - GEM 1.0
	[10159911699] = 96079422, -- BURBERRY LOLA BAG - GEM 3.0
	[10159934779] = 42781787, -- BURBERRY LOLA BAG - NIMBUS 1.0
	[10159948454] = 124730147, -- BURBERRY LOLA BAG - NIMBUS 3.0
	[10161485821] = 243854130, -- BURBERRY LOLA BAG - HYDRO 1.0
	[10161498326] = 190204972, -- BURBERRY LOLA BAG - HYDRO 3.0
	[10161512424] = 1191142249, -- BURBERRY LOLA BAG - BLOOM 1.0
	[10161528810] = 244160118, -- BURBERRY LOLA BAG - BLOOM 3.0
	[10161543780] = 10860580, -- BURBERRY LOLA BAG - REFLEX 1.0
	[10161556185] = 18803866, -- BURBERRY LOLA BAG - REFLEX 3.0
	[10370321127] = 111971346951906, -- White Fedora - George Ezra
	[10467139030] = 139152348, -- Joaquin's Guitar
	[10467162863] = 58247707, -- XXL Basketball Head
	[10467173753] = 18729820, -- Guardian Angel Wings
	[10467314620] = 1609384691, -- Black Headphones
	[10467322128] = 2566017817, -- Gold Headphones
	[10487204569] = 128158768, -- NARS Lip Crossbody Bag 1.0
	[10487228860] = 28278529, -- NARS Lip Crossbody Bag 3.0
	[10714092124] = 76692172, -- NARS Holographic Backpack 1.0
	[10714116899] = 153563557, -- NARS Holographic Backpack 3.0
	[10856293131] = 1974901902, -- XXL Football Head
	[10857332979] = 42846005, -- NARS Yachiyo Brush Back Accessory
	[10927612825] = 55224802, -- NARS Black Sunglasses with Spikes
	[11123556756] = 105342700, -- Lip Guard Grills
	[11235114092] = 152980606, -- TH Calavera Bag
	[11394133357] = 69228932, -- Elton John - Feather Neck Piece
	[11452955059] = 31541373, -- Elton John - Classic Hair
	[11453075278] = 1532395, -- Elton John Eyewear - The Elton
	[11530449367] = 31157811, -- Elton John - Elton Earring
	[11564129929] = 390972175, -- Elton John x Karlie Kloss Headphones
	[11631083376] = 23962549, -- Gobble Gobble Googly Eyes
	[11814935276] = 20573098, -- Karlie’s Winter Krown
	[11821652461] = 90716909, -- Queen's Winter Tiara - Mariah Carey
	[11821664799] = 1229962410, -- Golden Sleigh - Mariah Carey
	[11821667294] = 553878047, -- Golden Butterfly Wings - Mariah Carey
	[11829528061] = 13121630, -- Googly Eye Shark Hat
	[12279887415] = 493492747, -- 2 Baddies Fur Hat - NCT 127
	[12716490360] = 94262384, -- Man City Crown
	[6803395856] = false, -- existing partner hold
	[6803397504] = false, -- existing partner hold
	[6803398976] = false, -- existing partner hold
	[6803400584] = false, -- existing partner hold
	[6803401743] = false, -- existing partner hold
	[6803402872] = false, -- existing partner hold
	[6803403781] = false, -- existing partner hold
	[6803405665] = false, -- existing partner hold
	[6803407328] = false, -- existing partner hold
	[6803410579] = false, -- existing partner hold
	[6803412842] = false, -- existing partner hold
	[6803423284] = false, -- existing partner hold
	[6807133411] = false, -- existing partner hold
	[6807134749] = false, -- existing partner hold
	[6807135859] = false, -- existing partner hold
	[6807137300] = false, -- existing partner hold
	[6807138720] = false, -- existing partner hold
	[6807141494] = false, -- existing partner hold
	[6815676017] = false, -- existing partner hold
	[7212273948] = false, -- existing partner hold
	[7212280564] = false, -- existing partner hold
	[7212291640] = false, -- existing partner hold
	[7592004548] = false, -- existing partner hold
	[7592026396] = false, -- existing partner hold
	[7592037079] = false, -- existing partner hold
	[8194165059] = false, -- existing partner hold
	[8198278666] = false, -- existing partner hold
	[8198290657] = false, -- existing partner hold
	[8198301926] = false, -- existing partner hold
	[8274214179] = false, -- existing partner hold
	[8769448867] = false, -- existing partner hold
	[8769466816] = false, -- existing partner hold
	[8769478056] = false, -- existing partner hold
	[8853093338] = false, -- existing partner hold
	[8853097484] = false, -- existing partner hold
	[8853102495] = false, -- existing partner hold
	[8853111709] = false, -- existing partner hold
	[8853117992] = false, -- existing partner hold
	[8853127057] = false, -- existing partner hold
	[9063024415] = false, -- existing partner hold
	[9527968627] = false, -- existing partner hold
	[9731852643] = false, -- existing partner hold
	[9731869178] = false, -- existing partner hold
	[9838284017] = false, -- existing partner hold
	[9838318899] = false, -- existing partner hold
	[9838329727] = false, -- existing partner hold
	[9838436229] = false, -- existing partner hold
	[10787163819] = false, -- existing partner hold
	[10855907451] = false, -- existing partner hold
	[10855932882] = false, -- existing partner hold
	[11401152997] = false, -- existing partner hold
	[11401257331] = false, -- existing partner hold
	[11401261753] = false, -- existing partner hold
	[11700893543] = false, -- existing partner hold
	[11700905898] = false, -- existing partner hold
	[11700912778] = false, -- existing partner hold
	[11700921895] = false, -- existing partner hold
	[11700927610] = false, -- existing partner hold
	[91535358583798] = false, -- existing partner hold
	[120775589983394] = false, -- existing partner hold
	[126300691030381] = false, -- existing partner hold
	[131864409972681] = false, -- existing partner hold
	[133276859143098] = false, -- existing partner hold
})


function PoolRegistry.build(cfg, shards)
	local rows, byId, tiers, odds, widths = {}, {}, {}, {}, {}
	for i = 1, 7 do
		tiers[i] = {}
	end
	local highestUnit = 0
	local rowNumber,dropRows = {},{}
	for _, shard in ipairs(shards) do
		for _, t in ipairs(shard) do
			local id, name, kind, tier, unit = t[1], t[2], t[3], t[4], t[5]
			local localId = tonumber(id)
			local key = "reference:" .. id
			assert(not byId[localId] and localId < 9007199254740992 and string.format("%.0f", localId) == id, "Duplicate/invalid item id: " .. tostring(id))
			assert(kind == 8 or (kind >= 41 and kind <= 47), "Invalid nativeType: " .. tostring(kind))
			assert(tiers[tier] and unit >= 1 and unit % 1 == 0, "Invalid tier/unit: " .. tostring(id))
			local entry = table.freeze({
				name,
				tier,
				unit,
				id = key,
				localId = localId,
				assetId = id,
				name = name,
				art = tier,
				rarity = tier,
				unitValue = unit,
				nativeType = kind,
				permission = "local-experience-copy",
			})
			rows[#rows + 1] = entry
			byId[localId] = entry
			rowNumber[localId] = #rows
			if unit > highestUnit then
				highestUnit = unit
			end
		end
	end
	-- Keep stable entry/index mapping for old inventories. Only eligible IDs go
	-- into public art suggestions and the exact/luck/batch draw tables.
	for index, entry in ipairs(rows) do
		local redirect = DRAW_REDIRECT[entry.localId]
		if redirect == nil then
			dropRows[#dropRows + 1] = entry
		end
		if redirect ~= false then
			local ticket = if redirect == nil then index else rowNumber[redirect]
			local target = assert(ticket and rows[ticket], "Invalid replacement draw ID")
			assert(target.rarity == entry.rarity and DRAW_REDIRECT[target.localId] == nil, "Invalid replacement rarity/hold")
			local tier = tiers[entry.rarity]
			tier[#tier + 1] = ticket
		end
	end
	for t = 1, 7 do
		assert(#tiers[t] > 0, "Empty tier: " .. tostring(t))
		table.freeze(tiers[t])
	end
	for case = 1, 7 do
		local c = cfg[case]
		local total = 0
		for t = 1, 7 do
			total += #tiers[t] * c[3][t]
		end
		assert(total == c[4] and total > 0 and total < 2147483648, "Ticket total mismatch for case " .. tostring(case))
		odds[case] = table.freeze(c[2])
		widths[case] = table.freeze(c[3])
	end

	local M = {
		rows = table.freeze(rows),
		dropRows = table.freeze(dropRows),
		byId = table.freeze(byId),
		odds = table.freeze(odds),
		widths = table.freeze(widths),
		tiers = table.freeze(tiers),
		cfg = cfg,
		highestUnit = highestUnit,
	}

	function M.atTicket(case, ticket)
		local c = cfg[case]
		if not c or ticket < 1 or ticket > c[4] or ticket % 1 ~= 0 then
			return nil
		end
		for t = 1, 7 do
			local per = widths[case][t]
			local n = per * #tiers[t]
			if ticket <= n then
				return tiers[t][math.floor((ticket - 1) / per) + 1]
			end
			ticket -= n
		end
		return nil
	end

	function M.total(case)
		return cfg[case] and cfg[case][4] or 0
	end

	function M.price(case)
		return cfg[case] and cfg[case][1] or nil
	end

	return table.freeze(M)
end

local _cached
function PoolRegistry.get()
	if _cached then return _cached end
	local cfgModule = script.Parent:FindFirstChild("CaseConfig")
	local poolsFolder = script.Parent:FindFirstChild("RewardPools")
	if not cfgModule or not poolsFolder then
		error("PoolRegistry.get() requires CaseConfig and RewardPools siblings")
	end
	local cfg = require(cfgModule)
	local shards = {}
	for i = 1, 8 do
		local shard = assert(poolsFolder:FindFirstChild(string.format("Data%02d", i)), "Missing RewardPools/Data" .. string.format("%02d", i))
		shards[i] = require(shard)
	end
	_cached = PoolRegistry.build(cfg, shards)
	return _cached
end

return table.freeze(PoolRegistry)
]==]}
