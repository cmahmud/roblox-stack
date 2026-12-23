-- Read-only, Studio client while the camera is near Reedglass. Two samples,
-- not a motion claim inferred from client configuration.
assert(
	game:GetService("RunService"):IsStudio()
		and game:GetService("RunService"):IsClient()
		and workspace:GetAttribute("CCWorldDeepwild") == 8
)
local scene = workspace["CC08 Deepwild"].aquatic08["Reedglass Soundings"]
local function snap()
	local r = {}
	for _, m in scene:GetChildren() do
		if m:GetAttribute("Species") then
			local k = m:FindFirstChild("Wing1") or m:FindFirstChild("Silk1")
			r[m.Name] = { pivot = m:GetPivot(), joint = m:GetPivot():ToObjectSpace(k.CFrame) }
		end
	end
	return r
end
local current = scene["Lampweed and anemones"]:FindFirstChild("Pearl current")
local a, p0 = snap(), current.Position
local dt = task.wait(0.77)
local b = snap()
local report = {
	sample = dt,
	animals = {},
	active = scene:GetAttribute("Animating"),
	moved = 0,
	articulated = 0,
	current = (current.Position - p0).Magnitude,
}
for name, prev in a do
	local displacement = (b[name].pivot.Position - prev.pivot.Position).Magnitude
	local joint = (b[name].joint.Position - prev.joint.Position).Magnitude
	report.animals[name] = { studs = displacement, articulation = joint }
	if displacement > 0.008 then
		report.moved += 1
	end
	if joint > 0.0001 then
		report.articulated += 1
	end
end
return report
