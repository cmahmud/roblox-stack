-- Headless Luau test for rev 10 (L6b per-tier values, original case prices, Divine rename, 1.93x click income, ClassicStyle thresholds).
-- Formulas, thresholds, and label tables mirror TicketDeckV4.q3.luau (rev 10).

local function expectEq(actual, expected, msg)
	if actual ~= expected then
		error(string.format("ASSERT FAIL (%s): expected %s, got %s", msg, tostring(expected), tostring(actual)), 2)
	end
end

-- 1. Case prices (from CCOfficialCopyCaseConfig)
local casePrices = {2500, 5000, 17500, 50000, 125000, 250000, 1000000}
local expectedPrices = {
	[1] = 2500,    -- Common
	[2] = 5000,    -- Uncommon
	[3] = 17500,   -- Rare
	[4] = 50000,   -- Epic
	[5] = 125000,  -- Legendary
	[6] = 250000,  -- Mythical
	[7] = 1000000, -- Divine
}
expectEq(#casePrices, 7, "7 case prices")
for i = 1, 7 do
	expectEq(casePrices[i], expectedPrices[i], "case price index " .. i)
end

-- 2. Click income (round(1.93 * (base + Q3 bonus))), base = 10 + 5*rank, bonus = floor(max(0, rank-20)^2 / 18)
local Q3_EARLY_RANK = 20
local Q3_DIVISOR = 18
local Q3_CLICK_MULT = 1.93

local function q3BonusForRank(rank)
	local accrued = math.max(0, (math.floor(rank or 0)) - Q3_EARLY_RANK)
	return math.floor((accrued * accrued) / Q3_DIVISOR)
end

local function q3ClickTotal(base, bonus)
	return math.floor((base + bonus) * Q3_CLICK_MULT + 0.5)
end

local function q3TapOutcome(st, rank, active, base)
	local bonus = q3BonusForRank(rank)
	local basePaid = q3ClickTotal(base, 0)
	if active and st.charges > 0 and bonus > 0 then
		st.charges -= 1
		local total = q3ClickTotal(base, bonus)
		return {
			base = basePaid,
			bonus = total - basePaid,
			total = total,
			boosted = true,
			charges = st.charges,
		}
	end
	return {
		base = basePaid,
		bonus = 0,
		total = basePaid,
		boosted = false,
		charges = st.charges,
	}
end

local function displayClick(n)
	return math.floor(n * Q3_CLICK_MULT + 0.5) .. " / click"
end

-- Matches L6b Per-tier values/click.csv verbatim
local clickTable = {
	{rank = 0,    nextCost = 500,    plain = 19,   charged = 19},
	{rank = 1,    nextCost = 1000,   plain = 29,   charged = 29},
	{rank = 2,    nextCost = 1500,   plain = 39,   charged = 39},
	{rank = 5,    nextCost = 3000,   plain = 68,   charged = 68},
	{rank = 10,   nextCost = 5500,   plain = 116,  charged = 116},
	{rank = 20,   nextCost = 10500,  plain = 212,  charged = 212},
	{rank = 25,   nextCost = 13000,  plain = 261,  charged = 262},
	{rank = 50,   nextCost = 25500,  plain = 502,  charged = 598},
	{rank = 100,  nextCost = 50500,  plain = 984,  charged = 1669},
	{rank = 200,  nextCost = 100500, plain = 1949, charged = 5423},
	{rank = 500,  nextCost = 250500, plain = 4844, charged = 29548},
	{rank = 1000, nextCost = 500500, plain = 9669, charged = 112644},
}

for _, row in ipairs(clickTable) do
	local base = 10 + 5 * row.rank
	local cost = 500 + row.rank * 500
	expectEq(cost, row.nextCost, "click upgrade cost rank " .. row.rank)

	local stPlain = {charges = 0}
	local tp = q3TapOutcome(stPlain, row.rank, false, base)
	expectEq(tp.total, row.plain, "plain click rank " .. row.rank)
	expectEq(tp.base, row.plain, "plain click base rank " .. row.rank)
	expectEq(tp.bonus, 0, "plain click bonus rank " .. row.rank)
	expectEq(tp.boosted, false, "plain click not boosted rank " .. row.rank)

	local stCharged = {charges = 5}
	local tc = q3TapOutcome(stCharged, row.rank, true, base)
	expectEq(tc.total, row.charged, "charged click rank " .. row.rank)
	expectEq(tc.base + tc.bonus, tc.total, "tap log base+bonus==total rank " .. row.rank)
	local rawBonus = q3BonusForRank(row.rank)
	if rawBonus > 0 then
		expectEq(tc.boosted, true, "charge spent when bonus>0 rank " .. row.rank)
		expectEq(stCharged.charges, 4, "1 charge consumed rank " .. row.rank)
	else
		expectEq(tc.boosted, false, "no charge spent when bonus==0 rank " .. row.rank)
		expectEq(stCharged.charges, 5, "0 charges consumed rank " .. row.rank)
	end
end

-- Click Power upgrade display matches multiplied payout
expectEq(displayClick(10), "19 / click", "rank 0 display")
expectEq(displayClick(15), "29 / click", "rank 1 display")
expectEq(displayClick(35), "68 / click", "rank 5 display")

-- HUD extra matches charged - plain
expectEq(q3ClickTotal(10 + 5 * 50, q3BonusForRank(50)) - q3ClickTotal(10 + 5 * 50, 0), 96, "HUD extra rank 50")
expectEq(q3ClickTotal(10 + 5 * 25, q3BonusForRank(25)) - q3ClickTotal(10 + 5 * 25, 0), 1, "HUD extra rank 25")

-- 3. ClassicStyle thresholds (rev 11 / L7 S4)
local bands = {
	{min=0,key="Classic",material="Plastic",rgb={232,229,219}},
	{min=280,key="Harbor blue wool",material="Fabric",rgb={79,126,177}},
	{min=840,key="Brick red wool",material="Fabric",rgb={160,71,67}},
	{min=3_600,key="Honey wool",material="Fabric",rgb={185,142,73}},
	{min=5_200,key="Sage wool",material="Fabric",rgb={106,147,97}},
	{min=15_000,key="Orchid wool",material="Fabric",rgb={144,106,167}},
	{min=25_000,key="Charcoal stone",material="Basalt",rgb={83,91,107}},
	{min=36_000,key="Moss stone",material="Granite",rgb={104,130,84}},
	{min=50_000,key="Ember stone",material="Slate",rgb={179,105,66}},
	{min=67_000,key="Amethyst stone",material="Slate",rgb={137,102,176}},
	{min=84_000,key="Gold stone",material="Sandstone",rgb={200,161,76}},
	{min=97_000,key="Glacier stone",material="Slate",rgb={83,156,179}},
	{min=130_000,key="Pale stone",material="Marble",rgb={212,224,227}},
	{min=160_000,key="Obsidian stone",material="Basalt",rgb={54,56,66}},
	{min=210_000,key="Ruby neon",material="Neon",rgb={227,68,83}},
	{min=260_000,key="Amber neon",material="Neon",rgb={233,138,57}},
	{min=360_000,key="Jade neon",material="Neon",rgb={65,202,125}},
	{min=420_000,key="Glacier neon",material="Neon",rgb={58,172,224}},
	{min=570_000,key="Amethyst neon",material="Neon",rgb={165,96,229}},
	{min=800_000,key="Sunlight neon",material="Neon",rgb={233,197,75}},
	{min=1_000_000,key="Aurora neon",material="Neon",rgb={227,105,189}},
	{min=1_800_000,key="Pearl neon",material="Neon",rgb={212,221,231}},
}

local function choose(rap)
	rap = type(rap)=="number" and rap==rap and rap>=0 and rap<math.huge and math.floor(rap) or 0
	for i = #bands, 1, -1 do
		if rap >= bands[i].min then return bands[i] end
	end
	return bands[1]
end

expectEq(#bands, 22, "22 style bands")
for i = 2, #bands do
	if not (bands[i].min > bands[i - 1].min) then
		error(string.format("ASSERT FAIL: bands[%d].min not > bands[%d].min", i, i - 1))
	end
end
expectEq(choose(279).key, "Classic", "choose(279) == Classic")
expectEq(choose(280).key, "Harbor blue wool", "choose(280) == Harbor blue wool")
expectEq(choose(1_799_999).key, "Aurora neon", "choose(1799999) == Aurora neon")
expectEq(choose(1_800_000).key, "Pearl neon", "choose(1800000) == Pearl neon")

-- 4. Divine rename checks (no player-visible "Ultimate")
local labelTables = {
	names = {"Common","Uncommon","Rare","Epic","Legendary","Mythical","Divine"},
	order = {"Common","Uncommon","Rare","Epic","Legendary","Mythical","Divine"},
	ownNames = {"Common","Uncommon","Rare","Epic","Legendary","Mythical","Divine","Unobtainable"},
	tiers = {"Common","Uncommon","Rare","Epic","Legendary","Mythical","Divine","Unobtainable"},
}
for tname, tbl in pairs(labelTables) do
	expectEq(tbl[7], "Divine", tname .. "[7] == Divine")
	for i, v in ipairs(tbl) do
		if string.find(string.lower(v), "ultimate", 1, true) then
			error(string.format("ASSERT FAIL: found 'Ultimate' in %s[%d]", tname, i))
		end
	end
end

-- 4b. HUD text check (rev 10.1): charges = 0 shows +0, charges > 0 shows +8,405 at rank 300
local function fmtComma(n)
	local s = tostring(math.floor(n))
	while true do
		local next_s, k = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
		s = next_s
		if k == 0 then break end
	end
	return s
end
local function q3FormatHudText(st, rank, base, bonus, clickTotalFn, chargeMax, fmt, useFix)
	local extra = (not useFix or st.charges > 0) and (clickTotalFn(base, bonus) - clickTotalFn(base, 0)) or 0
	return string.format("Boost %d/%d · +%s per click", st.charges, chargeMax, fmt(extra))
end
local function clickTotalR10(base, bonus)
	return math.floor((base + bonus) * 1.93 + 0.5)
end
local r300Bonus = math.floor(math.max(0, 300 - 20)^2 / 18) -- 4355
local r300Base = 10 + 5 * 300 -- 1510
local hudZero = q3FormatHudText({charges = 0}, 300, r300Base, r300Bonus, clickTotalR10, 88, fmtComma, true)
local hudActive = q3FormatHudText({charges = 12}, 300, r300Base, r300Bonus, clickTotalR10, 88, fmtComma, true)
expectEq(hudZero, "Boost 0/88 · +0 per click", "HUD with charges = 0 at rank 300 shows +0")
expectEq(hudActive, "Boost 12/88 · +8,405 per click", "HUD with charges > 0 at rank 300 shows +8,405")

-- 5. Known failing controls
local okHud, errHud = pcall(function()
	local oldHudZero = q3FormatHudText({charges = 0}, 300, r300Base, r300Bonus, clickTotalR10, 88, fmtComma, false)
	expectEq(oldHudZero, "Boost 0/88 · +0 per click", "old rev 10 HUD charges=0 control")
end)
if okHud then error("FAILING CONTROL PASSED: old HUD showed +0 with charges=0") end

local okPrice, errPrice = pcall(function()
	expectEq(6489, expectedPrices[7], "old rev 9 case 7 price control")
end)
if okPrice then error("FAILING CONTROL PASSED: old price 6489 matched rev 10") end

local okClick, errClick = pcall(function()
	expectEq(10, clickTable[1].plain, "old unmultiplied rank 0 click control")
end)
if okClick then error("FAILING CONTROL PASSED: unmultiplied click 10 matched rev 10") end

local okBand, errBand = pcall(function()
	expectEq(choose(35).key, "Harbor blue wool", "old rev 9 style threshold 35 control")
end)
if okBand then error("FAILING CONTROL PASSED: old threshold 35 triggered band 2") end

print("rev10_prices_click_test passed (failing controls rejected: "
	.. tostring(errHud):match("ASSERT FAIL.*") .. "; "
	.. tostring(errPrice):match("ASSERT FAIL.*") .. "; "
	.. tostring(errClick):match("ASSERT FAIL.*") .. "; "
	.. tostring(errBand):match("ASSERT FAIL.*") .. ")")
