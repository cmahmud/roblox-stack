-- Client Play readback of the live animation paths. Restore the previous camera.
local rt = game:GetService("RunService")
assert(rt:IsClient() and rt:IsStudio() and workspace:GetAttribute("CCWorldDeepways") == 10)
local c = workspace.CurrentCamera
local oldType, oldView = c.CameraType, c.CFrame
local root = workspace["CC10 Deepways"].depth
local V = Vector3.new
local out = {
	doors = root:GetAttribute("SurfaceExits"),
	spans = root:GetAttribute("SpanCount"),
	formations = root:GetAttribute("FormationCount"),
}
local function test(tag, pos, kind)
	c.CameraType = Enum.CameraType.Scriptable
	c.CFrame = CFrame.lookAt(pos, pos + V(-1, -0.2, -0.3))
	task.wait(0.35)
	local samples = {}
	for _, b in root:GetDescendants() do
		if
			b:IsA("BasePart")
			and b.Name == kind
			and b:GetAttribute("Seed")
			and (b.Position - pos).Magnitude < 126
			and not b.CanCollide
		then
			samples[b] = { b.Position, b.Transparency }
		end
	end
	local count, changed, peak = 0, 0, 0
	task.wait(0.53)
	for b, r in samples do
		local movement = (b.Position - r[1]).Magnitude
		local glow = math.abs(b.Transparency - r[2])
		local change = kind == "Current" and movement or glow
		count += 1
		if change > 0.001 then
			changed += 1
		end
		peak = math.max(peak, change)
	end
	local grade = game:GetService("Lighting"):FindFirstChild("CC10 Stone air")
	out[tag] = {
		samples = count,
		animated = changed,
		largestChange = peak,
		stoneAir = grade and grade:GetAttribute("Depth"),
		camera = tostring(c.CFrame.Position),
	}
end
local function run()
	test("lava", V(-555, 14, -594), "Current")
	test("geode", V(335, 16, -656), "Luminous inclusion")
end
local ok, err = pcall(run)
c.CameraType = oldType
c.CFrame = oldView
if not ok then
	error(err)
end
out.pass = out.lava.animated >= 25 and out.geode.animated >= 6 and out.doors == 4 and out.spans == 2
return out
