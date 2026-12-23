local t = workspace.Terrain
local p = RaycastParams.new()
p.FilterType = Enum.RaycastFilterType.Include
p.FilterDescendantsInstances = { t }
local data = {}
for i, q in
	{
		{ 100, -612 },
		{ 100, -680 },
		{ 80, -706 },
		{ 120, -804 },
		{ 60, -813 },
		{ 40, -601 },
		{ 20, -687 },
		{ 2, -694 },
		{ -86, -684 },
		{ -110, -710 },
		{ -300, -612 },
		{ 335, -656 },
	}
do
	local v = Vector3.new(q[1], 18, q[2])
	local floor = workspace:Raycast(v, Vector3.new(0, -28, 0), p)
	local roof = workspace:Raycast(v, Vector3.new(0, 120, 0), p)
	table.insert(
		data,
		{ x = q[1], z = q[2], floor = floor and floor.Position.Y or "none", roof = roof and roof.Position.Y or "none" }
	)
end
return game:GetService("HttpService"):JSONEncode(data)
