-- Read-only local Edit: carrier body sweep, native terrain crown and bed,
-- bypasses, boarding approaches and suspension crossing. Does not move a character.
local W, V, F = workspace, Vector3.new, CFrame.new
assert(W:GetAttribute("CCWorldDeepways") == 10 and not game:GetService("RunService"):IsRunning())
local root = W["CC10 Deepways"]
local line = root.rail.Undercroft
local tr = game:GetService("CollectionService"):GetTagged("CC08TransitLine")
local stats = {
	lines = 0,
	seats = 0,
	headroom = math.huge,
	clearance = math.huge,
	sweep = 0,
	minWall = math.huge,
	hitCount = 0,
	rays = 0,
	features = {},
	intrusions = {},
	paths = {},
	bad = 0,
}
local ignore = {}
for _, o in tr do
	if o:IsDescendantOf(W) then
		stats.lines += 1
		table.insert(ignore, o.Vehicle)
		for _, p in o.Vehicle:GetChildren() do
			if p:IsA("Seat") and p.CanTouch and not p.Disabled then
				stats.seats += 1
			end
		end
	end
end
assert(stats.lines == 10 and stats.seats == 20)
local n = RaycastParams.new()
n.FilterType = Enum.RaycastFilterType.Include
n.FilterDescendantsInstances = { W.Terrain }
n.IgnoreWater = false
local h = RaycastParams.new()
h.FilterType = Enum.RaycastFilterType.Exclude
h.FilterDescendantsInstances = ignore
h.RespectCanCollide = true
local overlap = OverlapParams.new()
overlap.RespectCanCollide = true
overlap.FilterType = Enum.RaycastFilterType.Exclude
overlap.FilterDescendantsInstances = ignore
local a, b = line:GetAttribute("From"), line:GetAttribute("To")
local seen = {}
stats.length = (a.Position - b.Position).Magnitude
for i = 0, 840 do
	local f = a:Lerp(b, i / 840)
	local p = f.Position
	for _, hit in W:GetPartBoundsInBox(f * F(0, 2.64, 0), V(12, 7.12, 10), overlap) do
		if hit.CanCollide and not seen[hit] then
			seen[hit] = true
			stats.hitCount += 1
			if #stats.intrusions < 6 then
				table.insert(stats.intrusions, { hit:GetFullName(), i / 840 })
			end
		end
	end
	stats.sweep += 1
	for _, z in { -5, -2.5, 0, 2.5, 5 } do
		local q = p + V(0, 0, z)
		local roof = W:Raycast(q, V(0, 66, 0), n)
		local floor = W:Raycast(q, V(0, -22, 0), n)
		stats.rays += 2
		assert(roof and floor and floor.Material ~= Enum.Material.Water, "Incomplete tunnel @ " .. tostring(q))
		stats.headroom = math.min(stats.headroom, roof.Position.Y - p.Y)
		stats.clearance = math.min(stats.clearance, p.Y - floor.Position.Y - 2.28)
	end
	for _, s in { -1, 1 } do
		local hit = W:Raycast(p + V(0, 2.5, 0), V(0, 0, 50 * s), n)
		stats.rays += 1
		if hit then
			stats.minWall = math.min(stats.minWall, hit.Distance - 5)
		end
	end
end
local paths = {
	west = { V(-325, 8, -634), V(-325, 8, -590), V(-300, 8, -590), line.A:GetAttribute("Toe"), a * V(0, 0, 14.08), a * V(
		0,
		0,
		9.65
	) },
	east = { V(145, 8, -634), V(145, 8, -590), V(120, 8, -590), line.B:GetAttribute("Toe"), b * V(0, 0, 14.08), b * V(
		0,
		0,
		9.65
	) },
	bypass = { a * V(0, 0, 11.25), b * V(0, 0, 11.25) },
}
if root:FindFirstChild("railSpan") then
	local span = root.railSpan["Sootwatch crossing"]
	paths.span = {
		span:GetAttribute("East"),
		span:GetAttribute("EastTower"),
		span:GetAttribute("WestTower"),
		span:GetAttribute("West"),
	}
	stats.bridge =
		{ length = (paths.span[1] - paths.span[4]).Magnitude, open = span:GetAttribute("ClearSpan"), relief = 0 }
	for i = 0, 90 do
		local p = paths.span[2]:Lerp(paths.span[3], i / 90)
		local floor = W:Raycast(p + V(0, 2, 0), V(0, -120, 0), n)
		if floor then
			stats.bridge.relief = math.max(stats.bridge.relief, p.Y - floor.Position.Y)
		end
	end
end
for tag, path in paths do
	local res = { points = 0, steps = 0, heads = 0, worst = 0 }
	stats.paths[tag] = res
	for i = 2, #path do
		local p, q = path[i - 1], path[i]
		local side = (q - p):Cross(Vector3.yAxis).Unit
		local stops = math.ceil((p - q).Magnitude / 0.52)
		for j = 0, stops do
			for _, k in { -1.15, 0, 1.15 } do
				local x = p:Lerp(q, j / stops) + side * k
				local floor = W:Raycast(x + V(0, 1.6, 0), V(0, -3.25, 0), h)
				local top = W:Raycast(x + V(0, 0.92, 0), V(0, 5.2, 0), h)
				res.points += 1
				local delta = floor and math.abs(floor.Position.Y - x.Y) or 100
				res.worst = math.max(res.worst, delta)
				if delta > 0.91 then
					res.steps += 1
					res.first = res.first
						or (tostring(x) .. " on " .. (floor and floor.Instance:GetFullName() or "void"))
				end
				if top then
					res.heads += 1
					res.blocker = res.blocker or (tostring(x) .. " blocked by " .. top.Instance:GetFullName())
				end
			end
		end
	end
	stats.bad += res.steps + res.heads
end
stats.pass = stats.hitCount == 0
	and stats.clearance > 0.25
	and stats.headroom >= 8
	and stats.minWall > 1
	and stats.bad == 0
return game:GetService("HttpService"):JSONEncode(stats)
