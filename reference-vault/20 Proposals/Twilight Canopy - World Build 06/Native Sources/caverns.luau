-- Twilight Canopy | Sundial Hollow. Build-time, no scripts or paid assets.
-- Follow the amber paving for the two-way dry loop; wade under the old
-- bridge and through the blue veil to see the abandoned water clock.
return function(parent)
	local V, C, A, H = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex
	local tags = game:GetService("CollectionService")
	local rng = Random.new(661702)
	local function R(a, b)
		return rng:NextNumber(a, b)
	end
	local function model(name, owner)
		local m = Instance.new("Model")
		m.Name = name
		m.Parent = owner
		return m
	end
	local root = model("Sundial Hollow")
	local rock = model("Strata and grotto", root)
	local trail = model("Lamplighter walk", root)
	local pool = model("Blind spring", root)
	local clock = model("Drowned sundial", root)
	local wild = model("Rootlights", root)
	local total = 0
	local function part(g, n, x, y, z, w, h, d, col, mat, collision, alpha, r)
		local p = Instance.new("Part")
		p.Name = n
		p.Size = V(w, h, d)
		p.CFrame = C(x, y, z) * (r or C())
		p.Anchored = true
		p.CanCollide = collision == true
		p.CanTouch = false
		p.CanQuery = p.CanCollide
		p.Material = Enum.Material[mat or "Slate"]
		p.Color = H(col)
		p.Transparency = alpha or 0
		p.CastShadow = p.Transparency < 0.12 and mat ~= "Neon"
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = g
		total += 1
		return p
	end
	local function stone(g, n, x1, x2, z1, z2, y0, y1, col, mat)
		return part(
			g,
			n,
			(x1 + x2) / 2,
			(y0 + y1) / 2,
			(z1 + z2) / 2,
			x2 - x1,
			y1 - y0,
			z2 - z1,
			col,
			mat or "Rock",
			true
		)
	end
	local function lamp(p, c, r, v)
		local l = Instance.new("PointLight")
		l.Color = H(c)
		l.Range = r
		l.Brightness = v
		l.Shadows = false
		l.Parent = p
	end
	local palette = { "554B50", "625453", "645453", "594D4E", "4A4352", "64585A", "5E555D" }
	local function shale()
		return palette[rng:NextInteger(1, #palette)]
	end
	local function strata(x, z, w, d, base, top, tilt, col)
		return part(
			rock,
			"Cleaved porphyry",
			x,
			(base + top) * 0.5,
			z,
			w,
			top - base,
			d,
			col or shale(),
			"Rock",
			true,
			0,
			A(0, tilt or 0, 0)
		)
	end

	-- The bed is solid even under the water. All routes have full-depth rock
	-- beneath them; none of the terrain carve is a bottomless pit.
	stone(rock, "Basin rock", 48, 158, -262, -190, -20, -7.8, "325557", "Slate")
	stone(rock, "Inner ledge", 48, 158, -262, -257, -8, 19, "494453")
	stone(rock, "Southern sill", 49, 158, -198.9, -190, -8, 19, "604D4B")
	stone(rock, "East seam", 149, 158, -257, -198.9, -8, 19, "504757")
	stone(rock, "West seam", 47, 56, -257, -211.8, -8, 19, "694E40")
	stone(rock, "Sounding vault", 47, 158, -262, -190, 17, 19, "554950")
	stone(rock, "Low portal", 48.5, 66, -224, -194, 11.8, 17.2, "765E4D")
	stone(rock, "Mountain socket", 47, 158, -262, -218, 18.97, 21.6, "715858")
	stone(rock, "Western jamb", 49.1, 53, -211.78, -198.96, -8, 1.96, "735951")
	-- Offset the bands on the exposed upper surface. Angled weathering
	-- terminates in the parent mountain, never in an unsupported floating lip.
	for k = 0, 6 do
		local left = 50 + 104 * k / 7
		local split = -223 + R(-9, 9)
		for j = 1, 2 do
			local x0, x1 = left, left + 104 / 7
			local z0, z1 = if j == 1 then -260 else split, if j == 1 then split else -192
			stone(rock, "Ridge pavement", x0, x1, z0, z1, 18.8, 19 + R(0.15, 1.1), shale(), "Slate")
			strata(
				left + 7.2,
				(z0 + z1) / 2,
				R(9.5, 11),
				math.min(17, z1 - z0 - 4),
				19,
				R(20.15, 21.8),
				R(-0.14, 0.14),
				"716052"
			)
		end
	end
	for i = 1, 10 do
		local x = 51 + i * 9
		strata(x, -197, R(6.5, 10), R(4, 6), -7.9, R(11, 17.6), R(-0.15, 0.15))
		strata(x, -198, R(6, 9), R(4.5, 6.4), R(10.5, 13), 17.3, R(-0.15, 0.15))
		if x < 91 or x > 119 then
			strata(x, -254, R(7, 11), R(8.2, 10), -7.9, 17.4, R(-0.17, 0.17))
			strata(x, -251, R(7, 11), R(4, 6), R(14, 15.3), 17.3, R(-0.21, 0.21))
		end
	end
	-- Shoulder blocks compress the entrances and open to a taller main hall.
	for _, v in ipairs({
		{ 60, -221, 14, 15, -7.9, 17.5, -0.19 },
		{ 65, -235, 11, 17, -7.9, 17.3, 0.08 },
		{ 59, -242, 13, 18, -7.9, 17.5, 0.13 },
		{ 66, -247, 12, 8, -7.9, 17.5, 0.13 },
		{ 65, -217, 9, 8, -7.9, 10.5, 0.15 },
		{ 61, -212, 10, 5, 10.1, 17.7, -0.11 },
		{ 65, -207, 8, 14, 11.5, 17.7, 0.08 },
		{ 72, -227, 8, 17, 14.4, 17.6, -0.14 },
		{ 146, -212, 12, 20, -7.9, 17.3, 0.04 },
		{ 141, -203, 7, 11, -7.9, 17.6, -0.23 },
		{ 147, -229, 11, 17, -7.9, 17.3, -0.25 },
		{ 145, -243, 13, 17, -7.9, 17.3, 0.16 },
		{ 140, -236, 5, 13, 14.9, 17.3, -0.25 },
		{ 88, -242, 11, 17, 15.8, 17.3, 0.18 },
		{ 117, -237, 13, 22, 15.7, 17.3, -0.11 },
		{ 100, -202, 21, 13, 11.1, 17.3, -0.15 },
		{ 118, -204, 18, 13, 12.9, 17.2, 0.12 },
		{ 90, -217, 12, 21, 12.6, 17.3, -0.34 },
		{ 106, -232, 16, 8, 15.4, 17.2, 0.06 },
	}) do
		strata(table.unpack(v))
	end

	-- Horizontal landings overlap the ramp tangent by a fraction of a stud.
	local function floor(name, x1, x2, z1, z2, y, c)
		return stone(trail, name, x1, x2, z1, z2, -7.91, y, c or "876959", "Cobblestone")
	end
	local function incline(name, a, b, w, depth, c)
		local frame = CFrame.lookAt((a + b) * 0.5, b)
		local p = part(trail, name, 0, 0, 0, w, depth, (b - a).Magnitude + 0.15, c, "Cobblestone", true)
		p.CFrame = frame * C(0, -depth * 0.5, 0)
		return frame
	end
	floor("Waterfall return", 50, 83, -212, -198.9, 2, "8A7055")
	incline("Sunken road", V(83, 2, -205), V(96, -2, -205), 11.95, 5.9, "806858")
	floor("Sloped road foot", 83, 96, -212, -198.9, -2.25)
	floor("Amber bank", 96, 149, -212, -198.9, -2, "8C6D53")
	floor("East tower", 127, 149, -236, -212, -2)
	floor("West tower", 53, 83, -236, -212, 2)
	incline("Moon stair", V(138, -2, -212), V(138, 6, -236), 22, 6, "89735C")
	incline("Bell stair", V(77, 2, -212), V(77, 6, -236), 12, 4.3, "938064")
	-- Fill the hollow under the steepest slope and back both with angled stone.
	floor("Moon stair abutment", 127, 149, -236, -228, 1.6)
	floor("Western approach", 53, 86, -257, -236, 6)
	floor("Eastern approach", 124, 149, -257, -236, 6)
	-- Accessible pools on both sides of the viaduct, linked by the central arch.
	stone(trail, "High crossing", 85.8, 124.2, -247.7, -236.3, 4.5, 6, "A98154", "Sandstone")
	for _, s in ipairs({ -1, 1 }) do
		local x = 105 + s * 14
		strata(x, -242, 9.4, 11.5, -7.95, 4.7, 0.02 * s, "6D5048")
		part(
			trail,
			"Springer",
			x - s * 3.9,
			1.2,
			-242,
			4.25,
			6,
			11.1,
			"896554",
			"Sandstone",
			true,
			0,
			A(0, 0, 0.68 * s)
		)
		for _, z in ipairs({ -247.55, -236.45 }) do
			part(trail, "Chiseled band", x, 4.4, z, 10.5, 1.5, 1.23, "AA8253", "Sandstone", true)
			part(trail, "Peach keystone", 105 + s * 0.67, 4.45, z, 1.3, 2.2, 1.32, "CE9B5E", "Sandstone", true)
			for i = 1, 3 do
				local t = i * 0.38
				part(
					trail,
					"Arch stone",
					105 + s * 8.4 * math.sin(t),
					-3.8 + 8 * math.cos(t),
					z,
					3.1,
					1.7,
					1.18,
					"AE8252",
					"Sandstone",
					true,
					0,
					A(0, 0, -s * t)
				)
			end
			for k = 0, 3 do
				local x1 = 105 + s * (2.72 + 5.3 * k)
				part(trail, "Chipped parapet", x1, 6.64, z, 5.22, 1.34, 1.03, "8A6552", "Sandstone", true)
				if k % 2 == 1 then
					part(trail, "Pillar", x1, 7.52, z, 1.48, 3.04, 1.48, "AD865A", "Sandstone", true)
					part(trail, "Cap", x1, 9.03, z, 1.88, 0.4, 1.88, "CA9B60", "Sandstone", true)
				end
			end
		end
	end
	-- A shallow real ramp out of the basin: even a non-jumping avatar can
	-- return from the concealed sundial. Its turn-in is on the warm south bank.
	incline("Wading ramp", V(105, -2, -212), V(105, -7.8, -231), 11, 1.65, "92735B")
	for _, s in ipairs({ -1, 1 }) do
		for i = 0, 4 do
			local h = -2 - i * 1.1
			part(
				trail,
				"Guide stone",
				105 + s * 5.85,
				h - 0.1,
				-213 - i * 3.61,
				1.3,
				1.4,
				3,
				"9B7956",
				"Sandstone",
				true,
				0,
				A(0.3, 0, 0.03 * s)
			)
		end
	end
	for i = 0, 20 do
		local x = 53 + i * 3.95
		local y = 2 - 4 * math.clamp((x - 83) / 13, 0, 1)
		local slope = if x > 83 and x < 96 then -math.atan(4 / 13) else 0
		part(
			trail,
			"Dappled stone",
			x,
			y + 0.026,
			-205.3 + 0.65 * math.sin(i * 1.13),
			R(2, 3.3),
			0.09,
			R(1.6, 2.7),
			"B89162",
			"Sandstone",
			false,
			0,
			A(0, 0, slope) * A(0, R(-0.35, 0.35), 0)
		)
	end
	for _, x in ipairs({ 77, 133 }) do
		local y0 = if x == 77 then 2 else -2
		local rise = 6 - y0
		for i = 1, 7 do
			part(
				trail,
				"Worn step nose",
				x,
				y0 + rise * i / 8 + 0.02,
				-212 - 3 * i,
				9,
				0.13,
				0.49,
				"AD895E",
				"Limestone",
				false,
				0,
				A(math.atan(rise / 24), 0, 0)
			)
		end
	end
	-- Natural side arches and the springs that break through them.
	for _, s in ipairs({ -1, 1 }) do
		local cx = 105 + s * 20.3
		for j = 1, 2 do
			local z = if j == 1 then -216 else -232.5
			strata(cx, z, 7.2, 8, -8, 17.5, 0.14 * s)
			strata(cx - s * 1.9, z, 6.5, 6, -8, R(-1, 3), -0.16 * s, "655559")
			strata(cx - s * 1.35, z, 6, 8.1, 8, 17.4, -0.09 * s, "64535A")
			part(
				rock,
				"Arch shoulder",
				cx,
				9,
				z + (if j == 1 then -3.68 else 3.68),
				7,
				8.7,
				4.25,
				"6A5652",
				"Rock",
				true,
				0,
				A(if j == 1 then 0.55 else -0.55, 0, 0)
			)
		end
		strata(cx, -224, 7, 18.2, 11.5, 17.6, -0.08 * s)
		strata(cx + s * 1, -224, 4.5, 9.5, -8, 17.5, 0.03 * s, "3A4551")
	end
	part(pool, "Blue shallows", 105, -7.27, -229.4, 45, 0.92, 35, "0C8790", "SmoothPlastic", false, 0.28)
	part(pool, "Jade underlight", 105, -7.75, -229.4, 45, 0.07, 35, "186A76", "SmoothPlastic", false, 0.14)
	-- Narrow luminous channels make an otherwise still pool read as moving.
	for i = 1, 16 do
		local x, z = R(90, 120), R(-235, -213)
		local q = part(
			pool,
			"Reflected thread",
			x,
			-6.785,
			z,
			R(1.4, 4),
			0.038,
			0.16,
			"88E1DA",
			"SmoothPlastic",
			false,
			0.33,
			A(0, R(-0.35, 0.35), 0)
		)
		q:SetAttribute("Period", R(3.1, 5.2))
		tags:AddTag(q, "CC05Ripple")
	end
	local function veil(x, z, angle, width, y0, y1, num)
		local base = C(x, 0, z) * A(0, angle, 0)
		local function spray(n, u, y, v, w, h, d, c, t)
			local p = part(pool, n, 0, 0, 0, w, h, d, c, "SmoothPlastic", false, t)
			p.CFrame = base * C(u, y, v)
			return p
		end
		local full = y1 - y0
		spray("Spring lip", 0, y1 - 0.3, 0, width + 0.72, 1.14, 1.45, "86E3DB", 0.18)
		spray("Deep water", 0, y0 + full * 0.5, -0.38, width, full, 1.02, "198599", 0.33)
		for i = 1, num do
			local u = width * ((i - 0.5) / num - 0.5)
			local off = R(0.08, 0.58)
			spray(
				"Falling ribbon",
				u,
				y0 + full * 0.5,
				off,
				width / num + 0.02,
				full,
				0.4,
				({ "4BA8BA", "6ED4D8", "49B8C4" })[i % 3 + 1],
				0.38
			)
			for j = 1, 2 do
				local h = R(1.5, 3.75)
				local a, b = y1 - h * 0.5, y0 + h * 0.5
				local phase = (i * 0.377 + j * 0.5) % 1
				local q =
					spray("Foam", u + R(-0.4, 0.4), a - (a - b) * phase, off + 0.25, 0.29, h, 0.11, "CCFBF0", 0.29)
				q:SetAttribute("Phase", phase)
				q:SetAttribute("Top", a)
				q:SetAttribute("Bottom", b)
				q:SetAttribute("Period", R(1.15, 1.85))
				tags:AddTag(q, "CC05Fall")
			end
			spray("Bubbles", u, y0 + 0.14, off + 0.18, width / num + 0.24, R(0.37, 0.87), R(1.1, 1.7), "B4EEE9", 0.31)
			local q = spray("Fleck", u, y0 + 0.044, off + 1.38, 0.95, 0.06, 1.86, "86E0DE", 0.35)
			q:SetAttribute("Period", R(1.9, 3.4))
			tags:AddTag(q, "CC05Ripple")
		end
	end
	veil(87.25, -224.2, math.pi / 2, 9.25, -6.8, 11.65, 6)
	veil(122.75, -224.2, -math.pi / 2, 8.8, -6.8, 11.7, 6)
	-- Slip through this curtain; it never collides. Water shallows give way
	-- to old stone, and the worn dial can only be seen from below the bridge.
	veil(105, -247.55, 0, 12.9, -6.8, 4.5, 7)
	stone(clock, "Vault floor", 90, 120, -257, -247.6, -7.9, -7.52, "847050", "Cobblestone")
	stone(clock, "West return seal", 85, 95, -257, -247.9, -8, 17.1, "59474E")
	stone(clock, "East return seal", 115, 125, -257, -247.9, -8, 17.1, "604B46")
	stone(clock, "Chamber lintel", 92, 118, -257, -248, 1.8, 17.1, "645355", "Rock")
	for _, s in ipairs({ -1, 1 }) do
		strata(105 + 10 * s, -253, 5.4, 7.5, -8, 4, s * 0.16, "865D43")
		for j = 0, 4 do
			part(clock, "Cut jamb", 105 + 6.7 * s, -6.63 + 1.83 * j, -255, 2.1, 1.8, 3.3, "A47347", "Sandstone", true)
		end
		part(clock, "Oxide stain", 105 + s * 4, -2.38, -256.59, 3.5, 8.55, 0.64, "44645C", "Slate", false)
	end
	for i = 0, 16 do
		local a = i * 2 * math.pi / 17
		local x, y = 105 + 3.51 * math.sin(a), -2.87 + 3.51 * math.cos(a)
		part(
			clock,
			"Seventeen cuts",
			x,
			y,
			-256.08,
			1.24,
			0.62,
			0.88,
			if i == 0 then "F8CA59" else "BD8754",
			"Metal",
			false,
			0,
			A(0, 0, -a)
		)
		if i % 4 == 0 then
			part(clock, "Amber stud", x, y, -255.6, 0.3, 0.32, 0.13, "FFCA6F", "Neon", false, 0.16, A(0, 0, 0.79 - a))
		end
	end
	local hub =
		part(clock, "Polished hub", 105, -2.87, -255.73, 1.34, 1.34, 0.76, "F7BF5D", "Metal", false, 0, A(0, 0, 0.79))
	part(clock, "Broken gnomon", 104.17, -1.85, -255.8, 0.53, 2.79, 0.31, "F3BA56", "Metal", false, 0, A(0, 0, 0.67))
	lamp(hub, "FFAE63", 13, 1.2)

	-- A lit edge leads the eye to the far steps without arrow signs or UI.
	local function lantern(x, y, z)
		local wood = "54352C"
		part(trail, "Peg", x, y + 1.92, z, 0.67, 3.92, 0.67, wood, "Wood", true)
		part(trail, "Foot", x, y + 0.45, z, 1.15, 1.17, 1.15, "745048", "Cobblestone", true)
		part(trail, "Forged seat", x, y + 3.89, z, 1.47, 0.32, 1.47, "49383A", "Metal", false)
		local p = part(trail, "Honey glass", x, y + 4.62, z, 0.89, 1.24, 0.89, "FFC05B", "Neon", false, 0.1)
		part(trail, "Cap", x, y + 5.34, z, 1.44, 0.29, 1.44, "51403B", "Metal", false)
		part(trail, "Finial", x, y + 5.66, z, 0.56, 0.42, 0.56, "C69451", "Metal", false)
		lamp(p, "FFC178", 20, 1.28)
	end
	lantern(57, 2, -209.5)
	lantern(73, 2, -201.6)
	lantern(99, -2, -210.4)
	lantern(132, -2, -201.3)
	lantern(123, 6, -246.5)
	lantern(86, 6, -237.7)
	local function mote(x, y, z, c, r)
		local m = part(wild, "Drifting spore", x, y, z, 0.165, 0.165, 0.165, c, "Neon", false, 0.11)
		m.Shape = Enum.PartType.Ball
		m:SetAttribute("Radius", r)
		m:SetAttribute("Period", R(3.8, 6.9))
		tags:AddTag(m, "CC05Glow")
		return m
	end
	for _, v in ipairs({
		{ 92, -6.85, -220 },
		{ 118, -6.85, -228 },
		{ 97, -7.49, -252 },
		{ 113, -7.49, -253 },
		{ 69, 2, -214 },
		{ 138, -0.66, -216 },
		{ 119, 6, -249 },
		{ 75, 6, -248 },
	}) do
		local x, y, z = table.unpack(v)
		local cap
		for i = 1, 3 do
			local u = x + (i - 2) * 1.14
			local h = if i == 2 then 1.63 else R(0.49, 1.16)
			local w = h * 1.21
			part(wild, "Milk stalk", u, y + (h - 0.99) * 0.5, z, 0.38, h + 0.99, 0.38, "C2CDAF", "SmoothPlastic", false)
			cap = part(
				wild,
				"Glowcap",
				u,
				y + h,
				z,
				w,
				h * 0.48,
				w,
				"5683A0",
				"SmoothPlastic",
				false,
				0,
				A(0, R(0, 0.6), 0.085 * i)
			)
			part(wild, "Gills", u, y + h - 0.25, z, w * 0.95, 0.16, w * 0.95, "86FCE4", "Neon", false, 0.2)
		end
		lamp(cap, "7ADAE4", 13, 0.91)
		for i = 1, 3 do
			mote(x + R(-2, 2), y + R(1, 3.17), z + R(-1, 1), "92FFE2", 1)
		end
	end
	for _, v in ipairs({
		{ 94, -217 },
		{ 116, -216 },
		{ 115, -232 },
		{ 100, -240 },
		{ 122, -241 },
		{ 69, -224 },
		{
			144,
			-230,
		},
		{
			97,
			-221,
		},
	}) do
		local x, z = table.unpack(v)
		for i = 1, 3 do
			local h = R(2.8, if z < -235 or x < 75 then 4.05 else 7.65)
			local p = part(
				wild,
				"Hanging roots",
				x + i * 0.93,
				17.2 - h * 0.5,
				z + R(-0.55, 0.55),
				R(0.22, 0.55),
				h,
				R(0.27, 0.43),
				"445C3D",
				"Grass",
				false
			)
			local f = part(
				wild,
				"Root tip",
				p.Position.X,
				17.23 - h,
				p.Position.Z,
				0.39,
				0.64,
				0.4,
				"8FD2B3",
				"Neon",
				false,
				0.3
			)
			for _, q in ipairs({ p, f }) do
				q:SetAttribute("Center", V(p.Position.X, 17.2, p.Position.Z))
				q:SetAttribute("Amplitude", 0.056)
				q:SetAttribute("Phase", i / 3)
				tags:AddTag(q, "CC05Sway")
			end
		end
	end
	assert(total <= 600, "Sundial Hollow budget")
	root:SetAttribute("Parts", total)
	root.Parent = parent
	return root
end
