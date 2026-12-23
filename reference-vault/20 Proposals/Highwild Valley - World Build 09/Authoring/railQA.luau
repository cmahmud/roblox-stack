-- Edit-only, read-only authoring check. Native collision candidates, terrain probes,
-- station/stair/transfer floor continuity and accessible headroom along walking approaches.
local W = workspace
assert(W:GetAttribute("CCWorldHighwild") == 9 and not game:GetService("RunService"):IsRunning())
local V, F = Vector3.new, CFrame.new
local all = game:GetService("CollectionService"):GetTagged("CC08TransitLine")
local lines = {}
local skip = {}
for _, m in all do
	if m:IsDescendantOf(W) then
		assert(not lines[m.Name], "duplicate line")
		lines[m.Name] = m
		table.insert(skip, m.Vehicle)
	end
end
assert(#skip == 9, "wrong carrier count")
local o = OverlapParams.new()
o.FilterType = Enum.RaycastFilterType.Exclude
o.FilterDescendantsInstances = skip
o.RespectCanCollide = true
local r = RaycastParams.new()
r.FilterType = Enum.RaycastFilterType.Include
r.FilterDescendantsInstances = { W.Terrain }
r.IgnoreWater = true
local road = RaycastParams.new()
road.FilterType = Enum.RaycastFilterType.Exclude
road.FilterDescendantsInstances = skip
road.IgnoreWater = true
road.RespectCanCollide = true
local result = { travel = {}, access = {} }
for n, m in lines do
	local a, b = m:GetAttribute("From"), m:GetAttribute("To")
	local long = n == "Cable" or n == "Lift" or n == "Summit" or n == "Caldera"
	local water = n == "Boat" or n == "Scenic"
	local height = long and 7.84 or 6
	local width = long and 12.16 or 12
	local depth = long and 10.12 or 10
	local num = math.ceil((a.Position - b.Position).Magnitude / 0.7)
	local seen = {}
	local info =
		{ overlaps = 0, candidates = {}, rays = 0, minimum = 1e4, distance = (a.Position - b.Position).Magnitude, seats = 0 }
	for _, k in m.Vehicle:GetChildren() do
		if k:IsA("Seat") and k.CanTouch and not k.Disabled then
			info.seats += 1
		end
	end
	for i = 0, num do
		local f = a:Lerp(b, i / num)
		for _, hit in W:GetPartBoundsInBox(f * F(0, (height - 0.92) / 2, 0), V(width, height + 0.92, depth), o) do
			if hit.CanCollide and not seen[hit] then
				seen[hit] = true
				info.overlaps += 1
				if #info.candidates < 5 then
					table.insert(info.candidates, hit:GetFullName() .. " @" .. math.floor(i / num * 100) .. "%")
				end
			end
		end
		local lateral = water and 8.1 or width * 0.5
		for _, x in { -lateral, -3.2, 0, 3.2, lateral } do
			for _, z in { -depth * 0.5, 0, depth * 0.5 } do
				local pos = f * V(x, 0, z)
				local hit = W:Raycast(V(pos.X, 535, pos.Z), V(0, -660, 0), r)
				info.rays += 1
				assert(hit, "no terrain under " .. n)
				local gap = pos.Y - hit.Position.Y - (water and 2.565 or 0.92)
				if gap < info.minimum then
					info.minimum = gap
					info.closest = tostring(hit.Position)
				end
			end
		end
	end
	result.travel[n] = info
end
local function deck(n, k)
	return lines[n]:GetAttribute(k)
end
local function land(n, k)
	return deck(n, k) * V(0, 0, 9.65)
end
local function stair(n, k, sign)
	local f = deck(n, k)
	return { land(n, k), f * V(sign * 7.4, 0, 9.65), f * V(sign * 21.4, -12, 9.65) }
end
local v = V(0, 0.08, 0)
local lobby = V(304.8, 202.08, -529)
local hamlet = V(146, 158.08, -614.4)
local paths = {
	glass = stair("Summit", "From", 1),
	castle = stair("Castle", "To", -1),
	eastCaldera = stair("Caldera", "From", -1),
	westCaldera = stair("Caldera", "To", 1),
	lodge = { land("Summit", "To") + v, lobby, V(303.1, 202.08, -541.5), land("Pass", "From") + v },
	lodgeExit = { lobby, lobby + V(4, 0, 0), lobby + V(18, -12.08, 0) },
	snow = { land("Pass", "To") + v, hamlet, land("Castle", "From") + v },
	snowExit = { hamlet, hamlet + V(0, 0, 3.93), hamlet + V(0, -12.08, 17.93) },
	fern = { land("Scenic", "From"), land("Scenic", "From") + V(-3, 0.025, 0.48), V(-48.15, 5.58, 135), V(
		-56.5,
		3.73,
		135
	) },
	cedar = {
		land("Scenic", "To"),
		land("Scenic", "To") + V(-0.22, 0.025, 0.78),
		V(24.6, 17.56, 235.68),
		V(24.6, 17.56, 241.55),
		V(24.6, 14.56, 247.8),
	},
}
for n, path in paths do
	local info = { count = 0, bad = 0, maxUp = -math.huge, maxDown = math.huge, blocked = 0 }
	for j = 2, #path do
		local a, b = path[j - 1], path[j]
		local side = (b - a):Cross(Vector3.yAxis).Unit
		local samples = math.ceil((b - a).Magnitude / 0.4)
		for t = 0, samples do
			for _, shift in { -1, 0, 1 } do
				local p = a:Lerp(b, t / samples) + side * shift
				local h = W:Raycast(p + V(0, 1.65, 0), V(0, -3.4, 0), road)
				local diff = h and h.Position.Y - p.Y or -100
				info.count += 1
				info.maxUp = math.max(info.maxUp, diff)
				info.maxDown = math.min(info.maxDown, diff)
				if math.abs(diff) > 0.84 then
					info.bad += 1
					info.firstBad = info.firstBad or (tostring(p) .. " floor " .. (h and h.Instance.Name or "absent"))
				end
				local ceiling = W:Raycast(p + V(0, 0.88, 0), V(0, 4.97, 0), road)
				if ceiling then
					info.blocked += 1
					info.firstHead = info.firstHead or (tostring(p) .. " by " .. ceiling.Instance:GetFullName())
				end
			end
		end
	end
	result.access[n] = info
end
return game:GetService("HttpService"):JSONEncode(result)
