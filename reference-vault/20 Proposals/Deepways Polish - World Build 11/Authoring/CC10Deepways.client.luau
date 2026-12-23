-- Deepways 11. Local highlights only, no changes to decks or physical channels.
local W, R = workspace, game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
local root = W:WaitForChild("CC10 Deepways", 30)
local group = root and root:WaitForChild("depth", 30)
if not group then
	return
end
local V, C, H = Vector3.new, CFrame.new, Color3.fromHex
local tau, abs, sin, clamp = 2 * math.pi, math.abs, math.sin, math.clamp
local details = Instance.new("Folder")
details.Name = "CC11 Water and fire"
details.Parent = W
local function ribbon(parent, tag, size, tint)
	local p = Instance.new("Part")
	p.Name = tag
	p.Size = size
	p.Color = H(tint)
	p.Material = Enum.Material.Neon
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Transparency = 1
	p.Parent = parent
	return p
end
local acts, hot, cinders, emission, basalt = {}, {}, {}, {}, {}
local function register(p)
	if
		p:IsA("ParticleEmitter")
		and p.Parent
		and (p.Parent.Name == "Magma vein" or p.Parent.Name == "Glass cascade")
	then
		p.Enabled = false
		emission[p] = true
		return
	end
	if not p:IsA("BasePart") or p.CanCollide then
		return
	end
	-- The Scoria palette comparison is local tint only; authored channels and rock stay intact.
	if p.Name == "Scoria raft" then
		p.Color = H("875843")
	elseif p.Name == "Scoria lip" then
		p.Color = H("784B3E")
	elseif p.Name == "Current" then
		p.Color = if p.Color.G > 0.55 then H("CC8239") else H("B25829")
	end
	local bulb = p:FindFirstChildOfClass("PointLight")
	local seed = p:GetAttribute("Seed")
	if seed and (p.Name == "Current" or p.Name == "Luminous inclusion") then
		acts[p] = {
			f = p.CFrame,
			phase = seed,
			flow = p.Name == "Current",
			bulb = bulb,
			power = bulb and bulb.Brightness,
			base = p.Transparency,
		}
	elseif p.Name == "Magma vein" or p.Name == "Lava fan" or p.Name == "Glass cascade" then
		-- Reserve the yellow peak for liquid streaks. Darker banks and a red core stay legible at dusk.
		local face = p.Name ~= "Magma vein"
		local main = p.Color.G > 0.4
		p.Color = if not face then H("8D4225") elseif main then H("BC5F29") else H("603122")
		if bulb then
			hot[bulb] = { phase = p.Position.X * 0.103, power = bulb.Brightness }
		end
		local phase = (p.Position.X * 0.092 + p.Position.Z * 0.171) % 1
		if face then
			local streak = ribbon(
				details,
				"Molten thread",
				V(0.6 + 0.93 * phase, 0.075, p.Size.Z * (0.13 + 0.21 * phase)),
				main and "DA8A47" or "A8542A"
			)
			cinders[p] = {
				p = streak,
				seed = phase,
				rest = p.CFrame * C((phase - 0.5) * p.Size.X * 0.47, p.Size.Y / 2 + 0.046, 0),
				len = p.Size.Z - streak.Size.Z,
				rate = if p.Name == "Lava fan" then 0.23 else 0.32,
			}
		else
			-- Small cooled crust islands travel with the current and vanish below the hot skin at the loop.
			local slab = ribbon(details, "Cooled raft", V(1.18 + 2.7 * phase, 0.21, 1.75 + 1.35 * phase), "724030")
			slab.Material = Enum.Material.Basalt
			basalt[p] = { p = slab, seed = phase, rest = p.CFrame * C((phase - 0.5) * 11, 0.62, 0) }
		end
	end
end
for _, p in group:GetDescendants() do
	register(p)
end
group.DescendantAdded:Connect(register)
group.DescendantRemoving:Connect(function(p)
	if cinders[p] then
		cinders[p].p:Destroy()
		cinders[p] = nil
	end
	if basalt[p] then
		basalt[p].p:Destroy()
		basalt[p] = nil
	end
	acts[p] = nil
	hot[p] = nil
	emission[p] = nil
end)
local foam, mist = {}, {}
local ex = W:WaitForChild("CC05 Expansion", 10)
local veil = ex and ex:FindFirstChild("Starlace Falls", true)
if veil then
	for _, p in veil:GetChildren() do
		if p:IsA("BasePart") and p.Name == "Scattered foam" and not p.CanCollide then
			foam[p] = { rest = p.CFrame, size = p.Size, seed = (p.Position.X * 0.27) % 1, base = p.Transparency }
			p.Reflectance = 0.065
		elseif p:IsA("BasePart") and p.Name == "Whitewater" then
			local fog = p:FindFirstChildOfClass("Smoke")
			if fog then
				fog.Enabled = false
				mist[fog] = { phase = p.Position.X * 0.4 }
			end
		elseif p:IsA("BasePart") and (p.Name == "Cascading braid" or p.Name == "Crest roil") then
			p.Reflectance = if p.Name == "Crest roil" then 0.093 else 0.046
		end
	end
end
local lastFire, lastFall, lastDepth = nil, nil, nil
local delta = 0
local nextStep = 0.06
R.Heartbeat:Connect(function(dt)
	delta += dt
	if delta < nextStep then
		return
	end
	delta %= nextStep
	local cam = W.CurrentCamera
	if not cam then
		return
	end
	local eye = cam.CFrame.Position
	local reduced = W:GetAttribute("CCReducedMotion") == true or player:GetAttribute("CCReducedMotion") == true
	local glow = (eye - V(-559, 14, -614)).Magnitude
	local falls = (eye - V(2, 12, -194)).Magnitude
	local lava = not reduced and glow < 238
	local foamNear = not reduced and falls < 244
	local cavern = not reduced and eye.Y < 106 and eye.Z < -318 and eye.Z > -854
	local t = W:GetServerTimeNow()
	nextStep = if lava or foamNear then 1 / 25 elseif cavern then 1 / 15 else 0.16
	if lava ~= lastFire then
		for e in emission do
			e.Enabled = lava
		end
		if not lava then
			for _, a in cinders do
				a.p.Transparency = 1
			end
			for _, a in basalt do
				a.p.Transparency = 1
			end
			for b, a in hot do
				b.Brightness = a.power
			end
		end
		lastFire = lava
		details:SetAttribute("Lava", lava)
	end
	if lava then
		local w = clamp((238 - glow) / 54, 0, 1)
		for _, a in cinders do
			local u = (t * a.rate + a.seed) % 1
			a.p.CFrame = a.rest * C(0.18 * sin(6 * u + a.seed), 0, (0.5 - u) * a.len)
			a.p.Transparency = 1 - 0.8 * w * math.min(1, 6 * u, 6 * (1 - u))
		end
		for _, a in basalt do
			local u = (t * (0.126 + 0.03 * a.seed) + a.seed) % 1
			a.p.CFrame = a.rest
				* C(0.24 * sin(t * 0.8 + a.seed), 0.045 * sin(t + a.seed), 3.9 - 7.8 * u)
				* CFrame.Angles(0, 0.22 * sin(u * tau + a.seed * 7), 0)
			a.p.Transparency = 1 - 0.90 * w * math.min(1, u * 6, (1 - u) * 6)
		end
		for b, a in hot do
			b.Brightness = a.power * (1 + w * (0.085 * sin(t * 2.1 + a.phase) + 0.045 * sin(t * 3.17 - a.phase)))
		end
	end
	if foamNear ~= lastFall then
		if not foamNear then
			for p, a in foam do
				p.CFrame = a.rest
				p.Size = a.size
				p.Transparency = a.base
			end
		end
		for fog in mist do
			fog.Enabled = foamNear
		end
		details:SetAttribute("Falls", foamNear)
		lastFall = foamNear
	end
	if foamNear then
		local w = clamp((244 - falls) / 50, 0, 1)
		for p, a in foam do
			local u = (t * 0.43 + a.seed) % 1
			p.CFrame = a.rest + V(sin(t * 1.2 + a.seed * 6) * 0.32, 0.055 * sin(t * 3 + a.seed * 5), u * 2.75)
			p.Size = a.size * V(0.77 + u * 0.49, 1, 0.72 + u * 0.73)
			p.Transparency = 1 - w * 0.74 * sin(math.pi * u) ^ 0.74
		end
		for fog, a in mist do
			fog.Opacity = w * (0.162 + 0.035 * sin(t * 1.37 + a.phase))
			fog.RiseVelocity = 2.74 + 0.39 * sin(t * 0.85 - a.phase)
		end
	end
	if not cavern and lastDepth == false then
		return
	end
	for p, q in acts do
		local distance = (q.f.Position - eye).Magnitude
		if cavern and distance < 175 then
			local w = clamp((175 - distance) / 35, 0, 1)
			if q.flow then
				local u = (t * 0.225 + q.phase) % 1
				p.CFrame = q.f * C(w * 0.35 * sin(t + q.phase), w * 0.075 * sin(t * 1.33 + q.phase), w * (4 - 8 * u))
				p.Transparency = 1 - 0.87 * w * math.min(1, u * 6, (1 - u) * 6)
			else
				local k = sin(t * 1.32 + q.phase)
				p.Transparency = q.base + w * (0.035 + 0.132 * k)
				if q.bulb then
					q.bulb.Brightness = q.power * (1 - 0.20 * w * k)
				end
			end
			q.active = true
		elseif q.active then
			p.CFrame = q.f
			p.Transparency = q.base
			if q.bulb then
				q.bulb.Brightness = q.power
			end
			q.active = false
		end
	end
	lastDepth = cavern
end)
