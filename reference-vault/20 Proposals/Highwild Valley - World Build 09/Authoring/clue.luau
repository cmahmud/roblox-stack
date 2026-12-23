-- Rainbell / the buried orchard. Run only in the local Build 09 copy, OUTSIDE Play.
-- Existing server pads, masonry, lights and gate remain in place. No new collision or assets.
assert(game.PlaceId == 0 and game.GameId == 0 and not game:GetService("RunService"):IsRunning())
assert(workspace:GetAttribute("CCWorldHighwild") == 9 and workspace:GetAttribute("CCWorldDeepwild") == 8)
local shrine = workspace["CC08 Deepwild"].temple.Rainbell
local garden, pads = shrine["Night garden"], shrine.Pads
assert(shrine:GetAttribute("Open") == false and #pads:GetChildren() == 8)
assert(shrine.Gate.Left.CanCollide and shrine.Gate.Right.CanCollide and shrine.Air.Sun.PointLight)
local lintel, verse = garden["Carved clue"], garden.Whisper
local names = { "Rain", "Root", "Bloom", "Heartstone" }
local V, F, A, H, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex, Enum.Material
for i, name in names do
	local p = pads[name]
	assert(p.CanCollide and p.Seal.Paint.Legend and p.Heart and p.Enamel)
	if i <= 3 then
		assert(math.abs(garden["Chime" .. i].Position.X - (105.3 - 3.15 * i)) < 0.03)
	end
end
assert(lintel.Paint.Legend and verse.Paint.Legend)
local prior = shrine:FindFirstChild("Orchard relief")
assert(not prior or prior:GetAttribute("Edition") == 9, "foreign model")
local relief = Instance.new("Folder")
relief.Name = "Orchard relief"
relief:SetAttribute("Edition", 9)
local function group(name)
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = relief
	return folder
end
local count = 0
local function shape(parent, name, cf, size, hex, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery, p.CanTouch, p.CastShadow = false, false, false
	p.Size, p.CFrame = size, cf
	p.Color, p.Material = H(hex), material
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = parent
	count += 1
	return p
end
-- Each stroke is described on the same local writing plane: +x right, +y up, +z out.
-- The same bronze dies impress the flagstones and their three matching bell sockets.
local function stamp(parent, name, frame, scale, ink)
	local serial = 0
	local function stroke(x, y, x2, y2, width)
		serial += 1
		local dx, dy = x2 - x, y2 - y
		local cf = frame
			* F(scale * (x + x2) / 2, scale * (y + y2) / 2, 0.029 + serial * 0.003)
			* A(0, 0, math.atan2(dy, dx))
		return shape(
			parent,
			"Cut" .. serial,
			cf,
			V(scale * (math.sqrt(dx * dx + dy * dy) + 0.055), scale * width, 0.072),
			ink,
			M.Neon
		)
	end
	if name == "Rain" then
		stroke(-0.79, 0.13, 0.79, 0.13, 0.18)
		stroke(-0.61, 0.13, -0.28, 0.56, 0.19)
		stroke(-0.33, 0.56, 0.12, 0.56, 0.19)
		stroke(0.09, 0.56, 0.44, 0.13, 0.19)
		for i = -1, 1 do
			stroke(i * 0.44, -0.1, i * 0.44 - 0.17, -0.51 - (i == 0 and 0.19 or 0), 0.15)
		end
	elseif name == "Root" then
		stroke(0, 0.78, 0, -0.76, 0.18)
		for _, s in { -1, 1 } do
			stroke(0, 0.04, s * 0.47, -0.25, 0.15)
			stroke(s * 0.46, -0.22, s * 0.67, -0.61, 0.14)
			stroke(0, -0.29, s * 0.28, -0.68, 0.13)
			stroke(0, 0.36, s * 0.4, 0.56, 0.17)
		end
	elseif name == "Bloom" then
		for i = 0, 5 do
			local a = i * math.pi / 3
			local x, y = math.sin(a), math.cos(a)
			stroke(0.33 * x, 0.33 * y, 0.74 * x, 0.74 * y, 0.24)
		end
		stroke(-0.125, 0, 0.125, 0, 0.3)
	else
		for i = 0, 7 do
			local a = i * math.pi / 4
			local x, y = math.sin(a), math.cos(a)
			stroke(0.49 * x, 0.49 * y, (i % 2 == 0 and 0.91 or 0.73) * x, (i % 2 == 0 and 0.91 or 0.73) * y, 0.12)
		end
		local hub = shape(
			parent,
			"Sun die",
			frame * F(0, 0, 0.06) * A(0, 0, math.pi / 4),
			V(0.51 * scale, 0.51 * scale, 0.11),
			ink,
			M.Neon
		)
		hub:SetAttribute("Origin", hub.CFrame)
	end
end
for i, name in names do
	local p = pads[name]
	local top = CFrame.fromMatrix(p.Heart.Position + V(0, p.Heart.Size.Y / 2, 0), V(-1, 0, 0), V(0, 0, 1))
	stamp(group(name), name, top, i == 4 and 1.72 or 2.06, i == 4 and "D9A14D" or "D2BA8A")
	if i < 4 then
		local b = garden["Chime" .. i]
		local face = CFrame.fromMatrix(b.Position - V(0, 0, b.Size.Z / 2), V(-1, 0, 0), V(0, 1, 0))
		stamp(group("Die" .. i), name, face, 0.69, "CFAF78")
		-- Three brass tongues withdraw into the hollow of the copper crown. The actual
		-- threshold remains server-owned, so a local turn cannot grant passage.
		local rod =
			shape(relief, "Tongue" .. i, F(b.Position.X, 28.255, 327.885), V(0.42, 1.84, 0.42), "B78245", M.Metal)
		rod:SetAttribute("Origin", rod.CFrame)
		shape(relief, "Socket", F(b.Position.X, 29.235, 327.76), V(0.86, 0.43, 0.81), "6D4840", M.Metal)
	end
end
-- Four inlaid capillaries. Their direction points from the heart to the corners.
local channels = group("Runnels")
local start = pads.Heartstone.Position
for i = 1, 4 do
	local dest = pads["Wisp" .. i].Position
	local length = (dest - start).Magnitude
	local dir = (dest - start).Unit
	local r0 = (pads.Heartstone.Size.X / 2 - 0.12) / math.max(math.abs(dir.X), math.abs(dir.Z))
	local r1 = length - (pads["Wisp" .. i].Size.X / 2 - 0.12) / math.max(math.abs(dir.X), math.abs(dir.Z))
	local mid = start + dir * (r0 + r1) * 0.5 - V(0, 0.108, 0)
	local cf = CFrame.lookAt(mid, mid + dir)
	shape(channels, "Cut", cf, V(0.36, 0.052, r1 - r0), "533D3C", M.Slate)
	shape(channels, "Flow" .. i, cf * F(0, 0.025, 0), V(0.15, 0.041, r1 - r0), "BA854B", M.Metal)
end
-- The guardian herons on the approach reappear in paired recesses for a visitor who
-- completes a chase. Each weathered shutter travels sideways under a fixed masonry rib.
for _, s in { -1, 1 } do
	local x, y = 99 + s * 6.22, 28.92
	shape(relief, "Mural", F(x, y, 350.78), V(3.23, 3.91, 0.18), "254A4C", M.Slate)
	local leaf = shape(relief, "Leaf" .. s, F(x, y, 350.435), V(3.36, 4.05, 0.19), "936952", M.Brick)
	leaf:SetAttribute("Origin", leaf.CFrame)
	local function gild(n, u, v, w, h, r, c, z)
		shape(relief, n, F(x + s * u, y + v, z) * A(0, 0, s * r), V(w, h, 0.08), c, M.Metal)
	end
	gild("Reed", 0.24, -1.11, 0.135, 1.33, 0.035, "E9B057", 350.64)
	gild("Wing", 0.4, -0.41, 1.66, 0.72, -0.36, "E4A44C", 350.618)
	gild("Pinion", 0.52, -0.23, 1.28, 0.23, -0.44, "FFE6A9", 350.582)
	gild("Neck", -0.29, 0.37, 0.28, 1.55, 0.097, "EAC988", 350.63)
	gild("Crown", -0.43, 1.11, 0.6, 0.46, 0.04, "F7D996", 350.608)
	gild("Beak", -0.99, 1.01, 0.76, 0.18, 0.09, "E6A755", 350.57)
	gild("Eye", -0.52, 1.15, 0.11, 0.11, 0, "40302C", 350.56)
end
-- Swap only our relief; retain the original SurfaceGui instances and existing pad identity.
-- A load-bearing greenstone lintel bridges the doorposts, with dovetailed sandstone
-- ends and deep bronze keys. In the chamber the inscription belongs to the entire
-- horizontal course of marble between the two existing purple piers.
for _, s in { -1, 1 } do
	shape(
		relief,
		"Dovetail",
		F(99 + s * 6.89, 31.21, 327.22) * A(0, 0, -s * 0.13),
		V(1.22, 3.06, 1.29),
		"CB9464",
		M.Sandstone
	)
	shape(
		relief,
		"Tenon",
		F(99 + s * 6.89, 31.21, 326.54) * A(0, 0, math.pi / 4),
		V(0.61, 0.61, 0.21),
		"E6AB5A",
		M.Metal
	)
	shape(relief, "Belt course", F(99 + s * 8.5, 25.04, 350.52), V(4.19, 2.29, 0.67), "33453D", M.Slate)
	shape(
		relief,
		"Star",
		F(99 + s * 8.36, 25.04, 350.17) * A(0, 0, math.pi / 4),
		V(0.91, 0.91, 0.23),
		"CA9755",
		M.Metal
	)
end
local function carve(p, text, span)
	p.Material, p.Color = M.Slate, H("34433F")
	p.Size = V(span, p.Size.Y, p.Size.Z)
	local sign, t = p.Paint, p.Paint.Legend
	sign.PixelsPerStud, sign.MaxDistance, sign.LightInfluence, sign.Brightness = 64, 60, 0.26, 1
	t.Text, t.Font, t.TextColor3 = text, Enum.Font.Garamond, H("FBE2AA")
	t.Size = UDim2.fromScale(0.88, 0.9)
	t.TextStrokeTransparency = 0.84
	t.TextStrokeColor3 = H("171E29")
end
carve(lintel, "Clouds weep. Buried hands drink.\nA flower wakes beneath your feet.", 13.28)
carve(verse, "One foot on the sun wakes\nfour fleeting stars.", 12.8)
for _, name in names do
	local seal = pads[name].Seal
	seal.Paint.Legend.Text = ""
	seal.Paint.Enabled = false
	seal.Transparency = 1
end
if prior then
	prior:Destroy()
end
relief.Parent = shrine
return {
	carvings = count,
	steps = #pads:GetChildren(),
	riddle = lintel.Paint.Legend.Text,
	verse = verse.Paint.Legend.Text,
}
