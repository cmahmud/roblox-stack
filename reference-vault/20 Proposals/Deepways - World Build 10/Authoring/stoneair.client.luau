-- Fade in a slight underground color grade only after measuring an overhead mountain roof.
local W, L, R = workspace, game:GetService("Lighting"), game:GetService("RunService")
local V, RGB = Vector3.new, Color3.fromRGB
local q = RaycastParams.new()
q.FilterType = Enum.RaycastFilterType.Include
q.FilterDescendantsInstances = { W.Terrain }
q.IgnoreWater = true
local g = Instance.new("ColorCorrectionEffect", L)
g.Name = "CC10 Stone air"
local amount, k, sum = 0, 0, 0
R.Heartbeat:Connect(function(dt)
	sum += dt
	if sum < 0.08 then
		return
	end
	local age = math.min(sum, 0.15)
	sum = 0
	local c = W.CurrentCamera
	if not c then
		return
	end
	local p = c.CFrame.Position
	local near = p.Z < -372 and p.Z > -874 and p.X > -738 and p.X < 605 and p.Y >= 3 and p.Y < 115
	if near then
		local hit = W:Raycast(p + V(0, 1, 0), V(0, 130, 0), q)
		k = hit and math.clamp((hit.Position.Y - p.Y - 3) / 16, 0, 1) or 0
	else
		k = 0
	end
	amount = amount + (k - amount) * math.min(1, age * 2.8)
	g.Brightness = -amount * 0.11
	g.Contrast = amount * 0.16
	g.Saturation = -amount * 0.09
	g.TintColor = RGB(255, 255, 255):Lerp(RGB(193, 211, 222), amount * 0.56)
	g:SetAttribute("Depth", amount)
end)
