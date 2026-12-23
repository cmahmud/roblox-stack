-- Original Highwild trail stones. Names mark destinations, not puzzle instructions.
return function(parent)
	local V, F, H = Vector3.new, CFrame.new, Color3.fromHex
	local rs = game:GetService("RunService")
	assert(not rs:IsRunning() and game.PlaceId == 0 and workspace:GetAttribute("CCWorldHighwild") == 9)
	local M = Enum.Material
	local t = workspace.Terrain
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { t }
	params.IgnoreWater = true
	local marks = {
		{ -209, 219, 24, -248, 219, "HIGHWILD", "OLD WEST ROAD", "AF985D" },
		{ -440, 154, 79, -488, 94, "COALHEART", "WESTERN ASCENT", "C6724A" },
		{ -461, -234, 159, -442, -300, "CINDERLANDS", "LOWER RAVINE", "BD7947" },
		{ -185, -537, 163, -203, -596, "OLD KEEP", "THROUGH THE PINIONS", "B5965C" },
		{ -55, -514, 176, 18, -511, "MELTWATER", "TIMBER CROSSING", "5DADB0" },
		{ -85, -610, 184, -113, -627, "OLD KEEP", "UPPER PASS", "BB9D64" },
		{ 42, -612, 144, 106, -612, "BELLWETHER", "SNOW VALLEY", "B7D7D3" },
		{ 334, -532, 188, 371, -520, "STAG LODGE", "SHELTER AHEAD", "B3C8BC" },
		{ 407, -280, 236, 436, -341, "SNOWVALE", "HIGH PATH", "B5D7D6" },
		{ -639, -425, 112, -686, -474, "RED CRAGS", "VENT WATCH", "D18B52" },
	}
	local report = {}
	local function add(n, cf, size, col, mat)
		local p = Instance.new("Part")
		p.Name = n
		p.CFrame = cf
		p.Size = size
		p.Color = H(col)
		p.Material = mat
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.Parent = parent
		return p
	end
	for i, m in marks do
		local px, pz, expected, tx, tz, n, sub, tint = table.unpack(m)
		local d = V(tx - px, 0, tz - pz)
		local side = V(d.Z, 0, -d.X).Unit
		local a
		for _, sg in { 1, -1 } do
			local x, z = px + side.X * sg * 9.8, pz + side.Z * sg * 9.8
			local h = workspace:Raycast(V(x, 465, z), V(0, -575, 0), params)
			if h and math.abs(h.Position.Y - expected) < 9.5 and h.Normal.Y > 0.56 then
				a = h.Position
				break
			end
		end
		if a then
			local basis = CFrame.lookAt(a, a - d.Unit)
			add("Buried dressed footing", basis * F(0, 0.32, 0), V(5.1, 1.1, 3.02), "555255", M.Slate)
			local mon = add("Waystone • " .. n, basis * F(0, 2.25, 0), V(4.16, 3.52, 1.21), "6F6564", M.Cobblestone)
			add(
				"Off-set lintel",
				basis * F(0.11, 4.11, 0) * CFrame.Angles(0, 0.035, 0),
				V(4.6, 0.48, 1.73),
				"585052",
				M.Slate
			)
			add("Mineral inlay", basis * F(0, 3.45, -0.66), V(2.95, 0.075, 0.11), tint, M.Metal)
			local plate = add("Carved map face", basis * F(0, 2.47, -0.65), V(3.79, 1.61, 0.11), "3C3937", M.Slate)
			local surface = Instance.new("SurfaceGui", plate)
			surface.Face = Enum.NormalId.Front
			surface.CanvasSize = Vector2.new(408, 174)
			local l = Instance.new("TextLabel", surface)
			l.BackgroundTransparency = 1
			l.Position = UDim2.fromScale(0.03, 0.03)
			l.Size = UDim2.fromScale(0.94, 0.61)
			l.Text = n
			l.Font = Enum.Font.GothamBold
			l.TextScaled = true
			l.TextColor3 = H("EFDFBD")
			local b = Instance.new("TextLabel", surface)
			b.BackgroundTransparency = 1
			b.Position = UDim2.fromScale(0.07, 0.58)
			b.Size = UDim2.fromScale(0.86, 0.30)
			b.Text = sub
			b.Font = Enum.Font.GothamMedium
			b.TextScaled = true
			b.TextColor3 = H(tint)
			report[i] = n .. " @ " .. tostring(a)
		else
			report[i] = "Skipped unsupported/steep shoulder: " .. n
		end
	end
	return report
end
