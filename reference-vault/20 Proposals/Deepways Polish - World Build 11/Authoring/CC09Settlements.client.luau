local cc11Player = game:GetService("Players").LocalPlayer
-- Highwild 09 • No remotes, collisions, extra attachments or gameplay effects.
local w = workspace
local top = w:WaitForChild("CC09 Highwild", 25)
local src = top and top:WaitForChild("settle", 25)
if not src then
	return
end
local rotating, marks, hearths = {}, {}, {}
local A = CFrame.Angles
local lastSail, lastFlag = {}, {}
local function catch(p)
	local cf = p:GetAttribute("Still")
	if p:IsA("Model") and p.Name == "Sails" and cf then
		rotating[p] = cf
	elseif p:IsA("BasePart") and p.Name == "Pennon" and cf then
		marks[p] = cf
	elseif p:IsA("PointLight") and p.Parent and p.Parent.Name == "Coals" then
		hearths[p] = p.Brightness
	end
end
src.DescendantAdded:Connect(catch)
src.DescendantRemoving:Connect(function(p)
	rotating[p] = nil
	marks[p] = nil
	hearths[p] = nil
	lastSail[p], lastFlag[p] = nil, nil
end)
for _, p in src:GetDescendants() do
	catch(p)
end
local clock, travel, wind = 0, 0, 0
game:GetService("RunService").Heartbeat:Connect(function(dt)
	clock += dt
	if clock < 1 / 30 then
		return
	end
	dt = clock
	clock = 0
	local camera = w.CurrentCamera
	if not camera then
		return
	end
	local eye = camera.CFrame.Position
	local low = (w:GetAttribute("CCReducedMotion") == true or (cc11Player and cc11Player:GetAttribute("CCReducedMotion") == true))
	local weather = w:FindFirstChild("CC07 local light drizzle")
	local gust = math.clamp(tonumber(weather and weather:GetAttribute("RainStrength")) or 0, 0, 1)
	local tickAt = w:GetServerTimeNow()
	wind += ((0.29 + gust * 0.37 + 0.040 * math.sin(tickAt * 0.4)) - wind) * math.min(1, dt * 0.75)
	travel = (travel - math.min(0.20, dt) * wind * (low and 0.28 or 1)) % (math.pi * 2)
	for m, cf in rotating do
		local delta = cf.Position - eye
		local d2 = delta:Dot(delta)
		if m.PrimaryPart and d2 < 725^2 and tickAt >= (lastSail[m] or 0) then
			lastSail[m] = tickAt + (if d2 < 170^2 then 0 else .086)
			m:PivotTo(cf * A(0, 0, travel))
		end
	end
	for p, cf in marks do
		local delta = cf.Position - eye
		local d2 = delta:Dot(delta)
		if d2 < 500^2 and tickAt >= (lastFlag[p] or 0) then
			lastFlag[p] = tickAt + (if d2 < 140^2 then 0 else .10)
			local t = tickAt + cf.Position.X * 0.031
			p:PivotTo(
				cf
					* A(
						0,
						(0.24 + 0.12 * math.sin(t * 2.28) + 0.07 * math.sin(t * 3.13)) * (low and 0.18 or 1 + gust),
						0.08 * math.sin(t * 1.77) * (low and 0.1 or 1)
					)
			)
		end
	end
	for light, b in hearths do
		if light.Parent and (light.Parent.Position - eye).Magnitude < 110 then
			light.Brightness = b * (low and 1 or 1 + 0.055 * math.sin(tickAt * 7) + 0.046 * math.sin(tickAt * 12.2))
		end
	end
end)
