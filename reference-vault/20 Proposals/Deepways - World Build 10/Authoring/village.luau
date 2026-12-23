-- Deepways 10. Authoring-only, originals in native Parts. +Z is the front of each house.
-- Physical doors are open; their jambs are not invisible blockers. No private assets.
return function(parent)
	assert(
		not game:GetService("RunService"):IsRunning()
			and game.PlaceId == 0
			and game.GameId == 0
			and workspace:GetAttribute("CCWorldDeepways") == 10,
		"Local World 10 Edit only"
	)
	assert(not parent.Parent and #parent:GetChildren() == 0, "Install into a new staging folder")
	local V, F, A, H, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex, Enum.Material
	local pi = math.pi
	local wood, plank, stone, cobble, metal, slate, cloth, lit, glaze =
		M.Wood, M.WoodPlanks, M.Limestone, M.Cobblestone, M.Metal, M.Slate, M.Fabric, M.Neon, M.SmoothPlastic
	local dark, cedar, oak, wheat, gold, brass, coal, blue, berry, sea, light, ink, brick, glass =
		"392834",
		"714031",
		"AF6939",
		"F6D896",
		"EAB442",
		"AE6234",
		"423D52",
		"2B497C",
		"A02E41",
		"14696A",
		"FFB24F",
		"242939",
		"AC543B",
		"7BD4C3"
	local report = { parts = 0, colliders = 0, lights = 0, ground = {}, sites = {}, seats = 0 }
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Include
	ray.FilterDescendantsInstances = { workspace.Terrain }
	local function ground(x, z, y)
		local hit = workspace:Raycast(V(x, y + 16, z), V(0, -32, 0), ray)
		assert(
			hit and hit.Material ~= M.Water and hit.Normal.Y > 0.92 and math.abs(hit.Position.Y - y) < 4.1,
			("Check pad %s,%s before installing"):format(x, z)
		)
		return hit.Position.Y
	end
	local depth = ground(120, -700, 8)
	report.depth = depth
	local owner, basis, site
	local function model(parentModel, n)
		local g = Instance.new("Model")
		g.Name = n
		g.Parent = parentModel
		return g
	end
	local function begin(name, x, z, y, yaw)
		local base = ground(x, z, y)
		if y == 8 then
			assert(math.abs(base - depth) < 0.7, "Uneven deep street at " .. name)
		end
		site = model(parent, name)
		site.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		report.ground[name] = base
		report.sites[name] = 0
		basis = F(x, base + 0.8, z) * A(0, yaw or 0, 0)
		site:SetAttribute("Floor", basis)
		owner = site
	end
	local function p(name, x, y, z, w, h, d, c, material, solid, turn, kind)
		local inst = Instance.new(kind or "Part")
		inst.Name = name
		inst.Anchored = true
		inst.Size = V(w, h, d)
		inst.CFrame = basis * F(x, y, z) * (turn or F())
		inst.Color = H(c)
		inst.Material = material or wood
		inst.TopSurface = Enum.SurfaceType.Smooth
		inst.BottomSurface = Enum.SurfaceType.Smooth
		inst.CanCollide = solid == true
		inst.CanQuery = inst.CanCollide
		inst.CanTouch = kind == "Seat"
		inst.CastShadow = material ~= lit and w + h + d > 3.5
		inst.Parent = owner
		report.parts += 1
		report.sites[site.Name] += 1
		if solid then
			report.colliders += 1
		end
		if kind == "Seat" then
			report.seats += 1
		end
		return inst
	end
	local function coin(name, x, y, z, height, diam, c, mat, side)
		local f = if side then A(0, pi / 2, 0) else A(0, 0, pi / 2)
		local a = p(name, x, y, z, height, diam, diam, c, mat or metal, false, f)
		a.Shape = Enum.PartType.Cylinder
		return a
	end
	local function lamp(host, r, b, c)
		local l = Instance.new("PointLight")
		l.Color = H(c or "FFBC77")
		l.Range = r
		l.Brightness = b
		l.Shadows = false
		l.Parent = host
		report.lights += 1
	end
	local function gem(n, x, y, z, s, color, mat)
		return p(n, x, y, z, s, s, 0.25, color, mat or metal, false, A(0, 0, pi * 0.25))
	end
	local function awning(w, d, c, y)
		local span = w - 0.5
		for j = 1, 7 do
			local shade = if j % 2 == 0 then wheat else c
			local x = (j - 4) * span / 7
			p("Waxed linen", x, y, d / 2 + 1.69, span / 7, 0.36, 4.17, shade, cloth, false, A(0.28, 0, 0))
			p("Scallop", x, y - 0.85, d / 2 + 3.67, span / 7, 0.84, 0.26, shade, cloth)
		end
		for _, s in { -1, 1 } do
			p(
				"Knee strut",
				s * (w * 0.5 - 0.96),
				y - 1.64,
				d * 0.5 + 1.3,
				0.47,
				0.51,
				3.44,
				dark,
				wood,
				false,
				A(-0.67, 0, 0)
			)
		end
	end
	local function roof(w, d, h, r, c, plaster, snow)
		local a = math.atan2(r, w * 0.5)
		local slant = math.sqrt((w * 0.5) ^ 2 + r ^ 2)
		for _, s in { -1, 1 } do
			p(
				"Gable infill",
				s * w / 4,
				h + r / 2,
				0,
				d,
				r,
				w / 2,
				plaster,
				plank,
				true,
				A(0, -s * pi / 2, 0),
				"WedgePart"
			)
			local pitch = A(0, 0, -s * a)
			p("Roof pitch", s * w / 4, h + r / 2 + 0.27, 0, slant + 2.27, 0.68, d + 2.52, c, slate, true, pitch)
			p(
				"Painted verge",
				s * w / 4,
				h + r / 2 + 0.18,
				d / 2 + 1.29,
				slant + 2.48,
				0.93,
				0.31,
				dark,
				wood,
				false,
				pitch
			)
			if snow then
				p(
					"Winter blanket",
					s * w / 4,
					h + r / 2 + 0.83,
					0,
					slant + 2.45,
					0.28,
					d + 2.64,
					"D7E8EF",
					M.Snow,
					false,
					pitch
				)
			end
		end
		p("Ridge cap", 0, h + r + 0.49, 0, 0.83, 0.71, d + 3.03, snow and wheat or brass, metal)
		p("Hammer beam", 0, h, d / 2, w + 0.44, 0.75, 1, dark, wood)
		p("Unplaned king post", 0, h + r * 0.42, d / 2 + 0.2, 0.72, r * 0.92, 0.63, cedar, wood)
	end
	local function window(x, y, z, w, h)
		p("Casing", x, y, z, w + 0.57, h + 0.62, 0.31, dark)
		p("Honey glass", x, y, z + 0.17, w, h, 0.2, light, lit)
		p("Muntin", x, y, z + 0.31, 0.24, h + 0.11, 0.25, cedar)
		p("Transom", x, y + 0.33, z + 0.31, w, 0.24, 0.32, cedar)
		p("Sill", x, y - h / 2 - 0.3, z + 0.16, w + 1, 0.37, 0.77, oak)
	end
	local function side(s, w, h, d, wall, mat, open)
		if open then
			local gap = 6.6
			for _, sign in { -1, 1 } do
				p(
					"Passage wall",
					s * (w / 2 - 0.34),
					h / 2,
					sign * (gap + d) / 4,
					0.68,
					h,
					(d - gap) / 2,
					wall,
					mat,
					true
				)
			end
			p("Passage lintel", s * (w / 2 - 0.34), (h + 8) * 0.5, 0, 0.68, h - 8, gap, cedar, wood, true)
		else
			p("Side return", s * (w * 0.5 - 0.34), h * 0.5, 0, 0.68, h, d, wall, mat, true)
		end
	end
	local function hall(w, d, h, wall, mat, c, style, link)
		local front = d / 2
		p("Masonry footing", 0, -1.48, 0, w + 0.29, 2.18, d + 0.27, coal, cobble, true)
		p("Floorboards", 0, -0.23, 0, w + 0.39, 0.46, d + 0.37, oak, plank, true)
		p("First step", 0, -1.04, front + 1.11, 8.12, 1.3, 2.14, style == "mine" and "7F6671" or "967B67", cobble, true)
		p("Back wall", 0, h * 0.5, -front + 0.36, w - 0.16, h, 0.72, wall, mat, true)
		local door = 6.26
		for _, s in { -1, 1 } do
			side(s, w, h, d, wall, mat, s == link)
			p("Plaster", s * (door + w) / 4, h * 0.5, front - 0.37, (w - door) * 0.5, h, 0.74, wall, mat, true)
			p("Doorframe", s * (door / 2 + 0.14), h / 2, front, 0.6, h, 0.87, dark, wood, true)
			for _, e in { -1, 1 } do
				p("Timber corner", s * (w / 2 - 0.3), h / 2, e * (front - 0.26), 0.87, h, 0.87, cedar, wood)
			end
			if w > 15 then
				window(s * (w + door) / 4, 4.64, front + 0.02, math.min(3.71, (w - door) / 2 - 1.63), 3.86)
			end
		end
		p("Above door", 0, (h + 8) * 0.5, front - 0.27, door + 0.61, h - 8, 1, dark, wood, true)
		p("Threshold brass", 0, 0.05, front - 0.26, 5.93, 0.1, 0.34, gold, metal)
		if style == "mine" then
			-- Low, stepped stone vaults on timber lintels; no snow or pitched mountain roofs here.
			p("Crown plate", 0, h + 0.32, 0, w + 1.48, 0.8, d + 1.97, coal, cobble, true)
			p("Slate course", 0, h + 1.13, 0, w - 2, 1.1, d - 1.6, c, slate, true)
			for _, s in { -1, 1 } do
				p(
					"Arch shoulder",
					s * (w / 2 - 2.15),
					h - 2,
					front + 0.44,
					1,
					5.58,
					1.28,
					"B58D67",
					stone,
					false,
					A(0, 0, -s * 0.79)
				)
				p("Gate plinth", s * (w / 2 - 0.45), 1, front - 0.17, 1.51, 2.2, 1.63, coal, cobble, true)
				p("Gate beam", s * (w / 2 - 0.46), h * 0.5, front + 0.26, 1.09, h, 1.11, dark)
			end
			p("Oxide glazed lintel", 0, h - 0.4, front + 0.42, w + 0.16, 0.92, 0.96, c, metal)
		else
			roof(w, d, h, style == "snow" and 7.2 or 5.24, c, wall, style == "snow")
		end
		p("Hearth chain", 0, h - 1.25, -1.72, 0.17, 2.85, 0.17, dark, metal)
		local warm = p("Candle lantern", 0, h - 3, -1.72, 1.08, 1.39, 1.08, light, lit)
		p("Shade", 0, h - 2.23, -1.72, 1.45, 0.25, 1.46, brass, metal)
		lamp(warm, math.max(15, w * 0.83), 1.8)
	end
	local function tableTop(x, z, w, d, h)
		p("Planed counter", x, h - 0.23, z, w, 0.46, d, oak, wood, true)
		for _, s in { -1, 1 } do
			p("Trestle", x + s * (w * 0.5 - 0.64), (h - 0.45) * 0.5, z, 0.65, h - 0.45, d - 0.43, cedar, wood, true)
		end
	end
	local function seat(x, z, yaw)
		p("Sit", x, 1.58, z, 2.62, 0.42, 2.33, oak, wood, true, A(0, yaw, 0), "Seat")
		p("Stool base", x, 0.69, z, 1.24, 1.38, 1.21, cedar, wood, true)
	end
	local function flask(x, y, z, col)
		coin("Stoneware", x, y + 0.5, z, 1, 0.86, col, glaze)
		coin("Glazed lip", x, y + 1.17, z, 0.37, 0.47, col, glaze)
	end
	local function loaf(x, y, z)
		p("Oat loaf", x, y + 0.29, z, 1.64, 0.91, 0.93, "D78B3F", glaze).Shape = Enum.PartType.Ball
		p("Toasted score", x, y + 0.71, z, 0.14, 0.055, 0.51, "F7BA69", glaze, false, A(0, 0.42, 0))
	end
	local function hearth(x, z)
		p("Flue", x, 5.23, z, 5.97, 10.46, 1.54, "775952", cobble, true)
		p("Firebox", x, 1.97, z + 0.84, 4.3, 3.94, 0.31, ink, slate)
		p("Mantel", x, 4.34, z + 0.21, 6.7, 0.71, 3.53, cedar, wood, true)
		local coals = p("Ash pan", x, 0.27, z + 1.54, 4.21, 0.56, 2.41, "F77D3E", lit)
		local fire = Instance.new("Fire")
		fire.Size = 2.94
		fire.Heat = 3.69
		fire.Color = H("FFB748")
		fire.SecondaryColor = H("FF6A31")
		fire.Parent = coals
		lamp(coals, 14, 1.45, "FF8B47")
	end
	local function cot(x, z, c)
		p("Slatted bed", x, 0.69, z, 6.89, 1.38, 3.21, dark, plank, true)
		p("Cotton ticking", x, 1.65, z, 6.67, 0.54, 3.3, wheat, cloth, true)
		p("Quilt", x - 0.74, 1.95, z, 5.28, 0.33, 3.46, c, cloth, true)
		p("Pillow", x + 2.45, 2.1, z, 1.53, 0.46, 2.62, "F9E2BE", cloth, true)
		p("Woven stripe", x - 2.17, 2.14, z, 0.46, 0.08, 3.47, gold, cloth)
	end
	local function rug(x, z, w, d, c)
		p("Dye wool", x, 0.045, z, w, 0.09, d, c, cloth)
		for _, s in { -1, 1 } do
			p("Runner edging", x + s * (w * 0.5 - 0.43), 0.11, z, 0.15, 0.046, d - 0.61, wheat, cloth)
		end
	end
	local colors = { berry, sea, blue, oak, "914B58", "317073", brass }
	local function shelf(n, x, z, w, rows, count)
		local h = rows * 2.17 + 0.36
		p(n, x, h * 0.5, z - 0.42, w, h, 0.42, dark, wood, true)
		for i = 0, rows do
			p("Oiled rail", x, 0.18 + 2.17 * i, z, w + 0.08, 0.35, 1.48, cedar, wood)
			if i == rows then
				break
			end
			local dx = (w - 0.22) / count
			for j = 1, count do
				local height = 1.8 - ((i * 5 + j * 3) % 5) * 0.115
				p(
					"Fine binding",
					x + (j - (count + 1) / 2) * dx,
					0.35 + i * 2.17 + height * 0.5,
					z + 0.12,
					dx - 0.04,
					height,
					1.14,
					colors[(j + 3 * i) % #colors + 1],
					cloth
				)
			end
		end
	end
	local function tile(n, x, z, r, c)
		local plate = p(n, x, 0.1, z, r, 0.18, r, c, metal, false, A(0, pi * 0.25, 0))
		p("Embossing", x, 0.22, z, r * 0.72, 0.08, r * 0.72, dark, wood, false, A(0, pi * 0.25, 0))
		p("Brass shuttle", x, 0.29, z, r * 0.27, 0.08, r * 0.27, gold, metal, false, A(0, pi * 0.25, 0))
		return plate
	end

	-- The registry is part of the market street, not a duplicate castle plinth.
	begin("Vesper Registry", -167, -637.25, 186)
	do
		local home = basis
		hall(25, 12.4, 11.8, "CEAB7D", stone, sea, "street", -1)
		window(0, 13.37, 6.31, 2.41, 1.61)
		for _, s in { -1, 1 } do
			p("Archive cover", s * 1.03, 9.62, 6.68, 2.03, 2.02, 0.25, brass, metal, false, A(0, 0, s * 0.14))
			p("Carved pages", s * 0.94, 9.79, 6.83, 1.81, 1.62, 0.19, wheat, wood, false, A(0, 0, s * 0.14))
		end
		p("Division", 0, 9.68, 6.95, 0.19, 1.93, 0.18, gold, metal)
		p("Plaque", 0, 9.63, 6.38, 5.42, 2.97, 0.42, dark, wood)
		shelf("Annals", 5.7, -4.52, 10.76, 3, 9)
		shelf("Crown records", -5.93, -4.52, 9.8, 3, 8)
		tableTop(6.41, 1.62, 7.04, 2.72, 3.08)
		for _, s in { -1, 1 } do
			p("Folio", 6.14 + s * 0.88, 3.23, 1.62, 1.79, 0.19, 2.16, wheat, cloth, false, A(0, 0, s * 0.1))
		end
		gem("Seal", 6.21, 1.86, 3.09, 1, brass)
		coin("Inkwell", 8.56, 3.42, 1.36, 0.68, 0.72, blue, glaze)
		p("Quill", 8.8, 4.38, 1.36, 0.21, 1.76, 0.41, wheat, cloth, false, A(0, 0, -0.36))
		seat(6.04, -1.24, pi)
		rug(-4.46, 0, 9.42, 4.47, berry)
		tile("Sundial", -7.72, 0, 2.97, gold)
		-- The two leaves slide into their own wall returns, never through the outer walls.
		basis = home * F(-10.92, 0, 0) * A(0, pi / 2, 0)
		for _, s in { -1, 1 } do
			owner = model(site, s < 0 and "Dawn" or "Dusk")
			local x = s * 1.565
			shelf("Spine", x, 0, 3.13, 3, 4)
			p("Overdoor", x, 7.21, -0.42, 3.13, 1.13, 0.43, cedar, wood, true)
			p("Gilt rail", x, 7.57, 0.013, 3.09, 0.18, 1.32, brass, metal)
			gem("Latch", x, 7.13, 0.39, 0.8, gold)
			owner:SetAttribute("Slide", V(0, 0, -s * 3.28))
		end
		owner = site
		basis = home
		-- Covered metre-wide throat links directly into the clock chamber.
		p("Tunnel floor", -13.63, -0.61, 0, 3.1, 1.22, 9.26, "775757", cobble, true)
		p("Sealed roof", -13.63, 9, 0, 3.18, 1.41, 10.03, sea, slate, true)
		for _, s in { -1, 1 } do
			p("Bonded joint", -13.63, 4.15, s * 3.78, 3.08, 8.33, 0.87, "BB966D", stone, true)
		end
		basis = home * F(-21, 0, 0)
		local wall = "C7A17A"
		p("Clock socle", 0, -0.75, 0, 12.61, 1.5, 12.42, "816657", cobble, true)
		side(-1, 12.42, 10.58, 12.4, wall, cobble, false)
		side(1, 12.42, 10.58, 12.4, wall, cobble, true)
		p("Bell wall", 0, 5.3, -5.92, 12.11, 10.6, 0.68, wall, cobble, true)
		for _, s in { -1, 1 } do
			p("Slip jamb", s * 4.64, 5.3, 5.92, 3, 10.6, 0.68, wall, cobble, true)
			p("Clock post", s * 5.81, 9.22, 6.19, 1.01, 18.47, 0.98, cedar)
		end
		p("Toll bar", 0, 9.45, 5.9, 6.4, 2.29, 1.06, cedar, wood, true)
		p("Exit sill", 0, -0.92, 7.22, 7.19, 1, 2.1, "9F8167", stone, true)
		owner = model(site, "Shutter")
		p("Ashwood gate", 0, 4, 5.53, 6.43, 8, 0.56, oak, plank, true)
		for _, s in { -1, 1 } do
			p("Tie", 0, 4 + s * 2.78, 5.53, 6.47, 0.42, 0.74, coal, metal)
			p("Dovetail", s * 1.34, 4, 5.53, 0.54, 6.48, 0.83, cedar, wood, false, A(0, 0, -s * 0.41))
		end
		owner:SetAttribute("Slide", V(0, 8.26, 0))
		owner = site
		p("Bell pull", -1.87, 6, 0, 0.19, 8.9, 0.19, wheat, cloth)
		p("Sally", -1.87, 3.41, 0, 0.47, 2.29, 0.47, berry, cloth)
		coin("Pommel", -1.87, 1.61, 0, 0.49, 0.78, gold, metal)
		tile("Cord", -1.87, 0, 2.63, gold)
		hearth(0, -4.61)
		p("Clock room", 0, 15.5, 0, 12.2, 10.4, 12.31, wall, cobble, true)
		for _, y in { 10.45, 20.84 } do
			p("Stone eaves", 0, y, 0, 13.58, 1.1, 13.47, "8C7163", stone, true)
		end
		for i = 0, 1 do
			basis = home * F(-21, 15.62, 0) * A(0, -i * pi / 2, 0)
			coin("Gilt clock surround", 0, 0, 6.24, 0.48, 8.73, brass, metal, true)
			coin("Ivory face", 0, 0, 6.52, 0.23, 8.02, wheat, glaze, true)
			for j = 0, 11 do
				local t = j * pi / 6
				p(
					"Hour marker",
					3.38 * math.sin(t),
					3.38 * math.cos(t),
					6.69,
					0.24,
					j % 3 == 0 and 0.96 or 0.49,
					0.17,
					dark,
					metal,
					false,
					A(0, 0, -t)
				)
			end
			for j, name in { "Hours", "Minutes" } do
				local h = j == 1 and 2.05 or 2.89
				local q =
					p(name, 0, h / 2, 6.75 + j * 0.12, j == 1 and 0.38 or 0.25, h, 0.16, j == 1 and ink or berry, metal)
				q.PivotOffset = F(0, -h / 2, 0)
				q:SetAttribute("Center", q:GetPivot())
				q:PivotTo(q:GetPivot() * A(0, 0, j == 1 and -1 or 1.06))
			end
			coin("Axle", 0, 0, 7.06, 0.36, 0.79, gold, metal, true)
		end
		basis = home * F(-21, 0, 0)
		for _, s in { -1, 1 } do
			for _, u in { -1, 1 } do
				p("Belfry", s * 4.93, 24.64, u * 4.91, 0.88, 7.28, 0.89, cedar, wood, true)
			end
		end
		for _, s in { -1, 1 } do
			p("Trunnion bed", s * 4.92, 27.26, 0, 0.97, 1.09, 10.71, cedar, wood)
			p("Bearing", s * 4.94, 27.28, 0, 1.26, 1.31, 1.45, brass, metal)
		end
		basis = home * F(-21, -0.30, 0)
		owner = model(site, "Bell")
		local arm = p("Yoke", 0, 27.57, 0, 10.07, 0.74, 0.84, dark)
		owner.PrimaryPart = arm
		owner:SetAttribute("Rest", arm.CFrame)
		coin("Canons", 0, 26.69, 0, 1.44, 1.26, brass)
		coin("Shoulder", 0, 25.54, 0, 1.74, 3.52, gold)
		coin("Waist", 0, 24.26, 0, 1.27, 4.33, brass)
		local lip = coin("Lip", 0, 23.44, 0, 0.67, 5.61, gold)
		coin("Clapper", 0, 22.74, 0, 0.94, 1.19, coal)
		lamp(lip, 12, 1.24, "FFAF57")
		basis = home * F(-21, 0, 0)
		owner = site
		p("Belfry cap", 0, 28.36, 0, 13.35, 0.79, 13.35, cedar, wood, true)
		for i = 0, 4 do
			local w = 14 - i * 2.6
			p("Verdigris copper", 0, 29.84 + 2.12 * i, 0, w, 2.18, w, i % 2 == 0 and sea or "215261", metal, true)
		end
		p("Bronze needle", 0, 40.26, 0, 0.31, 4.9, 0.31, gold, metal)
		gem("Last star", 0, 42.46, 0, 1.37, gold)
	end
	-- Fresh food, winter cloth and baking are intentionally trades, not economy prompts.
	begin("Saffron Arcade", -120, -636.9, 186)
	do
		hall(21, 10.9, 10.6, "C9955D", stone, berry, "street")
		awning(20.84, 10.9, berry, 9.06)
		for _, s in { -1, 1 } do
			tableTop(s * 6.03, -1.36, 5.91, 2.73, 2.91)
			for i = 1, 3 do
				if s < 0 then
					flask(s * 6.03 + 1.49 * (i - 2), 2.91, -1.36, colors[1 + i])
				else
					p(
						"Folded linen",
						6.03,
						2.91 + (i - 0.5) * 0.57,
						-1.36,
						5.42 - i * 0.5,
						0.57,
						1.76,
						colors[i],
						cloth
					)
				end
			end
			p("Hanging dye", s * 5.6, 5.53, -4.63, 4.05, 8, 0.22, s < 0 and sea or blue, cloth)
			gem("Trade stamp", s * 5.6, 6.08, -4.46, 1.66, gold)
		end
		p("Store rail", 0, 9.57, -4.71, 19.75, 0.36, 0.71, brass, metal)
		rug(0, -0.83, 5.45, 7.57, berry)
	end
	begin("Hushpine Outfitters", 355, -520.75, 190, pi)
	do
		hall(12.67, 17.54, 10.65, "9F5634", plank, blue, "snow")
		window(0, 12.87, 8.90, 2.45, 2.3)
		tableTop(0, -5.29, 9.58, 2.71, 3.19)
		for i = 1, 4 do
			p("Wool", 1.89, 3.19 + (i - 0.5) * 0.48, -5.29, 4.97 - i * 0.43, 0.48, 2.05, colors[i], cloth)
		end
		flask(-3.22, 3.19, -5.14, sea)
		for _, s in { -1, 1 } do
			p(
				"Winter runner",
				-4.47 + s * 0.68,
				3.49,
				1.01,
				0.72,
				7.14,
				0.31,
				s < 0 and blue or berry,
				plank,
				false,
				A(0.19, 0, 0.11)
			)
			p("Leather binding", -4.47 + s * 0.68, 3.5, 1.09, 0.89, 1.17, 0.57, gold, metal, false, A(0.19, 0, 0.11))
			p("Ice pole", s * 4.81, 5.56, 8.87, 0.24, 7.05, 0.31, gold, metal, false, A(0, 0, 0.13 * s))
		end
		seat(3, 1.35, pi / 2)
		rug(0.42, 1, 4.56, 11.19, blue)
	end
	begin("Lastmill Bakery", 134, -545.4, 146, -pi / 2)
	do
		hall(16.71, 11.02, 11.2, "D6A765", stone, brick, "snow")
		hearth(-4.19, -3.98)
		tableTop(4.75, 0.31, 5.26, 2.61, 3)
		for i = -1, 1 do
			loaf(4.75 + i * 1.68, 3, 0.48)
		end
		p("Oven stack", -4.19, 10.4, -3.98, 3.1, 12.34, 2.25, "825859", M.Brick, true)
		p("Smoke cap", -4.19, 16.93, -3.98, 3.66, 0.94, 2.98, coal, slate, true)
		window(0, 12.99, 5.65, 1.99, 1.88)
		for i = 1, 6 do
			p("Baker walk", 0, -1.24, 5.98 + i * 3.58, 5.3 + i % 2, 1.14, 3.51, "A98568", cobble, true)
		end
	end

	-- Lampwick below the pass: travellers share an actual covered way from bar to sleeping rooms.
	-- The original axes of the four main drifts stay clear to at least eight studs each side.
	begin("Copper Kettle", 71, -726, 8)
	do
		hall(26, 22, 12.76, "735348", M.Brick, sea, "mine", 1)
		hearth(0, -9.41)
		rug(0, -0.05, 5.56, 17.43, berry)
		tableTop(-8.41, 0.85, 6.29, 3.06, 2.88)
		for _, sg in { -1, 1 } do
			seat(-8.41, 0.85 + sg * 3.29, sg == 1 and 0 or pi)
			coin("Charger", -8.4, 0.04 + 2.9, 0.85 + sg * 0.71, 0.12, 1.43, wheat, glaze)
			loaf(-8.4, 3, 0.85 + sg * 0.71)
			flask(-8.4 + sg * 1.91, 2.88, 0.67, sg < 0 and sea or berry)
		end
		tableTop(7.36, -4.65, 8.71, 2.44, 3.18)
		for j = 1, 3 do
			flask(4.79 + 2.04 * (j - 1), 3.18, -4.6, colors[j])
			coin("Cask", 5.25 + 2.36 * (j - 1), 2.93, -8.43, 3.39, 2.24, oak, plank, true)
			coin("Cask band", 5.25 + 2.36 * (j - 1), 2.93, -7.21, 0.26, 2.29, dark, metal, true)
			coin("Cask tap", 5.25 + 2.36 * (j - 1), 2.54, -6.66, 0.44, 0.45, gold, metal, true)
		end
		p("Cask rack", 7.79, 1, -8.4, 8.86, 2, 3.64, cedar, plank, true)
		p("Hearth pew", -7.65, 1.01, -8.51, 7.46, 2.02, 3.25, cedar, plank, true)
		p("Crimson velvet", -7.65, 2.13, -8.51, 7.51, 0.27, 3.33, berry, cloth)
		p("Pub bracket", -8.78, 11.26, 12.92, 0.5, 0.4, 4.62, brass, metal)
		p("Copper sign", -8.78, 9.07, 14.88, 4.31, 4, 0.47, dark, wood)
		coin("Crescent", -8.78, 9.08, 15.14, 0.18, 3.03, gold, metal, true)
		coin("Crescent cut", -8.22, 9.42, 15.27, 0.13, 2.29, dark, wood, true)
		p("Crescent clove", -7.82, 9.82, 15.41, 0.96, 0.96, 0.19, glass, lit, false, A(0, 0, pi / 4))
		-- Wood-lined cross passage from pub to bunkhouse. External side arches above the road.
		p("Public walkway", 15.75, -0.75, 0, 5.54, 1.44, 8.02, "A0704D", plank, true)
		p("Bondstone", 15.75, 9.11, 0, 5.61, 1.08, 9.03, "736077", slate, true)
		for _, s in { -1, 1 } do
			p("Cross rail", 15.75, 2.94, s * 3.72, 5.62, 0.53, 0.51, cedar, wood, true)
			p("Tie", 15.75, 1.48, s * 3.72, 0.66, 2.98, 0.61, brass, metal, true)
		end
	end
	begin("Lamplighters Rest", 99, -726, 8)
	do
		hall(19, 18, 11.34, "AA714A", plank, brick, "mine", -1)
		cot(4.08, -5.91, blue)
		cot(4.08, 0.46, berry)
		tableTop(-5.31, -5.71, 4.28, 2.38, 2.94)
		flask(-5.34, 2.94, -5.61, wheat)
		p("Bed flag", 5.21, 6.42, -8.06, 3.76, 7.21, 0.33, blue, cloth)
		gem("Lamp star", 5.21, 6.38, -7.74, 2.12, gold)
		rug(-2.04, -0.2, 3.87, 10.22, sea)
	end
	begin("Glassworks", 76, -675, 8, pi)
	do
		hall(23, 20, 12.33, "827577", stone, blue, "mine")
		awning(21.64, 20, sea, 9.64)
		tableTop(0, -3.42, 15.66, 3.13, 3.07)
		for i = -2, 2 do
			local col = ({ glass, "64A3E4", "E79944", "A784FC", "E76D7E" })[i + 3]
			p("Cut facet", i * 2.79, 3.66, -3.44, 1.12, 1.12, 1.12, col, glaze, false, A(0.1, pi / 4, 0.54))
			coin("Sample", i * 2.79, 3.17, -3.44, 0.21, 2.16, brass)
		end
		for _, s in { -1, 1 } do
			p("Cradle", s * 8.17, 1.21, 3.41, 3.76, 2.43, 4.06, coal, cobble, true)
			for i = -1, 1 do
				local t = (i == 0 and 5.39 or 2.83)
				local v = p(
					"Fluorite",
					s * 8.17 + i,
					2.17 + t / 2,
					3.32,
					1.31,
					t,
					1.52,
					i == 0 and glass or "297B9F",
					i == 0 and lit or M.Glass,
					false,
					A(0.24 * i, 0.68, -0.37 * i)
				)
				if i == 0 then
					lamp(v, 9, 0.52, "59D8FC")
				end
			end
		end
		p("Gem rack", 0, 6.37, -8.95, 14.09, 0.54, 1.86, cedar, wood, true)
		for i = -2, 2 do
			flask(i * 2.76, 6.64, -8.95, colors[i + 3])
		end
	end
	begin("Tide Mill", 169, -726, 8)
	do
		hall(22, 21, 13.8, "AE6C49", M.Brick, "387F84", "mine")
		for i = -1, 1 do
			local x = 6.42 + i * 0.31
			local z = -2.86 + i * 4.93
			p("Canvas sack", x, 1.78, z, 3.59, 3.83, 3.61, "C4AB7D", cloth, true).Shape = Enum.PartType.Ball
			coin("Sack knot", x, 3.55, z, 0.76, 1.07, cedar)
		end
		local bed = coin("Stone bed", -6.25, 1, 0, 2, 6.31, "796B70", cobble)
		bed.CanCollide = true
		bed.CanQuery = true
		report.colliders += 1
		coin("Flour race", -6.25, 2.18, 0, 0.34, 6.48, wheat, stone)
		local top = coin("Runner", -6.25, 2.84, 0, 1.14, 6.21, "A4846A", cobble)
		top:SetAttribute("Rest", top.CFrame)
		local index = p("Millstone inlay", -6.25, 3.45, 0, 0.26, 0.13, 5.86, "5E433A", slate)
		index:SetAttribute("Ring", F(-6.25, 3.45, 0))
		p("Upright", -6.25, 5.81, 0, 0.92, 5.39, 0.92, cedar, wood)
		p("Counterbeam", -8.46, 8.49, 0, 5.53, 0.91, 1.17, cedar, wood)
		tableTop(0, -7.58, 5.92, 2.61, 3.18)
		loaf(0, 3.18, -7.58)
		-- The watermill is fed by a separate stone spring. Its all-wood overshot wheel
		-- runs on a brass axle; both it and the overspill are stoppable from the apron.
		basis = basis * F(-21, 0, 0)
		p("Spring foot", 0, 7.91, -8.45, 19.38, 19.51, 5.23, "5D5362", cobble, true)
		p("Tufa lip", -5.71, 14.46, -4.23, 4.11, 0.76, 8.72, "8B7B78", slate, true)
		for _, s in { -1, 1 } do
			p("Lip edge", -5.71 + 1.82 * s, 15.09, -4.7, 0.55, 1.16, 8.58, coal, slate)
		end
		p("Spring mouth", -5.71, 15.99, -5.79, 3.21, 2.71, 0.66, ink, slate)
		p("Aqueduct", -5.71, 14.97, -2.68, 3.14, 0.49, 6.33, "447E8E", glaze)
		p("Runout", 0, -0.55, 0, 18.89, 1.47, 9.83, coal, stone, true)
		p("Whirlpool", 0, 0.28, 0, 17.39, 0.22, 8.84, "28647B", glaze)
		for _, s in { -1, 1 } do
			p("Basin side", s * 8.96, 0.34, 0, 0.72, 1.56, 9.39, "846861", cobble, true)
			p("Axle post", 0, 3.87, s * 3.02, 1.37, 8.87, 1.26, cedar, wood, true)
		end
		p("Mill curb", 0, 0.48, 4.47, 18.63, 1.67, 0.88, "776367", cobble, true)
		coin("Waterwheel shaft", 0, 7.93, -0.54, 11.39, 1.48, brass, metal, true)
		p("Flour drive", 7.37, 7.93, -4.36, 14.74, 0.77, 0.77, cedar, wood)
		coin("Pit gear", 0, 7.93, -4.36, 1.14, 3.47, brass, metal, true)
		coin("Flour gear", 14.75, 7.93, -4.36, 1.18, 2.71, brass, metal, true)
		coin("Crown pinion", 14.75, 7.93, -2.12, 4.33, 0.93, cedar, wood, true)
		owner = model(site, "Wheel")
		local hub = coin("Hub", 0, 7.93, 0, 3.91, 2.89, oak, plank, true)
		owner.PrimaryPart = hub
		owner:SetAttribute("Rest", hub.CFrame)
		for i = 0, 11 do
			local a = i * pi / 6
			local function ring(n, r, z, w, h, d, c)
				p(n, -math.sin(a) * r, 7.93 + math.cos(a) * r, z, w, h, d, c, wood, false, A(0, 0, a))
			end
			if i < 6 then
				ring("Spoke", 0, 0, 0.48, 12.61, 0.76, cedar)
			end
			ring("Bucket", 6.24, 0, 0.59, 1.62, 3.82, oak)
			ring("Front felloe", 5.91, 1.73, 3.32, 0.55, 0.42, cedar)
			ring("Rear felloe", 5.91, -1.73, 3.32, 0.55, 0.42, cedar)
		end
		owner = site
		local flow = p("Feed", -5.71, 8.02, 0.56, 2.59, 13.94, 0.62, "5BABBD", glaze)
		flow.Transparency = 0.41
		for i = 1, 4 do
			local q = p("Foam", -7.1 + 0.55 * i, 2.2 + 2.33 * i, 0.89, 0.23, 2, 0.23, "A8EAE0", glaze)
			q:SetAttribute("Spray", q.CFrame)
		end
		local spray = Instance.new("ParticleEmitter")
		spray.Name = "Spindrift"
		spray.Texture = "rbxasset://textures/particles/smoke_main.dds"
		spray.Color = ColorSequence.new(H("C0EBF4"))
		spray.LightEmission = 0.22
		spray.Lifetime = NumberRange.new(0.37, 0.72)
		spray.Speed = NumberRange.new(1, 2)
		spray.Rate = 6
		spray.Size = NumberSequence.new(1.2, 3.7)
		spray.Transparency = NumberSequence.new(0.26, 1)
		local foam = p("Splash", -5.73, 0.54, 0.49, 3.52, 0.3, 1.18, "B1DADC", glaze)
		spray.Parent = foam
		local sound = Instance.new("Sound")
		sound.Name = "Rill"
		sound.SoundId = "rbxasset://sounds/impact_water.mp3"
		sound.PlaybackSpeed = 0.69
		sound.Volume = 0.23
		sound.RollOffMaxDistance = 54
		sound.Parent = foam
		p("Switchback", 0, -0.81, 7.92, 11.51, 1.62, 6.61, "986346", plank, true)
		p("Apron", 1, -0.94, 12.29, 10, 1.09, 2.48, "9F8466", stone, true)
		p("Lever post", 0, 1.33, 5.38, 0.83, 2.81, 0.77, cedar, wood, true)
		local h = p("Sluice handle", 0, 3.2, 5.45, 0.74, 2.9, 0.76, gold, metal)
		h.PivotOffset = F(0, -1.21, 0)
		h:SetAttribute("Center", h:GetPivot())
		h:PivotTo(h:GetPivot() * A(0, 0, 0.62))
		tile("Switch", 0, 8.02, 2.63, gold)
		site:SetAttribute("Running", true)
	end
	begin("Pilgrim Hall", 163, -676, 8, pi)
	do
		hall(25, 20, 12.11, "96704B", plank, "744045", "mine")
		hearth(0, -8.39)
		for _, s in { -1, 1 } do
			cot(s * 7.71, -5.75, s < 0 and berry or sea)
			cot(s * 7.71, 0.35, s > 0 and berry or sea)
			tableTop(s * 7.66, 6.55, 5.81, 2.22, 2.9)
			flask(s * 7.31, 2.9, 6.55, sea)
		end
		rug(0, 1.4, 5.96, 15.1, berry)
	end
	-- The original limestone drifts between buildings stay level and unobstructed.
	-- Extend inset oak cartways only as far as the paved edge; the crossing remains clear.
	begin("Lampwick Lanes", 120, -700, 8)
	do
		for _, row in
			{ { 71, -715, 1 }, { 99, -717, 1 }, { 76, -685, -1 }, { 169, -715.5, 1 }, { 163, -686, -1 }, { 148, -712, 1 } }
		do
			local d = math.abs(row[2] + 700) - 8
			for i = 1, 3 do
				p(
					"Haul stone",
					row[1] - 120,
					-1.26,
					row[2] + 700 + row[3] * (i - 0.5) * d / 3,
					6.55 + 0.13 * i,
					1.19,
					d / 3 - 0.08,
					i % 2 == 0 and "91745E" or "AC835E",
					cobble,
					true
				)
			end
		end
		for _, q in { { 107, -711 }, { 133, -688 }, { 109, -688 }, { 135, -712 } } do
			local x, z = q[1] - 120, q[2] + 700
			p("Shoring", x, 3.35, z, 0.84, 9.22, 0.94, cedar, wood, true)
			p("Socket", x, 0.63, z, 1.52, 2.88, 1.61, coal, cobble, true)
			p("Hat", x, 8.16, z, 2.08, 0.46, 2.02, brass, metal)
			local l = p("Pit lantern", x, 6.58, z, 1.39, 2.45, 1.39, "FFB859", lit)
			lamp(l, 20, 1.56)
		end
	end
	assert(report.parts <= 950, "Village budget exceeded: " .. report.parts)
	return report
end
