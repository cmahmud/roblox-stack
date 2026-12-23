-- Read-only Play check in front of the mill. Does not move the avatar/camera or trigger weather.
local src = workspace["CC09 Highwild"].settle
local mill = src.Lastmill["Mill court"].Sails
local hub = mill.PrimaryPart
local point = mill:FindFirstChild("Linen")
local flags = {}
local settles = { rotor = false, flags = 0, activeFlags = 0 }
local dist = (workspace.CurrentCamera.CFrame.Position - hub.Position).Magnitude
assert(dist < 200, "Place camera near Lastmill")
local start = point.Position
local center = hub.Position
local castle = src:FindFirstChild("Crownrest")
if castle then
	for _, p in castle:GetDescendants() do
		if p.Name == "Pennon" then
			flags[p] = p.CFrame
			settles.flags += 1
		end
	end
end
task.wait(0.97)
settles.centerDrift = (hub.Position - center).Magnitude
settles.linenMoved = (point.Position - start).Magnitude
settles.rotor = (settles.linenMoved > 0.06 and settles.centerDrift < 0.002)
for p, cf in flags do
	if (p.Position - cf.Position).Magnitude > 0.0001 then
		settles.activeFlags += 1
	end
end
return settles
