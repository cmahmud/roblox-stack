-- The three cradles and the Long Night visitor. All pieces are passive scenery.
return function(parent)
	assert(
		workspace:GetAttribute("CCWorldDeepways") == 10 and not game:GetService("RunService"):IsRunning(),
		"Edit Deepways only"
	)
	local V, F, A, H, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex, Enum.Material
	local cos, sin, pi = math.cos, math.sin, math.pi
	local old = workspace["CC08 Deepwild"].elder
	local report = { parts = 0, eggs = 0, nests = {}, wings = 0 }
	local function rig(name, basis)
		local model = Instance.new("Model")
		model.Name = name
		model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		model:SetAttribute("Basis", basis)
		model.Parent = parent
		return model
	end
	local function shape(g, j, n, f, s, c, k, m)
		local p = Instance.new(k == "w" and "WedgePart" or "Part")
		p.Name = n
		p.Anchored = true
		p.CanTouch = false
		p.CanQuery = false
		p.CanCollide = false
		p.CastShadow = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Material = m or M.SmoothPlastic
		p.Color = H(c)
		if k == "o" then
			p.Shape = Enum.PartType.Ball
		end
		p.Size = s
		p.CFrame = g:GetAttribute("Basis") * f
		if j then
			p:SetAttribute("Joint", j)
		end
		if j == "Flare" or j == "Puff" or g.Name == "Vesper" then
			p.Transparency = 1
		end
		p.Parent = g
		report.parts += 1
		return p
	end
	local function rod(g, j, n, a, b, r, h, c, m)
		return shape(g, j, n, CFrame.lookAt((a + b) * 0.5, b), V(r, h, (a - b).Magnitude + 0.04), c, nil, m)
	end
	local function panel(g, j, a, b, c, width, hue)
		local ab, ac, bc = b - a, c - a, c - b
		if ab.Magnitude > ac.Magnitude and ab.Magnitude > bc.Magnitude then
			a, c = c, a
		elseif ac.Magnitude > bc.Magnitude then
			a, b = b, a
		end
		ab, ac, bc = b - a, c - a, c - b
		local right = ac:Cross(ab).Unit
		local up = bc:Cross(right).Unit
		local back = bc.Unit
		local high = math.abs(ab:Dot(up))
		local l, r = math.abs(ab:Dot(back)), math.abs(ac:Dot(back))
		assert(high > 0.05 and l == l and r == r, "Bad membrane")
		if l > 0.05 then
			shape(g, j, "Silk", CFrame.fromMatrix((a + b) * 0.5, right, up, back), V(width, high, l), hue, "w")
		end
		if r > 0.05 then
			shape(g, j, "Silk", CFrame.fromMatrix((a + c) * 0.5, -right, up, -back), V(width, high, r), hue, "w")
		end
	end
	local function light(p, c, range, value)
		local l = Instance.new("PointLight")
		l.Name = "Warmth"
		l.Brightness = value
		l.Shadows = false
		l.Color = H(c)
		l.Range = range
		l.Parent = p
	end
	-- Position from existing den markers, not from general terrain elevation.
	for i, spec in
		{
			{ "Caldera", "Flint", "CA4534", "6C2E34", "F79140", "FFC76D", "542134", "F4AE72", "7B4D35" },
			{ "Hoarfrost", "Névé", "3A8CBC", "274476", "8FE5F6", "E8FCFF", "19395D", "B5DFEC", "877669" },
			{ "Cumulon", "Chime", "7754BE", "392457", "B59AF5", "FFE58B", "211D48", "DEA8E6", "875937" },
		}
	do
		local keeper, child, hide, shadow, accent, gold, ink, shell, twig = table.unpack(spec)
		local adult = old.Elders[keeper]
		local den = old.Eyries[adult:GetAttribute("Den")]
		local pt = den:GetAttribute("Landing")
		local frame = CFrame.lookAt(pt, pt + den:GetAttribute("Outward")) * F(-11.52, 0.09, -18.52) * A(0, -0.67, 0)
		local g = rig(child, frame)
		g:SetAttribute("Keeper", keeper)
		g:SetAttribute("Element", adult:GetAttribute("Element"))
		g:SetAttribute("Index", i)
		g:SetAttribute("Mood", "Dozing")
		local function p(j, n, f, s, c, k, m)
			return shape(g, j, n, f, s, c, k, m)
		end
		local function link(j, n, a, b, r, h, c, m)
			return rod(g, j, n, a, b, r, h, c, m)
		end
		-- Part.Shape Ball draws its shortest diameter. Keep the bed solid and
		-- hand-layered; use Roblox's built-in sphere mesh for ellipsoidal shells.
		local straw = i == 1 and "9A6942" or i == 2 and "A1C4D6" or "AE855B"
		local grain = i == 1 and "C88646" or i == 2 and "C0D8DD" or "D7A366"
		local weave = i == 2 and M.Snow or M.Fabric
		for u = -3, 3 do
			local width = ({ [0] = 5.55, 5.37, 4.72, 3.26 })[math.abs(u)]
			local h = 0.67 + 0.019 * math.abs(u)
			local slat = p(
				nil,
				u == 0 and "Down" or "Bedding",
				F(0, h * 0.5 - 0.032, 0.696 * u),
				V(width, h, 0.709),
				u % 2 == 0 and straw or grain,
				nil,
				weave
			)
			if u == 0 then
				light(slat, gold, 9, 0.94)
			end
		end
		for u = 1, 6 do
			local t = pi * u / 3
			p(
				nil,
				"Reed",
				F(2.39 * sin(t), 0.696, 2.16 * cos(t)) * A(0.08, t + 0.18, -0.036),
				V(1.58, 0.134, 0.28),
				grain,
				nil,
				M.Wood
			)
		end
		for k = 1, 11 do
			local t = 2 * pi * k / 11
			local u = V(2.81 * sin(t), 0.31 + 0.13 * cos(t) + 0.07 * sin(5 * t), 2.63 * cos(t))
			local cl = k % 2 == 1 and twig or i == 2 and "A0B5BC" or "664032"
			p(
				nil,
				"Woven root",
				F(u) * A(0.11, t, 0.15 * sin(t * 4)),
				V(2.15, 0.48, 0.58),
				cl,
				nil,
				i == 2 and k % 2 == 0 and M.Glacier or M.Wood
			)
			local j = F(u + V(0, 0.33, 0)) * A(-0.21, t + 0.13, -0.15 * cos(3 * t))
			p(nil, "Rim", j, V(2.12, 0.24, 0.39), k % 2 == 1 and "BA874F" or twig, nil, M.Wood)
			if k % 2 == 0 then
				p(
					nil,
					"Scale inlay",
					j * F(0.33, 0.14, 0.035) * A(0.22, -0.33, -0.48),
					V(1.35, 0.58, 0.34),
					k % 4 == 0 and gold or accent,
					"w"
				)
			end
		end
		for k = 1, 2 do
			local j = "Egg" .. k
			local egg = F(k == 1 and -1.46 or -1.36, k == 1 and 1.59 or 1.46, k == 1 and 0.78 or -0.86)
				* A(0.1 * k, 0.21 * k, k == 1 and 0.2 or -0.12)
			local w = k == 1 and 1 or 0.84
			local shellPart = p(j, "Shell", egg, V(1.59, 2.24, 1.67) * w, k == 1 and shell or accent)
			local smooth = Instance.new("SpecialMesh")
			smooth.MeshType = Enum.MeshType.Sphere
			smooth.Parent = shellPart
			for q = 1, 4 do
				local t = q * 1.57 + 0.36 * k
				local spot = egg
					* A(0, t, 0)
					* F(0, (q % 2 == 1 and 0.39 or -0.21) * w, -0.78 * w)
					* A(0.18, 0, q * 0.85)
				p(j, "Freckle", spot, V(0.184, 0.184, 0.184) * w, q == 3 and gold or shadow, "o")
			end
			report.eggs += 1
		end
		-- Baby proportions: large cheek, oversize eyes and tiny stumpy forelegs.
		local origin = F(0.73, 1.35, 0.24)
		local face = origin * F(0, 0.58, -0.86)
		local jaw = face * F(0, -0.29, -0.52)
		g:SetAttribute("Chest", origin)
		g:SetAttribute("Head", face)
		g:SetAttribute("Jaw", jaw)
		p("Chest", "Heart", origin, V(1.41, 1.16, 1.98), hide)
		p("Chest", "Bib", origin * F(0, -0.21, -0.7) * A(0.35, 0, 0), V(1.15, 0.84, 1), gold)
		p("Head", "Crown", face, V(1.73, 1.32, 1.49), hide)
		p("Head", "Snout", face * F(0, -0.075, -0.93), V(1.25, 0.66, 0.82), accent)
		p("Jaw", "Chin", jaw * F(0, -0.205, -0.33), V(1.15, 0.21, 0.91), gold)
		p("Jaw", "Mouth", jaw * F(0, -0.056, -0.33), V(1.12, 0.096, 0.89), ink)
		for _, s in { -1, 1 } do
			local side = s < 0 and "L" or "R"
			local eye = face * F(0.674 * s, 0.085, -0.723) * A(0, -0.61 * s, 0)
			p("Eye", "Eye", eye, V(0.37, 0.51, 0.27), ink, "o")
			p("Eye", "Gleam", eye * F(0.033, 0.084, -0.119), V(0.112, 0.116, 0.083), "FFFFF1", "o", M.Neon)
			p("Head", "Sleep line", eye * F(0, 0, 0.022), V(0.31, 0.057, 0.17), ink)
			p(
				"Head",
				"Ear fan",
				face * F(0.888 * s, -0.16, 0.39) * A(-0.33, s * 0.51, 0),
				V(0.22, 0.65, 1.01),
				accent,
				"w"
			)
			p("Head", "Nose", face * F(0.33 * s, 0.235, -1.157), V(0.13, 0.095, 0.179), ink)
			local h = face * V(0.51 * s, 0.53, 0.24)
			local t = face
				* (i == 1 and V(1.04 * s, 1.01, 0.59) or i == 2 and V(0.81 * s, 1.18, 1.01) or V(0.89 * s, 1.1, 0.65))
			link("Head", "Budding horn", h, t, 0.254, 0.254, gold)
			if i == 1 then
				link("Head", "Ram hook", t, face * V(1.161 * s, 0.65, 0.16), 0.154, 0.19, shadow)
			elseif i == 2 then
				panel(g, "Head", h, t, face * V(1.16 * s, 0.63, 0.75), 0.11, accent)
			else
				link("Head", "Fork", t, face * V(1.24 * s, 1.34, 0.47), 0.105, 0.119, gold, M.Neon)
			end
			local base = origin * F(0.55 * s, 0.18, 0.15)
			g:SetAttribute(side, base)
			local a, b, c, d =
				base.Position,
				base * V(0.81 * s, 0.81, -0.21),
				base * V(1.48 * s, 0.66, 0.62),
				base * V(0.3 * s, -0.13, 1.18)
			panel(g, side, a, b, d, 0.09, hide)
			panel(g, side, b, c, d, 0.09, accent)
			link(side, "Carpus", a, b, 0.145, 0.165, shadow)
			link(side, "Wingtip", b, c, 0.11, 0.15, shadow)
			for _, z in { -0.53, 0.66 } do
				p("Paws", "Paw", origin * F(s * 0.525, -0.55, z), V(0.44, 0.36, 0.58), shadow)
			end
		end
		for k = 1, 3 do
			local j = "Tail" .. k
			local trim = origin * F(0, -0.1, 0.78 + (k - 1) * 0.56)
			g:SetAttribute(j, trim)
			p(j, "Tail", trim * F(0, 0, 0.3), V(0.78 - 0.156 * k, 0.68 - 0.136 * k, 0.705), k == 2 and shadow or hide)
			p(j, "Fin", trim * F(0, 0.22, 0.26) * A(-0.26, 0, 0), V(0.19, 0.53, 0.57), accent, "w")
		end
		for k = 1, 7 do
			p(
				"Puff",
				"Spark" .. k,
				F(),
				V(0.16, 0.28, 0.19),
				k % 2 == 0 and gold or accent,
				i == 2 and "w" or nil,
				M.Neon
			)
			p(
				"Flare",
				"Scale" .. k,
				F(),
				V(0.4, 0.57, 0.41),
				k % 2 == 0 and gold or accent,
				i == 2 and "w" or nil,
				k % 3 == 0 and M.SmoothPlastic or M.Neon
			)
		end
		report.nests[child] = { keeper = keeper, position = { frame.X, frame.Y, frame.Z }, children = #g:GetChildren() }
	end
	-- Vesper: split emerald forewings, amber hindwings and an articulated jade rudder.
	-- Hidden in Edit; the same prebuilt silhouette reappears only during its crossing.
	local g = rig("Vesper", F(14, 325, 18))
	local jade, green, ink, foam, gold, amber = "0B7A76", "34BFAA", "133E50", "C9FFE6", "FFCE75", "EC8F39"
	local function p(j, n, f, s, c, k, m)
		return shape(g, j, n, f, s, c, k, m)
	end
	local function link(j, n, a, b, r, h, c, m)
		return rod(g, j, n, a, b, r, h, c, m)
	end
	p("Root", "Harness", F(), V(10.6, 7.3, 20), jade)
	p("Root", "Keel", F(0, -2.69, -0.23), V(8.63, 2.9, 19.72), foam)
	p("Root", "Hip", F(0, 0, 10), V(8.9, 6.7, 6.1), ink)
	p("Root", "Breast", F(0, 1, -10) * A(0.36, 0, 0), V(8.8, 6.8, 10.3), green)
	p("Root", "Neck", F(0, 2.7, -15) * A(0.46, 0, 0), V(6.4, 6.3, 8.8), jade)
	for k = 1, 6 do
		p(
			"Root",
			"Mane",
			F(0, 4.1 + math.max(0, 3 - k), -18 + 4.2 * k) * A(-0.46, 0, 0),
			V(1.48, 5.9 - 0.51 * k, 4.81),
			k % 2 == 0 and green or gold,
			"w"
		)
	end
	local head = F(0, 4.6, -19)
	g:SetAttribute("Head", head)
	p("Head", "Mask", head, V(8.36, 6.4, 8.12), jade)
	p("Head", "Muzzle", head * F(0, -0.83, -5.34), V(6.33, 3.61, 5.1), green)
	p("Head", "Jaw", head * F(0, -2.66, -4.43), V(6.1, 1.32, 7.15), gold)
	p("Head", "Signet", head * F(0, 2.2, -3.45) * A(-0.52, 0, 0), V(1.98, 3.48, 3.3), gold, "w")
	for _, s in { -1, 1 } do
		local side = s < 0 and "L" or "R"
		p("Head", "Kohl", head * F(s * 4.13, 0.42, -2.4) * A(0.17, 0, 0), V(0.51, 1.6, 3.46), ink)
		p("Head", "Star eye", head * F(s * 4.33, 0.34, -2.7), V(0.45, 0.94, 1.31), gold, nil, M.Neon)
		p("Head", "Nostril", head * F(s * 1.65, 0.91, -6.67), V(0.92, 0.45, 1.45), ink)
		local horn = head * V(s * 2.66, 2, 0.4)
		local kink = head * V(s * 6.45, 6.7, 4.36)
		link("Head", "Horn", horn, kink, 1.61, 1.61, gold)
		link("Head", "Horn tip", kink, head * V(s * 6.69, 9.3, 10.2), 0.81, 0.95, foam)
		link("Head", "Spur", kink, head * V(s * 9.23, 9.2, 4.4), 0.78, 0.89, gold)
		for k = 1, 3 do
			local a = head * V(s * 3.42, 2.41 - k * 1.34, -0.36)
			local b = head * V(s * (10.5 - k), 5 - k * 2.17, 10.45 - k * 1.9)
			local c = head * V(s * 3.61, 1 - k * 1.32, 3.71)
			panel(g, "Head", a, b, c, 0.62, k == 2 and gold or green)
		end
		local whisker = head * V(s * 9.89, -2.3, 0.57)
		link("Head", "Gilt whisker", head * V(s * 2.9, -1.83, -7.32), whisker, 0.44, 0.45, gold)
		link("Head", "Ribbon", whisker, head * V(s * 12.78, -0.76, 9.81), 0.26, 0.29, foam, M.Neon)
		for k = 1, 2 do
			local z = k == 1 and -6 or 6
			local heel = V(s * 4.34, -6.21, z + 3.5)
			link("Root", "Folded thigh", V(s * 3.54, -1.6, z), heel, 2.51, 2.58, ink)
			link("Root", "Foot", heel, heel + V(0, 0.45, 4.31), 1.51, 1.57, jade)
			p("Root", "Claw", F(heel + V(0.1 * s, 0.41, 4.62)) * A(0, pi, 0), V(1.38, 1.2, 2.71), gold, "w")
			local j = side .. k
			local base = F(4 * s, 1.2, z)
			g:SetAttribute(j, base)
			local front = k == 1
			local a, b, c, d, e, f =
				base.Position,
				base * V(s * (front and 23 or 14), front and 7 or 4, front and -11 or 1),
				base * V(s * (front and 55 or 37), 2, front and -7 or 21),
				base * V(s * (front and 32 or 20), 0.23, front and 10 or 21),
				base * V(s * (front and 15 or 7), -0.76, front and 9 or 13),
				base * V(0, -0.55, front and 9 or 5)
			local rim = { c, c:Lerp(d, 0.62) - V(2 * s, 0, 4), d, d:Lerp(e, 0.51) - V(2 * s, 0, 4), e, f, a }
			for u = 1, #rim - 1 do
				panel(
					g,
					j,
					b,
					rim[u],
					rim[u + 1],
					0.38,
					front and (u <= 2 and foam or u <= 4 and green or jade) or (u <= 2 and gold or amber)
				)
			end
			link(j, "Wing root", a, b, 1.86, 1.97, ink)
			link(j, "Thorn", b, b + V(s * 1.04, 1.3, -3.54), 0.73, 1.18, gold)
			link(j, "Wingtip", b, c, 1.05, 1.21, ink)
			link(j, "Gilded edge", b, d, 0.76, 0.79, gold)
			link(j, "Vein", b, e, 0.57, 0.68, ink)
			report.wings += 1
		end
	end
	for k = 1, 9 do
		local j = "Fin" .. k
		local f = F(0, 0, 12 + (k - 1) * 4.6)
		g:SetAttribute(j, f)
		local w = 7.38 - 0.67 * k
		p(j, "Vertebra", f * F(0, 0, 2.3), V(w, w * 0.87, 5.31), k % 3 == 0 and green or jade)
		p(j, "Stripe", f * F(0, -0.33 * w, 2.4), V(w * 0.67, w * 0.26, 5.12), gold)
		p(j, "Quill", f * F(0, w * 0.45, 2.21) * A(-0.54, 0, 0), V(0.87, w * 0.66, 3.61), foam, "w")
		if k == 9 then
			for _, s in { -1, 1 } do
				local a, b, c = f.Position, f * V(s * 7.3, 0.5, 13), f * V(0, 0, 8)
				panel(g, j, a, b, c, 0.49, gold)
				link(j, "Streamer", b, b + V(s * 1.34, 2.1, 9.23), 0.52, 0.66, foam, M.Neon)
			end
		end
	end
	g:SetAttribute("State", "Beyond the pass")
	g:SetAttribute("Period", 780)
	g:SetAttribute("Duration", 46)
	report.visitor = #g:GetChildren()
	return report
end
