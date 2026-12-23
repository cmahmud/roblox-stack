-- Wildlight Valley 07 • original block-built wildlife. No externally referenced assets.
return function(parent)
	local V, F, A, H = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex
	local function make(kind, owner, name)
		local o = Instance.new(kind)
		o.Name = name
		o.Parent = owner
		return o
	end
	assert(not parent:FindFirstChild("WildwoodFauna07"), "Wildwood fauna already built")
	local wild = make("Folder", parent, "WildwoodFauna07")
	local stats = { deer = 0, owls = 0, swifts = 0, butterflies = 0, hooves = 0, parts = 0, stations = {} }
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { workspace.Terrain }
	rp.IgnoreWater = false
	local function ground(x, z)
		local hit = workspace:Raycast(V(x, 62, z), V(0, -110, 0), rp)
		assert(
			hit and hit.Material ~= Enum.Material.Water and hit.Normal.Y > 0.72,
			("No safe wildlife ground at %.2f,%.2f"):format(x, z)
		)
		return hit.Position.Y
	end
	local function actor(kind, name, origin, phase)
		local m = make("Model", wild, name)
		m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		m:SetAttribute("Species", kind)
		m:SetAttribute("Home", origin)
		m:SetAttribute("Phase", phase)
		stats.stations[name] = string.format("%.1f,%.1f,%.1f", origin.X, origin.Y, origin.Z)
		return m
	end
	local function shape(origin, s)
		return function(owner, name, color, size, offset, angle, material)
			local b = Instance.new("Part")
			b.Name = name
			b.Anchored = true
			b.CanCollide = false
			b.CanQuery = false
			b.CanTouch = false
			b.Size = size * s
			b.CFrame = origin * F(offset * s) * (angle or CFrame.identity)
			b.TopSurface = Enum.SurfaceType.Smooth
			b.BottomSurface = Enum.SurfaceType.Smooth
			b.Material = material or Enum.Material.SmoothPlastic
			b.CastShadow = b.Size.Magnitude > 1.1
			b.Color = H(color)
			b.Parent = owner
			stats.parts += 1
			return b
		end
	end
	-- A real primary part with a local pivot offset keeps hinges intact across local saves.
	local function hinge(m, cf)
		local p = assert(m:FindFirstChildWhichIsA("BasePart"))
		p.PivotOffset = p.CFrame:ToObjectSpace(cf)
		m.PrimaryPart = p
		m:SetAttribute("Rest", cf)
	end
	local cream, ink, oat = "FCE2AE", "211F2A", "D59A58"
	local function deer(name, x, z, yaw, s, age, phase, fur, shade)
		local station = F(x, ground(x, z), z) * A(0, yaw, 0)
		local m = actor("Hart", name, station, phase)
		local b = shape(station, s)
		b(m, "Saddle", fur, V(1.33, 1.29, 2.98), V(0, 2.54, 0))
		b(m, "Bib", cream, V(1.04, 0.50, 2.65), V(0, 2.03, -0.12))
		b(m, "Haunch", shade, V(1.36, 1.36, 1.02), V(0, 2.5, 1.08), A(0.10, 0, 0))
		b(m, "Chest", fur, V(1.29, 1.20, 0.82), V(0, 2.47, -1.31), A(-0.12, 0, 0))
		local tail = make("Model", m, "Flag")
		b(tail, "White tail", cream, V(0.43, 0.35, 0.85), V(0, 2.96, 1.85), A(-0.46, 0, 0))
		b(tail, "Russet", shade, V(0.39, 0.14, 0.65), V(0, 3.13, 1.79), A(-0.46, 0, 0))
		hinge(tail, station * F(V(0, 2.80, 1.48) * s))
		local head = make("Model", m, "Head")
		b(head, "Neck", fur, V(0.83, 2.17, 0.86), V(0, 3.34, -1.67), A(-0.58, 0, 0))
		b(head, "Throat", cream, V(0.62, 1.54, 0.27), V(0, 3.24, -2.08), A(-0.56, 0, 0))
		b(head, "Brow", fur, V(0.94, 0.93, 1.08), V(0, 4.19, -2.40), A(-0.22, 0, 0))
		b(head, "Bridge", shade, V(0.72, 0.56, 0.99), V(0, 3.96, -2.98), A(-0.40, 0, 0))
		b(head, "Chin", cream, V(0.67, 0.36, 0.86), V(0, 3.69, -3.00), A(-0.32, 0, 0))
		b(head, "Nose", ink, V(0.57, 0.31, 0.26), V(0, 3.77, -3.44), A(-0.32, 0, 0))
		for _, d in ipairs({ -1, 1 }) do
			b(head, "Eye", ink, V(0.085, 0.20, 0.19), V(d * 0.473, 4.21, -2.64), A(-0.17, 0, 0))
			b(head, "Catchlight", cream, V(0.05, 0.055, 0.06), V(d * 0.513, 4.26, -2.68))
			local earAngle = A(0.20, -d * 0.15, -d * 0.86)
			b(head, "Leaf ear", shade, V(0.30, 0.94, 0.33), V(d * 0.71, 4.65, -2.07), earAngle)
			b(head, "Inner ear", "E4AB86", V(0.19, 0.62, 0.085), V(d * 0.73, 4.65, -2.24), earAngle)
			if age == "stag" then
				b(head, "Beam", oat, V(0.17, 0.98, 0.19), V(d * 0.44, 4.95, -2.10), A(0.29, 0, -d * 0.43))
				b(head, "Crown", cream, V(0.15, 0.84, 0.16), V(d * 0.8, 5.62, -1.80), A(0.38, 0, -d * 0.48))
				b(head, "Tine", oat, V(0.13, 0.66, 0.16), V(d * 0.64, 5.50, -2.16), A(-0.54, 0, -d * 0.22))
				b(head, "Brow tine", cream, V(0.12, 0.47, 0.14), V(d * 0.44, 5.14, -2.26), A(-0.65, 0, -d * 0.16))
			elseif age == "fawn" then
				for k = 1, 4 do
					b(
						m,
						"Dapple",
						cream,
						V(0.055, 0.15, 0.21),
						V(d * 0.663, 2.83 - 0.23 * (k % 2), 0.35 * k - 0.98),
						A(0.12 * k, 0, 0)
					)
				end
			end
			for _, loc in ipairs({ -1, 1 }) do
				local x0, z0 = d * 0.439, 1.08 * loc + 0.065 * d
				local pos = station * V(x0 * s, 0, z0 * s)
				local h = (ground(pos.X, pos.Z) - station.Y) / s
				assert(math.abs(h) < 0.8, "Wildwood slope too steep for " .. name)
				b(
					m,
					"Upper leg",
					loc < 0 and fur or shade,
					V(0.41, 1.14, 0.52),
					V(x0, 1.68, z0 + 0.08 * loc),
					A(0.13 * loc, 0, 0)
				)
				b(m, "Stocking", oat, V(0.25, 1.19 - h, 0.27), V(x0, 0.71 + h * 0.5, z0))
				b(m, "Hoof", "362632", V(0.315, 0.25, 0.40), V(x0, h + 0.115, z0))
				stats.hooves += 1
			end
		end
		local mount = station * F(V(0, 2.56, -1.05) * s)
		hinge(head, mount)
		-- Choose a grazing angle once against the grass below the muzzle, not the hoof plane.
		local pitch = 1.54
		for _ = 1, 3 do
			local p = mount * A(-pitch, 0, 0) * (V(0, 1.21, -2.39) * s)
			local drop = (mount.Y - ground(p.X, p.Z)) / s - 0.31
			pitch = math.clamp(math.atan2(1.21, 2.39) + math.asin(math.clamp(drop / 2.679, -0.97, 0.97)), 0.85, 1.75)
		end
		m:SetAttribute("Graze", pitch)
		stats.deer += 1
	end
	deer("Bramble", -110, 254, 1.10, 1.07, "stag", 1.1, "B65B31", "783A29")
	deer("Clover", -119, 258, -0.48, 0.79, "fawn", 4.0, "CF7637", "97502D")
	deer("Sorrel", -6, 347, -0.61, 1.03, "doe", 2.3, "B96635", "854530")
	deer("Cinder", 4, 352, 1.34, 0.74, "fawn", 5.2, "DB8846", "A65630")
	deer("Rowan", 8, 346, 0.38, 1.13, "stag", 0.3, "9E4C2C", "693228")
	do
		local h = ground(-10, 326)
		local root = F(-10, h, 326)
		local snag = make("Model", wild, "Mossy snag")
		local b = shape(root, 1)
		local wood = Enum.Material.Wood
		local bark = "604235"
		b(snag, "Cedar bole", bark, V(2.56, 11.5, 2.42), V(0, 5.12, 0), nil, wood)
		b(snag, "Weathered crown", "624738", V(1.86, 9.1, 1.86), V(0.26, 14.47, 0), A(0.02, 0, -0.06), wood)
		b(snag, "Split", "815E3C", V(0.97, 2.64, 0.82), V(0.06, 19.43, 0.34), A(0.12, 0, 0.21), wood)
		b(snag, "Pale break", "BD965D", V(0.90, 0.28, 0.77), V(-0.21, 20.77, 0.50), A(0.12, 0, 0.21), wood)
		for i = 1, 4 do
			local yaw = math.pi * 0.5 * i
			b(
				snag,
				"Root",
				"573D36",
				V(0.88, 1.22, 3.13),
				V(1.46 * math.sin(yaw), 0.54, 1.46 * math.cos(yaw)),
				A(0, yaw, 0) * A(0.40, 0, 0),
				wood
			)
		end
		b(snag, "Spur", bark, V(1.09, 5.18, 0.93), V(2.24, 15.4, 0), A(0, 0, -0.74), wood)
		b(snag, "Old limb", "674333", V(6.5, 0.79, 1.21), V(3.3, 17.36, 0), nil, wood)
		b(snag, "Lichen", "67703F", V(3.60, 0.18, 1.28), V(3.9, 17.81, 0))
		b(snag, "Broken branch", "684331", V(4.46, 0.77, 1.08), V(-2.2, 12.98, 0), A(0, 0.2, -0.47), wood)
		b(snag, "Moss", "5D7643", V(2.35, 0.25, 1.23), V(-3.03, 13.86, 0.18), A(0, 0.2, -0.47))
		for j = 1, 3 do
			b(
				snag,
				"Shelf fungus",
				j == 2 and "B86833" or "DE9F4D",
				V(1.24, 0.35, 0.86),
				V((j % 2) * 0.87 - 0.36, 4.74 + j * 1.1, -1.46),
				A(0, 0.1 * j, 0.06)
			)
		end
		local top = root * F(4, 17.90, 0) * A(0, 0.24, 0)
		local owl = actor("Owl", "Lantern", top, 0.2)
		b = shape(top, 1)
		b(owl, "Breast", "725353", V(1.69, 1.8, 1.44), V(0, 1.12, 0))
		b(owl, "Bib", cream, V(1.25, 1.37, 0.35), V(0, 1.14, -0.61))
		b(owl, "Rudder", "453449", V(1.21, 0.46, 1.63), V(0, 0.88, 1.01), A(0.44, 0, 0))
		local head = make("Model", owl, "Head")
		b(head, "Mask", "59404C", V(2.03, 1.44, 1.55), V(0, 2.47, -0.07))
		b(head, "Beak", "E99834", V(0.30, 0.42, 0.45), V(0, 2.21, -1.09), A(-0.36, 0, 0))
		for _, d in ipairs({ -1, 1 }) do
			b(owl, "Talons", "D79842", V(0.45, 0.28, 0.84), V(0.47 * d, 0.14, -0.21))
			b(owl, "Mantle", "483B4A", V(0.43, 1.72, 1.36), V(0.87 * d, 1.24, 0.19), A(-0.35, 0, 0.04 * d))
			b(owl, "Flecks", "A8683B", V(0.25, 0.16, 0.08), V(0.33 * d, 1.07, -0.78), A(0, 0, 0.44 * d))
			b(head, "Tuft", "523647", V(0.41, 0.86, 0.80), V(0.85 * d, 3.16, 0.06), A(0.16, 0, -0.46 * d))
			b(head, "Ruff", cream, V(0.88, 1.05, 0.30), V(0.47 * d, 2.44, -0.82), A(0, 0, 0.11 * d))
			b(head, "Iris", "F4AF3A", V(0.58, 0.62, 0.20), V(0.48 * d, 2.50, -1))
			b(head, "Pupil", ink, V(0.35, 0.44, 0.12), V(0.45 * d, 2.5, -1.12))
			b(head, "Glint", "FFF4D6", V(0.105, 0.11, 0.06), V(0.45 * d - 0.07, 2.61, -1.19))
		end
		hinge(head, top * F(0, 1.89, 0))
		stats.owls += 1
	end
	local function wingpair(m, cf, b, swift, color, edge)
		for _, d in ipairs({ -1, 1 }) do
			local side = make("Model", m, d == -1 and "Left" or "Right")
			if swift then
				b(side, "Shoulder", color, V(1.11, 0.19, 0.68), V(d * 0.78, 0, 0), A(0, d * 0.17, 0))
				b(
					side,
					"Flight feathers",
					edge,
					V(1.24, 0.12, 0.42),
					V(d * 1.73, -0.05, 0.12),
					A(0, -d * 0.42, -d * 0.09)
				)
				b(side, "White bar", cream, V(0.16, 0.135, 0.43), V(d * 1.59, -0.04, 0.06), A(0, -d * 0.42, -d * 0.09))
			else
				b(side, "Forewing", color, V(0.67, 0.10, 0.61), V(d * 0.38, 0, -0.20), A(0, d * 0.26, 0))
				b(side, "Hindwing", edge, V(0.51, 0.097, 0.42), V(d * 0.30, 0, 0.20), A(0, -d * 0.35, 0))
				b(side, "Eyespot", cream, V(0.16, 0.123, 0.15), V(d * 0.49, 0.002, -0.22))
			end
			hinge(side, cf)
			if not swift then
				side:PivotTo(cf * A(0, 0, d * 0.67))
			end
		end
	end
	local wingColors = { { "E98D31", "A64237" }, { "49D8CB", "266796" }, { "C08AE8", "704386" } }
	for index, p in ipairs({
		{ -128, 245 },
		{ -104, 260 },
		{ -116, 251 },
		{ -110, 244 },
		{ -7, 335 },
		{ 4, 325 },
		{ 12, 336 },
		{ -12, 381 },
		{ -5, 369 },
		{ 13, 390 },
	}) do
		local cf = F(p[1], ground(p[1], p[2]) + 3.35, p[2]) * A(0, index * 1.57, 0)
		local m = actor("Butterfly", "Painted wing " .. index, cf, index * 2.21)
		local b = shape(cf, 0.82 + 0.085 * (index % 4))
		b(m, "Thorax", ink, V(0.14, 0.15, 0.79), V(0, 0, 0))
		local colors = wingColors[index % 3 + 1]
		wingpair(m, cf, b, false, colors[1], colors[2])
		stats.butterflies += 1
	end
	for i = 1, 5 do
		local lag = ({ 0, 0.16, 0.24, 0.38, 0.42 })[i]
		local span = ({ 0, -3.1, 3.2, -6.3, 7.1 })[i]
		local center = V(-114, 47 + i % 3 * 1.22, 232)
		local cf = F(center + V(-lag * 25, 0, 18 + span)) * A(0, -math.pi / 2, 0)
		local m = actor("Swift", "Blueback " .. i, cf, i * 1.23)
		m:SetAttribute("Wheeling", V(span, lag, center.Y))
		local b = shape(cf, 1)
		b(m, "Blue back", "284967", V(0.57, 0.50, 1.45), V(0, 0, 0))
		b(m, "Apricot throat", "F8BD65", V(0.46, 0.32, 1.01), V(0, -0.19, -0.18))
		b(m, "Cap", "203851", V(0.56, 0.49, 0.63), V(0, 0.1, -0.60))
		b(m, "Beak", oat, V(0.23, 0.17, 0.39), V(0, 0.03, -1.02))
		for _, d in ipairs({ -1, 1 }) do
			b(m, "Tail fork", "183043", V(0.26, 0.13, 0.91), V(0.20 * d, 0, 0.95), A(0.11, d * 0.27, 0))
		end
		wingpair(m, cf, b, true, "366B8A", "20364C")
		stats.swifts += 1
	end
	return stats
end
