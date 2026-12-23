-- Highwild 09 | Glassmouth summit cableway, high pass tram, castle viaduct,
-- Caldera crossing and Wren's scenic lake packet. Physical motion by unchanged Transit08.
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
		local h = workspace:Raycast(V(v.X, 535, v.Z), V(0, -660, 0), ray)
		assert(h, "Missing native ground at " .. tostring(v))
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
	local original = assert(workspace["CC08 Deepwild"]:FindFirstChild("transit"), "Original lines required")
	local cap = block
	-- Chalet roofs over the platforms, never across the moving cabin or its running cables.
	local function canopy(m, d, tint, full)
		local g = group(m, "Waiting shelter")
		local eave = full and 10.5 or 9.85
		local rise = full and 3.55 or 2.28
		local a = math.atan(rise / 8.72)
		local span = math.sqrt(8.72 ^ 2 + rise ^ 2)
		local roof = full and "274962" or "763D35"
		for _, s in { -1, 1 } do
			for _, z in { 6.25, 13.3 } do
				local x = s * 6.74
				cap(g, "Timber pier", d * F(x, eave / 2, z), V(0.69, eave, 0.68), spruce, M.Wood)
				cap(g, "Cast foot", d * F(x, 0.53, z), V(0.91, 1.05, 0.91), iron, M.Metal)
				beam(g, "Knee brace", d * V(x, 6.92, z), d * V(x - s * 2.3, eave - 0.12, z), 0.46, 0.53, oak, M.Wood)
			end
			cap(g, "Eaves", d * F(s * 6.77, eave - 0.28, 10.04), V(0.76, 0.69, 10.46), oak, M.Wood)
			local panel = d * F(s * 4.36, eave + rise * 0.5, 10.36) * R(0, 0, -s * a)
			cap(g, "Standing seam", panel, V(span + 0.06, 0.52, 10.25), roof, M.Metal)
			if full then
				cap(g, "Snow saddle", panel * F(0, 0.315, 0), V(span - 0.12, 0.17, 10.05), "D7E3EC", M.Snow)
				for _, z in { -2.48, 0, 2.48 } do
					cap(g, "Snow breaks", panel * F(0, 0.415, z), V(span + 0.03, 0.095, 0.14), "ACC5D3", M.Metal)
				end
			end
			for _, z in { -5.11, 5.11 } do
				cap(g, "Vermilion bargeboard", panel * F(0, -0.04, z), V(span + 0.24, 0.69, 0.37), tint, M.Wood)
			end
			cap(
				g,
				"Gable face",
				d * F(s * 3.56, eave + rise * 0.4, 14.52) * R(0, -s * math.pi / 2, 0),
				V(0.39, rise * 0.8, 7.12),
				oak,
				M.WoodPlanks,
				false,
				"WedgePart"
			)
			cap(g, "Lamp cap", d * F(5.56 * s, 6.96, 6), V(1.28, 0.39, 1.23), iron, M.Metal)
		end
		cap(g, "Verge beam", d * F(0, eave - 0.29, 14.52), V(15.24, 0.78, 0.76), spruce, M.Wood)
		cap(g, "Gable ridge", d * F(0, eave + rise + 0.25, 10.38), V(0.68, 0.6, 10.75), gold, M.Metal)
		for _, side in { 1, -1 } do
			local crest = d * F(0, eave + 0.72, side == 1 and 14.94 or 5.4)
			coin(g, "Copper rose", crest * R(0, math.pi / 2, 0), V(0.39, 2.51, 2.51), gold)
			coin(g, "Enamel medallion", crest * F(0, 0, 0.21 * side) * R(0, math.pi / 2, 0), V(0.12, 2.11, 2.11), tint)
			cap(g, "Compass needle", crest * F(0, 0, 0.32 * side) * R(0, 0, 0.51), V(0.28, 1.84, 0.15), cream, M.Metal)
		end
		if full then
			local p = cap(g, "Station light", d * F(0, 9.6, 10.32), V(2.21, 0.42, 1.32), cream, M.Neon)
			local light = Instance.new("PointLight")
			light.Parent = p
			light.Range = 15
			light.Brightness = 0.95
			light.Color = H("FFD392")
		end
	end
	local function stairs(m, f, drop)
		-- 14 short physical treads and a continuous level join. Open upper and lower thresholds.
		local g = group(m, "Stone stair")
		local n = 18
		local t = drop / n
		local stride = 14 / n
		for i = 1, n do
			local h = drop - t * (i - 0.5)
			cap(
				g,
				"Dressed stair",
				f * F(0, -drop / 2 - t * (i - 0.5) * 0.5 - 0.06, (-i + 0.5) * stride),
				V(7.25, h + 0.12, stride + 0.014),
				i % 2 == 1 and "7F7379" or "856F68",
				M.Slate,
				true
			)
		end
		for _, sg in { -1, 1 } do
			local x = 3.37 * sg
			beam(g, "Oak handrail", f * V(x, 2.37, 0), f * V(x, 2.37 - drop, -14), 0.34, 0.46, oak, M.Wood, true)
			for _, z in { 0, 7, 14 } do
				cap(g, "Newel", f * F(x, 1.13 - drop * z / 14, -z), V(0.45, 2.87, 0.45), spruce, M.Wood, true)
				cap(g, "Ferrule", f * F(x, 2.62 - drop * z / 14, -z), V(0.53, 0.25, 0.53), gold, M.Metal)
			end
		end
	end
	local function stairsAt(m, d, sign)
		local a = d * V(7.4 * sign, 0, 9.65)
		local b = d * V(21.4 * sign, 0, 9.65)
		stairs(m, CFrame.lookAt(a, b), 12)
		return b - V(0, 12, 0)
	end
	local function makeLine(n, kind, from, to, labelA, labelB, tint, travel, reverse)
		local m = group(parent, n)
		local w = to - from
		local unit = V(w.X, 0, w.Z).Unit * (reverse and -1 or 1)
		local a, b = CFrame.fromMatrix(from, unit, Vector3.yAxis), CFrame.fromMatrix(to, unit, Vector3.yAxis)
		m:SetAttribute("From", a)
		m:SetAttribute("To", b)
		m:SetAttribute("Line", n)
		m:SetAttribute("Dwell", 10)
		m:SetAttribute("Travel", travel)
		m:SetAttribute("Phase", "A")
		local l = station(m, "A", a, labelA, tint)
		local r = station(m, "B", b, labelB, tint)
		local shell = original[kind].Vehicle
		assert(shell.PrimaryPart == shell.Deck and shell.Deck.Anchored, "Requires Edit mode source deck")
		local car = shell:Clone()
		car:PivotTo(a * F(0, -0.46, 0))
		car.Parent = m
		local grade = w.Y / w:Dot(unit)
		for _, p in car:GetChildren() do
			if p:IsA("BasePart") then
				parts += 1
				if table.find({ "Gunwale", "Return", "Fore rail", "Sash", "Prow", "Keel", "Roof" }, p.Name) then
					p.Color = H(tint)
				end
				if kind == "Mine" and (p.Name == "Flanged wheel" or p.Name == "Axle box") then
					local localWheel = a:PointToObjectSpace(p.Position)
					local y = -2.95 + grade * localWheel.X + 0.91 * math.sqrt(1 + grade ^ 2)
					p.CFrame += V(0, y - localWheel.Y, 0)
				end
			end
		end
		if kind == "Boat" then
			for _, sg in { -1, 1 } do
				local after = Instance.new("Trail")
				after.Name = "Silver wake"
				after.FaceCamera = false
				for j = 0, 1 do
					local pin = Instance.new("Attachment")
					pin.Name = "Wave point"
					pin.Position = V(0, -1.04, sg * (4.62 + j * 1.7))
					pin.Parent = car.Deck
					after["Attachment" .. j] = pin
				end
				after.Color = ColorSequence.new(H("D5F2ED"), H("439592"))
				after.Lifetime = 1.65
				after.LightEmission = 0.21
				after.WidthScale = NumberSequence.new(0.2, 1)
				after.Transparency = NumberSequence.new(0.35, 1)
				after.MinLength = 0.18
				after.Parent = car.Deck
			end
		elseif kind == "Mine" then
			for _, sg in { -1, 1 } do
				local yy = -2.95 + grade * sg * 3.87 + 0.91 * math.sqrt(1 + grade ^ 2)
				cap(
					car,
					"Bogie",
					a * F(sg * 3.87, (yy - 0.48) * 0.5, 0),
					V(0.72, math.abs(yy + 0.48), 7.3),
					iron,
					M.Metal
				)
			end
		end
		-- Same original server physics and edge guards. No resident per-route scripts.
		Collection:AddTag(m, "CC08TransitLine")
		lines += 1
		readbacks[n] = { a = { l.X, l.Y, l.Z }, b = { r.X, r.Y, r.Z }, distance = (from - to).Magnitude }
		return m, a, b
	end
	local function aerial(m, a, b, tint, snow)
		local main = a.Position
		local last = b.Position
		for _, d in { a, b } do
			canopy(m, d, tint, snow)
			local p = d * V(0, 19.53, -6.83)
			local q = V(p.X, ground(p) - 1, p.Z)
			post(m, "Tower", q, p, 1.28, iron, M.Metal, true)
			cap(m, "Rim", d * F(0, 18.89, -6.83), V(1.66, 1.31, 1.76), tint, M.Metal)
			for _, s in { -1, 1 } do
				cap(m, "Windress", d * F(s * 5.56, 14.08, 6.5), V(0.65, 10.55, 0.81), iron, M.Metal)
				beam(m, "Underbrace", d * V(s * 5.56, 15.56, 6.5), d * V(s * 2.51, 19.08, 6.5), 0.42, 0.66, oak, M.Wood)
			end
			cap(m, "Crossbar", d * F(0, 19.14, 6.5), V(12.63, 1.26, 1.45), iron, M.Metal)
			cap(m, "Gantry", d * F(0, 19.39, 0), V(0.91, 1.18, 14.97), spruce, M.Wood, true)
			coin(m, "Brass tensioner", d * F(0, 16.54, -6.91) * R(0, math.pi / 2, 0), V(0.95, 3.01, 3.01), gold)
		end
		beam(m, "Lower traveller", main + V(0, 16.5, 0), last + V(0, 16.5, 0), 0.29, 0.29, iron, M.Metal)
		beam(m, "Upper mainstay", main + V(0, 19.4, 0), last + V(0, 19.4, 0), 0.18, 0.18, iron, M.Metal)
	end
	local function viaduct(m, a, b, tint, isCastle)
		-- The horizontal truck stays level; wheel heights track the ruling grade.
		local track = group(m, "Timber viaduct")
		local delta = b.Position - a.Position
		local length = delta.Magnitude
		local side = a.ZVector
		local u = delta.Unit
		local function line(d, z)
			return a.Position + u * d + side * z
		end
		for _, s in { -1, 1 } do
			local function railAt(d)
				return line(d, s * 3.68) - V(0, 3.214, 0)
			end
			beam(track, "Rolled rail", railAt(-6.55), railAt(length + 6.55), 0.67, 0.5, iron, M.Metal, true)
			beam(
				track,
				"Stringer",
				railAt(-6.55) - V(0, 0.87, 0),
				railAt(length + 6.55) - V(0, 0.87, 0),
				1.05,
				1.16,
				spruce,
				M.Wood,
				true
			)
		end
		local n = math.ceil((length + 12) / 5.9)
		for i = 0, n do
			local d = -6 + i * (length + 12) / n
			cap(
				track,
				"Sleepers",
				CFrame.lookAt(line(d, 0) - V(0, 3.75, 0), line(d + 1, 0) - V(0, 3.75, 0)),
				V(9.95, 0.59, 1.45),
				oak,
				M.Wood,
				true
			)
		end
		-- Leave the hamlet's north trail x=36 unobstructed below the viaduct.
		local anchors = math.ceil(length / 18.5)
		for i = 0, anchors do
			local d = i * length / anchors
			local p = line(d, 0)
			if not isCastle or math.abs(p.X - 36) > 8.25 then
				local left, right = line(d, -3.7) - V(0, 4.36, 0), line(d, 3.7) - V(0, 4.36, 0)
				local hl, hr = ground(left), ground(right)
				local low = math.max(hl, hr) + 0.33
				for _, v in { left, right } do
					local floor = v == left and hl or hr
					if floor < v.Y then
						post(track, "Black pine bent", v, V(v.X, floor - 0.98, v.Z), 1.37, spruce, M.Wood)
						if v.Y - floor > 3 then
							cap(
								track,
								"Masonry plinth",
								F(v.X, floor + 0.33, v.Z),
								V(2.75, 2.96, 2.83),
								"595667",
								M.Slate
							)
						end
					end
				end
				if left.Y - low > 4.7 then
					beam(track, "Diagonal brace", left, V(right.X, low, right.Z), 0.69, 0.64, oak, M.Wood)
					beam(track, "Diagonal brace", right, V(left.X, low, left.Z), 0.69, 0.64, oak, M.Wood)
				end
			end
		end
		for _, d in { a, b } do
			canopy(m, d, tint, false)
			for _, s in { -1, 1 } do
				cap(m, "Brake shoes", d * F(0, -2.39, s * 3.68), V(1.23, 1.16, 0.86), tint, M.Metal)
			end
		end
	end
	local function landing(g, n, v, w)
		return block(g, n, F(v - V(0, 0.53, 0)), V(w, 1.06, w), oak, M.WoodPlanks, true)
	end
	-- Preserve the original elevation and gates, and furnish both old Frostline landings.
	local facades = group(parent, "Frostline cabins")
	for _, k in { "From", "To" } do
		canopy(facades, original.Cable:GetAttribute(k), "17605E", true)
	end
	local summit, sa, sb = makeLine(
		"Summit",
		"Cable",
		V(336, 266, -205),
		V(315, 202, -517),
		"HUSHPINE LODGE",
		"GLASSMOUTH",
		"1A636D",
		28.5,
		true
	)
	aerial(summit, sa, sb, "205663", true)
	stairsAt(summit, sa, 1)
	local pass, pa, pb =
		makeLine("Pass", "Mine", V(315, 202, -552), V(164, 158, -624), "LASTMILL", "HUSHPINE LODGE", "9E4837", 17, true)
	viaduct(pass, pa, pb, "953D2F", false)
	local fort, fa, fb =
		makeLine("Castle", "Mine", V(130, 158, -624), V(-78, 198, -624), "CROWNREST", "LASTMILL", "365585", 19, true)
	viaduct(fort, fa, fb, "365585", true)
	stairsAt(fort, fb, -1)
	local volcanic, va, vb = makeLine(
		"Caldera",
		"Cable",
		V(-224, 198, -594),
		V(-498, 162, -570),
		"EMBER BASIN",
		"CASTLE ROAD",
		"7A3142",
		25,
		true
	)
	aerial(volcanic, va, vb, "7A3142", false)
	stairsAt(volcanic, va, -1)
	stairsAt(volcanic, vb, 1)
	-- Through platforms: cross directly to the next ride, or take the branch stair to street level.
	local lodge = group(parent, "Lodge exchange")
	local sb0 = sb * V(0, 0, 9.65)
	local pa0 = pa * V(0, 0, 9.65)
	local elbow = V(304.8, 202.08, -529)
	local elbow2 = V(303.1, 202.08, -541.5)
	local v = V(0, 0.08, 0)
	walk(lodge, "North landing", sb0 + v, elbow, 7.17, false)
	landing(lodge, "Transfer", elbow + V(0, 0.03, 0), 8.25)
	walk(lodge, "Lodge gallery", elbow, elbow2, 7.17, false)
	landing(lodge, "Turn", elbow2 + V(0, 0.03, 0), 7.34)
	walk(lodge, "Southern landing", elbow2, pa0 + v, 7.17, false)
	stairs(lodge, CFrame.lookAt(elbow + V(4, 0, 0), elbow + V(15, 0, 0)), 12.08)
	for _, point in { elbow, elbow2 } do
		stilt(lodge, point, 1.37)
	end
	local transfer = group(parent, "Snow hamlet exchange")
	local pb0 = pb * V(0, 0, 9.65)
	local fa0 = fa * V(0, 0, 9.65)
	local shared = V(146, 158.08, -614.4)
	walk(transfer, "Upper concourse", pb0 + v, shared, 7.35, false)
	walk(transfer, "West landing", shared, fa0 + v, 7.35, false)
	landing(transfer, "Hamlet turn", shared + V(0, 0.02, 0), 8.2)
	stairs(transfer, CFrame.lookAt(shared + V(0, 0, 3.93), shared + V(0, 0, 10)), 12.08)
	stilt(transfer, shared, 1.34)
	-- Wren: a 100-stud open-water run connecting the western foot trail to the south shore lodge road.
	local boat, ba, bb = makeLine(
		"Scenic",
		"Boat",
		V(-4, -2.35, 126),
		V(50, -2.35, 210),
		"SOUTH SHORE",
		"FERN BANK",
		"1B6A69",
		17.5,
		false
	)
	local west = ba * V(0, 0, 9.65)
	local east = bb * V(0, 0, 9.65)
	local westEdge = V(-48.15, 5.58, 135)
	local eastEdge = V(24.6, 17.56, 235.68)
	walk(boat, "Fern pier", west + V(-3, 0.025, 0.48), westEdge, 6.6, true)
	walk(boat, "Fern trail", westEdge, V(-56.5, 3.73, 135), 6.61, false)
	walk(boat, "Lakeside gangway", east + V(-0.22, 0.025, 0.78), eastEdge, 6.62, true)
	walk(boat, "Cedar rest", eastEdge, V(24.6, 17.56, 241.55), 6.61, false)
	walk(boat, "Cedar approach", V(24.6, 17.56, 241.55), V(24.6, 14.56, 247.8), 6.61, false)
	for _, d in { ba, bb } do
		for _, s in { -1, 1 } do
			cap(boat, "Copper bollard", d * F(s * 6.67, 0.39, 12.16), V(1, 0.78, 1), iron, M.Metal)
		end
	end
	local stats = { lines = lines, parts = parts, stations = readbacks }
	assert(lines == 5 and parts < 1450, "Highwild transit budget")
	return stats
end
