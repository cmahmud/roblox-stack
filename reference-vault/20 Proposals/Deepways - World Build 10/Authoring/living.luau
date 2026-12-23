-- Deepways 10 · Rootmoth Woods and Reedglass's sunken nursery. Author once on the private local copy.
-- No writes to Terrain. All shore routes are native XZ exclusions and in-scene checks.
return function(parent)
	local W, M, V, F, A, H = workspace, Enum.Material, Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex
	assert(
		not game:GetService("RunService"):IsRunning()
			and game.PlaceId == 0
			and game.GameId == 0
			and W:GetAttribute("CCWorldDeepways") == 10
			and W:GetAttribute("CCWorldHighwild") == 9
	)
	assert(parent.Name == "living" and #parent:GetChildren() == 0, "Empty install folder required")
	local rng = Random.new(10401293)
	local function rnd(a, b)
		return rng:NextNumber(a, b)
	end
	local E, pi = Enum.PartType, math.pi
	local stats = {
		parts = 0,
		trees = 0,
		aspen = 0,
		maple = 0,
		fir = 0,
		ferns = 0,
		redcaps = 0,
		moths = 0,
		schools = 0,
		loaches = 0,
		fans = 0,
		groves = {},
		wetProbes = 0,
		soil = 0,
	}
	local function group(o, n)
		local g = Instance.new("Model")
		g.Name = n
		g.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		g.Parent = o
		return g
	end
	local function piece(o, n, cf, sz, tint, material, shape, solid)
		local p = Instance.new("Part")
		p.Name = n
		p.Size = sz
		p.Anchored = true
		p.CanCollide = solid == true
		p.CanQuery = p.CanCollide
		p.CanTouch = false
		p.Color = H(tint)
		p.CFrame = cf
		p.Shape = shape or E.Block
		p.Material = material or M.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CastShadow = sz.Magnitude > 3.55
		p.Parent = o
		stats.parts += 1
		return p
	end
	-- Highwild 09. Coordinates are absolute X, ground Y, Z. Do not duplicate local identifiers downstream.
	local rhV = Vector3.new
	local rhRoads = {
		-- 1 eastern ice escarpment upper route, toward Stag Lodge
		{
			rhV(345, 252, -197),
			rhV(365, 252, -209),
			rhV(400, 245, -253),
			rhV(392, 230, -309),
			rhV(446, 212, -364),
			rhV(493, 203, -388),
			rhV(500, 188, -446),
			rhV(468, 188, -488),
			rhV(456, 188, -540),
			rhV(330, 188, -540),
		},
		-- 2 snowy foot route, kept on south flank of railway before dropping under it
		{
			rhV(330, 188, -540),
			rhV(329, 188, -515),
			rhV(325, 188, -505),
			rhV(297, 188, -505),
			rhV(297, 188, -531),
			rhV(290, 188, -538),
			rhV(260, 174, -511),
			rhV(225, 158, -512),
			rhV(195, 144, -544),
			rhV(170, 144, -581),
			rhV(161, 144, -591),
			rhV(146, 144, -591),
			rhV(127, 144, -603),
			rhV(112, 144, -612),
			rhV(36, 144, -612),
		},
		-- 3 high pass hamlet to castle. Stay to south of overhead rail.
		{
			rhV(36, 144, -612),
			rhV(16, 144, -595),
			rhV(-25, 156, -583),
			rhV(-53, 168, -580),
			rhV(-87, 184, -595),
			rhV(-109, 184, -626),
			rhV(-206, 184, -626),
		},
		-- 4 western valley trail, slopes of obsidian and scoria
		{
			rhV(-206, 184, -626),
			rhV(-253, 177, -648),
			rhV(-302, 164, -648),
			rhV(-362, 140, -616),
			rhV(-404, 135, -574),
			rhV(-472, 147, -573),
			rhV(-514, 153, -605),
			rhV(-577, 140, -592),
			rhV(-600, 132, -533),
			rhV(-645, 120, -495),
			rhV(-655, 112, -430),
			rhV(-607, 108, -362),
			rhV(-547, 120, -339),
			rhV(-500, 136, -338),
			rhV(-447, 146, -300),
		},
		-- 5 Coalheart Kiln southwest gallery from den apron to cinder highway
		{
			rhV(-242, 274.5, -151),
			rhV(-252, 274, -135),
			rhV(-286, 263, -124),
			rhV(-327, 243, -130),
			rhV(-346, 226, -165),
			rhV(-379, 207, -188),
			rhV(-418, 191, -182),
			rhV(-464, 176, -199),
			rhV(-473, 160, -240),
			rhV(-447, 146, -300),
		},
		-- 6 lower highland road to Build06 Rainshadow trail. Zero reliance on vehicles/truss stops.
		{
			rhV(-155, 15.3, 239),
			rhV(-180, 16, 238),
			rhV(-220, 23, 219),
			rhV(-267, 32, 221),
			rhV(-307, 44, 185),
			rhV(-355, 55, 167),
			rhV(-411, 68, 181),
			rhV(-458, 79, 149),
			rhV(-478, 82, 108),
			rhV(-452, 80, 77),
			rhV(-460, 92, 23),
			rhV(-498, 105, -24),
			rhV(-534, 115, -59),
			rhV(-560, 123, -104),
			rhV(-555, 126, -168),
			rhV(-518, 140, -215),
			rhV(-473, 160, -240),
		},
		-- 7 river ravine south of castle. Timber crossing X−42..34 at Y176
		{
			rhV(-206, 184, -626),
			rhV(-201, 184, -609),
			rhV(-195, 184, -591),
			rhV(-195, 184, -579),
			rhV(-189, 162, -545),
			rhV(-147, 153, -532),
			rhV(-103, 158, -545),
			rhV(-72, 176, -518),
			rhV(-42, 176, -510),
			rhV(34, 176, -510),
			rhV(84, 161, -483),
			rhV(136, 139, -475),
			rhV(166, 135, -503),
			rhV(195, 144, -544),
		},
		-- 8 lower pass across wooded gorge to red crags
		{
			rhV(-189, 162, -545),
			rhV(-207, 140, -501),
			rhV(-259, 119, -470),
			rhV(-310, 103, -457),
			rhV(-336, 87, -422),
			rhV(-384, 92, -406),
			rhV(-403, 110, -373),
			rhV(-395, 128, -328),
			rhV(-447, 146, -300),
		},
		-- 9 through gully, climbs to the north on the lee of Pinion Wood
		{
			rhV(-310, 103, -457),
			rhV(-294, 109, -499),
			rhV(-315, 129, -553),
			rhV(-349, 130, -566),
			rhV(-362, 140, -616),
		},
		-- 10 snowy high lake route behind rail: join hamlet from north and lodge from east.
		{
			rhV(36, 144, -612),
			rhV(36, 144, -654),
			rhV(57, 146, -689),
			rhV(120, 158, -725),
			rhV(197, 160, -696),
			rhV(254, 165, -702),
			rhV(314, 179, -680),
			rhV(372, 179, -692),
			rhV(430, 188, -664),
			rhV(462, 185, -618),
			rhV(456, 188, -540),
		},
		-- 11 west vent summit lookout
		{
			rhV(-655, 112, -430),
			rhV(-688, 130, -463),
			rhV(-689, 153, -520),
			rhV(-673, 181, -582),
			rhV(-634, 201, -619),
			rhV(-579, 219, -653),
			rhV(-535, 223, -655),
		},
		-- 12 lower ravine and crossing below the river bridge
		{
			rhV(-147, 153, -532),
			rhV(-126, 134, -495),
			rhV(-91, 119, -482),
			rhV(-58, 109, -471),
			rhV(-32, 106, -487),
			rhV(-26, 104, -509),
			rhV(-28, 104, -542),
			rhV(-16, 112, -565),
			rhV(6, 124, -572),
			rhV(24, 135, -573),
			rhV(42, 144, -561),
			rhV(42, 144, -536),
			rhV(57, 146, -515),
			rhV(84, 161, -483),
		},
	}
	-- Endpoint platforms plus shoulders. [left, right, north, south, level].
	local rhPads = {
		{ 350, 418, -552, -471, 188 },
		{ 44, 141, -624, -535, 144 },
		{ -196, -88, -738, -614, 184 },
		{ 293, 337, -569, -497, 188 },
		{ 107, 186, -643, -598, 144 },
		{ -98, -56, -642, -606, 184 },
		{ -245, -203, -612, -576, 184 },
		{ -519, -477, -588, -552, 148 },
		{ 320, 352, -222, -181, 252 },
		{ -551, -518, -669, -642, 223 },
	}
	local rhTransit = {
		{ rhV(336, 252, -205), rhV(315, 188, -517) },
		{ rhV(315, 188, -552), rhV(164, 144, -624) },
		{ rhV(130, 144, -624), rhV(-78, 184, -624) },
		{ rhV(-224, 184, -594), rhV(-498, 148, -570) },
	}
	local rhRill = { rhV(0, 204, -410), rhV(12, 182, -446), rhV(-7, 142, -477), rhV(-15, 125, -498), rhV(6, 100, -534) }
	local function rhProject(x, z, a, b)
		local vx, vz = b.X - a.X, b.Z - a.Z
		local u = math.clamp(((x - a.X) * vx + (z - a.Z) * vz) / (vx * vx + vz * vz), 0, 1)
		local dx, dz = x - a.X - u * vx, z - a.Z - u * vz
		return dx * dx + dz * dz, a.Y + (b.Y - a.Y) * u, u
	end
	local function rhGap(x, z, p)
		return math.max(0, p[1] - x, x - p[2], p[3] - z, z - p[4])
	end
	local function ridgeAvoid(x, z, margin)
		local m = margin or 3
		for _, p in rhPads do
			if rhGap(x, z, p) < m + 4 then
				return true
			end
		end
		for _, r in rhRoads do
			for i = 2, #r do
				if rhProject(x, z, r[i - 1], r[i]) < (m + 9) ^ 2 then
					return true
				end
			end
		end
		for _, r in rhTransit do
			if rhProject(x, z, r[1], r[2]) < (m + 17) ^ 2 then
				return true
			end
		end
		for i = 2, #rhRill do
			if rhProject(x, z, rhRill[i - 1], rhRill[i]) < (m + 10) ^ 2 then
				return true
			end
		end
		return (x - 6) ^ 2 + (z + 534) ^ 2 < (m + 21) ^ 2 or (x + 544) ^ 2 + (z + 730) ^ 2 < (m + 52) ^ 2
	end

	-- Align exclusion to both actual rails, not just the station floor center.
	local reserve = {
		{ -28, -509, -66, -531, 36 },
		{ -654, -430, -711, -411, 36 },
		{ 430, -664, 461, -735, 36 },
		{ -376, -408, -430, -435, 36 },
		{ 504, -566, 601, -553, 27 },
		{ -433, -626, -433, -625, 24 },
		{ 130, -614.35, -78, -614.35, 20 },
		{ -223.16, -584.39, -497.16, -560.39, 20 },
		{ 310.85, -543.29, 159.85, -615.29, 20 },
		{ 326.37, -204.35, 305.37, -516.35, 20 },
	}
	for _, r in reserve do
		r.p = V(r[1], 0, r[2])
		r.q = V(r[3], 0, r[4])
	end
	local old = W:FindFirstChild("CC10 Deepways")
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	local skip = { W.Terrain, parent }
	if old and old:FindFirstChild("living") then
		table.insert(skip, old.living)
	end
	overlap.FilterDescendantsInstances = skip
	overlap.MaxParts = 1
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { W.Terrain }
	local plots = {}
	local function grow(x, z, r, height, isSmall)
		if ridgeAvoid(x, z, math.max(9, r)) then
			return
		end
		for _, l in reserve do
			if rhProject(x, z, l.p, l.q) < (l[5] + r) ^ 2 then
				return
			end
		end
		for _, k in plots do
			if (x - k[1]) ^ 2 + (z - k[2]) ^ 2 < (r + k[3]) ^ 2 then
				return
			end
		end
		local g = W:Raycast(V(x, 501, z), V(0, -565, 0), rp)
		if
			not g
			or g.Normal.Y < (isSmall and 0.72 or 0.66)
			or g.Position.Y < 64
			or g.Position.Y > 295
			or g.Material == M.Water
			or g.Material == M.CrackedLava
			or g.Material == M.Pavement
			or g.Material == M.Ground
		then
			return
		end
		local base = g.Position
		local box = F(base + V(0, height / 2 - 1, 0))
		if #W:GetPartBoundsInBox(box, V(2.04 * r, height + 2, 2.04 * r), overlap) > 0 then
			return
		end
		-- An exposed trunk on a knife-edge feels like a hanging post. Check all four footings.
		if not isSmall then
			for _, q in { V(1.4, 0, 0), V(-1.4, 0, 0), V(0, 0, 1.4), V(0, 0, -1.4) } do
				local near = W:Raycast(base + q + V(0, 4, 0), V(0, -8, 0), rp)
				if not near or near.Material == M.Water or math.abs(near.Position.Y - base.Y) > 2.8 then
					return
				end
			end
			stats.soil += 1
		end
		table.insert(plots, { x, z, r })
		return base
	end
	local palettes = {
		{ "1D4C41", "356951", "63904C" },
		{ "154B50", "257565", "49A173" },
		{ "633537", "AA4A26", "E68E37" },
		{ "19354C", "265869", "468A8E" },
		{ "164456", "27716E", "76BCA7" },
		{ "2F5166", "4A7581", "A8D3D8" },
	}
	local function air(p, hinge, rank)
		p:SetAttribute("Breeze10", hinge)
		p:SetAttribute("Leaf10", rank)
	end
	local function woody(group, base, s, kind, cold)
		local cf = F(base) * A(0, rnd(0, 2 * pi), 0)
		local pal = palettes[(cold and 3 or 0) + rng:NextInteger(1, 3)]
		local bark = kind == "aspen" and (cold and "AE9684" or "C79B6F") or cold and "523C39" or "663E2D"
		local height, diameter = kind == "aspen" and 21 or kind == "fir" and 18 or 16, kind == "aspen" and 1.55 or 2.27
		local trunk = piece(
			group,
			"Heartwood",
			cf * F(0, height * s / 2 - 1.9, 0),
			V(diameter * s, height * s + 3.8, diameter * s * 0.94),
			bark,
			M.Wood,
			nil,
			true
		)
		trunk:SetAttribute("Species10", kind)
		trunk:SetAttribute("Root10", base)
		stats.trees += 1
		stats[kind] += 1
		local function frond(n, pose, size, dye, hinge, shape)
			local p = piece(group, n, pose, size * s, dye, nil, shape)
			air(p, hinge, cold and "ice" or "wood")
		end
		if kind == "fir" then
			-- Paired wedges. Lower point ends INSIDE the upper pair, even in a gale.
			for tier = 1, 2 do
				local r = tier == 1 and 7.4 or 5.95
				local h = tier == 1 and 9 or 13.2
				local y = tier == 1 and 6.5 or 14.1
				local hinge = (cf * F(0, 14.1 * s, 0)).Position
				local pose = cf * F(0, (y + h * 0.5) * s, 0) * A(0, tier == 1 and 0 or 0.22, 0)
				for arm = 0, 1 do
					local pp = pose * A(0, pi * arm, 0) * F(0, 0, -r * 0.5 * s)
					local p = piece(
						group,
						"Silver needle",
						pp,
						V((tier == 1 and 7.2 or 9.15) * s, h * s, r * s),
						pal[tier + arm],
						nil,
						E.Wedge
					)
					if tier == 2 then
						air(p, hinge, cold and "ice" or "wood")
					end
				end
			end
		elseif kind == "aspen" then
			local hinge = cf * V(0, 13.2 * s, 0)
			frond("Catkin", cf * F(-1.32 * s, 14.8 * s, 0) * A(0.1, 0.36, 0.18), V(6.85, 9.7, 6.7), pal[1], hinge)
			frond(
				"Catkin",
				cf * F(1.33 * s, 19.2 * s, 0.18 * s) * A(-0.12, -0.32, -0.11),
				V(7.4, 10.3, 7.1),
				pal[2],
				hinge
			)
			frond("Catkin", cf * F(0.36 * s, 25.2 * s, 0) * A(0.09, 0.1, 0.16), V(5.22, 5.81, 5.94), pal[3], hinge)
		else
			local fork = cf * F(0, 8.5 * s, 0) * A(0, 0, -0.76)
			piece(group, "Crook", fork * F(0, 3.42 * s, 0), V(1.47, 8.35, 1.55) * s, bark, M.Wood)
			local hinge = cf * V(0, 13 * s, 0)
			frond(
				"Blackthorn",
				cf * F(4.55 * s, 15.2 * s, 0) * A(-0.11, -0.34, -0.12),
				V(9.5, 7.9, 10.6),
				pal[2],
				hinge
			)
			frond(
				"Blackthorn",
				cf * F(-2.88 * s, 16.1 * s, -0.2 * s) * A(0.08, 0.14, 0.16),
				V(12.42, 8.99, 11.03),
				pal[1],
				hinge
			)
			frond(
				"Blackthorn",
				cf * F(-0.55 * s, 21.52 * s, 0) * A(-0.16, 0.48, 0.11),
				V(11.16, 7.33, 9.42),
				pal[3],
				hinge
			)
		end
	end
	local function fern(g, b, s, ice)
		local cf = F(b - V(0, 0.34, 0)) * A(0, rnd(0, 2 * pi), 0)
		for j = -1, 1 do
			local h = (j == 0 and 3.9 or 3.5) * s
			local at = cf * A(0.21, j * 0.62, j * 0.92) * F(0, 0.396 * h, 0)
			local p = piece(
				g,
				"Bracken",
				at,
				V(1.06 * s, h, 0.6 * s),
				ice and (j == 0 and "85B4AF" or "387966") or (j == 0 and "95B844" or "519447")
			)
			air(p, cf.Position, "herb")
		end
		stats.ferns += 1
	end
	local function redcap(g, b, s, large, ice)
		local f = F(b) * A(0, rnd(0, 2 * pi), 0)
		piece(
			g,
			"Stipe",
			f * F(0, 3.84 * s - 0.61, 0),
			V(1.93 * s, 7.68 * s + 1.22, 1.85 * s),
			ice and "C2B6A9" or "D8AF80",
			M.Wood
		)
		local head = f * F(0, 7.45 * s, 0) * A(0.14, 0, -0.1)
		local spot = ice and "B4EFE8" or "FFE6A9"
		local lamp = piece(g, "Gill", head * F(0, -0.6 * s, 0), V(8.05, 1.76, 8.05) * s, spot, M.Neon, E.Ball)
		lamp.Transparency = 0.24
		piece(
			g,
			"Saffron cap",
			head * F(0, 0.48 * s, 0),
			V(8.87, 3.56, 8.87) * s,
			ice and "924179" or "BB3029",
			nil,
			E.Ball
		)
		stats.redcaps += 1
		if not large then
			return
		end
		for j = 0, 3 do
			local t = j * 1.53
			local r = (j == 0 and 0.72 or 2.87)
			local y = 0.42 + 1.77 * math.sqrt(1 - (r / 4.435) ^ 2)
			local p = head * A(0, t, 0) * F(r * s, y * s, 0) * A(0, 0, r == 0.72 and -0.06 or -0.324)
			local d = j == 0 and 1.73 or 0.91 + 0.15 * j
			piece(g, "Ivory freckle", p, V(d, 0.35, 1.08 * d) * s, "FFEAC1", nil, E.Ball)
		end
		-- A pair of half-folded wings, a spotted tail, and a single luminous thorax.
		local m = group(g, "Rootmoth")
		local origin = f * V(0, 10.9 * s, 0)
		m:SetAttribute("Float10", "moth")
		m:SetAttribute("Center10", origin)
		m:SetAttribute("Phase10", rnd(0, 2 * pi))
		local body = F(origin)
		piece(m, "Thorax", body, V(0.36, 0.39, 1.13), "F7D67F", M.Neon, E.Ball)
		for _, sign in { -1, 1 } do
			local wing = body * A(0, 0, 0.43 * sign) * F(0.62 * sign, 0, 0)
			piece(
				m,
				sign == 1 and "Right" or "Left",
				wing,
				V(1.29, 0.095, 1.09),
				ice and "96C6E0" or "FF9156",
				nil,
				E.Ball
			)
		end
		stats.moths += 1
	end
	-- XZ center, radius, quota, local snowline, name. Leave meadows, frame views, mass forest around path bends.
	local stands = {
		{ -179, -432, 74, 16, false, "Pinion hollow" },
		{ -300, -447, 78, 15, false, "The redcaps" },
		{ -246, -530, 75, 14, false, "South fork" },
		{ -287, -684, 72, 11, false, "Sable saddle" },
		{ -110, -494, 74, 8, false, "Rillgate" },
		{ 213, -737, 73, 11, true, "Glacial lake" },
		{ 326, -648, 65, 12, true, "Pass windbreak" },
		{ 515, -499, 71, 11, true, "East slope" },
		{ 220, -470, 68, 10, true, "Tamarack ford" },
		{ 407, -595, 64, 9, true, "Hushpine" },
	}
	for _, row in stands do
		local x, z, r, limit, ice, n = table.unpack(row)
		local g = group(parent, n)
		local count, motif = 0, 0
		local function nextPlot(rad, h, small, bias)
			for _ = 1, 45 do
				local a = rnd(0, 2 * pi)
				local d = r * math.sqrt(rnd(0.013, 1))
				local px, pz = x + d * math.sin(a), z + d * math.cos(a)
				if bias then
					local dmin = 1e6
					for _, road in rhRoads do
						for j = 2, #road do
							dmin = math.min(dmin, rhProject(px, pz, road[j - 1], road[j]))
						end
					end
					if dmin > 39 ^ 2 then
						continue
					end
				end
				local b = grow(px, pz, rad, h, small)
				if b then
					return b
				end
			end
		end
		local scale = rnd(1.04, 1.36)
		local cap = nextPlot(5.25 * scale, 16 * scale, true, true) or nextPlot(5.25 * scale, 16 * scale, true, false)
		if cap then
			redcap(g, cap, scale, true, ice)
			g:SetAttribute("Cap10", cap)
			for j = 1, 6 do
				local a = rnd(0, 2 * pi)
				local b = grow(cap.X + 9 * math.sin(a), cap.Z + 9 * math.cos(a), 2.03, 5, true)
				if b then
					redcap(g, b, 0.34, false, ice)
					break
				end
			end
		end
		for j = 1, limit + 7 do
			if count == limit or stats.parts >= 626 then
				break
			end
			local f = rnd(0, 1)
			local kind = f < (ice and 0.69 or 0.24) and "fir" or (f < 0.84 and not ice) and "maple" or "aspen"
			local s = j == 1 and 1.47 or rnd(0.61, 1.36)
			local rad = kind == "aspen" and 4.55 or kind == "fir" and 6.48 or 8.2
			local b = nextPlot(rad * s, 30 * s, false, j == 1)
			if not b then
				continue
			end
			woody(g, b, s, kind, ice)
			count += 1
			if motif < 2 and stats.parts < 619 then
				local a = rnd(0, 2 * pi)
				local pt = grow(b.X + math.sin(a) * (rad * s + 2), b.Z + math.cos(a) * (rad * s + 2), 1.58, 4, true)
				if pt then
					fern(g, pt, rnd(0.79, 1.2), ice)
					motif += 1
				end
			end
		end
		stats.groves[n] = { count, if cap then tostring(cap) else "none" }
	end
	stats.land = stats.parts
	assert(stats.land <= 760 and stats.trees >= 48 and stats.moths >= 4, "Check groves or guard coverage")
	-- The terrestrial plotter is above water. For Reedglass, use the actual liquid channel,
	-- not a ray cast from the mountain (which would find the cave roof). No imported assets.
	rp.IgnoreWater = true
	local wet = W.Terrain:ReadVoxelChannels(
		Region3.new(V(80, -40, 112), V(176, -4, 204)),
		4,
		{ "SolidOccupancy", "LiquidOccupancy" }
	)
	local function clearWater(p)
		local x, y, z = math.floor((p.X - 80) / 4) + 1, math.floor((p.Y + 40) / 4) + 1, math.floor((p.Z - 112) / 4) + 1
		assert(
			wet.LiquidOccupancy[x][y][z] > 0.97 and wet.SolidOccupancy[x][y][z] < 0.01,
			"Check nursery near " .. tostring(p)
		)
		stats.wetProbes += 1
	end
	local pools = group(parent, "Reedglass nursery")
	local function fan(x, z, c, n)
		local test = V(x, -23, z)
		clearWater(test)
		local hit = W:Raycast(test, V(0, -18, 0), rp)
		assert(hit, "Lake margin unanchored")
		local cf = F(hit.Position - V(0, 0.32, 0)) * A(0, n * 1.35, 0)
		piece(pools, "Clam bed", cf * A(0.09, 0, 0.15), V(3.4, 2.46, 3.65), "345666", M.Slate)
		for k = -2, 2 do
			local s = 4.83 - math.abs(k) * 0.56
			local l = cf * A(0.18 * math.cos(k), 0.1 * k, -0.35 * k) * F(0, s * 0.51 + 0.27, 0)
			local tip = piece(
				pools,
				"Grotto fan",
				l,
				V(0.77, s, 0.4),
				k == 0 and c or k % 2 == 1 and "378C92" or "8A609E",
				k == 0 and M.Neon or nil,
				E.Ball
			)
			if k == 0 then
				tip.Transparency = 0.24
			end
			air(tip, cf.Position, "water")
		end
		stats.fans += 1
	end
	for i, q in { { 135, 129 }, { 147, 130 }, { 130, 143 }, { 158, 170 }, { 150, 188 }, { 140, 184 } } do
		fan(q[1], q[2], i < 4 and "64DCC3" or "F7A368", i)
	end
	-- Two shoals in separate, fully submerged chambers; entire swimming volume checked
	-- at author time, including reaction and tail swing margins.
	for index, focus in { V(139, -19.3, 136), V(149, -19.6, 179) } do
		for x = -8, 8, 1 do
			for y = -2, 2, 1 do
				for z = -5, 5, 1 do
					clearWater(focus + V(x, y, z))
				end
			end
		end
		local cool = index == 1
		for k = 1, 5 do
			local fish = group(pools, if cool then "Glass loach " .. k else "Gold loach " .. k)
			local phase = k * 0.47 + index
			local base = F(focus + V(4.5 * math.cos(phase), 0.28 * (k - 3), 2.47 * math.sin(phase)))
			fish:SetAttribute("Float10", "loach")
			fish:SetAttribute("Center10", focus)
			fish:SetAttribute("Phase10", phase)
			fish:SetAttribute("Index10", k)
			fish:SetAttribute("Turn10", cool and -1 or 1)
			local hue = cool and "78FFE8" or "FFB153"
			piece(fish, "Flank", base, V(0.61, 0.93, 2.03), cool and "3985A8" or "AE524D", nil, E.Ball)
			piece(fish, "Lateral stripe", base * F(0, 0.02, 0), V(0.663, 0.14, 1.59), hue, M.Neon, E.Ball).Transparency =
				0.16
			piece(
				fish,
				"Crest",
				base * F(0, 0.43, 0.19) * A(0, pi, 0),
				V(0.13, 0.52, 0.78),
				cool and "38BFA0" or "FFC87F",
				nil,
				E.Wedge
			)
			piece(fish, "Mask", base * F(0, 0.12, -0.49), V(0.58, 0.21, 0.22), "102433", nil, E.Ball)
			piece(fish, "Scull", base * F(0, 0, 1.20), V(0.12, 0.98, 1.01), hue, nil, E.Wedge)
			stats.loaches += 1
		end
		stats.schools += 1
	end
	stats.submerged = stats.parts - stats.land
	assert(stats.parts <= 860)
	for key, v in stats do
		if type(v) == "number" then
			parent:SetAttribute(key, v)
		end
	end
	return stats
end
