-- Read-only after re-open: compare all saved roots and fan anchors to native terrain; check unused space around swim waypoints.
local t, box, scene = workspace.Terrain, RaycastParams.new(), workspace["CC10 Deepways"].living
local V = Vector3.new
box.FilterType = Enum.RaycastFilterType.Include
box.FilterDescendantsInstances = { t }
box.IgnoreWater = true
local summary = {
	trunks = 0,
	anchors = 0,
	maxDrift = 0,
	minCover = 1e4,
	badFlags = 0,
	unseated = {},
	shallowestFan = 1e4,
	wetSamples = 0,
	drySamples = 0,
	flanks = 0,
}
for _, p in scene:GetDescendants() do
	if not p:IsA("BasePart") then
		continue
	end
	local tree = p.Name == "Heartwood"
	if not p.Anchored or p.CanTouch or p.CanCollide ~= tree or p.CanQuery ~= tree then
		summary.badFlags += 1
	end
	if tree then
		summary.trunks += 1
		local saved = p:GetAttribute("Root10")
		local hit = workspace:Raycast(saved + V(0, 6, 0), V(0, -12, 0), box)
		if not hit or hit.Position.Y < p.Position.Y - p.Size.Y / 2 or math.abs(hit.Position.Y - saved.Y) > 0.12 then
			table.insert(summary.unseated, tostring(saved))
		end
		if hit then
			summary.maxDrift = math.max(summary.maxDrift, math.abs(hit.Position.Y - saved.Y))
			summary.minCover = math.min(summary.minCover, hit.Position.Y - p.Position.Y + p.Size.Y * 0.5)
		end
	elseif p.Name == "Clam bed" then
		summary.anchors += 1
		local hit = workspace:Raycast(V(p.Position.X, -23, p.Position.Z), V(0, -18, 0), box)
		if not hit or math.abs(hit.Position.Y - p.Position.Y - 0.32) > 0.12 then
			table.insert(summary.unseated, tostring(p.Position))
		end
		if hit then
			summary.shallowestFan = math.min(summary.shallowestFan, hit.Position.Y - p.Position.Y)
		end
	elseif p.Name == "Flank" then
		summary.flanks += 1
	end
end
local water =
	t:ReadVoxelChannels(Region3.new(V(80, -40, 112), V(176, -4, 204)), 4, { "LiquidOccupancy", "SolidOccupancy" })
for _, focus in { V(139, -19.3, 136), V(149, -19.6, 179) } do
	for a = -8, 8 do
		for b = -2, 2 do
			for c = -5, 5 do
				local q = focus + V(a, b, c)
				local x, y, z =
					math.floor((q.X - 80) / 4) + 1, math.floor((q.Y + 40) / 4) + 1, math.floor((q.Z - 112) / 4) + 1
				if water.LiquidOccupancy[x][y][z] > 0.97 and water.SolidOccupancy[x][y][z] < 0.01 then
					summary.wetSamples += 1
				else
					summary.drySamples += 1
				end
			end
		end
	end
end
return summary
