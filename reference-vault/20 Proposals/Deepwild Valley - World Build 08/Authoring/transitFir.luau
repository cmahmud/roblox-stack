-- Optional local 08-only street tree adjustment after modules; preserve all branches, tags and sway pivots.
assert(game:GetService("RunService"):IsEdit() and workspace:GetAttribute("CCWorldDeepwild") == 8 and game.PlaceId == 0)
local V = Vector3.new
local root = assert(workspace:FindFirstChild("Knucklewood", true))
assert(workspace["CC08 Deepwild"].transit.Mine)
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { workspace.Terrain }
local changes = {}
local rows = {}
for _, data in { { 1, 185, -10, 183, 5.8 }, { 3, 155, -20, 151, -31.5 } } do
	local m = assert(root:FindFirstChild("Kettle fir " .. data[1], true))
	local bole = assert(m:FindFirstChild("Golden bole"))
	local x, z = data[4], data[5]
	local base = workspace:Raycast(V(x, 300, z), V(0, -370, 0), params)
	assert(base and base.Material ~= Enum.Material.Water and base.Position.Y >= 0 and base.Position.Y < 16)
	local now = bole.Position
	local done = math.abs(now.X - x) < 0.05 and math.abs(now.Z - z) < 0.05
	assert(done or math.abs(now.X - data[2]) < 0.01 and math.abs(now.Z - data[3]) < 0.01, "Other tree already changed")
	if not done then
		local offset = V(x, base.Position.Y + bole.Size.Y * 0.5 - 1.4, z) - now
		table.insert(changes, { m, offset })
	end
	table.insert(rows, { tree = m.Name, x = x, z = z, soil = base.Position.Y, unchanged = done })
end
for _, edit in ipairs(changes) do
	local m, offset = edit[1], edit[2]
	m:PivotTo(m:GetPivot() + offset)
	for _, p in m:GetChildren() do
		local center = p:GetAttribute("Center")
		if typeof(center) == "Vector3" then
			p:SetAttribute("Center", center + offset)
		end
	end
end
return { rows = rows, adjusted = #changes }
