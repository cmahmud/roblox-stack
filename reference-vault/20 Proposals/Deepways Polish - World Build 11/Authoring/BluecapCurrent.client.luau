local cc11Player = game:GetService("Players").LocalPlayer
-- Cosmetic streaks only. Fade before a loop wraps or the current leaves view.
local tags = game:GetService("CollectionService")
local Run = game:GetService("RunService")
local origin = {}
local quiet = nil
local function track(p)
	if p:IsA("BasePart") and p.Anchored and not p.CanCollide then
		quiet = nil
		origin[p] = { rest = p.CFrame, phase = p:GetAttribute("Phase") or 0.57, alpha = p.Transparency }
	end
end
local function reset(p, s)
	if p.Parent and p.Anchored and not p.CanCollide then
		p.CFrame = s.rest
		p.Transparency = s.alpha
	end
end
for _, p in tags:GetTagged("CC06Brook") do
	track(p)
end
local added = tags:GetInstanceAddedSignal("CC06Brook"):Connect(track)
local removed = tags:GetInstanceRemovedSignal("CC06Brook"):Connect(function(p)
	if origin[p] then
		reset(p, origin[p])
		origin[p] = nil
	end
end)
local age, interval = 0, 1 / 30
local step = Run.Heartbeat:Connect(function(dt)
	age += dt
	if age + 1e-6 < interval then
		return
	end
	-- Retain fractional frames. Never burst after a hitch.
	age = math.max(0, age - interval) % interval
	local eye = workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position
	local weight = if eye then math.clamp((160 - (eye - Vector3.new(218, 2, 54)).Magnitude) / 26, 0, 1) else 0
	local mode = if (workspace:GetAttribute("CCReducedMotion") == true or (cc11Player and cc11Player:GetAttribute("CCReducedMotion") == true))
		then "still"
		elseif weight <= 0 then "far"
		else "moving"
	if quiet == mode and mode ~= "moving" then
		return
	end
	quiet = mode
	local now = workspace:GetServerTimeNow()
	for p, s in pairs(origin) do
		if not p.Anchored or p.CanCollide or not p:IsDescendantOf(workspace) then
			continue
		end
		local r = s.rest
		if mode == "still" then
			p.CFrame = r
			p.Transparency = 0.78
		elseif mode == "far" then
			p.Transparency = 1
		else
			local u = ((now % 6.4) / 6.4 + s.phase) % 1
			p.CFrame = r + Vector3.new(0.17 * math.sin(u * 2 * math.pi), 0, 73 - 36 * u - r.Z)
			p.Transparency = 1 - 0.49 * math.sin(math.pi * u) * weight
		end
	end
end)
script.Destroying:Connect(function()
	step:Disconnect()
	added:Disconnect()
	removed:Disconnect()
	for p, s in pairs(origin) do
		reset(p, s)
	end
end)
