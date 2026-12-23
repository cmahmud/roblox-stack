-- Deepways, the Ochre Cistern. Original block masonry, not historical third-party assets.
return function(parent)
	local W = workspace
	local V, C, A, H, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex, Enum.Material
	assert(
		game.PlaceId == 0
			and game.GameId == 0
			and W:GetAttribute("CCWorldDeepways") == 10
			and not game:GetService("RunService"):IsRunning()
	)
	local pState = W:FindFirstChild("CC10 Deepways")
	local survey = pState and pState:FindFirstChild("depth")
	local datum = survey and survey:GetAttribute("Cistern")
	local origin = if typeof(datum) == "Vector3" then datum else V(-86, 8, -715)
	assert(typeof(origin) == "Vector3", "Cistern pad coordinates needed")
	local base = C(origin) * A(0, math.pi, 0)
	local function model(n, o)
		local g = Instance.new("Model")
		g.Name = n
		g.Parent = o or parent
		return g
	end
	local temple = model("Ochre Cistern")
	temple:SetAttribute("Base", origin)
	local court = model("Vault court", temple)
	local gate = model("Bronze flood gate", temple)
	local puzzle = model("Carved mechanisms", temple)
	local bridge = model("Sluice drawbridge", temple)
	local N = 0
	local function part(o, n, c, s, col, mat, solid)
		local p = Instance.new("Part")
		p.Name = n
		p.CFrame = base * c
		p.Size = s
		p.Color = H(col)
		p.Material = mat
		p.Anchored = true
		p.CanCollide = solid == true
		p.CanQuery = solid == true
		p.CanTouch = false
		p.CastShadow = mat ~= M.Neon
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = o
		N += 1
		return p
	end
	local function light(p, col, r, m)
		local l = Instance.new("PointLight")
		l.Color = H(col)
		l.Range = r
		l.Brightness = m
		l.Shadows = false
		l.Parent = p
	end
	local function beam(o, n, a, b, width, height, col, mat, solid)
		local d = b - a
		return part(
			o,
			n,
			CFrame.lookAt((a + b) * 0.5, b, math.abs(d.Unit.Y) > 0.97 and V(0, 0, 1) or V(0, 1, 0)),
			V(width, height, d.Magnitude + 0.075),
			col,
			mat,
			solid
		)
	end
	local function inscription(p, txt)
		local g = Instance.new("SurfaceGui", p)
		g.Face = Enum.NormalId.Front
		g.CanvasSize = Vector2.new(532, 190)
		local l = Instance.new("TextLabel", g)
		l.Size = UDim2.fromScale(0.94, 0.90)
		l.Position = UDim2.fromScale(0.03, 0.04)
		l.BackgroundTransparency = 1
		l.Text = txt
		l.Font = Enum.Font.Garamond
		l.TextScaled = true
		l.TextColor3 = H("DED1AD")
	end
	local amber, stone, deep, brass, trim = "BA915A", "9B7553", "4C3C3A", "AD7850", "D2AF7B"
	-- A recessed side hall with an approach aligned to the cave's north/south entrance.
	part(court, "Flag floor", C(0, -0.14, -4), V(37, 1.04, 42), stone, M.Cobblestone, true)
	part(court, "Wet niche floor", C(0, -0.1, 23), V(40, 0.9, 15), deep, M.Slate, true)
	part(court, "Low cistern bed", C(20, -0.34, -5), V(39, 0.63, 29), deep, M.Slate, false)
	for side = -1, 1, 2 do
		for k = 1, 6 do
			local z = -20 + (k - 1) * 5.05
			part(
				court,
				"Dressed sandstone shoulder",
				C(side * 18.1, 3.2, z),
				V(1.64, 6.8, 4.94),
				k % 2 == 0 and "866A50" or stone,
				M.Cobblestone,
				true
			)
		end
		for k = 0, 4 do
			local x = -14 + 7 * k
			local z = side * 13
			part(court, "Arcade colonnade footing", C(x, 0.48, z), V(2.18, 1.06, 2.05), deep, M.Slate, true)
			part(court, "Square stone column", C(x, 4.11, z), V(1.09, 6.2, 1.1), amber, M.Sandstone, true)
			part(court, "Carved capital", C(x, 7.03, z), V(1.62, 0.62, 1.59), trim, M.Sandstone, true)
			if k < 4 then
				for v = 0, 8 do
					local theta = 0.36 + (math.pi - 0.72) * v / 8
					local arcX = x + 3.5 + 3.35 * math.cos(theta)
					local arcY = 6.2 + 3.35 * math.sin(theta)
					part(
						court,
						"Tapered voussoir",
						C(arcX, arcY, z) * A(0, 0, theta - math.pi / 2),
						V(1.22, 0.82, 1.35),
						v % 3 == 0 and trim or amber,
						M.Sandstone,
						true
					)
				end
			end
		end
	end
	for k = 0, 6 do
		local x = -15 + k * 5
		part(court, "Lintel roof rib", C(x, 10.2, -0.7), V(0.43, 0.8, 28.8), deep, M.Wood, true)
	end
	local tablet = part(court, "Eroded carved lintel", C(0, 6.57, 11.83), V(10.8, 2.1, 0.48), deep, M.Slate, false)
	inscription(tablet, "Rain falls first. The stream bends.\nThe roots drink last.")
	local symbolSet = {
		{ { 0, 0.03, 0, 0.14 }, { 0, 0.37, 0, 0.31 }, { -0.43, 0.08, 0.58, 0.09 }, { 0.43, 0.08, -0.55, 0.08 } },
		{ { -0.56, 0.20, 0.42, 0.1 }, { 0, 0.11, 0.47, 0.12 }, { 0.56, 0.21, -0.4, 0.09 }, { 0, -0.34, 0, 0.24 } },
		{ { 0, 0.41, 0, 0.19 }, { -0.45, 0.06, 0, 0.13 }, { 0.45, 0.06, 0, 0.13 }, { 0, -0.39, 0, 0.20 } },
	}
	for i = 1, 3 do
		local x = -8 + 8 * (i - 1)
		local d = model("Dial " .. i, puzzle)
		d:SetAttribute("Index", i)
		d:SetAttribute("Value", 0)
		part(d, "Square plinth", C(x, 1.05, 5.6), V(2.36, 2.16, 2), deep, M.Slate, true)
		local disc = part(d, "Turntable", C(x, 2.36, 5.6), V(1.71, 0.38, 1.65), brass, M.Metal, true)
		disc:SetAttribute("Home", disc.CFrame)
		for k, row in symbolSet[i] do
			local q = part(
				d,
				"Embossed spokes",
				C(x + row[1], 2.586, 5.6 + row[2]) * A(0, row[3], 0),
				V(row[4] + 0.34, 0.06, 0.16),
				k == i and "FFD789" or trim,
				M.Metal,
				false
			)
			q:SetAttribute("Home", q.CFrame)
		end
		local pointer = part(d, "Pointer", C(x, 2.63, 4.91), V(0.22, 0.13, 0.61), "F0CD91", M.Metal, false)
		pointer:SetAttribute("Home", pointer.CFrame)
		for k = 0, 2 do
			local ang = k * math.pi * 2 / 3
			local q = part(
				d,
				"Rim stamp",
				C(x, 2.31, 5.6) * A(0, ang, 0) * C(0, 0, -1.18),
				V(0.24, 0.18, 0.33),
				stone,
				M.Sandstone,
				false
			)
			if k == ({ 1, 2, 1 })[i] then
				q.Size = V(0.33, 0.28, 0.34)
				q.Color = H("D1BC93")
			end
		end
		part(d, "Pressure tread", C(x, 0.395, 2.38), V(2.96, 0.10, 2.68), "8A6145", M.Metal, true)
		part(d, "Worn thumb mark", C(x, 0.48, 2.44), V(0.57, 0.045, 0.88), trim, M.Sandstone, false)
		local prompt = Instance.new("ProximityPrompt", disc)
		prompt.Name = "Turn"
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.ActionText = "Turn stone"
		prompt.ObjectText = "Carved dial"
		prompt.MaxActivationDistance = 7
		prompt.RequiresLineOfSight = true
	end
	-- Four alternating masonry offsets give a recessed workshop behind the actual mechanical leaves.
	for side = -1, 1, 2 do
		part(court, "Floodgate stone jamb", C(side * 4.66, 4.15, 18.15), V(1.72, 8.45, 2.52), amber, M.Sandstone, true)
		part(court, "Vault return wall", C(side * 6.15, 4.4, 19.8), V(1.32, 8.8, 17), stone, M.Cobblestone, true)
		for k = 0, 3 do
			part(
				court,
				"History light cage",
				C(side * 5.25, 3.25, 21 + k * 2.1),
				V(0.49, 0.61, 0.41),
				"434041",
				M.Metal,
				false
			)
		end
		local g = part(court, "Secret wick", C(side * 4.9, 4.25, 26.55), V(0.47, 1.18, 0.52), "EBAF64", M.Neon, false)
		light(g, "FFC685", 17, 0.92)
		local slab = part(
			gate,
			side == -1 and "Left" or "Right",
			C(side * 2.08, 4.04, 18),
			V(4.16, 8.35, 0.81),
			"765436",
			M.Metal,
			true
		)
		slab:SetAttribute("Home", slab.CFrame)
		slab:SetAttribute("Slide", side * 4.65)
		for k = 1, 4 do
			local x = side * 2.08 - 1.42 + (k - 1) * 0.95
			local q = part(gate, "Bolt and band", C(x, 4.04, 17.54), V(0.17, 8.1, 0.24), trim, M.Metal, false)
			q:SetAttribute("Home", q.CFrame)
			q:SetAttribute("Slide", side * 4.65)
		end
	end
	for _, side in { -1, 1 } do
		part(court, "Archive return wing", C(side * 4.55, 4.2, 29.9), V(4.55, 8.4, 1.45), stone, M.Sandstone, true)
		part(court, "Arcade arch cap", C(0, 9.89, side * 13), V(31.8, 0.58, 1.45), deep, M.Wood, true)
	end
	local token = part(court, "Buried watershed plaque", C(4.55, 4.5, 29.11), V(3.9, 2.41, 0.28), deep, M.Slate, false)
	inscription(token, "The old waters\nnever forgot their way.")
	for k = 1, 5 do
		part(
			court,
			"Recovered earthen jar",
			C(-4 + k * 1.3, 1.22, 27.2 + (k % 2) * 0.37) * A(0, k * 0.22, 0),
			V(0.58 + k * 0.12, 1.1, 0.66 + k * 0.06),
			k % 2 == 0 and amber or "703F39",
			M.SmoothPlastic,
			false
		)
	end
	for _, x in { -14.5, 14.5 } do
		local p = part(court, "Vault lantern", C(x, 5.64, -5.5), V(0.7, 1.03, 0.72), "F4C17D", M.Neon, false)
		light(p, "FEC68C", 24, 1.21)
		beam(court, "Hammered lantern hanger", V(x, 6.18, -5.5), V(x, 10, -5.5), 0.14, 0.14, "634D42", M.Metal, false)
	end
	-- A genuine moving shortcut over a shallow ornamental watercourse, with an always-open stone bypass.
	local hinge = C(23, 1.1, -14)
	bridge:SetAttribute("Hinge", base * hinge)
	local north = part(bridge, "Near abutment", C(23, 0.52, -16.3), V(11.72, 1.47, 5), stone, M.Cobblestone, true)
	part(bridge, "Far abutment", C(23, 0.52, 5.3), V(11.72, 1.47, 4.82), stone, M.Cobblestone, true)
	part(bridge, "Bypass ledge", C(33.8, 0.57, -4.4), V(4.96, 1.6, 27.6), stone, M.Cobblestone, true)
	local pool = part(bridge, "Glazed sluice channel", C(23, 0.28, -5.1), V(10.6, 0.07, 16.1), "32716F", M.Glass, false)
	pool.Transparency = 0.26
	for k = 1, 14 do
		local q = part(
			bridge,
			"Hinged oak tread",
			C(23, 1.19, -14 + (k - 0.5) * 1.24),
			V(6.8, 0.31, 1.28),
			"764B37",
			M.WoodPlanks,
			true
		)
		q:SetAttribute("Rest", (base * hinge):ToObjectSpace(q.CFrame))
	end
	for _, x in { 19.7, 26.3 } do
		local rail = part(bridge, "Rail", C(x, 3.13, -5.24), V(0.23, 0.3, 17.8), "805337", M.Wood, true)
		rail:SetAttribute("Rest", (base * hinge):ToObjectSpace(rail.CFrame))
		for i = 0, 3 do
			local pole =
				part(bridge, "Hinged newel", C(x, 2.16, -13.4 + i * 5.35), V(0.38, 2.26, 0.34), "4A382F", M.Wood, true)
			pole:SetAttribute("Rest", (base * hinge):ToObjectSpace(pole.CFrame))
		end
	end
	local handle = part(
		bridge,
		"Sluice lever",
		C(27.59, 2.62, -15.98) * A(0, 0, -0.26),
		V(0.41, 2.04, 0.45),
		"9A6A48",
		M.Metal,
		true
	)
	part(bridge, "Catch tread", C(29.91, 0.36, -16.95), V(2.82, 0.17, 2.91), "855C43", M.Metal, true)
	local pr = Instance.new("ProximityPrompt", handle)
	pr.Name = "Throw"
	pr.ActionText = "Work lever"
	pr.ObjectText = "Sluice counterweight"
	pr.MaxActivationDistance = 7
	pr.RequiresLineOfSight = true
	for _, x in { 19, 27 } do
		local p = part(bridge, "Signal glass", C(x, 3.6, -16.5), V(0.58, 0.64, 0.52), "6CC9AD", M.Neon, false)
		light(p, "96E8BC", 8, 0.45)
	end
	-- A small roofed well remembers the circular stone well in the owner-supplied 2017 recording.
	local well = model("Old well", temple)
	for i = 1, 12 do
		local t = i / 12 * math.pi * 2
		part(
			well,
			"Ring course",
			C(-9 + 3.45 * math.cos(t), 1.13, -11 + 3.45 * math.sin(t)) * A(0, math.pi / 2 - t, 0),
			V(1.95, 2.14, 1.18),
			i % 2 == 0 and stone or amber,
			M.Cobblestone,
			true
		)
	end
	part(well, "Water glint", C(-9, 1.43, -11), V(5.85, 0.065, 5.85), "4D8983", M.Glass, false)
	for _, x in { -12.8, -5.2 } do
		part(well, "Well stanchion", C(x, 2.64, -11), V(0.49, 5.62, 0.51), deep, M.Wood, true)
	end
	for i = -1, 1, 2 do
		part(
			well,
			"Gabled cap",
			C(-9, 5.6, -11 + i * 1.34) * A(i * 0.35, 0, 0),
			V(9.1, 0.38, 3.04),
			"7B4A35",
			M.WoodPlanks,
			true
		)
	end
	beam(well, "Hand roller", V(-12.5, 3.47, -11), V(-5.5, 3.47, -11), 0.37, 0.44, "9E794E", M.Wood, false)
	part(well, "Sisal drop", C(-9, 2.8, -11), V(0.10, 1.56, 0.10), "9F8964", M.Fabric, false)
	temple:SetAttribute("Open", false)
	return { parts = N, base = tostring(origin) }
end
