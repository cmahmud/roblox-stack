-- Read-only Studio Edit. Travel corridor above the floor and seated / standing riders.
local V, F = Vector3.new, CFrame.new
local W = workspace
local root = assert(W["CC08 Deepwild"]:FindFirstChild("transit"))
local omit = {}
for _, name in { "Mine", "Lift", "Cable", "Boat" } do
	table.insert(omit, root[name].Vehicle)
end
local o = OverlapParams.new()
o.FilterType = Enum.RaycastFilterType.Exclude
o.FilterDescendantsInstances = omit
o.RespectCanCollide = true
local r = RaycastParams.new()
r.FilterType = Enum.RaycastFilterType.Include
r.FilterDescendantsInstances = { W.Terrain }
r.IgnoreWater = true
local report = {}
for _, name in { "Mine", "Lift", "Cable", "Boat" } do
	local m = root[name]
	local a, b = m:GetAttribute("From"), m:GetAttribute("To")
	local seen = {}
	local data = { broadphase = {}, rays = 0, samples = 0, clearance = 1e4, overlapSources = 0 }
	local n = math.ceil((a.Position - b.Position).Magnitude / 0.75)
	local height = (name == "Cable" or name == "Lift") and 7.84 or 6
	local width = (name == "Cable" or name == "Lift") and 12.16 or 12
	local depth = (name == "Cable" or name == "Lift") and 10.12 or 10
	for i = 0, n do
		local f = a:Lerp(b, i / n)
		data.samples += 1
		local cf = f * F(0, (height - 0.92) * 0.5, 0)
		for _, hit in W:GetPartBoundsInBox(cf, V(width, height + 0.92, depth), o) do
			if hit.CanCollide and not seen[hit] then
				seen[hit] = true
				data.overlapSources += 1
				if #data.broadphase < 8 then
					table.insert(
						data.broadphase,
						{ name = hit:GetFullName(), distance = (f.Position - a.Position).Magnitude, at = tostring(
							hit.Position
						) }
					)
				end
			end
		end
		for _, x in { -width * 0.5, 0, width * 0.5 } do
			for _, z in { -depth * 0.5, 0, depth * 0.5 } do
				local p = f * V(x, 0, z)
				local h = W:Raycast(V(p.X, 366, p.Z), V(0, -445, 0), r)
				data.rays += 1
				if h then
					local gap = p.Y - h.Position.Y - 0.92
					if gap < data.clearance then
						data.clearance = gap
						data.closest = tostring(h.Position)
					end
				end
			end
		end
	end
	report[name] = data
end
return report
