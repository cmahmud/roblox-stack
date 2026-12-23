-- Deepways 10 / Undercroft Railway. Edit-only. One physical express,
-- ordinary steps, real walk-on seats, continuous parallel haul road.
-- Transit08 remains the sole controller; the sculpture has no runtime script.
return function(parent)
	local W, V, F, R, M, H = workspace, Vector3.new, CFrame.new, CFrame.Angles, Enum.Material, Color3.fromHex
	assert(
		W:GetAttribute("CCWorldDeepways") == 10
			and game.PlaceId == 0
			and game.GameId == 0
			and not game:GetService("RunService"):IsRunning()
	)
	local stock = W["CC08 Deepwild"].transit.Mine.Vehicle
	assert(stock.PrimaryPart == stock.Deck and stock.Deck.Anchored and stock.SeatR:IsA("Seat"))
	local iron, brass, timber, oak, bronze, amber, lead, slate, jade =
		"273849", "DEAC52", "493437", "995535", "AB673E", "FFCB72", "485867", "504E62", "19675F"
	local count = 0
	local function group(owner, n)
		local o = Instance.new("Model")
		o.Name = n
		o.Parent = owner
		return o
	end
	local function part(owner, n, f, size, shade, mat, solid)
		local p = Instance.new("Part")
		p.Name = n
		p.Anchored = true
		p.Size = size
		p.CFrame = f
		p.CanCollide = solid == true
		p.CanQuery = solid == true
		p.CanTouch = false
		p.Color = H(shade)
		p.Material = mat or M.Wood
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CastShadow = mat ~= M.Neon and size.Magnitude >= 2.5
		p.Parent = owner
		count += 1
		return p
	end
	local function beam(owner, n, a, b, width, height, shade, mat, solid)
		local d = b - a
		local up = math.abs(d.Unit.Y) > 0.985 and V(0, 0, 1) or V(0, 1, 0)
		return part(
			owner,
			n,
			CFrame.lookAt((a + b) / 2, b, up),
			V(width, height, d.Magnitude + 0.06),
			shade,
			mat,
			solid
		)
	end
	local function bulb(p, col, range, power)
		local light = Instance.new("PointLight")
		light.Color = H(col)
		light.Range = range
		light.Brightness = power
		light.Shadows = false
		light.Parent = p
	end
	local function disk(o, n, f, diameter, depth, col, material)
		local p = part(o, n, f * R(0, math.pi / 2, 0), V(depth, diameter, diameter), col, material or M.Metal)
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	local function nameplate(o, n, frame, length, color, caption)
		local board = part(o, n, frame, V(length, 2.2, 0.78), color, M.SmoothPlastic)
		for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
			local sg = Instance.new("SurfaceGui")
			sg.Face = face
			sg.CanvasSize = Vector2.new(math.floor(44 * length), 97)
			sg.LightInfluence = 0.18
			sg.MaxDistance = 105
			sg.Name = "Vitreous enamel"
			local label = Instance.new("TextLabel")
			label.Size = UDim2.fromScale(0.94, 0.82)
			label.Position = UDim2.fromScale(0.03, 0.09)
			label.BackgroundTransparency = 1
			label.Font = Enum.Font.SourceSansBold
			label.TextColor3 = H("FFE9BA")
			label.TextScaled = true
			label.Text = caption
			label.Parent = sg
			sg.Parent = board
		end
		for _, s in { -1, 1 } do
			part(o, "Fillet", frame * F(0, s * 1.09, 0), V(length + 0.17, 0.15, 0.84), brass, M.Metal)
		end
	end
	local ground = RaycastParams.new()
	ground.FilterType = Enum.RaycastFilterType.Include
	ground.FilterDescendantsInstances = { W.Terrain }
	ground.IgnoreWater = false
	local function floorAt(x, z)
		local hit = W:Raycast(V(x, 17, z), V(0, -22, 0), ground)
		assert(
			hit and hit.Material ~= M.Water and math.abs(hit.Position.Y - 8) < 4.1,
			"Deepways rail bed is not carved: " .. x .. "," .. z
		)
		return hit.Position.Y
	end
	local x0, x1, z = -300, 120, -612
	local hi, lo = -math.huge, math.huge
	for x = x0 - 8, x1 + 8, 4 do
		for _, offset in { -4.5, 0, 4.5, 10, 13 } do
			local y = floorAt(x, z + offset)
			hi, lo = math.max(hi, y), math.min(lo, y)
		end
	end
	local y = math.ceil((hi + 4) * 10) / 10
	local long = x1 - x0
	local center = (x1 + x0) / 2
	local east, west = F(x1, y, z), F(x0, y, z)
	local m = group(parent, "Undercroft")
	m:SetAttribute("From", west)
	m:SetAttribute("To", east)
	m:SetAttribute("Line", m.Name)
	m:SetAttribute("Dwell", 11.5)
	m:SetAttribute("Travel", 28.5)
	m:SetAttribute("Phase", "A")
	m:SetAttribute("DeckHeight", y)
	-- Keep the same proven deck, guard, native two-seat and threshold dimensions.
	local car = stock:Clone()
	car:PivotTo(west * F(0, -0.46, 0))
	car.Parent = m
	for _, p in car:GetChildren() do
		if p:IsA("BasePart") then
			count += 1
			if table.find({ "Gunwale", "Return", "Sash", "Fore rail" }, p.Name) then
				p.Color = H(jade)
			end
			if p.Name == "Ore lamp" then
				bulb(p, "FFCB82", 18, 1.25)
			end
			if p:IsA("Seat") then
				p.Color = H("B44435")
			end
		end
	end
	for _, s in { -1, 1 } do
		part(car, "Copper valance", west * F(s * 5.98, 0.25, 0), V(0.16, 0.38, 9.55), bronze, M.Metal)
		part(car, "Bell skirt", west * F(s * 3.87, -1, 0), V(0.73, 0.95, 7.48), iron, M.Metal)
		for _, d in { -1, 1 } do
			part(car, "Rail lamp shoe", west * F(6.05 * s, 1.4 + 0.73 * d, 0), V(0.53, 0.23, 1.43), brass, M.Metal)
		end
	end
	-- Permanent railhead and ballast. No non-solid floor disguised as a road.
	local track = group(m, "Deep seam track")
	local foot = group(m, "Bore Walk")
	local gravelTop = y - 3.21
	local lower = lo - 1.4
	part(
		track,
		"Ballast",
		F(center, (gravelTop + lower) / 2, z),
		V(long + 18.6, gravelTop - lower, 10.65),
		slate,
		M.Pebble,
		true
	)
	for _, s in { -1, 1 } do
		part(track, "Rolled rail", F(center, y - 2.529, z + s * 3.68), V(long + 17, 0.50, 0.65), lead, M.Metal, true)
		part(track, "Tempered edge", F(center, y - 2.288, z + s * 3.68), V(long + 17, 0.043, 0.43), "988F87", M.Metal)
	end
	for i = 0, 94 do
		local x = x0 - 6 + (long + 12) * i / 94
		part(
			track,
			"Creosote tie",
			F(x, y - 3.04, z),
			V(1.42, 0.55, 9.81),
			i % 3 == 0 and "745041" or timber,
			M.Wood,
			true
		)
	end
	local floorWalk = F(center, y, z + 11.25)
	part(foot, "Inspection walk", floorWalk * F(0, -0.45, 0), V(long - 17.92, 0.90, 6.52), "945C43", M.WoodPlanks, true)
	for _, s in { -1, 1 } do
		local rail = floorWalk * F(0, 0, s * 3.02)
		part(foot, "Channel", rail * F(0, -0.82, 0), V(long - 17.92, 1.38, 0.49), iron, M.Metal)
		part(foot, "Guard", rail * F(0, 2.69, 0), V(long - 17.92, 0.38, 0.37), bronze, M.Metal, true)
		part(foot, "Wire", rail * F(0, 1.32, 0), V(long - 17.92, 0.14, 0.17), lead, M.Metal, true)
	end
	local arches = group(m, "Crosscut ribs")
	for i = 0, 28 do
		local x = x0 + 11 + (long - 22) * i / 28
		local f = F(x, y, z)
		local warm = i < 13
		for _, s in { -1, 1 } do
			local dz = 11.25 + s * 3.02
			local bottom = floorAt(x, z + dz) - 0.8
			part(
				foot,
				"Stanchion",
				F(x, (bottom + y + 2.86) / 2, z + dz),
				V(0.52, y + 2.86 - bottom, 0.52),
				timber,
				M.Wood,
				true
			)
		end
		if i % 2 == 1 then
			for _, s in { -1, 1 } do
				local dz = s * 7.02
				local bottom = floorAt(x, z + dz) - 0.94
				part(
					arches,
					"Hewn upright",
					F(x, (bottom + y + 10.46) / 2, z + dz),
					V(1.12, y + 10.46 - bottom, 1.06),
					timber,
					M.Wood,
					true
				)
				part(arches, "Iron clamp", f * F(0, 5.89, dz), V(1.28, 0.65, 1.23), iron, M.Metal)
				beam(arches, "Angle brace", f * V(0, 7.02, dz), f * V(0, 10.44, s * 3.65), 0.74, 0.88, oak, M.Wood)
			end
			part(arches, "Roof bar", f * F(0, 10.48, 0), V(1.34, 1.03, 15.62), oak, M.Wood)
			part(arches, "Spreader", f * F(0, 11.18, 0), V(2, 0.43, 17.61), lead, M.Metal)
			local col = warm and "FFBA64" or "7CFFE0"
			local lens = part(arches, "Crosscut oil lamp", f * F(0, 9.68, 0), V(1.05, 0.86, 2.37), col, M.Neon)
			bulb(lens, warm and "FFBD78" or "7AF6EA", 21, 1.36)
			part(arches, "Lamp shield", f * F(0, 9.17, 0), V(1.23, 0.17, 2.52), brass, M.Metal)
		elseif i > 0 and i < 28 then
			-- Garnet seams graduate into bright star-spar toward Hearthbelow.
			local seam = warm and "CC6447" or "387893"
			local lit = warm and "FFB254" or "7BECDD"
			local stone = part(
				arches,
				"Slate shelf",
				f * F(0, -3.9, -12.2) * R(0.09, -0.37, 0.1),
				V(9.9, 5.7, 6.22),
				slate,
				M.Slate
			)
			for j = -1, 1 do
				local shard = f
					* F(j * 1.76, 1.30 + math.cos(i + j) * 0.65, -11.53 - j * 0.46)
					* R(0.23, j * 0.45, -j * 0.24)
				local h = j == 0 and 10.11 or 7.3
				part(arches, "Crystal", shard, V(1.94, h, 1.49), seam, M.Glass)
				part(arches, "Spark", shard * F(0, h * 0.4, 0), V(1.47, h * 0.31, 1.33), lit, M.Neon)
			end
			if i % 6 == 0 then
				bulb(stone, lit, 18, 1.17)
			end
		end
	end
	local stations = {}
	local function terminal(key, f, dir, title, destination, color)
		local s = group(m, key)
		local x = f.X
		local base = floorAt(x, z + 19.85) + 0.085
		stations[key] = { from = title, to = destination, x = x, feet = base }
		s:SetAttribute("Toe", V(x, base, z + 19.85))
		s:SetAttribute("Station", title)
		local room = group(s, "Headwall")
		-- Gates and signals must stay direct station children for the shared controller.
		part(s, "Landing", f * F(0, -0.66, 9.65), V(18, 1.32, 9.05), oak, M.WoodPlanks, true)
		part(s, "Apron", f * F(0, -3.39, 9.79), V(17.76, 4.19, 8.67), slate, M.Cobblestone, true)
		part(s, "Threshold", f * F(0, 0.016, 5.6), V(7, 0.05, 0.73), brass, M.Metal)
		local gate = part(s, "Rail gate", f * F(0, 1.49, 5.55), V(7.55, 2.97, 0.34), iron, M.DiamondPlate, true)
		if key == "A" then
			gate.CanCollide = false
			gate.CanQuery = false
			gate.Transparency = 1
		end
		for _, sign in { -1, 1 } do
			part(s, "Signal", f * F(5.63 * sign, 5.62, 6), V(1.3, 1.34, 1.23), "FE9D38", M.Neon)
			part(s, "Curb", f * F(6.36 * sign, 1.42, 5.55), V(5.26, 2.86, 0.46), color, M.Wood, true)
			for _, dz in { 6, 13.78 } do
				local px = sign * 6.44
				part(room, "Column", f * F(px, 4.98, dz), V(0.79, 10.52, 0.85), timber, M.Wood, true)
				part(room, "Cast foot", f * F(px, 0.42, dz), V(1.1, 1.1, 1.12), lead, M.Metal)
				part(room, "Capital", f * F(px, 9.76, dz), V(1.3, 0.96, 1.26), oak, M.Wood)
				beam(room, "Spandrel", f * V(px, 7.19, dz), f * V(sign * 3.77, 10.1, dz), 0.63, 0.58, bronze, M.Wood)
			end
			part(
				room,
				"Glazing",
				f * F(3.46 * sign, 10.51, 9.96) * R(0, 0, -sign * 0.16),
				V(7.14, 0.41, 9.82),
				color,
				M.Metal
			)
			part(room, "Fascia", f * F(6.87 * sign, 9.89, 9.96), V(0.53, 0.64, 9.89), brass, M.Metal)
			part(room, "Buffer pier", f * F(dir * 8.06, -1.44, sign * 3.68), V(1.21, 3.5, 1.2), iron, M.Metal, true)
			disk(room, "Buffer", f * F(dir * 7.45, -0.18, sign * 3.68) * R(0, math.pi / 2, 0), 1.48, 0.49, bronze)
		end
		part(room, "Stop beam", f * F(dir * 8.04, -0.61, 0), V(1.24, 1.14, 9.23), color, M.Wood, true)
		part(room, "Crown", f * F(0, 11.08, 9.96), V(0.62, 0.39, 10.42), brass, M.Metal)
		for _, d in { 6, 13.78 } do
			part(room, "Tie", f * F(0, 9.7, d), V(13.19, 0.76, 0.88), timber, M.Wood)
		end
		local lamp = part(room, "Pendant", f * F(0, 9.55, 9.65), V(1.64, 1.14, 1.7), "FFF1B0", M.Neon)
		bulb(lamp, "FFD496", 19, 1.67)
		nameplate(room, "Each way", f * F(0, 8.21, 6), 11.46, color, "TO  " .. destination)
		nameplate(room, "Halt", f * F(0, 8.21, 13.8), 11.46, color, title)
		part(s, "Halt rail", f * F(dir * 8.72, 1.51, 9.61), V(0.49, 3.02, 8.6), color, M.Wood, true)
		-- A broad shallow incline climbs from the undisturbed rock to the platform.
		local toe = V(x, base, z + 19.85)
		local top = f * V(0, 0, 14.08)
		local face = CFrame.lookAt((toe + top) / 2, top)
		local len = (toe - top).Magnitude
		part(room, "Boarding ramp", face * F(0, -0.45, 0), V(8.67, 0.9, len + 0.33), "856258", M.WoodPlanks, true)
		for _, sg in { -1, 1 } do
			local lat = V(sg * 4.17, 0, 0)
			local lift = V(0, 2.65, 0)
			beam(room, "Banister", toe + lat + lift, top + lat + lift, 0.36, 0.39, bronze, M.Wood, true)
			for _, step in { 0, 0.5, 1 } do
				local p = toe:Lerp(top, step) + lat
				part(room, "Riser", F(p + V(0, 0.94, 0)), V(0.49, 3.73, 0.56), timber, M.Wood, true)
			end
			part(room, "Grille", f * F(sg * 6.49, 1.35, 13.97), V(4.53, 2.69, 0.42), color, M.Wood, true)
		end
	end
	terminal("A", west, -1, "COALCUT JUNCTION", "HEARTHBELOW", "873F2D")
	terminal("B", east, 1, "HEARTHBELOW", "COALCUT JUNCTION", jade)
	game:GetService("CollectionService"):AddTag(m, "CC08TransitLine")
	assert(count < 730, "Underground railway budget")
	return { lines = 1, parts = count, length = long, level = y, ground = { low = lo, high = hi }, stations = stations }
end
