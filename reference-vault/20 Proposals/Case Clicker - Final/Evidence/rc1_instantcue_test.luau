-- RC1 instantCue() pitch lookup regression test (headless --empty, seeded).
-- Verifies the fixed rarity-indexed pitch lookup across rarities 1..7,
-- representative large pool item indices (up to 1,949), fallback safety,
-- and includes a known failing control reproducing the v1.4 itemIndex bug.

local INSTANT_PITCHES = { 1, 1.12, 1.25, 1.335, 1.50, 1.665, 1.875 }

local function fixedPitchLookup(currentStack, pool, itemIndex)
	local entry = (currentStack and currentStack.entry) or pool[itemIndex]
	local rarity = entry and (entry.rarity or entry[2])
	return (type(rarity) == "number" and INSTANT_PITCHES[rarity]) or 1
end

local function oldBuggyPitchLookup(itemIndex)
	return ({ 1, 1.12, 1.25, 1.335, 1.50, 1.665, 1.875 })[itemIndex]
end

local function makeAudioClamp(rate)
	return math.clamp(rate, 0.60, 2.18)
end

-- Seeded PRNG for deterministic synthetic reward pool (1,949 rewards across rarities 1..7)
local rng = Random.new(20261219)
local pool = table.create(1949)
for i = 1, 1949 do
	local r = rng:NextInteger(1, 7)
	pool[i] = { "SyntheticItem" .. i, r, id = i, rarity = r }
end

-- 1. Check exact pitch mapping for rarities 1..7 (via currentStack.entry.rarity)
for r = 1, 7 do
	local stack = { entry = { rarity = r } }
	local pitch = fixedPitchLookup(stack, pool, 1)
	assert(pitch == INSTANT_PITCHES[r], string.format("rarity %d pitch mismatch: got %s", r, tostring(pitch)))
	local clamped = makeAudioClamp(pitch)
	assert(clamped == pitch, string.format("rarity %d pitch out of clamp range: %s", r, tostring(pitch)))
end

-- 2. Check representative large item indices (where v1.4 indexed pitch table by itemIndex > 7)
local largeIndices = { 8, 42, 128, 500, 1000, 1949 }
for _, idx in ipairs(largeIndices) do
	local stack = { entry = pool[idx] }
	local pitch = fixedPitchLookup(stack, pool, idx)
	assert(type(pitch) == "number" and pitch >= 0.60 and pitch <= 2.18,
		string.format("large index %d returned invalid pitch: %s", idx, tostring(pitch)))
	assert(pitch == INSTANT_PITCHES[pool[idx].rarity],
		string.format("large index %d pitch did not match rarity %d", idx, pool[idx].rarity))
end

-- 3. Sweep all 1,949 synthetic reward IDs (both with currentStack and pool fallback)
for i = 1, 1949 do
	local ok1, p1 = pcall(function()
		return makeAudioClamp(fixedPitchLookup({ entry = pool[i] }, pool, i))
	end)
	assert(ok1 and type(p1) == "number", string.format("item %d threw with currentStack: %s", i, tostring(p1)))

	local ok2, p2 = pcall(function()
		return makeAudioClamp(fixedPitchLookup(nil, pool, i))
	end)
	assert(ok2 and type(p2) == "number", string.format("item %d threw with pool fallback: %s", i, tostring(p2)))
end

-- 4. Check safe fallback to 1 for nil, out-of-range, and non-number rarities
local fallbackCases = {
	{ label = "nil entry", stack = nil, idx = 99999 },
	{ label = "missing rarity", stack = { entry = {} }, idx = 1 },
	{ label = "rarity 0", stack = { entry = { rarity = 0 } }, idx = 1 },
	{ label = "rarity 8", stack = { entry = { rarity = 8 } }, idx = 1 },
	{ label = "rarity 1949", stack = { entry = { rarity = 1949 } }, idx = 1 },
	{ label = "string rarity", stack = { entry = { rarity = "Rare" } }, idx = 1 },
}
for _, tc in ipairs(fallbackCases) do
	local pitch = fixedPitchLookup(tc.stack, pool, tc.idx)
	assert(pitch == 1, string.format("fallback case %q expected 1, got %s", tc.label, tostring(pitch)))
	assert(makeAudioClamp(pitch) == 1, string.format("fallback case %q failed clamp", tc.label))
end

-- 5. Check legacy tuple fallback entry[2]
local tuplePitch = fixedPitchLookup(nil, { [12] = { "LegacyTuple", 5 } }, 12)
assert(tuplePitch == INSTANT_PITCHES[5], string.format("tuple fallback expected %s, got %s", tostring(INSTANT_PITCHES[5]), tostring(tuplePitch)))

-- 6. Known failing control reproducing the old v1.4 bug
local controlFailedAsExpected = 0
for _, badIdx in ipairs({ 8, 1949 }) do
	local oldPitch = oldBuggyPitchLookup(badIdx)
	assert(oldPitch == nil, string.format("control expected nil for old lookup[%d], got %s", badIdx, tostring(oldPitch)))
	local ok, err = pcall(function()
		return makeAudioClamp(oldPitch)
	end)
	assert(not ok, string.format("control expected runtime error for old lookup[%d], but succeeded", badIdx))
	controlFailedAsExpected += 1
end
assert(controlFailedAsExpected == 2, "control count mismatch")

print("PASS rc1_instantcue_test: rarities 1..7, large indices, 1949-item sweep, fallbacks, and 2/2 failing controls verified.")
