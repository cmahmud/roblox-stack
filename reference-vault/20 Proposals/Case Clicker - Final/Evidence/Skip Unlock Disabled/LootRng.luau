-- ServerScriptService/Config/LootRng.luau
-- Server-only RNG and Luck L2 formula A (rarity tilt 1.3%/level, max 100).
-- Matches TicketDeckV4.client.luau lines 659-706 and Stack.roll lines 3378-3393.
local LootRng = {}

local MAX_SAFE = 9007199254740991
LootRng.LUCK_TILT_PER_LEVEL = 0.013
LootRng.LUCK_CAP = 100

local function whole(n)
	return type(n) == "number" and n >= 0 and n <= MAX_SAFE and n % 1 == 0
end

function LootRng.luckTiltWeights(weights, k)
	local lo
	for i = 1, #weights do
		if weights[i] > 0 then
			lo = i
			break
		end
	end
	local tilted = table.create(#weights, 0)
	if not lo then return tilted, 0 end
	local factor = 1 + (LootRng.LUCK_TILT_PER_LEVEL * k)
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

function LootRng.luckNormalizedOdds(weights, k)
	local tilted, total = LootRng.luckTiltWeights(weights, k)
	local probs = table.create(#weights, 0)
	if total <= 0 then return probs end
	for i = 1, #weights do
		probs[i] = tilted[i] / total
	end
	return probs
end

function LootRng.luckPickRarity(weights, k, u)
	local probs = LootRng.luckNormalizedOdds(weights, k)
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

function LootRng.roll(caseIndex, count, rng, luckLevel, registry)
	assert(whole(count) and count > 0, "Invalid roll count")
	assert(registry and registry.odds[caseIndex], "Invalid case index")
	local k = math.clamp(math.floor(tonumber(luckLevel) or 0), 0, LootRng.LUCK_CAP)
	local id
	if k > 0 then
		local rarity = LootRng.luckPickRarity(registry.odds[caseIndex], k, rng:NextNumber())
		local bucket = registry.tiers[rarity]
		id = assert(bucket[rng:NextInteger(1, #bucket)], "Invalid luck bucket entry")
	else
		id = assert(registry.atTicket(caseIndex, rng:NextInteger(1, registry.total(caseIndex))), "Invalid exact ticket")
	end
	local entry = assert(registry.rows[id], "Missing pool entry")
	local unit = entry.unitValue or entry[3]
	assert(whole(unit) and count <= math.floor(MAX_SAFE / unit), "Invalid exact value")
	return table.freeze({
		rowIndex = id,
		entry = entry,
		count = count,
		unit = unit,
		total = unit * count,
	})
end

-- Exact multinomial counts equal a sequence of independent drops without allocating per copy.
-- For small opens keep the original single-ticket/luck draw. For large counts, split by
-- rarity then item using binomial conditional probabilities (never a fixed-quota rounding).
local function u01(rng)
	return math.clamp(rng:NextNumber(), 1.1102230246251565e-16, 1-1.1102230246251565e-16)
end
local function gammaShape(rng,k)
	local d=k-1/3
	local c=1/math.sqrt(9*d)
	while true do
		local x=math.sqrt(-2*math.log(u01(rng)))*math.cos(2*math.pi*u01(rng))
		local a=1+c*x
		if a>0 then
			local v=a*a*a
			local u=u01(rng)
			if u<1-.0331*x*x*x*x or math.log(u)<.5*x*x+d*(1-v+math.log(v)) then return d*v end
		end
	end
end
local function binom(n,p,rng)
	if n<=0 or p<=0 then return 0 end
	if p>=1 then return n end
	if p>.5 then return n-binom(n,1-p,rng) end
	if n*p<12 then
		-- Geometric waiting times for Bernoulli successes; avoid 1-p cancellation.
		local logq=if p<1e-5 then -p*(1+p*(.5+p/3)) else math.log(1-p)
		local i,hits=0,0
		while i<n do
			i+=1+math.floor(math.log(u01(rng))/logq)
			if i<=n then hits+=1 end
		end
		return hits
	end
	-- The a-th ordered uniform has law Beta(a,n+1-a); conditioning on it
	-- leaves independent uniforms on the chosen side. Each recursion removes almost all expected successes.
	local a=math.floor(n*p)
	local u,v=gammaShape(rng,a),gammaShape(rng,n+1-a)
	local z=u/(u+v)
	if z<=p then return a+binom(n-a,(p-z)/(1-z),rng) end
	return binom(a-1,p/z,rng)
end
function LootRng.batch(caseId,count,rng,luck,reg)
	assert(whole(count) and count>=1, "invalid opening quantity")
	local counts={}
	if count<=256 then
		for _=1,count do
			local value=LootRng.roll(caseId,1,rng,luck,reg)
			counts[value.rowIndex]=(counts[value.rowIndex] or 0)+1
		end
	else
		local weights={}
		if luck>0 then
			weights=LootRng.luckTiltWeights(reg.odds[caseId],math.min(luck,LootRng.LUCK_CAP))
		else
			for r=1,7 do weights[r]=#reg.tiers[r]*reg.widths[caseId][r] end
		end
		local left=count
		for r=1,7 do
			local mass=0
			for j=r,7 do mass+=weights[j] end
			if weights[r]>0 and left>0 then
				local copies=binom(left,weights[r]/mass,rng)
				left-=copies
				local ids=reg.tiers[r]
				for j,i in ipairs(ids) do
					if copies==0 then break end
					local take=binom(copies,1/(#ids-j+1),rng)
					if take>0 then counts[i]=(counts[i] or 0)+take;copies-=take end
				end
			end
		end
		assert(left==0,"incomplete award")
	end
	local groups={}
	local value=0
	for row,n in pairs(counts) do
		local e=reg.rows[row]
		groups[#groups+1]={e.localId,n,0}
		value+=e.unitValue*n
	end
	table.sort(groups,function(a,b)
		local x,y=reg.byId[a[1]],reg.byId[b[1]]
		if x.rarity~=y.rarity then return x.rarity>y.rarity end
		if x.unitValue~=y.unitValue then return x.unitValue>y.unitValue end
		return x.localId<y.localId
	end)
	return groups,value
end

-- Disclosure uses exactly the final redirected draw slots in the current server registry.
local disclosureCache = {}
local PAGE_SIZE = 24
function LootRng.skipOddsVersion(luck)
	return "launch-v5-odds-1:l" .. tostring(math.clamp(math.floor(luck), 0, LootRng.LUCK_CAP))
end

function LootRng.skipOddsPage(caseId, luck, cursor, reg)
	cursor = if cursor == nil then 1 else cursor
	if not (whole(caseId) and caseId >= 1 and caseId <= 7 and whole(luck) and whole(cursor) and cursor >= 1) then
		return {ok=false,message="Invalid case or page."}
	end
	luck = math.min(luck,LootRng.LUCK_CAP)
	local version = LootRng.skipOddsVersion(luck)
	local hit
	for i, entry in ipairs(disclosureCache) do
		if entry.reg == reg and entry.caseId == caseId and entry.version == version then
			hit = table.remove(disclosureCache,i)
			break
		end
	end
	if not hit then
		local byId, rows = {}, {}
		local tilted = if luck>0 then LootRng.luckNormalizedOdds(reg.odds[caseId],luck) else nil
		local denominator = reg.total(caseId)
		for tier, slots in ipairs(reg.tiers) do
			local slotP = if tilted then tilted[tier] / #slots else reg.widths[caseId][tier] / denominator
			if slotP > 0 then
				for _, row in ipairs(slots) do
					local item = reg.rows[row]
					local result = byId[item.localId]
					if not result then
						result = {id=item.localId,name=item.name,probability=0}
						byId[item.localId] = result
						rows[#rows+1] = result
					end
					result.probability += slotP
				end
			end
		end
		table.sort(rows,function(a,b)
			return if a.probability~=b.probability then a.probability>b.probability else a.id<b.id
		end)
		hit = {reg=reg,caseId=caseId,version=version,rows=rows}
	end
	table.insert(disclosureCache,1,hit)
	if #disclosureCache > 6 then table.remove(disclosureCache) end
	local total = #hit.rows
	local pages = math.ceil(total/PAGE_SIZE)
	if cursor>pages then return {ok=false,message="Page unavailable."} end
	local batch = {}
	for i=(cursor-1)*PAGE_SIZE+1, math.min(cursor*PAGE_SIZE,total) do batch[#batch+1] = hit.rows[i] end
	return {ok=true,caseId=caseId,luck=luck,oddsVersion=version,page=cursor,
		pageCount=pages,totalItems=total,nextCursor=if cursor<pages then cursor+1 else nil,items=batch}
end

return table.freeze(LootRng)
