-- Deepways 11 | movement pass
-- Lanternfold 08. No remote events, per-part scripts, asset IDs, physics or camera writes.
local W = workspace
local root = W:WaitForChild("CC08 Deepwild", 20)
local folder = root and root:WaitForChild("forest", 20)
local garden = folder and folder:WaitForChild("Lanternfold", 20)
if not garden then
	return
end
local V, F, A = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, clamp = math.sin, math.cos, math.clamp
local player = game:GetService("Players").LocalPlayer
local Lighting = game:GetService("Lighting")
local list = {}
for _, m in garden:GetChildren() do
	local a =
		{ actor = m, base = m:GetAttribute("Rest"), phase = m:GetAttribute("Beat"), kind = m:GetAttribute("Habit") }
	if a.kind == "Watcher" then
		a.head = m:WaitForChild("Mask")
		a.tail = m:WaitForChild("Brush")
		a.neck = a.head:GetAttribute("Rest")
		a.joint = a.tail:GetAttribute("Rest")
		a.earA = a.head:WaitForChild("Far")
		a.earB = a.head:WaitForChild("Near")
		a.socketA = a.earA:GetAttribute("Socket")
		a.socketB = a.earB:GetAttribute("Socket")
		a.gaze = 0
		a.awake = 0
		a.blink = {}
		for _, p in a.head:GetChildren() do
			if p.Name == "Eye" or p.Name == "Glint" then
				table.insert(a.blink, p)
			end
		end
	elseif a.kind == "Moonbloom" then
		a.lamp = m:WaitForChild("Lamp")
		a.light = a.lamp:FindFirstChildOfClass("PointLight")
		a.fans = {}
		a.dust = {}
		for _, p in m:GetChildren() do
			if p.Name == "Fan" then
				table.insert(a.fans, { p, p:GetPivot(), p:GetAttribute("Index") })
			elseif p.Name == "Dust" then
				table.insert(a.dust, { p, p:GetAttribute("Index") })
			end
		end
	elseif a.kind == "Crozier" then
		a.bead = m:WaitForChild("Glow pearl")
	else
		continue
	end
	table.insert(list, a)
end
local function ease(x)
	x = clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
local function watch(a, t, visitor, dt)
	local delta = a.base:PointToObjectSpace(visitor)
	local notice = ease((17 - delta.Magnitude) / 10)
	-- Turn only within a natural alert pose. An unseen passerby is heard, not tracked through 360 degrees.
	local turn = clamp(math.atan2(-delta.X, math.max(-delta.Z, 0.3)), -0.82, 0.82)
	local pulse = sin(1.17 * t + a.phase)
	local alpha = 1 - math.exp(-3.8 * dt)
	a.awake += (notice - a.awake) * alpha
	a.gaze += (turn * notice - a.gaze) * alpha
	local wake = a.awake
	local nod = 0.13 * sin(t * 0.63 + a.phase) + 0.033 * sin(t * 4.6)
	local pose = a.neck
		* F(0, -0.25 * (1 - wake) + 0.035 * pulse, 0)
		* A(-0.29 + 0.47 * wake + nod, a.gaze + 0.12 * pulse, 0.115 * sin(t * 1.37))
	a.head:PivotTo(pose)
	local twitch = 0.29 * ease((sin(t * 1.63 + a.phase) - 0.72) / 0.28) * sin(12 * t)
	a.earA:PivotTo(pose * a.socketA * A(-0.38 * (1 - wake) + twitch, 0, 0.26 * (1 - wake)))
	a.earB:PivotTo(pose * a.socketB * A(-0.23 * (1 - wake) - twitch * 0.6, 0, -0.1 * (1 - wake)))
	a.tail:PivotTo(
		a.joint * A(0.06 * pulse, 0.42 * sin(2.32 * t + a.phase) * (0.37 + 0.63 * wake), 0.13 * cos(1.89 * t))
	)
	local shut = (t + a.phase * 3.8) % 5.7 < 0.16
	if a.shut ~= shut then
		a.shut = shut
		for _, p in a.blink do
			p.Transparency = if shut then 1 else 0
		end
	end
end
local function flower(a, t, visitor, dusk)
	local near = ease((19 - (a.base.Position - visitor).Magnitude) / 14)
	local phase = a.phase
	local bloom = 0.21 * (1 - dusk) - 0.14 * near
	for _, u in a.fans do
		local turn = bloom + 0.07 * sin(1.13 * t + phase + u[3] * 0.5)
		u[1]:PivotTo(u[2] * A(0, 0, turn))
	end
	local pulse = 0.5 + 0.5 * sin(1.95 * t + phase)
	a.lamp.Transparency = 0.14 - 0.12 * pulse
	if a.light then
		a.light.Brightness = 0.16 + 0.51 * dusk + 0.22 * pulse + 0.26 * near
	end
	for _, u in a.dust do
		local k = u[2]
		local f = (t * (0.216 + 0.023 * k) + phase + k * 0.304) % 1
		local angle = phase + k * 2.1 + f * 4.66
		local radius = 0.32 + 1.63 * f
		u[1].CFrame = F(a.lamp.Position + V(sin(angle) * radius, 0.04 + f * 3.11, cos(angle) * radius))
			* A(k, f * 3.2, angle)
		u[1].Transparency = 1 - 0.90 * sin(math.pi * f)
	end
end
garden:SetAttribute("GardenActors", #list)
local quietLast = false
local timer = 0
local status
status = game:GetService("RunService").Heartbeat:Connect(function(dt)
	timer += dt
	if timer < 0.041 then
		return
	end
	if not garden:IsDescendantOf(W) then
		status:Disconnect()
		return
	end
	local cam = W.CurrentCamera
	if not cam then
		return
	end
	local quiet = player:GetAttribute("CCReducedMotion") == true or W:GetAttribute("CCReducedMotion") == true
	if quiet ~= quietLast then
		garden:SetAttribute("AtRest11", quiet)
		quietLast = quiet
		if quiet then
			for _, a in list do
				if a.dust then
					for _, u in a.dust do
						u[1].Transparency = 1
					end
				elseif a.blink then
					a.shut = false
					for _, p in a.blink do
						p.Transparency = 0
					end
				end
			end
		end
	end
	if quiet then
		timer = 0
		return
	end
	local eye = cam.CFrame.Position
	local r = (eye - V(241, 10, 25)).Magnitude
	if r > 140 then
		timer = 0
		return
	end
	if r > 62 and timer < 0.11 then
		return
	end
	local tick = math.min(0.2, timer)
	timer = 0
	local char = player.Character
	local v = char and char:FindFirstChild("HumanoidRootPart")
	local visitor = if v then v.Position else eye
	local wall = W:GetServerTimeNow()
	local t = wall - (W:GetAttribute("CC07WorldEpoch") or 0)
	local dusk = ease((math.abs(Lighting.ClockTime - 12) - 3.7) / 3.8)
	for _, a in list do
		if a.kind == "Moonbloom" then
			flower(a, t, visitor, dusk)
		elseif a.kind == "Crozier" then
			a.actor:PivotTo(a.base * A(0.078 * sin(1.62 * t + a.phase), 0, 0.043 * cos(1.91 * t + a.phase)))
			a.bead.Transparency = 0.14 + 0.12 * sin(2.81 * t + a.phase)
		else
			watch(a, t, visitor, tick)
		end
	end
end)
