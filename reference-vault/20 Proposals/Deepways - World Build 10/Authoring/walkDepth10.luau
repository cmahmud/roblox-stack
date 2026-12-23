-- Native headway samples use only attached local place. Each run stages once, then walks the entire given route.
local W = workspace
local P = game:GetService("Players").LocalPlayer
local c = P.Character
local h = c.Humanoid
local r = c.HumanoidRootPart
local V = Vector3.new
local plans = {
	Archive = {
		{ -133, 8, -684 },
		{ -112, 8, -684 },
		{ -91, 8, -684 },
		{ -70, 8, -684 },
		{ -50, 8, -684 },
		{ -35, 8, -684 },
		{ -29, 8, -700 },
		{ -5, 8, -700 },
		{ 16, 8, -700 },
		{ 42, 8, -700 },
		{ 66, 8, -700 },
		{ 91, 8, -700 },
		{ 120, 8, -700 },
	},
	Scoria = {
		{ -655, 114, -430 },
		{ -666, 114, -426 },
		{ -682, 108, -418 },
		{ -693, 104, -412 },
		{ -699, 97, -398 },
		{ -710, 84, -374 },
		{ -695, 75, -361 },
		{ -677, 64, -345 },
	},
	EastSteps = { { 430, 190, -664 }, { 438, 190, -672 }, { 447, 182, -689 }, { 455, 177, -706 }, { 472, 168, -724 }, {
		496,
		153,
		-748,
	} },
	Pinion = { { -382, 94, -406 }, { -394, 94, -406 }, { -414, 87, -405 }, { -425, 83, -404 }, { -446, 74, -397 }, {
		-464,
		67,
		-391,
	} },
	Sluice = { { -28, 106, -512 }, { -38, 106, -512 }, { -55, 98, -519 }, { -72, 91, -527 }, { -96, 82, -533 }, {
		-125,
		72,
		-540,
	} },
}
local plan = plans[MODE]
assert(plan)
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { c }
params.RespectCanCollide = true
local function surface(p)
	local v = V(table.unpack(p))
	local trace = W:Raycast(v + V(0, 7.25, 0), V(0, -19, 0), params)
	return trace and trace.Material ~= Enum.Material.Water and trace.Position
end
local start = surface(plan[1])
local report = { legs = {}, success = false, mode = MODE }
if not start then
	report.error = "Start has no ground"
	return report
end
c:PivotTo(CFrame.new(start + V(0, 3.15, 0)))
task.wait(0.35)
for i = 2, #plan do
	local goal = surface(plan[i])
	if not goal then
		report.error = "Missing handheld floor " .. i
		return report
	end
	local t = os.clock()
	local from = r.Position
	h:MoveTo(goal)
	local function d()
		return ((r.Position - goal) * V(1, 0, 1)).Magnitude
	end
	repeat
		task.wait(0.07)
	until d() < 1.65 or os.clock() - t > 4.8 or P.Character ~= c
	local x = {
		i = i,
		residual = d(),
		floor = h.FloorMaterial.Name,
		at = tostring(r.Position),
		goal = tostring(goal),
		dist = (r.Position - from).Magnitude,
	}
	table.insert(report.legs, x)
	if x.residual > 2.55 or x.floor == "Air" then
		report.error = "Walk interrupted " .. i
		return report
	end
end
report.success = true
return report
