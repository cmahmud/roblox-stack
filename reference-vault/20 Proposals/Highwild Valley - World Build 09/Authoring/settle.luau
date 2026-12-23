-- Highwild • three original hand-placed settlements. Local +Z faces the public road.
-- Root installs a detached folder once the ridge pads are in place.
return function(parent)
	assert(not game:GetService("RunService"):IsRunning(), "Edit only")
	assert(
		workspace:GetAttribute("CCWorldHighwild") == 9 and not parent.Parent and #parent:GetChildren() == 0,
		"Check Highwild revision and detached staging folder"
	)
	local V, F, A, C, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex, Enum.Material
	local pi = math.pi
	local wood, oak, rock, stone, slate, cloth, bronze, green, glow =
		M.Wood, M.WoodPlanks, M.Cobblestone, M.Limestone, M.Slate, M.Fabric, M.Metal, M.Grass, M.Neon
	local ink, rail, honey, cream, gold, iron, cliff, sun, patina, blue, sea, berry =
		"382736",
		"68402E",
		"B36D36",
		"F7DA9D",
		"E5A33B",
		"393845",
		"52536A",
		"FFBC5B",
		"216965",
		"2E426B",
		"31627B",
		"942D39"
	local report = { parts = 0, solids = 0, lights = 0, bySite = {}, samples = {} }
	local site, base
	local function model(owner, name)
		local m = Instance.new("Model")
		m.Name = name
		m.Parent = owner
		return m
	end
	-- The ridge generator specifies voxel indices. Read the meshed surface rather than assuming
	-- its height equals the nominal cell origin. Collision excludes any pre-existing modules.
	local terrain = RaycastParams.new()
	terrain.FilterType = Enum.RaycastFilterType.Include
	terrain.FilterDescendantsInstances = { workspace.Terrain }
	local function start(name, x, y, z, yaw)
		local actual = workspace:Raycast(V(x, y + 24, z), V(0, -40, 0), terrain)
		assert(
			actual and actual.Normal.Y > 0.96 and actual.Material ~= M.Water and math.abs(actual.Position.Y - y) <= 3.25,
			"Missing or unstable pad: " .. name
		)
		y = actual.Position.Y
		report.samples[name] = y
		site = model(parent, name)
		site.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		base = F(x, y, z) * A(0, yaw, 0)
		site:SetAttribute("Foundation", base)
		report.bySite[name] = 0
	end
	local function part(owner, name, x, y, z, w, h, d, tint, material, solid, turn, shape)
		local p = Instance.new(shape or "Part")
		p.Name = name
		p.Size = V(w, h, d)
		p.CFrame = base * F(x, y, z) * (turn or F())
		p.Color = C(tint)
		p.Material = material or wood
		p.Anchored = true
		p.CanCollide = solid == true
		p.CanQuery = p.CanCollide
		p.CanTouch = false
		p.CastShadow = (material ~= glow and w + h + d > 3.5)
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = owner
		report.parts += 1
		report.bySite[site.Name] += 1
		if solid then
			report.solids += 1
		end
		return p
	end
	local function lamp(p, range, amount, tint)
		local light = Instance.new("PointLight")
		light.Color = C(tint or "FFBE71")
		light.Brightness = amount
		light.Range = range
		light.Shadows = false
		light.Parent = p
		report.lights += 1
		return light
	end
	local function mast(owner, x, y, z, size, color)
		local p = part(owner, "Staff", x, y + size / 2, z, 0.35, size, 0.35, rail, wood)
		local flag = part(owner, "Pennon", x + 2.7, y + size - 1.75, z, 5.4, 3, 0.15, color, cloth)
		flag.PivotOffset = F(-2.7, 0, 0)
		flag:SetAttribute("Still", flag:GetPivot())
		part(owner, "Ball", x, y + size + 0.25, z, 0.82, 0.82, 0.82, gold, bronze).Shape = Enum.PartType.Ball
		return p
	end
	-- Street stairs only: even the exterior threshold is a walkable rise, not a jump.
	local function lane(owner, x, near, far, width, top)
		local n = math.ceil((far - near) / 4)
		local d = (far - near) / n
		for i = 1, n do
			local h = math.max(0.16, top - 0.40 * i)
			part(
				owner,
				"Cut paving",
				x,
				h / 2 - 1,
				near + d * (i - 0.5),
				width + (i % 3) * 0.46,
				2 + h,
				d,
				i % 3 == 2 and "947663" or "A68C76",
				rock,
				true
			)
		end
	end
	local function lintel(owner, x, y, z, w, drop)
		for _, s in { -1, 1 } do
			part(
				owner,
				"Knee brace",
				x + s * (w / 2 - drop * 0.5),
				y - drop * 0.5,
				z,
				0.62,
				drop * 1.42,
				0.67,
				rail,
				wood,
				false,
				A(0, 0, s * pi / 4)
			)
		end
	end
	local function roof(owner, x, y, z, w, d, rise, tint, wall, facade)
		local half = w / 2
		local pitch = math.atan(rise / half)
		local length = math.sqrt(half * half + rise * rise)
		for _, s in { -1, 1 } do
			part(
				owner,
				"Attic",
				x + s * half * 0.5,
				y + rise * 0.5,
				z,
				d,
				rise,
				half,
				wall,
				facade,
				true,
				A(0, -s * pi / 2, 0),
				"WedgePart"
			)
			local rot = A(0, 0, -s * pitch)
			local px = x + s * half * 0.5
			local py = y + rise * 0.5 + 0.40
			part(owner, "Pitched roof", px, py, z, length + 3, 0.95, d + 3.4, tint, slate, true, rot)
			for _, endS in { -1, 1 } do
				part(
					owner,
					"Bargeboard",
					px,
					py - 0.18,
					z + endS * (d / 2 + 1.78),
					length + 3.1,
					0.97,
					0.33,
					ink,
					wood,
					false,
					rot
				)
			end
			part(owner, "Eave", x + s * (half + 0.83), y - 0.39, z, 0.83, 0.82, d + 3.64, rail, wood)
		end
		part(owner, "Ridge", x, y + rise + 0.67, z, 1.13, 1, d + 4.25, ink, wood)
	end
	local function window(owner, x, y, z, w, h, open)
		part(owner, "Window recess", x, y, z, w + 0.8, h + 0.65, 0.32, ink, wood)
		part(owner, "Glazing", x, y, z + 0.19, w, h, 0.20, open and sun or "395264", open and glow or slate)
		part(owner, "Mullion", x, y, z + 0.34, 0.29, h + 0.1, 0.31, rail, wood)
		part(owner, "Transom", x, y + 0.31, z + 0.34, w, 0.26, 0.34, rail, wood)
		part(owner, "Sill", x, y - h / 2 - 0.28, z + 0.13, w + 1.5, 0.42, 0.82, honey, wood)
	end
	local function lantern(owner, x, y, z)
		local bulb = part(owner, "Amber panes", x, y, z, 0.91, 1.41, 0.9, "FFC164", glow)
		for _, s in { -1, 1 } do
			part(owner, "Copper ends", x, y + s * 0.8, z, 1.19, 0.27, 1.14, iron, bronze)
		end
		lamp(bulb, 13, 1.2)
		return bulb
	end
	local function bench(owner, x, y, z, w)
		part(owner, "Hand-planed bench", x, y + 1.55, z, w, 0.5, 1.57, honey, wood, true)
		for _, s in { -1, 1 } do
			part(owner, "Dovetail", x + s * (w / 2 - 0.77), y + 0.66, z, 0.62, 1.34, 1.37, rail, wood, true)
		end
	end
	local function chest(owner, x, y, z)
		part(owner, "Provision crate", x, y + 1.45, z, 3.2, 2.9, 2.87, honey, oak, true)
		for _, s in { -1, 1 } do
			part(owner, "Wrap", x + s * 1.1, y + 1.46, z, 0.32, 3, 2.98, iron, bronze)
		end
		part(owner, "Latch", x, y + 1.81, z + 1.51, 0.61, 0.74, 0.23, gold, bronze)
	end
	local function hearth(owner, x, y, z)
		part(owner, "Flagstones", x, y + 0.18, z + 1, 8, 0.36, 4.6, cliff, slate, true)
		part(owner, "Soot", x, y + 2.2, z, 5, 4.3, 1.5, ink, slate, true)
		for _, s in { -1, 1 } do
			part(owner, "Stone cheeks", x + s * 3, y + 2.6, z + 0.58, 1.4, 5.2, 3, "936A54", rock, true)
			part(owner, "Char", x, y + 0.79, z + 1.69, 4.3, 0.66, 0.66, ink, wood, false, A(0, s * 0.33, 0))
		end
		part(owner, "Hood", x, y + 5.12, z + 0.52, 7.6, 1.39, 3.29, "A8724C", rock, true)
		part(owner, "Mantel", x, y + 5.98, z + 0.75, 8.73, 0.43, 3.88, rail, wood, true)
		local partFire = part(owner, "Coals", x, y + 0.65, z + 1.72, 3.61, 0.25, 1.71, "F57434", glow)
		local fire = Instance.new("Fire")
		fire.Heat = 4.8
		fire.Size = 3.1
		fire.Color = C("FFAD39")
		fire.SecondaryColor = C("EF522C")
		fire.Parent = partFire
		lamp(partFire, 19, 2.6, "FF9946")
	end
	-- Hushpine: hand-built lodge on a stepped stone plinth, front porch and drying shed.
	start("Hushpine Lodge", 384, 188, -502, pi)
	do
		local o = model(site, "Dining hall")
		lane(o, 0, 18, 36, 10, 2)
		part(o, "Fieldstone foundation", 0, -1.1, -0.50, 35, 4.6, 37, "7C6971", rock, true)
		part(o, "Porch and floor", 0, 1.6, -0.5, 35.25, 0.8, 37.18, "B57745", oak, true)
		part(o, "Pine logs", 0, 8.25, -18, 34, 12.5, 1.3, "97562E", oak, true)
		part(o, "Entrance lintel", 0, 13, 10, 8.3, 3, 1.58, rail, wood, true)
		for _, s in { -1, 1 } do
			part(o, "Side logs", s * 16.45, 8.25, -4, 1.1, 12.5, 28, "9F5C32", oak, true)
			part(o, "Entrance logs", s * 10.5, 8.25, 10, 13, 12.5, 1.2, "A36232", oak, true)
			for _, x in { s * 4.3, s * 16.3 } do
				part(o, "Jamb", x, 8.25, 10.2, 1, 12.55, 1.39, ink, wood, true)
			end
			window(o, s * 10.18, 7.42, 10.63, 5.78, 5.1, true)
			for _, z in { -17, -4, 9.6 } do
				part(o, "Butterfly tenon", s * 16.95, 8.16, z, 1.33, 12.63, 1.4, ink, wood, true)
			end
			for _, z in { -10.65, 2.56 } do
				part(o, "Open shutter", s * 17.13, 7.46, z, 0.43, 5.42, 6.41, ink, wood)
				part(o, "Stormlight", s * 17.37, 7.46, z, 0.18, 4.72, 5.76, "ED9942", glow)
				part(o, "Inside casing", s * 15.85, 7.46, z, 0.23, 5.42, 6.41, ink, wood)
				part(o, "Warm glass", s * 15.69, 7.46, z, 0.15, 4.72, 5.76, "D6853C", glow)
				part(o, "Inside mullion", s * 15.55, 7.46, z, 0.25, 5.42, 0.37, rail, wood)
				part(o, "Inside transom", s * 15.55, 7.69, z, 0.26, 0.31, 6.34, rail, wood)
				part(o, "Side mullion", s * 17.50, 7.46, z, 0.36, 5.42, 0.37, rail, wood)
				part(o, "Side sill", s * 17.46, 4.72, z, 0.84, 0.31, 7.14, rail, wood)
			end
			part(o, "Gallery post", s * 14.94, 6.4, 16.73, 1.15, 8.8, 1.16, rail, wood, true)
			part(o, "Post shoe", s * 14.94, 2.84, 16.73, 1.62, 1.72, 1.62, cliff, rock, true)
			part(o, "Porch rail", s * 15.36, 4.66, 13.91, 0.75, 0.65, 6.4, honey, wood, true)
			part(o, "Finial", s * 5.41, 3.5, 17, 1.06, 3.14, 1.1, rail, wood, true)
			part(o, "Porch rail", s * 10.03, 4.61, 17, 9.73, 0.58, 0.79, honey, wood, true)
			for _, a in { 7.3, 9.6, 11.9, 14.2 } do
				part(o, "Spindle", s * a, 3.18, 17, 0.48, 2.36, 0.48, rail, wood, true)
			end
			lantern(o, s * 5.4, 6.02, 17)
			part(o, "Slatted shutter", s * 4.95, 6.44, 8, 0.67, 8.93, 4.1, "644338", oak, false, A(0, -s * 0.22, 0))
		end
		part(o, "Timber tie", 0, 14, 10.48, 35, 1.12, 1.3, ink, wood)
		part(o, "Porch lintel", 0, 10.46, 16.91, 32, 1.07, 1.34, ink, wood)
		lintel(o, 0, 10.56, 16.82, 30, 2.68)
		part(o, "Gallery roof", 0, 12.14, 14.3, 34, 1, 9.53, "385268", slate, true, A(0.31, 0, 0))
		part(o, "Fresh drift", 0, 12.72, 14.43, 34.22, 0.3, 9.51, "DAEAEE", M.Snow, false, A(0.31, 0, 0))
		roof(o, 0, 14.5, -4, 34, 29, 10.8, "394D69", "CE9257", oak)
		for _, s in { -1, 1 } do
			local pitch = math.atan(10.8 / 17)
			part(o, "Snowcap", s * 8.5, 21.10, -4, 23.12, 0.55, 32.54, "DFEDF0", M.Snow, false, A(0, 0, -s * pitch))
			part(o, "Gable braces", s * 6.4, 17.38, 10.88, 0.69, 8.4, 0.57, rail, wood, false, A(0, 0, s * 0.96))
		end
		part(o, "Ridge apron", 0, 26.28, -4, 1.51, 0.61, 33.4, "BDD4DF", M.Snow)
		window(o, 0, 18.35, 10.7, 4.6, 4.24, true)
		part(o, "Stone chimney", 0, 18.1, -15.16, 4.2, 20.3, 2.94, "8E7167", rock, true)
		part(o, "Chimney cap", 0, 28.59, -15.16, 5.31, 0.84, 3.96, cliff, slate, true)
		local chimney = part(o, "Pot", 0, 29.4, -15.16, 2.62, 0.84, 1.91, rail, rock)
		local smoke = Instance.new("Smoke")
		smoke.Size = 4
		smoke.Opacity = 0.18
		smoke.RiseVelocity = 4
		smoke.Color = C("BCCEDC")
		smoke.Parent = chimney
		hearth(o, 0, 2, -15.2)
		part(o, "Beam", 0, 13.64, -4, 33, 1.03, 1.18, ink, wood)
		part(o, "Hearth chain", 0, 12, -4, 0.17, 2.5, 0.18, iron, bronze)
		lantern(o, 0, 10.28, -4)
		part(o, "Woven carpet", 0, 2.045, -1, 7.21, 0.09, 18, berry, cloth)
		for _, s in { -1, 1 } do
			part(o, "Selvedge", s * 2.94, 2.105, -1, 0.19, 0.06, 17.61, gold, cloth)
		end
		part(o, "Inlaid sun", 0, 2.11, -1.86, 2.74, 0.05, 2.74, gold, cloth, false, A(0, pi / 4, 0))
		part(o, "Inlaid umber", 0, 2.147, -1.86, 1.7, 0.05, 1.7, berry, cloth, false, A(0, pi / 4, 0))
		for _, z in { -8.5, -3.05 } do
			bench(o, -9, 2, z, 8.44)
		end
		part(o, "Communal table", -9, 5, -5.78, 9.31, 0.51, 3.44, "B56C35", wood, true)
		for _, x in { -12, -6 } do
			part(o, "Trestle", x, 3.4, -5.78, 0.67, 2.86, 3.02, rail, wood, true)
		end
		for _, x in { -11.3, -8.35 } do
			part(o, "Charger", x, 5.33, -5.41, 0.16, 1.34, 1.34, cream, M.SmoothPlastic, false, A(0, 0, pi / 2)).Shape =
				Enum.PartType.Cylinder
			part(o, "Loaf", x, 5.64, -5.41, 1.08, 0.53, 0.77, "D38B41", wood).Shape = Enum.PartType.Ball
			part(o, "Cup", x + 1, 5.62, -6.42, 0.78, 0.61, 0.61, patina, M.SmoothPlastic, false, A(0, 0, pi / 2)).Shape =
				Enum.PartType.Cylinder
		end
		for _, z in { -12.26, -5.7 } do
			part(o, "Cot", 11.07, 2.81, z, 8.4, 1.61, 4.5, rail, wood, true)
			part(o, "Eiderdown", 11.07, 3.95, z, 8.2, 0.74, 4.37, cream, cloth, true)
			part(o, "Wool", 10.23, 4.27, z, 6.44, 0.51, 4.52, patina, cloth, true)
			part(o, "Pillow", 14.04, 4.59, z, 1.82, 0.63, 3.42, "FBEDC6", cloth, true)
			part(o, "Foot band", 8.96, 4.556, z, 0.51, 0.09, 4.44, gold, cloth)
		end
		chest(o, -13.21, 2, 5.2)
		-- Small produce cabinet with clay jugs and a stack of books beside the threshold.
		part(o, "Sideboard", 12, 3.75, 6.46, 6.4, 3.5, 2.8, rail, oak, true)
		for j = 0, 3 do
			local h = 1.08 + j * 0.23
			part(
				o,
				"Almanac",
				10 + j * 0.49,
				5.5 + h * 0.5,
				6.52,
				0.43,
				h,
				1.41,
				({ blue, honey, berry, patina })[j + 1],
				cloth
			)
		end
		part(o, "Cider jug", 13.38, 6.18, 6.52, 1.36, 1.49, 1.36, sea, M.SmoothPlastic).Shape = Enum.PartType.Ball
		part(o, "Spout", 13.38, 7, 6.52, 0.68, 0.66, 0.68, sea, M.SmoothPlastic)
		-- Attached log store outside; roof clears the upper windows.
		part(o, "Loghouse roof", -20.38, 9.81, -3, 7.62, 0.64, 18, "41546A", slate, true, A(0, 0, 0.29))
		part(o, "Snow", -20.38, 10.24, -3, 7.62, 0.33, 18.14, "DDEAF0", M.Snow, false, A(0, 0, 0.29))
		for _, z in { -10.8, 4.8 } do
			part(o, "Shore", -23.04, 3.54, z, 0.84, 9.68, 0.84, rail, wood, true)
		end
		for j = 0, 2 do
			for k = 0, 3 - j do
				part(
					o,
					"Winter stores",
					-18.93 - k * 1.14 - j * 0.57,
					0.53 + j * 0.97,
					-3,
					14.42,
					1.14,
					1.14,
					k % 2 == 0 and "784A30" or "9F6741",
					wood,
					true,
					A(0, pi / 2, 0)
				).Shape =
					Enum.PartType.Cylinder
			end
		end
	end
	-- Lastmill: the mill is deserted, but the governor still spins in a headwind.
	start("Lastmill", 94, 144, -570, pi)
	do
		local o = model(site, "Mill court")
		lane(o, 0, -1, 39, 8, 0.65)
		local function ivy(t, x, y, z, h)
			part(t, "Lichen", x, y + 0.08, z, 3.6, 0.46, 1.48, "74853C", green)
			for i = 1, 4 do
				local size = h * ({ 0.81, 1, 0.5, 0.72 })[i]
				part(
					t,
					"Honeysuckle",
					x - 2.25 + i * 0.89,
					y - size * 0.5,
					z + 0.6,
					0.78,
					size,
					0.53,
					i % 2 == 0 and "365944" or "678D42",
					green,
					false,
					A(0, 0, (i - 2.5) * 0.12)
				)
			end
		end
		part(o, "Stone bed", 0, -1, -11, 20, 3.4, 20, "8B806E", rock, true)
		for _, s in { -1, 1 } do
			part(o, "Grinding chamber", s * 6.24, 7.14, -2, 5.15, 12.88, 2.22, "977864", rock, true)
			part(o, "Limewash", s * 8, 7.14, -11, 1.72, 12.88, 17, "BF956E", rock, true)
			part(o, "Door post", s * 3.87, 5.59, -0.77, 0.85, 9.8, 0.91, rail, wood, true)
			part(o, "Timber strut", s * 6.82, 15.09, -2.29, 1, 4.86, 1, rail, wood, false, A(0, 0, -s * 0.61))
		end
		part(o, "Back wall", 0, 7.14, -19.63, 17.23, 12.88, 1.74, "9D826F", rock, true)
		part(o, "Arch", 0, 11.69, -2, 7.43, 3.78, 2.25, "AE9380", rock, true)
		part(o, "Floor beam", 0, 10, -0.72, 9.25, 1, 1, ink, wood, true)
		part(o, "Silo", 0, 19.62, -11, 13.63, 12.2, 13.83, "D0AC7F", stone, true)
		part(o, "Gallery", 0, 13.67, -11, 19, 0.89, 19.1, rail, wood, true)
		for _, s in { -1, 1 } do
			part(o, "Belt", 0, 19 + s * 5.14, -11, 14.6, 0.89, 14.6, rail, wood)
			part(o, "Stave", s * 6.6, 19.62, -4.33, 0.93, 12.1, 1.03, rail, wood)
			window(o, s * 4.2, 19, -3.98, 1.82, 3.7, false)
		end
		roof(o, 0, 25.72, -11, 14, 14, 7.9, "8F4637", "CE8951", oak)
		part(o, "Bearing", 0, 24.44, -1.22, 2.1, 2.1, 6.76, iron, bronze)
		local rotor = model(o, "Sails")
		local hub = part(rotor, "Axle", 0, 24.44, 2.51, 2.71, 2.71, 2.71, rail, wood, false)
		rotor.PrimaryPart = hub
		rotor:SetAttribute("Still", hub.CFrame)
		part(rotor, "Crown", 0, 24.44, 4, 1.59, 1.59, 0.36, gold, bronze, false, A(0, 0, pi / 4))
		for i = 1, 4 do
			local t = pi * i / 2 + 0.58
			local ct, st = math.cos(t), math.sin(t)
			local function sail(n, x, y, z, w, h, d, col, mat)
				return part(rotor, n, x * ct - y * st, 24.44 + x * st + y * ct, z, w, h, d, col, mat, false, A(0, 0, t))
			end
			sail("Spar", 0, 8.46, 2.49, 0.79, 16.98, 0.83, ink, wood)
			sail("Linen", 2.4, 10.75, 2.47, 4.15, 11.47, 0.28, "E6CB94", cloth)
			sail("Sail edge", 4.58, 10.73, 2.48, 0.35, 11.89, 0.4, honey, wood)
			sail("Selvedge", 2.31, 15.08, 2.65, 4.41, 0.88, 0.12, berry, cloth)
			for _, r in { 5, 8.9, 12.9, 16.56 } do
				sail("Batten", 2.21, r, 2.77, 5.17, 0.36, 0.38, rail, wood)
			end
		end
		ivy(o, 6.68, 14.15, -1.32, 4.32)
		part(o, "Millstone", -4.54, 1.37, -11, 1.41, 4.6, 4.6, "AFA18E", slate, true, A(0, 0, pi / 2)).Shape =
			Enum.PartType.Cylinder
		part(o, "Grinding pin", -4.54, 2.7, -11, 0.73, 2, 0.73, rail, wood, true)
		chest(o, 4.52, 0.7, -14)
		-- Collapsed roof in one croft, a missing front wall in the second.
		local function croft(n, x, z, side, angle, whole)
			local old = base
			base = base * F(x, 0, z) * A(0, angle, 0)
			local t = model(site, n)
			part(t, "Hewn doorstep", 0, -1.02, 0, 18, 3.18, 17, "8D776B", rock, true)
			part(t, "Cracked boards", 0, 0.63, 0, 16, 0.23, 15, "856143", oak, true)
			part(t, "Back gable", 0, 5.49, -7.51, 17, 9.86, 1.17, "A58362", rock, true)
			part(t, "Broken wall", side * 7.57, 4.74, 0, 1.48, 8.34, 14, "B29771", rock, true)
			part(t, "Coping", side * 7.57, 9, 0, 1.72, 0.56, 14.1, rail, wood)
			part(t, "Remainder", side * 6.11, 3.7, 7.21, 4.77, 6.28, 1.13, "BEA17C", rock, true)
			part(t, "Hearth stack", side * 4.86, 6.55, -6.63, 3.26, 12, 3.12, "766353", rock, true)
			part(t, "Mouth", side * 4.86, 2.27, -5, 2.04, 2.9, 0.37, ink, rock)
			part(t, "Floor brace", -side * 6.92, 5.2, -5.76, 0.97, 9.01, 0.81, ink, wood, true)
			part(t, "Broken lintel", -0.55, 9.67, -6.23, 15, 0.74, 0.95, ink, wood, false, A(0, 0, 0.06))
			part(
				t,
				"Leaning post",
				-side * 7.26,
				3.57,
				5.64,
				1.08,
				6.88,
				0.88,
				ink,
				wood,
				true,
				A(-0.12, 0, -side * 0.24)
			)
			ivy(t, side * 6.16, 6.95, 7.38, 3.38)
			ivy(t, -side * 3.79, 10.37, -6.87, 5.51)
			if whole then
				part(t, "Purlin", 0, 14.53, -1, 1.12, 1, 16.2, ink, wood, true)
				for _, zz in { -6.24, 5.41 } do
					for _, s in { -1, 1 } do
						part(t, "Rafter", s * 4.24, 11.81, zz, 10.44, 0.87, 0.82, rail, wood, true, A(0, 0, -s * 0.59))
					end
				end
				part(
					t,
					"Last thatch",
					side * 4.77,
					12.12,
					-1.15,
					11.1,
					0.89,
					16.21,
					"556D49",
					slate,
					true,
					A(0, 0, -side * 0.59)
				)
				part(t, "Open truss", 0, 9.09, 5.41, 15.73, 0.83, 0.87, ink, wood, true)
				part(
					t,
					"Bent support",
					-side * 7.48,
					7.43,
					5.52,
					0.8,
					3.92,
					0.81,
					rail,
					wood,
					true,
					A(0.07, 0, -side * 0.10)
				)
				part(t, "Flue cap", side * 4.86, 13.82, -6.63, 3.76, 2.81, 3.75, "766353", rock, true)
			else
				window(t, -side * 3.04, 6.35, -6.72, 3.51, 3.69, false)
				part(
					t,
					"Shattered spar",
					-side * 2.62,
					4.5,
					-1.42,
					0.63,
					0.73,
					12.04,
					rail,
					wood,
					true,
					A(0.72, 0, 0.11)
				)
				part(
					t,
					"Fallen tiles",
					side * 1.4,
					1.59,
					-2.78,
					6.24,
					0.85,
					3.6,
					"955538",
					slate,
					true,
					A(0.26, 0.31, 0)
				)
			end
			for j = 1, 6 do
				local k = (j * 5) % 7
				part(
					t,
					"Tumbled stone",
					side * (3.54 + j * 0.73),
					0.13 + j * 0.04,
					8.64 + k * 0.82,
					1.9,
					0.93,
					1.46,
					j % 2 == 0 and "A89172" or "7B746A",
					rock,
					false,
					A(0.21, k * 0.36, 0.086 * j)
				)
			end
			base = old
		end
		croft("Retort Cottage", -25, 5, -1, 0.52, true)
		croft("Toll House", 25, 9, 1, -0.61, false)
		croft("Weaver's croft", 26, -15, 1, -0.36, true)
		-- The old well is capped. Its bucket isn't a prompt.
		local well = model(site, "Sealed well")
		part(well, "Curb", -13, 0.58, 20, 7, 3.3, 7, "A08B7D", rock, true)
		part(well, "Cover", -13, 2.32, 20, 7.4, 0.47, 7.4, rail, oak, true)
		for _, s in { -1, 1 } do
			part(well, "Oak", -13 + s * 3, 4.33, 20, 0.69, 5.41, 0.66, rail, wood, true)
		end
		part(well, "Crossbar", -13, 6.84, 20, 8.06, 0.74, 0.66, ink, wood, true)
		part(well, "Rope", -13, 5.26, 20, 0.17, 2.83, 0.17, honey, cloth)
		part(well, "Bucket", -13, 3.71, 20, 1.72, 1.49, 1.72, "886044", oak)
		ivy(well, -13, 2.55, 23, 1.54)
	end
	-- Crownrest • walk through the gate and council hall or ascend the west curtain.
	start("Crownrest", -142, 184, -686, 0)
	do
		local o = model(site, "Curtain walls")
		local pale, lit, gray = "C4AC8D", "DAB881", "807482"
		lane(o, 0, 36, 58, 14, 2)
		part(o, "Courtyard base", 0, -0.98, 0, 70, 4.46, 68, cliff, rock, true)
		part(o, "Courtyard", 0, 1.57, 0, 69.96, 0.86, 67.95, "8C8381", rock, true)
		part(o, "Portal floor", 0, -0.44, 32, 15, 4.96, 8, "A38E81", stone, true)
		for i = 0, 8 do
			part(
				o,
				"Spine stone",
				1.78 - i * 0.25,
				2.07,
				-9 + 5 * i,
				9.33,
				0.14,
				4.9,
				i % 3 == 1 and "A28F7D" or "AE9B84",
				slate,
				true
			)
		end
		local function banner(t, x, y, z, shade)
			part(t, "Rod", x, y, z, 5.69, 0.46, 0.44, gold, bronze)
			part(t, "Standard", x, y - 4, z, 4.31, 7.71, 0.23, shade, cloth)
			part(t, "Point", x, y - 7.76, z, 3.04, 3.04, 0.2, shade, cloth, false, A(0, 0, pi / 4))
			part(t, "Sun emblem", x, y - 3.62, z + 0.142, 2.17, 2.17, 0.16, gold, bronze, false, A(0, 0, pi / 4))
			part(t, "Cutout", x, y - 3.62, z + 0.24, 0.99, 0.99, 0.16, shade, cloth, false, A(0, 0, pi / 4))
			part(t, "Stitch", x, y - 6.15, z + 0.13, 0.3, 2.15, 0.13, gold, cloth)
		end
		local function tower(label, x, z, h, spire)
			local t = model(site, label)
			part(t, "Footing", x, 0.52, z, 16, 6.96, 16, cliff, rock, true)
			part(t, "Quoins", x, h * 0.5 + 1, z, 14, h - 2, 14, pale, rock, true)
			for _, s in { -1, 1 } do
				part(t, "Corner pier", x + s * 6.41, h * 0.5 + 1.77, z + 6.55, 1.67, h - 4, 1.55, "AF957C", stone, true)
				part(t, "Corner pier", x + s * 6.41, h * 0.5 + 1.77, z - 6.55, 1.67, h - 4, 1.55, "AF957C", stone, true)
			end
			for _, yy in { 4.26, h - 3.9 } do
				part(t, "Band", x, yy, z, 15.13, 0.91, 15.13, gray, stone, true)
			end
			for i = 1, 4 do
				local r = i * pi / 2
				local c, s = math.cos(r), math.sin(r)
				for _, a in { -3.82, 3.82 } do
					part(
						t,
						"Lantern arch",
						x + s * 7.05 + a * c,
						h - 8.08,
						z + c * 7.05 - a * s,
						1.56,
						5.18,
						0.37,
						ink,
						slate,
						false,
						A(0, r, 0)
					)
					part(
						t,
						"Lamplight",
						x + s * 7.26 + a * c,
						h - 8.09,
						z + c * 7.26 - a * s,
						0.79,
						4.43,
						0.2,
						(x > 0) == (a < 0) and sun or "38506B",
						(x > 0) == (a < 0) and glow or slate,
						false,
						A(0, r, 0)
					)
				end
				for _, a in { -4, 0, 4 } do
					part(
						t,
						"Corbel",
						x + s * 7.48 + a * c,
						h - 1.87,
						z + c * 7.48 - a * s,
						1.39,
						2.87,
						1.98,
						gray,
						slate,
						false,
						A(0, r, 0) * A(-0.22, 0, 0)
					)
				end
			end
			part(t, "Crown", x, h - 0.33, z, 17.2, 1.33, 17.2, "978177", stone, true)
			if spire then
				-- Four-sided canopy assembled in receding bands with a gilt apex.
				for i = 0, 6 do
					local w = 19 - 2.58 * i
					part(
						t,
						"Copper course",
						x,
						h + 1.24 + 2.51 * i,
						z,
						w,
						2.62,
						w,
						i % 2 == 0 and blue or "334E73",
						slate,
						true
					)
					part(t, "Raised seam", x, h + 0.27 + 2.51 * i, z, w + 0.42, 0.48, w + 0.42, sea, bronze, false)
				end
				part(t, "Crownlet", x, h + 18, z, 2.33, 1.24, 2.32, gold, bronze)
				mast(t, x, h + 18.3, z, 8.81, berry)
			else
				for _, s in { -1, 1 } do
					for _, a in { -7, -2.36, 2.36, 7 } do
						part(t, "Merlon", x + a, h + 2, z + s * 7.16, 2.92, 3.62, 2.78, pale, rock, true)
					end
					for _, a in { -2.36, 2.36 } do
						part(t, "Merlon", x + s * 7.16, h + 2, z + a, 2.88, 3.62, 2.78, pale, rock, true)
					end
				end
				mast(t, x, h, z, 10, patina)
			end
			if z > 0 then
				banner(t, x, h - 4.5, z + 7.51, berry)
			end
		end
		tower("Sentinel", -34, 32, 23, false)
		tower("Dawn Bell", 34, 32, 28, true)
		tower("Starling", -34, -32, 31, true)
		tower("High Watch", 34, -32, 26, false)
		for _, s in { -1, 1 } do
			part(o, "Curtain", 34 * s, 6.68, 0, 7, 17.36, 51, pale, rock, true)
			part(o, "Wall walk", 34 * s, 15.68, 0, 8, 0.64, 51, gray, slate, true)
			part(o, "Parapet", 37 * s, 16.87, 0, 1.74, 1.88, 51, "AF9581", stone, true)
			part(o, "Battered foot", 34 * s, 0.47, 0, 9, 7.06, 51, "6B6470", rock, true)
			part(o, "Entry flank", 17.36 * s, 7, 32, 20.91, 18, 7.9, pale, rock, true)
			part(o, "Parapet", 17.36 * s, 16.87, 35.28, 20.91, 1.88, 1.76, "AF9581", stone, true)
			part(o, "Buttress", s * 22, 7, 36.42, 3.06, 18, 2.86, "B39781", stone, true)
			part(o, "Gate shoe", s * 8.67, 0.61, 36, 4.94, 7.16, 4.18, cliff, rock, true)
			part(o, "Gate pier", s * 8.67, 10.66, 36, 3.93, 13.1, 3.4, "A18C76", stone, true)
			part(o, "Gate molding", s * 8.67, 12.91, 36, 4.81, 0.9, 4.01, lit, stone, true)
			part(o, "Gate arch", s * 6.13, 14.08, 36.1, 3.08, 3.31, 3, gray, slate, true, A(0, 0, -s * 0.79))
			part(o, "Torch shelf", s * 8.73, 6.31, 38.23, 1.12, 0.53, 1.81, ink, wood, true)
			lantern(o, s * 8.73, 7.7, 38.67)
			banner(o, s * 16, 15.63, 36.32, patina)
			for _, z in { -22, -17, -12, -7, -2, 3, 8, 13, 18, 23 } do
				part(o, "Merlon", 37 * s, 18.94, z, 1.96, 2.46, 3, pale, rock, true)
			end
			for _, x in { 13, 18, 23 } do
				part(o, "Merlon", s * x, 18.94, 35.28, 3, 2.46, 2, pale, rock, true)
			end
		end
		part(o, "Back curtain", 0, 7, -32, 55, 18, 7.9, pale, rock, true)
		part(o, "Back crest", 0, 16.87, -35.28, 55, 1.88, 1.76, "AF9581", stone, true)
		for x = -25, 25, 5 do
			part(o, "Merlon", x, 18.94, -35.28, 3.08, 2.46, 2, pale, rock, true)
		end
		part(o, "Architrave", 0, 16.8, 32.73, 17.12, 5.93, 10.34, "928072", stone, true)
		part(o, "Gate roof", 0, 20, 32.73, 21.84, 1.19, 11, "52536B", slate, true)
		for x = -8, 8, 4 do
			part(o, "Royal merlon", x, 22, 37, 2.72, 3, 2.11, pale, rock, true)
		end
		part(o, "Gate jewel", 0, 16.78, 38.01, 3.63, 3.63, 0.51, gold, bronze, false, A(0, 0, pi / 4))
		part(o, "Star sapphire", 0, 16.78, 38.39, 2.41, 2.41, 0.54, patina, slate, false, A(0, 0, pi / 4))
		for x = -6, 6, 2 do
			part(o, "Raised grille", x, 12.75, 34, 0.62, 3.14, 0.56, ink, bronze, true)
		end
		part(o, "Raised grille rail", 0, 12.37, 34, 13.71, 0.5, 0.67, iron, bronze, true)
		-- Twenty real steps at 0.7 × 1.5 studs up to a contiguous parapet walk.
		for i = 1, 20 do
			local h = i * 0.70
			part(
				o,
				"West stairs",
				-23,
				2 + h / 2,
				15.75 - (i - 1) * 1.50,
				8.41,
				h,
				1.5,
				i % 2 == 0 and "9D8B75" or "AA987E",
				stone,
				true
			)
		end
		part(o, "Landing", -23.82, 9, -19.1, 12.36, 14, 11.2, "927E75", rock, true)
		part(o, "Overlook", -22, 9, -26.375, 9.05, 14, 3.35, "927E75", rock, true)
		part(o, "Stone baluster", -17.95, 17.38, -20.83, 0.64, 2.94, 14.4, gray, slate, true)
		local h = model(site, "Hall of Embers")
		part(h, "High hall", 4, 1.5, -18, 33, 1.7, 18.7, "A87447", oak, true)
		part(h, "West wall", -11.37, 12.39, -18, 1.83, 20.08, 18.6, pale, rock, true)
		part(h, "East wall", 19.37, 12.39, -18, 1.83, 20.08, 18.6, pale, rock, true)
		part(h, "Chancel", 4, 12.39, -26.61, 31.46, 20.08, 1.53, pale, rock, true)
		for _, s in { -1, 1 } do
			part(h, "Hall front", 4 + s * 10.55, 12.39, -9.51, 11.32, 20.08, 1.66, pale, stone, true)
			part(h, "Door pier", 4 + s * 5.14, 8.07, -8.55, 1.31, 11.53, 1.42, rail, wood, true)
			part(h, "Fascia", 4 + s * 15.6, 12.46, -8.55, 1.51, 20.13, 1.42, rail, wood, true)
			window(h, 4 + s * 10.52, 10.27, -8.58, 4.5, 9.33, true)
			part(h, "Shutter", 4 + s * 10.52, 5.24, -8.44, 7.46, 1.04, 1.28, "847362", slate)
			part(h, "Beam", 4 + s * 8.55, 19.38, -8.64, 0.94, 8.21, 1, rail, wood, false, A(0, 0, s * 0.84))
			bench(h, 4 + s * 9.54, 2.35, -16, 7.73)
			bench(h, 4 + s * 9.54, 2.35, -20, 7.73)
			banner(h, 4 + s * 9.33, 16.84, -25.45, berry)
		end
		part(h, "High beam", 4, 17.52, -9.48, 9.94, 9.81, 1.73, honey, oak, true)
		part(h, "Door molding", 4, 13.12, -8.53, 12.32, 1.34, 1.52, rail, wood, true)
		part(h, "Timber tie", 4, 22, -8.62, 33, 1.22, 1.43, rail, wood)
		lintel(h, 4, 13, -8.53, 10.71, 2.03)
		roof(h, 4, 22.43, -18, 33, 18.6, 13.9, "7D3742", "D79A4F", oak)
		window(h, 4, 26.7, -8.41, 5.33, 5.51, true)
		part(h, "Vent stack", 4, 22.21, -24, 4.97, 28.9, 3.55, "998476", rock, true)
		part(h, "Vent", 4, 37, -24, 5.61, 0.85, 4, gray, slate, true)
		hearth(h, 4, 2.35, -24)
		part(h, "Rug", 4, 2.39, -14, 5.43, 0.09, 10, berry, cloth)
		for _, s in { -1, 1 } do
			part(h, "Sconce", 4 + s * 5.06, 9.22, -7.38, 0.54, 0.49, 1.49, ink, wood)
			lantern(h, 4 + s * 5.06, 10.4, -6.92)
		end
		local c = model(site, "Steward's yard")
		for _, z in { 3.72, 8.94 } do
			bench(c, 18.1, 2, z, 10)
		end
		part(c, "Oak table", 18.1, 4.83, 6.3, 10.35, 0.66, 3.37, honey, wood, true)
		for _, x in { 14.6, 21.6 } do
			part(c, "Oak legs", x, 3.4, 6.3, 0.76, 2.78, 2.94, rail, wood, true)
		end
		for i = 1, 3 do
			chest(c, 12 + i * 4.52, 2, 22.34)
		end
		for _, x in { -16.3, 26.61 } do
			part(c, "Wood post", x, 5.62, 21, 0.58, 7.8, 0.56, rail, wood, true)
			lantern(c, x, 10.4, 21)
		end
	end
	return report
end
