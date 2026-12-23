local cc11Player = game:GetService("Players").LocalPlayer
-- Twilight 06 | Weather companions for StarterPlayerScripts.
-- The only scenery transforms owned here are CC06Rustle and CC06Spore.
-- Earlier crowns and lamplighters are read-only origins. All motes/clouds are client-local.
local tags = game:GetService("CollectionService")
local run = game:GetService("RunService")
local V, C, A, H = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex
local sin, cos, min, clamp = math.sin, math.cos, math.min, math.clamp
local tau = math.pi * 2
local pool = Instance.new("Folder")
pool.Name = "CC06 Wind and pollen"
pool.Parent = workspace
local function mote(name, sz, color, glow)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Material = glow and Enum.Material.Neon or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = sz
	p.Color = H(color)
	p.Parent = pool
	return p
end
-- Three broken bars, not a hovering platform. Slow parallax keeps the high ridge quiet.
local cloud = {}
local function band(x, y, z, size, speed, flip)
	local shapes = {}
	local function puff(x0, y0, z0, w, h, d, col, alpha)
		local p = mote("Stratus", V(w, h, d) * size, col, false)
		local offset = C(x0 * size * flip, y0 * size, z0 * size)
		table.insert(shapes, { p = p, offset = offset, alpha = alpha })
	end
	puff(0, 0, 0, 67, 4.4, 21, "A4A3BD", 0.57)
	puff(-8, 4.7, 2, 40, 5.1, 17, "D6C4CC", 0.49)
	puff(-37, 1.1, 1, 15, 1.85, 14, "C0B1C1", 0.62)
	puff(46, -1.6, 2, 17, 1.3, 9, "CBB6B3", 0.66)
	table.insert(cloud, { x = x, y = y, z = z, speed = speed, shapes = shapes, visible = false })
end
band(-164, 243, -123, 1.42, 1.66, 1)
band(318, 264, -112, 0.82, 1.66, -1)
band(-370, 194, 56, 0.96, 2.73, -1)
band(62, 214, 95, 1.11, 2.73, 1)
band(-122, 230, 218, 1.22, 2.13, -1)
band(343, 209, 284, 0.72, 2.13, 1)
band(119, 227, 378, 1.04, 2.52, 1)
band(-298, 262, 415, 1.51, 1.39, -1)
local function wind(now, eye)
	for _, b in ipairs(cloud) do
		local x = (b.x + (now % (1480 / b.speed)) * b.speed + 740) % 1480 - 740
		local pos = V(x, b.y, b.z + 9 * sin((now % 190) / 190 * tau + b.y))
		local alpha = clamp(min((740 - math.abs(x)) / 72, (676 - (eye - pos).Magnitude) / 156), 0, 1)
		if alpha > 0 then
			local cf = C(pos) * A(0, 0.13, 0)
			for _, s in ipairs(b.shapes) do
				s.p.CFrame = cf * s.offset
				s.p.Transparency = 1 - (1 - s.alpha) * alpha
			end
			b.visible = true
		elseif b.visible then
			for _, s in ipairs(b.shapes) do
				s.p.Transparency = 1
			end
			b.visible = false
		end
	end
end
local records, connections = {}, {}
local legacyOrigins =
	{ CC05Sway = { ["Sunward crown"] = true, ["Sunlit leaves"] = true }, CC05Glow = { Lamplighter = true } }
local function add(p, tag)
	if not p:IsA("BasePart") or not p.Anchored or p.CanCollide then
		return
	end
	if legacyOrigins[tag] and not legacyOrigins[tag][p.Name] then
		return
	end
	local pivot = p:GetAttribute("BoughPivot") or p.Position
	local giant = p.Name == "Sunlit leaves"
	local kind = if tag == "CC06Rustle"
		then "wind"
		elseif tag == "CC06Spore" or tag == "CC05Glow" then "spore"
		else "leaf"
	local phase = (pivot.X * 0.055 + pivot.Z * 0.092 + pivot.Y * 0.013) % 1
	local base = p:GetAttribute("LitterFloor")
	local fall = if type(base) == "number" then clamp(p.Position.Y - base - 0.25, 4, 53) else p.Size.X * 2.93
	local origin = p.Position
	if giant then
		origin -= V(0, 13, 0)
		fall = clamp(origin.Y - 15, 30, 157)
	end
	local color
	if kind == "leaf" then
		local warm = p.Color.R > p.Color.G
		color = if warm then H("D3853B") elseif p:GetAttribute("Needles") then H("7CA96B") else H("A0B355")
	else
		color = if p.Color.B > p.Color.R then H("9CFFE2") else H("FFD672")
	end
	records[p] = {
		p = p,
		tag = tag,
		kind = kind,
		rest = p.CFrame,
		pivot = pivot,
		offset = p.CFrame - pivot,
		phase = phase,
		alpha = p.Transparency,
		fall = fall,
		color = color,
		origin = origin,
		giant = giant,
		range = if kind == "wind" then 160 elseif kind == "leaf" then 102 else 93,
	}
end
local function reset(s)
	if s.tag == "CC06Rustle" then
		s.p.CFrame = s.rest
	elseif s.tag == "CC06Spore" then
		s.p.Transparency = s.alpha
	end
end
for _, tag in ipairs({ "CC06Leaf", "CC06Spore", "CC06Rustle", "CC05Sway", "CC05Glow" }) do
	table.insert(
		connections,
		tags:GetInstanceAddedSignal(tag):Connect(function(p)
			add(p, tag)
		end)
	)
	table.insert(
		connections,
		tags:GetInstanceRemovedSignal(tag):Connect(function(p)
			local s = records[p]
			if s and s.tag == tag then
				if p.Parent then
					reset(s)
				end
				records[p] = nil
			end
		end)
	)
	for _, p in ipairs(tags:GetTagged(tag)) do
		add(p, tag)
	end
end
local leaves, glints = {}, {}
for i = 1, 20 do
	leaves[i] = mote("Falling leaf", V(0.27, 0.065, 0.51) * (0.82 + i % 4 * 0.09), "B6BB53", false)
end
for i = 1, 18 do
	local s = 0.115 + i % 4 * 0.039
	glints[i] = mote("Lifting spore", V(s, s, s), "FFDA7D", true)
	glints[i].Shape = Enum.PartType.Ball
end
local near = { wind = {}, spore = {}, leaf = {} }
local function distance(s, eye)
	if s.giant then
		return (s.origin - V(0, clamp(s.origin.Y - eye.Y, 0, s.fall), 0) - eye).Magnitude
	end
	return (s.pivot - eye).Magnitude
end
-- Visibility follows the camera smoothly. The slow broadphase only chooses candidates.
local function weight(s, eye)
	return clamp((s.range - distance(s, eye)) / 21, 0, 1)
end
local function selectNear(eye)
	for _, group in pairs(near) do
		table.clear(group)
	end
	for p, s in pairs(records) do
		local d = distance(s, eye)
		if d <= s.range + 9 and p:IsDescendantOf(workspace) and p.Anchored and not p.CanCollide then
			s.distance = d
			s.wanted = false
			table.insert(near[s.kind], s)
			s.active = true
		elseif s.active then
			if p.Parent then
				reset(s)
			end
			s.active = false
			s.wanted = false
		end
	end
	-- Hysteresis: a visitor moving past two neighbouring trunks shouldn't
	-- reshuffle the whole leaf pool. Retain stable phases tied to each emitter.
	local function before(a, b)
		local scoreA = a.distance - (if a.slot then 8 else 0)
		local scoreB = b.distance - (if b.slot then 8 else 0)
		return if scoreA == scoreB then a.phase < b.phase else scoreA < scoreB
	end
	table.sort(near.leaf, before)
	table.sort(near.spore, before)
	for k = 1, min(10, #near.leaf) do
		near.leaf[k].wanted = true
	end
	for k = 1, min(6, #near.spore) do
		near.spore[k].wanted = true
	end
end
-- Hold a fixed set of physical slots. A different source may take a slot
-- only after its previous occupant has gone dark, never at full opacity.
local leafSlots, sporeSlots = {}, {}
local function handoff(slots, candidates, count, dt)
	local change = min(dt, 0.08) / 0.26
	for i = 1, count do
		local s = slots[i]
		if s then
			s.fade = if s.wanted then min(1, s.fade + change) else math.max(0, s.fade - change)
			if records[s.p] ~= s or s.fade <= 0 or not s.active then
				s.slot = nil
				slots[i] = nil
			end
		end
	end
	for k = 1, min(count, #candidates) do
		local s = candidates[k]
		if s.wanted and records[s.p] == s and not s.slot then
			for i = 1, count do
				if not slots[i] then
					slots[i], s.slot, s.fade = s, i, 0
					break
				end
			end
		end
	end
end
local function flutter(now, eye)
	for _, s in ipairs(near.wind) do
		if records[s.p] ~= s then
			continue
		end
		local pulse = sin(tau * ((now % 7.8) / 7.8 + s.phase))
		local gust = cos(tau * ((now % 14) / 14) + 0.013 * s.pivot.Z)
		local wobble = (0.025 * pulse + 0.013 * gust) * weight(s, eye)
		s.p.CFrame = C(s.pivot) * A(wobble * 0.42, 0, wobble) * s.offset
	end
	for k = 1, 10 do
		local s = leafSlots[k]
		local opacity = if s then s.fade * weight(s, eye) else 0
		for i = 1, 2 do
			local p = leaves[(k - 1) * 2 + i]
			if not s or opacity <= 0 then
				if p.Transparency < 1 then
					p.Transparency = 1
				end
				continue
			end
			local period = (if s.giant then s.fall * 0.185 else 5.75) + 2.8 * s.phase + i * 0.47
			local u = ((now % period) / period + s.phase + 0.49 * i) % 1
			local a = tau * (u + s.phase)
			local spread = (if i == 1 then 1 else -1) * (if s.giant then 2.7 else 1)
			local drift = V(
				4.55 * u + 1.64 * sin(a * 1.4) + 2.14 * spread,
				-s.fall * (0.57 * u + 0.43 * u * u) + 0.54 * sin(2 * a),
				spread * 2.83 + 0.93 * cos(2 * a)
			)
			p.Color = s.color
			p.CFrame = C(s.origin + drift) * A(0.41 * sin(3 * a), a * 1.77, 0.8 * cos(2 * a))
			p.Transparency = 1 - 0.94 * min(1, 9 * u, 10 * (1 - u)) * opacity
		end
	end
end
local function glow(now, eye)
	for _, s in ipairs(near.spore) do
		if records[s.p] == s and s.tag == "CC06Spore" then
			local breath = sin(tau * ((now % 5.25) / 5.25 + s.phase))
			s.p.Transparency = s.alpha + (0.08 + 0.16 * breath) * weight(s, eye)
		end
	end
	for k = 1, 6 do
		local s = sporeSlots[k]
		local opacity = if s then s.fade * weight(s, eye) else 0
		local breath = if s then sin(tau * ((now % 5.25) / 5.25 + s.phase)) else 0
		for i = 1, 3 do
			local p = glints[(k - 1) * 3 + i]
			if not s or opacity <= 0 then
				if p.Transparency < 1 then
					p.Transparency = 1
				end
				continue
			end
			local period = 3.95 + 0.52 * i + s.phase
			local u = ((now % period) / period + s.phase + 0.34 * i) % 1
			local a = tau * (s.phase + 0.33 * i + 0.24 * u)
			local r = if s.tag == "CC06Spore" then s.p.Size.Y * 0.57 + 0.12 * i else 1.22
			local drift = V(r * cos(a) + u * 1.82, -0.73 + u * 5.6 + 0.24 * sin(3 * a), r * sin(a) + 0.49 * sin(4 * a))
			p.CFrame = C(s.rest.Position + drift)
			p.Color = s.color
			p.Transparency = 1 - min(1, 6 * u, 5 * (1 - u)) * opacity * (0.79 + 0.17 * breath)
		end
	end
end
local lastFrame = 0
local elapsed, nextFrame, nextField, nextWind = 0, 0, 0, 0
local quiet = false
table.insert(
	connections,
	run.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed + 1e-6 < nextFrame then
			return
		end
		local cam = workspace.CurrentCamera
		if not cam or (workspace:GetAttribute("CCReducedMotion") == true or (cc11Player and cc11Player:GetAttribute("CCReducedMotion") == true)) then
			if not quiet then
				for _, s in pairs(records) do
					if s.active then
						reset(s)
					end
				end
				for _, p in ipairs(pool:GetChildren()) do
					p.Transparency = 1
				end
				quiet = true
			end
			nextFrame = elapsed + 0.2
			return
		end
		if quiet then
			nextField, nextWind, quiet = 0, 0, false
		end
		local eye = cam.CFrame.Position
		local now = workspace:GetServerTimeNow()
		if elapsed >= nextField then
			selectNear(eye)
			nextField = elapsed + 0.37
		end
		if elapsed >= nextWind then
			wind(now, eye)
			nextWind = elapsed + 0.12
		end
		local nearby = #near.wind + #near.spore + #near.leaf > 0
		nextFrame = nextFrame + 1 / 30
		if nextFrame <= elapsed + 1e-6 then
			nextFrame = elapsed + 1 / 30
		end
		local frameTime = elapsed - lastFrame
		lastFrame = elapsed
		handoff(leafSlots, near.leaf, 10, frameTime)
		handoff(sporeSlots, near.spore, 6, frameTime)
		flutter(now, eye)
		glow(now, eye)
		if not nearby then
			nextFrame = elapsed + 0.09
		end
	end)
)
script.Destroying:Connect(function()
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	for p, s in pairs(records) do
		if p.Parent then
			reset(s)
		end
	end
	pool:Destroy()
end)
