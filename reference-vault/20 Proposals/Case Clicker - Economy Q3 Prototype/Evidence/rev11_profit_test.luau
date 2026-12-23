-- Headless Luau test for rev 11 (L7 scenario S4: profitable cases, tilt 0.013, ClassicStyle thresholds).
-- Item values, tilt, thresholds, and tier means mirror the rev 11 disposable place.

local function expectEq(actual, expected, msg)
	if actual ~= expected then
		error(string.format("ASSERT FAIL (%s): expected %s, got %s", msg, tostring(expected), tostring(actual)), 2)
	end
end

local function expectNear(actual, expected, tol, msg)
	if math.abs(actual - expected) > tol then
		error(string.format("ASSERT FAIL (%s): expected %.12f +/- %.1e, got %.12f", msg, expected, tol, actual), 2)
	end
end

-- Exact round-half-even matching Python round(Fraction(v * 138, 90))
local function scaleItemValue(oldVal)
	local num = oldVal * 138
	local den = 90
	local q = math.floor(num / den)
	local r = num - q * den
	local doubled = r * 2
	if doubled > den then
		q += 1
	elseif doubled == den and (q % 2 == 1) then
		q += 1
	end
	return math.max(1, q)
end

-- 1. Three sample item values from CCOfficialCopyData07/08 (rev 10.1 -> rev 11)
local samples = {
	{id = "4390890198", name = "Viridian Domino Crown", oldVal = 196296, newVal = 300987},
	{id = "382881237",  name = "Tixvalk",               oldVal = 1718190, newVal = 2634558},
	{id = "21070012",   name = "Dominus Empyreus",      oldVal = 15498181, newVal = 23763878},
}
for _, s in ipairs(samples) do
	expectEq(scaleItemValue(s.oldVal), s.newVal, s.name .. " (" .. s.id .. ") S4 value")
end

-- 2. Tilt 0.013 at k = 100 for Common case weights {90, 9, 1, 0, 0, 0, 0}
local function luckTiltWeights(weights, k, tilt)
	local lo
	for i = 1, #weights do
		if weights[i] > 0 then lo = i; break end
	end
	local tilted = table.create(#weights, 0)
	if not lo then return tilted, 0 end
	local factor = 1 + (tilt * k)
	local total = 0
	for i = 1, #weights do
		local w = weights[i]
		if w > 0 then
			local tw = w * (factor ^ (i - lo))
			tilted[i] = tw
			total += tw
		end
	end
	return tilted, total
end

local function luckNormalizedOdds(weights, k, tilt)
	local tilted, total = luckTiltWeights(weights, k, tilt)
	local probs = table.create(#weights, 0)
	for i = 1, #weights do probs[i] = tilted[i] / total end
	return probs
end

local commonWeights = {90, 9, 1, 0, 0, 0, 0}
local commonProbs100 = luckNormalizedOdds(commonWeights, 100, 0.013)
local expectedTotal = 90 + 9 * 2.3 + 1 * (2.3 ^ 2) -- 115.99
expectNear(commonProbs100[1], 90 / expectedTotal, 1e-12, "Common k=100 p1 (tilt 0.013)")
expectNear(commonProbs100[2], (9 * 2.3) / expectedTotal, 1e-12, "Common k=100 p2 (tilt 0.013)")
expectNear(commonProbs100[3], (1 * 2.3 * 2.3) / expectedTotal, 1e-12, "Common k=100 p3 (tilt 0.013)")

-- 3. ClassicStyle threshold boundaries 279/280 and 1,799,999/1,800,000
local bands = {
	{min=0,key="Classic"},
	{min=280,key="Harbor blue wool"},
	{min=840,key="Brick red wool"},
	{min=3_600,key="Honey wool"},
	{min=5_200,key="Sage wool"},
	{min=15_000,key="Orchid wool"},
	{min=25_000,key="Charcoal stone"},
	{min=36_000,key="Moss stone"},
	{min=50_000,key="Ember stone"},
	{min=67_000,key="Amethyst stone"},
	{min=84_000,key="Gold stone"},
	{min=97_000,key="Glacier stone"},
	{min=130_000,key="Pale stone"},
	{min=160_000,key="Obsidian stone"},
	{min=210_000,key="Ruby neon"},
	{min=260_000,key="Amber neon"},
	{min=360_000,key="Jade neon"},
	{min=420_000,key="Glacier neon"},
	{min=570_000,key="Amethyst neon"},
	{min=800_000,key="Sunlight neon"},
	{min=1_000_000,key="Aurora neon"},
	{min=1_800_000,key="Pearl neon"},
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
	assert(bands[i].min > bands[i - 1].min, "bands strictly increasing at index " .. i)
end
expectEq(choose(279).key, "Classic", "choose(279) == Classic")
expectEq(choose(280).key, "Harbor blue wool", "choose(280) == Harbor blue wool")
expectEq(choose(1_799_999).key, "Aurora neon", "choose(1799999) == Aurora neon")
expectEq(choose(1_800_000).key, "Pearl neon", "choose(1800000) == Pearl neon")

-- 4. Base RTP > 100% for every case and matches L7 S4 base (~138%) & max (155.8-194.6%)
local meanByTier = {2843.244604316547, 6935.705035971223, 26683.45519713262, 74752.94604316547, 200041.2867383512, 275657.7877697842, 2040584.551971326}
local cases = {
	{name="Common",    price=2500,    weights={90, 9, 1, 0, 0, 0, 0},     rtp0=137.9987259637451, rtp100=186.4355846627899},
	{name="Uncommon",  price=5000,    weights={25, 70, 5, 0, 0, 0, 0},    rtp0=137.9995487223125, rtp100=178.2543672264945},
	{name="Rare",      price=17500,   weights={0, 25, 70, 5, 0, 0, 0},    rtp0=137.9999554236795, rtp100=173.3959408393063},
	{name="Epic",      price=50000,   weights={0, 0, 25, 70, 5, 0, 0},    rtp0=137.9999807328331, rtp100=169.389529085501},
	{name="Legendary", price=125000,  weights={0, 0, 0, 25, 70, 5, 0},    rtp0=138.0000212929012, rtp100=155.7698067402758},
	{name="Mythical",  price=250000,  weights={0, 0, 0, 0, 25, 70, 5},    rtp0=138.0000002888012, rtp100=194.597123839088},
	{name="Divine",    price=1000000, weights={0, 0, 0, 0, 10, 27, 63},   rtp0=137.9999999113612, rtp100=172.4805424978096},
}
for _, c in ipairs(cases) do
	local p0 = luckNormalizedOdds(c.weights, 0, 0.013)
	local p100 = luckNormalizedOdds(c.weights, 100, 0.013)
	local ev0, ev100 = 0, 0
	for t = 1, 7 do
		ev0 += p0[t] * meanByTier[t]
		ev100 += p100[t] * meanByTier[t]
	end
	local rtp0 = ev0 * 100 / c.price
	local rtp100 = ev100 * 100 / c.price
	assert(rtp0 > 100.0, string.format("base RTP <= 100%% for %s: %.4f%%", c.name, rtp0))
	expectNear(rtp0, c.rtp0, 1e-6, c.name .. " base RTP")
	expectNear(rtp100, c.rtp100, 1e-6, c.name .. " max-luck RTP")
end

-- 5. Known failing controls
local okTilt, errTilt = pcall(function()
	local oldProbs = luckNormalizedOdds(commonWeights, 100, 0.0012)
	expectNear(oldProbs[1], 90 / expectedTotal, 1e-6, "old tilt 0.0012 control")
end)
if okTilt then error("FAILING CONTROL PASSED: old tilt 0.0012 matched rev 11") end

local okThresh, errThresh = pcall(function()
	expectEq(choose(180).key, "Harbor blue wool", "old threshold 180 control")
end)
if okThresh then error("FAILING CONTROL PASSED: old threshold 180 triggered band 2") end

local okVal, errVal = pcall(function()
	expectEq(samples[1].oldVal, samples[1].newVal, "old rev 10.1 Viridian Domino Crown value control")
end)
if okVal then error("FAILING CONTROL PASSED: old item value matched rev 11") end

print("rev11_profit_test passed (failing controls rejected: "
	.. tostring(errTilt):match("ASSERT FAIL.*") .. "; "
	.. tostring(errThresh):match("ASSERT FAIL.*") .. "; "
	.. tostring(errVal):match("ASSERT FAIL.*") .. ")")
