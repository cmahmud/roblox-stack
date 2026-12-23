-- Reedglass Lookout. The paired wet steps curl back together in the shallows.
-- North is -Z; keep the long open view down the lake and the west stream mouth.
return function(parent, groundAt)
	local service = game:GetService("CollectionService")
	local vec, cf, rot, tau = Vector3.new, CFrame.new, CFrame.Angles, 2 * math.pi
	local water = -4
	local group = Instance.new("Model")
	group.Name = "Reedglass • the clockmaker's spring"
	local function model(name)
		local m = Instance.new("Model")
		m.Name = name
		m.Parent = group
		return m
	end
	local count = 0
	local function part(m, name, frame, size, tint, material, solid, shape)
		local a = Instance.new("Part")
		a.Name = name
		a.Anchored = true
		a.CanCollide = solid == true
		a.CanQuery = a.CanCollide
		a.CanTouch = false
		a.TopSurface, a.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if shape then
			a.Shape = Enum.PartType[shape]
		end
		a.Material, a.Color = Enum.Material[material], Color3.fromHex(tint)
		a.CFrame, a.Size = frame, size
		a.Parent = m
		count = count + 1
		return a
	end
	local function beam(m, label, a, b, width, height, tint, material)
		return part(
			m,
			label,
			CFrame.lookAt((a + b) * 0.5, b),
			vec(width, height, (a - b).Magnitude + 0.025),
			tint,
			material
		)
	end
	local function animate(a, tag, center, phase, period, amplitude)
		a:SetAttribute("Center", center)
		a:SetAttribute("Phase", phase)
		a:SetAttribute("Period", period)
		if amplitude then
			a:SetAttribute("Amplitude", amplitude)
		end
		a.CastShadow = false
		service:AddTag(a, tag)
		return a
	end
	local function isLake(x, z)
		-- groundAt omits steep terrain and road reserves as well as water.
		-- Require a real water surface so blossoms don't float above a dry notch.
		local h = groundAt(x, z)
		if h and h > water then
			return false
		end
		local hit = workspace:Raycast(vec(x, 50, z), vec(0, -85, 0))
		return hit and hit.Material == Enum.Material.Water
	end
	-- Adapt the length to the last dry tile; keep at least five studs of open approach.
	local x = 37.5
	local startZ, y = 93, (groundAt(x, 93) or 1) + 0.25
	local shore = 106
	for z = 100, 117 do
		if isLake(x, z) and isLake(x - 6, z) and isLake(x + 6, z) then
			shore = z
			break
		end
	end
	local tip = shore + 8
	local dock = model("Reedglass Lookout")
	local function at(dx, dy, dz)
		return vec(x + dx, y + dy, tip + dz)
	end
	local function box(name, dx, dy, dz, sx, sy, sz, tint, mat, solid)
		return part(dock, name, cf(at(dx, dy, dz)), vec(sx, sy, sz), tint, mat or "Wood", solid)
	end
	local reach = tip - 10 - startZ
	box("Approach", 0, -0.29, -10 - reach * 0.5, 7, 0.58, reach + 0.04, "A26F48", "WoodPlanks", true)
	box("Solid hewn floor", 0, -0.33, -5, 14, 0.66, 10, "875339", "WoodPlanks", true)
	for n = 0, 9 do
		box("Honey oak board", 0, -0.01, -9.5 + n, 14.14, 0.06, 0.975, n % 3 == 0 and "B27A46" or "C28F58")
	end
	for _, s in ipairs({ -1, 1 }) do
		box("Approach edge", 3.4 * s, -0.20, -10 - reach * 0.5, 0.32, 0.58, reach, "755037")
		box("Long sill", 5.5 * s, -0.89, -5, 0.78, 0.69, 10.5, "693D32")
		for _, z in ipairs({ -8.86, -1.14 }) do
			local depth = y - (water - 19)
			box("Larch support", s * 5.87, 4.35 - depth * 0.5, z, 0.6, 8.7 + depth, 0.6, "65402C", "Wood", true)
			box("Sandstone shoe", s * 5.87, 0.33, z, 0.9, 0.66, 0.9, "C3A577", "Limestone")
			box("Pier cap", s * 5.87, 8.1, z, 0.97, 0.46, 0.97, "AB6A3A")
			beam(dock, "Angled knee", at(s * 5.87, 6.4, z), at(s * 3.9, 8.36, z), 0.33, 0.38, "88502C", "Wood")
		end
		for n = 0, 2 do
			local function point(a)
				return at(s * a, 11.26 - a * 0.36, -5)
			end
			local a, b = point(n * 2.7), point((n + 1) * 2.7)
			beam(
				dock,
				"Overlapping clay tile course",
				a,
				b,
				12.8,
				0.45,
				({ "A6413B", "BA4E37", "CA6142" })[n + 1],
				"SmoothPlastic"
			)
		end
		box("Dark eave", s * 7.9, 8.02, -5, 0.46, 0.42, 12.75, "603732")
		box("Long bench", s * 5.63, 1.4, -5, 1.57, 0.29, 5.5, "915834", "Wood", true)
		for _, z in ipairs({ -7, -3 }) do
			box("Bench foot", s * 5.63, 0.7, z, 1.07, 1.34, 0.39, "70432E", "Wood", true)
		end
	end
	box("Ridge", 0, 11.43, -5, 0.71, 0.56, 13.2, "7B3232")
	for _, z in ipairs({ -8.86, -1.14 }) do
		box("Notched tie", 0, 8.48, z, 15, 0.42, 0.53, "73432F")
		box("King post", 0, 9.71, z, 0.57, 2.53, 0.56, "955F33")
		for _, s in ipairs({ -1, 1 }) do
			beam(dock, "Gable brace", at(2.75 * s, 8.59, z), at(0, 10.78, z), 0.27, 0.32, "AE6B39", "Wood")
		end
	end
	-- One low lantern and one brass chime are set off-axis: no obstruction in the doorway.
	box("Hanging chain", -4.38, 7.48, -1.14, 0.10, 1.55, 0.10, "563934", "Metal")
	box("Tin lantern", -4.38, 6.63, -1.14, 1.08, 0.2, 1.08, "3C5151", "Metal")
	box("Apricot glass", -4.38, 5.99, -1.14, 0.77, 1.1, 0.77, "FFC36B", "Neon")
	box("Underside", -4.38, 5.38, -1.14, 0.91, 0.17, 0.91, "374946", "Metal")
	for n = 1, 3 do
		local h = 1.25 + n * 0.42
		local bell = box("Brass chime", 3.1 + n * 0.48, 8.23 - h * 0.5, -8.86, 0.17, h, 0.17, "CA9243", "Metal")
		bell:SetAttribute("Amplitude", 0.09)
		bell:SetAttribute("Center", at(3.1 + n * 0.48, 8.23, -8.86))
		service:AddTag(bell, "CC05Sway")
	end

	local path = model("Wet basalt — two ways home")
	local steps = {
		{ 3.2, 1.84 },
		{ 5.47, 5.32 },
		{ 7.37, 9.01 },
		{ 7.46, 12.91 },
		{ 6.11, 16.65 },
		{ 3.35, 19.56 },
		{
			0,
			21.94,
		},
	}
	local bottom = water - 20
	for i, step in ipairs(steps) do
		local top = y + (water + 0.76 - y) * i / #steps
		for _, sign in ipairs(i == #steps and { 1 } or { -1, 1 }) do
			local turn = sign * (i % 3 - 1) * 0.145
			local p = vec(x + sign * step[1], top, tip + step[2])
			part(
				path,
				"Basalt foot",
				cf(p - vec(0, (top - bottom) * 0.5 + 0.22, 0)) * rot(0, turn, 0),
				vec(5.22, top - bottom - 0.44, 5.03),
				"4C5F61",
				"Slate",
				true
			)
			part(
				path,
				"Water-worn step",
				cf(p - vec(0, 0.29, 0)) * rot(0, turn, 0),
				vec(5.72, 0.58, 5.59),
				i % 2 == 0 and "9B8770" or "B1A18B",
				"Sandstone",
				true
			)
		end
	end
	-- A split slate fin hides the toy until the player rounds the headland.
	for _, record in ipairs({ { -1.19, 7.51, 3.4, 7.88, 3.59, 0.14 }, { 1.22, 8.3, 2.91, 5.8, 4.55, -0.19 } }) do
		local dx, z, w, h, d, a = table.unpack(record)
		local base = cf(x + dx, water, tip + z) * rot(0, a, 0)
		part(path, "Slate fin", base * cf(0, (h - 18) * 0.5, 0), vec(w, h + 18, d), "57576A", "Slate", true)
		part(path, "Moss shelf", base * cf(0, h + 0.17, 0), vec(w + 0.07, 0.36, d + 0.06), "63814B", "Grass", true)
	end
	local toy = model("No. 17 • the clockmaker’s lost duck")
	local center = vec(x - 0.3, water + 0.24, tip + 14.23)
	local basis = cf(center) * rot(0, -0.38, 0)
	local function bob(name, pos, size, tint, mat, shape)
		local a = part(toy, name, basis * pos, size, tint, mat or "SmoothPlastic", false, shape)
		return animate(a, "CC05Bob", center, 0.2, 3.15, 0.16)
	end
	bob("Rubber body", cf(0, 0.27, 0), vec(2.18, 1.64, 2.74), "FFB738", nil, "Ball")
	bob("Head", cf(0, 1.4, 0.83), vec(1.55, 1.51, 1.52), "FFCC45", nil, "Ball")
	bob("Bill", cf(0, 1.19, 1.61) * rot(0.05, 0, 0), vec(1.04, 0.27, 0.69), "E8752C")
	bob("Tail", cf(0, 0.66, -1.22) * rot(0.47, 0, 0), vec(0.87, 0.43, 0.77), "FFD356")
	bob("Winder pin", cf(0, 1.3, -0.62), vec(0.085, 0.94, 0.1), "855729", "Metal")
	for _, s in ipairs({ -1, 1 }) do
		bob("Wing", cf(0.91 * s, 0.42, -0.23) * rot(0.12, 0, 0), vec(0.52, 0.93, 1.51), "F09128", nil, "Ball")
		bob("Eye", cf(0.47 * s, 1.54, 1.412), vec(0.19, 0.23, 0.19), "2E222E", nil, "Ball")
		bob(
			"Key",
			cf(0.2 * s, 1.86, -0.62) * rot(0, math.pi * 0.5, 0),
			vec(0.13, 0.48, 0.48),
			"D3973F",
			"Metal",
			"Cylinder"
		)
		bob(
			"Key inset",
			cf(0.2 * s, 1.86, -0.62) * rot(0, math.pi * 0.5, 0),
			vec(0.14, 0.23, 0.23),
			"664529",
			"Metal",
			"Cylinder"
		)
	end
	local surface = vec(center.X, water + 0.17, center.Z)
	for ring = 0, 1 do
		local n = 9
		for j = 0, n - 1 do
			local a = tau * j / n
			local r = 2.15 + ring * 0.43
			local f = cf(surface) * rot(0, a, 0) * cf(0, 0, -r)
			local q = part(
				toy,
				"Duck wake",
				f,
				vec(2 * r * math.tan(math.pi / n) + 0.01, 0.046, 0.109),
				"C8F0DB",
				"SmoothPlastic"
			)
			q.Transparency = 0.45
			animate(q, "CC05Ripple", surface, ring * 0.5, 3.15)
		end
	end

	local reeds = model("Cattails & star lilies")
	local rushes, pads = 0, 0
	-- Trace inward along different shores. Suppress detail where the bank shape changes.
	for i, angle in ipairs({ -0.27, 0.27, 0.73, 1.18, 2.08, 2.52, 3.24, 3.74, 4.15 }) do
		local function radial(t)
			return 48 + 79 * math.cos(angle) * t, 155 + 63 * math.sin(angle) * t
		end
		local line
		for j = 45, 121, 2 do
			local px, pz = radial(j / 100)
			if not isLake(px, pz) then
				line = j / 100
				break
			end
		end
		if line then
			local rx, rz = radial(line - 0.043)
			if isLake(rx, rz) and rx < 137 and (math.abs(rx - x) > 13 or rz > tip + 26) then
				rushes = rushes + 1
				local r = cf(rx, water, rz) * rot(0, -angle, 0)
				part(
					reeds,
					"Weathered pebble",
					r * cf(1.3, -1.25, 0.15) * rot(0.13, 0.7, -0.08),
					vec(3.65, 4.1, 4.47),
					i % 2 == 0 and "866E5F" or "625965",
					"Slate",
					false
				)
				for j = 1, 4 do
					local h = 2.56 + ((j * i + 3) % 5) * 0.5
					local f = r * cf(0.06 * j, -1, j * 0.54 - 1.2) * rot(0.15 * j - 0.35, 0.52 * i, 0.08 * j - 0.25)
					part(
						reeds,
						"Rush",
						f * cf(0, (h - 1) * 0.5, 0),
						vec(0.19, h + 1, 0.22),
						j % 2 == 0 and "758837" or "537342",
						"SmoothPlastic"
					)
					if j % 2 == 1 then
						part(
							reeds,
							"Velvet cattail",
							f * cf(0, h + 0.12, 0),
							vec(0.36, 1.04, 0.37),
							"9D562D",
							"SmoothPlastic"
						)
					end
				end
				if pads < 5 and i % 2 == 1 then
					local px, pz = radial(line - 0.135)
					if isLake(px, pz) then
						pads = pads + 1
						local lily = vec(px, water + 0.20, pz)
						local function petal(n, f, sz, tint, shape)
							return animate(
								part(reeds, n, cf(lily) * f, sz, tint, "SmoothPlastic", false, shape),
								"CC05Bob",
								lily,
								0.138 * i,
								4 + i * 0.2,
								0.083
							)
						end
						petal("Lily raft", rot(0, 0, tau * 0.25), vec(0.13, 4.04, 4.04), "447B56", "Cylinder")
						petal(
							"Young pad",
							rot(0, angle, 0) * cf(2.72, 0, 1.08) * rot(0, 0, tau * 0.25),
							vec(0.12, 2.17, 2.17),
							"66954A",
							"Cylinder"
						)
						for k = 0, 3 do
							petal(
								"Blossom",
								rot(0, angle + k * tau * 0.25, 0) * cf(0, 0.38, 0.52) * rot(-0.5, 0, 0),
								vec(0.61, 0.41, 1.14),
								k % 2 == 0 and "ED7A82" or "FFD8AA",
								"Ball"
							)
						end
						petal("Pollen", cf(0, 0.55, 0), vec(0.69, 0.62, 0.69), "F4BB38", "Ball")
					end
				end
			end
		end
	end
	assert(count <= 230, "Reedglass budget")
	group:SetAttribute("ShoreZ", shore)
	group:SetAttribute("DeckSouthZ", tip)
	group:SetAttribute("DeckTop", y)
	group:SetAttribute("ClockworkDuck", center)
	group.Parent = parent
	return { parts = count, deckTip = tip, deckY = y, duckZ = center.Z, cattails = rushes, lilies = pads }
end
