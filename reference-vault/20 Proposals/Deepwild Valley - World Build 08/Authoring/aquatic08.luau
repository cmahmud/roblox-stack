-- Deepwild 08 • Reedglass soundings. Edit-time installer: the two grottos
-- and their return passage are real, connected Terrain water beneath the bank.
return function(parent)
	local W, T, M = workspace, workspace.Terrain, Enum.Material
	local C, V, A, H = CFrame.new, Vector3.new, CFrame.Angles, Color3.fromHex
	assert(
		not game:GetService("RunService"):IsRunning()
			and game.PlaceId == 0
			and game.GameId == 0
			and W:GetAttribute("CCWorldDeepwild") == 8,
		"author only on the Deepwild local copy"
	)
	local min = V(80, -40, 112)
	local reg = Region3.new(min, V(176, -4, 204))
	local mats, occ = T:ReadVoxels(reg, 4)
	-- A partially solid bank voxel may ALSO hold full liquid. Legacy WriteVoxels
	-- would then leave an old solid sliver. Author the two channels explicitly
	-- and preserve every native channel outside the carve.
	local keys = { "SolidMaterial", "SolidOccupancy", "LiquidOccupancy" }
	local ch = T:ReadVoxelChannels(reg, 4, keys)
	local changed = {}
	local mixed = 0
	local stats =
		{ parts = 0, rooms = 2, passages = 3, water = 0, newWater = 0, rays = 0, jellies = 0, shoals = 0, lights = 0 }
	local function index(x, y, z)
		return math.floor((x - min.X) / 4) + 1, math.floor((y - min.Y) / 4) + 1, math.floor((z - min.Z) / 4) + 1
	end
	local function check(x, y, z)
		local i, j, k = index(x, y, z)
		assert(mats[i][j][k] == M.Water and occ[i][j][k] > 0.6, ("Unflooded approach: %d,%d,%d"):format(x, y, z))
	end
	for _, z in { 140, 176 } do
		for x = 86, 102, 4 do
			check(x, -6, z)
		end
	end
	local function dist(x, z, x1, z1, x2, z2)
		local dx, dz = x2 - x1, z2 - z1
		local f = math.clamp(((x - x1) * dx + (z - z1) * dz) / (dx * dx + dz * dz), 0, 1)
		return math.sqrt((x - x1 - dx * f) ^ 2 + (z - z1 - dz * f) ^ 2)
	end
	-- Under the east shore, leave the surface, floor slab and stone lid
	-- intact. Preserve original lake water, including old fish trajectories.
	for i = 1, 24 do
		for k = 1, 23 do
			local x, z = 78 + 4 * i, 110 + 4 * k
			local throat = math.min(dist(x, z, 91, 140, 136, 140), dist(x, z, 91, 176, 152, 176))
			local cut = dist(x, z, 149, 137, 151, 177)
			local north = math.sqrt(((x - 139) / 21) ^ 2 + ((z - 136) / 18) ^ 2)
			local south = math.sqrt(((x - 149) / 22) ^ 2 + ((z - 179) / 19) ^ 2)
			local bulb = math.min(north, south)
			local margin = math.min(throat / 11.4, cut / 10.5, bulb)
			if margin < 1.01 then
				assert(mats[i][1][k] ~= M.Air and mats[i][1][k] ~= M.Water, "No support below lake")
				local ceil = if x <= 106 then -4 elseif x <= 114 then -12 elseif bulb < 0.78 then -12 else -16
				local floor = if x <= 86
					then -20
					elseif x <= 94 then -24
					elseif x <= 102 then -28
					elseif bulb < 0.84 then -36
					else -32
				if margin > 0.84 then
					floor += 4
				end
				if margin > 0.91 and x > 116 then
					ceil -= 4
				end
				for j = 2, 8 do
					local y = -42 + 4 * j
					if y < ceil and y > floor then
						if mats[i][j][k] ~= M.Water then
							stats.newWater += 1
						end
						if ch.LiquidOccupancy[i][j][k] > 0.99 and ch.SolidOccupancy[i][j][k] > 0 then
							mixed += 1
						end
						ch.SolidMaterial[i][j][k] = M.Air
						ch.SolidOccupancy[i][j][k] = 0
						ch.LiquidOccupancy[i][j][k] = 1
						table.insert(changed, { i, j, k })
						mats[i][j][k] = M.Water
						occ[i][j][k] = 1
						stats.water += 1
					end
				end
			end
		end
	end
	-- Cross-section invariant along all three links BEFORE the single write.
	for _, z in { 140, 176 } do
		for x = 88, 150, 2 do
			local y = -12 - math.clamp((x - 88) * 0.5, 0, 12)
			for _, off in { -4, 0, 4 } do
				for _, v in { -3, 0, 3 } do
					check(x, y + v, z + off)
				end
			end
		end
	end
	for z = 140, 176, 2 do
		for x = 146, 154, 2 do
			for y = -27, -21, 3 do
				check(x, y, z)
			end
		end
	end
	local function model(par, n)
		local g = Instance.new("Model")
		g.Name = n
		g.Parent = par
		return g
	end
	local s = model(parent, "Reedglass Soundings")
	s.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local stone = model(s, "The drowned causeway")
	local flora = model(s, "Lampweed and anemones")
	local function part(g, name, frame, size, color, mat, shape, alpha)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Name = name
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if shape then
			p.Shape = Enum.PartType[shape]
		end
		p.Material = mat or M.SmoothPlastic
		p.Transparency = alpha or 0
		p.Color = H(color)
		p.Size = size
		p.CFrame = frame
		p.Parent = g
		stats.parts += 1
		return p
	end
	local function glint(p, c, r, b)
		local l = Instance.new("PointLight")
		l.Color = H(c)
		l.Range = r
		l.Brightness = b
		l.Shadows = false
		l.Parent = p
		stats.lights += 1
	end
	-- The lowest continuous wet cell gives a buried anchor, not a guessed
	-- level from a dry bank ray. Alternating lamps outline both routes.
	local function bed(x, z)
		local i, _, k = index(x, -22, z)
		for j = 2, 9 do
			if mats[i][j][k] == M.Water then
				return -44 + 4 * j
			end
		end
		error("Dry lampweed bed")
	end
	local rng = Random.new(870034)
	local dirs = { -1, 1 }
	local function lamp(x, z, c, seed, light)
		local base = C(x, bed(x, z), z) * A(0, rng:NextNumber(-0.6, 0.6), 0)
		part(stone, "Striated shale", base * A(0.12, 0, 0.18), V(4.7, 4.7, 3.4), "434D68", M.Slate)
		local sec = seed % 2 == 0 and "349B83" or "4675A0"
		for k = -1, 1 do
			local height = if k == 0 then rng:NextNumber(4.6, 6.9) else rng:NextNumber(2.3, 3.7)
			local cf = base * C(k * 0.46, 1.3, k * 0.25) * A(0.12 * k, 0, -k * 0.36)
			local stalk =
				part(flora, "Kelp blade", cf * C(0, height / 2, 0), V(0.49, height, 0.33), sec, M.SmoothPlastic, "Ball")
			local cap =
				part(flora, "Lamp seed", cf * C(0, height - 0.19, 0), V(0.57, 1.08, 0.49), c, M.Neon, "Ball", 0.13)
			if k == 0 then
				cap:SetAttribute("Pulse", seed * 0.19)
				if light then
					glint(cap, c, 17, 1.8)
				end
			end
		end
	end
	local cyan, amber = "41FFE5", "FFB342"
	for i, q in
		{
			{ 94, 134, cyan, true },
			{ 110, 146, cyan, false },
			{ 126, 134, cyan, true },
			{ 138, 122, cyan, true },
			{ 154, 142, cyan, false },
			{ 146, 158, "DD97FA", true },
			{ 162, 186, amber, true },
			{ 138, 190, amber, false },
			{ 126, 182, amber, true },
			{ 110, 170, amber, false },
			{ 94, 182, amber, true },
		}
	do
		lamp(q[1], q[2], q[3], i, q[4])
	end
	for _, row in { { 138, 126, cyan }, { 150, 148, "C6A5FE" }, { 158, 178, amber }, { 138, 182, amber } } do
		local x, z, c = row[1], row[2], row[3]
		local base = C(x, bed(x, z) - 1.6, z)
		for i = 1, 5 do
			local f = base * A(0, i * 2.4, 0) * C(0, 0, 0.5) * A(0.21 + i * 0.082, 0, 0)
			local h = rng:NextNumber(5.5, 8)
			part(stone, "Basalt fingers", f * C(0, h * 0.5, 0), V(1.4, h, 1.55), "355167", M.Rock)
			part(flora, "Anemone lip", f * C(0, h - 0.1, 0), V(0.48, 1.46, 1.46), c, M.Neon, "Cylinder", 0.23).CFrame = f
				* C(0, h - 0.1, 0)
				* A(0, 0, math.pi / 2)
		end
	end
	-- No hitboxes. All animals start in a valid rest pose in Edit.
	local function actor(name, typ, center, rx, rz, phase, lap, scale)
		local a = model(s, name)
		for k, v in { Species = typ, Center = center, Radii = V(rx, 0, rz), Theta = phase, Lap = lap, Scale08 = scale } do
			a:SetAttribute(k, v)
		end
		local p = center + V(rx * math.cos(phase), 0, rz * math.sin(phase))
		local facing = V(-rx * math.sin(phase), 0, rz * math.cos(phase)) / lap
		local base = CFrame.lookAt(p, p + facing)
		local function piece(label, pos, size, tint, mat, shape, angle, alpha)
			local pt = part(
				a,
				label,
				base * C(pos * scale) * (angle or CFrame.identity),
				size * scale,
				tint,
				mat,
				shape,
				alpha
			)
			if not a.PrimaryPart then
				pt.PivotOffset = pt.CFrame:ToObjectSpace(base)
				a.PrimaryPart = pt
			end
			return pt
		end
		return a, piece
	end
	for i, q in
		{
			{ 139, -23.6, 136, 10, 9, 1.24, 16, 1.24 },
			{ 148, -23, 178, 11, 8, 0.84, -14, 0.97 },
			{ 96, -11.5, 140, 7, 4, 1.7, 18, 0.74 },
		}
	do
		local x, y, z, rx, rz, ph, lap, scale = table.unpack(q)
		local m, piece = actor("Moon ray " .. i, "Ray", V(x, y, z), rx, rz, ph, lap, scale)
		local c = i == 2 and amber or cyan
		piece("Body", V(0, 0, 0), V(2.77, 0.89, 4.55), "20396B", M.SmoothPlastic, "Ball")
		piece("Ivory belly", V(0, -0.24, -0.23), V(2.78, 0.38, 3.6), "99DFD5", M.SmoothPlastic, "Ball")
		for _, k in dirs do
			piece(
				"Wing" .. k,
				V(k * 2.1, 0, 0.11),
				V(3.4, 0.31, 2.68),
				"3B6496",
				M.SmoothPlastic,
				"Ball",
				A(0, -k * 0.32, 0)
			)
			piece(
				"Tip" .. k,
				V(k * 3.26, 0.015, 0.44),
				V(1.52, 0.21, 1.41),
				c,
				M.Neon,
				"Ball",
				A(0, -k * 0.35, 0),
				0.21
			)
			piece("Eye", V(k * 0.83, 0.29, -1.15), V(0.28, 0.25, 0.29), c, M.Neon, "Ball")
			piece(
				"Horn",
				V(k * 0.78, 0.03, -2),
				V(0.42, 0.36, 1.45),
				"599AB2",
				M.SmoothPlastic,
				"Ball",
				A(-0.1, k * 0.27, 0)
			)
		end
		for n = 1, 3 do
			piece(
				"Dorsal pearl",
				V(0, 0.44 - 0.04 * n, -0.85 + 0.61 * n),
				V(0.43 - 0.045 * n, 0.17, 0.53),
				c,
				M.Neon,
				"Ball",
				nil,
				0.11
			)
		end
		piece("Tail", V(0, 0.01, 3.03), V(0.18, 0.19, 2.85), "50669E", M.SmoothPlastic, "Ball")
		piece("Streamer", V(0, 0.01, 4.32), V(0.28, 0.23, 0.79), c, M.Neon, "Ball", nil, 0.12)
		stats.rays += 1
	end
	for i, q in
		{
			{ 132, -19, 131, 4.7, 4, 0.55, 20, 0.91, "74EFD9" },
			{ 145, -25.7, 140, 3.4, 4, 0.95, -22, 1.11, "D68DEF" },
			{ 149, -22, 157, 3.8, 5, 1.62, 25, 0.8, "E19DED" },
			{ 141, -19.8, 176, 4.7, 3, 2.26, -18, 1.14, "FF9E55" },
			{ 156, -23.5, 187, 4.5, 3, 3.66, 19, 0.75, "FFBB47" },
			{ 97, -9.8, 176, 5, 4, 1.7, -17, 0.9, "FFBF63" },
		}
	do
		local x, y, z, rx, rz, ph, lap, scale, c = table.unpack(q)
		local g, piece = actor("Lantern bell " .. i, "Bell", V(x, y, z), rx, rz, ph, lap, scale)
		local core = piece("Heart", V(0, 0, 0), V(1.22, 1.04, 1.22), c, M.Neon, "Ball", nil, 0.08)
		piece("Mantle", V(0, 0.16, 0), V(2.87, 1.75, 2.87), c, M.SmoothPlastic, "Ball", nil, 0.34)
		piece("Skirt", V(0, -0.31, 0), V(0.21, 2.56, 2.56), c, M.Neon, "Cylinder", A(0, 0, math.pi / 2), 0.38)
		for n = 1, 4 do
			local a = n * math.pi * 0.5
			local h = 1.47 + 0.38 * (n % 3)
			piece(
				"Silk" .. n,
				V(0.78 * math.sin(a), -0.28 - 0.47 * h, 0.78 * math.cos(a)),
				V(0.13, h, 0.15),
				c,
				M.Neon,
				"Ball",
				A(0.12 * math.cos(a), 0, -0.12 * math.sin(a)),
				0.27
			)
		end
		if i == 2 or i == 4 then
			glint(core, c, 12, 1.06)
		end
		stats.jellies += 1
	end
	for idx, record in
		{ { 92, 141, cyan }, { 108, 174, amber }, { 137, 132, cyan }, { 150, 157, "EAADFF" }, { 151, 178, amber } }
	do
		local x, z, c = table.unpack(record)
		local start = bed(x, z)
		local stop = if x <= 102 then -5 elseif x <= 114 then -13 else -17
		for j = 1, 4 do
			local mid = (start + stop) * 0.5
			local size = 0.08 + 0.04 * j
			local p = part(flora, "Pearl current", C(x, mid, z), V(size, size, size), c, M.Neon, "Ball", 0.26)
			p:SetAttribute("Bubbles", V(start + 1, stop, idx + (j - 1) * 0.25))
		end
		stats.shoals += 1
	end
	assert(stats.parts <= 240 and stats.lights <= 10, "Cavern detail budget")
	for k, v in stats do
		s:SetAttribute(k, v)
	end
	game:GetService("CollectionService"):AddTag(s, "CC08Soundings")
	stats.mixedCleared = mixed
	assert(#changed == stats.water and #changed > 1200 and #changed < 1900, "Unexpected carve extent")
	T:WriteVoxelChannels(
		reg,
		4,
		{ SolidMaterial = ch.SolidMaterial, SolidOccupancy = ch.SolidOccupancy, LiquidOccupancy = ch.LiquidOccupancy }
	)
	local back = T:ReadVoxelChannels(reg, 4, keys)
	local clean = 0
	for _, v in changed do
		local i, j, k = table.unpack(v)
		if back.SolidOccupancy[i][j][k] == 0 and back.LiquidOccupancy[i][j][k] > 0.99 then
			clean += 1
		end
	end
	stats.confirmedWater = clean
	s:SetAttribute("ConfirmedWater", clean)
	assert(clean == #changed, ("Mixed underwater cells remain %d/%d"):format(clean, #changed))
	return stats
end
