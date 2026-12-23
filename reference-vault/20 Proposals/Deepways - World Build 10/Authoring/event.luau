-- Earthsong | Build 10 edit pass. Immutable surface survey; no voxel writes.
return function(parent)
	local w, v, cf, rot, rgb = workspace, Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex
	assert(
		game.PlaceId == 0
			and game.GameId == 0
			and w:GetAttribute("CCWorldDeepways") == 10
			and not game:GetService("RunService"):IsRunning(),
		"Deepways edit copy only"
	)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { w.Terrain }
	params.IgnoreWater = true
	local function at(x, z)
		local hit = w:Raycast(v(x, 540, z), v(0, -640, 0), params)
		assert(hit, "missing terrain for Earthsong at " .. x .. "," .. z)
		return hit.Position
	end
	local volcano, spring = at(-544, -730), at(-433, -626)
	assert(math.abs(volcano.Y - 190) < 8 and math.abs(spring.Y - 106) < 14, "Cinderlands registration changed")
	parent:SetAttribute("Caldera", volcano)
	parent:SetAttribute("Spring", spring)
	-- Five snow tracks sampled every ~4 studs. Freeze the strokes in edit mode
	-- so streaming, a passing dragon or a late rider cannot change their course.
	local minDrop, high, low = 999, -999, 999
	for lane = -2, 2 do
		local f = Instance.new("Folder")
		f.Name = "Cornice" .. (lane + 3)
		local floor = -999
		for j = 24, 0, -1 do
			local t = j / 24
			local p = at(601 - 97 * t, -553 - 13 * t + 3 * math.sin(t * 5) + lane * (3.7 + 4.4 * t))
			floor = math.max(floor, p.Y)
			f:SetAttribute("K" .. j, v(p.X, floor, p.Z))
		end
		local top, toe = f:GetAttribute("K0").Y, f:GetAttribute("K24").Y
		high, low = math.max(top, high), math.min(toe, low)
		minDrop = math.min(minDrop, top - toe)
		f.Parent = parent
	end
	assert(minDrop > 75, "Snowvale east slope changed")
	-- Thermal spring in the low saddle below the glowing southeast seam.
	-- The shallow enamel rim intentionally stays at stepping height.
	local bowl = Instance.new("Model")
	bowl.Name = "Cinderwash • chalk pool"
	bowl.Parent = parent
	local function piece(name, frame, size, hue, material, shape)
		local part = Instance.new("Part")
		part.Name, part.Size, part.CFrame = name, size, frame
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		part.Material, part.Color = material, rgb(hue)
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
		if shape then
			part.Shape = shape
		end
		part.CastShadow = false
		part.Parent = bowl
		return part
	end
	local axis = rot(0, 0, math.pi / 2)
	for i, s in
		{
			{ 13.8, -1.51, 3.42, "876D51" },
			{ 11.6, -0.36, 1.32, "CEA666" },
			{ 9.0, 0.08, 0.55, "327A79" },
			{ 5.9, 0.30, 0.088, "397E8A" },
			{ 2.2, 0.37, 0.08, "195359" },
		}
	do
		local cap = piece(
			"Mineral terrace " .. i,
			cf(spring + v(0, s[2], 0)) * axis,
			v(s[3], s[1], s[1]),
			s[4],
			i < 3 and Enum.Material.Sandstone or Enum.Material.SmoothPlastic,
			Enum.PartType.Cylinder
		)
		if i >= 3 then
			cap.Reflectance = 0.075
		end
	end
	for i = 0, 13 do
		local a = math.pi * i / 7
		local r = 5.85 + 0.67 * math.sin(i * 2)
		local x, z = spring.X + r * math.sin(a), spring.Z + r * math.cos(a)
		local y = at(x, z).Y
		local h = math.max(spring.Y + 0.31, y) + 0.38 + 0.37 * math.sin(3.2 * i + 0.33)
		local depth = h - math.min(y, spring.Y) + 2.4
		piece(
			"Scalloped travertine",
			cf(x, h - depth * 0.5, z) * rot(0.15, a, 0.08 * math.cos(i)),
			v(2.45 + (i % 3) * 0.67, depth, 1.76 + (i % 4) * 0.42),
			({ "C79E6A", "845C47", "B08659", "A68062" })[i % 4 + 1],
			Enum.Material.Sandstone
		)
	end
	parent:SetAttribute("CorniceFall", minDrop)
	return { spring = { spring.X, spring.Y, spring.Z }, ventY = volcano.Y, paths = 5, maxSnowY = high, minSnowY = low, minDrop = minDrop }
end
