-- Local display only. Clock-driven absolute transforms avoid accumulated drift.
local rig = workspace:WaitForChild("CCWorld04Mill", 45)
if not rig or not workspace:GetAttribute("CCWorldBuild") or workspace:GetAttribute("CCWorldBuild") < 4 then
	return
end
local player = game:GetService("Players").LocalPlayer
local rotor = rig:WaitForChild("Rotor")
local falls = rig:WaitForChild("NorthFalls")
local C, V, A = CFrame.new, Vector3.new, CFrame.Angles
local hub = rig:GetAttribute("Spindle")
local rate = rig:GetAttribute("SecondsPerTurn")
local streams = {}
for _, p in ipairs(falls:GetChildren()) do
	if p.Name == "Streak" or p.Name == "Spray" or p.Name == "Ripple" then
		streams[#streams + 1] = { p, p.CFrame, p:GetAttribute("Index"), p:GetAttribute("Loop") }
	end
end
local clock = 0
local nextUpdate = 0
local step
step = game:GetService("RunService").Heartbeat:Connect(function(dt)
	if not rig.Parent or not script.Parent then
		step:Disconnect()
		return
	end
	clock += dt
	if clock < nextUpdate then
		return
	end
	local camera = workspace.CurrentCamera
	if
		not camera
		or workspace:GetAttribute("CCReducedMotion") == true
		or player:GetAttribute("CCReducedMotion") == true
	then
		nextUpdate = clock + 0.4
		return
	end
	local eye = camera.CFrame.Position
	local wd = (eye - hub).Magnitude
	local fd = (eye - V(0, 18, -74)).Magnitude
	local d = math.min(wd, fd)
	nextUpdate = clock + (d < 85 and 1 / 30 or d < 165 and 1 / 15 or d < 280 and 1 / 9 or 0.4)
	if d > 280 then
		return
	end
	local now = workspace:GetServerTimeNow()
	-- This is an undershot wheel. At bottom the float travels downstream (+Z).
	if wd < 280 then
		rotor:PivotTo(C(hub) * A(-math.pi * 2 * ((now % rate) / rate), 0, 0))
	end
	for _, s in ipairs(streams) do
		local p, rest, i, period = s[1], s[2], s[3], s[4]
		local u = (now / period + i * 0.617) % 1
		if p.Name == "Streak" and fd < 280 then
			local t = 0.13 + 0.838 * u
			p.CFrame = C(rest.X, 38 - 38 * t * t, -79 + 7 * t + 1.05 + (0.035 * (i % 3)))
				* A(-math.atan2(7, 76 * t), 0, 0)
			p.Transparency = 0.43 + 0.54 * math.abs(2 * u - 1) ^ 5
		elseif p.Name == "Spray" and fd < 156 then
			p.CFrame = rest + V(0.55 * math.sin(i) * u, (4.25 + i % 5) * u * (1 - u), u * (1.1 + 0.29 * (i % 4)))
			p.Transparency = 1 - 0.77 * math.sin(math.pi * u) * math.clamp((156 - fd) / 28, 0, 1)
		elseif p.Name == "Ripple" and wd < 95 then
			p.CFrame = rest + V(0.12 * math.sin(i + u * 2.6), 0, 1.66 * u)
			p.Transparency = 0.98 - 0.55 * math.sin(u * math.pi)
		end
	end
end)
