-- Read-only on Edit or Client. Report per-actor motion and probe room above approach/summit.
local root = workspace["CC08 Deepwild"].elder
local result = {}
local V = Vector3.new
for _, m in root.Elders:GetChildren() do
	local den = root.Eyries[m:GetAttribute("Den")]
	local a = m:GetAttributes()
	local pos = m.Chest["Charged breast"].Position
	local p = {
		name = m.Name,
		den = den.Name,
		state = a.State,
		departures = a.Departures,
		landings = a.Landings,
		breath = a.Exhalations,
		p = { pos.X, pos.Y, pos.Z },
		wing = (m.LeftWing.Thumb.Position - m.RightWing.Thumb.Position).Magnitude,
		visible = 0,
		parts = 0,
		solid = 0,
		cycle = a.Cycle,
		rest = a.RoostSeconds,
	}
	for _, q in m:GetDescendants() do
		if q:IsA("BasePart") then
			p.parts += 1
			if q.CanCollide or q.CanTouch or q.CanQuery or not q.Anchored then
				p.solid += 1
			end
			if q.Parent.Name == "Mist" and q.Transparency < 0.75 then
				p.visible += 1
			end
		end
	end
	for _, key in { "Approach", "Summit", "Landing" } do
		local v = den:GetAttribute(key)
		local ray = workspace:Raycast(v + V(0, 4.5, 0), V(0, -7, 0))
		p[key] = { v.X, v.Y, v.Z, ray and ray.Instance.Name or "none", ray and ray.Position.Y or -999 }
	end
	result[#result + 1] = p
end
assert(#result == 3)
return result
