-- Broken rails, gravel, old snow, fir clusters. Edges only; no colliders or assets.
return function(folder)
	assert(not game:GetService("RunService"):IsRunning() and workspace:GetAttribute("CCWorldHighwild") == 9)
	assert(not folder.Parent and #folder:GetChildren() == 0)
	local root = workspace["CC09 Highwild"].settle
	local V, F, A, H, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex, Enum.Material
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { workspace.Terrain }
	local owner, basis, report = nil, nil, { parts = 0, groundChecks = 0 }
	local function site(name)
		basis = assert(root[name]:GetAttribute("Foundation"), "Install revised settlements first")
		owner = Instance.new("Model")
		owner.Name = name .. " margins"
		owner.Parent = folder
	end
	local function land(x, z)
		local q = basis * V(x, 0, z)
		local hit = workspace:Raycast(q + V(0, 9, 0), V(0, -17, 0), rp)
		assert(hit and hit.Material ~= M.Water, "Missing bed at " .. tostring(q))
		report.groundChecks += 1
		return F(x, hit.Position.Y - q.Y, z)
	end
	local function set(name, cf, w, h, d, color, mat)
		local p = Instance.new("Part")
		p.Name = name
		p.Color = H(color)
		p.Material = mat
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = h > 1.5
		p.Size = V(w, h, d)
		p.CFrame = basis * cf
		p.Parent = owner
		report.parts += 1
	end
	local function fir(x, z, s, b, snow)
		local cf = land(x, z) * A(0, b, 0)
		set("Stem", cf * F(0, 3 * s - 0.44, 0), 0.95 * s, 6 * s + 0.88, 0.92 * s, "56382D", M.Wood)
		for j = 1, 3 do
			local w = 7.35 - j * 1.38
			local h = 3.24 - (j - 1) * 0.29
			local y = 3.10 + j * 2.30
			local axis = cf * F(0, y * s, 0) * A(0, j * 0.41, 0)
			set("Branch skirt", axis, w * s, h * s, w * s, ({ "164343", "236052", "39765D" })[j], M.Grass)
			if snow then
				set("Old snow", axis * F(0, h * 0.5 * s, 0), (w + 0.1) * s, 0.42 * s, (w + 0.1) * s, "D9EBED", M.Snow)
			end
		end
		set(
			"Growth tip",
			cf * F(0, 11.69 * s, 0),
			1.54 * s,
			1.81 * s,
			1.56 * s,
			snow and "ECF4EA" or "749349",
			snow and M.Snow or M.Grass
		)
	end
	local function rail(x, z, b, snow)
		local cf = land(x, z) * A(0, b, 0)
		for _, s in { -1, 1 } do
			set("Paling", cf * F(4.32 * s, 1.52, 0), 0.71, 4.57, 0.72, "55332A", M.Wood)
		end
		for _, h in { 1.34, 2.91 } do
			set(
				"Split rail",
				cf * F(0, h, -0.29) * A(0, 0, h == 1.34 and 0.04 or -0.04),
				9.61,
				0.5,
				0.51,
				"895332",
				M.Wood
			)
		end
		if snow then
			set("Drift", cf * F(0, 3.27, -0.29) * A(0, 0, -0.04), 9.66, 0.31, 0.63, "E3ECF0", M.Snow)
		end
	end
	local function gravel(x, z, s, b, kind)
		local cf = land(x, z) * A(0, b, 0)
		for i = 1, 3 do
			local h = ({ 0.65, 1.52, 0.89 })[i] * s
			local pos = cf
				* F((i - 2) * 2.27 * s, h * 0.32, (i == 2 and -0.45 or 0.36) * s)
				* A(0.17, 0.28 * i, 0.08 * (i - 2))
			set("Talus", pos, (2.74 + i * 0.12) * s, h, 2.16 * s, i == 2 and "5D5360" or "877A70", M.Slate)
			if i == 2 then
				set(
					"Cap",
					pos * F(0, h * 0.5, 0),
					3.03 * s,
					0.38 * s,
					2.21 * s,
					kind == "snow" and "D7E4EB" or "667D33",
					kind == "snow" and M.Snow or M.Grass
				)
			end
		end
	end
	local function broom(x, z, s, b, color)
		local cf = land(x, z) * A(0, b, 0)
		for i = 1, 3 do
			local a = (2 - i) * 0.58
			set(
				"Broom",
				cf * A(0, 0, a) * F(0, 0.65 * s, 0),
				0.72 * s,
				1.78 * s,
				0.73 * s,
				i == 2 and "496536" or "748B42",
				M.Grass
			)
		end
		set("Blossoms", cf * F(0, 1.56 * s, 0), 1.04 * s, 0.62 * s, 0.83 * s, color, M.Grass)
	end
	site("Hushpine Lodge")
	fir(24, -12, 1.47, 0.19, true)
	fir(27, -5, 0.76, 0.81, true)
	fir(-24, -20, 1.09, 0.38, true)
	rail(17.41, 25.26, 0.23, true)
	rail(-18.63, 26.44, -0.19, true)
	gravel(20.8, 8.92, 1.01, 0.93, "snow")
	gravel(-13.88, 22.45, 0.81, -0.25, "snow")
	gravel(-22.54, 8.71, 0.97, -0.32, "snow")
	broom(9.54, 19.92, 0.78, 0.31, "BB4939")
	site("Lastmill")
	fir(-23, -19, 1.62, 0.74, true)
	fir(-31, -14, 0.84, -0.38, true)
	gravel(-30.13, 22.27, 0.91, 0.41, "moss")
	gravel(13.11, 26.18, 0.97, -0.32, "moss")
	rail(21.28, 27.44, -0.08, false)
	broom(-9.08, 20.57, 0.69, 0.34, "C89340")
	broom(11.87, 18.55, 0.98, 0.65, "EBC372")
	broom(-13.01, 7.69, 1.23, -0.62, "C24B36")
	site("Crownrest")
	gravel(-22.95, 39.46, 1.22, 0.14, "moss")
	gravel(40.11, 43.69, 1.32, -0.61, "moss")
	gravel(28.52, 41.73, 0.75, 0.17, "moss")
	broom(-11.45, 39.15, 0.89, -1.08, "B54943")
	broom(16.34, 37.84, 1.31, -0.81, "DE9E3A")
	broom(22.45, 40.44, 0.68, 0.34, "CD5931")
	broom(-32.18, 41.06, 1.2, 0.91, "DD8D2D")
	return report
end
