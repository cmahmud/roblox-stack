-- Two independent Play fixtures. Reposition to the *start* only, all subsequent motion is walked.
local w = workspace
local V, F = Vector3.new, CFrame.new
local c = game:GetService("Players").LocalPlayer.Character
local h, hrp = c.Humanoid, c.HumanoidRootPart
local district = w["CC10 Deepways"].village
local r = { ok = false, legs = {}, staged = 0 }
local function step(label, p)
	local from = os.clock()
	h:MoveTo(p)
	local function delta()
		return ((hrp.Position - p) * V(1, 0, 1)).Magnitude
	end
	repeat
		task.wait(0.05)
	until delta() < 1.12 or os.clock() - from > 3.65 or h.Health <= 0
	task.wait(0.16)
	table.insert(
		r.legs,
		{ name = label, distance = delta(), ground = h.FloorMaterial.Name, at = tostring(hrp.Position) }
	)
	if delta() > 1.9 or h.FloorMaterial == Enum.Material.Air or h.Health <= 0 then
		r.issue = label
		return false
	end
	return true
end
local function stage(v)
	c:PivotTo(F(v + V(0, 3.38, 0)))
	task.wait(0.43)
	r.staged += 1
end
stage(V(71, 8, -700))
for _, q in
	{
		{ "Taproom", 71, -725.8 },
		{ "Eastern doorway", 82.3, -726 },
		{ "Covered walk", 86.85, -726 },
		{ "Lodging", 97, -726 },
		{ "Lodging exit", 99, -717.52 },
		{ "Square", 99, -700 },
		{ "Market road", 76, -700 },
		{ "Glassworks", 76, -675 },
	}
do
	if not step(q[1], V(q[2], 8.8, q[3])) then
		return r
	end
end
r.ok = true
return r
