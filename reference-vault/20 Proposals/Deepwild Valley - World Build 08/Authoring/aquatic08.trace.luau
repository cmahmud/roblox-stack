-- Read-only re-open check. Radius +3 / -3 around the 12-waypoint
-- centerline is entirely water. Never teleports the player.
local V = Vector3.new
local route = {
	V(88, -8, 140),
	V(88, -12, 140),
	V(100, -18, 140),
	V(112, -24, 140),
	V(140, -24, 140),
	V(150, -24, 140),
	V(150, -24, 158),
	V(150, -24, 176),
	V(112, -24, 176),
	V(100, -18, 176),
	V(88, -12, 176),
	V(88, -8, 176),
}
local root = workspace["CC08 Deepwild"].aquatic08["Reedglass Soundings"]
local M, O = workspace.Terrain:ReadVoxels(Region3.new(V(80, -40, 112), V(176, -4, 204)), 4)
local ok, cols = pcall(function()
	return workspace.Terrain:ReadVoxelChannels(
		Region3.new(V(80, -40, 112), V(176, -4, 204)),
		4,
		{ "SolidMaterial", "SolidOccupancy", "LiquidOccupancy" }
	)
end)
local rpt = {
	failuresByVoxel = {},
	channelOK = ok,
	points = 0,
	wet = 0,
	failures = 0,
	roof = 0,
	solid = 0,
	pieces = 0,
	length = 0,
	actors = root:GetAttribute("LiveActors"),
	active = root:GetAttribute("Animating"),
	rigs = {},
}
for n = 2, #route do
	local a, b = route[n - 1], route[n]
	local d = (b - a).Magnitude
	rpt.length += d
	local m = math.ceil(d / 1.5)
	for t = 0, m do
		local v = a:Lerp(b, t / m)
		for _, q in { V(0, 0, 0), V(-3, 0, 0), V(3, 0, 0), V(0, -3, 0), V(0, 3, 0), V(0, 0, -3), V(0, 0, 3) } do
			local p = v + q
			local i, j, k =
				math.floor((p.X - 80) / 4) + 1, math.floor((p.Y + 40) / 4) + 1, math.floor((p.Z - 112) / 4) + 1
			rpt.points += 1
			if M[i][j][k] == Enum.Material.Water and O[i][j][k] > 0.6 then
				rpt.wet += 1
			else
				rpt.failures += 1
				local key = ("%d,%d,%d"):format(i * 4 + 78, j * 4 - 42, k * 4 + 110)
				rpt.failuresByVoxel[key] = {
					M[i][j][k].Name,
					O[i][j][k],
					(ok and cols.SolidOccupancy[i][j][k]) or -1,
					(ok and cols.LiquidOccupancy[i][j][k]) or -1,
				}

				rpt.first = rpt.first or tostring(p)
			end
		end
	end
end
for _, p in { V(138, -24, 136), V(150, -24, 158), V(150, -24, 178) } do
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace.Terrain }
	params.IgnoreWater = true
	local h = workspace:Raycast(p, V(0, 30, 0), params)
	if h then
		rpt.roof += 1
	end
end
for _, p in root:GetDescendants() do
	if p:IsA("BasePart") then
		rpt.pieces += 1
		if p.CanCollide then
			rpt.solid += 1
		end
	elseif p:IsA("Model") and p:GetAttribute("Species") then
		table.insert(rpt.rigs, p.Name .. " " .. tostring(p:GetPivot().Position))
	end
end
return rpt
