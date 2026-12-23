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
					if take>0 then counts[i]=take;copies-=take end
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
