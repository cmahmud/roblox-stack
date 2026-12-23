-- Wildlight 07 • three little weather drakes. Only owns objects under the supplied folder.
-- The landing shoes, not the centroids of the rooves/rock, are the datum for each flight.
return function(parent)
	local V, F, A, H = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex
	local function make(c, n, p)
		local a = Instance.new(c)
		a.Name = n
		a.Parent = p
		return a
	end
	local nest = make("Folder", "CC07Dragons", parent)
	local data = {
		-- name, aspect, footing, tangent radius vector, inward radius vector, cruise, duration, phase, colors
		{
			"Ember",
			"Fire",
			V(-130.5, 41.1, -21),
			V(0, 0, -63),
			V(73, 0, 0),
			68,
			28,
			12.9,
			"BD4734",
			"7D2935",
			"FFAB36",
			"FFE9AE",
			"451E31",
			"FF7542",
		},
		{
			"Rime",
			"Ice",
			V(21, 45.4, -77.2),
			V(85, 0, 0),
			V(0, 0, 82),
			96,
			36,
			-4.6,
			"2C94C2",
			"27467A",
			"82DEF3",
			"EDFFFF",
			"162849",
			"8EEDFF",
		},
		{
			"Tempest",
			"Storm",
			V(68.5, 27.4, 265),
			V(-79, 0, 0),
			V(0, 0, -96),
			70,
			32,
			22.6,
			"7551AC",
			"393268",
			"957DEA",
			"FAD887",
			"292341",
			"FFE79C",
		},
	}
	local report = {}
	for index, d in data do
		local name, element, feet, tangent, inward, cruise, seconds, phase, hide, shade, wing, ivory, dark, glow =
			table.unpack(d)
		local actor = make("Model", name, nest)
		local home = feet + V(0, 2.02, 0)
		local base = CFrame.lookAt(home, home + tangent)
		for key, value in
			{
				Element = element,
				Home = home,
				Tangent = tangent,
				Inward = inward,
				Cruise = cruise,
				Duration = seconds,
				Phase = phase,
				Seed = index * 7,
				State = "Perched",
			}
		do
			actor:SetAttribute(key, value)
		end
		local function joint(n, offset)
			local j = make("Folder", n, actor)
			j:SetAttribute("Rest", base * (offset or F()))
			return j
		end
		local function block(group, n, sz, pose, col, cls, shine)
			local p = Instance.new(cls or "Part")
			p.Name = n
			p.Size = sz
			p.Color = H(col)
			p.Material = shine and Enum.Material.Neon or Enum.Material.SmoothPlastic
			p.TopSurface = Enum.SurfaceType.Smooth
			p.BottomSurface = Enum.SurfaceType.Smooth
			p.CFrame = group:GetAttribute("Rest") * pose
			p.Anchored = true
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
			p.CastShadow = false
			p.Parent = group
			return p
		end
		local function spar(j, n, a, b, w, col)
			return block(j, n, V(w, w, (b - a).Magnitude + 0.075), CFrame.lookAt((a + b) * 0.5, b), col)
		end
		-- Fill a flat triangle with two complementary, native right wedges. Split the longest edge.
		local function sail(j, a, b, c, col)
			local ab, ac, bc = b - a, c - a, c - b
			if ab.Magnitude > ac.Magnitude and ab.Magnitude > bc.Magnitude then
				a, c = c, a
			elseif ac.Magnitude > bc.Magnitude then
				a, b = b, a
			end
			ab, ac, bc = b - a, c - a, c - b
			local right = ac:Cross(ab).Unit
			local up = bc:Cross(right).Unit
			local back = bc.Unit
			local h = math.abs(ab:Dot(up))
			local l, r = math.abs(ab:Dot(back)), math.abs(ac:Dot(back))
			if l > 0.035 then
				block(j, "Silk", V(0.105, h, l), CFrame.fromMatrix((a + b) * 0.5, right, up, back), col, "WedgePart")
			end
			if r > 0.035 then
				block(j, "Silk", V(0.105, h, r), CFrame.fromMatrix((a + c) * 0.5, -right, up, -back), col, "WedgePart")
			end
		end
		local body = joint("Body")
		block(body, "Keeled chest", V(2.36, 1.84, 3.66), F(0, 0, -0.18), hide)
		block(body, "Belly", V(1.76, 0.48, 3.34), F(0, -0.79, -0.27), ivory)
		block(body, "Rump", V(1.94, 1.58, 1.56), F(0, -0.04, 1.72), shade)
		block(body, "Throat", V(1.51, 1.58, 2.25), F(0, 0.56, -2.29) * A(0.5, 0, 0), hide)
		block(body, "Bib", V(1.24, 0.52, 2.05), F(0, -0.03, -2.63) * A(0.56, 0, 0), ivory)
		for i = 1, 4 do
			block(
				body,
				"Dorsal",
				V(0.31, 1.35 - 0.21 * i, 0.86),
				F(0, 1.23 - 0.094 * i, -2.53 + 1.02 * i) * A(0.34, 0, 0),
				i == 1 and ivory or wing,
				"WedgePart"
			)
		end
		local head = joint("Head", F(0, 1.14, -3.04))
		block(head, "Brow", V(1.93, 1.48, 1.68), F(0, 0.12, -0.45), hide)
		block(head, "Rounded muzzle", V(1.57, 0.75, 1.07), F(0, -0.1, -1.7), hide)
		block(head, "Chin", V(1.37, 0.3, 1.26), F(0, -0.565, -1.51), ivory)
		for _, s in { -1, 1 } do
			block(
				head,
				"Ear",
				V(0.26, 0.8, 0.86),
				F(s * 0.88, 0.34, 0.32) * A(-0.32, 0.22 * s, -0.55 * s),
				shade,
				"WedgePart"
			)
			block(head, "Eye", V(0.15, 0.37, 0.47), F(s * 0.96, 0.185, -0.91), dark)
			block(head, "Spark", V(0.12, 0.21, 0.20), F(s * 1.045, 0.22, -1), ivory, "Part", true)
			block(head, "Nostril", V(0.17, 0.08, 0.19), F(s * 0.5, 0.275, -1.935), dark)
			local horn = V(s * (0.93 + 0.13 * index), index == 2 and 1.89 or 1.44, index == 1 and 0.84 or 1.17)
			spar(head, "Horn", V(s * 0.57, 0.62, -0.08), horn, 0.29, ivory)
			if index == 3 then
				spar(head, "Hook", horn, horn + V(s * 0.28, 0.34, -0.23), 0.18, glow)
			end
			if index == 2 then
				block(
					head,
					"Ruff",
					V(0.21, 0.97, 1.17),
					F(s * 1.09, -0.06, 0.26) * A(0.12, 0.87 * s, 0),
					wing,
					"WedgePart"
				)
			end
			for i = 1, 2 do
				local z = i == 1 and -1.14 or 1.47
				local leg = joint((s == 1 and "Right" or "Left") .. (i == 1 and "Fore" or "Hind"), F(s * 0.84, -0.5, z))
				block(leg, "Haunch", V(0.63, 0.91, 0.75), F(0, -0.22, 0.13) * A(-0.29, 0, 0), i == 2 and shade or hide)
				block(leg, "Shin", V(0.4, 0.89, 0.41), F(0, -0.89, 0.05) * A(0.25, 0, 0), shade)
				block(leg, "Talon", V(0.55, 0.39, 0.81), F(0, -1.325, -0.19), dark)
				block(leg, "Claw", V(0.39, 0.19, 0.26), F(0, -1.424, -0.66), ivory, "WedgePart")
			end
			local baseWing = F(s * 0.86, 0.52, -0.96) * A(0, -1.28 * s, 0) * A(0, 0, 0.31 * s) * A(-1.7, 0, 0)
			local w = joint(s == 1 and "RightWing" or "LeftWing", baseWing)
			local shoulder = V(0, 0, 0)
			local wrist = V(s * 3.72, 1.44, -1.36)
			local tip = V(s * (index == 3 and 8.92 or 8.36), 0.52, 1.04)
			local spur = V(s * 5.3, -0.19, 3.38)
			local tail = V(s * 2.07, -0.14, 4.34)
			local root = V(0, -0.22, 2.2)
			local rim = {
				tip,
				tip:Lerp(spur, 0.56) + V(-s * 0.32, 0, -0.51),
				spur,
				spur:Lerp(tail, 0.53) + V(-s * 0.36, 0, -0.6),
				tail,
				root,
				shoulder,
			}
			for i = 1, #rim - 1 do
				sail(w, wrist, rim[i], rim[i + 1], (i == 3 or i == 4) and hide or wing)
			end
			spar(w, "Shoulder", shoulder, wrist, 0.41, shade)
			spar(w, "Leading edge", wrist, tip, 0.25, shade)
			spar(w, "Finger", wrist, spur, 0.145, shade)
			spar(w, "Finger", wrist, tail, 0.155, shade)
			spar(w, "Thumb", wrist, wrist + V(0.36 * s, 0.45, -0.42), 0.22, ivory)
		end
		for i = 1, 4 do
			local j = joint("Tail" .. i, F(0, -0.06, 2.1 + (i - 1) * 1.41))
			local r = 1.26 - 0.213 * i
			block(j, "Taper", V(r, r, 1.57), F(0, 0, 0.705), i % 2 == 0 and shade or hide)
			if i == 4 then
				block(j, "Leaf fin", V(0.27, 1.01, 1.34), F(0, 0.31, 1.4) * A(0, math.pi, 0), wing, "WedgePart")
				block(
					j,
					"Leaf fin",
					V(0.25, 0.68, 1.12),
					F(0, -0.18, 1.41) * A(0, math.pi, math.pi),
					ivory,
					"WedgePart"
				)
			end
		end
		-- Breath is a single articulated exhalation, always relative to the snout.
		-- No particles, detached projectiles, physics, hit checking, or player dependencies.
		local breath = joint("Breath", F(0, 1.04, -5.12))
		for i = 1, 7 do
			local p = block(breath, "Breath" .. i, V(0.25, 0.25, 0.25), F(), i % 3 == 1 and ivory or glow, "Part", true)
			p.Transparency = 1
		end
		actor.WorldPivot = base
		table.insert(report, name .. ": " .. #actor:GetDescendants())
	end
	return table.concat(report, ", ")
end
