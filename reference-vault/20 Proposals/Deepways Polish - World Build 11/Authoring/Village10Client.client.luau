-- Locally animate scenery only. The server owns traversable geometry and interactions.
local Run = game:GetService("RunService")
local light = game:GetService("Lighting")
local area = workspace:WaitForChild("CC10 Deepways"):WaitForChild("village")
local A, F = CFrame.Angles, CFrame.new
local pi = math.pi
local function note(p, rate, vol)
	local v = Instance.new("Sound")
	v.Name = "Toll"
	v.SoundId = "rbxasset://sounds/volume_slider.ogg"
	v.PlaybackSpeed = rate
	v.Volume = vol
	v.RollOffMinDistance = 17
	v.RollOffMaxDistance = 107
	local e = Instance.new("EchoSoundEffect")
	e.Delay = 0.39
	e.Feedback = 0.22
	e.WetLevel = -11
	e.Parent = v
	v.Parent = p
	v:Play()
	game:GetService("Debris"):AddItem(v, 8)
end
local books, bell, rotation, velocity, lastClock, lastPower, timer, splashAt = 0, 0, 0, 0, -1, nil, 0, 0
local hands, spray = {}, {}
local function observe(p)
	if p.Name == "Foam" and p:GetAttribute("Spray") then
		spray[p] = p:GetAttribute("Spray")
	end
	if (p.Name == "Hours" or p.Name == "Minutes") and p:GetAttribute("Center") then
		hands[p] = p:GetAttribute("Center")
		lastClock = -1
	end
end
area.DescendantAdded:Connect(observe)
area.DescendantRemoving:Connect(function(p)
	spray[p] = nil
	hands[p] = nil
end)
for _, p in area:GetDescendants() do
	observe(p)
end
local previous
Run.Heartbeat:Connect(function(dt)
	timer += dt
	if timer < 1 / 24 then
		return
	end
	dt = math.min(timer, 0.18)
	timer = 0
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local eye = cam.CFrame.Position
	local now = workspace:GetServerTimeNow()
	local viewer = game:GetService("Players").LocalPlayer
	local reduced = workspace:GetAttribute("CCReducedMotion") == true
		or (viewer and viewer:GetAttribute("CCReducedMotion") == true)
	local reg = area:FindFirstChild("Vesper Registry")
	if reg and reg:FindFirstChild("Cord") and (eye - reg.Cord.Position).Magnitude < 370 then
		local clock = light.ClockTime
		if math.abs(clock - lastClock) > 0.003 then
			lastClock = clock
			for hand, cf in hands do
				local angle = clock * 2 * pi / (hand.Name == "Hours" and 12 or 1)
				hand:PivotTo(cf * A(0, 0, -angle))
			end
		end
		local first = reg:GetAttribute("BooksAt") or 0
		if first > books then
			books = first
			if now - first < 2 then
				note(reg.Sundial, 0.87, 0.17)
			end
		end
		local tickAt = reg:GetAttribute("BellAt") or 0
		if tickAt > bell then
			bell = tickAt
			if now - bell < 2 then
				note(reg.Bell.Lip, 0.56, 0.49)
				note(reg.Bell.Lip, 0.84, 0.19)
				task.delay(0.47, function()
					if reg.Parent and reg:FindFirstChild("Bell") then
						note(reg.Bell.Lip, 0.71, 0.34)
					end
				end)
			end
		end
		if tickAt > 0 and reg:FindFirstChild("Bell") and reg.Bell.PrimaryPart then
			local t = math.max(0, now - tickAt)
			if t < 4.3 or not reg.Bell:GetAttribute("Settled") then
				local a = t >= 4.3 and 0 or math.sin(t * 7.44) * math.exp(-t * 0.94) * (reduced and 0.18 or 0.63)
				reg.Bell:PivotTo(reg.Bell:GetAttribute("Rest") * A(a, 0, 0))
				reg.Bell:SetAttribute("Settled", t >= 4.3)
			end
		end
	end
	local mill = area:FindFirstChild("Tide Mill")
	if previous ~= mill then
		previous = mill
		lastPower = nil
	end
	if not (mill and mill:FindFirstChild("Switch") and mill:FindFirstChild("Wheel") and mill.Wheel.PrimaryPart) then
		return
	end
	if (eye - mill.Switch.Position).Magnitude > 315 then
		return
	end
	local on = mill:GetAttribute("Running")
	if lastPower ~= on then
		local h = mill["Sluice handle"]
		if lastPower ~= nil then
			note(h, on and 1.02 or 0.73, 0.19)
		end
		lastPower = on
		game:GetService("TweenService")
			:Create(
				h,
				TweenInfo.new(0.42),
				{ CFrame = h:GetAttribute("Center") * A(0, 0, on and 0.62 or -0.62) * h.PivotOffset:Inverse() }
			)
			:Play()
		mill.Feed.Transparency = on and 0.41 or 1
		mill.Splash.Transparency = on and 0 or 1
		mill.Splash.Spindrift.Enabled = on
		for q in spray do
			q.Transparency = on and 0 or 1
		end
	end
	velocity += ((on and 0.42 or 0) - velocity) * math.min(1, dt * 2.81)
	if velocity > 0.002 then
		rotation = (rotation + velocity * dt * (reduced and 0.28 or 1)) % (pi * 2)
		mill.Wheel:PivotTo(mill.Wheel:GetAttribute("Rest") * A(0, 0, rotation))
		mill.Runner.CFrame = mill.Runner:GetAttribute("Rest") * A(-rotation * 1.88, 0, 0)
		local stripe = mill["Millstone inlay"]
		stripe.CFrame = mill:GetAttribute("Floor") * stripe:GetAttribute("Ring") * A(0, -rotation * 1.88, 0)
	end
	if on then
		if now > splashAt then
			splashAt = now + 4.85
			mill.Splash.Rill:Play()
		end
		for q, cf in spray do
			local t = now * (reduced and 1.26 or 5.91)
			q.CFrame = cf * F(0, ((cf.Y - t) % 10.83) + 2.28 - (cf.Y - mill.Switch.Position.Y), 0)
		end
	end
end)
