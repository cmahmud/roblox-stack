-- Optional client-side Studio check with camera within 62 studs of Bluecap glade.
local g = workspace["CC08 Deepwild"].forest.Lanternfold
assert((workspace.CurrentCamera.CFrame.Position - Vector3.new(241, 10, 25)).Magnitude < 62, "Position near Bluecap")
local samples =
	{ g.Cairnfire.Fan.Silk, g.Rusk.Mask.Nose, g.Locket.Mask.Far.Tip, g["Amber curl"]["Glow pearl"], g.Bywater.Dust }
local baseline = {}
for j, p in samples do
	baseline[j] = p.CFrame
end
local slopes = {}
local result = {
	actors = g:GetAttribute("GardenActors"),
	moved = {},
	solids = 0,
	lights = 0,
	parts = 0,
	bearings = 0,
	route = slopes,
}
for _, part in g:GetDescendants() do
	if part:IsA("BasePart") then
		result.parts += 1
		if not part.Anchored or part.CanCollide or part.CanTouch or part.CanQuery then
			result.solids += 1
		end
	elseif part:IsA("PointLight") then
		result.lights += 1
	elseif part:IsA("Model") and part.PrimaryPart then
		result.bearings += 1
	end
end
local rp = RaycastParams.new()
rp.RespectCanCollide = true
for _, z in { 49, 45, 41, 35, 29, 23, 17, 11, 6 } do
	local q = assert(workspace:Raycast(Vector3.new(235, 28, z), Vector3.new(0, -36, 0), rp))
	table.insert(slopes, { z = z, floor = q.Instance.Name, y = q.Position.Y, up = q.Normal.Y })
end
task.wait(0.86)
for j, p in samples do
	result.moved[p.Name] = (p.Position - baseline[j].Position).Magnitude
end
return result
