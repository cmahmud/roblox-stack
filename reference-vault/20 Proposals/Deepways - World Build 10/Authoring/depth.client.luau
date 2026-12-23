-- Animate only local decorative accents. Clock comes from the shared server time;
-- the physical deck, route colliders and Terrain are static, so players remain stable.
local root = workspace:WaitForChild("CC10 Deepways", 30)
if not root then
	return
end
local group = root:WaitForChild("depth", 30)
if not group then
	return
end
local items = {}
local function register(p)
	if p:IsA("BasePart") and p:GetAttribute("Seed") and not p.CanCollide then
		items[p] =
			{ f = p.CFrame, v = p:GetAttribute("Seed"), flow = p.Name == "Current", light = p:FindFirstChildOfClass(
				"PointLight"
			) }
	end
end
for _, p in group:GetDescendants() do
	register(p)
end
group.DescendantAdded:Connect(register)
group.DescendantRemoving:Connect(function(p)
	items[p] = nil
end)
local elapsed = 0
game:GetService("RunService").Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 1 / 15 then
		return
	end
	elapsed = 0
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local eye = cam.CFrame.Position
	if eye.Y > 102 then
		return
	end
	local t = workspace:GetServerTimeNow()
	for p, q in items do
		if (q.f.Position - eye).Magnitude < 175 then
			if q.flow then
				local u = (t * 0.226 + q.v) % 1
				p.CFrame = q.f * CFrame.new(0.35 * math.sin(t + q.v), 0.14 * math.sin(t * 1.33 + q.v), 4 - 8 * u)
				p.Transparency = 0.15 + 0.71 * (2 * u - 1) ^ 4
			else
				local k = 0.5 + 0.5 * math.sin(t * 1.58 + q.v)
				p.Transparency = 0.14 + 0.39 * k
				if q.light then
					q.light.Brightness = 2.36 - 1.1 * k
				end
			end
		end
	end
end)
