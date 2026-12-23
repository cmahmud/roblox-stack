-- Build 06.1 · Warm heartwood. Edit-time only; no images or runtime dependencies.
-- Only native surface and tint edits on old trees. New knot relief stays in the pass folder.
return function(parent)
	assert(not game:GetService("RunService"):IsRunning(), "Edit mode only")
	assert(not parent:FindFirstChild("Heartwood relief"), "Relief already staged")
	local twilight = workspace["CC06 Twilight"]
	local pair = twilight.canopy["Oldbound Pair"]
	local rain = twilight.forest["Rainshadow woods"]
	local grove = workspace["CC05 Expansion"].woods.Knucklewood
	local banks = workspace.CCWorld04BankPlanting
	local bluff = workspace.CC04Land:FindFirstChild("05 • Bluff flora")
	local H, C, A, V = Color3.fromHex, CFrame.new, CFrame.Angles, Vector3.new
	local infill = Instance.new("Model")
	infill.Name = "Heartwood relief"
	local stats = { bark = 0, leaves = 0, relief = 0, trees = 0 }
	local patches = {}

	-- Retain the smooth classic silhouettes, not the specular plastic highlights.
	-- Match the subdued grain already present in the Oldbound crowns.
	local function paint(group, timber, foliage)
		for _, p in group:GetDescendants() do
			if not p:IsA("Part") then
				continue
			end
			local color = timber[p.Name]
			if color and p.Material == Enum.Material.Wood then
				if type(color) == "table" then
					color = color[string.upper(p.Color:ToHex())]
				end
				if color then
					patches[p] = { H(color), Enum.Material.Wood }
					stats.bark += 1
				end
			elseif foliage and foliage[p.Name] and not p.CanCollide and p.Material == Enum.Material.SmoothPlastic then
				patches[p] = { p.Color, Enum.Material.Grass }
				stats.leaves += 1
			end
		end
	end
	paint(
		banks,
		{ ["Rooted timber trunk"] = "71503B", ["Bracing tree limb"] = "80533A" },
		{ ["Low angular canopy"] = true }
	)
	if bluff then
		paint(bluff, { Fork = { ["91502D"] = "895333", ["62402B"] = "69452E" } })
	end
	paint(grove, {
		["Golden bole"] = "784E32",
		["Amber heartwood"] = {
			["633D2A"] = "6D4731",
			["754529"] = "7E4F30",
			["875235"] = "8B5938",
			["945834"] = "965F39",
		},
	}, {
		["Folded needles"] = true,
		["Crown shadow"] = true,
		["Leaf fan"] = true,
		["Old growth"] = true,
		["Sunward crown"] = true,
	})
	paint(rain, {
		Heartwood = "714A36",
		Fork = "825439",
		["Mossy buttress"] = "62432F",
		["Heart branch"] = "905D3B",
		["Cedar bole"] = "724932",
	}, {
		["Needle mantle"] = true,
		["Lower crown"] = true,
		["Leaf bench"] = true,
		["Twilight crown"] = true,
		["Copper tips"] = true,
	})
	-- Narrow the dark-light range of the original straight flutes. Preserve the
	-- amber footpaths, portal frames, treehouses, rootwalk, moss and fixtures.
	paint(pair, {
		Trunk = "774B35",
		Chamfer = "83543B",
		["Bark ridge"] = "5E3D30",
		["Fluted bark"] = { ["442925"] = "634031", ["8A4D31"] = "88583B" },
		Buttress = { ["683D2F"] = "724731", ["8A4D31"] = "825137" },
		Root = { ["442925"] = "5B3D2D", ["683D2F"] = "704930" },
		["Branch heart"] = "794C31",
		Underfork = "68422E",
		Fork = "764A32",
		["Crown limb"] = "744931",
		["Crown fork"] = { ["683D2F"] = "744931", ["8A4D31"] = "88583B" },
		["Hollow crown"] = "704830",
	})

	-- An irregular sheared knot with a split above and below it. Local +Z is
	-- outward. Every stroke bites into solid bark, and adjacent tips terminate
	-- at different relief depths. No flat decals, running bands or extra shadows.
	local function knot(cf, s, hand, long)
		local function stroke(x, y, w, h, angle, depth, tone)
			local p = Instance.new("Part")
			p.Name = "Heartwood knot"
			p.Anchored, p.CanCollide, p.CanTouch = true, false, false
			p.CanQuery, p.CastShadow = false, false
			p.Material, p.Color = Enum.Material.Wood, H(tone)
			p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
			p.Size = V(w * s, h * s, depth + 0.14)
			p.CFrame = cf * C(hand * x * s, y * s, (depth - 0.14) / 2) * A(0, 0, hand * angle)
			p.Parent = infill
			stats.relief += 1
		end
		stroke(0, 0, 0.88, 1.46, -0.22, 0.18, "67412E")
		stroke(-0.05, 0.08, 0.44, 0.75, -0.32, 0.29, "85543B")
		stroke(-0.54, 1.43, 0.29, 3.34, -0.18, 0.13, "8D5B3D")
		stroke(0.29, 2.1 + long / 2, 0.32, 2.9 + long, 0.1, 0.16, "684430")
		stroke(0.19, -1.91, 0.34, 2.86, -0.18, 0.12, "6A4430")
	end
	for _, tree in pair:GetChildren() do
		if not tree:IsA("Model") or not tree:FindFirstChild("Heartwood stump") then
			continue
		end
		local stump = tree["Heartwood stump"]
		local frame = stump.CFrame * C(0, -11.9, 0)
		local west = frame.Position.X < 0
		local hand = if west then 1 else -1
		-- Four continuous wall panels, not lintels, portals, or flexible branches.
		local function face(x, y, z, yaw, scale, twist, split)
			local cf = frame * C(x * hand, y, z) * A(0, hand * yaw, 0)
			local backed = false
			for _, wall in tree:GetChildren() do
				if wall.Name == "Trunk" and wall:IsA("Part") and wall.Size.Y > 55 then
					local v = wall.CFrame:PointToObjectSpace(cf.Position)
					local dx, dy, dz =
						wall.Size.X / 2 - math.abs(v.X),
						wall.Size.Y / 2 - math.abs(v.Y),
						wall.Size.Z / 2 - math.abs(v.Z)
					if dy > 6 and ((math.abs(dx) < 0.03 and dz > 1.5) or (math.abs(dz) < 0.03 and dx > 1.5)) then
						backed = true
						break
					end
				end
			end
			assert(backed, "Oldbound wall changed; will not place unsupported bark")
			knot(cf, scale, twist * hand, split)
		end
		face(-0.5, if west then 20.4 else 23.7, -18.5, math.pi, 0.88, 1, 1.45)
		face(11.95, if west then 41.1 else 34, -18.5, math.pi, 0.75, -1, 0.6)
		face(-18.5, if west then 39.5 else 42, -0.65, -math.pi / 2, 1, -1, 1.7)
		face(18.5, if west then 54 else 55.2, -0.9, math.pi / 2, 0.85, 1, 0.75)
		face(18.5, if west then 26 else 28, 2.3, math.pi / 2, 1.08, -1, 1.55)
		face(0.4, if west then 38 else 42.9, 18.5, 0, 1.11, 1, 1.3)
		stats.trees += 1
	end
	assert(stats.trees == 2 and stats.relief == 60, "Expected both Oldbound trees")
	for p, patch in patches do
		p.Color, p.Material = patch[1], patch[2]
	end
	infill.Parent = parent
	return stats
end
