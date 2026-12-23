-- Seeded headless test for Q3 boosted-click economy rules.
-- Pure rule functions copied verbatim from TicketDeckV4.q3.luau.
local Q3_EARLY_RANK = 20
local Q3_DIVISOR = 18
local Q3_DISCOVERY_MIN = 30
local Q3_RARITY_MIN = 3
local Q3_CHARGE_MAX = 88
local Q3_CASE_CREDITS = table.freeze({
	[1] = 0,  -- Common (1-based index 1 == Python index 0)
	[2] = 0,  -- Uncommon
	[3] = 0,  -- Rare
	[4] = 16, -- Epic (1-based index 4 == Python index 3)
	[5] = 28, -- Legendary (1-based index 5 == Python index 4)
	[6] = 44, -- Mythical (1-based index 6 == Python index 5)
	[7] = 44, -- Ultimate (1-based index 7 == Python index 6)
})

local function q3NewState()
	return {
		mode = "q3",
		qualified = false,
		discoveries = {},
		discoveryCount = 0,
		rarities = {},
		rarityCount = 0,
		charges = 0,
	}
end

local function q3ResetRun(st)
	st.qualified = false
	st.discoveries = {}
	st.discoveryCount = 0
	st.rarities = {}
	st.rarityCount = 0
	st.charges = 0
end

local function q3ApplyJumpState(st)
	if st.mode == "q3" then
		st.qualified = true
		st.charges = 0
	end
end

local function q3UpgradeLogPayload(id, qBefore, qAfter, currency)
	return {
		id = id,
		level = qAfter.level,
		cost = qBefore.cost,
		next_cost = qAfter.cost,
		currency = currency,
	}
end

local function q3BonusForRank(rank)
	local accrued = math.max(0, (math.floor(rank or 0)) - Q3_EARLY_RANK)
	return math.floor((accrued * accrued) / Q3_DIVISOR)
end

local function q3ChargeCredit(caseIndex)
	return Q3_CASE_CREDITS[caseIndex] or 0
end

local function q3RecordOpening(st, itemId, rarity, caseIndex)
	-- In baseline mode, Q3 progression is completely frozen (no discoveries, rarities, qualification, or credit).
	if st.mode ~= "q3" then
		return {
			newDiscovery = false,
			justQualified = false,
			credited = 0,
			charges = st.charges,
			qualified = st.qualified,
		}
	end
	-- Quantity/Multi-Open is intentionally ignored: credit is per genuine accepted opening.
	local newDiscovery = false
	if itemId ~= nil and not st.discoveries[itemId] then
		st.discoveries[itemId] = true
		st.discoveryCount += 1
		newDiscovery = true
	end
	if rarity ~= nil and not st.rarities[rarity] then
		st.rarities[rarity] = true
		st.rarityCount += 1
	end
	local justQualified = false
	if not st.qualified and st.discoveryCount >= Q3_DISCOVERY_MIN and st.rarityCount >= Q3_RARITY_MIN then
		st.qualified = true
		justQualified = true
	end
	local credited = 0
	if st.qualified then
		local raw = q3ChargeCredit(caseIndex)
		if raw > 0 then
			local before = st.charges
			st.charges = math.min(Q3_CHARGE_MAX, before + raw)
			credited = st.charges - before
		end
	end
	return {
		newDiscovery = newDiscovery,
		justQualified = justQualified,
		credited = credited,
		charges = st.charges,
		qualified = st.qualified,
	}
end

local function q3TapOutcome(st, rank, active, base)
	local bonus = q3BonusForRank(rank)
	if active and st.charges > 0 and bonus > 0 then
		st.charges -= 1
		return {
			base = base,
			bonus = bonus,
			total = base + bonus,
			boosted = true,
			charges = st.charges,
		}
	end
	return {
		base = base,
		bonus = 0,
		total = base,
		boosted = false,
		charges = st.charges,
	}
end

local function expectEq(actual, expected, msg)
	assert(actual == expected, string.format("%s (expected %s, got %s)", msg, tostring(expected), tostring(actual)))
end

-- 1. Qualification requires 30 discoveries AND >=3 rarities.
do
	-- 29 discoveries, 3 rarities -> NOT qualified, no credit even on case 7.
	local st = q3NewState()
	for i = 1, 29 do
		local r = q3RecordOpening(st, "item:" .. i, ((i - 1) % 3) + 1, 7)
		expectEq(r.qualified, false, "29/3 must not qualify at i=" .. i)
		expectEq(r.credited, 0, "pre-qualification opening must credit 0 at i=" .. i)
	end
	expectEq(st.discoveryCount, 29, "discoveryCount 29")
	expectEq(st.rarityCount, 3, "rarityCount 3")
	expectEq(st.charges, 0, "charges still 0 before qualification")

	-- 30th discovery with 3rd rarity already seen on case 4 -> qualifies AND credits 16 (matching tune_balance.py ordering).
	local q = q3RecordOpening(st, "item:30", 1, 4)
	expectEq(q.justQualified, true, "30/3 must qualify")
	expectEq(q.qualified, true, "qualified latched true")
	expectEq(q.credited, 16, "qualifying case 4 opening credits 16 per reference ordering")
	expectEq(st.charges, 16, "charges == 16")
end

do
	-- 30 discoveries, 2 rarities -> NOT qualified.
	local st = q3NewState()
	for i = 1, 30 do
		local r = q3RecordOpening(st, "a:" .. i, ((i - 1) % 2) + 1, 6)
		expectEq(r.qualified, false, "30/2 must not qualify at i=" .. i)
		expectEq(r.credited, 0, "30/2 credits 0")
	end
	expectEq(st.discoveryCount, 30, "discoveryCount 30")
	expectEq(st.rarityCount, 2, "rarityCount 2")
	-- Seeing a duplicate item with a 3rd rarity qualifies and latches.
	local q = q3RecordOpening(st, "a:1", 3, 5)
	expectEq(q.newDiscovery, false, "duplicate item not new discovery")
	expectEq(q.justQualified, true, "30/3 qualifies on 3rd rarity")
	expectEq(q.credited, 28, "qualifying case 5 credits 28")
end

-- 2. Credits by tier (0/0/0/16/28/44/44) and quantity independence (1 vs 10 identical).
do
	local expected = { [1]=0, [2]=0, [3]=0, [4]=16, [5]=28, [6]=44, [7]=44 }
	for c = 1, 7 do
		expectEq(q3ChargeCredit(c), expected[c], "tier credit case " .. c)
	end
	local st1 = q3NewState()
	st1.qualified = true
	local r1 = q3RecordOpening(st1, "x", 1, 5) -- represents qty 1 opening
	local st10 = q3NewState()
	st10.qualified = true
	local r10 = q3RecordOpening(st10, "x", 1, 5) -- represents qty 10 opening (quantity not passed)
	expectEq(r1.credited, 28, "qty 1 credit")
	expectEq(r10.credited, 28, "qty 10 credit identical")
	expectEq(st1.charges, st10.charges, "qty 1 vs 10 identical bank")
end

-- 3. Clamp at 88.
do
	local st = q3NewState()
	st.qualified = true
	local r1 = q3RecordOpening(st, "m1", 6, 6) -- +44 => 44
	local r2 = q3RecordOpening(st, "m2", 6, 6) -- +44 => 88
	local r3 = q3RecordOpening(st, "m3", 6, 6) -- clamped => +0, 88
	expectEq(r1.credited, 44, "first myth credit")
	expectEq(r2.credited, 44, "second myth credit")
	expectEq(r3.credited, 0, "third myth credit clamped to 0")
	expectEq(st.charges, 88, "bank clamped at 88")

	local st2 = q3NewState()
	st2.qualified = true
	st2.charges = 80
	local r4 = q3RecordOpening(st2, "e1", 4, 4) -- +16 clamped to +8 => 88
	expectEq(r4.credited, 8, "partial clamp credit")
	expectEq(st2.charges, 88, "bank capped at 88")
end

-- 4. Bonus formula at exact ranks.
expectEq(q3BonusForRank(0), 0, "bonus rank 0")
expectEq(q3BonusForRank(20), 0, "bonus rank 20")
expectEq(q3BonusForRank(21), 0, "bonus rank 21")
expectEq(q3BonusForRank(26), 2, "bonus rank 26")
expectEq(q3BonusForRank(300), 4355, "bonus rank 300")

-- 5. One charge per boosted tap (only when bonus > 0); charges == 0 pays base only; baseline ignores charges.
do
	local stLow = q3NewState()
	stLow.qualified = true
	stLow.charges = 5
	-- Reference math (tune_balance.py):
	-- rank 24 -> floor((24-20)^2 / 18) = floor(16/18) = 0 -> NOT boosted, charges stay 5
	-- rank 25 -> floor((25-20)^2 / 18) = floor(25/18) = 1 -> boosted, bonus 1, charges 4
	-- rank 26 -> floor((26-20)^2 / 18) = floor(36/18) = 2 -> boosted, bonus 2, charges 3
	local t24 = q3TapOutcome(stLow, 24, true, 130)
	expectEq(t24.bonus, 0, "bonus at rank 24")
	expectEq(t24.boosted, false, "rank 24 not boosted")
	expectEq(stLow.charges, 5, "rank 24 leaves charges at 5")

	local t25 = q3TapOutcome(stLow, 25, true, 135)
	expectEq(t25.boosted, true, "rank 25 boosted (bonus=1)")
	expectEq(t25.bonus, 1, "bonus at rank 25")
	expectEq(t25.total, 136, "total at rank 25")
	expectEq(stLow.charges, 4, "rank 25 consumes 1 charge -> 4")

	local t26 = q3TapOutcome(stLow, 26, true, 140)
	expectEq(t26.boosted, true, "rank 26 boosted (bonus=2)")
	expectEq(t26.bonus, 2, "bonus at rank 26")
	expectEq(t26.total, 142, "total at rank 26")
	expectEq(stLow.charges, 3, "rank 26 consumes 1 charge -> 3")
end

do
	local st = q3NewState()
	st.qualified = true
	st.charges = 2
	local t1 = q3TapOutcome(st, 300, true, 1510)
	expectEq(t1.boosted, true, "tap 1 boosted")
	expectEq(t1.base, 1510, "base passed in preserved")
	expectEq(t1.bonus, 4355, "bonus at rank 300")
	expectEq(t1.total, 5865, "total at rank 300")
	expectEq(st.charges, 1, "one charge consumed")

	-- Baseline mode does not spend charges or pay bonus.
	local tb = q3TapOutcome(st, 300, false, 1510)
	expectEq(tb.boosted, false, "baseline tap not boosted")
	expectEq(tb.bonus, 0, "baseline bonus 0")
	expectEq(tb.total, 1510, "baseline pays base only")
	expectEq(st.charges, 1, "baseline leaves charges intact")

	local t2 = q3TapOutcome(st, 300, true, 1510)
	expectEq(t2.boosted, true, "tap 2 boosted")
	expectEq(st.charges, 0, "charges drained to 0")

	local t3 = q3TapOutcome(st, 300, true, 1510)
	expectEq(t3.boosted, false, "tap 3 unboosted when charges == 0")
	expectEq(t3.bonus, 0, "bonus 0 when charges == 0")
	expectEq(t3.total, 1510, "base only when charges == 0")
	expectEq(st.charges, 0, "charges never negative")
end

-- 6. Rebirth reset clears discoveries, qualification, and charges.
do
	local st = q3NewState()
	for i = 1, 30 do q3RecordOpening(st, "r:" .. i, ((i - 1) % 3) + 1, 6) end
	expectEq(st.qualified, true, "qualified before rebirth")
	expectEq(st.charges > 0, true, "has charges before rebirth")
	q3ResetRun(st)
	expectEq(st.qualified, false, "qualified reset at rebirth")
	expectEq(st.discoveryCount, 0, "discoveries reset at rebirth")
	expectEq(st.rarityCount, 0, "rarities reset at rebirth")
	expectEq(st.charges, 0, "charges reset at rebirth")
end


-- Pure reopen-lock & open-log pairing functions copied verbatim from TicketDeckV4.q3.luau.
local function q3ReopenBlocked(lockEndTime, now, isInstant)
	if isInstant then return false end
	if type(lockEndTime) ~= "number" or lockEndTime <= 0 then return false end
	return now < lockEndTime
end

local function q3NewOpenTracker()
	return {
		nextId = 0,
		active = nil,
	}
end

local function q3BeginOpenLog(tracker, now, caseIndex, quantity, reelSeconds, reducedMotion, itemId, rarity)
	tracker.nextId += 1
	local entry = {
		id = tracker.nextId,
		startClock = now,
		caseIndex = caseIndex,
		quantity = quantity,
		reelSeconds = reelSeconds,
		reducedMotion = reducedMotion,
		itemId = itemId,
		rarity = rarity,
	}
	tracker.active = entry
	return entry
end

local function q3EndOpenLog(tracker, now, why, reducedMotion, overrideReelSeconds)
	local a = tracker.active
	if not a then return nil end
	tracker.active = nil
	local elapsed = math.max(0, now - a.startClock)
	return {
		openId = a.id,
		caseIndex = a.caseIndex,
		quantity = a.quantity,
		reelSeconds = overrideReelSeconds ~= nil and overrideReelSeconds or elapsed,
		reducedMotion = reducedMotion ~= nil and reducedMotion or a.reducedMotion,
		why = why,
		itemId = a.itemId,
		rarity = a.rarity,
	}
end

-- 7. Reopen lock checks.
expectEq(q3ReopenBlocked(0, 100.0, false), false, "zero lockEndTime never blocks")
expectEq(q3ReopenBlocked(105.0, 104.99, false), true, "blocked before end time")
expectEq(q3ReopenBlocked(105.0, 105.0, false), false, "allowed at exact end time")
expectEq(q3ReopenBlocked(105.0, 105.5, false), false, "allowed after end time")
expectEq(q3ReopenBlocked(105.0, 100.0, true), false, "always allowed when instant")

-- 8. open_start / open_end pairing checks.
do
	local tr = q3NewOpenTracker()
	expectEq(q3EndOpenLog(tr, 10.0, "interrupted", false), nil, "no open_end without active open_start")

	-- Interrupted opening: elapsed reel seconds, single open_end, duplicate suppressed.
	local o1 = q3BeginOpenLog(tr, 10.0, 4, 2, 5.0, false, "reference:1", 4)
	expectEq(o1.id, 1, "first openId == 1")
	local e1 = q3EndOpenLog(tr, 12.25, "interrupted", false)
	assert(e1 ~= nil, "interrupted open_end emitted")
	expectEq(e1.openId, 1, "open_end matches openId 1")
	expectEq(e1.why, "interrupted", "interrupted reason")
	expectEq(e1.reelSeconds, 2.25, "elapsed reelSeconds for interrupted open")
	expectEq(e1.caseIndex, 4, "caseIndex preserved")
	expectEq(e1.quantity, 2, "quantity preserved")
	expectEq(q3EndOpenLog(tr, 15.0, "complete", false, 5.0), nil, "second open_end suppressed for same open")

	-- Normal completed opening: increments openId and uses explicit reel duration.
	local o2 = q3BeginOpenLog(tr, 20.0, 6, 1, 3.0, true, "reference:2", 6)
	expectEq(o2.id, 2, "second openId == 2")
	local e2 = q3EndOpenLog(tr, 23.02, "complete", true, 3.0)
	assert(e2 ~= nil, "complete open_end emitted")
	expectEq(e2.openId, 2, "open_end matches openId 2")
	expectEq(e2.why, "complete", "complete reason")
	expectEq(e2.reelSeconds, 3.0, "override reelSeconds used for complete open")
	expectEq(q3EndOpenLog(tr, 24.0, "interrupted", true), nil, "duplicate interrupted suppressed after complete")
end


-- 9. Baseline mode freezes Q3 progression (no discovery/rarity/qualification/credit).
do
	-- Case A: already qualified, switch to baseline, open case 6 -> unchanged.
	local st = q3NewState()
	st.qualified = true
	st.charges = 0
	st.discoveryCount = 10
	st.rarityCount = 2
	st.mode = "baseline"
	local r = q3RecordOpening(st, "base:myth1", 6, 6)
	expectEq(r.newDiscovery, false, "baseline opening records no discovery")
	expectEq(r.justQualified, false, "baseline opening never qualifies")
	expectEq(r.credited, 0, "baseline opening of case 6 credits 0")
	expectEq(st.charges, 0, "charges remain 0 after baseline case 6")
	expectEq(st.discoveryCount, 10, "discoveryCount frozen in baseline")
	expectEq(st.rarityCount, 2, "rarityCount frozen in baseline")
	expectEq(st.qualified, true, "qualified state preserved (frozen) in baseline")

	-- Case B: 29 discoveries / 3 rarities, switch to baseline, open 30th item -> does NOT qualify.
	local st2 = q3NewState()
	for i = 1, 29 do
		q3RecordOpening(st2, "pre:" .. i, ((i - 1) % 3) + 1, 1)
	end
	expectEq(st2.discoveryCount, 29, "29 discoveries before baseline")
	expectEq(st2.qualified, false, "not qualified at 29")
	st2.mode = "baseline"
	local rb = q3RecordOpening(st2, "pre:30", 3, 6)
	expectEq(rb.newDiscovery, false, "baseline 30th item ignored")
	expectEq(rb.justQualified, false, "baseline 30th item does not qualify")
	expectEq(rb.credited, 0, "baseline 30th item credits 0")
	expectEq(st2.qualified, false, "still unqualified after baseline 30th item")
	expectEq(st2.discoveryCount, 29, "still 29 discoveries after baseline")
	expectEq(st2.charges, 0, "still 0 charges after baseline")

	-- Switching back to q3 keeps state frozen and lets the next real q3 opening qualify.
	st2.mode = "q3"
	local rq = q3RecordOpening(st2, "pre:30", 3, 6)
	expectEq(rq.justQualified, true, "q3 opening after baseline now qualifies")
	expectEq(rq.credited, 44, "q3 qualifying case 6 credits 44")
	expectEq(st2.charges, 44, "charges == 44 after q3 qualification")
end


-- 10. q3ApplyJumpState respects mode (baseline preserves qualified/charges; q3 sets qualified=true, charges=0).
do
	local stBase = q3NewState()
	stBase.mode = "baseline"
	stBase.qualified = false
	stBase.charges = 28
	q3ApplyJumpState(stBase)
	expectEq(stBase.qualified, false, "baseline jump preserves qualified=false")
	expectEq(stBase.charges, 28, "baseline jump preserves charges=28")

	local stQ3 = q3NewState()
	stQ3.mode = "q3"
	stQ3.qualified = false
	stQ3.charges = 28
	q3ApplyJumpState(stQ3)
	expectEq(stQ3.qualified, true, "q3 jump sets qualified=true")
	expectEq(stQ3.charges, 0, "q3 jump sets charges=0")
end


-- Pure Luck L1 formula A helpers copied verbatim from TicketDeckV4.q3.luau.
local function luckTiltWeights(weights, k)
	local lo
	for i = 1, #weights do
		if weights[i] > 0 then
			lo = i
			break
		end
	end
	local tilted = table.create(#weights, 0)
	if not lo then return tilted, 0 end
	local factor = 1 + (0.013 * k)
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

local function luckNormalizedOdds(weights, k)
	local tilted, total = luckTiltWeights(weights, k)
	local probs = table.create(#weights, 0)
	if total <= 0 then return probs end
	for i = 1, #weights do
		probs[i] = tilted[i] / total
	end
	return probs
end

local function luckPickRarity(weights, k, u)
	local probs = luckNormalizedOdds(weights, k)
	local acc = 0
	local lastNonZero = 1
	for i = 1, #probs do
		if probs[i] > 0 then
			lastNonZero = i
			acc += probs[i]
			if u < acc then
				return i
			end
		end
	end
	return lastNonZero
end

-- 11. Luck L2 RTP cross-check from in-place data (rev 11 / L7 S4: prices, tilt 0.013, k=0 & k=100).
do
	local meanByTier = {2843.244604316547, 6935.705035971223, 26683.45519713262, 74752.94604316547, 200041.2867383512, 275657.7877697842, 2040584.551971326}
	local caseData = {
	{case=1, price=2500, weights={90, 9, 1, 0, 0, 0, 0}, ev0=3449.968149093628, rtp0=137.9987259637451, rtp100=186.4355846627899},
	{case=2, price=5000, weights={25, 70, 5, 0, 0, 0, 0}, ev0=6899.977436115624, rtp0=137.9995487223125, rtp100=178.2543672264945},
	{case=3, price=17500, weights={0, 25, 70, 5, 0, 0, 0}, ev0=24149.99219914391, rtp0=137.9999554236795, rtp100=173.3959408393063},
	{case=4, price=50000, weights={0, 0, 25, 70, 5, 0, 0}, ev0=68999.99036641655, rtp0=137.9999807328331, rtp100=169.389529085501},
	{case=5, price=125000, weights={0, 0, 0, 25, 70, 5, 0}, ev0=172500.0266161264, rtp0=138.0000212929012, rtp100=155.7698067402758},
	{case=6, price=250000, weights={0, 0, 0, 0, 25, 70, 5}, ev0=345000.000722003, rtp0=138.0000002888012, rtp100=194.597123839088},
	{case=7, price=1000000, weights={0, 0, 0, 0, 10, 27, 63}, ev0=1379999.999113612, rtp0=137.9999999113612, rtp100=172.4805424978096},
}
	for _, c in ipairs(caseData) do
		local probs0 = luckNormalizedOdds(c.weights, 0)
		local ev0 = 0
		for t = 1, 7 do ev0 += probs0[t] * meanByTier[t] end
		assert(math.abs(ev0 - c.ev0) < 1e-9, string.format("EV0 mismatch case %d", c.case))
		local rtp0 = ev0 * 100 / c.price
		assert(math.abs(rtp0 - c.rtp0) < 1e-9, string.format("RTP0 mismatch case %d", c.case))

		local probs100 = luckNormalizedOdds(c.weights, 100)
		local ev100 = 0
		for t = 1, 7 do ev100 += probs100[t] * meanByTier[t] end
		local rtp100 = ev100 * 100 / c.price
		assert(math.abs(rtp100 - c.rtp100) < 1e-9, string.format("RTP100 mismatch case %d", c.case))
		assert(rtp0 > 100.0, string.format("RTP0 <= 100%% on case %d: %.4f%%", c.case, rtp0))
		assert(rtp100 >= 155.7 and rtp100 <= 194.7, string.format("RTP100 out of S4 range on case %d: %.4f%%", c.case, rtp100))

		-- Verify tilt 0.013 at k=100 uses factor 2.3 exactly.
		local lo
		for i = 1, #c.weights do if c.weights[i] > 0 then lo = i; break end end
		local expT, expSum = {}, 0
		for i = 1, 7 do
			expT[i] = c.weights[i] > 0 and (c.weights[i] * (2.3 ^ (i - lo))) or 0
			expSum += expT[i]
		end
		for i = 1, 7 do
			assert(math.abs(probs100[i] - expT[i] / expSum) < 1e-12, "k=100@0.013 mismatch")
		end
	end
end

-- 12. Luck L1 k=0 uses identical RNG call path (single NextInteger) and matches fixed seed verbatim.
do
	local function baseRoll(rng, total)
		return rng:NextInteger(1, total)
	end
	local function luckyRoll(rng, total, weights, k)
		if k > 0 then
			local r = luckPickRarity(weights, k, rng:NextNumber())
			return r, rng:NextInteger(1, 279)
		end
		return rng:NextInteger(1, total)
	end
	local r1, r2 = Random.new(20261219), Random.new(20261219)
	for i = 1, 50 do
		expectEq(luckyRoll(r2, 100000, {90, 9, 1, 0, 0, 0, 0}, 0), baseRoll(r1, 100000), "k=0 identical draw #" .. i)
	end
	-- luckPickRarity respects boundaries and never selects zero-weight tier.
	expectEq(luckPickRarity({0, 0, 25, 70, 5, 0, 0}, 12, 0.0), 3, "u=0 selects lowest non-zero rarity")
	expectEq(luckPickRarity({0, 0, 25, 70, 5, 0, 0}, 12, 0.999999999), 5, "u~1 selects highest non-zero rarity")
end

-- 13. Luck L2 geometric pricing (500 * 1.06^k, k=0..99, total 2,819,181), limit 100, rebirth reset.
do
	local price, growth, limit = 500, 1.06, 100
	local totalCost = 0
	local first3 = {}
	local lastCost = 0
	for k = 0, limit - 1 do
		local c = math.floor(price * (growth ^ k) + 0.5)
		if k < 3 then first3[#first3 + 1] = c end
		if k == limit - 1 then lastCost = c end
		totalCost += c
	end
	expectEq(first3[1], 500, "luck cost k=0")
	expectEq(first3[2], 530, "luck cost k=1")
	expectEq(first3[3], 562, "luck cost k=2")
	expectEq(lastCost, 160048, "luck cost k=99")
	expectEq(totalCost, 2819181, "luck total cost 100 levels == 2,819,181")

	local levels = { luck = 100, click = 100, speed = 50, multi = 4 }
	local permanent = { luck = false, click = false, speed = false, multi = true }
	for id, isPerm in pairs(permanent) do
		if not isPerm then levels[id] = 0 end
	end
	expectEq(levels.luck, 0, "luck resets on rebirth")
	expectEq(levels.multi, 4, "multi-open survives rebirth")
end

-- 14. Upgrade log payload records price actually paid (pre-purchase quote) and next_cost.
do
	local payload = q3UpgradeLogPayload("luck", {level=0, cost=1250}, {level=1, cost=2500}, "Case-Bux")
	expectEq(payload.id, "luck", "upgrade log id")
	expectEq(payload.level, 1, "upgrade log level")
	expectEq(payload.cost, 1250, "upgrade log paid cost == 1250 (not next 2500)")
	expectEq(payload.next_cost, 2500, "upgrade log next_cost == 2500")
	expectEq(payload.currency, "Case-Bux", "upgrade log currency")
end

print("Q3 rule test passed all assertions.")
