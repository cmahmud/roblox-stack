-- Wildlight 07 • Cowls, coralbells and bracken. Author only; no independent runtime.
return function(parent, groundAt)
	assert(not game:GetService("RunService"):IsRunning(), "Edit mode only")
	assert(not parent:FindFirstChild("Understory"), "Already planted")
	local V, C, A, H, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex, Enum.Material
	local tags = game:GetService("CollectionService")
	local rng = Random.new(721207)
	local stats = {
		parts = 0,
		ferns = 0,
		flowers = 0,
		cowls = 0,
		cups = 0,
		moss = 0,
		vines = 0,
		spores = 0,
		rustles = 0,
		skipped = 0,
	}
	local function model(owner, name)
		local m = Instance.new("Model")
		m.Name = name
		m.Parent = owner
		return m
	end
	local root = model(nil, "Understory")
	local function part(owner, name, frame, size, hex, mat, shape)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if shape then
			p.Shape = shape
		end
		p.Size = size
		p.Material = mat or M.SmoothPlastic
		p.Color = H(hex)
		p.CFrame = frame
		p.Parent = owner
		stats.parts += 1
		return p
	end
	local function sway(p, pivot)
		p:SetAttribute("BoughPivot", pivot)
		tags:AddTag(p, "CC06Rustle")
		stats.rustles += 1
	end
	local function pollen(p)
		p.Transparency = 0.18
		tags:AddTag(p, "CC06Spore")
		stats.spores += 1
	end
	-- Angular, divided fronds. The seven-piece central fan shares one pivot.
	local function fern(owner, where, s, yaw)
		stats.ferns += 1
		local bed = model(owner, "Stair fern")
		local f = C(where) * A(0, yaw, 0)
		local base = f * V(0, -0.22 * s, 0)
		local leaf = C(base) * A(0, yaw, 0) * A(0.82, 0, 0)
		sway(part(bed, "Rachis", leaf * C(0, 1.49 * s, 0), V(0.13, 3.18, 0.14) * s, "93BB59"), base)
		for i = 1, 3 do
			local len = 1.35 - 0.19 * i
			for _, sign in { -1, 1 } do
				local k = leaf * C(0, (0.25 + 0.66 * i) * s, 0) * A(0.06, 0, -sign * 0.99)
				local p = part(
					bed,
					"Pinna",
					k * C(0, len * 0.42 * s, 0),
					V(0.45, len, 0.16) * s,
					({ "397654", "5C9D54", "91BF59" })[i]
				)
				sway(p, base)
			end
		end
		for _, sign in { -1, 1 } do
			local b = C(base) * A(0, yaw + sign * 2.13, 0) * A(1.01, 0, 0)
			part(bed, "Skirt frond", b * C(0, 1.13 * s, 0), V(0.65, 2.53, 0.22) * s, sign == 1 and "305E48" or "509352")
		end
	end
	local colors = { { "F3AC43", "F58146" }, { "C4A0F7", "925BBC" }, { "F56C67", "CE4546" }, { "FFF0B8", "EDBD59" } }
	local function bells(owner, where, s, yaw, kind)
		stats.flowers += 1
		local g = model(owner, "Coralbells")
		local f = C(where) * A(0, yaw, 0) * A(0.09, 0, -0.12)
		local c = colors[kind]
		local function flowerPart(name, cf, size, col)
			sway(part(g, name, cf, size * s, col), where)
		end
		flowerPart("Stem", f * C(0, 0.76 * s, 0), V(0.12, 2.2, 0.12), "4B8544")
		for _, d in { -1, 1 } do
			flowerPart(
				"Lance leaf",
				f * C(0, 0.33 * s, 0) * A(0.28 * d, 0, -d * 0.95) * C(0, 0.42 * s, 0),
				V(0.25, 0.99, 0.33),
				d < 0 and "559445" or "87B64D"
			)
		end
		local top = f * C(0, 1.82 * s, 0)
		flowerPart("Four petals", top, V(1.12, 0.21, 0.49), c[1])
		flowerPart("Cross petals", top * C(0, 0.04 * s, 0), V(0.47, 0.21, 1.12), c[1])
		flowerPart("Honey heart", top * C(0, 0.17 * s, 0), V(0.37, 0.2, 0.36), "FFCC42")
		local side = f * C(0, 0.54 * s, 0) * A(-0.26, 0, 0.99)
		flowerPart("Short stem", side * C(0, 0.52 * s, 0), V(0.10, 1.17, 0.10), "699D43")
		flowerPart("Bud", side * C(0, 1.07 * s, 0) * A(0, 0, -0.72), V(0.41, 0.50, 0.43), c[2])
	end
	local function toad(owner, where, s, yaw, isCup)
		local g = model(owner, isCup and "Saffron cup" or "River cowl")
		local f = C(where) * A(0, yaw, 0)
		local function disk(name, y, w, h, col, tilt)
			return part(
				g,
				name,
				f * C(0, y * s, 0) * A(tilt or 0, 0, math.pi * 0.5),
				V(h, w, w) * s,
				col,
				nil,
				Enum.PartType.Cylinder
			)
		end
		if isCup then
			stats.cups += 1
			disk("Loam stem", 0.47, 0.62, 1.6, "BC7953")
			disk("Apricot gills", 1.24, 1.31, 0.5, "EB9442")
			disk("Spreading lip", 1.59, 2.13, 0.39, "F2AE30", 0.08)
			disk("Saffron ring", 1.83, 2.62, 0.28, "FFD36A", 0.08)
			pollen(disk("Honey cup", 1.95, 1.87, 0.12, "DB6F25", 0.08))
			disk("Dimple", 2.015, 0.76, 0.075, "AB4E2D", 0.08)
		else
			stats.cowls += 1
			disk("Ivory stem", 0.75, 0.46, 2.01, "E2CE98")
			pollen(disk("Pollen veil", 1.68, 1.92, 0.22, "8FE4C0"))
			disk("Fold", 1.94, 2.15, 0.42, "226076")
			disk("Turquoise cap", 2.31, 1.65, 0.43, "287E8D")
			disk("Point", 2.65, 1.09, 0.33, "39A79E")
			disk("Dew", 2.9, 0.54, 0.23, "7DD5B3")
		end
	end
	local function velvet(owner, h, s, yaw)
		stats.moss += 1
		local n = h.Normal
		local right = V(0, 0, -1):Cross(n).Unit
		local frame = CFrame.fromMatrix(h.Position, right, n) * A(0, yaw, 0)
		local g = model(owner, "Velvet moss")
		for j, t in ipairs({
			{ 0, 0, 3.25, 2.02, "3C6940" },
			{ 0.89, 0.77, 2.47, 1.59, "648C40" },
			{
				-0.85,
				-0.75,
				1.91,
				1.48,
				"80A34C",
			},
		}) do
			part(
				g,
				"Moss cushion",
				frame * C(t[1] * s, (j * 0.061 - 0.145) * s, t[2] * s) * A(0, 0.24 * j, 0),
				V(t[3], 0.47, t[4]) * s,
				t[5],
				M.Grass
			)
		end
	end
	-- Position by small drift groups rather than uniform random noise.
	-- A = saffron, B = cowl, F = fern, L = flower, M = moss.
	local zones = {
		{
			"Reedglass",
			-63,
			-37,
			110,
			192,
			1,
			{
				{ "F", -50, 117 },
				{ "L", -47, 119 },
				{ "M", -51, 122 },
				{ "B", -53, 127 },
				{ "F", -50, 132 },
				{ "L", -49, 136 },
				{ "M", -53, 138 },
				{ "F", -51, 146 },
				{ "B", -48, 150 },
				{ "M", -50, 155 },
				{ "L", -51, 160 },
				{ "F", -48, 164 },
				{ "M", -46, 168 },
				{ "A", -45, 174 },
				{ "L", -42, 178 },
				{ "M", -42, 182 },
				{ "F", -40, 189 },
			},
		},
		{
			"Rainshadow",
			-207,
			-168,
			346,
			393,
			2,
			{
				{ "F", -185, 349 },
				{ "L", -178, 350 },
				{ "M", -180, 354 },
				{ "A", -173, 352 },
				{ "F", -177, 360 },
				{ "M", -200, 365 },
				{ "B", -192, 367 },
				{ "F", -197, 370 },
				{ "A", -201, 371 },
				{ "M", -202, 375 },
				{ "L", -182, 377 },
				{ "F", -177, 374 },
				{ "M", -175, 379 },
				{ "B", -182, 386 },
				{ "F", -191, 387 },
				{ "M", -188, 384 },
				{ "L", -194, 389 },
			},
		},
		{
			"Bluecap",
			226,
			252,
			16,
			44,
			3,
			{
				{ "F", 242, 22 },
				{ "M", 243, 18 },
				{ "L", 248, 25 },
				{ "B", 243, 26 },
				{ "F", 249, 30 },
				{ "M", 245, 33 },
				{ "L", 243, 37 },
				{ "M", 248, 39 },
				{ "F", 245, 42 },
				{ "B", 228, 22 },
				{ "F", 229, 31 },
				{ "M", 227, 34 },
				{ "L", 228, 38 },
			},
		},
		{
			"Old valley",
			-52,
			-32,
			-22,
			16,
			4,
			{
				{ "F", -50, -6 },
				{ "M", -47, -4 },
				{ "B", -50, -1 },
				{ "L", -48, 3 },
				{ "F", -44, 9 },
				{ "A", -47, 11 },
				{ "M", -41, 12 },
				{ "L", -39, 9 },
			},
		},
	}
	local occupied = {}
	local rays = RaycastParams.new()
	rays.IgnoreWater = false
	local function safe(z, x, t)
		if x < z[2] or x > z[3] or t < z[4] or t > z[5] then
			return false
		end
		if z[1] == "Reedglass" then
			local path = -62 + math.max(t - 160, 0) * 20 / 51
			if x - path < 8.45 then
				return false
			end
		elseif z[1] == "Bluecap" then
			if math.abs(x - 235) < 5.8 then
				return false
			end
		elseif z[1] == "Old valley" then
			if t < -7 or (x > -38 and t < 5) then
				return false
			end
		end
		for _, p in ipairs(occupied) do
			if (x - p.X) ^ 2 + (t - p.Z) ^ 2 < 9.9 then
				return false
			end
		end
		return true
	end
	local function find(z, x0, z0)
		for i = 0, 25 do
			local d = math.sqrt(i) * 1.28
			local x, t = x0 + math.cos(2.4 * i) * d, z0 + math.sin(2.4 * i) * d
			if not safe(z, x, t) then
				continue
			end
			local y = groundAt(x, t)
			if type(y) ~= "number" or y > 36 or y < -3.1 then
				continue
			end
			local hit = workspace:Raycast(V(x, y + 3.5, t), V(0, -4.2, 0), rays)
			if not hit or hit.Normal.Y < 0.82 or math.abs(hit.Position.Y - y) > 0.22 then
				continue
			end
			if hit.Instance ~= workspace.Terrain and hit.Instance.Name ~= "Village sward turf" then
				continue
			end
			if hit.Material == M.Water then
				continue
			end
			local ok = true
			for _, off in { V(1.18, 0, 0), V(-1.18, 0, 0), V(0, 0, 1.18), V(0, 0, -1.18) } do
				local on = workspace:Raycast(hit.Position + off + V(0, 2, 0), V(0, -3, 0), rays)
				if
					not on
					or on.Instance ~= hit.Instance
					or on.Material == M.Water
					or math.abs(on.Position.Y - y) > 0.69
				then
					ok = false
					break
				end
			end
			if ok then
				table.insert(occupied, hit.Position)
				return hit
			end
		end
		return nil
	end
	local groups = {}
	for _, z in ipairs(zones) do
		local bed = model(root, z[1])
		groups[z[1]] = bed
		for _, entry in ipairs(z[7]) do
			local hit = find(z, entry[2], entry[3])
			if not hit then
				stats.skipped += 1
				continue
			end
			local s, yaw = rng:NextNumber(0.83, 1.24), rng:NextNumber(0, math.pi * 2)
			local k = entry[1]
			if k == "F" then
				fern(bed, hit.Position, s, yaw)
			elseif k == "L" then
				bells(bed, hit.Position, s, yaw, z[6])
			elseif k == "M" then
				velvet(bed, hit, s, yaw)
			else
				toad(bed, hit.Position, s, yaw, k == "A")
			end
		end
	end
	-- Side ray against a live tree, not its estimated planting position.
	-- All hanging segments share one pivot. The first extends inside the bole.
	local function vine(bed, tree, dir)
		local side = dir:Cross(V(0, 1, 0))
		local under = tree.Position + dir * 3.65
		local y = groundAt(under.X, under.Z)
		if type(y) ~= "number" then
			return false
		end
		local height = rng:NextNumber(8.75, 11.3)
		local hit = workspace:Raycast(V(under.X, y + height, under.Z), -dir * 6, rays)
		if not hit or hit.Instance ~= tree or hit.Normal.Y > 0.45 then
			return false
		end
		local a = hit.Position - dir * 0.23
		local b = a + dir * 1.63 + side * 0.31 - V(0, 0.31, 0)
		local c = b + dir * 0.31 - side * 0.7 - V(0, 2.49, 0)
		local e = c + dir * 0.02 + side * 0.69 - V(0, 2.42, 0)
		if workspace:Raycast(b, V(0, -5.5, 0), rays) then
			return false
		end
		local g = model(bed, "Trailing pennyvine")
		local function rod(p, q, w, d, hue)
			local r = part(g, "Liana", CFrame.lookAt((p + q) * 0.5, q), V(w, d, (p - q).Magnitude + 0.12), hue)
			sway(r, a)
		end
		rod(a, b, 0.27, 0.25, "456643")
		rod(b, c, 0.15, 0.17, "516C33")
		rod(c, e, 0.14, 0.16, "629242")
		for i = 1, 6 do
			local at = i <= 3 and b:Lerp(c, (i - 1) * 0.4) or c:Lerp(e, (i - 4) * 0.45)
			local sign = i % 2 == 1 and -1 or 1
			local length = (1.55 - i * 0.084)
			local stop = at + (side * sign * 0.63 + dir * 0.21 - V(0, 0.7, 0)) * length
			rod(at, stop, 0.68, 0.24, ({ "386246", "568C49", "7CAF46" })[(i - 1) % 3 + 1])
		end
		stats.vines += 1
		return true
	end
	local forest = workspace:FindFirstChild("CC06 Twilight")
	forest = forest and forest:FindFirstChild("forest")
	if forest then
		for _, tree in ipairs(forest:GetDescendants()) do
			if not tree:IsA("Part") or (tree.Name ~= "Cedar bole" and tree.Name ~= "Heartwood") then
				continue
			end
			local x, t = tree.Position.X, tree.Position.Z
			for _, z in { zones[2], zones[3] } do
				if stats.vines >= 6 or x < z[2] or x > z[3] or t < z[4] or t > z[5] then
					continue
				end
				local aim = z[1] == "Rainshadow" and V(-185, 0, 366) or V(235, 0, 32)
				local d = aim - V(x, 0, t)
				if d.Magnitude < 0.1 then
					continue
				end
				for _, angle in { 0, -0.78, 0.78, 1.57, -1.57, 3.14 } do
					if vine(groups[z[1]], tree, A(0, angle, 0):VectorToWorldSpace(d.Unit)) then
						break
					end
				end
			end
		end
	end
	for _, z in ipairs(zones) do
		local group = groups[z[1]]
		stats[z[1]] = #group:GetChildren()
	end
	assert(stats.parts <= 420, "Understory exceeded budget")
	root:SetAttribute("AuthoredPartCount", stats.parts)
	root.Parent = parent
	return stats
end
