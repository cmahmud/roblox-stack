-- Build 05 · Knucklewood. Offline authoring only. No require or runtime dependencies.
-- The ochre forked boughs and vermilion caps echo the owner's 05:24 and
-- 08:15 references. The three climbable fairy staircases are original.
return function(parent, groundAt)
	assert(not parent:FindFirstChild("Knucklewood"), "Already planted")
	local tags = game:GetService("CollectionService")
	local V, C, A, H, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex, Enum.Material
	local pi = math.pi
	local stats = { parts = 0, broadleaf = 0, firs = 0, caps = 0, sways = 0, spores = 0, staircases = {}, missed = 0 }
	local function model(p, n)
		local m = Instance.new("Model")
		m.Name = n
		m.Parent = p
		return m
	end
	-- Keep detached until all samples have been taken. Plantings can never
	-- sample one another as soil, even when the caller raycasts everything.
	local root = model(nil, "Knucklewood")
	local function part(g, n, cf, size, color, mat, solid, shape)
		local p = Instance.new("Part")
		p.Name = n
		p.Anchored = true
		p.CanCollide = solid == true
		p.CanQuery = solid == true
		p.CanTouch = false
		p.Material = mat or M.SmoothPlastic
		p.Color = H(color)
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if shape then
			p.Shape = shape
		end
		p.Size = size
		p.CFrame = cf
		p.CastShadow = math.max(size.X, size.Y, size.Z) > 1.8
		p.Parent = g
		stats.parts += 1
		return p
	end
	local function sway(p, pivot, strength, phase, period)
		p:SetAttribute("Amplitude", strength)
		p:SetAttribute("Center", pivot)
		p:SetAttribute("Phase", phase % 1)
		p:SetAttribute("Period", period)
		tags:AddTag(p, "CC05Sway")
		stats.sways += 1
	end
	local function disk(g, n, center, width, h, col, solid)
		return part(
			g,
			n,
			C(center) * A(0, 0, pi / 2),
			V(h, width, width),
			col,
			M.SmoothPlastic,
			solid,
			Enum.PartType.Cylinder
		)
	end
	local leaves = {
		{ "265845", "267357", "389868", "57AD67" },
		{ "214952", "216867", "248886", "58AA8B" },
		{ "73304A", "A5354A", "BA4244", "DE6840" },
		{ "99522C", "B86723", "D58C26", "E9AF37" },
		{ "493059", "6C355F", "963C68", "C65370" },
		{ "215258", "286472", "3A8391", "56A798" },
	}
	local function oak(group, base, s, yaw, palette)
		stats.broadleaf += 1
		local g = model(group, "Gable maple " .. stats.broadleaf)
		local col = leaves[palette]
		local f = C(base) * A(0, yaw, 0)
		local function point(x, y, z)
			return f * V(x * s, y * s, z * s)
		end
		local function beam(a, b, w, color, solid)
			return part(
				g,
				"Amber heartwood",
				CFrame.lookAt((a + b) * 0.5, b),
				V(w * s, w * s, (a - b).Magnitude + 0.25 * s),
				color,
				M.Wood,
				solid
			)
		end
		local crotch = point(0.48, 9.2, -0.2)
		beam(point(0, -1.8, 0), crotch, 2.45, "754529", true)
		beam(crotch, point(-0.48, 18, 0.57), 1.65, "875235", true)
		for j = 1, 3 do
			local angle = j * 2 * pi / 3 + yaw * 0.26
			local x, z = math.cos(angle), math.sin(angle)
			beam(point(0.12, 3.0, 0), point(2.8 * x, -0.92, 2.8 * z), 0.95, "633D2A")
			local tip = point(5.3 * x, 14.45 + j * 1.26, 5.3 * z)
			beam(point(0.30, 8.35 + j * 1.38, 0), tip, 1.01, "945834")
			local crown = C(tip) * A(0.03, angle * 0.56 + yaw, 0.047 * (j - 2))
			part(g, "Crown shadow", crown, V(9.7, 3.85, 8.7) * s, col[j == 1 and 1 or 2])
			local fan = part(
				g,
				"Leaf fan",
				crown * C(-0.52 * s, 2.52 * s, 0.15 * s) * A(0, 0.28, 0.06),
				V(8.4, 2.58, 7.8) * s,
				col[j == 2 and 4 or 3]
			)
			sway(fan, tip, 0.04, yaw * 0.24 + 0.09 * j, 4.4 + j * 0.57 + s)
		end
		part(
			g,
			"Old growth",
			f * C(-0.65 * s, 19.8 * s, 0.31 * s) * A(0.03, 0.64, -0.08),
			V(10.14, 4.15, 8.7) * s,
			col[3]
		)
		local tuft = part(
			g,
			"Sunward crown",
			f * C(0.5 * s, 22.22 * s, 0.24 * s) * A(0.051, 0.15, -0.035),
			V(7.08, 2.3, 6.11) * s,
			col[4]
		)
		sway(tuft, crotch, 0.026, yaw * 0.24 + 0.12, 6.2 + s)
	end
	local function fir(group, base, s, yaw, blue)
		stats.firs += 1
		local g = model(group, "Kettle fir " .. stats.firs)
		local f = C(base) * A(0, yaw, 0)
		local shades = blue and { "1D4748", "225C58", "307C6D", "439074" } or { "294B36", "346542", "488748", "74A448" }
		part(g, "Golden bole", f * C(0, 8.1 * s, 0), V(1.83, 19, 1.81) * s, "6E4229", M.Wood, true)
		for level = 1, 4 do
			local t = level - 1
			local r = (8.4 - t * 1.68) * s
			local frame = f * C(0.22 * t * s, (11.1 + t * 4.6) * s, 0.07 * t * s) * A(0.03, t * 1.03, -0.04)
			for side = 0, 1 do
				local crown = part(
					g,
					"Folded needles",
					frame * A(0, pi * side, 0) * C(0, 0, -r * 0.5),
					V(r * 1.19, 8.2 * s, r + 0.04),
					shades[level],
					M.SmoothPlastic,
					false,
					Enum.PartType.Wedge
				)
				if level == 4 then
					sway(crown, (f * C(0, 18 * s, 0)).Position, 0.031, yaw * 0.19, 5 + s)
				end
			end
		end
	end
	local hats = {
		{ "A83220", "CD4024", "EB5D2B", "FFCD72" },
		{ "AC4521", "D86921", "EA9025", "FFE79B" },
		{ "8B2435", "B42B36", "D34637", "FFD88C" },
	}
	local function cap(group, base, top, d, palette, offset, spore)
		stats.caps += 1
		local g = model(group, "Lantern bonnet " .. stats.caps)
		local colors = hats[palette]
		local function pt(y)
			return V(base.X, y, base.Z)
		end
		local y = top - 0.235 * d
		local stem = y - base.Y
		disk(g, "Honey stem", pt(base.Y + stem * 0.5 - 0.51), d * 0.215, stem + 1.32, "E7AC56", true)
		disk(g, "Foot", pt(base.Y + 0.066 * d), d * 0.29, 0.21 * d, "B97432")
		disk(g, "Petticoat", pt(y - 0.118 * d), d * 0.39, 0.069 * d, "F3C573")
		disk(g, "Gills", pt(y), d * 0.91, 0.075 * d, "F6C368")
		disk(g, "Rolled lip", pt(top - 0.1475 * d), d, 0.115 * d, colors[1], true)
		disk(g, "Cap", pt(top - 0.074 * d), d * 0.87, 0.09 * d, colors[2], true)
		disk(g, "Bonnet", pt(top - 0.027 * d), d * 0.585, 0.054 * d, colors[3], true)
		for j = 1, 4 do
			local a = offset + j * 2.4
			local outer = j % 2 == 0
			local radius = d * (outer and 0.364 or 0.194)
			local c = pt(top - (outer and 0.029 or 0) * d) + V(math.cos(a) * radius, 0, math.sin(a) * radius)
			disk(g, "Honey fleck", c, d * (0.068 + 0.009 * j), 0.06, colors[4])
		end
		if spore then
			local firefly = part(
				g,
				"Lamplighter",
				C(pt(y - 1.7) + V(0.33 * d, 0, -0.2 * d)),
				V(0.31, 0.31, 0.31),
				"FFD267",
				M.Neon,
				false,
				Enum.PartType.Ball
			)
			firefly:SetAttribute("Radius", 1.25)
			tags:AddTag(firefly, "CC05Glow")
			stats.spores += 1
		end
	end
	local taken = {}
	local function sample(x, z, r, zone)
		if x < zone[1] or x > zone[2] or z < zone[3] or z > zone[4] then
			return nil
		end
		for _, other in ipairs(taken) do
			if (x - other[1]) ^ 2 + (z - other[2]) ^ 2 < (other[3] + r) ^ 2 then
				return nil
			end
		end
		local y = groundAt(x, z)
		if not y then
			return nil
		end
		local edge = math.min(3.3, r * 0.59)
		for k = 1, 4 do
			local h = groundAt(x + edge * math.cos(k * pi / 2), z + edge * math.sin(k * pi / 2))
			if not h or math.abs(h - y) > 1.85 then
				return nil
			end
		end
		return V(x, y, z)
	end
	local function choose(x, z, r, zone)
		for j = 0, 32 do
			local a = j * 2.4
			local d = 3.82 * math.sqrt(j)
			local p = sample(x + math.cos(a) * d, z + math.sin(a) * d, r, zone)
			if p then
				table.insert(taken, { p.X, p.Z, r })
				return p
			end
		end
		stats.missed += 1
		return nil
	end
	local function ladder(group, zone, x, z, yaw, turn)
		-- Curved, optional platforming side-route. Only visible caps collide;
		-- tiny markings and drifting spores cannot catch the avatar or camera.
		local widths = { 6.25, 8.6, 11.35, 15.8 }
		local chain
		for attempt = 0, 14 do
			local pivot = attempt * 2.4
			local px = x + math.cos(pivot) * 4.08 * math.sqrt(attempt)
			local pz = z + math.sin(pivot) * 4.08 * math.sqrt(attempt)
			local last = sample(px, pz, 9.6, zone)
			if last then
				for spin = 0, 11 do
					local a = yaw + spin * pi / 6
					local candidates = { [4] = last }
					for j = 3, 1, -1 do
						local p = candidates[j + 1]
						local distance = (widths[j] + widths[j + 1]) * 0.5 + 1.12
						local q = sample(
							p.X + math.cos(a) * distance,
							p.Z + math.sin(a) * distance,
							widths[j] * 0.52 + 1.4,
							zone
						)
						if not q or math.abs(q.Y - p.Y) > 2.2 then
							break
						end
						candidates[j] = q
						a += turn * 0.67
					end
					if candidates[1] and math.abs(candidates[1].Y - last.Y) < 4 then
						chain = candidates
						break
					end
				end
			end
			if chain then
				break
			end
		end
		if not chain then
			return false
		end
		local route = {}
		for i, p in ipairs(chain) do
			local top = chain[1].Y + i * 4.52
			cap(group, p, top, widths[i], ({ 2, 1, 3, 1 })[i], yaw + i, i >= 2)
			table.insert(taken, { p.X, p.Z, widths[i] * 0.52 + 1.4 })
			table.insert(route, { p.X, top, p.Z })
		end
		table.insert(stats.staircases, route)
		return true
	end
	-- Target points have breathing room for the existing orchard and public paths.
	-- Rows are x,z, species (0 = fir, 1..6 = maple, -1 = bonnet), scale.
	local function grove(name, zone, x, z, yaw, turn, points)
		local group = model(root, name)
		if not ladder(group, zone, x, z, yaw, turn) then
			local fallback = choose(x, z, 9, zone)
			if fallback then
				cap(group, fallback, fallback.Y + 16, 14, 1, yaw, true)
			end
		end
		for i, t in ipairs(points) do
			local species, s = t[3], t[4]
			local r = (species == 0 and 6.8 or 8.4) * s
			local p = choose(t[1], t[2], r, zone)
			if p then
				local a = i * 2.4 + yaw
				if species == 0 then
					fir(group, p, s, a, i % 3 ~= 1)
				elseif species < 0 then
					cap(group, p, p.Y + 15.2 * s, 13.8 * s, i % 3 + 1, a, true)
				else
					oak(group, p, s, a, species)
				end
			end
		end
	end
	grove("Ciderbank", { 110, 205, -25, 75 }, 149, 28, -0.39, -1, {
		{ 121, -7, 1, 1.36 },
		{ 194, 50, 2, 1.24 },
		{ 160, 66, 4, 1.18 },
		{ 125, 51, -1, 0.89 },
		{ 185, -10, 0, 1.33 },
		{ 115, 70, 0, 0.82 },
		{ 155, -20, 0, 1.08 },
		{ 200, 17, 0, 1.17 },
		{ 123, 23, 3, 1.04 },
		{ 187, 74, 0, 1.15 },
		{ 175, 44, 0, 0.8 },
		{ 144, 47, 1, 0.9 },
	})
	grove("Foxfire Hollow", { -190, -110, 55, 145 }, -155, 81, 1.35, 1, {
		{ -120, 63, 4, 1.25 },
		{ -187, 62, 2, 1.42 },
		{ -137, 116, 1, 1.09 },
		{ -174, 134, -1, 1.1 },
		{ -115, 90, 0, 1.3 },
		{ -188, 93, 0, 1.05 },
		{ -146, 142, 0, 1.08 },
		{ -119, 138, 0, 0.86 },
		{ -131, 93, 5, 0.94 },
		{ -160, 59, 0, 0.85 },
	})
	grove("Kingfisher Steps", { -165, -100, -130, -75 }, -123, -110, 2.66, -1, {
		{ -160, -126, 6, 1.27 },
		{ -107, -79, 4, 1.22 },
		{ -160, -78, 1, 1.04 },
		{ -138, -83, 0, 1.24 },
		{ -105, -126, 0, 1.12 },
		{ -144, -113, 0, 0.98 },
		{ -116, -93, -1, 0.73 },
	})
	assert(stats.parts <= 550, "Grove budget exceeded")
	root:SetAttribute("AuthoredPartCount", stats.parts)
	root:SetAttribute("JumpRoutes", #stats.staircases)
	root.Parent = parent
	return stats
end
