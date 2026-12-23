-- Bellfall Keep. Build 07 original, authored once in Edit; no runtime collision changes.
-- West cliff and all the living trees are retained. The old span is broken overhead;
-- neither branch of the fork at (-198,18.8,301.5) requires jumping to reach a tower.
return function(parent, groundAt)
	assert(not game:GetService("RunService"):IsRunning(), "Edit only")
	assert(not parent:FindFirstChild("Bellfall Keep"), "Already placed")
	local V, C, A, H, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex, Enum.Material
	local tags = game:GetService("CollectionService")
	local rng = Random.new(70814)
	local root = Instance.new("Model")
	root.Name = "Bellfall Keep"
	local stats = { parts = 0, solid = 0, lights = 0, sway = 0 }
	local group
	local function chapter(n)
		group = Instance.new("Model")
		group.Name = n
		group.Parent = root
	end
	local Ash, Sun, Bed, Face, Clay, Wood, Bark, Leaf, Moss =
		"948B83", "CFB892", "665D64", "ABA097", "A27861", "87513B", "543A34", "40805A", "75964A"
	local slate, brick, cob, plank, turf = M.Slate, M.Brick, M.Cobblestone, M.WoodPlanks, M.Grass
	local function piece(n, cf, w, h, d, c, m, solid)
		local p = Instance.new("Part")
		p.Name = n
		p.Anchored = true
		p.Size = V(w, h, d)
		p.CFrame = cf
		p.Material = m or slate
		p.Color = H(c)
		p.CanCollide = solid == true
		p.CanTouch = false
		p.CanQuery = p.CanCollide
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = group
		stats.parts += 1
		if solid then
			stats.solid += 1
		end
		return p
	end
	-- Masonry always expressed by its actual corners. Walkable steps are the visible blocks.
	local function wall(n, x0, x1, y0, y1, z0, z1, c, m)
		return piece(n, C((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), x1 - x0, y1 - y0, z1 - z0, c, m, true)
	end
	local function timber(n, a, b, w, h, c, solid)
		return piece(n, CFrame.lookAt((a + b) * 0.5, b), w, h, (a - b).Magnitude, c, plank, solid)
	end
	local function sway(p, amp)
		p:SetAttribute("Amplitude", amp)
		p:SetAttribute("Center", p.Position + V(0, p.Size.Y * 0.47, 0))
		tags:AddTag(p, "CC05Sway")
		stats.sway += 1
	end
	local function ivy(x, y, z, length)
		piece("Stonecrop", C(x - 0.5, y + 0.13, z), 1.9, 0.44, 2.7, Moss, turf)
		for j = -1, 1 do
			local h = length * (j == 0 and 1 or rng:NextNumber(0.33, 0.83))
			local f = C(x + 0.16, y + 0.13, z + j * 0.68)
			local p = piece(
				"Wall ivy",
				f * A(rng:NextNumber(-0.11, 0.11), 0, 0) * C(0, -h * 0.5, 0),
				0.39,
				h,
				0.79,
				j == 0 and Leaf or "568A4D",
				turf
			)
			if j == 0 then
				sway(p, 0.026)
			end
		end
	end
	local function lantern(x, y, z)
		piece("Hanging arm", C(x - 0.65, y + 1.3, z), 2, 0.3, 0.35, Bark, plank)
		piece("Hook", C(x, y + 0.87, z), 0.16, 0.7, 0.16, "654D42", M.Metal)
		piece("Hood", C(x, y + 0.67, z), 1.4, 0.27, 1.4, "35716A", M.Metal)
		local lamp = piece("Hearth-glass", C(x, y, z), 0.84, 1.13, 0.84, "FFB357", M.Neon)
		piece("Tray", C(x, y - 0.65, z), 1.16, 0.24, 1.16, Bark, M.Metal)
		local l = Instance.new("PointLight")
		l.Color = H("FFBD76")
		l.Range = 16
		l.Brightness = 1.6
		l.Shadows = false
		l.Parent = lamp
		stats.lights += 1
	end
	local function path(a, b, width, c)
		piece(
			"Worn causeway",
			CFrame.lookAt((a + b) * 0.5, b) * C(0, -1.95, 0),
			width,
			3.9,
			(a - b).Magnitude + 0.12,
			c,
			cob,
			true
		)
	end
	chapter("Rainshadow postern")
	path(V(-156.25, 16.17, 306), V(-167, 17.85, 306), 6.5, "A48468")
	path(V(-167, 17.85, 306), V(-179, 18.8, 303.5), 6.5, "AC8F70")
	path(V(-179, 18.8, 303.5), V(-191, 18.8, 301.5), 7.8, "AF987B")
	wall("Bell court", -199, -190.7, 14, 18.78, 297.65, 305.55, "AD9275", cob)
	-- Constructed stepped arch with a faded teal drop, a stone seal and a snapped right tooth.
	for _, s in { -1, 1 } do
		local z = 303 + s * 6.9
		wall("Pillar", -183, -179.45, 13, 29.3, z - 1.9, z + 1.9, Ash, brick)
		wall("Plinth", -183.45, -179, 14, 20.3, z - 2.24, z + 2.24, Bed, cob)
		wall("Drip", -183.52, -178.94, 20.3, 20.96, z - 2.32, z + 2.32, Face)
		wall("Impost", -183.3, -179.15, 26.35, 27.1, z - 2.5, z + 2.5, Sun)
		for j = 0, 2 do
			local fz = 303 + s * (5.44 - j * 1.18)
			piece(
				"Stepped haunch",
				C(-181.18, 27.64 + j * 1.05, fz),
				4.05,
				1.06,
				2.95,
				j % 2 == 0 and Face or Ash,
				slate,
				true
			)
		end
		piece("Coping return", C(-181, 31.15, z), 3.96, 3.75, 2.94, Ash, brick, true)
	end
	wall("Lintel", -183, -179.4, 30.21, 31.55, 294.2, 311.8, Clay, brick)
	wall("Coping", -183.33, -179.16, 31.55, 32.19, 293.9, 312.1, Sun)
	for _, z in { 296.1, 300.55, 305.45, 309.9 } do
		local y = if z == 305.45 then 32.94 else 34.45
		wall("Gate tooth", -181.94, -179.66, 32.19, y, z - 1.12, z + 1.12, Face)
	end
	piece("Lockstone", C(-181.15, 30.12, 303), 4.42, 3.1, 2.55, Sun, slate, true)
	piece("Green copper", C(-178.83, 30.14, 303) * A(math.pi / 4, 0, 0), 0.33, 1.39, 1.39, "356C69", M.CorrodedMetal)
	piece("Old sun", C(-178.62, 30.14, 303) * A(math.pi / 4, 0, 0), 0.15, 0.74, 0.74, "F2B855", M.Metal)
	lantern(-178.38, 24, 296.2)
	ivy(-179.19, 32.18, 299.2, 3.65)
	ivy(-179.16, 34.43, 309.7, 6.3)
	-- Ragged return walls end before the oak, the firs and trail.
	for _, p in
		{
			{ -186.5, 295, 25.1 },
			{ -190.4, 295, 22.6 },
			{ -194.3, 295, 21.8 },
			{ -197.9, 295, 19.4 },
			{ -181.6, 313.7, 25.8 },
			{ -181.6, 317.5, 22 },
			{ -181.6, 321.3, 19.3 },
		}
	do
		local x, z, y = table.unpack(p)
		piece("Fallen curtain", C(x, (y + 13) / 2, z), 3.96, y - 13, 3.9, Ash, cob, true)
		piece("Turf lip", C(x - 0.09, y + 0.1, z + 0.12) * A(0, 0.044, 0), 3.88, 0.34, 3.7, Moss, turf)
	end
	wall("Hinge of the lost wall", -185.12, -182.72, 13, 26.2, 293.05, 296.57, Face, brick)
	chapter("Saddle stair")
	-- Ascending -X, level turn, -Z. Tread widths 1.25 and 1.3, risers .62 and .69.
	for i = 1, 10 do
		local x = -199 - i * 1.25
		local y = 18.8 + i * 0.62
		wall("Fore stair", x, x + 1.25, 14, y, 298.2, 304.8, if i % 3 == 1 then "B29779" else "A28770", slate)
		for _, s in { -1, 1 } do
			if i % 2 == 0 and not (i == 2 and s == 1) then
				local z = 301.5 + s * 3.57
				wall("Side cheek", x, x + 2.5, 14, y + 0.2, z - 0.29, z + 0.29, Face, cob)
			end
		end
	end
	wall("Cliff turn", -218, -211.5, 15, 25, 298, 304.9, Clay, cob)
	for i = 1, 8 do
		local z = 298 - i * 1.3
		wall("Gallery stair", -217.35, -211.57, 15, 25 + i * 0.69, z, z + 1.3, if i % 3 == 1 then Sun else Ash, slate)
	end
	wall("Low breastwork", -217.96, -217.35, 15, 31.9, 287.6, 297.93, Ash, cob)
	chapter("North belfry")
	wall("Lookout", -218, -206.85, 14, 30.52, 281.65, 287.6, Clay, cob)
	wall("Window walk", -211.57, -206.85, 14, 30.5, 287.6, 296.3, Ash, brick)
	wall("East sill", -207.86, -206.49, 30.5, 32.08, 281.65, 296.31, Sun)
	wall("North sill", -218, -207.9, 30.52, 32.06, 281.65, 283.04, Ash)
	wall("Cliff return", -218.18, -217.28, 30.52, 40.6, 281.65, 295.93, Face, brick)
	for _, z in { 282.7, 289.2, 295.4 } do
		wall("Belfry pier", -208.95, -206.68, 30.5, 41.6, z - 1, z + 1, Ash, brick)
		wall("Band", -209, -206.43, 37, 37.7, z - 1.29, z + 1.29, Sun)
		wall("Spandrel", -209.04, -206.56, 37.66, 39.25, z - 1.75, z + 1.75, Face)
	end
	wall("Back pier", -214, -212.55, 32.06, 40.6, 281.65, 283.04, Face)
	wall("Belfry lintel", -218, -206.7, 39.21, 40.72, 281.65, 296.45, Ash, brick)
	wall("Bell cornice", -218.23, -206.16, 40.72, 41.6, 281.22, 296.77, Sun)
	wall("Span support", -211.4, -208.5, 30.5, 39.24, 294.23, 296.45, Face, cob)
	wall("West shoe", -218.2, -217.09, 30, 39.24, 294.42, 296.54, Face, cob)
	wall("Brace lintel", -217.23, -211.3, 36.96, 39.25, 295.38, 296.49, Ash, brick)
	lantern(-216.04, 35.24, 292.6)
	-- Weathered bell supported by the roof truss. Small central clapper sways via existing tags.
	piece("Yoke", C(-213.18, 38.8, 290.3), 8.6, 0.65, 0.78, Bark, plank, true)
	piece("Eye", C(-211.42, 38.1, 290.3), 0.75, 1.01, 0.77, "80513A", M.Metal)
	for j, level in { { 37.4, 1.7, 0.69 }, { 36.64, 2.11, 0.91 }, { 35.94, 2.91, 0.56 } } do
		local y, d, h = table.unpack(level)
		local bell = piece(
			"Verdigris bell",
			C(-211.42, y, 290.3) * A(0, 0, math.pi / 2),
			h,
			d,
			d,
			if j == 3 then "D39951" else "427672",
			M.Metal
		)
		bell.Shape = Enum.PartType.Cylinder
	end
	sway(piece("Loose clapper", C(-211.42, 35.37, 290.3), 0.6, 0.87, 0.6, "A36739", M.Metal), 0.24)
	for _, z in { 283, 287.2, 291.5, 295 } do
		local y = if z == 291.5 then 42.63 else 44.7
		wall("Stepped merlon", -208.68, -206.42, 41.6, y, z - 1.04, z + 1.04, Face)
		if z ~= 291.5 then
			wall("Storm cap", -208.86, -206.22, y, y + 0.49, z - 1.25, z + 1.25, Sun)
		end
	end
	for _, x in { -217, -212.35 } do
		wall("Crown", -0.92 + x, x + 0.92, 41.6, 44.12, 281.63, 283.7, Ash, brick)
	end
	ivy(-206.26, 45.18, 287, 6.6)
	ivy(-206.23, 41.56, 293.6, 4.5)
	-- Last wind-torn vane. Three narrow ends blow independently, never across the path.
	wall("Signal post", -216.32, -215.88, 41.6, 50.9, 284, 284.44, Wood, plank)
	piece("Old finial", C(-216.1, 51.13, 284.22) * A(0, 0, 0.78), 0.86, 0.86, 0.8, "CC9759", M.Metal)
	piece("Crossbar", C(-214.32, 49.9, 284.22), 4.74, 0.31, 0.32, Bark, plank)
	for i = 1, 3 do
		local length = ({ 4.8, 3.1, 3.83 })[i]
		sway(
			piece(
				"Oxide pennant",
				C(-216.07 + i * 1.09, 49.83 - length * 0.5, 284.22),
				1.12,
				length,
				0.17,
				i == 2 and "DD914C" or "B44735",
				M.Fabric
			),
			0.084
		)
	end
	chapter("Cedar cloister")
	-- Lower trail goes around the standing cedar instead of trying to bridge the gap.
	path(V(-196.9, 18.81, 304.1), V(-201.14, 18.45, 310.6), 5.6, "A2856D")
	path(V(-201.14, 18.45, 310.6), V(-201.14, 19.65, 328), 5.6, "9B856C")
	path(V(-201.14, 19.65, 328), V(-206, 20, 328), 5.6, Clay)
	wall("South floor", -217.9, -205.82, 13, 19.98, 322, 334, Face, cob)
	wall("Wall west", -218, -215.7, 19.98, 40.76, 322, 334, Ash, brick)
	wall("Wall north", -215.76, -205.96, 19.98, 40.8, 322, 324, Ash, cob)
	wall("Wall south", -215.76, -207.51, 19.98, 24, 332, 334, Face, brick)
	wall("Arch spring", -208.06, -205.76, 19.98, 34.8, 330.93, 334, Ash, brick)
	wall("Hearth arch", -207.97, -205.78, 28.1, 34.14, 323.55, 330.93, Ash, brick)
	wall("Ruined crown", -209.6, -206.26, 34.12, 38.15, 323.21, 326.5, Face, cob)
	wall("Split pier", -215.56, -212.3, 24, 31.61, 332.03, 334.23, Ash, brick)
	wall("Clasp", -216, -205.61, 27.45, 28.48, 331.45, 334.31, Sun)
	wall("Span bed", -217.95, -207, 40.77, 41.62, 321.67, 324.1, Sun)
	wall("Ashes", -215.78, -214.17, 19.91, 20.61, 325, 330.6, Bed, cob)
	lantern(-214.45, 25.08, 326.4)
	ivy(-205.8, 34.09, 328, 5.9)
	ivy(-205.76, 34.77, 332.75, 8.3)
	for j = 1, 4 do
		local z = 325.6 + j * 0.83
		piece(
			"Lost archive",
			C(-215, 21.2, z) * A(0.1 * j, 0, 0),
			0.84,
			1.44,
			0.65,
			j % 2 == 1 and Wood or "32655F",
			plank
		)
	end
	chapter("The break")
	-- A high, visibly severed footbridge. All planks rest on timbers; no invisible walk surface.
	for _, s in { 1, -1 } do
		local z = if s == 1 then 296.2 else 322.15

		for _, x in { -216.07, -210.83 } do
			local tip = z + s * (if (x < -215) == (s == 1) then 8.4 else 7.23)
			timber("Split beam", V(x, 41, z - s * 0.23), V(x, 40.94, tip), 0.56, 0.92, Bark, true)
			timber("Knee brace", V(x, 37.5, z - s * 0.41), V(x, 40.72, z + s * 4.59), 0.59, 0.53, Wood, true)
			for _, i in { 0.42, 5.68 } do
				piece("Rail post", C(x, 43.08, z + s * i), 0.35, 3.3, 0.38, Wood, plank, true)
			end
			piece("Rail", C(x, 44.26, z + s * 3.04), 0.33, 0.41, 5.94, Bark, plank, true)
		end
		for j = 1, 6 do
			piece(
				"Bridge deck",
				C(-213.45, 41.72, z + s * (j - 0.5) * 1.09),
				6.15,
				0.5,
				1.055,
				j % 3 == 1 and "A1643D" or Wood,
				plank,
				true
			)
		end
		local last = C(-213.45, 41.71, z + s * 6.5) * A(s * 0.64, 0, 0) * C(0, 0, s * 0.42)
		piece("Slipped board", last, 6.03, 0.38, 0.89, Wood, plank, true)
		local endZ = z + s * 6.43
		local hang = piece("Last tie", C(-210.85, 38.8, endZ), 0.16, 4.05, 0.16, "B49667", M.Fabric)
		sway(hang, 0.12)
	end
	-- Deliberately sparse rubble pockets, off both clear routes.
	chapter("Apron")
	local filter = RaycastParams.new()
	filter.FilterType = Enum.RaycastFilterType.Include
	filter.FilterDescendantsInstances = { workspace.Terrain }
	filter.IgnoreWater = true
	for _, patch in
		{
			{ -185, 291 },
			{ -189, 292 },
			{ -176, 312 },
			{ -194, 309 },
			{ -196.2, 317.6 },
			{ -204, 287 },
			{ -209, 309 },
			{
				-203.9,
				333.8,
			},
		}
	do
		for j = 1, 4 do
			local x, z = patch[1] + rng:NextNumber(-1.5, 1.5), patch[2] + rng:NextNumber(-1.5, 1.5)
			local hit = workspace:Raycast(V(x, 126, z), V(0, -154, 0), filter)
			if hit and hit.Position.Y < 24 then
				local h = if j == 1 then 2.5 else rng:NextNumber(0.66, 1.67)
				local cf = C(x, hit.Position.Y + h * 0.23, z)
					* A(rng:NextNumber(-0.31, 0.34), rng:NextNumber(0, 3), rng:NextNumber(-0.21, 0.36))
				piece(
					"Dislodged ashlar",
					cf,
					h * 1.27,
					h,
					h * 0.91,
					if j == 1 then Face else (j == 3 and Bed or Ash),
					cob,
					j == 1
				)
				if j == 1 then
					piece("Lichen", cf * C(0.26, h * 0.49, 0), h * 0.98, 0.26, h * 0.78, Moss, turf)
				end
			end
		end
	end
	assert(stats.parts <= 380, "Bellfall Keep part budget exceeded")
	root.Parent = parent
	return stats
end
