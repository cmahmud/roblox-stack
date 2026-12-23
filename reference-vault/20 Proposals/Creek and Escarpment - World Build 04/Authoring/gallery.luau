-- Creek & Escarpment, local Build 04. Original construction, not imported assets.
-- Owner reference film 03:39, 03:48, 08:30–31: long nine-light gallery,
-- twin deep undercrofts, red barrel, west dome and east stepped fenestration.
local W, RS = workspace, game:GetService("RunService")
assert(RS:IsStudio() and not RS:IsRunning() and game.PlaceId == 0 and game.GameId == 0, "Local Edit only")
assert(W:GetAttribute("CCWorldBuild") == 4 and not W:FindFirstChild("CCWorld04Gallery"), "Requires clean Build 04")
local V, C, A, H = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex
local root = Instance.new("Model")
root.Name = "CCWorld04Gallery"
local function group(name)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = root
	return m
end
local count, solids = 0, 0
local function part(g, n, at, size, col, material, solid, class)
	local p = Instance.new(class or "Part")
	p.Name = n
	p.Anchored = true
	p.CanCollide = solid == true
	p.CanTouch = false
	p.CanQuery = true
	p.Material = Enum.Material[material or "Sandstone"]
	p.Color = H(col)
	p.Size = size
	p.CFrame = typeof(at) == "Vector3" and C(at) or at
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = g
	count += 1
	if solid then
		solids += 1
	end
	return p
end
local function line(g, n, p1, p2, width, thick, col, material, solid)
	return part(
		g,
		n,
		CFrame.lookAt((p1 + p2) * 0.5, p2),
		V(width, thick, (p1 - p2).Magnitude + 0.035),
		col,
		material,
		solid
	)
end
local function disk(g, n, x, y, z, d, h, col, m)
	local p = part(g, n, C(x, y, z) * A(0, 0, math.pi / 2), V(h, d, d), col, m)
	p.Shape = Enum.PartType.Cylinder
	return p
end
local function light(p, strength, range)
	local l = Instance.new("PointLight")
	l.Color = H("FFD498")
	l.Range = range
	l.Brightness = strength
	l.Shadows = false
	l.Parent = p
end
local ochre, lightStone, sienna, ivory, wood, dark = "CE9050", "E2AC68", "B97940", "F0C68E", "91552F", "67412D"
local under = group("North race • paired arches")
local deck = group("Nine lights • walking gallery")
local canopy = group("Rolled tile vault")
local Z = -49
-- Closed spandrels: mirrored, inverted wedge + vertical infill, not
-- rectangles placed across the passage. The two lee paths stay walkable.
local function arch(g, cx, cz, r, y0, rise, depth, top, pairs, solid)
	local mass = solid and "C8884A" or "CD9457"
	local function pt(side, i)
		local t = i * math.pi / (2 * pairs)
		return cx + side * r * math.cos(t), y0 + rise * math.sin(t)
	end
	for _, side in { -1, 1 } do
		for i = 1, pairs do
			local x0, h0 = pt(side, i - 1)
			local x1, h1 = pt(side, i)
			local m = (x0 + x1) * 0.5
			local d = math.abs(x0 - x1)
			local face = CFrame.fromMatrix(V(m, (h0 + h1) * 0.5, cz), V(0, 0, side), V(0, -1, 0), V(side, 0, 0))
			part(g, "Cut spring", face, V(depth, h1 - h0, d), mass, "Sandstone", solid, "WedgePart")
			if top - h1 > 0.03 then
				part(g, "Spandrel", V(m, (h1 + top) * 0.5, cz), V(d, top - h1, depth), mass, "Sandstone", solid)
			end
			if solid then
				for _, f in { -1, 1 } do
					local z = cz + f * (depth * 0.5 + 0.045)
					line(
						g,
						"Dressed voussoir",
						V(x0, h0, z),
						V(x1, h1, z),
						0.28,
						0.63,
						i % 2 == 0 and lightStone or "E6B479",
						"Limestone"
					)
				end
			end
		end
	end
end
for _, x in { -21.05, 0, 21.05 } do
	local width = x == 0 and 3 or 1.9
	part(under, "Through pier", V(x, 5.75, Z), V(width, 20.5, 7.56), ochre, "Sandstone", true)
	part(under, "Wear course", V(x, -0.85, Z), V(width + 0.42, 2.55, 8.02), "A66B40", "Rock", true)
	part(under, "Springing block", V(x, 5.85, Z), V(width + 0.30, 0.44, 7.91), "D29757", "Limestone")
end
for _, side in { -1, 1 } do
	arch(under, side * 10.8, Z, 9.3, 6, 9.44, 7.56, 16, 5, true)
	for _, f in { -1, 1 } do
		part(under, "Keystone", V(side * 10.8, 15.45, Z + f * 3.9), V(1.12, 1.30, 0.42), ivory, "Limestone")
	end
end
part(deck, "Gallery beam", V(0, 16.30, Z), V(44, 0.60, 7.96), sienna, "Sandstone", true)
part(deck, "Walkable amber causeway", V(0, 16.8, Z), V(44, 0.4, 10.64), "E8B977", "Limestone", true)
for i = 1, 22 do
	local x = -23 + 2 * i
	part(deck, "Scored floor", V(x, 17.008, Z), V(1.968, 0.021, 6.87), i % 2 == 1 and "D19B63" or "D5A46A", "Limestone")
end
for _, f in { -1, 1 } do
	local z = Z + 3.7 * f
	-- The player in the owner’s film at 08:44 can stand on the outer lip beyond the lattice.
	part(deck, "Projecting course", V(0, 16.50, z + 0.91 * f), V(44, 0.21, 1.39), sienna, "Sandstone")
	part(deck, "Pale reveal", V(0, 16.65, z + 1.50 * f), V(44.25, 0.18, 0.33), lightStone, "Limestone")
	for i = 0, 9 do
		local x = -21.6 + i * 4.8
		part(
			deck,
			"Arcade pillar",
			V(x, 20.62, z),
			V(0.8, 7.24, 0.84),
			i % 3 == 0 and ochre or "CF965B",
			"Sandstone",
			true
		)
		part(deck, "Shoe", V(x, 17.24, z), V(1.03, 0.48, 1.1), lightStone, "Limestone")
		part(deck, "Capital", V(x, 21.53, z), V(0.99, 0.24, 0.97), "E3AD72", "Limestone")
		if i < 9 then
			local mid = x + 2.4
			arch(deck, mid, z, 2, 21.64, 2.19, 0.84, 24.24, 3, false)
			for j = 1, 4 do
				part(deck, "Lattice stave", V(x + 0.4 + j * 0.8, 17.92, z), V(0.105, 1.69, 0.13), "89502C", "Wood")
			end
		end
	end
	for i = 0, 2 do
		part(
			deck,
			"Chestnut lattice",
			V(0, 17.33 + i * 0.705, z),
			V(43.3, i == 2 and 0.24 or 0.135, i == 2 and 0.28 or 0.14),
			i == 2 and dark or wood,
			"Wood",
			true
		)
	end
	part(canopy, "Wall plate", V(0, 24.15, z), V(44.60, 0.34, 1.13), "B4723C", "Wood")
	part(canopy, "Eave shadow", V(0, 24.27, Z + f * 4.71), V(45.08, 0.33, 0.39), "833730", "Wood")
end
-- Long continuous warm-red barrel: real hollow interior and visible end hoops.
local function barrel(i, x, r)
	local ang = (i / 11 - 0.5) * math.pi * 0.97
	return V(x, 24.07 + r * math.cos(ang), Z + r * math.sin(ang))
end
for i = 0, 10 do
	line(
		canopy,
		"Burnished roof pan",
		barrel(i, 0, 4.72),
		barrel(i + 1, 0, 4.72),
		45,
		0.36,
		i % 2 == 0 and "AD4936" or "B44D39",
		"SmoothPlastic",
		true
	)
	for _, x in { -22.48, 22.48 } do
		line(canopy, "Folded drip edge", barrel(i, x, 4.72), barrel(i + 1, x, 4.72), 0.32, 0.52, "8B3A2B", "Wood")
	end
end
for _, x in { -14.4, 0, 14.4 } do
	part(canopy, "Rafter", V(x, 24.5, Z), V(0.34, 0.32, 8.90), dark, "Wood")
	part(canopy, "Pendant stem", V(x, 24.02, Z), V(0.12, 0.69, 0.12), dark, "Metal")
	disk(canopy, "Lamp hood", x, 23.62, Z, 0.96, 0.15, dark, "Metal")
	local lens = disk(canopy, "Warm glass", x, 23.23, Z, 0.61, 0.69, "FFDA92", "Neon")
	disk(canopy, "Lamp foot", x, 22.84, Z, 0.75, 0.14, dark, "Metal")
	light(lens, 0.57, 10)
end
-- Northward approach: the two slopes join the same upper level Y17.
-- Main path X +/-38 is a real grass wedge. Broad half-stud limestone
-- treads sit alongside, not a ramp hidden under fake steps or collision walls.
local paths = group("Broken bluff • two ways up each bank")
local function flower(x, y, z)
	disk(paths, "Gold eye", x, y + 0.105, z, 0.34, 0.17, "FFC951", "SmoothPlastic")
	for k = 1, 5 do
		local a = k * math.pi * 0.4
		part(
			paths,
			"Meadow petal",
			C(x + 0.29 * math.sin(a), y + 0.08, z + 0.29 * math.cos(a)) * A(0, a, 0),
			V(0.3, 0.12, 0.4),
			"FFF4D7",
			"SmoothPlastic"
		)
	end
end
local function cap(x, y, z, s)
	disk(paths, "Stem", x, y + 0.52 * s, z, 0.42 * s, 1.04 * s, "FBD39D", "SmoothPlastic")
	disk(paths, "Mushroom gills", x, y + 0.93 * s, z, 1.31 * s, 0.27 * s, "FFCEA1", "SmoothPlastic")
	local c = part(paths, "Red cap", V(x, y + 1.18 * s, z), V(1.49 * s, 0.95 * s, 1.49 * s), "DB4225", "SmoothPlastic")
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = c
end
local function turf(x, y, z, w, h, d)
	part(paths, "Terracotta cut", V(x, y - h * 0.5 - 0.20, z), V(w, h, d), "994F30", "Ground", true)
	part(paths, "Grass shelf", V(x, y - 0.15, z), V(w + 0.03, 0.30, d + 0.02), "367741", "Grass", true)
end
for _, s in { -1, 1 } do
	local function u(x)
		return x * s
	end
	local function ramp(x, za, base, l, rise, w)
		local tilt = math.atan(rise / l)
		local mid = V(x, base + rise * 0.5, za - l * 0.5)
		if base > 1 then
			part(paths, "Underbank", V(x, base * 0.5, za - l * 0.5), V(w, base, l), "924B2E", "Ground", true)
		end
		part(paths, "Sloping bank", C(mid) * A(0, math.pi, 0), V(w, rise, l), "9F5631", "Ground", true, "WedgePart")
		local slab = A(tilt, 0, 0)
		part(
			paths,
			"Green switchback",
			C(mid + V(0, 0.04, 0)) * slab,
			V(w + 0.05, 0.16, math.sqrt(l * l + rise * rise) + 0.04),
			"397739",
			"Grass",
			true
		)
	end
	for k = 0, 1 do
		local za, base = -16 - k * 15, 1 + k * 8
		ramp(u(38.45), za, base, 12, 8, 6.9)
		for j = 1, 16 do
			local h = base + j * 0.5
			part(
				paths,
				"Cut steps",
				V(u(32.56), h * 0.5, za - 0.75 * j + 0.375),
				V(4.88, h, 0.75),
				j % 3 == 0 and "C18B61" or "D7A574",
				"Sandstone",
				true
			)
		end
	end
	turf(u(36.01), 9, -29.50, 11.78, 9, 3)
	turf(u(43.93), 9, -36.05, 3.94, 9, 13.86)
	for _, z in { -29.33, -41.97 } do
		local base = z == -29.33 and 1 or 9
		local cz = z == -29.33 and -28.055 or z
		part(paths, "Climbable face", V(u(43.88), base + 4, cz), V(2, 8, 2), "B5804A", "Wood", true, "TrussPart")
		for _, f in { -1, 1 } do
			part(paths, "Ladder timber", V(u(43.88) + f * 1.23, base + 4, cz + 0.84), V(0.23, 8.13, 0.24), wood, "Wood")
		end
		for j = 1, 8 do
			part(paths, "Ladder tread", V(u(43.88), base + j - 0.25, cz + 1.026), V(2.61, 0.17, 0.24), "D9AF76", "Wood")
		end
	end
	cap(u(44.2), 9, -36.42, 1)
	cap(u(45.2), 9, -36, 0.59)
	flower(u(44.8), 9, -34)
	for j = 0, 10 do
		local x = u(23.8 + 2.58 * j)
		local z = Z + math.sin(j * 0.59) * 0.62
		disk(
			paths,
			"Broken peach paver",
			x,
			17.02,
			z,
			1.29 + 0.55 * math.cos(j * 2),
			0.073,
			j % 3 == 0 and "D68E67" or "E7A06C",
			"Limestone"
		)
		disk(
			paths,
			"Loose chip",
			x + s * 0.65,
			17.02,
			z + 1.1 * math.cos(j),
			0.38 + 0.24 * math.cos(j),
			0.065,
			"CC8858",
			"Sandstone"
		)
	end
	cap(u(25.5), 17, -54.9, 1.28)
	cap(u(26.7), 17, -54.36, 0.7)
	flower(u(27.3), 17, -55.2)
	flower(u(31), 17, -45)
	flower(u(29.7), 17, -44.5)
end
local west = group("Sunward • the weavers’ hall")
local east = group("Moonward • the lamp steps")
-- The lower floors are real north/south passageways. The luminous window
-- strips and the clockwork of the finial are still legible from across the ravine.
local function pane(g, cf, w, h, warmer)
	part(g, "Reveal", cf, V(w + 0.27, h + 0.29, 0.19), warmer and "C78D4C" or "A88155", "Limestone")
	part(g, "Warm pane", cf * C(0, 0, 0.101), V(w, h, 0.085), warmer and "FFD797" or "FFE7BC", "Neon")
	for k = -1, 1 do
		part(
			g,
			"Wood shutter slat",
			cf * C(0, h * k * 0.255, 0.18),
			V(w + 0.03, 0.10, 0.125),
			warmer and "B88653" or "A48566",
			"Wood"
		)
	end
	part(g, "Pale lower sill", cf * C(0, -h * 0.5 - 0.09, 0.12), V(w + 0.49, 0.17, 0.34), "FCDBA0", "Limestone")
end
for _, s in { -1, 1 } do
	local g, x, z = s == -1 and west or east, 56 * s, -58
	local body = s == -1 and "CC9353" or "CCAD84"
	local trim = s == -1 and "F2C785" or "E2CCAA"
	local hw = s == -1 and 8.3 or 7.4
	part(g, "Open ground floor", V(x, 17, z), V(hw * 2 + 0.42, 0.24, 12.4), "C78D5A", "Limestone", true)
	for j = 0, 8 do
		part(
			g,
			"Oak boards",
			V(x, 17.125, z + (j - 4) * 1.225),
			V(hw * 2 - 1.38, 0.045, 1.196),
			j % 3 == 0 and "B37F52" or "C48D5F",
			"Wood"
		)
	end
	-- Leave two sightlines, front to back. The stair can be reached from this porch.
	for _, side in { -1, 1 } do
		part(g, "Side wall", V(x + side * (hw - 0.38), 21.15, z), V(0.76, 8.3, 11.94), body, "Sandstone", true)
		local a = hw - 3.4
		for _, f in { -1, 1 } do
			local cx = x + side * (hw - a / 2)
			local cz = z + f * 5.61
			part(g, "Entry wing", V(cx, 21.15, cz), V(a, 8.3, 0.78), body, "Sandstone", true)
			if f == 1 then
				pane(g, C(cx, 21.38, cz + 0.45), a * 0.58, 4.69, s == -1)
			end
		end
		part(g, "Limestone seat", V(x + side * (hw - 1.75), 18.27, z), V(1.84, 0.41, 5.4), "D39B62", "Wood", true)
		for _, f in { -1, 1 } do
			part(g, "Bench foot", V(x + side * (hw - 1.65), 17.60, z + 2.13 * f), V(1.39, 1.0, 0.33), dark, "Wood")
		end
		for j = -1, 1 do
			pane(g, C(x + side * (hw + 0.06), 21.44, z + 3.49 * j) * A(0, side * math.pi / 2, 0), 2.42, 4.66, s == -1)
		end
		local q = part(g, "Reading lantern", V(x + side * (hw - 0.98), 22, z), V(0.46, 1.45, 1.04), "FFDB97", "Neon")
		light(q, 0.71, 10)
	end
	for _, f in { -1, 1 } do
		part(g, "Lintel", V(x, 24.89, z + f * 5.61), V(7.1, 0.82, 0.8), trim, "Limestone", true)
		for _, side in { -1, 1 } do
			line(
				g,
				"Door haunch",
				V(x + 3.40 * side, 23, z + f * 5.61),
				V(x + 1.6 * side, 24.92, z + f * 5.61),
				0.92,
				0.57,
				trim,
				"Limestone"
			)
		end
	end
	part(g, "Table course", V(x, 25.5, z), V(hw * 2 + 0.94, 0.46, 12.88), trim, "Limestone", true)
	part(g, "Upper hall", V(x, 28.69, z), V(hw * 2, 6.05, 12), body, "Sandstone", true)
	for _, side in { -1, 1 } do
		for j = -1, 1 do
			pane(g, C(x + side * (hw + 0.06), 28.75, z + 3.49 * j) * A(0, side * math.pi / 2, 0), 2.37, 4.57, s == -1)
		end
		for j = -2, 2 do
			pane(
				g,
				C(x + hw * 0.393 * j, 28.75, z + 6.04 * side) * A(0, side == -1 and math.pi or 0, 0),
				hw * 0.269,
				4.59,
				s == -1
			)
		end
	end
	part(g, "Crown stone", V(x, 31.93, z), V(hw * 2 + 0.85, 0.5, 12.75), trim, "Limestone", true)
	if s == -1 then
		disk(g, "Terra cotta lip", x, 32.35, z, 12.37, 0.52, "964435", "SmoothPlastic")
		local ball =
			part(g, "Ochre rotunda cap", V(x, 32.35, z), V(12.08, 12.08, 12.08), "BC523E", "SmoothPlastic", true)
		ball.Shape = Enum.PartType.Ball
		disk(g, "Apex shoe", x, 38.40, z, 0.89, 0.34, "A95529", "Metal")
		disk(g, "Pin", x, 38.92, z, 0.25, 1.15, "E0A044", "Metal")
		-- A distinct striped projecting canvas awning above a usable doorway.
		for j = -7, 7 do
			local cf = C(x + j * 1.105, 24.91, z + 7.16) * A(math.rad(23), 0, 0)
			local clr = j % 2 == 0 and "B93E2D" or "FFE2AC"
			part(g, "Woven cloth", cf, V(1.112, 0.19, 3.73), clr, "Fabric")
			part(g, "Hanging braid", V(x + j * 1.105, 23.82, z + 8.89), V(1.112, 0.79, 0.16), clr, "Fabric")
		end
		for _, f in { -1, 1 } do
			line(
				g,
				"Awning strut",
				V(x + 7.97 * f, 22.32, z + 6),
				V(x + 7.97 * f, 24.1, z + 8.85),
				0.16,
				0.18,
				dark,
				"Wood"
			)
		end
	else
		-- The silhouette steps back in plan and in section, not a duplicate red dome.
		for k = 0, 2 do
			local height = 5.35 + k * 2.12
			local cx = x - 4.49 + 4.46 * k
			local depth = 8.5 - k * 0.68
			part(
				g,
				"Receding turret",
				V(cx, 32.17 + height * 0.5, z),
				V(4.46, height, depth),
				"C4A073",
				"Limestone",
				true
			)
			part(g, "Stepped rim", V(cx, 32.17 + height, z), V(4.83, 0.47, depth + 0.38), "F4D39B", "Limestone")
			for _, side in { -1, 1 } do
				pane(
					g,
					C(cx, 32.17 + height * 0.48, z + (depth / 2 + 0.05) * side) * A(0, side == -1 and math.pi or 0, 0),
					2.92,
					height - 1.44,
					false
				)
			end
		end
		for k = 0, 2 do
			local height = 2.4 + k * 1.62
			part(
				g,
				"Sundial leaf",
				V(x + 3.04 + k * 1.46, 41.92 + height * 0.5, z),
				V(1.46, height, 2.21),
				"E8B567",
				"Sandstone"
			)
		end
	end
end
-- A bend of indigo canopy with a small mushroom ring opposite the glow.
local tree = group("Quiet ledge • indigo crown")
local a, b = V(-30.2, 16.8, -59), V(-31.42, 23.47, -58.69)
line(tree, "Splayed trunk", a, b, 0.82, 0.84, "864629", "Wood", true)
for i = 1, 5 do
	local t = i * 2 * math.pi / 5
	local dir = V(math.cos(t), 0, math.sin(t))
	local r = i % 2 == 0 and 3.42 or 2.65
	local apex = b + dir * r + V(0, 1.64 + 0.75 * math.sin(t), 0)
	line(tree, "Fork", b - V(0, 1, 0), apex, 0.38, 0.41, "9F542B", "Wood")
	part(
		tree,
		"Indigo leaf plane",
		C(apex) * A(0.16, t, 0.04 * i),
		V(5.44, 2.48, 4.48),
		i % 2 == 0 and "383E89" or "373275",
		"SmoothPlastic"
	)
end
part(tree, "Brighter crown", C(b + V(0, 3.42, 0)) * A(0.17, 0.72, 0.07), V(5.71, 2.08, 5.29), "544995", "SmoothPlastic")
for _, p in root:GetDescendants() do
	if p:IsA("BasePart") then
		assert(p.Anchored and p.Transparency == 0 and p.Size.Magnitude > 0, p.Name)
	end
end
root:SetAttribute("Reference", "03:39 | 08:15 | 08:31 | 08:44 | 09:38")
root:SetAttribute("Crossing", "(−38,1,−14) to (−38,17,−49) to (+38,17,−49) to (+38,1,−14)")
root.Parent = W
return {
	model = root.Name,
	parts = count,
	solid = solids,
	visibleCrossingY = 17,
	walkX = 38,
	climbX = 43.88,
	stepsX = 32.56,
}
