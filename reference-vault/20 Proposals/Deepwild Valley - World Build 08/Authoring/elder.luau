-- Deepwild 08 • three original mountain elders. Edit-time static geometry only.
-- No changes to Terrain, the previous drakes, woodland paths or ground-level navigation.
return function(parent)
	local V, F, A, H, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex, Enum.Material
	local pi, cos, sin = math.pi, math.cos, math.sin
	local W = workspace
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Include
	ray.FilterDescendantsInstances = { W.Terrain }
	ray.IgnoreWater = true
	local function ground(x, z)
		local h = W:Raycast(V(x, 410, z), V(0, -510, 0), ray)
		assert(h and h.Material ~= M.Water, "Missing mountain")
		return h.Position.Y
	end
	local function node(class, name, owner)
		local a = Instance.new(class)
		a.Name = name
		a.Parent = owner
		return a
	end
	local function block(owner, name, sz, cf, c, m, solid, k)
		local p = Instance.new(k or "Part")
		p.Name = name
		p.Size = sz
		p.Color = H(c)
		p.CFrame = cf
		p.Anchored = true
		p.CanCollide = solid or false
		p.CanTouch = false
		p.CanQuery = solid or false
		p.Material = m or M.SmoothPlastic
		p.CastShadow = solid or false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = owner
		return p
	end
	local function beam(owner, name, a, b, w, c, m)
		return block(owner, name, V(w, w, (b - a).Magnitude + 0.03), CFrame.lookAt((a + b) * 0.5, b), c, m)
	end
	local function lamp(owner, c, dist, power)
		local p = node("PointLight", "Den glow", owner)
		p.Color = H(c)
		p.Range = dist
		p.Brightness = power
		p.Shadows = false
	end
	local mountains = node("Folder", "Eyries", parent)
	local herd = node("Folder", "Elders", parent)
	local records = {}
	local specs = {
		-- element, elder, den, peak x/z, forward, hide, shade, silk, underside, ink, accent,
		-- stone, facing, crown, point of first swoop, middle, third, spread, flight seconds, initial phase
		{
			"Fire",
			"Caldera",
			"Coalheart Kiln",
			-258,
			-178,
			V(0.58, 0, 0.815),
			"B93832",
			"61283C",
			"F48834",
			"FFD078",
			"341E35",
			"FFA044",
			"554254",
			"80504B",
			"472E40",
			V(-182, 187, 19),
			V(-53, 117, 130),
			V(10, 150, -42),
			31,
			46,
			22,
		},
		{
			"Ice",
			"Hoarfrost",
			"The Glassmouth",
			286,
			-208,
			V(0, 0, 1),
			"3889B4",
			"1D4270",
			"86D6EB",
			"EEF9FF",
			"153355",
			"72EEFF",
			"7897AF",
			"85BED4",
			"E1F1F5",
			V(144, 158, -14),
			V(-26, 112, 62),
			V(13, 147, -105),
			34,
			53,
			-10,
		},
		{
			"Storm",
			"Cumulon",
			"The Lightning Cradle",
			318,
			205,
			V(-0.96, 0, -0.28),
			"574094",
			"2C285D",
			"856ADD",
			"F5CD68",
			"1C1C45",
			"FFE787",
			"645667",
			"8A7782",
			"546756",
			V(87, 151, 297),
			V(-92, 111, 232),
			V(36, 144, 72),
			36,
			51,
			39,
		},
	}
	for idx, d in ipairs(specs) do
		local aspect, title, den, x, z, fwd, hide, shade, silk, ivory, ink, glow, rock, clay, cap, p1, p2, p3, span, duration, phase =
			table.unpack(d)
		local fire, ice, storm = idx == 1, idx == 2, idx == 3
		local front = fwd.Unit
		local reference = CFrame.lookAt(V(x, 0, z), V(x, 0, z) + front)
		local function sample(dx, dz)
			local q = reference * V(dx, 0, dz)
			return ground(q.X, q.Z)
		end
		local top, lowest = -math.huge, math.huge
		for u = -24, 24, 4 do
			for v = -24, 28, 4 do
				local y = sample(u, v)
				top = math.max(y, top)
				lowest = math.min(y, lowest)
			end
		end
		assert(top > 120 and top < 340 and lowest > 90, "Unrecognized eyrie slope")
		local floorY = math.ceil(top) + 1.5
		local deck = reference * F(0, floorY, 0)
		local denGroup = node("Model", den, mountains)
		denGroup:SetAttribute("Keeper", title)
		denGroup:SetAttribute("Landing", deck.Position)
		denGroup:SetAttribute("Outward", front)
		denGroup:SetAttribute("MinimumPeakY", lowest)
		denGroup:SetAttribute("MaximumPeakY", top)
		local function stone(n, x1, y, z1, w, h, l, color, mat, solid, rot, kind)
			return block(denGroup, n, V(w, h, l), deck * F(x1, y, z1) * (rot or F()), color, mat, solid, kind)
		end
		-- Break the perimeter into thick bedded spurs, rooted below the minimum rock sample in each sector.
		local footing = math.max(9, floorY - lowest + 4)
		stone("Summit shelf", 0, -footing / 2, 2, 46, footing, 50, rock, M.Slate, true)
		for i = 1, 9 do
			local ang = i * 2 * pi / 9
			local dx, dz = 23 * sin(ang), 23 * cos(ang) + 3
			local bottom = sample(dx, dz) - 8
			local h = math.max(11, floorY - bottom)
			local rot = A(0, ang, 0)
			stone("Split summit basalt", dx, -h * 0.5 - 2.6, dz, 17 + 2 * (i % 3), h, 12, clay, M.Rock, true, rot)
			stone(
				"Fractured crest",
				dx,
				-3.23,
				dz,
				15.7 + 2 * (i % 3),
				2.8,
				12.4,
				cap,
				ice and M.Snow or M.Slate,
				true,
				rot
			)
		end
		stone("Resting stone", 0, -0.84, 0, 38, 1.86, 43, clay, ice and M.Glacier or M.Slate, true)
		if not storm then
			-- The ledge is open on the valley side, with a deep recess behind the resting dragon.
			local mat = ice and M.Glacier or M.Basalt
			local cl = ice and M.Snow or M.Slate
			stone("Chamber back", -1, 12.1, 26, 47, 32, 9, rock, mat, true)
			stone("Threshold shelf", 0, 28.7, 7, 52, 8, 42, rock, mat, true)
			stone("Wind-cut crown", -2, 33, 12, 44, 4.8, 36, cap, cl, true, A(0, 0.055, 0))
			stone("Second peel", 6, 35.4, 16, 23, 3, 22, clay, mat, true, A(0, -0.09, 0))
			for _, s in { -1, 1 } do
				for i = 1, 3 do
					local dz = -14 + (i - 1) * 15 + (s == 1 and 1.6 or 0)
					local h = (i == 1 and (s == 1 and 27 or 23) or 31) + i * 0.48
					stone(
						"Portal rib",
						s * (23 + i * 0.42),
						h * 0.5 - 4,
						dz,
						10 + i,
						h + 3,
						16.2,
						(i == 2 and clay or rock),
						mat,
						true,
						A(0, s * 0.08 * i, 0)
					)
					stone(
						"Rock head",
						s * (23 + i * 0.42),
						h - 2.4,
						dz,
						12 + i,
						2.9,
						16.9,
						cap,
						cl,
						true,
						A(0, s * 0.08 * i, 0)
					)
					if i < 3 then
						stone(
							"Split gatepost",
							s * (25 + i * 2),
							5.8,
							dz - 5,
							8.8,
							21.7,
							9.8,
							clay,
							mat,
							true,
							A(0.08, s * 0.23, -s * 0.067)
						)
					end
				end
				stone("Corbel", s * 20, 21.8, 5, 9, 7, 40, clay, mat, true, A(0, 0, s * 0.17))
				for i = 1, 5 do
					local dy = 3 + 2 * ((i + idx) % 3)
					if ice then
						stone(
							"Ice tooth",
							s * (13 + i),
							24.7 - dy / 2,
							i * 7 - 17,
							1.5,
							dy,
							2.2,
							"B3E9F3",
							M.Glacier,
							false,
							A(pi, s * 0.2, 0),
							"WedgePart"
						)
						stone(
							"Blue cleave",
							s * (15 + i % 2),
							dy * 0.48,
							i * 7 - 20,
							1.27,
							dy,
							2.18,
							i % 2 == 0 and "6EB5D5" or "ABDFE8",
							M.Glacier,
							false,
							A(0, 0.8, s * 0.36),
							"WedgePart"
						)
					else
						stone(
							"Split basalt",
							s * (16.3 + (i % 2) * 0.8),
							dy * 0.5 - 1,
							i * 7 - 20,
							2.6,
							dy + 2,
							3.3,
							i % 2 == 0 and rock or cap,
							M.Basalt,
							true,
							A(0, s * 0.14, s * 0.08)
						)
						stone(
							"Hot seam",
							s * (15.05 + (i % 2) * 0.8),
							dy * 0.5 - 1,
							i * 7 - 20,
							0.35,
							dy + 1.3,
							1.21,
							"FF692D",
							M.Neon,
							false,
							A(0, s * 0.14, s * 0.08)
						)
					end
				end
				local glowbar = stone(
					ice and "Cold spring" or "Lava fissure",
					s * 12,
					0.142,
					-1,
					ice and 1.17 or 0.78,
					0.09,
					30,
					glow,
					M.Neon,
					false,
					A(0, 0.134 * s, 0)
				)
				lamp(glowbar, glow, 21, 1.45)
				stone("Wash seam", s * 11, 0.149, 15, 0.61, 0.072, 7.4, glow, M.Neon, false, A(0, -s * 0.46, 0))
			end
			for i = -2, 2 do
				local dz = math.abs(i) * 1.3
				if ice then
					stone(
						"Crown icicle",
						i * 5.6,
						24.6 - math.abs(i) * 0.76,
						-14,
						2.4,
						2.3 + math.abs(i) * 1.6,
						2.55,
						i % 2 == 0 and "C8F5FF" or "8ED8E9",
						M.Glacier,
						false,
						A(pi, 0.35 * i, 0),
						"WedgePart"
					)
				else
					stone(
						"Heart coal",
						i * 3,
						10 + math.abs(i) * 1.9,
						21.15,
						1.14,
						6 - dz,
						1.09,
						glow,
						M.Neon,
						false,
						A(0, 0, -i * 0.33)
					)
				end
			end
			if fire then
				for i = 1, 4 do
					local xi = i * 5 - 15
					local h = i == 1 and 13 or 7 + (i % 2) * 4
					stone(
						"Cinder chimney",
						xi,
						35 + h * 0.5,
						21,
						5.8,
						h + 4,
						6.5,
						rock,
						M.Basalt,
						true,
						A(0, i * 0.31, 0)
					)
					local ember =
						stone("Smoking crown", xi, 37 + h, 21, 3.6, 0.49, 4, glow, M.Neon, false, A(0, i * 0.31, 0))
					if i == 1 or i == 3 then
						local smoke = node("Smoke", "Drifting ash", ember)
						smoke.Color = H("9F8393")
						smoke.RiseVelocity = 5
						smoke.Size = 5
						smoke.Opacity = 0.21
					end
				end
			end
		else
			-- A basket of actual interlaced weathered spars on a stone lip, not a floating ring.
			for i = 0, 15 do
				local phi = (i + 0.2) * pi / 8
				local dx, dz = 16.9 * sin(phi), 18.6 * cos(phi) + 2
				local rot = A(0.18, phi, 0.09)
				if dz > -10 then
					stone(
						"Nest driftwood",
						dx,
						1.1,
						dz,
						11.2,
						2.2,
						2.8,
						i % 2 == 0 and "80573F" or "A7754B",
						M.Wood,
						true,
						rot
					)
					stone(
						"Woven spar",
						dx,
						2.48,
						dz,
						10.1,
						1.06,
						1.53,
						"C99962",
						M.Wood,
						false,
						A(-0.13, phi - 0.25, -0.076)
					)
				end
			end
			for _, s in { -1, 1 } do
				for i = 1, 3 do
					local h = 6 + 4 * i + (s == 1 and 7 or 0)
					stone(
						"Lightning split",
						s * (17 + i * 2.4),
						h * 0.5 - 1,
						2 + i * 7,
						5.2,
						h + 5,
						6.5,
						rock,
						M.Slate,
						true,
						A(0, 0.11 * s, s * 0.08)
					)
					local a = stone(
						"Fulminite",
						s * (17 + i * 2.4) - s * 1.7,
						h + 2.03,
						2 + i * 7,
						2.36,
						6.6,
						3.8,
						glow,
						M.Neon,
						false,
						A(0, 0.82, -s * 0.2),
						"WedgePart"
					)
					if i == 2 then
						lamp(a, glow, 18, 1.4)
					end
				end
			end
			for i = 1, 3 do
				local egg = stone(
					"Stormglass egg",
					-10 + i * 1.54,
					2.1,
					10 + i * 1.4,
					3.03,
					4.23,
					3.10,
					i % 2 == 1 and "BEA7DA" or "9180BC",
					M.SmoothPlastic,
					false,
					A(0, 0.21, i * 0.12)
				)
				egg.Shape = Enum.PartType.Ball
			end
		end
		-- A pair of walk-into brass climbing trusses reach each perch from its bedrock shelf.
		-- Glassmouth has a dedicated, measured transfer to the adjacent cable arrival at (286,183,-163).
		local reach = ice and 38 or 35
		local lower = ice and math.max(ground(286, -163) + 3, 183)
			or (math.max(sample(0, -reach - 2), sample(4, -reach - 3), sample(-4, -reach - 3)) + 1.3)
		lower = math.min(lower, floorY - 4.0)
		local lift = 2 * math.ceil((floorY - lower) / 2)
		local origin = deck * F(0, -floorY, 0)
		local function strut(n, u, y, v, w, h, l, color, mat, solid, k)
			return block(denGroup, n, V(w, h, l), origin * F(u, y, v), color, mat, solid, k)
		end
		local start = reach - 1.02
		strut(
			"Gate apron",
			0,
			floorY - 1.4,
			-(start + 20) / 2,
			9.4,
			2.8,
			start - 20,
			clay,
			ice and M.Glacier or M.Slate,
			true
		)
		-- Leave the approach to the top open: no caps over the climber.
		strut("Spine", 0, (floorY + lower) / 2 - 2, -start + 4.1, 7.9, floorY - lower + 1, 8, rock, M.Slate, true)
		local t = ice and 6 or 7
		strut("Cable lookout", 0, lower - 1, -reach - t / 2, 9.5, 2, t, clay, ice and M.Glacier or M.Slate, true)
		for _, s in { -1, 1 } do
			strut(
				"Gilded ascent",
				s,
				lower + lift / 2,
				-reach,
				2,
				lift,
				2,
				ice and "BB8D55" or "BD955F",
				M.Metal,
				true,
				"TrussPart"
			)
			strut(
				"Ridge timber",
				s * 3.43,
				lower + (floorY - lower) / 2 - 1,
				-reach + 0.46,
				1.17,
				floorY - lower + 1,
				1.53,
				"664033",
				M.Wood,
				true
			)
			strut("Signal lamp", s * 3.43, floorY + 0.11, -reach + 0.46, 1.3, 1.2, 1.62, glow, M.Neon, false)
		end
		denGroup:SetAttribute("Approach", origin * V(0, lower, -reach - 4.4))
		denGroup:SetAttribute("Summit", origin * V(0, floorY, -reach + 4))
		local animal = node("Model", title, herd)
		local root = deck * F(0, 5.6, -10)
		local seed = 230 + idx * 41
		for k, v in
			{
				Element = aspect,
				Den = den,
				Home = root,
				Duration = duration,
				Phase = phase,
				Seed = seed,
				Spread = span,
				State = "Perched",
				Landings = 0,
				Departures = 0,
				Exhaling = false,
				Exhalations = 0,
				Roost = floorY,
				Flight1 = p1,
				Flight2 = p2,
				Flight3 = p3,
			}
		do
			animal:SetAttribute(k, v)
		end
		local function joint(n, c)
			local j = node("Folder", n, animal)
			j:SetAttribute("Rest", root * (c or F()))
			return j
		end
		local function shape(j, n, sz, pose, col, cls, lit)
			return block(j, n, sz, j:GetAttribute("Rest") * pose, col, lit and M.Neon or M.SmoothPlastic, false, cls)
		end
		local function spar(j, n, p, q, w, c, lit)
			return shape(j, n, V(w, w, (p - q).Magnitude + 0.11), CFrame.lookAt((p + q) / 2, q), c, nil, lit)
		end
		local function sail(j, a, b, c, h)
			local ab, ac, bc = b - a, c - a, c - b
			if ab.Magnitude > ac.Magnitude and ab.Magnitude > bc.Magnitude then
				a, c = c, a
			elseif ac.Magnitude > bc.Magnitude then
				a, b = b, a
			end
			ab, ac, bc = b - a, c - a, c - b
			local r = ac:Cross(ab).Unit
			local u = bc:Cross(r).Unit
			local w = bc.Unit
			local height = math.abs(ab:Dot(u))
			local l1, l2 = math.abs(ab:Dot(w)), math.abs(ac:Dot(w))
			assert(height > 0.03 and l1 == l1 and l2 == l2, "Degenerate wing panel")
			if l1 > 0.04 then
				shape(j, "Sail", V(0.245, height, l1), CFrame.fromMatrix((a + b) * 0.5, r, u, w), h, "WedgePart")
			end
			if l2 > 0.04 then
				shape(j, "Sail", V(0.245, height, l2), CFrame.fromMatrix((a + c) * 0.5, -r, u, -w), h, "WedgePart")
			end
		end
		local body = joint("Chest")
		local width = fire and 7.8 or ice and 6.5 or 7.1
		shape(body, "Charged breast", V(width, 5.14, 10), F(0, 0, -0.78), hide)
		shape(body, "Apron", V(width * 0.8, 1.41, 9.65), F(0, -2.16, -0.95), ivory)
		shape(body, "Sacrum", V(width * 0.82, 4.78, 5.3), F(0, -0.15, 4.44), shade)
		shape(body, "Gorget", V(width * 0.72, 4.38, 5.98), F(0, 1.42, -6.07) * A(0.49, 0, 0), hide)
		shape(body, "Bell", V(width * 0.58, 1.44, 6.57), F(0, -0.25, -6.98) * A(0.55, 0, 0), ivory)
		for i = 1, 5 do
			local y = (i <= 2 and 4.0 or 3.1) - 0.13 * i
			local h = fire and 3.8 or ice and 2.6 or 2.95
			shape(
				body,
				"Spine",
				V(0.83, h - i * 0.2, 2.9),
				F(0, y, -7.9 + i * 2.55) * A(-0.36, 0, 0),
				i % 2 == 1 and silk or ivory,
				"WedgePart"
			)
		end
		local head = joint("Skull", F(0, 3.03, -8.38))
		local jaw = joint("Jaw", F(0, 1.77, -10.83))
		local jawColor = fire and "FFA573" or ivory
		shape(head, "Crown", V(5.54, 4.37, 5.06), F(0, 0.22, -1.83), hide)
		shape(head, "Bridge", V(4.12, 2.02, 3.71), F(0, -0.11, -5.43), hide)
		shape(head, "Snout", V(4.36, 1.65, 1.23), F(0, -0.13, -7.02), shade)
		shape(jaw, "Chin", V(3.91, 1.02, 5.02), F(0, -0.37, -2.4), jawColor)
		shape(jaw, "Mouth", V(3.82, 0.36, 4.66), F(0, 0.11, -2.35), ink)
		for _, s in { -1, 1 } do
			local side = s == 1 and "Right" or "Left"
			shape(head, "Eye mask", V(0.285, 1.17, 1.76), F(s * 2.745, 0.37, -3.35), ink)
			shape(head, "Iris", V(0.29, 0.77, 0.84), F(s * 2.91, 0.40, -3.57), glow, nil, true)
			shape(head, "Slit", V(0.20, 0.72, 0.21), F(s * 3.02, 0.41, -3.68), ink)
			shape(
				head,
				"Cheek",
				V(0.72, 1.59, 3.43),
				F(s * 2.48, -0.51, -0.6) * A(0.2, s * 0.24, 0),
				shade,
				"WedgePart"
			)
			shape(head, "Brow", V(0.88, 0.7, 2.79), F(s * 2.58, 1.28, -3.05) * A(0.31, 0, -s * 0.25), shade)
			shape(head, "Nostril", V(0.53, 0.21, 0.72), F(s * 1.19, 0.69, -7.11), ink)
			shape(head, "Canine", V(0.51, 1.06, 0.64), F(s * 2.03, -1.3, -5.98) * A(pi, 0, 0), ivory, "WedgePart")
			local hornPoint = V(s * 1.67, 1.68, -0.63)
			if fire then
				-- Wide hooked ram horns and a heavy volcanic mantle.
				local a = V(s * 4.94, 3.36, 1.36)
				local b = V(s * 5.34, 1.37, -0.71)
				spar(head, "Horn boss", hornPoint, a, 1.18, ivory)
				spar(head, "Recurved horn", a, b, 0.99, ivory)
				spar(head, "Black horn point", b, b + V(-s * 0.48, -0.28, -2.3), 0.62, ink)
				for i = 1, 3 do
					shape(
						body,
						"Basalt armour",
						V(0.89, 3.21, 4.03),
						F(s * 3.74, 0.82, -5 + i * 2.3) * A(0.35, 0, 0.12 * s),
						i == 2 and shade or ink,
						"WedgePart"
					)
				end
			elseif ice then
				-- Fans of swept glacial fins.
				for i = 1, 3 do
					local q = V(s * (2.7 + i * 0.73), 6.45 - i * 1.23, 4.5 - i * 0.65)
					spar(head, "Crown quill", hornPoint, q, 0.65, i == 1 and ivory or silk)
					sail(head, hornPoint, q, q + V(0.2 * s, -1.35, -2.63), i == 1 and silk or ivory)
				end
			else
				-- Forked lightning antlers.
				local a = V(s * 3.25, 3.66, 2.38)
				local b = V(s * 4.15, 4.27, 1.31)
				spar(head, "Antler", hornPoint, a, 0.85, ivory)
				spar(head, "Zig", a, b, 0.7, ivory)
				spar(head, "Zag", b, b + V(s * 1.05, 1.86, 2.64), 0.49, glow, true)
				spar(head, "Tine", a, a + V(s * 1.35, 0.09, 1.76), 0.43, silk)
			end
			for q, z1 in { -3.65, 4.21 } do
				local leg = joint(side .. (q == 1 and "Fore" or "Hind"), F(s * 2.62, -1.22, z1))
				shape(leg, "Elbow", V(2.13, 2.73, 2.36), F(0, -0.67, 0.48) * A(-0.4, 0, 0), q == 1 and hide or shade)
				shape(leg, "Ankle", V(1.47, 2.28, 1.46), F(0, -2.41, 0.24) * A(0.39, 0, 0), shade)
				shape(leg, "Foot", V(1.95, 1.11, 2.63), F(0, -3.74, -0.57), ink)
				for k = -1, 1, 2 do
					shape(leg, "Claw", V(0.68, 0.84, 1.68), F(k * 0.49, -3.86, -2.11), ivory, "WedgePart")
				end
			end
			local fold = A(0, -1.32 * s, 0) * A(0, 0, 0.17 * s) * A(-1.36, 0, 0)
			local jointWing = joint(side .. "Wing", F(s * 2.44, 1.58, -3.21) * fold)
			local originWing = V(0, 0, 0)
			local wrist = V(12.8 * s, 4.3, -4.45)
			local tip = V(span * s, 1.29, fire and 2.4 or ice and 6.3 or -0.52)
			local bar = V(21.6 * s, 0.48, fire and 12 or 9.51)
			local inner = V(8.2 * s, -0.18, 13.16)
			local rim = {
				tip,
				tip:Lerp(bar, 0.5) + V(-1.2 * s, 0, storm and -3.5 or -1.86),
				bar,
				bar:Lerp(inner, 0.45) + V(-s, 0.25, storm and -4.85 or -2.91),
				inner,
				V(0, -0.65, 7.5),
				originWing,
			}
			for i = 1, #rim - 1 do
				sail(jointWing, wrist, rim[i], rim[i + 1], (i == 3 or i == 4) and hide or silk)
			end
			spar(jointWing, "Shoulder", originWing, wrist, 1.42, shade)
			spar(jointWing, "Leading edge", wrist, tip, 0.88, shade)
			spar(jointWing, "Alar finger", wrist, bar, 0.57, shade)
			spar(jointWing, "Second finger", wrist, inner, 0.57, shade)
			spar(jointWing, "Thumb", wrist, wrist + V(s * 0.57, 1.26, -1.98), 0.72, ivory)
			if storm then
				spar(jointWing, "Fulminite tip", tip, tip + V(s * 0.82, -0.35, 2.59), 0.38, glow, true)
			end
		end
		for i = 1, 6 do
			local j = joint("Caudal" .. i, F(0, -0.02, 6.50 + (i - 1) * 3.21))
			local w = 4.24 - i * 0.51
			shape(j, "Taper", V(w, w * 0.88, 3.68), F(0, 0, 1.60), i % 2 == 1 and hide or shade)
			shape(j, "Fin", V(0.58, w * 0.96, 2.1), F(0, w * 0.52, 1.15) * A(-0.32, 0, 0), silk, "WedgePart")
			if i == 6 then
				if fire then
					shape(j, "Ember wedge", V(1.03, 3.46, 5.16), F(0, 0.9, 3.65) * A(0, pi, 0), silk, "WedgePart")
					shape(j, "Core", V(1.1, 1.52, 2.52), F(0, 0.26, 3.74), glow, "WedgePart", true)
				else
					for _, s in { -1, 1 } do
						spar(j, "Fork", V(0, 0, 2), V(s * 2.34, 0.1, 5.92), 0.51, ivory)
						sail(j, V(0, 0, 0.24), V(s * 2.34, 0.1, 5.92), V(0, 0, storm and 2.91 or 5.21), silk)
					end
				end
			end
		end
		local effect = joint("Mist", F(0, 1.88, -15.74))
		for i = 1, 11 do
			local g = shape(effect, "Sigh" .. i, V(0.24, 0.24, 0.24), F(), i % 3 == 0 and ivory or glow, nil, true)
			g.Transparency = 1
		end
		animal.WorldPivot = root
		local count = 0
		for _, instance in animal:GetDescendants() do
			if instance:IsA("BasePart") then
				assert(
					instance.Anchored and not instance.CanCollide and not instance.CanTouch and not instance.CanQuery,
					"Decorative only"
				)
				count += 1
			end
		end
		local a = denGroup:GetAttribute("Approach")
		table.insert(records, { keeper = title, den = den, feet = floorY, entry = { a.X, a.Y, a.Z }, parts = count })
	end
	return records
end
