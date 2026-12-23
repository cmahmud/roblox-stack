-- Wildlight 07 | Reedglass. Build resting poses in edit mode; movement is purely local.
return function(parent)
	local V, C, R, H = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex
	local TAU, w = 2 * math.pi, -4
	local function model(parent, name)
		local m = Instance.new("Model")
		m.Name = name
		m.Parent = parent
		return m
	end
	local scene = model(parent, "CC07Reedglass")
	scene.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local stats = { fish = 0, terrapins = 0, parts = 0, checked = 0, skipped = 0, minDepth = math.huge }
	-- Build against already-authored Terrain, not the previous pass's art/props.
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Include
	ray.FilterDescendantsInstances = { workspace.Terrain }
	local function wet(x, z)
		local from = V(x, 25, z)
		local down = V(0, -125, 0)
		ray.IgnoreWater = false
		local top = workspace:Raycast(from, down, ray)
		if not top or top.Material ~= Enum.Material.Water or math.abs(top.Position.Y - w) > 0.8 then
			return false
		end
		ray.IgnoreWater = true
		local bed = workspace:Raycast(from, down, ray)
		if not bed or bed.Material == Enum.Material.Water then
			return false
		end
		local depth = w - bed.Position.Y
		stats.minDepth = math.min(stats.minDepth, depth)
		stats.checked += 1
		return depth >= 4.8
	end
	local function lane(name, center, rx, rz, phase, period, dip, s)
		for n = 0, 31 do
			local a = TAU * n / 32
			local x, z = center.X + rx * math.cos(a), center.Z + rz * math.sin(a)
			if (x > 25 and x < 50 and z < 141) or not wet(x, z) then
				stats.skipped += 1
				return
			end
		end
		local actor = model(scene, name)
		actor:SetAttribute("Track", center)
		actor:SetAttribute("Radii", V(rx, 0, rz))
		actor:SetAttribute("Phase", phase)
		actor:SetAttribute("Lap", period)
		actor:SetAttribute("Dip", dip)
		actor:SetAttribute("LengthScale", s)
		local start = center + V(rx * math.cos(phase), -dip, rz * math.sin(phase))
		local v = V(-rx * math.sin(phase), 0, rz * math.cos(phase)) / period
		local base = CFrame.lookAt(start, start + v)
		actor.WorldPivot = base
		local function piece(n, offset, size, color, rot, shape, holder)
			local p = Instance.new("Part")
			p.Name = n
			p.Anchored = true
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
			p.CastShadow = false
			p.TopSurface = Enum.SurfaceType.Smooth
			p.BottomSurface = Enum.SurfaceType.Smooth
			p.Material = Enum.Material.SmoothPlastic
			p.Color = H(color)
			if shape then
				p.Shape = Enum.PartType[shape]
			end
			p.Size = size * s
			p.CFrame = base * C(offset * s) * (rot or CFrame.identity)
			-- Model.WorldPivot alone is not a reliable pivot frame after replication.
			-- Bind each body, tail hinge and paddle to an existing visual Part instead.
			local owner = holder or actor
			if not owner.PrimaryPart then
				p.PivotOffset = p.CFrame:ToObjectSpace(owner.WorldPivot)
				p.Parent = owner
				owner.PrimaryPart = p
			else
				p.Parent = owner
			end
			stats.parts += 1
			return p
		end
		return actor, piece, base
	end
	-- A staggered shoal, not a stack of identical fish: lag, radial offset, size and depth.
	local stagger = {
		{ 0, 0, 1.15, 0.74 },
		{ 0.30, 1.55, 0.86, 1.12 },
		{ 0.38, -1.48, 0.9, 0.85 },
		{ 0.61, 0.22, 1.01, 0.95 },
		{ 0.85, 1.53, 0.8, 1.34 },
		{ 0.94, -1.22, 0.89, 1.04 },
	}
	local function shoal(warm, center, rx, rz, lap, count)
		local phase = warm and (-math.pi / 2 - TAU * 3.4 / lap) or 0.45
		for i = 1, count do
			local spread = stagger[i]
			local a, b, s, d = table.unpack(spread)
			if not warm then
				s *= 0.88
			end
			local name = (warm and "Saffron " or "Kingfisher ") .. i
			local fish, part, base = lane(name, center, rx + b, rz + b, phase - a * math.sign(lap), lap, d, s)
			if not fish then
				continue
			end
			local coat = warm and (i % 2 == 0 and "FEA435" or "FF782E") or (i % 2 == 0 and "45BFB9" or "6296DD")
			local tip = warm and "C93932" or "33448C"
			local stripe = warm and "FFE992" or "A6FDE2"
			part("Body", V(0, 0, 0), V(0.90, 0.91, 2.44), coat, nil, "Ball")
			part("Sunbar", V(0, 0.399, -0.1), V(0.34, 0.12, 1.14), stripe, nil, "Ball")
			part("Sail", V(0, 0.394, 0.36), V(0.13, 0.43, 0.58), tip, R(0.59, 0, 0))
			part("Caudal root", V(0, 0, 1), V(0.37, 0.37, 0.62), coat)
			local tail = model(fish, "Fan")
			tail.WorldPivot = base * C(0, 0, 1.15 * s)
			for _, k in ipairs({ -1, 1 }) do
				part("Eye", V(0.296 * k, 0.102, -0.765), V(0.15, 0.16, 0.18), "211F31", nil, "Ball")
				part("Fork", V(0, 0.181 * k, 1.49), V(0.147, 0.278, 0.81), tip, R(-0.47 * k, 0, 0), nil, tail)
			end
			if warm and i == 1 then
				fish:SetAttribute("Breach", 3.4)
			end
			stats.fish += 1
		end
	end
	shoal(true, V(46, w, 151), 17, 7.65, 16, 6)
	shoal(false, V(49, w, 172), 20, 7.06, -19, 5)
	-- The tiny fern-bearing terrapin circles the shallows alongside the east stair.
	local turtle, part, base = lane("Fernback", V(62, w, 134), 7.1, 4.5, -2.5, 31, 0.09, 1)
	if turtle then
		turtle:SetAttribute("Terrapin", true)
		part("Amber edging", V(0, 0.12, 0), V(2.95, 0.44, 3.48), "D9A445", nil, "Ball")
		part("Jade shell", V(0, 0.36, 0), V(2.8, 1.32, 3.28), "266956", nil, "Ball")
		part("Crown plate", V(0, 0.96, 0), V(1.14, 0.18, 1.30), "61904F", R(0, 0.1, 0))
		part("Throat", V(0, 0.18, -1.55), V(0.55, 0.50, 1.2), "79A664", R(0.18, 0, 0))
		part("Head", V(0, 0.33, -1.99), V(0.94, 0.73, 0.98), "84B959", nil, "Ball")
		part("Blunt beak", V(0, 0.25, -2.33), V(0.62, 0.25, 0.39), "EDC762")
		part("Tail", V(0, 0.08, 1.72), V(0.30, 0.24, 0.55), "86AB64")
		for _, k in ipairs({ -1, 1 }) do
			part("Shield", V(0.78 * k, 0.812, 0.02), V(0.53, 0.16, 1.28), "468659", R(0, 0, -k * 0.42))
			part(
				"Sprouting leaf",
				V(0.18 * k, 1.25, 0.09),
				V(0.27, 0.12, 0.76),
				"BBDD5C",
				R(0, -k * 0.87, 0) * R(0.66, 0, 0),
				"Ball"
			)
			part("Eye", V(0.37 * k, 0.466, -2.165), V(0.178, 0.189, 0.164), "212438", nil, "Ball")
			part("Rear foot", V(0.975 * k, -0.058, 1.25), V(0.56, 0.25, 0.98), "6A9758", R(0.04, 0.5 * k, 0), "Ball")
			local paddle = model(turtle, k == 1 and "Right" or "Left")
			paddle.WorldPivot = base * C(k * 0.99, 0.051, -0.84)
			part(
				"Flipper",
				V(1.57 * k, 0.051, -0.76),
				V(1.62, 0.25, 0.63),
				"70AC5F",
				R(0, -0.26 * k, 0),
				"Ball",
				paddle
			)
		end
		stats.terrapins = 1
	end
	if stats.checked == 0 then
		stats.minDepth = 0
	end
	for key, value in pairs(stats) do
		scene:SetAttribute(key, value)
	end
	game:GetService("CollectionService"):AddTag(scene, "CC07Reedglass")
	return stats
end
