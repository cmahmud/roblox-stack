-- Rainbell shrine, Build 08. Assembled off-world and adopted by studio08.py only after success.
return function(parent)
	assert(not game:GetService("RunService"):IsRunning(), "Edit only")
	assert(not parent:FindFirstChild("Rainbell"), "Duplicate shrine")
	local V, F, A, H, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex, Enum.Material
	local root = Instance.new("Model")
	root.Name = "Rainbell"
	root.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local report = { parts = 0, lights = 0, solids = 0, plates = 0 }
	local function section(name)
		local f = Instance.new("Folder")
		f.Name = name
		f.Parent = root
		return f
	end
	local base, court, hall, roof, gate, pads, wind =
		section("Causeway"),
		section("Outer court"),
		section("Night garden"),
		section("Belfry"),
		section("Gate"),
		section("Pads"),
		section("Air")
	local shadow, body, ochre, tip, brown, gold, green, teal, lichen =
		"524758", "926F60", "C58D5F", "F0C182", "462E36", "DA9149", "296C63", "418A79", "698E47"
	local function part(owner, n, x, y, z, w, h, d, col, mat, solid, rot)
		local p = Instance.new("Part")
		p.Name = n
		p.Anchored = true
		p.CanCollide = solid == true
		p.CanQuery = p.CanCollide
		p.CanTouch = false
		p.Size = V(w, h, d)
		p.CFrame = F(99 + x, 20 + y, z) * (rot or F())
		p.Material = mat or M.Slate
		p.Color = H(col)
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CastShadow = mat ~= M.Neon and w + h + d > 2
		p.Parent = owner
		report.parts += 1
		if solid then
			report.solids += 1
		end
		return p
	end
	local function glow(p, c, r, b)
		local l = Instance.new("PointLight")
		l.Color = H(c)
		l.Shadows = false
		l.Range = r
		l.Brightness = b
		l.Parent = p
		report.lights += 1
	end
	local function writing(p, text, col, face)
		local sign = Instance.new("SurfaceGui")
		sign.Name = "Paint"
		sign.Face = face or Enum.NormalId.Front
		sign.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sign.PixelsPerStud = 48
		sign.LightInfluence = 0.09
		sign.Brightness = 1.1
		sign.MaxDistance = 90
		sign.Parent = p
		local t = Instance.new("TextLabel")
		t.Name = "Legend"
		t.AnchorPoint = Vector2.new(0.5, 0.5)
		t.Position = UDim2.fromScale(0.5, 0.5)
		t.Size = UDim2.fromScale(0.94, 0.83)
		t.BackgroundTransparency = 1
		t.Font = Enum.Font.GothamBold
		t.TextColor3 = H(col)
		t.TextScaled = true
		t.Text = text
		t.Parent = sign
	end
	local function ivy(owner, x, y, z, s, stretch)
		part(owner, "Trailing thyme", x, y, z, 2.6, 0.55, 1.4, lichen, M.Grass)
		for i = 1, 3 do
			local l = stretch * ({ 0.56, 1, 0.42 })[i]
			local p = part(
				owner,
				"Tendril",
				x + (i - 2) * 0.79,
				y - 0.5 * l,
				z - 0.43,
				0.69,
				l,
				0.48,
				({ "467841", "2D6849", "62934F" })[i],
				M.Grass,
				nil,
				A(0, 0.15, s * 0.08)
			)
			p:SetAttribute("Center", p.Position + V(0, 0.49 * l, 0))
			p:SetAttribute("Amplitude", 0.036)
			game:GetService("CollectionService"):AddTag(p, "CC05Sway")
		end
	end
	local function lamp(owner, x, y, z)
		part(owner, "Bronze cord", x, y + 1.88, z, 0.16, 2.1, 0.16, brown, M.Metal)
		part(owner, "Pagoda hood", x, y + 0.91, z, 1.54, 0.33, 1.54, green, M.Metal)
		local p = part(owner, "Honey glass", x, y, z, 1.05, 1.58, 1.05, "FEBD67", M.Neon)
		part(owner, "Cup", x, y - 0.84, z, 1.22, 0.26, 1.22, gold, M.Metal)
		glow(p, "FFBF71", 14, 1.25)
	end
	-- 14.3–17.0 terrain: three bonded stone lifts and steps, not a floating tile.
	part(base, "Volcanic footing", 0, -4.6, 330.5, 30, 6, 45, shadow, M.Rock, true)
	part(base, "Moulded course", 0, -1.26, 330.5, 30.7, 0.69, 45.46, ochre, M.Cobblestone, true)
	part(base, "Dressed floor", 0, -0.46, 330.5, 31, 0.92, 45.88, "AD8366", M.Cobblestone, true)
	for i = 0, 5 do
		local y = -3.65 + i * 0.61
		part(
			base,
			"Granite rise",
			0,
			y - 1.7,
			297 + 2 * i,
			12 + i * 0.51,
			3.4,
			2.03,
			i % 2 == 1 and body or "A77D66",
			M.Slate,
			true
		)
		for _, s in { -1, 1 } do
			part(
				base,
				"Dressed cheek",
				s * (6.47 + 0.255 * i),
				y - 0.86,
				297 + 2 * i,
				1.05,
				3,
				2.04,
				ochre,
				M.Brick,
				true
			)
		end
	end
	-- The watchmen are paired stone herons; beaks point towards the stairs.
	for _, s in { -1, 1 } do
		local x = s * 7.84
		part(base, "Marker stone", x, -1.72, 306.94, 2.51, 6.22, 2.72, body, M.Brick, true)
		part(base, "Heron feet", x, 1.51, 306.94, 2.73, 0.41, 2.96, tip)
		part(base, "Resting wing", x, 2.45, 307.11, 1.78, 1.7, 2.22, green, M.Slate, nil, A(-0.18, 0, -s * 0.11))
		part(base, "Folded tail", x, 2.54, 308.33, 1.19, 0.56, 1.77, teal, M.Metal, nil, A(0.34, 0, 0))
		part(base, "Neck", x, 3.49, 306.46, 1.02, 1.8, 0.96, ochre, M.Slate, nil, A(-0.3, 0, s * 0.4))
		part(base, "Watch", x - s * 0.47, 4.33, 306.13, 1.53, 1.11, 1.22, tip, M.Sandstone)
		part(base, "Eye", x - s * 0.47, 4.4, 305.49, 0.28, 0.29, 0.19, "FFE7A2", M.Neon)
		part(base, "Beak", x - s * 1.59, 4.06, 306.1, 1.48, 0.35, 0.46, gold, M.Metal, nil, A(0, 0, s * 0.20))
	end
	-- Inlaid diagonal-corner carpets in the open court. Nothing here blocks a player.
	for _, s in { -1, 1 } do
		part(court, "Green runner", s * 6, 0.025, 318.45, 0.3, 0.044, 19.64, green, M.Marble)
		for i = 1, 3 do
			local z = 309.8 + 8.5 * (i - 1)
			local x = s * 13.55
			local tall = (s == 1 and i == 1) and 4.95 or 9.55
			part(court, "Abacus", x, 0.82, z, 3.18, 1.64, 3.22, body, M.Brick, true)
			part(court, "Necking", x, 1.88, z, 3, 0.49, 3.03, tip)
			part(court, "Column", x, (tall + 2) * 0.5, z, 2.23, tall - 2, 2.2, "B58967", M.Sandstone, true)
			part(court, "Cuff", x, tall - 0.46, z, 2.48, 0.48, 2.49, green, M.Metal)
			part(court, "Capital", x, tall + 0.25, z, 3.03, 0.65, 3.14, ochre, M.Slate, true)
			if tall < 8 then
				ivy(court, x, tall + 0.68, z - 1.44, s, 3.51)
			elseif i == 3 then
				part(court, "Knee", x, 10.66, z, 3.28, 1.12, 3.38, teal)
			end
		end
		local len = s == 1 and 12.14 or 20.72
		local z = 328.65 - len * 0.5
		part(court, "Lintel", s * 13.55, 10.8, z, 2.95, 1.38, len, brown, M.WoodPlanks, true)
		part(court, "Storm drip", s * 13.55, 11.66, z, 3.71, 0.42, len + 0.61, green, M.Metal)
		ivy(court, s * 13.55, 12, z - len * 0.5 - 0.18, s, 3.31)
		lamp(court, s * 11.36, 7.35, 318.3)
		part(court, "Lantern peg", s * 12.27, 10.06, 318.3, 3.21, 0.32, 0.4, brown, M.Wood)
	end
	-- Secret back chamber: two sealed jambs, one-way opening (never closes on visitors).
	part(hall, "North wall", 0, 6.68, 352.05, 29.45, 13.36, 2.41, body, M.Brick, true)
	for _, s in { -1, 1 } do
		part(hall, "Vault rib", s * 13.62, 6.66, 340.15, 2.21, 13.32, 21.48, body, M.Brick, true)
		part(hall, "Jamb", s * 9.77, 6.77, 329.04, 9.84, 13.54, 2.57, body, M.Brick, true)
		part(hall, "Door post", s * 5.73, 4.9, 327.28, 1.71, 9.8, 1.62, ochre, M.Sandstone, true)
		part(hall, "Shoulder", s * 5.73, 9.26, 327.29, 2.68, 0.77, 2.02, tip)
		local door =
			part(gate, s == -1 and "Left" or "Right", s * 2.425, 4.6, 329.04, 4.85, 9.2, 1.94, "42605F", M.Slate, true)
		door:SetAttribute("Delta", s * 5.13)
		for i = 0, 1 do
			local e = part(
				gate,
				"Inlaid sun",
				s * (1.8 + i * 0.36),
				4.63,
				327.991 - i * 0.13,
				2.14 - i * 0.83,
				2.14 - i * 0.83,
				0.23,
				i == 0 and gold or "FECC74",
				i == 0 and M.Metal or M.Neon,
				nil,
				A(0, 0, math.pi * 0.25)
			)
			e:SetAttribute("Delta", s * 5.13)
		end
		for _, z in { 331.93, 349.08 } do
			part(hall, "Rib", s * 11.48, 6.21, z, 1.98, 12.42, 2.11, shadow, M.Slate, true)
			part(hall, "Crown", s * 11.48, 11.33, z, 2.63, 0.81, 2.83, gold, M.Metal)
		end
		part(hall, "Copper dado", s * 12.37, 2.81, 340.62, 0.28, 0.41, 20, green, M.Metal)
		lamp(hall, s * 9.1, 9.47, 347.87)
		part(hall, "Cantilever", s * 10.67, 12.36, 347.87, 4.46, 0.46, 0.52, brown, M.Wood)
	end
	part(hall, "Keystone", 0, 11.28, 329.04, 9.72, 4.14, 2.57, body, M.Brick, true)
	part(hall, "Copper crown", 0, 9.46, 327.09, 13.35, 0.59, 1.45, green, M.Metal)
	local clue = part(hall, "Carved clue", 0, 11.21, 327.18, 15.66, 2.86, 1.02, brown, M.WoodPlanks)
	writing(clue, "STEP ON THE STONES\nRAIN   >   ROOT   >   BLOOM", "FFE6AA")
	-- Weathered, layered teal canopy. The upper ridge holds a bronze bell tower.
	for i = 0, 4 do
		part(
			roof,
			"Eave",
			0,
			13.71 + i * 0.97,
			339.87,
			34 - i * 2.38,
			1.08,
			29.42 - i * 2.32,
			i % 2 == 0 and green or teal,
			M.Slate,
			true
		)
	end
	part(roof, "Cast bronze lip", 0, 13.45, 324.91, 34.21, 0.38, 0.58, gold, M.Metal)
	for _, s in { -1, 1 } do
		for _, z in { 325.85, 353.94 } do
			part(roof, "Upswept crocket", s * 15.91, 14.86, z, 3.12, 0.72, 1.47, gold, M.Metal, nil, A(0, 0, s * 0.64))
			part(roof, "Mossy hip", s * 14.6, 14.51, z, 2.58, 0.76, 1.46, lichen, M.Grass)
		end
		for _, z in { 333.8, 344 } do
			part(roof, "Carillon post", s * 5.23, 21.19, z, 1.77, 6.6, 1.76, brown, M.WoodPlanks, true)
			part(roof, "Cast sleeve", s * 5.23, 19, z, 2.03, 0.67, 2.01, gold, M.Metal)
		end
	end
	for i = 0, 3 do
		part(
			roof,
			"Peak",
			0,
			24.6 + i * 1.05,
			338.94,
			15.92 - i * 3,
			1.08,
			15.8 - i * 3,
			i == 1 and "438F7E" or green,
			M.Slate,
			true
		)
	end
	part(roof, "Finial", 0, 29.63, 338.94, 1.27, 3.3, 1.27, gold, M.Metal)
	part(roof, "Sunstone", 0, 31.31, 338.94, 1.73, 1.73, 1.73, "FFD584", M.Neon, nil, A(0, 0.32, 0.78))
	for i, dim in
		{ { 0.39, 1.13, 1.47 }, { 1.61, 3.94, 1.59 }, { 2.89, 4.83, 1.03 }, { 3.62, 5.68, 0.56 }, { 4.23, 1.24, 1.11 } }
	do
		local b = part(
			wind,
			"Toll",
			0,
			24.22 - dim[1],
			338.94,
			dim[3],
			dim[2],
			dim[2],
			i == 5 and "FFCA73" or i == 4 and tip or gold,
			i == 5 and M.Neon or M.Metal,
			nil,
			A(0, 0, math.pi * 0.5)
		)
		b.Shape = Enum.PartType.Cylinder
	end
	-- Eight stones; the overlaid glyphs are non-colliding and the physical pad lip is a fraction of a stud.
	local function plate(n, x, z, color, label, sz)
		local cp = part(pads, n, x, 0.13, z, sz, 0.26, sz, shadow, M.Slate, true)
		report.plates += 1
		cp:SetAttribute("Ink", H(color))
		local tile = part(cp, "Enamel", x, 0.3, z, sz - 0.35, 0.11, sz - 0.35, color, M.Marble)
		part(cp, "Heart", x, 0.383, z, sz - 0.74, 0.08, sz - 0.74, "3D3943", M.Slate)
		if label then
			local letter =
				part(cp, "Seal", x, 0.446, z, 1.96, 0.062, sz - 0.83, "3D3943", M.Slate, nil, A(0, math.pi * 0.5, 0))
			writing(letter, label, "FFEDCB", Enum.NormalId.Top)
		else
			local orb = part(cp, "Glint", x, 1.15, z, 0.63, 0.63, 0.63, color, M.Neon, nil, A(0, 0.58, 0.78))
			orb.Transparency = 1
		end
	end
	plate("Rain", -9, 317, "5ACEF0", "RAIN", 5.32)
	plate("Root", 9, 317, "A4CD55", "ROOT", 5.32)
	plate("Bloom", 0, 323.3, "F88597", "BLOOM", 5.32)
	plate("Heartstone", 0, 340.7, "FDD471", "START", 4.6)
	for i, data in { { -7, 335 }, { 7, 335 }, { 7, 346 }, { -7, 346 } } do
		plate("Wisp" .. i, data[1], data[2], "74EFD9", nil, 4.33)
	end
	local ledge = part(hall, "Whisper", 0, 5.04, 350.52, 16.5, 2.29, 0.67, brown, M.WoodPlanks)
	writing(ledge, "CATCH FOUR LIGHTS\nSTEP ON START", "FFE1AB")
	for i = 1, 8 do
		local t = math.pi * i * 0.25
		part(
			hall,
			"Sun ray",
			3.15 * math.sin(t),
			9.57 + 2.48 * math.cos(t),
			350.26,
			0.54,
			1.52,
			0.47,
			i % 2 == 0 and gold or teal,
			M.Metal,
			nil,
			A(0, 0, -t)
		)
	end
	local stone = part(wind, "Sun", 0, 9.54, 348.78, 2.62, 2.62, 2.62, "7BEDD5", M.Neon, nil, A(0, 0, math.pi * 0.25))
	glow(stone, "83F4E0", 19, 1.6)
	for _, s in { -1, 1 } do
		for i = 1, 3 do
			local x = s * (6.7 + i * 1.88)
			local z = 326.4
			local h = 1.4 + (i % 2) * 1.19
			part(
				court,
				"Fern frond",
				x,
				h * 0.4,
				z,
				1.25,
				h + 0.82,
				0.77,
				i % 2 == 0 and lichen or "327456",
				M.Grass,
				nil,
				A(0.39, 0.1 * i, s * (0.38 * i - 0.69))
			)
		end
	end
	ivy(roof, 11.4, 14.47, 325.04, 1, 4.46)
	ivy(roof, -9.46, 14.39, 325.25, -1, 3.18)
	ivy(roof, -12.76, 14.39, 325.21, 1, 5.65)
	-- Puzzle chimes: three separate rosette lamps above the bronze band.
	for i, dx in { 3.15, 0, -3.15 } do
		part(hall, "Setting", dx, 14.81, 324.81, 1.94, 1.94, 0.6, brown, M.WoodPlanks, nil, A(0, 0, math.pi * 0.25))
		part(hall, "Chime" .. i, dx, 14.81, 324.42, 1.35, 1.35, 0.4, shadow, M.Metal, nil, A(0, 0, math.pi * 0.25))
	end
	root:SetAttribute("Open", false)
	root.Parent = parent
	return report
end
