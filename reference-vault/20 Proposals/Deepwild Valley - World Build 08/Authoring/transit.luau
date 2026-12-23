-- Deepwild 08 • east ridge tramway + Reedglass packet.
-- Geometry only. The scene stays inert until Transit08 is installed and Play begins.
return function(parent)
	local V, F, R, H, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex, Enum.Material
	local Collection = game:GetService("CollectionService")
	local parts, lines, readbacks = 0, 0, {}
	local spruce, oak, cream, iron, gold, dark = "623D38", "A7643F", "FFE4A4", "314056", "E1A844", "3A2730"
	local function group(p, n)
		local m = Instance.new("Model")
		m.Name = n
		m.Parent = p
		return m
	end
	local function block(m, n, f, s, c, material, solid, kind)
		local p = Instance.new(kind or "Part")
		p.Name = n
		p.Anchored = true
		p.CanCollide = solid == true
		p.CanQuery = p.CanCollide
		p.CanTouch = kind == "Seat"
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Color = H(c)
		p.Material = material or M.Wood
		p.Size = s
		p.CFrame = f
		p.Parent = m
		parts += 1
		return p
	end
	local function beam(m, n, a, b, w, h, c, material, solid)
		return block(m, n, CFrame.lookAt((a + b) / 2, b), V(w, h, (b - a).Magnitude + 0.02), c, material, solid)
	end
	local function post(m, n, a, b, w, c, material, solid)
		return block(m, n, F((a + b) / 2), V(w, math.abs(a.Y - b.Y), w), c, material, solid)
	end
	local function coin(m, n, f, sz, c)
		local p = block(m, n, f, sz, c, M.Metal)
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Include
	ray.FilterDescendantsInstances = { workspace.Terrain }
	ray.IgnoreWater = true
	local function ground(v)
		local h = workspace:Raycast(V(v.X, 325, v.Z), V(0, -415, 0), ray)
		assert(h, "Missing native ground")
		return h.Position.Y
	end
	local function stilt(g, where, width)
		local y = ground(where)
		if y > where.Y - 0.04 then
			return
		end
		post(g, "Cedar pile", where, V(where.X, y - 1, where.Z), width, spruce, M.Wood)
		if where.Y - y > 8 then
			block(
				g,
				"Stone footing",
				F(where.X, y + 0.32, where.Z),
				V(width * 1.75, 3.5, width * 1.75),
				"625869",
				M.Slate
			)
		end
	end
	local function walk(g, n, a, b, w, rail)
		local frame = CFrame.lookAt((a + b) / 2, b)
		local len = (a - b).Magnitude
		local p = block(g, n, frame * F(0, -0.45, 0), V(w, 0.9, len + 0.24), oak, M.WoodPlanks, true)
		for _, sg in ipairs({ 1, -1 }) do
			local x = sg * (w * 0.5 - 0.22)
			block(g, "Edge strip", frame * F(x, -0.28, 0), V(0.44, 0.63, len + 0.12), spruce, M.Wood)
			if rail then
				local railFrame = frame + V(0, 2.7, 0)
				block(g, "Rail", railFrame * F(x, 0, 0), V(0.48, 0.52, len + 0.14), spruce, M.Wood, true)
				for _, frac in ipairs({ -0.46, 0, 0.46 }) do
					local at = frame:PointToWorldSpace(V(x, 0, len * frac))
					block(g, "Post", F(at + V(0, 1.4, 0)), V(0.45, 3.15, 0.45), oak, M.Wood, true)
					stilt(g, at, 0.86)
				end
			end
		end
		return p
	end
	local function board(g, f, title, tint)
		local sign = block(g, "Route board", f, V(11.8, 2.3, 0.39), tint, M.SmoothPlastic)
		for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
			local ui = Instance.new("SurfaceGui")
			ui.Face = face
			ui.Name = "Enamel"
			ui.CanvasSize = Vector2.new(540, 105)
			ui.LightInfluence = 0.12
			ui.Parent = sign
			ui.MaxDistance = 96
			local txt = Instance.new("TextLabel")
			txt.Size = UDim2.fromScale(0.93, 0.8)
			txt.Position = UDim2.fromScale(0.035, 0.1)
			txt.BackgroundTransparency = 1
			txt.TextColor3 = H(cream)
			txt.Font = Enum.Font.SourceSansBold
			txt.TextScaled = true
			txt.Text = title
			txt.Parent = ui
		end
		for _, s in ipairs({ -1, 1 }) do
			block(g, "Brass fillet", f * F(0, s * 1.08, 0), V(12, 0.13, 0.46), gold, M.Metal)
		end
	end
	local function station(m, label, f, title, tint)
		local g = group(m, label)
		local deck = f * F(0, 0, 9.65)
		-- Float an eighth of a stud away from the moving floor. No fake blockers.
		block(g, "Landing", deck * F(0, -0.56, 0), V(15, 1.12, 9.05), oak, M.WoodPlanks, true)
		block(g, "Threshold", f * F(0, 0.018, 5.53), V(7, 0.06, 0.68), gold, M.Metal)
		for _, s in ipairs({ -1, 1 }) do
			for _, z in ipairs({ 6.1, 13.1 }) do
				stilt(g, (f * F(6.48 * s, -0.6, z)).Position, 1.04)
			end
			block(g, "Lamp post", f * F(5.56 * s, 4.22, 6), V(0.56, 8.80, 0.7), spruce, M.Wood, true)
			block(g, "Signal", f * F(5.56 * s, 6.17, 6), V(0.92, 1.2, 0.93), s == 1 and gold or cream, M.Neon)
			block(g, "Ledge rail", f * F(5.65 * s, 1.47, 5.55), V(3.7, 2.96, 0.46), tint, M.Wood, true)
		end
		board(g, f * F(0, 8.42, 6), title, tint)
		local gate = block(g, "Rail gate", f * F(0, 1.49, 5.55), V(7.55, 2.97, 0.34), iron, M.DiamondPlate, true)
		if label == "A" then
			gate.CanCollide = false
			gate.CanQuery = false
			gate.Transparency = 1
		end
		return deck.Position
	end
	local function vehicle(m, name, f, tint)
		local car = group(m, "Vehicle")
		local base = block(car, "Deck", f * F(0, -0.46, 0), V(12, 0.92, 10), oak, M.WoodPlanks, true)
		car.PrimaryPart = base
		base.RootPriority = 127
		base.CustomPhysicalProperties = PhysicalProperties.new(2, 1.1, 0, 100, 0)
		-- The two actual seats face along the cabin, leaving a 5-stud standing aisle.
		for _, sg in ipairs({ -1, 1 }) do
			local p = block(
				car,
				"Seat" .. (sg == 1 and "R" or "L"),
				f * F(sg * 3.65, 1.1, -1.25) * R(0, sg * math.pi / 2, 0),
				V(2.6, 0.54, 2.45),
				"B67443",
				M.Wood,
				true,
				"Seat"
			)
			p.Disabled = false
			block(car, "Bench", f * F(sg * 3.65, 0.4, -1.25), V(2.16, 0.84, 2.28), dark, M.Wood)
			block(car, "Backrest", f * F(sg * 5, 1.96, -1.25), V(0.26, 2.36, 2.62), cream, M.Wood)
			block(car, "Brass side stripe", f * F(5.85 * sg, 1.07, 0), V(0.40, 0.28, 10.04), gold, M.Metal)
			block(car, "Gunwale", f * F(5.79 * sg, 1.3, 0), V(0.38, 2.64, 9.95), tint, M.Wood, true)
			block(car, "Return", f * F(4.68 * sg, 1.28, 4.74), V(2.45, 2.56, 0.37), tint, M.Wood, true)
			for _, z in ipairs({ -4.69, 4.69 }) do
				block(car, "Corner", f * F(5.72 * sg, 1.25, z), V(0.58, 3.47, 0.54), iron, M.Metal)
				block(car, "Brass cap", f * F(5.72 * sg, 2.94, z), V(0.68, 0.29, 0.63), gold, M.Metal)
			end
			local light = block(car, "Amber step", f * F(3.75 * sg, 2.63, 4.76), V(0.6, 0.47, 0.44), cream, M.Neon)
			light.CastShadow = false
		end
		block(car, "Fore rail", f * F(0, 1.27, -4.76), V(11.6, 2.59, 0.36), tint, M.Wood, true)
		block(car, "Bow trim", f * F(0, 0.95, -4.95), V(12, 0.23, 0.086), gold, M.Metal)
		local door = block(car, "Sash", f * F(0, 1.46, 4.76), V(7, 2.92, 0.38), tint, M.Wood, false)
		door.Transparency = 1
		if name == "Cable" or name == "Lift" then
			for _, sg in ipairs({ -1, 1 }) do
				for _, z in ipairs({ -4.72, 4.72 }) do
					block(car, "Window post", f * F(5.70 * sg, 4.97, z), V(0.36, 5.03, 0.44), iron, M.Metal)
				end
				if name == "Cable" then
					block(
						car,
						"Observation glass",
						f * F(5.73 * sg, 4.88, 0),
						V(0.18, 4.66, 9.35),
						"98DBE5",
						M.Glass,
						true
					).Transparency =
						0.68
					block(car, "Twin mullion", f * F(5.77 * sg, 4.88, 0), V(0.28, 4.68, 0.25), cream, M.Metal)
				else
					block(car, "Woven railing", f * F(5.79 * sg, 3.59, 0), V(0.16, 0.18, 9.34), gold, M.Wood, true)
				end
				block(car, "Scrolled fascia", f * F(0, 7.07, sg * 4.8), V(11.84, 0.47, 0.34), gold, M.Metal)
			end
			if name == "Cable" then
				block(car, "Valley glass", f * F(0, 4.88, -4.76), V(11.36, 4.6, 0.18), "92D8EA", M.Glass, true).Transparency =
					0.68
				for _, sg in ipairs({ -1, 1 }) do
					block(car, "Window trim", f * F(3.56 * sg, 4.89, -4.83), V(0.26, 4.8, 0.31), iron, M.Metal)
					block(car, "End glass", f * F(4.64 * sg, 4.88, 4.74), V(2.29, 4.65, 0.19), "93D7E7", M.Glass, true).Transparency =
						0.66
				end
				local slider =
					block(car, "SashWindow", f * F(0, 4.85, 4.76), V(7, 4.65, 0.22), "A7DFE5", M.Glass, false)
				slider.Transparency = 1
			end
			block(car, "Cornice", f * F(0, 7.53, 0), V(12.16, 0.62, 10.12), tint, M.Metal, true)
			block(car, "Copperroof", f * F(0, 7.91, 0), V(10.15, 0.30, 8.58), iron, M.Metal)
			for _, sg in ipairs({ -1, 1 }) do
				beam(
					car,
					"Stirrup",
					(f * F(sg * 4, 7.86, 0)).Position,
					(f * F(0, name == "Cable" and 16.28 or 10.28, 0)).Position,
					0.40,
					0.44,
					iron,
					M.Metal
				)
			end
			if name == "Cable" then
				coin(car, "Sheave", f * F(0, 16.33, 0) * R(0, math.pi / 2, 0), V(0.75, 1.54, 1.54), gold)
			else
				block(car, "Block", f * F(0, 9.92, 0), V(2, 0.99, 1.33), oak, M.Wood)
			end
		elseif name == "Boat" then
			block(car, "Keel", f * F(0, -1.41, 0), V(11.8, 1.41, 9.55), tint, M.Wood)
			block(car, "Flotation", f * F(0, -2.1, 0), V(10.87, 0.93, 8.48), iron, M.Metal)
			for _, s in ipairs({ -1, 1 }) do
				block(car, "Prow", f * F(s * 6.96, -0.52, 0) * R(0, 0, s * 0.18), V(2.63, 1.96, 8.27), tint, M.Wood)
				block(car, "Rub rail", f * F(s * 6.8, 0.52, 0) * R(0, 0, 0.18 * s), V(2.41, 0.29, 8.62), cream, M.Wood)
				coin(car, "Fender", f * F(s * 3.58, 1.32, -5.18) * R(0, math.pi / 2, 0), V(0.5, 1.63, 1.63), "DD6338")
				coin(car, "Hub", f * F(s * 3.58, 1.32, -5.45) * R(0, math.pi / 2, 0), V(0.19, 0.79, 0.79), cream)
			end
			block(car, "Signal staff", f * F(-5.81, 3.94, -2.85), V(0.22, 5, 0.22), oak)
			block(car, "Pennant", f * F(-7.09, 5.8, -2.85), V(2.45, 1.17, 0.18), "DF6946", M.Fabric)
		else
			for _, s in ipairs({ -1, 1 }) do
				for _, z in ipairs({ -3.68, 3.68 }) do
					coin(
						car,
						"Flanged wheel",
						f * F(s * 3.87, -1.37, z) * R(0, math.pi / 2, 0),
						V(0.91, 1.82, 1.82),
						iron
					)
					coin(
						car,
						"Axle box",
						f * F(s * 3.87, -1.37, z * 1.13) * R(0, math.pi / 2, 0),
						V(0.29, 0.93, 0.93),
						gold
					)
				end
				block(car, "Ore lamp", f * F(s * 6.07, 1.34, 0), V(0.46, 1.25, 1.2), cream, M.Neon)
			end
		end
		return car
	end
	local function route(n, label, from, to, fwd, seconds, tint)
		local m = group(parent, n)
		local a = CFrame.fromMatrix(from, fwd, Vector3.yAxis)
		local b = CFrame.fromMatrix(to, fwd, Vector3.yAxis)
		m:SetAttribute("From", a)
		m:SetAttribute("To", b)
		m:SetAttribute("Travel", seconds)
		m:SetAttribute("Dwell", 10)
		m:SetAttribute("Phase", "A")
		m:SetAttribute("Line", n)
		local l = station(m, "A", a, label, tint)
		local r = station(m, "B", b, label, tint)
		local car = vehicle(m, n, a, tint)
		Collection:AddTag(m, "CC08TransitLine")
		lines += 1
		readbacks[n] = { a = { l.X, l.Y, l.Z }, b = { r.X, r.Y, r.Z } }
		return m, a, b
	end
	-- Cinder Cut, visibly open both ends. The cart never sweeps through the 07 cedar on its south side.
	local mine, a, b =
		route("Mine", "CINDER CUT  •  ORE LINE", V(168, 10.4, -18), V(228, 10.4, -18), Vector3.xAxis, 7, "904333")
	local p = V(144, 0, -8.35)
	local low = ground(p)
	walk(mine, "Village gangway", V(p.X, low + 0.18, p.Z), V(160.92, 10.4, -8.35), 7.6, true)
	for _, s in ipairs({ -1, 1 }) do
		block(mine, "Iron track", F(198, 7.87, -18 + s * 3.68), V(74, 0.51, 0.63), iron, M.Metal, true)
		for x = 162, 234, 9 do
			stilt(mine, V(x, 7.56, -18 + s * 3.68), 1.43)
		end
	end
	for x = 162, 234, 4 do
		block(mine, "Railway sleeper", F(x, 7.35, -18), V(1.5, 0.56, 9.89), spruce, M.Wood, true)
	end
	for i = 0, 4 do
		local x = 182 + i * 6.4
		for _, sg in ipairs({ -1, 1 }) do
			local z = -18 + sg * 6.91
			local y = ground(V(x, 0, z)) - 0.65
			post(mine, "Gallery leg", V(x, y, z), V(x, 19.04, z), 1.2, spruce, M.Wood, true)
			block(mine, "Black iron binding", F(x, 16.68, z), V(1.38, 0.68, 1.4), iron, M.Metal)
			if i < 4 then
				block(
					mine,
					"Cut slate",
					F(x + 3.2, 11.05, z + sg * 1.49),
					V(6.52, 15.17, 3.24),
					"645868",
					M.Slate,
					true
				)
				block(
					mine,
					"Ore vein",
					F(x + 3.42, 13.55, z - sg * 0.25) * R(0, 0, 0.29 * sg),
					V(4.42, 0.64, 0.9),
					"A27153",
					M.CorrodedMetal
				)
			end
		end
		block(mine, "Headstock", F(x, 18.88, -18), V(1.29, 0.93, 15.7), oak, M.Wood, true)
		if i < 4 then
			block(mine, "Gallery crown", F(x + 3.2, 20.55, -18), V(6.61, 2.4, 18.43), "514B5C", M.Slate, true)
			block(mine, "Fern shelf", F(x + 3.2, 21.88, -18), V(6.34, 0.57, 16.2), "466950", M.Grass, true)
			local light = block(mine, "Glowglass", F(x + 3.2, 18.84, -18), V(1.3, 1.02, 1.6), cream, M.Neon)
			local l = Instance.new("PointLight")
			l.Brightness = 0.94
			l.Range = 13
			l.Color = H("FFC493")
			l.Parent = light
		end
	end
	-- Top and bottom gangways use the same edge of the hoist and leave the full moving envelope clear.
	local lift, la, lb =
		route("Lift", "LANTERN HOIST", V(245, 10.4, -31), V(245, 63, -31), Vector3.xAxis, 6.5, "7A4B26")
	walk(lift, "Lower transfer", V(233, 10.46, -8.35), V(243, 10.46, -9.6), 6.35, false)
	walk(lift, "Lift entry", V(241.6, 10.4, -8.5), V(241.6, 10.4, -17.6), 6.35, false)
	for _, s in ipairs({ -1, 1 }) do
		local x = 245 + s * 7.34
		local v = V(x, 0, -31)
		post(lift, "Hoist beam", V(x, ground(v) - 1, -31), V(x, 76, -31), 1.56, spruce, M.Wood, true)
		post(lift, "Guide rope", V(245 + s * 6.38, 9, -31), V(245 + s * 6.38, 75, -31), 0.23, gold, M.Fabric)
		for y = 16, 76, 15 do
			block(lift, "Strap", F(x, y, -31), V(1.8, 0.81, 1.81), iron, M.Metal)
		end
	end
	block(lift, "Hoist head", F(245, 75.2, -31), V(17.41, 1.49, 2.61), iron, M.Metal, true)
	coin(lift, "Brass pulley", F(245, 75.34, -31) * R(0, math.pi / 2, 0), V(3.32, 3.25, 3.25), gold)
	local rope = block(lift, "Haul", F(245, 47, -31), V(0.29, 54, 0.29), cream, M.Fabric)
	local upper = math.max(183, ground(V(286, 0, -163)) + 3)
	local foot, top = V(235, 63, -52), V(277, upper, -153)
	local cable, ca, cb = route("Cable", "FROSTLINE  •  AERIAL", foot, top, (V(42, 0, -101)).Unit, 15.5, "17605E")
	-- The route approaches the cable stop from the side, not through the hoist well.
	walk(cable, "Hoist lookout", V(251.52, 63.08, -21.35), V(261, 63.08, -21.35), 7.45, false)
	walk(cable, "Ridge walk", V(257, 63.04, -25), V(257, 63.04, -38), 7.13, true)
	block(cable, "Ridge turn", F(257, 62.71, -40), V(7.28, 0.91, 5.71), oak, M.WoodPlanks, true)
	walk(cable, "Cable pass", V(257, 63.1, -41.5), V(244, 63.1, -48), 7.45, false)
	walk(cable, "Ice den approach", V(290, upper + 0.06, -149.1), V(290, upper + 0.06, -163), 7.16, false)
	walk(cable, "Ice den landing", V(292, upper - 0.08, -162.8), V(283, upper - 0.08, -162.8), 7.16, false)
	for _, d in ipairs({ ca, cb }) do
		for _, sg in ipairs({ -1, 1 }) do
			local p = (d * F(0, 19.15, sg * 6.54)).Position
			local q = V(p.X, ground(p) - 1, p.Z)
			-- The boarding face is held up by the station pilasters, not a post through the doorway.
			if sg < 0 then
				post(cable, "Carrier mast", q, p, 1.2, iron, M.Metal, true)
			else
				for _, k in ipairs({ -1, 1 }) do
					local support = (d * F(k * 5.5, 0, 6.54)).Position
					post(cable, "Carrier mast", support + V(0, 8, 0), support + V(0, 19, 0), 0.65, iron, M.Metal)
				end
				block(cable, "Bearing", d * F(0, 18.88, 6.54), V(12.6, 1.24, 1.43), iron, M.Metal)
			end
		end
		block(cable, "Transom", d * F(0, 19, 0), V(0.92, 1.11, 14.7), spruce, M.Wood, true)
	end
	beam(cable, "Running cable", foot + V(0, 16.5, 0), top + V(0, 16.5, 0), 0.26, 0.26, iron, M.Metal)
	beam(cable, "Safety cable", foot + V(0, 19.4, 0), top + V(0, 19.4, 0), 0.16, 0.16, iron, M.Metal)
	-- Reedglass packet. Both piers sit outside the lake's existing lookouts and the new grotto.
	local boat =
		route("Boat", "REEDGLASS  •  PACKET", V(74, -2.35, 120), V(74, -2.35, 201), Vector3.zAxis, 10, "18506B")
	walk(boat, "Riverbank", V(64.35, 1.18, 103), V(64.35, -2.35, 112.76), 7.44, true)
	walk(boat, "Lakeside", V(64.35, -2.35, 208.23), V(64.35, 17.25, 241.5), 7.44, true)
	walk(boat, "Lodge apron", V(64.35, 17.25, 241.5), V(64.35, 15.93, 251.68), 7.44, false)
	for _, z in ipairs({ 119, 202 }) do
		for _, s in ipairs({ -1, 1 }) do
			block(boat, "Mooring cleat", F(60.91, -1.98, z + s * 4.08), V(0.83, 0.85, 0.87), iron, M.Metal, true)
		end
	end
	assert(lines == 4 and parts < 680, "Transit budget")
	return { parts = parts, lines = lines, stations = readbacks }
end
