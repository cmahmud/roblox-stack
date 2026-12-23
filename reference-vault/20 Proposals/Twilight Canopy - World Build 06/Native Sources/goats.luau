-- Three native goats. Local -Z is forward, origin at the ground between hooves.
return function(parent)
	local herd = Instance.new("Folder")
	herd.Name = "CC06Goatherd"
	herd.Parent = parent
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { workspace.Terrain }
	rp.RespectCanCollide = true
	local function floorAt(x, z)
		local hit = workspace:Raycast(Vector3.new(x, 32, z), Vector3.new(0, -54, 0), rp)
		return hit and hit.Position.Y or nil
	end
	local V, F, R = Vector3.new, CFrame.new, CFrame.Angles
	local function model(p, n)
		local m = Instance.new("Model")
		m.Name = n
		m.Parent = p
		return m
	end
	local dark, oat, hoof = 0x392b2b, 0xf2dfbc, 0x2c2329
	local function goat(name, cx, cz, phase, scale, coat, shadow, mask, collar, age)
		local actor = model(herd, name)
		actor:SetAttribute("Center", V(cx, 0, cz))
		actor:SetAttribute("Phase", phase)
		actor:SetAttribute("ScaleFactor", scale)
		actor:SetAttribute("State", "Resting")
		local x, z = cx + 6 * math.sin(phase), cz + 8 * math.cos(phase)
		local heading = V(6 * math.cos(phase), 0, -8 * math.sin(phase)).Unit
		local p = V(x, assert(floorAt(x, z), "Goat meadow missing below " .. name), z)
		local basis = CFrame.lookAt(p, p + heading)
		local function point(a, b, c)
			return basis * F(a * scale, b * scale, c * scale)
		end
		local function block(group, label, color, size, offset, rotation)
			local b = Instance.new("Part")
			b.Name = label
			b.Size = size * scale
			b.Color = Color3.fromHex(string.format("%06x", color))
			b.Material = Enum.Material.SmoothPlastic
			b.Anchored = true
			b.CanCollide = false
			b.CanTouch = false
			b.CanQuery = false
			b.CastShadow = size.Magnitude > 0.96
			b.TopSurface = Enum.SurfaceType.Smooth
			b.BottomSurface = Enum.SurfaceType.Smooth
			b.CFrame = basis * F(offset * scale) * (rotation or CFrame.identity)
			b.Parent = group
			return b
		end
		local torso = model(actor, "Torso")
		block(torso, "Withers", coat, V(1.25, 1.11, 2.55), V(0, 1.9, 0))
		block(torso, "Flank", shadow, V(1.29, 0.63, 1.31), V(0, 2.18, 0.27), R(-0.06, 0, 0))
		block(torso, "Brisket", oat, V(1.03, 0.52, 2.15), V(0, 1.52, -0.06))
		block(torso, "Chest", coat, V(1.14, 1.21, 0.69), V(0, 1.89, -0.98), R(-0.12, 0, 0))
		block(torso, "Tail", mask, V(0.35, 0.33, 0.72), V(0, 2.29, 1.46), R(-0.59, 0, 0))
		torso.WorldPivot = basis
		local head = model(actor, "Head")
		block(head, "Neck", coat, V(0.91, 1.38, 0.84), V(0, 2.39, -1.40), R(-0.68, 0, 0))
		block(head, "Woven collar", collar, V(0.97, 0.19, 0.90), V(0, 2.37, -1.43), R(-0.68, 0, 0))
		block(head, "Bell", 0xd5963c, V(0.23, 0.29, 0.19), V(0, 2.03, -1.79), R(-0.1, 0, 0))
		block(head, "Cheeks", mask, V(0.92, 0.89, 1.04), V(0, 2.86, -2.03), R(-0.30, 0, 0))
		block(head, "Blaze", coat, V(0.32, 0.72, 0.62), V(0, 2.86, -2.33), R(-0.41, 0, 0))
		block(head, "Snout", oat, V(0.70, 0.54, 0.69), V(0, 2.53, -2.52), R(-0.38, 0, 0))
		block(head, "Muzzle", dark, V(0.59, 0.29, 0.26), V(0, 2.43, -2.80), R(-0.34, 0, 0))
		if age > 0 then
			block(
				head,
				"Beard",
				shadow,
				V(0.34, age == 2 and 0.68 or 0.38, 0.28),
				V(0, age == 2 and 2.05 or 2.19, -2.29),
				R(0.12, 0, 0)
			)
		end
		for _, sign in ipairs({ -1, 1 }) do
			block(head, "Eye", 0x231b21, V(0.072, 0.14, 0.18), V(sign * 0.467, 2.94, -2.23), R(-0.12, 0, 0))
			block(head, "Ear", mask, V(0.59, 0.20, 0.31), V(sign * 0.644, 3, -1.8), R(0, -sign * 0.28, sign * 0.16))
			local h = age == 2 and 0.67 or age == 1 and 0.46 or 0.22
			block(
				head,
				"Horn",
				0x917358,
				V(0.21, h + 0.12, 0.24),
				V(sign * 0.285, 3.18 + h * 0.43, -1.94 + h * 0.20),
				R(0.4, 0, -sign * 0.19)
			)
			if age > 0 then
				block(
					head,
					"Horn tip",
					0xd8ba87,
					V(0.16, 0.18, h + 0.11),
					V(sign * (0.285 + 0.16 * h), 3.16 + h * 0.92, -1.94 + h * 0.79),
					R(age == 2 and -0.21 or -0.46, 0, 0)
				)
			end
		end
		head.WorldPivot = point(0, 1.92, -0.96)
		for i, c in ipairs({ V(-0.40, 0, -0.89), V(0.40, 0, -0.89), V(-0.40, 0, 0.89), V(0.40, 0, 0.89) }) do
			local leg = model(actor, "Leg" .. i)
			leg:SetAttribute("Offset", c)
			block(leg, "Haunch", coat, V(0.44, 0.94, 0.54), c + V(0, 1.30, 0), R(i < 3 and -0.06 or 0.14, 0, 0))
			block(leg, "Shank", mask, V(0.277, 0.81, 0.29), c + V(0, 0.60, 0))
			block(leg, "Hoof", hoof, V(0.31, 0.27, 0.41), c + V(0, 0.135, -0.05))
			local foot = basis * F(c * scale)
			leg.WorldPivot = foot
			leg:PivotTo(foot + V(0, (floorAt(foot.X, foot.Z) or p.Y) - foot.Y, 0))
		end
	end
	goat("Alder", -133, 251, -0.10, 1.17, 0xe3ceac, 0xb79975, 0x57423b, 0x536e77, 2)
	goat("Juniper", -117, 232, 4.0, 1, 0xb36c39, 0x79462d, 0x49322c, 0x357173, 1)
	goat("Pip", -102, 220, 0.43, 0.72, 0xf0debb, 0x9d6640, 0xaf7443, 0x974542, 0)
	return herd
end
