-- Headless Luau test for rev 9 (L3 luck growth curve & L4b ClassicStyle thresholds).
-- Threshold table, choose logic, luck catalog row, and quote formula extracted verbatim from TicketDeckV4.q3.luau.

local function expectEq(actual, expected, msg)
	if actual ~= expected then
		error(string.format("ASSERT FAIL (%s): expected %s, got %s", msg, tostring(expected), tostring(actual)), 2)
	end
end

local function quoteCost(item, purchases)
	local capped = item.limit ~= nil and purchases >= item.limit
	local cost = capped and 0 or (item.growth and math.floor(item.price * (item.growth ^ purchases) + 0.5) or (item.price + purchases * item.step))
	return cost
end

local function sumLuckCosts(item)
	local total = 0
	for p = 0, item.limit - 1 do
		total += quoteCost(item, p)
	end
	return total
end

local luckItem = {id="luck", title="Case Luck", currency="Case-Bux",
        description="Slightly favors rarer finds.", price=500, step=0, growth=1.1416, base=0, gain=1, limit=100}

local function buildClassicStyle()
    local bands={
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
	local M = {}
    function M.value(v)
        return type(v)=="number" and v==v and v>=0 and v<math.huge and math.floor(v) or 0
    end
    function M.choose(rap)
        rap=M.value(rap)
        for i=#bands,1,-1 do if rap>=bands[i].min then return bands[i] end end
        return bands[1]
    end
	return M, bands
end

local ClassicStyle, bands = buildClassicStyle()

local function runAssertions(item)
	expectEq(item.price, 500, "luck price")
	expectEq(item.limit, 100, "luck limit")
	expectEq(quoteCost(item, 0), 500, "luck cost p=0")
	expectEq(quoteCost(item, 1), 571, "luck cost p=1")
	expectEq(quoteCost(item, 2), 652, "luck cost p=2")
	expectEq(sumLuckCosts(item), 1992058058, "luck total cost 0..99 == 1,992,058,058")

	-- Strictly increasing mins
	for i = 2, #bands do
		if not (bands[i].min > bands[i - 1].min) then
			error(string.format("ASSERT FAIL: bands[%d].min (%s) not > bands[%d].min (%s)",
				i, tostring(bands[i].min), i - 1, tostring(bands[i - 1].min)))
		end
	end

	expectEq(ClassicStyle.choose(279).key, "Classic", "choose(279) == Classic")
	expectEq(ClassicStyle.choose(280).key, "Harbor blue wool", "choose(280) == Harbor blue wool")
	expectEq(ClassicStyle.choose(1799999).key, "Aurora neon", "choose(1799999) == Aurora neon")
	expectEq(ClassicStyle.choose(1800000).key, "Pearl neon", "choose(1800000) == Pearl neon")

	-- Rebirth reset rule: luck is not permanent, multi is permanent
	expectEq(item.permanent == true, false, "luck is not permanent (resets at rebirth)")
end

-- Positive test
runAssertions(luckItem)

-- Known failing control: old growth 1.06 must fail the sum assertion
local oldLuckItem = {id="luck", price=500, step=0, growth=1.06, base=0, gain=1, limit=100}
local ok, err = pcall(function()
	expectEq(sumLuckCosts(oldLuckItem), 1992058058, "old growth 1.06 control")
end)
if ok then
	error("FAILING CONTROL UNEXPECTEDLY PASSED: old growth 1.06 matched rev 9 sum")
end

print("rev9_luck_style_test passed (including failing control rejected: " .. tostring(err):match("ASSERT FAIL.*") .. ")")
