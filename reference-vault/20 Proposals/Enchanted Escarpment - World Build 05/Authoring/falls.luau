-- Build 05 | The Seventeenth Bell
-- The original torch-crossing footage at 04:28–04:40 informs the palette,
-- not a literal copy: a warm enclave reached behind a cold split spillway.
-- Bake once in Edit. All moving pieces are cosmetic; the path stays solid.
return function(parent)
	local V, C, A, H = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex
	local cs = game:GetService("CollectionService")
	local rnd = Random.new(1701640)
	local root = Instance.new("Model")
	root.Name = "The Seventeenth Bell"
	local function group(name)
		local m = Instance.new("Model")
		m.Name = name
		m.Parent = root
		return m
	end
	local path = group("Riverside approaches")
	local cliff = group("Broken spillway")
	local water = group("Starlace Falls")
	local crypt = group("The keeper's gallery")
	local count = 0
	local function p(g, n, x, y, z, w, h, d, col, mat, solid, alpha, rot)
		local a = Instance.new("Part")
		a.Name = n
		a.Size = V(w, h, d)
		a.CFrame = C(x, y, z) * (rot or C())
		a.Anchored = true
		a.Material = Enum.Material[mat]
		a.Color = H(col)
		a.CanCollide = solid == true
		a.CanTouch = false
		a.CanQuery = solid == true
		a.Transparency = alpha or 0
		a.CastShadow = not alpha or alpha < 0.1
		a.TopSurface = Enum.SurfaceType.Smooth
		a.BottomSurface = Enum.SurfaceType.Smooth
		a.Parent = g
		count += 1
		return a
	end
	local function lamp(part, color, range, power)
		local l = Instance.new("PointLight")
		l.Brightness = power
		l.Range = range
		l.Color = H(color)
		l.Shadows = false
		l.Parent = part
	end
	local function fleck(x, y, z, r)
		local s = p(path, "Lure", x, y, z, 0.19, 0.19, 0.19, "FFD782", "Neon", false, 0.12)
		s.Shape = Enum.PartType.Ball
		s:SetAttribute("Radius", r)
		cs:AddTag(s, "CC05Glow")
	end

	-- Two banks, one continuous 11-stud ledge. No teleports or thin
	-- invisible floor. Lane centerlines x=+/-43, transverse z=-205.
	p(path, "Undercut walk", 0, -3.5, -205.5, 98, 11, 11, "887356", "Cobblestone", true)
	for _, s in ipairs({ -1, 1 }) do
		p(path, "Quarried approach", s * 43, -3.6, -180.5, 12, 11.2, 39, "846951", "Rock", true)
		p(path, "Flagged shore", s * 43, 1.56, -180.5, 11.9, 0.89, 38.89, "A08A69", "Ground", false)
		for i = 1, 6 do
			local x = 43 * s + 1.24 * math.sin(i * 0.8) * s
			local a = p(
				path,
				"Worn apricot sett",
				x,
				2.022,
				-159.5 - i * 6.2,
				0.07,
				1.43,
				2.11,
				"CC916D",
				"Limestone",
				false,
				nil,
				A(0, i, math.pi / 2)
			)
			a.Shape = Enum.PartType.Cylinder
		end
		for i = 1, 4 do
			local u = 40.6 * s - s * (i - 1) * 9.55
			p(path, "Hand-set ochre sill", u, 2.01, -201.17, 9.1, 0.16, 1.45, "AB8C66", "Limestone", false)
			p(
				path,
				"Wet rock spur",
				u,
				-2.98,
				-199.23,
				6.5,
				5.88,
				3.75,
				"665A4D",
				"Slate",
				true,
				nil,
				A(0, s * (0.05 * i), 0)
			)
		end
		fleck(41.5 * s, 4.3, -186, 1.45)
		fleck(40.1 * s, 5.9, -197.8, 1.10)
		fleck(30 * s, 4.1, -205, 1.24)
		fleck(15 * s, 4.15, -204.3, 1.21)
	end
	-- One red cap above the stones hints at the path, never an interactable.
	p(
		path,
		"Spillway toadstool",
		38.75,
		3.11,
		-179,
		0.79,
		2.26,
		0.84,
		"F4D585",
		"SmoothPlastic",
		false,
		nil,
		A(0, 0, -0.09)
	)
	local cap = p(path, "Spotted red", 38.89, 4.34, -179, 3.47, 1.89, 3.36, "BE3B23", "SmoothPlastic", false)
	cap.Shape = Enum.PartType.Ball
	for i = 1, 5 do
		local t = i * math.pi * 0.4
		local spot = p(
			path,
			"Cap freckles",
			38.89 + 1.33 * math.sin(t),
			4.88,
			-179 + 1.28 * math.cos(t),
			0.43,
			0.27,
			0.44,
			"FFE9BC",
			"SmoothPlastic",
			false
		)
		spot.Shape = Enum.PartType.Ball
	end
	p(crypt, "Warm stone hearth", 0, -3.3, -220, 32, 10.6, 18, "765333", "Sandstone", true)
	p(crypt, "Amber back", 0, 6.4, -227.5, 32, 18.2, 3, "88592F", "Cobblestone", true)
	-- Clear z=-200..-211, x=-49..49 and at least 8 studs overhead.
	for _, s in ipairs({ -1, 1 }) do
		p(cliff, "Cavern shoulder", s * 32, 6.9, -220, 34, 24.2, 18, "674A37", "Rock", true)
		p(crypt, "Warm stone jamb", s * 10.33, 8.4, -212, 9.34, 13.8, 2, "94673B", "Sandstone", true)
		p(
			crypt,
			"Hammered arch haunch",
			s * 5.35,
			13.05,
			-211.55,
			4.85,
			2.94,
			2.65,
			"AB7F4F",
			"Sandstone",
			true,
			nil,
			A(0, 0, s * -0.58)
		)
		for j = 1, 5 do
			local u = 7.5 + j * 7.92
			local t = p(
				path,
				"Curved gallery stratum",
				u * s,
				14.44 - rnd:NextNumber(0.04, 1),
				-210.91,
				7.65,
				5.34,
				3.45,
				({ "785843", "715546", "805F48" })[j % 3 + 1],
				"Rock",
				true,
				nil,
				A(0.05, rnd:NextNumber(-0.15, 0.15), s * 0.17)
			)
			if j == 1 or j == 4 then
				lamp(t, "FCD798", 22, 1.20)
			end
		end
	end
	-- A notch on either side of the curtain leaves a daylight slot over
	-- the approaches. Span embeds into the land to avoid a floating top.
	p(cliff, "Ceiling of the spring", 0, 19, -214, 98, 8, 30, "574237", "Rock", true)
	p(cliff, "West fork", -30.4, 44.2, -215.4, 37.2, 46.4, 27.2, "614C41", "Slate", true)
	p(cliff, "Central conduit", 6.3, 55.05, -215, 38.2, 67.9, 28, "59423A", "Rock", true)
	p(cliff, "East buttress", 37.05, 48.8, -215.51, 23.9, 54.6, 26.98, "614D42", "Rock", true)
	p(cliff, "Winding upper shelf", 6.31, 89.42, -216.2, 38.7, 1, 25.6, "496B37", "Grass", true)
	local crags = {
		-- x,z,width,depth,crown,twist ; keep |x|=38..49 clear of posts.
		{ -34.4, -195.8, 5, 12, 70, 0.13 },
		{ -32.3, -190.45, 6.8, 8.3, 24, -0.23 },
		{ -14.8, -197, 5.3, 10.1, 72.2, -0.03 },
		{ -13.5, -192.8, 6.6, 7.2, 25.8, 0.25 },
		{ 28.6, -196.6, 6.6, 10.6, 82.1, -0.17 },
		{ 32.3, -191.15, 8.5, 10.0, 57.5, 0.18 },
		{ 30, -184.8, 7.1, 8.1, 18.2, 0.14 },
		{ -44.8, -214.1, 11.3, 18.9, 88, 0.025 },
		{ -37, -218.9, 11.8, 15.8, 98, -0.05 },
		{ -27.5, -222, 11.7, 13.8, 106, 0.01 },
		{ -19.3, -222.2, 6.8, 11.8, 98, 0.08 },
		{ 33.3, -219.1, 13.5, 16.3, 101, 0.1 },
		{ 43, -216, 12.63, 23.2, 111, -0.02 },
	}
	for i, r in ipairs(crags) do
		local x, z, w, d, yt, ang = table.unpack(r)
		local bottom = i <= 7 and -10 or 18
		local rot = A(0, ang, 0)
		local h = yt - bottom
		p(
			cliff,
			"Split basalt",
			x,
			bottom + 0.5 * h,
			z,
			w,
			h,
			d,
			({ "705140", "745541", "674F42", "5F493F" })[i % 4 + 1],
			"Rock",
			true,
			nil,
			rot
		)
		p(
			cliff,
			"Moss cap",
			x,
			yt + 0.42,
			z,
			w + 0.18,
			0.89,
			d + 0.14,
			({ "638242", "436733", "608141" })[i % 3 + 1],
			"Grass",
			true,
			nil,
			rot
		)
		if i <= 7 then
			p(
				cliff,
				"Shattered stone layer",
				x,
				yt * 0.52,
				z + 0.48,
				w + 0.33,
				1.35,
				d + 1.35,
				"836B51",
				"Slate",
				true,
				nil,
				rot
			)
			p(
				cliff,
				"Overhanging fern",
				x,
				yt - 1.76,
				z + d * 0.49,
				w * 0.43,
				4.35,
				1.23,
				"31563B",
				"Grass",
				false,
				nil,
				rot
			)
			p(
				cliff,
				"Shorter runner",
				x + w * 0.28,
				yt - 1.06,
				z + d * 0.489,
				w * 0.18,
				2.7,
				1.33,
				"4C7535",
				"Grass",
				false,
				nil,
				rot
			)
		end
	end
	-- Split flow: the western seam spills from a lower lip while the
	-- much brighter central fan rolls over a high limestone cornice.
	local function chute(x0, x1, h, n, z)
		local wide = x1 - x0
		local center = (x0 + x1) / 2
		p(cliff, "Stone corbel", center, h - 2.12, z - 6.3, wide + 1.23, 2.85, 12, "75614A", "Slate", true)
		p(water, "Crown current", center, h - 0.45, z - 8.41, wide, 0.98, 17.24, "4CA2B4", "SmoothPlastic", false, 0.16)
		p(
			water,
			"Luminous spray edge",
			center,
			h - 0.7,
			z + 0.08,
			wide + 0.15,
			1.43,
			2.13,
			"94D7D5",
			"SmoothPlastic",
			false,
			0.16,
			nil
		)
		p(
			water,
			"Undertone",
			center,
			(h - 4.8) / 2,
			z - 0.72,
			wide,
			h + 3.64,
			1.6,
			"307E9B",
			"SmoothPlastic",
			false,
			0.20
		)
		local stride = wide / n
		for i = 1, n do
			local x = x0 + (i - 0.5) * stride
			local j = i % 4 + 1
			local dz = 0.42 + 0.43 * math.sin(i * 1.21)
			p(
				water,
				"Cascading braid",
				x,
				(h - 5.05) / 2,
				z + dz,
				stride + 0.09,
				h + 3.8,
				0.85,
				({ "53AFC7", "409AAF", "82CACA", "63B7C4" })[j],
				"SmoothPlastic",
				false,
				0.31
			)
			p(
				water,
				"Crest roil",
				x,
				h - 1.42,
				z + dz + 0.38,
				stride + 0.125,
				2.27 + (i % 3) * 0.48,
				1.01,
				"B2E6DF",
				"SmoothPlastic",
				false,
				0.29,
				A(-0.16, 0.02 * i, 0)
			)
			for k = 1, 2 do
				local length = rnd:NextNumber(3.1, 10.5)
				local top, bottom = h - length * 0.5 - 0.65, length * 0.5 - 4.35
				local pos = (i * 0.3919 + k * 0.5) % 1
				local streak = p(
					water,
					"Flow",
					x + rnd:NextNumber(-0.73, 0.73),
					top - pos * (top - bottom),
					z + dz + 0.55 + (k * 0.05),
					rnd:NextNumber(0.24, 1.1),
					length,
					0.17,
					k == 1 and "C7F1E9" or "97DAD9",
					"SmoothPlastic",
					false,
					0.32
				)
				streak:SetAttribute("Bottom", bottom)
				streak:SetAttribute("Top", top)
				streak:SetAttribute("Period", rnd:NextNumber(1.95, 2.78))
				streak:SetAttribute("Phase", pos)
				cs:AddTag(streak, "CC05Fall")
			end
			local froth = p(
				water,
				"Whitewater",
				x,
				-3.58,
				z + 2.12,
				stride * 1.63,
				rnd:NextNumber(2.1, 3.75),
				rnd:NextNumber(4.35, 6.25),
				"C4E8DE",
				"SmoothPlastic",
				false,
				0.34,
				A(-0.26, 0, 0.22)
			)
			froth.Shape = Enum.PartType.Ball
			if i % 3 == 1 then
				local mist = Instance.new("Smoke")
				mist.Name = "Plunge mist"
				mist.Opacity = 0.18
				mist.RiseVelocity = 2.85
				mist.Size = 6.75
				mist.Color = H("D2F5EF")
				mist.Parent = froth
			end
			p(
				water,
				"Scattered foam",
				x,
				-3.85,
				z + rnd:NextNumber(4.1, 7.95),
				stride * 1.14,
				0.13,
				rnd:NextNumber(0.52, 1.65),
				"BDE7DD",
				"SmoothPlastic",
				false,
				0.45,
				A(0, 0.18 * math.sin(i), 0)
			)
		end
	end
	chute(-30.8, -16.7, 68.7, 5, -197.6)
	chute(-11.96, 25.56, 90.38, 12, -198)
	-- Recessed glowing fissures flank a short, uninterrupted pale deck.
	-- The lights and the 17 are details only: no clicks, awards or teleports.
	p(crypt, "Pale crossing", 0, 1.79, -217.94, 8.4, 0.53, 13.98, "E8D6AE", "Limestone", true)
	p(crypt, "Key block", 0, 14.2, -211.55, 7.9, 1.92, 2.6, "D2A464", "Sandstone", true)
	for _, s in ipairs({ -1, 1 }) do
		p(crypt, "Seam of amber", s * 9.54, 1.96, -219.7, 10.4, 0.135, 13.4, "D3611F", "Neon", false, 0.28)
		for j = 1, 7 do
			local x = s * (5.2 + ((j * 3.77) % 8))
			p(
				crypt,
				"Cold shell",
				x,
				2.02,
				-212.4 - j * 1.78,
				rnd:NextNumber(1.85, 4.25),
				0.21,
				rnd:NextNumber(1.25, 2.65),
				"4D4038",
				"Slate",
				false,
				nil,
				A(0, s * j * 0.42, 0)
			)
		end
		for j = 0, 3 do
			p(crypt, "Ebon post", s * 4, 3.25, -211.4 - 4.16 * j, 0.36, 2.45, 0.36, "302728", "Wood", true)
		end
		for _, y in ipairs({ 2.7, 4.14 }) do
			p(crypt, "Charred pine rail", s * 4, y, -217.69, 0.19, 0.24, 12.5, "292123", "Wood", true)
		end
		local cup = p(
			crypt,
			"Antique brass brazier",
			s * 6.4,
			6.3,
			-222.8,
			1,
			1.87,
			1.87,
			"AD763A",
			"Metal",
			false,
			nil,
			A(0, 0, math.pi / 2)
		)
		cup.Shape = Enum.PartType.Cylinder
		p(crypt, "Torch mount", s * 6.4, 5.45, -224.31, 0.7, 0.85, 3.46, "302729", "Metal", false, nil, A(0.29, 0, 0))
		local flame = Instance.new("Fire")
		flame.Heat = 3
		flame.Size = 2.55
		flame.Color = H("FFB13C")
		flame.SecondaryColor = H("D75B20")
		flame.Parent = cup
		lamp(cup, "FFC976", 16, 1.64)
		fleck(7.15 * s, 5.4, -218.21, 1.3)
	end
	local function rondel(z, d, col, mat)
		local a = p(crypt, "Keeper's seal", 0, 8.1, z, 0.44, d, d, col, mat, false, nil, A(0, math.pi / 2, 0))
		a.Shape = Enum.PartType.Cylinder
		return a
	end
	rondel(-225.66, 9.74, "75472B", "Wood")
	rondel(-225.34, 9.25, "CB8D38", "Metal")
	rondel(-225.02, 8.5, "284A48", "SmoothPlastic")
	for j = 0, 11 do
		local t = j * math.pi / 6
		p(
			crypt,
			"Hour notch",
			3.58 * math.sin(t),
			8.1 + 3.58 * math.cos(t),
			-224.72,
			0.23,
			j % 3 == 0 and 0.87 or 0.46,
			0.185,
			"EBB659",
			"Metal",
			false,
			nil,
			A(0, 0, -t)
		)
	end
	local function gild(x, h, w, t, r)
		p(crypt, "Seventeenth", x, 8.1 + h, -224.62, w, t, 0.32, "F9D590", "SmoothPlastic", false, nil, A(0, 0, r or 0))
	end
	gild(-1.04, 0, 0.53, 3.54)
	gild(-1.38, 1.31, 1.22, 0.49, 0.6)
	gild(-1.01, -1.66, 1.63, 0.46)
	gild(1.09, 1.57, 2.11, 0.52)
	gild(1.23, -0.04, 0.54, 3.74, -0.38)
	local glint =
		p(crypt, "Coin glint", 0, 12.87, -223.48, 0.37, 0.37, 0.37, "FFDD90", "Neon", false, 0.14, A(0, 0, math.pi / 4))
	lamp(glint, "FFE6AA", 13, 1.02)
	root:SetAttribute("Parts", count)
	root.Parent = parent
	return root
end
