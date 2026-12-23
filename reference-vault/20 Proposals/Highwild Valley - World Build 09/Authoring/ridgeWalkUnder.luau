-- Play Client QA. Position once on a verified road, then normal Humanoid movement.
local V = Vector3.new
local P = game:GetService("Players").LocalPlayer
local c = P.Character
local h, root = c.Humanoid, c.HumanoidRootPart
local route={{-147,153,-532},{-126,134,-495},{-91,119,-482},{-58,109,-471},{-32,106,-487},{-26,104,-509},{-28,104,-542},{-16,112,-565},{6,124,-572},{24,135,-573},{42,144,-561},{42,144,-536},{57,146,-515},{84,161,-483}}
local MODE="Lower Rillgate"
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

