-- Play Client QA. Position once on a verified road, then normal Humanoid movement.
local V = Vector3.new
local P = game:GetService("Players").LocalPlayer
local c = P.Character
local h, root = c.Humanoid, c.HumanoidRootPart
local checks = {
	East = {
		{ 345, 252, -197 },
		{ 350, 252, -207 },
		{ 365, 252, -209 },
		{ 377, 249, -224 },
		{ 388, 247, -239 },
		{
			400,
			245,
			-253,
		},
		{
			397,
			239,
			-276,
		},
	},
	RidgeCross = {
		{ -57, 176, -515 },
		{ -42, 176, -510 },
		{ -21, 176, -510 },
		{ 0, 176, -510 },
		{ 19, 176, -510 },
		{ 34, 176, -510 },
		{ 49, 172, -502 },
		{ 65, 167, -493 },
	},
	West = {
		{ -155, 15.3, 239 },
		{ -180, 16, 238 },
		{ -199, 19.3, 229 },
		{ -220, 23, 219 },
		{ -240, 26.8, 220 },
		{
			-267,
			32,
			221,
		},
	},
	Snow = {
		{ 330, 188, -540 },
		{ 329, 188, -515 },
		{ 325, 188, -505 },
		{ 311, 188, -505 },
		{ 297, 188, -505 },
		{ 297, 188, -530 },
		{ 290, 188, -538 },
	},
}
local route = checks[MODE or "East"]
local function at(a)
	local g = V(unpack(a))
	local p = RaycastParams.new()
	p.RespectCanCollide = true
	p.IgnoreWater = false
	p.FilterDescendantsInstances = { c }
	p.FilterType = Enum.RaycastFilterType.Exclude
	local t = workspace:Raycast(g + V(0, 9, 0), V(0, -20, 0), p)
	return t and t.Material ~= Enum.Material.Water and t.Position
end
local start = at(route[1])
local report = { mode = MODE, start = tostring(start), legs = {}, passed = false }
if not start then
	return report
end
c:PivotTo(CFrame.new(start + V(0, 3.12, 0)))
task.wait(0.35)
for i = 2, #route do
	local dest = at(route[i])
	if not dest then
		report.failed = "No ground for " .. i
		break
	end
	local t = os.clock()
	h:MoveTo(dest)
	local function delta()
		return ((root.Position - dest) * V(1, 0, 1)).Magnitude
	end
	repeat
		task.wait(0.075)
	until delta() < 1.65 or os.clock() - t > 4.8 or P.Character ~= c
	local e = {
		i = i,
		position = tostring(root.Position),
		target = tostring(dest),
		residual = delta(),
		floor = h.FloorMaterial.Name,
		seconds = os.clock() - t,
	}
	table.insert(report.legs, e)
	if e.residual > 2.4 or e.floor == "Air" then
		report.failed = i
		break
	end
end
report.passed = #report.legs == #route - 1 and report.failed == nil
return report
