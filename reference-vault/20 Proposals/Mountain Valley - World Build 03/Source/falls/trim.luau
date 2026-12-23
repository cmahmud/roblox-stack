-- Whitecap 03.1. Correct an inherited inclined guard's low toe at the west junction,
-- and recess a non-solid wheel cap 0.22 stud. No route, gameplay or other edits.
local W = workspace
local rs = game:GetService("RunService")
assert(
	W:GetAttribute("CCWorldBuild") == 3
		and game.PlaceId == 0
		and game.GameId == 0
		and rs:IsStudio()
		and not rs:IsRunning(),
	"Expected local Build 03 Edit"
)
local source = assert(W:FindFirstChild("CCWorld02Signal"))
local gorge = assert(W:FindFirstChild("CCWorld03Falls"))
assert(
	source:GetAttribute("SignalAuthor") == "LanternSteps02"
		and gorge:GetAttribute("Author") == "Whitecap03"
		and not gorge:GetAttribute("WestTrim"),
	"Requires untrimmed west walk"
)
local V = Vector3.new
local function one(g, n, at)
	local hit
	for _, p in g:GetDescendants() do
		if p:IsA("Part") and p.Name == n and (p.Position - at).Magnitude < 0.015 then
			assert(not hit, "Ambiguous " .. n)
			hit = p
		end
	end
	return assert(hit, "Missing " .. n)
end
local guard = one(source, "Edge guard", V(-87.70, 13.15, -75.085))
local axle = one(gorge, "Wheel axle", V(-118.1, 14.57, -118.96))
assert(
	guard.Anchored
		and guard.CanCollide
		and guard.Transparency == 1
		and (guard.Size - V(0.29, 15, 25.181242)).Magnitude < 0.01
)
assert(axle.Anchored and not axle.CanCollide and (axle.Size - V(0.27, 0.35, 0.35)).Magnitude < 0.01)
local before, size, cap = guard.CFrame, guard.Size, axle.CFrame
local rp = RaycastParams.new()
rp.RespectCanCollide = true
local count = 0
local ok, err = pcall(function()
	-- Same footprint along the rail centerline, with vertical end cuts. Extend to
	-- both original elevation extrema: y2.15 at the lower end and y24.15 atop.
	guard.CFrame = CFrame.new(guard.Position)
	guard.Size = V(0.29, 22, 24.188)
	axle.CFrame = cap - V(0, 0, 0.22)
	for i = 0, 22 do
		local z = -93.24 + i * 0.2
		for j = 0, 24 do
			local x = -89.4 + j * 0.12
			local hit = W:Raycast(V(x, 11.4, z), V(0, -2.1, 0), rp)
			assert(hit and math.abs(hit.Position.Y - 10.1) < 0.035, "Unexpected seam surface at " .. x .. ", " .. z)
			assert(not W:Raycast(V(x, 10.19, z), V(0, 5.86, 0), rp), "Raised obstruction")
			count += 1
		end
	end
	for _, z in { -63.1, -69, -75, -82, -87.05 } do
		local y = 3.1 + (-z - 63) * 7 / 24.17
		local hit = W:Raycast(V(-86.91, y + 1.64, z), V(-1.08, 0, 0), rp)
		assert(hit and hit.Instance == guard, "Lost west safety rail")
	end
end)
if not ok then
	guard.CFrame = before
	guard.Size = size
	axle.CFrame = cap
	error(err)
end
gorge:SetAttribute("WestTrim", "Vertical 03.1")
return { seam = count, rail = 5, axleRecess = 0.22 }
