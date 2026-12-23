-- Read-only Client snapshot: does not set the preview clock or change the camera.
local root = workspace["CC08 Deepwild"].elder.Elders
local extra = workspace["CC09 Highwild"].dragons
local result =
	{ preview = extra:GetAttribute("PreviewSecond"), actors = {}, solid = 0, fish = 0, sparks = 0, parts = 0 }
for _, m in root:GetChildren() do
	local a = m:GetAttributes()
	local pos = m.Chest["Charged breast"].Position
	local d = {
		name = m.Name,
		species = a.Species,
		state = a.State,
		cycle = a.Cycle,
		rival = a.Rival,
		flights = a.Departures,
		landings = a.Landings,
		exhales = a.Exhalations,
		sleep = a.Sleeps,
		hunt = a.Hunts,
		clash = a.Clashes,
		counter = a.Counters,
		disengage = a.Disengages,
		eye = m.Skull.Iris.Transparency,
		joints = a.WingJoints,
		p = { pos.X, pos.Y, pos.Z },
		breath = 0,
		span = (m.LeftWing["Leading edge"].Position - m.RightWing["Leading edge"].Position).Magnitude,
	}
	for _, p in m.Mist:GetChildren() do
		if p.Transparency < 0.8 then
			d.breath += 1
		end
	end
	table.insert(result.actors, d)
end
for _, m in { root, extra } do
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			result.parts += 1
			if p.CanCollide or p.CanTouch or p.CanQuery or not p.Anchored then
				result.solid += 1
			end
			if p.Parent == extra.Reedglass and p.Transparency < 0.85 then
				if string.match(p.Name, "^Break") then
					result.sparks += 1
				elseif p.Name == "Fish" then
					result.fish += 1
				end
			end
		end
	end
end
return result
