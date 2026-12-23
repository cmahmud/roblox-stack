-- World 06 • The Red Hart and the lost aqueduct. Original, local primitives only.
-- 2017 owner video 08:31 and 09:36: red roof over twin arches and round, roofed well.
-- v1 entry: x=127,z=250 -> 127,275 -> 150,307 -> 150,330 -> 182,330 -> 182,384.
return function(parent)
	local V, C, A, H = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex
	local tag = game:GetService("CollectionService")
	local root = Instance.new("Model")
	root.Name = "Red Hart • Mosswell"
	assert(not parent:FindFirstChild(root.Name), "Red Hart already installed")
	local level, total, animated = root, 0, 0
	local function section(n)
		level = Instance.new("Model")
		level.Name = n
		level.Parent = root
	end
	local wood, slate, tile, stone, metal, flat = "Wood", "Slate", "WoodPlanks", "Cobblestone", "Metal", "SmoothPlastic"
	local walnut, oak, cider, fir, cream, bark, amber, gold, red, burgundy, ash, moss, iron =
		"543126",
		"925336",
		"C58045",
		"246051",
		"EEC07D",
		"754334",
		"FFCD70",
		"D79C4E",
		"AC3A31",
		"712A29",
		"695959",
		"658442",
		"473F43"
	local function block(n, cf, s, c, m, solid)
		local b = Instance.new("Part")
		b.Name = n
		b.CFrame = cf
		b.Size = s
		b.Color = H(c)
		b.Material = Enum.Material[m]
		b.Anchored = true
		b.CanCollide = solid == true
		b.CanTouch = false
		b.CanQuery = b.CanCollide
		b.TopSurface = Enum.SurfaceType.Smooth
		b.BottomSurface = Enum.SurfaceType.Smooth
		b.Parent = level
		total = total + 1
		return b
	end
	local function p(n, x, y, z, w, h, d, c, m, solid, r)
		return block(n, C(x, y, z) * (r or C()), V(w, h, d), c, m, solid)
	end
	local function rail(n, a, b, w, h, c, m, solid)
		return block(n, CFrame.lookAt((a + b) * 0.5, b), V(w, h, (b - a).Magnitude + 0.065), c, m, solid)
	end
	local function disk(n, x, y, z, d, h, c, m, solid)
		local t = p(n, x, y, z, h, d, d, c, m, solid, A(0, 0, math.pi * 0.5))
		t.Shape = Enum.PartType.Cylinder
		return t
	end
	local function light(t, range, amount, c)
		local l = Instance.new("PointLight")
		l.Color = H(c)
		l.Range = range
		l.Brightness = amount
		l.Shadows = false
		l.Parent = t
	end
	local function motion(t, name, a)
		for k, v in pairs(a) do
			t:SetAttribute(k, v)
		end
		tag:AddTag(t, "CC05" .. name)
		animated = animated + 1
	end
	local function swing(t, x, y, z)
		motion(t, "Sway", { Center = V(x, y, z), Period = 5.1, Phase = x * 0.02, Amplitude = 0.076 })
	end
	local function lantern(x, y, z, drop)
		local base = y - drop
		local function piece(n, dy, w, h, c, m)
			local t = p(n, x, base + dy, z, w, h, w, c, m)
			swing(t, x, y, z)
			return t
		end
		piece("Lamp chain", drop * 0.5, 0.115, drop, iron, metal)
		piece("Copper crown", 0, 1.34, 0.32, bark, metal)
		local lens = piece("Golden panes", -0.78, 0.89, 1.31, amber, "Neon")
		lens.Transparency = 0.16
		light(lens, 13, 0.73, "FFBC70")
		piece("Lamp cup", -1.52, 1.17, 0.22, walnut, metal)
	end
	section("01 • The cider road")
	disk("Doorstep", 150, 20.1, 307, 13.5, 8.89, "A57652", stone, true)
	p("Stoop", 150, 21.52, 312.5, 40, 5.6, 11.5, "876C58", stone, true)
	p("Runners", 150, 24.30, 312.5, 40, 0.59, 11.5, oak, tile, true)
	p("Porch edge", 150, 23.8, 306.9, 40.2, 1.3, 0.48, walnut, wood)
	p("Loam lane", 175.4, 22.17, 313, 12, 4.67, 8.5, "B48A59", stone, true)
	p("Well road", 182, 22.12, 343, 9.5, 4.75, 67, "B78C5D", stone, true)
	p("East step", 173.8, 22.36, 330, 8.8, 4.34, 9.35, "936D51", stone, true)
	p("Second flight", 170.8, 24.29, 330, 2.35, 0.48, 9, oak, tile, true)
	for _, a in ipairs({ { 120.6, 19.6, 268 }, { 147, 22.25, 289 }, { 187.9, 24, 340 }, { 176, 24, 363 } }) do
		local x, y, z = table.unpack(a)
		p("Road cairn", x, (y - 3.1) / 2, z, 1.9, y + 4.9, 1.9, ash, slate, true)
		p("Hook post", x, y + 3.4, z, 0.65, 6.6, 0.61, walnut, wood, true)
		p("Lamp bracket", x, y + 6.6, z - 1, 1, 0.49, 3.6, oak, wood)
		lantern(x, y + 6.57, z - 2.35, 1.25)
	end
	section("02 • Gabled common room")
	p("Foundation", 150, 20.07, 334, 40, 8.16, 32, "88634E", stone, true)
	p("Wide pine boards", 150, 24.19, 334, 40, 0.82, 32, "AD6D40", tile, true)
	-- Open front and side passages. Framed glazed sections have a real view from inside.
	local function wall(cf, length, door, window)
		local function at(n, x, y, z, w, h, d, c, m, solid)
			return block(n, cf * C(x, y, z), V(w, h, d), c, m, solid)
		end
		if door then
			at("Head of door", 0, 11.5, 0, length, 3, 1.36, cream, tile, true)
			at("Boxed oak lintel", 0, 10.26, 0, length + 0.25, 0.98, 1.86, walnut, wood, true)
		elseif window then
			at("Lower panelling", 0, 1.49, 0, length, 2.98, 1.26, "975B38", tile, true)
			at("Upper panelling", 0, 11.16, 0, length, 3.68, 1.26, cream, tile, true)
			local sides = (length - 7) * 0.5
			for _, s in ipairs({ -1, 1 }) do
				at("Tongue and groove", s * (3.5 + sides * 0.5), 6.15, 0, sides, 6.34, 1.26, cream, tile, true)
				at("Glazed surround", s * 3.45, 6.13, 0, 0.52, 6.42, 1.43, bark, wood)
			end
			local glass = at("Old honey glass", 0, 6.16, 0, 6.7, 6.35, 0.28, "FFC565", flat, true)
			glass.Transparency = 0.44
			glass.CastShadow = false
			at("Vertical mullion", 0, 6.1, 0, 0.26, 6.11, 0.69, walnut, wood)
			at("Cross mullion", 0, 6.64, 0, 6.7, 0.31, 0.69, walnut, wood)
			at("Deep sill", 0, 3.05, 0, 8, 0.59, 2.01, walnut, wood)
			at("Casement head", 0, 9.26, 0, 7.8, 0.45, 1.62, walnut, wood)
		else
			at("Planked wall", 0, 6.50, 0, length, 13, 1.26, "D3A76F", tile, true)
		end
		at("Lintel", 0, 12.82, 0, length, 1.15, 1.75, walnut, wood, true)
	end
	for _, s in ipairs({ -1, 1 }) do
		wall(C(150 + s * 12.5, 24.6, 318.55), 15, false, true)
		wall(C(150 + s * 12.5, 24.6, 349.45), 15, false, true)
		for _, x in ipairs({ 130.7, 145.05, 154.95, 169.3 }) do
			p("Half timber post", x, 31.16, 334 + 15.45 * s, 1.28, 13.12, 1.78, walnut, wood, true)
		end
	end
	wall(C(150, 24.6, 318.55), 10, true)
	wall(C(150, 24.6, 349.45), 10)
	local function side(x, z, d, door, window)
		wall(C(x, 24.6, z) * A(0, math.pi * 0.5, 0), d, door, window)
	end
	side(130.66, 326.5, 15, false, true)
	side(130.66, 341.5, 15, false, true)
	side(169.34, 322.5, 7)
	side(169.34, 330, 8, true)
	side(169.34, 342, 16, false, true)
	for _, v in ipairs({ { 130.65, 334 }, { 169.34, 326 }, { 169.34, 334 } }) do
		p("Beam", v[1], 31.18, v[2], 1.81, 13.35, 1.04, walnut, wood, true)
	end
	-- Stand-open double doors. Edge-on at entry; no invisible portal.
	for _, s in ipairs({ -1, 1 }) do
		local x = 150 + s * 4.94
		p("Open cedar door", x, 29.04, 315.86, 0.48, 8.89, 4.13, fir, tile, true)
		for _, y in ipairs({ 25.34, 32.76 }) do
			p("Forged hinge", x, y, 315.9, 0.65, 0.49, 4.02, iron, metal)
		end
		p("Knob", x, 28.8, 314.26, 0.89, 0.37, 0.34, gold, metal)
	end
	-- Red clay shingle planes, broken up by course edges, masonry and raised verge boards.
	for _, s in ipairs({ -1, 1 }) do
		local x = 150 + 11.5 * s
		local slope = A(0, 0, -s * math.atan(14 / 23))
		local len = math.sqrt(23 * 23 + 14 * 14)
		local f = C(x, 43.4, 334) * slope
		block("Red clay roof", f, V(len + 0.45, 1.38, 37.8), s < 0 and red or "A5352C", tile, true)
		for i = -4, 4 do
			block(
				"Shingle courses",
				f * C(i * 2.88, 0.67, 0),
				V(0.26, 0.23, 37.95),
				i % 2 == 0 and "812D2B" or "953026",
				wood
			)
		end
		for _, z in ipairs({ 315.05, 352.95 }) do
			p("Verge board", x, 43.38, z, len + 1.1, 1.71, 1.15, walnut, wood, false, slope)
			local dz = z < 330 and -0.62 or 0.62
			p("Golden fillet", x, 43.42, z + dz, len + 0.71, 0.31, 0.19, cider, wood, false, slope)
		end
		p("Eaves", 150 + 22.6 * s, 36.03, 334, 1.5, 1.36, 38.25, walnut, wood, false)
		for _, z in ipairs({ 318.55, 349.45 }) do
			rail("Cross brace", V(150, 37.75, z), V(150 + 9.7 * s, 43.58, z), 1.8, 1.1, walnut, wood)
		end
	end
	p("Ridge beam", 150, 50.55, 334, 1.59, 1.21, 39.5, burgundy, wood)
	for _, z in ipairs({ 318.55, 349.45 }) do
		for i = 0, 9 do
			p("Gable planks", 150, 38.16 + i * 1.23, z, 38.78 - i * 3.94, 1.25, 1.17, "CA8449", wood, true)
		end
		p("King post", 150, 43, z, 1.27, 12.9, 1.99, walnut, wood, true)
	end
	for _, z in ipairs({ 324, 343 }) do
		p("Exposed tie", 150, 36.75, z, 39, 1, 1.1, walnut, wood)
		for _, s in ipairs({ -1, 1 }) do
			rail("Mortised knee", V(150 + s * 18.7, 32.87, z), V(150 + s * 14.4, 36.57, z), 1, 1, walnut, wood)
		end
	end
	-- Shingled porch with timber knee braces, open on the right for the well road.
	local slope = A(-math.atan(3.5 / 12.6), 0, 0)
	p("Shelter roof", 150, 35.68, 312.1, 42.6, 1.02, 13.15, burgundy, tile, true, slope)
	p("Front beam", 150, 33.52, 306.06, 42.9, 1.01, 0.89, walnut, wood)
	for _, x in ipairs({ 131, 143.5, 156.5, 169 }) do
		p("Step footing", x, 24.99, 307.79, 2.07, 2.17, 2.06, ash, stone, true)
		p("Bracket column", x, 29.67, 307.79, 1.16, 8.69, 1.16, walnut, wood, true)
		p("Tie", x, 33.33, 312, 1.05, 0.99, 12.14, walnut, wood)
		rail("Porch brace", V(x, 30.6, 307.8), V(x, 33.26, 310.78), 0.75, 0.76, oak, wood)
	end
	-- Woodcut heart over the threshold.
	p("Diamond cartouche", 150, 42.4, 317.38, 5.45, 5.45, 0.76, fir, wood, false, A(0, 0, math.pi / 4))
	for _, s in ipairs({ -1, 1 }) do
		rail("Stag sigil", V(150, 41, 316.89), V(150 + 1.39 * s, 43.84, 316.89), 0.43, 0.43, gold, metal)
		rail("Stag tines", V(150 + 0.66 * s, 42.21, 316.89), V(150 + 2 * s, 42.9, 316.89), 0.42, 0.36, gold, metal)
		lantern(150 + 9.26 * s, 34.5, 307.77, 2)
	end

	section("03 • The keeper’s hearth")
	p("Woven runner", 150, 24.63, 330.2, 8, 0.07, 21.7, burgundy, "Fabric")
	for _, s in ipairs({ -1, 1 }) do
		p("Saffron edge", 150 + 3.58 * s, 24.68, 330.2, 0.14, 0.04, 21.55, gold, "Fabric")
		p("Hearth cheek", 150 + s * 4.05, 28.06, 346.3, 1.69, 6.94, 4.75, "9A7462", stone, true)
		p("Hearth support", 150 + s * 3.95, 30.54, 343.79, 1.25, 0.86, 1.14, bark, wood)
		p(
			"Log",
			150 + s * 0.06,
			25.71,
			345.4 + s * 0.62,
			5.34,
			0.66,
			0.85,
			"673728",
			wood,
			false,
			A(0.01, 0.07 * s, 0.045 * s)
		)
		lantern(150 + 11.3 * s, 36.53, 324, 2.46)
	end
	p("Hearth", 150, 24.89, 345.49, 12, 0.66, 6.71, ash, slate, true)
	p("Coal-black firebox", 150, 28.35, 347.94, 7.3, 6.46, 1.92, "32272C", slate, true)
	p("Lintel", 150, 31.03, 346.13, 9.64, 1.16, 4.92, ash, stone, true)
	p("Mantel", 150, 31.68, 345.86, 11.38, 0.74, 5.75, walnut, wood, true)
	p("Flue", 150, 35.5, 346.53, 7, 7.29, 4.44, "916D58", stone, true)
	p("Chimney", 150, 45.26, 346.6, 4.58, 17.39, 3.62, "9C7260", stone, true)
	p("Cap", 150, 54.18, 346.6, 5.33, 0.65, 4.27, ash, slate, true)
	local top = p("Pot", 150, 55.03, 346.6, 2.59, 1.26, 2.59, burgundy, "Brick", true)
	local smoke = Instance.new("Smoke")
	smoke.Color = H("C3AFAC")
	smoke.Opacity = 0.13
	smoke.RiseVelocity = 3.1
	smoke.Size = 3.45
	smoke.Parent = top
	local bed = p("Coals", 150, 25.96, 345.25, 3.49, 0.21, 1.29, "F76828", "Neon")
	local fire = Instance.new("Fire")
	fire.Color = H("FFCC6E")
	fire.SecondaryColor = H("EF5926")
	fire.Size = 5.83
	fire.Heat = 4.62
	fire.Parent = bed
	light(bed, 18, 1.79, "FF9840")
	for i = 1, 6 do
		local q = p("Ember", 148.4 + (i % 4) * 1.03, 26.31 + 0.46 * i, 345.09, 0.13, 0.19, 0.13, amber, "Neon")
		motion(q, "Glow", { Period = 1.45 + i * 0.28, Radius = 0.63 })
	end
	-- Coffee table with paired cushioned settles. Aisle stays open to x169,z330.
	for _, s in ipairs({ -1, 1 }) do
		local x = 150 + 8.45 * s
		p("Settle", x, 25.41, 338, 3.68, 1.64, 7.7, bark, wood, true)
		p("Green velvet", x, 26.36, 338, 3.45, 0.46, 7.22, fir, "Fabric", true)
		p("Upholstered back", x + s * 1.61, 27.03, 338, 0.69, 3.03, 7.69, "275248", "Fabric", true)
		for _, i in ipairs({ -1, 1 }) do
			p("Carved arm", x, 26.61, 338 + 3.63 * i, 3.87, 1.34, 0.51, oak, wood, true)
		end
		p(
			"Cushion",
			x + s * 0.63,
			27.28,
			339.69,
			0.95,
			1.51,
			1.8,
			s == -1 and gold or red,
			"Fabric",
			false,
			A(0.17, 0.25 * s, 0.33 * s)
		)
		p("Cider table pedestal", x + s * 4, 25.69, 337, 1.45, 2.31, 1.55, walnut, wood, true)
		p("Cider table", x + s * 4, 26.92, 337, 3.27, 0.42, 3.27, cider, tile, true)
		disk("Cup", x + s * 4.18, 27.53, 337, 0.89, 0.8, cream, flat)
		disk("Cider", x + s * 4.18, 27.94, 337, 0.71, 0.04, bark, flat)
	end
	local function bench(x, z)
		p("Bench", x, 26.56, z, 2.46, 0.45, 7.46, oak, tile, true)
		for _, s in ipairs({ -1, 1 }) do
			p("Bench mortise", x, 25.47, z + s * 2.56, 2.19, 1.83, 0.54, walnut, wood, true)
		end
	end
	bench(135.3, 325)
	bench(143.38, 325)
	p("Trestle top", 139.28, 27.5, 325, 4.86, 0.55, 8.08, cider, tile, true)
	for _, s in ipairs({ -1, 1 }) do
		p("Trestle", 139.28, 25.94, 325 + s * 2.79, 3.91, 2.69, 0.61, walnut, wood, true)
	end
	for i = 1, 3 do
		disk("Plate", 139.17 + (i % 2 == 0 and -1 or 1), 27.88, 320.94 + 2 * i, 1.72, 0.19, cream, flat)
		p(
			"Bread",
			139.17 + (i % 2 == 0 and -1 or 1),
			28.2,
			320.94 + 2 * i,
			0.94,
			0.52,
			1.16,
			"CC7A32",
			flat,
			false,
			A(0, 0.3 * i, 0)
		)
	end
	-- Bonnet-topped shelf with leather-bound books.
	p("Shelf back", 159.86, 28.54, 319.53, 8.82, 7.83, 0.56, bark, wood, true)
	for _, s in ipairs({ -1, 1 }) do
		p("Shelf upright", 159.86 + s * 4.28, 28.54, 320, 0.46, 7.83, 1.6, walnut, wood, true)
	end
	for j = 0, 3 do
		local y = 24.93 + j * 2.49
		p("Shelf", 159.86, y, 320.13, 9.1, 0.34, 1.96, oak, wood, true)
		if j < 3 then
			for i = 1, 7 do
				local h = 1.16 + ((j * 3 + i) % 4) * 0.27
				local covers = { burgundy, fir, gold, bark, "37546A", "99412B" }
				p(
					"Clothbound journal",
					155.96 + i * 0.96,
					y + 0.17 + h * 0.5,
					320.32,
					0.83,
					h,
					1.18,
					covers[(j * 2 + i) % 6 + 1],
					flat
				)
			end
		end
	end
	-- Exterior split logs and a stout bench either side of the door.
	bench(134.5, 312.61)
	for j = 0, 2 do
		for i = 0, 3 - j do
			local log = p(
				"Beech billets",
				161.46 + i * 1.25 + j * 0.62,
				25.21 + j * 1.07,
				315.64,
				3.46,
				1.29,
				1.29,
				walnut,
				wood,
				false,
				A(0, math.pi / 2, 0)
			)
			log.Shape = Enum.PartType.Cylinder
			p(
				"Split end grain",
				log.Position.X,
				log.Position.Y,
				313.88,
				0.13,
				1,
				1,
				cider,
				wood,
				false,
				A(0, math.pi / 2, 0)
			).Shape =
				Enum.PartType.Cylinder
		end
	end
	section("04 • The lost aqueduct")
	-- Reinterprets the roofed twin span above the falls, now crossing a dry court.
	p("Arcade bed", 177, 22.01, 383, 42, 4.91, 27, "AB875F", stone, true)
	p("West foot", 159.75, 22, 389, 8.6, 5.14, 8.89, "AE8359", stone, true)
	for _, x in ipairs({ 158, 174, 190 }) do
		p("Pier", x, 29.3, 375, 3.54, 11.4, 4.67, "C49770", stone, true)
		p("Battered buttress", x, 25.96, 375, 4.93, 3.6, 5.96, "98715B", slate, true)
		p("Spring stone", x, 34.85, 375, 4.61, 1.01, 5.26, "E1BC84", slate, true)
	end
	for _, x in ipairs({ 166, 182 }) do
		for j = 0, 10 do
			local a = (j + 0.5) * math.pi / 11
			local stoneColor = j == 5 and "E9BE69" or j % 2 == 0 and "B7896E" or "D0A379"
			p(
				"Voussoir",
				x + 8 * math.cos(a),
				35.16 + 8 * math.sin(a),
				375,
				3.49,
				2.35,
				j == 5 and 5.58 or 4.67,
				stoneColor,
				slate,
				true,
				A(0, 0, a)
			)
		end
	end
	-- Remnant barrel of wine tiles over the intact eastern span.
	for _, x in ipairs({ 174, 190 }) do
		p("Spandrel", x, 39.59, 375, 4.05, 8, 4.34, "BB8455", stone, true)
		p("Punched stone", x, 40.97, 372.68, 2.02, 2.02, 0.42, ash, slate, false, A(0, 0, math.pi / 4))
	end
	p("Broken springer", 158, 36.24, 375, 3.4, 2.29, 4.29, "A3795B", stone, true)
	p("Span cap", 181.61, 44.8, 375, 21.58, 1.68, 5.4, "DAAE73", slate, true)
	for _, a in ipairs({ { -3, 177.7 }, { 0, 182.8 }, { 3, 187.9 } }) do
		p("Arcade window", a[2], 47.1, 375, 1.02, 3.1, 4.32, "CF9E68", stone, true)
	end
	p("Tile seat", 181.91, 48.78, 375, 19.83, 1.14, 5.87, walnut, wood, true)
	for j = -2, 2 do
		local a = j * math.pi / 5
		p(
			"Barrel tile roof",
			181.91,
			48.31 + 2.85 * math.cos(a),
			375 + 2.85 * math.sin(a),
			20.25,
			0.94,
			2.17,
			j % 2 == 0 and red or burgundy,
			tile,
			true,
			A(a, 0, 0)
		)
	end
	for _, x in ipairs({ 158, 174, 190 }) do
		local y = x == 158 and 37.61 or 44.76
		for j = 1, 3 do
			p(
				"Ivy",
				x + j * 0.62 - 1.3,
				y - 1.19 * j,
				372.47,
				0.67,
				2.53 * j,
				0.34,
				moss,
				flat,
				false,
				A(0, 0.21, 0.07 * j)
			)
		end
	end
	for k = 1, 6 do
		local x = 162 + (k % 3) * 3.74
		local z = 367 - math.floor((k - 1) / 3) * 3.11
		p(
			"Fallen arch blocks",
			x,
			24.26,
			z,
			3.7,
			2.03,
			3.38,
			k % 2 == 1 and "AF8059" or "B39277",
			stone,
			true,
			A(0.21 * k, 0.78 * k, 0.28)
		)
		p("Slipped tile", x + 0.29, 25.38, z, 2.82, 0.59, 2.36, red, tile, false, A(0.19, 0.78 * k, 0.3))
	end

	section("05 • Mosswell")
	local x, z = 190, 388.8
	disk("Well court", x, 22.03, z, 16.42, 5.02, "DEAC62", slate, true)
	disk("Laid cobble", x, 24.48, z, 14.86, 0.23, "A08166", stone, true)
	for i = 0, 11 do
		local t = i * math.pi / 6
		for j = 0, 1 do
			local a = t + math.pi * j / 12
			p(
				"Well bond",
				x + 3.2 * math.cos(a),
				25.32 + 1.33 * j,
				z + 3.2 * math.sin(a),
				j == 0 and 1.29 or 1.53,
				1.38,
				2.1,
				i % 3 == 0 and "A4876C" or "867364",
				j == 0 and stone or slate,
				true,
				A(0, -a, 0)
			)
		end
	end
	disk("Deep spring", x, 25.8, z, 5.66, 0.53, "22717D", flat, true)
	for k = 1, 2 do
		local ripple = disk("Wishing ring", x, 26.09, z, 2.8, 0.04, "73C9C0", flat)
		ripple.Transparency = 0.59
		motion(ripple, "Ripple", { Period = 4.3, Phase = 0.5 * k })
	end
	for _, s in ipairs({ -1, 1 }) do
		p("Frame", x + s * 3.48, 29.51, z, 0.69, 6.19, 0.9, walnut, wood, true)
		rail("Brace", V(x + s * 3.48, 31.06, z), V(x + s * 1.74, 33, z), 0.49, 0.58, oak, wood)
		p("Well canopy", x, 33, z + 2.03 * s, 9.94, 0.57, 4.95, fir, tile, true, A(s * 0.56, 0, 0))
	end
	p("Ridge", x, 34.28, z, 10.21, 0.72, 0.64, bark, wood)
	p("Winch", x, 30.57, z, 8.78, 0.68, 0.68, cider, wood).Shape = Enum.PartType.Cylinder
	p("Rope", x, 29.25, z, 0.13, 2.6, 0.13, gold, flat)
	local bucket = disk("Copper dipper", x, 27.98, z, 1.34, 1.38, oak, metal)
	local rim = disk("Rim", x, 28.62, z, 1.43, 0.18, gold, metal)
	local inside = disk("Hollow", x, 28.72, z, 1.17, 0.06, walnut, flat)
	for _, t in ipairs({ bucket, rim, inside }) do
		swing(t, x, 29, z)
	end
	for i = 1, 7 do
		local q = p(
			"Mosswell wisp",
			x + math.sin(2 * i) * 4,
			27.64 + math.cos(i),
			z + math.cos(2 * i) * 3.68,
			0.18,
			0.18,
			0.18,
			"9BEBB9",
			"Neon"
		)
		q.Shape = Enum.PartType.Ball
		motion(q, "Glow", { Period = 4 + i * 0.58, Radius = 0.98 })
	end
	-- Scar of the vanished lower arcade and last hearthstone.
	for _, r in ipairs({ { 162, 6 }, { 167, 2.48 }, { 172, 2.02 }, { 177, 3.45 }, { 182, 8.69 } }) do
		local xx, h = r[1], r[2]
		p("Worn ashlar", xx, 23.2 + h / 2, 395, 4.99, h, 3.81, "B38462", stone, true)
		p("Capping moss", xx, 23.36 + h, 395, 5.04, 0.38, 3.96, moss, "Grass")
	end
	p("Canted lintel", 169, 27.65, 394.6, 9.58, 1.16, 2.83, "9E7454", slate, true, A(0.16, 0.04, -0.43))
	p("Reclaimed timber", 178.63, 27.15, 393.37, 1.08, 9.11, 0.93, walnut, wood, true, A(0.19, -0.14, -0.58))
	root.Parent = parent
	return { parts = total, animated = animated, house = "Red Hart", ruin = "Mosswell" }
end
