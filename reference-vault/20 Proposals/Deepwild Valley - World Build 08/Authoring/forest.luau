-- Deepwild 08 • Lanternfold, a close-up flower trail on the inside of the Bluecap bend.
-- Install into an unparented module folder. Never changes the terrain, legacy canopy or path.
return function(parent)
	assert(not game:GetService("RunService"):IsRunning() and workspace:GetAttribute("CCWorldDeepwild") == 8)
	local V, F, A, H, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex, Enum.Material
	local report = { flowers = 0, hooks = 0, creatures = 0, lamps = 0, parts = 0, roots = {} }
	local function model(owner, n)
		local m = Instance.new("Model")
		m.Name = n
		m.Parent = owner
		return m
	end
	local glade = model(parent, "Lanternfold")
	local function box(owner, n, cf, size, color, mat, shape)
		local p = Instance.new("Part")
		p.Name = n
		p.Size = size
		p.CFrame = cf
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Material = mat or M.SmoothPlastic
		p.Color = H(color)
		if shape then
			p.Shape = shape
		end
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = owner
		report.parts += 1
		return p
	end
	-- Persist a true hinge through Save/Reopen and replication (WorldPivot is not replicated).
	local function pivot(m, cf)
		local part = assert(m:FindFirstChildWhichIsA("BasePart"))
		part.PivotOffset = part.CFrame:ToObjectSpace(cf)
		m.PrimaryPart = part
	end
	local function shaft(o, name, a, b, w, d, col)
		local axis = if math.abs((b - a).Unit.Y) > 0.90 then Vector3.zAxis else Vector3.yAxis
		return box(o, name, CFrame.lookAt((a + b) * 0.5, b, axis), V(w, d, (a - b).Magnitude + 0.08), col)
	end
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Include
	ray.FilterDescendantsInstances = { workspace.Terrain }
	ray.IgnoreWater = false
	local function foot(x, z)
		assert((x <= 228 or x >= 242) and z <= 45 and z >= 6, "Bluecap walk exclusion")
		local hit = workspace:Raycast(V(x, 33, z), V(0, -48, 0), ray)
		assert(
			hit and hit.Normal.Y > 0.80 and hit.Position.Y > 3 and hit.Material ~= M.Water,
			("Unstable bed %.1f %.1f"):format(x, z)
		)
		return hit.Position
	end
	local function rooted(name, kind, x, z, lookX, lookZ, phase)
		local at = foot(x, z)
		local cf = CFrame.lookAt(at, V(lookX, at.Y, lookZ))
		local m = model(glade, name)
		m:SetAttribute("Habit", kind)
		m:SetAttribute("Rest", cf)
		m:SetAttribute("Beat", phase)
		report.roots[name] = tostring(at)
		return m, cf
	end
	local function ribbon(m, f, s, ang, h, l, col, tip)
		local mid = f * A(0, ang, 0) * A(0, 0, h)
		box(m, "Pleated blade", mid * F(l * 0.44 * s, 0, 0), V(l, 0.22, 0.86) * s, col)
		box(
			m,
			"Turned point",
			mid * F(l * 0.89 * s, 0, 0) * A(0, 0, -0.34) * F(0.47 * s, 0, 0),
			V(1.13, 0.16, 0.52) * s,
			tip
		)
	end
	-- The corollas sit at several heights, facing the path and not the sky.
	-- Only the anther, pollen and narrow heart markings glow; most of the plant shades naturally.
	local inks = {
		{ "9F294C", "E44B53", "F88744", "FFCC64", "FFE28B" },
		{ "51346E", "8951BF", "C283D8", "FFBC8D", "FFE493" },
		{ "14535F", "168C94", "69CDB3", "B4EDAD", "BCF9CB" },
	}
	local function poppy(name, x, z, focusX, focusZ, h, s, k, tilt, roll, lit)
		local m, b = rooted(name, "Moonbloom", x, z, focusX, focusZ, k + x * 0.213)
		local c = inks[k]
		local start = b * V(0, -0.59, 0)
		local bend = b * V(0.53 * s, 0.57 * h, 0.22 * s)
		local endPt = b * V(-0.15 * s, h, -0.62 * s)
		shaft(m, "Reeded cane", start, bend, 0.56 * s, 0.49 * s, "235B49")
		shaft(m, "Tender cane", bend, endPt, 0.46 * s, 0.43 * s, "4C934C")
		for j = 1, 4 do
			ribbon(
				m,
				b * F(0.2 * s, 0.22 + 0.21 * j, 0),
				s,
				math.pi * j / 2 + roll,
				0.4 + 0.23 * (j % 3),
				1.65 + 0.29 * j,
				if j % 2 == 0 then "2D7960" else "478E47",
				"89B65C"
			)
		end
		ribbon(m, F(bend) * b.Rotation, s, 1.07, 0.36, 2.0, "407443", "99C456")
		local f = F(endPt) * b.Rotation * A(-tilt, roll, 0)
		box(
			m,
			"Receptacle",
			f * F(0, -0.26 * s, 0) * A(0, 0, math.pi / 2),
			V(0.56, 1.55, 1.55) * s,
			"5E9C5C",
			M.SmoothPlastic,
			Enum.PartType.Cylinder
		)
		for j = 1, 6 do
			local spoke = f * A(0, j * math.pi / 3, 0)
			local leaf = model(m, "Fan")
			local bearing = spoke * F(0.28 * s, 0, 0)
			local r = bearing * A(0, 0, 0.18 + 0.12 * (j % 2))
			box(leaf, "Throat", r * F(0.51 * s, 0, 0), V(1.22, 0.4, 1.16) * s, c[1])
			local paddle = r * F(0.95 * s, 0, 0) * A(0, 0, 0.18)
			box(leaf, "Silk", paddle * F(0.64 * s, 0, 0), V(1.50, 0.35, 1.82) * s, c[2])
			local lip = paddle * F(1.28 * s, 0, 0) * A(0, 0, -0.29 - 0.12 * (j % 2))
			box(leaf, "Lacquered lip", lip * F(0.42 * s, 0, 0), V(0.94, 0.30, 1.50) * s, c[3])
			box(leaf, "Scallop", lip * F(1.02 * s, 0, 0), V(0.38, 0.23, 0.89) * s, c[3])
			box(leaf, "Nectar dash", paddle * F(0.39 * s, 0.179 * s, 0), V(0.68, 0.071, 0.21) * s, c[4], M.Neon)
			pivot(leaf, bearing)
			leaf:SetAttribute("Index", j)
		end
		box(
			m,
			"Pollen ring",
			f * F(0, 0.30 * s, 0) * A(0, 0, math.pi / 2),
			V(0.42, 1.70, 1.70) * s,
			"CE7427",
			M.SmoothPlastic,
			Enum.PartType.Cylinder
		)
		local core = box(
			m,
			"Lamp",
			f * F(0, 0.60 * s, 0) * A(0, 0, math.pi / 2),
			V(0.36, 1.34, 1.34) * s,
			c[5],
			M.Neon,
			Enum.PartType.Cylinder
		)
		for j = 1, 3 do
			local stem = f * A(0, j * 2 * math.pi / 3, 0) * F(0.35 * s, 0.73 * s, 0) * A(0, 0, -0.24)
			box(m, "Filament", stem * F(0, 0.20 * s, 0), V(0.11, 0.58, 0.11) * s, "D97821")
			box(m, "Anther", stem * F(0, 0.51 * s, 0), V(0.27, 0.25, 0.29) * s, c[4], M.Neon)
		end
		if lit then
			local l = Instance.new("PointLight")
			l.Color = H(c[4])
			l.Range = 12 * s
			l.Brightness = 0.65
			l.Shadows = false
			l.Parent = core
			report.lamps += 1
		end
		for j = 1, 3 do
			local seed =
				box(m, "Dust", F(endPt + V(j - 2, 1.8 + j * 0.44, 0.71)), V(0.105, 0.105, 0.105) * s, c[4], M.Neon)
			seed:SetAttribute("Index", j)
		end
		report.flowers += 1
	end
	poppy("Cairnfire", 247, 30.2, 235, 41, 8.16, 1.27, 1, 1.25, 0.24, true)
	poppy("Bywater", 227.3, 26.1, 235, 39, 5.7, 0.91, 3, 1.17, 0.58, true)
	poppy("Bluebell sun", 245, 11, 236, 26, 6.5, 1.07, 2, 1.08, 0.68, true)
	poppy("Tangerine", 225.7, 15.2, 235, 24, 4.5, 0.74, 1, 1.02, 0.92, false)
	poppy("Rainbird", 257.1, 20.5, 249, 22, 7.35, 1.14, 3, 1.26, 0.39, true)
	-- Gold croziers form the visual breadcrumb trail to two quiet hollows.
	local function crook(name, x, z, yaw, s)
		local m, f = rooted(name, "Crozier", x, z, x + math.sin(yaw), z + math.cos(yaw), 0.37 * x + z)
		for j = 1, 3 do
			ribbon(m, f * F(0, 0.12, 0), s * 0.68, j * math.pi * 2 / 3, j * 0.26 + 0.27, 1.68, "246555", "66A982")
		end
		local prev = f * V(0, -0.39, 0)
		local pieces = {
			{ -0.12, 2.47 },
			{ 0.23, 3.14 },
			{ 0.94, 3.25 },
			{ 1.42, 2.87 },
			{ 1.41, 2.29 },
			{ 1.01, 2.04 },
			{
				0.73,
				2.3,
			},
		}
		for j, d in ipairs(pieces) do
			local q = f * (V(d[1], d[2], 0) * s)
			shaft(
				m,
				"Fiddle neck",
				prev,
				q,
				(0.29 - 0.015 * j) * s,
				0.22 * s,
				if j <= 2 then "528248" elseif j <= 4 then "A8B747" else "D09231"
			)
			prev = q
		end
		box(m, "Glow pearl", F(prev) * A(0.6, 0, 0.65), V(0.39, 0.36, 0.39) * s, "FFB54E", M.Neon)
		pivot(m, f)
		report.hooks += 1
	end
	crook("Amber curl", 244.9, 44.7, 0.4, 1.17)
	crook("Bridge curl", 242.8, 43.1, 1.44, 0.7)
	crook("Longbow", 242.9, 14.7, 0.53, 0.91)
	crook("Fiddle", 249.9, 17.7, -1.34, 1.09)
	crook("East crook", 253.5, 30.1, 1.23, 0.81)
	crook("Rabbit fern", 257.2, 32.2, -1.8, 1.18)
	crook("Burnside", 227.5, 8.1, -0.45, 1.09)
	-- Both animals are seated between rather than on the live trail. Moving ears,
	-- articulated heads and brush animate from noncolliding, rooted poses.
	local function neighbor(name, x, z, aimX, aimZ, hare)
		local m, f = rooted(name, "Watcher", x, z, aimX, aimZ, if hare then 4.5 else 1.1)
		local fur = if hare then "467D86" else "C25125"
		local flank = if hare then "69AFA5" else "E78030"
		local cream = if hare then "CAE9CA" else "FFE098"
		local dark = if hare then "1B4653" else "602D35"
		local spark = if hare then "E9E572" else "98EDBF"
		local function body(name, cf, s, col)
			return box(m, name, f * cf, s, col)
		end
		body("Belly", F(0, 0.69, 0.16), V(1.22, 1.18, 1.37), fur)
		body("Bib", F(0, 0.76, -0.52), V(0.79, 0.97, 0.35), cream)
		for _, d in { -1, 1 } do
			body("Hind paw", F(d * 0.58, 0.28, 0.23), V(0.50, 0.79, 1.09), flank)
			body("Toes", F(d * 0.39, 0.14, -0.68), V(0.38, 0.46, 0.63), cream)
		end
		local b = f * F(0, 1.18, -0.4)
		local head = model(m, "Mask")
		local function mask(n, c, size, tint, shine)
			return box(head, n, b * c, size, tint, if shine then M.Neon else M.SmoothPlastic)
		end
		mask("Face", F(0, 0.42, -0.11), V(1.45, 1.08, 1.04), flank)
		mask("Brow", F(0, 0.97, -0.05), V(1.08, 0.22, 0.84), fur)
		mask("Snout", F(0, 0.16, -0.69), V(0.74, 0.39, if hare then 0.34 else 0.58), cream)
		mask("Nose", F(0, 0.25, if hare then -0.88 else -0.99), V(0.25, 0.15, 0.15), dark)
		for _, d in { -1, 1 } do
			mask("Cheek", F(d * 0.57, 0.15, -0.48) * A(0, 0, 0.24 * d), V(0.49, 0.32, 0.43), cream)
			mask("Eye", F(d * 0.39, 0.56, -0.646), V(0.17, 0.25, 0.084), "202431")
			mask("Glint", F(d * 0.39 - 0.035, 0.61, -0.697), V(0.069, 0.081, 0.037), spark, true)
			local ear = model(head, if d < 0 then "Far" else "Near")
			local hinge = b * F(d * 0.49, 0.88, 0)
			local file = hinge * A(0, 0, -d * (if hare then 0.14 else 0.33))
			local length = if hare then 1.27 else 0.65
			box(ear, "Ear", file * F(0, length * 0.45, 0), V(0.43, length, 0.35), fur)
			box(ear, "Warm side", file * F(0, length * 0.55, -0.178), V(0.23, length * 0.71, 0.067), cream)
			box(ear, "Tip", file * F(0, length, 0), V(0.29, 0.29, 0.29), dark)
			if hare then
				box(ear, "Frond", file * F(d * 0.21, 0.9, 0) * A(0, 0, -d * 0.74), V(0.21, 0.62, 0.23), "86A33C")
			end
			box(ear, "Leaflet", file * F(0, length + 0.23, 0) * A(0, 0, d * 0.35), V(0.18, 0.34, 0.18), spark, M.Neon)
			pivot(ear, hinge)
			ear:SetAttribute("Socket", b:ToObjectSpace(hinge))
		end
		pivot(head, b)
		head:SetAttribute("Rest", b)
		local tail = model(m, "Brush")
		local joint = f * F(0, 0.56, 0.62)
		if hare then
			box(tail, "Puff", joint * F(0, 0.21, 0.37) * A(-0.36, 0.45, -0.23), V(0.74, 0.73, 0.74), cream)
		else
			box(tail, "Brush", joint * F(0.52, 0.1, 0.41) * A(0, -0.53, 0.12), V(1.72, 0.64, 0.67), fur)
			box(tail, "Flag", joint * F(1.39, 0.46, 0.70) * A(0, -0.22, 0.93), V(1.32, 0.84, 0.84), flank)
			box(tail, "Tip", joint * F(1.73, 1.09, 0.79) * A(0, 0, 1.46), V(0.74, 0.65, 0.63), cream)
		end
		pivot(tail, joint)
		tail:SetAttribute("Rest", joint)
		for _, d in { -1, 1 } do
			local q = f * F(d * 1.24, 0.08, -1.32)
			ribbon(m, q, 0.77, if d == 1 then 0.32 else 2.8, 0.85, 1.97, "245F4E", "6D9E46")
			ribbon(m, q, 0.65, if d == 1 then 3.43 else -0.14, 1.12, 1.62, "467F4A", "ADC45A")
		end
		report.creatures += 1
	end
	neighbor("Rusk", 246.7, 16.4, 237, 20, false)
	neighbor("Locket", 255.3, 32.6, 246, 25, true)
	assert(report.parts <= 450)
	glade:SetAttribute("Count", report.parts)
	return report
end
