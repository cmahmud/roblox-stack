-- Twilight 06 | Rainshadow firs and Lantern Beeches. Author once in Edit mode.
-- Nearest trunks leave the graded road clear; the floor, not a baseplate, anchors each tree.
return function(parent, groundAt)
	assert(not parent:FindFirstChild("Rainshadow woods"), "Rainshadow woods already exist")
	local V, C, A, H, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex, Enum.Material
	local tags = game:GetService("CollectionService")
	local limit = 420
	local stats = { parts = 0, west = 0, east = 0, firs = 0, beeches = 0, mushrooms = 0, ferns = 0, skipped = 0 }
	local function model(owner, name)
		local item = Instance.new("Model")
		item.Name = name
		item.Parent = owner
		return item
	end
	-- Stage off the DataModel so subsequent surface tests can't see our own crowns.
	local root = model(nil, "Rainshadow woods")
	local function piece(owner, name, cf, size, shade, material, solid, shape)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = solid == true
		p.CanTouch = false
		p.CanQuery = solid == true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Material = material or M.SmoothPlastic
		p.Color = H(shade)
		if shape then
			p.Shape = shape
		end
		p.Size = size
		p.CFrame = cf
		p.CastShadow = math.max(size.X, size.Y, size.Z) > 2
		p.Parent = owner
		stats.parts += 1
		return p
	end
	local function limb(owner, name, a, b, w, depth, col, solid)
		return piece(
			owner,
			name,
			CFrame.lookAt((a + b) / 2, b),
			V(w, depth, (a - b).Magnitude + 0.35),
			col,
			M.Wood,
			solid
		)
	end
	local function emitter(p, base, isFir)
		p:SetAttribute("LitterFloor", base.Y)
		p:SetAttribute("Needles", isFir)
		tags:AddTag(p, "CC06Leaf")
	end
	local glade = {
		{ "1E4048", "23595A", "34816A", "53A37F" },
		{ "203E36", "315C3D", "568143", "83A947" },
		{ "273D55", "225265", "317884", "4C9C97" },
		{ "543046", "873552", "B14350", "D45844" },
		{ "7D3D2A", "AC5427", "D68124", "F2AC3B" },
		{ "422F51", "643967", "8B476E", "B35076" },
	}
	-- A bent trunk and two shelf-like arms under a scalloped square crown.
	local function beech(owner, base, s, yaw, palette)
		stats.beeches += 1
		local g = model(owner, "Lantern beech " .. stats.beeches)
		local f = C(base) * A(0, yaw, 0)
		local function pt(x, y, z)
			return f * V(x * s, y * s, z * s)
		end
		local col = glade[palette]
		limb(g, "Heartwood", pt(0, -2.4, 0), pt(-0.7, 11, 0.2), 2.3 * s, 2.15 * s, "633E30", true)
		limb(g, "Fork", pt(-0.7, 10.3, 0.2), pt(1.2, 19, 0.4), 1.63 * s, 1.56 * s, "774834", true)
		for k = -1, 1, 2 do
			local baseY = 16 + 1.4 * k
			local tip = pt(5.75 * k, baseY, 1.75 * k)
			limb(g, "Mossy buttress", pt(-0.14, 3.3, 0), pt(2.8 * k, -1.3, -1.6 * k), 1.05 * s, 1.32 * s, "59382B")
			limb(g, "Heart branch", pt(-0.47, 10.5 + k, 0.3), tip, 1.26 * s, 1.18 * s, "865030")
			local cap = C(tip) * A(0.028, yaw + 0.34 * k, 0.045 * k)
			piece(g, "Lower crown", cap, V(10.5, 4.5, 10.1) * s, col[k < 0 and 1 or 2])
			local fan = piece(
				g,
				"Leaf bench",
				cap * C(-0.8 * k * s, 2.35 * s, 0) * A(0, -0.16 * k, 0),
				V(9.4, 2.8, 8.85) * s,
				col[k < 0 and 2 or 3]
			)
			if k == -1 then
				emitter(fan, base, false)
			end
		end
		piece(g, "Twilight crown", f * C(0, 19 * s, -0.7 * s) * A(0, 0.38, -0.065), V(12.8, 4.9, 11.5) * s, col[3])
		local tip = piece(
			g,
			"Copper tips",
			f * C(-1.15 * s, 21.9 * s, 0) * A(-0.028, 0.09, -0.053),
			V(9.5, 2.35, 8.7) * s,
			col[4]
		)
		tip:SetAttribute("BoughPivot", pt(0, 14, 0))
		tags:AddTag(tip, "CC06Rustle")
	end
	local function fir(owner, base, s, yaw, palette)
		stats.firs += 1
		local g = model(owner, "Rainshadow fir " .. stats.firs)
		local f = C(base) * A(0, yaw, 0)
		local col = glade[palette]
		piece(g, "Cedar bole", f * C(0, 9.15 * s, 0), V(1.98, 22.7, 1.9) * s, "68412C", M.Wood, true)
		-- Paired wedges meet at the spine; each tier rotates over the one beneath.
		for layer = 0, 2 do
			local rad = (8.2 - 1.98 * layer) * s
			local cf = f * C(0.23 * layer * s, (12.4 + 5.75 * layer) * s, 0) * A(0, 0.79 * layer, 0.014)
			for side = 0, 1 do
				local p = piece(
					g,
					"Needle mantle",
					cf * A(0, math.pi * side, 0) * C(0, 0, -rad / 2),
					V(rad * 1.37, (8.1 + 0.5 * layer) * s, rad + 0.08),
					col[1 + layer],
					M.SmoothPlastic,
					false,
					Enum.PartType.Wedge
				)
				if layer == 0 and side == 1 then
					emitter(p, base, true)
				end
				if layer == 2 then
					p:SetAttribute("BoughPivot", (f * C(0, 17 * s, 0)).Position)
					tags:AddTag(p, "CC06Rustle")
				end
			end
		end
	end
	local function bonnet(owner, base, s, yaw, berry)
		stats.mushrooms += 1
		local g = model(owner, "Ember bell " .. stats.mushrooms)
		local f = C(base) * A(0, yaw, 0)
		local function disk(name, x, y, z, w, h, c, m)
			return piece(
				g,
				name,
				f * C(x * s, y * s, z * s) * A(0, 0, math.pi * 0.5),
				V(h, w, w) * s,
				c,
				m,
				false,
				Enum.PartType.Cylinder
			)
		end
		disk("Fluted stalk", 0, 1.02, 0, 0.95, 4.25, "D29557", M.Wood)
		local ring = disk("Luminous gill", 0, 3, 0, 4.17, 0.34, berry and "FFC171" or "80DCC0", M.Neon)
		ring.Transparency = 0.22
		tags:AddTag(ring, "CC06Spore")
		disk("Rim", 0, 3.43, 0, 4.62, 0.67, berry and "A02F38" or "34436B")
		disk("Enamel hood", 0, 4, 0, 3.78, 0.74, berry and "D95030" or "386B85")
		disk("Moon spot", -0.51, 4.38, -0.8, 0.84, 0.075, berry and "FFD484" or "9ADFB0")
		disk("Moon spot", 0.83, 4.39, 0.12, 0.5, 0.08, berry and "FFD484" or "9ADFB0")
	end
	local function fern(owner, base, s, yaw)
		stats.ferns += 1
		local f = C(base) * A(0, yaw, 0)
		for j = 1, 3 do
			local l = 2.1 + j * 0.45
			piece(
				owner,
				"Hart's tongue",
				f * A(0, 2.4 * j, 0) * C(0, -0.35, 0) * A(0.36 + 0.18 * j, 0, 0) * C(0, l * s / 2, 0),
				V(0.72, l, 0.32) * s,
				({ "306849", "518940", "86AC48" })[j]
			)
		end
	end
	local occupied = {}
	local function plant(zone, x0, z0, r)
		for n = 0, 24 do
			local radius = 2.86 * math.sqrt(n)
			local x = x0 + radius * math.cos(2.4 * n)
			local z = z0 + radius * math.sin(2.4 * n)
			if x < zone[1] or x > zone[2] or z < zone[3] or z > zone[4] or math.abs(x - zone[5]) < 10.5 then
				continue
			end
			local ok = true
			for _, q in ipairs(occupied) do
				if (x - q.X) ^ 2 + (z - q.Z) ^ 2 < (r + q.Y) ^ 2 then
					ok = false
					break
				end
			end
			if not ok then
				continue
			end
			local y = groundAt(x, z)
			if not y or y < 0.7 or y > 34 then
				continue
			end
			local edge = math.min(2.85, r * 0.61)
			for j = 0, 3 do
				local h = groundAt(x + edge * math.cos(j * math.pi * 0.5), z + edge * math.sin(j * math.pi * 0.5))
				if not h or math.abs(h - y) > math.min(1.65, edge * 0.8) then
					ok = false
					break
				end
			end
			if not ok then
				continue
			end
			table.insert(occupied, V(x, r, z))
			return V(x, y, z)
		end
		stats.skipped += 1
		return nil
	end
	local west = model(root, "Foxfire wilds")
	local east = model(root, "Bluecap reach")
	local wz, ez = { -216, -119, 281, 422, -160 }, { 209, 272, -33, 68, 235 }
	-- A winding diagonal clearing meets the west trail. Bluecap starts beyond
	-- Ciderbank's inherited maples and leaves the east high road completely open.
	local function grove(owner, region, zone, points)
		for i, t in ipairs(points) do
			local s, pal = t[3], t[4]
			if stats.parts + (pal > 3 and 12 or 7) > limit then
				break
			end
			local base = plant(zone, t[1], t[2], (pal > 3 and 5.7 or 4.3) * s)
			if base then
				stats[region] += 1
				local yaw = i * 2.4 + s
				if pal > 3 then
					beech(owner, base, s, yaw, pal)
				else
					fir(owner, base, s, yaw, pal)
				end
			end
		end
	end
	grove(west, "west", wz, {
		{ -180, 288, 1.12, 4 },
		{ -203, 294, 1.53, 1 },
		{ -142, 287, 1.26, 3 },
		{ -126, 302, 1.17, 6 },
		{ -190, 309, 1.07, 2 },
		{ -211, 316, 1.34, 3 },
		{ -175, 323, 1.48, 1 },
		{ -197, 334, 1.25, 6 },
		{ -210, 349, 1.73, 1 },
		{ -181, 346, 1.31, 3 },
		{ -145, 362, 1.03, 4 },
		{ -129, 374, 1.37, 1 },
		{ -173, 370, 1.55, 1 },
		{ -196, 366, 0.94, 2 },
		{ -210, 382, 1.24, 3 },
		{ -186, 389, 1.41, 4 },
		{ -145, 391, 1.28, 1 },
		{ -126, 398, 0.91, 3 },
		{ -180, 411, 1.47, 3 },
		{ -205, 407, 1.52, 1 },
		{ -141, 415, 1.24, 6 },
		{ -192, 319, 0.87, 3 },
		{ -125, 323, 1.04, 1 },
		{ -209, 360, 0.94, 2 },
		{ -146, 307, 0.92, 1 },
		{ -144, 379, 0.91, 2 },
	})
	grove(east, "east", ez, {
		{ 216, -27, 1.28, 5 },
		{ 263, -24, 1.56, 3 },
		{ 248, -8, 1.03, 1 },
		{ 216, 2, 1.15, 2 },
		{ 267, 6, 1.39, 1 },
		{ 211, 16, 1.21, 4 },
		{ 246, 21, 1.26, 3 },
		{ 267, 30, 1.03, 5 },
		{ 219, 34, 0.96, 1 },
		{ 252, 42, 1.31, 1 },
		{ 213, 55, 1.35, 3 },
		{ 268, 57, 1.21, 2 },
		{ 247, 64, 0.97, 6 },
		{ 219, 67, 0.89, 1 },
	})
	local beds = {
		{ west, wz, -174, 299, 1.23 },
		{ east, ez, 249, 1, 1.04 },
		{ west, wz, -140, 352, 1.34 },
		{ east, ez, 219, 23, 0.86 },
		{ west, wz, -186, 336, 0.76 },
		{ east, ez, 252, 51, 1.32 },
		{ west, wz, -129, 391, 0.84 },
		{ west, wz, -175, 398, 1.18 },
		{ east, ez, 262, -6, 0.72 },
		{ west, wz, -197, 356, 1.12 },
		{ west, wz, -136, 299, 0.88 },
		{ east, ez, 212, -14, 0.91 },
	}
	for i, b in ipairs(beds) do
		if stats.parts + 6 > limit then
			break
		end
		local at = plant(b[2], b[3], b[4], 2.35 * b[5])
		if at then
			bonnet(b[1], at, b[5], i * 2.4, i % 3 ~= 1)
		end
	end
	for i = 1, 30 do
		if stats.parts + 3 > limit then
			break
		end
		local q = beds[(i - 1) % #beds + 1]
		local at = plant(q[2], q[3] + 5 * math.cos(i), q[4] + 5 * math.sin(i), 1.3)
		if at then
			fern(q[1], at, 0.65 + 0.18 * (i % 4), 2.4 * i)
		end
	end
	assert(stats.parts <= limit, "Forest budget exceeded")
	root:SetAttribute("AuthoredPartCount", stats.parts)
	root.Parent = parent
	return stats
end
