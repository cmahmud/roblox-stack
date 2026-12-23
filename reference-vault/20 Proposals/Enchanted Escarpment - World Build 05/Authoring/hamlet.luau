-- Bellflower Steps, original Build 05 cliff architecture. Run once at edit time.
-- Walk x/y/z: -84,2,24 -> -107,2,24 -> -107,23,-39 -> -143.5,23,-39
--   -> -143.5,51,28 -> -155,51,28 -> -155,51,4 -> -167,51,4.
-- Shortcuts: climbing faces at x=-117,z=-7.5 and x=-148,z=-53 (face west).
return function(parent)
	local V, C, R, H = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex
	local tags = game:GetService("CollectionService")
	local model = Instance.new("Model")
	model.Name = "Bellflower Steps"
	assert(not parent:FindFirstChild(model.Name), "Bellflower Steps already mounted")
	local active = model
	local count = 0
	local function group(name)
		active = Instance.new("Model")
		active.Name = name
		active.Parent = model
	end
	local function part(n, cf, s, col, mat, solid, class)
		local p = Instance.new(class or "Part")
		p.Name = n
		p.Anchored = true
		p.Size = s
		p.CFrame = typeof(cf) == "CFrame" and cf or C(cf)
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Color = H(col)
		p.Material = Enum.Material[mat]
		p.CanCollide = solid == true
		p.CanTouch = class == "TrussPart"
		p.CanQuery = solid == true
		p.Parent = active
		count = count + 1
		return p
	end
	local oak, dark, pine, cream, amber, stone, red =
		"9D5C36", "573432", "344B47", "F4D08E", "FFB747", "9F7861", "B73B27"
	local function beam(n, a, b, w, h, col, solid)
		return part(n, CFrame.lookAt((a + b) / 2, b), V(w, h, (b - a).Magnitude + 0.02), col, "Wood", solid)
	end
	local function disk(n, x, y, z, d, h, col, m, solid)
		local p = part(n, C(x, y, z) * R(0, 0, math.pi / 2), V(h, d, d), col, m, solid)
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	local function light(p)
		local l = Instance.new("PointLight")
		l.Color = H("FFD27C")
		l.Brightness = 0.65
		l.Range = 11
		l.Shadows = false
		l.Parent = p
	end
	local function lamp(x, y, z)
		part("Painted beacon post", V(x, y + 1.79, z), V(0.57, 3.58, 0.57), pine, "Wood", true)
		local p = part("Butterscotch lens", V(x, y + 4.06, z), V(0.92, 1.15, 0.92), "FFCA70", "SmoothPlastic")
		part("Beaten copper lamp cap", V(x, y + 4.75, z), V(1.2, 0.25, 1.2), red, "Metal")
		light(p)
	end

	group("Hillside inclines")
	-- Grassy runouts, deliberately walkable: a missed jump need not strand a player.
	for _, r in ipairs({ { -107.5, 1.8, 23.1 }, { -143.5, 22.8, 13.1 } }) do
		part("Mossy switchback bed", V(r[1], r[2] - 2.4, -9.5), V(r[3], 4.8, 99), "517547", "Grass", true)
	end
	local function ramp(x, y0, z0, y1, z1)
		local a, b = V(x, y0, z0), V(x, y1, z1)
		local cf = CFrame.lookAt((a + b) / 2, b)
		local d = (b - a).Magnitude
		local w = 8.8
		-- Local top plane hits both landing elevations, independent of run direction.
		local deck =
			part("Continuous plank incline", cf * C(0, -0.44, 0), V(w, 0.88, d + 0.035), "AA764A", "WoodPlanks", true)
		assert((deck.CFrame:PointToWorldSpace(V(0, 0.44, d / 2)) - a).Magnitude < 0.01)
		assert((deck.CFrame:PointToWorldSpace(V(0, 0.44, -d / 2)) - b).Magnitude < 0.01)
		for _, side in ipairs({ -1, 1 }) do
			local off = V(side * 4.13, 0, 0)
			local up = V(0, 2.4, 0)
			beam("Green handrail", a + off + up, b + off + up, 0.44, 0.45, pine, true)
			beam("Chestnut stringer", a + off - V(0, 0.67, 0), b + off - V(0, 0.67, 0), 0.62, 1.24, dark)
			for i = 0, 5 do
				local pt = a:Lerp(b, i / 5) + off
				-- The middle bay below each incline is a passage, not a fence.
				local low = i == 0 and y0 - 0.32 or y0 - 1.4
				local high = pt.Y + 2.71
				part("Trestle upright", V(pt.X, (low + high) * 0.5, pt.Z), V(0.63, high - low, 0.63), oak, "Wood", true)
				if i > 1 then
					local q = a:Lerp(b, (i - 1) / 5) + off
					if not (y0 == 2 and i == 3) then
						beam("Diagonal mortise brace", V(q.X, y0 + 0.3, q.Z), pt - V(0, 1.1, 0), 0.46, 0.49, dark)
					end
				end
			end
		end
		for i = 1, 8 do
			part("Plank keeper", cf * C(0, 0.015, d * (0.5 - i / 9)), V(7.96, 0.05, 0.155), "77503D", "Wood")
		end
	end
	ramp(-107, 2, 19, 23, -34)
	ramp(-143.5, 23, -34, 51, 23)
	local function land(x1, x2, y, z)
		part("Flush landing", V((x1 + x2) / 2, y - 0.398, z), V(x2 - x1, 0.86, 10.1), "AE7546", "WoodPlanks", true)
		local sign = z < 0 and -1 or 1
		local zz = z + 4.73 * sign
		beam("Landing edge", V(x1, y + 2.4, zz), V(x2, y + 2.4, zz), 0.51, 0.46, pine, true)
		for _, x in ipairs({ x1 + 0.28, x2 - 0.28 }) do
			lamp(x, y, zz)
		end
	end
	land(-111.4, -95, 2, 24)
	land(-147.9, -102.6, 23, -39)
	land(-151.2, -139.1, 51, 28)
	for _, edge in ipairs({
		{ -111.13, 2, 19, 28.8 },
		{ -102.87, 23, -43.8, -34 },
		{ -147.63, 23, -43.8, -34 },
		{
			-139.37,
			51,
			23,
			32.8,
		},
	}) do
		local x, h = edge[1], edge[2] + 2.4
		beam("Switchback return railing", V(x, h, edge[3]), V(x, h, edge[4]), 0.44, 0.45, pine, true)
	end
	-- Mouth of the middle landing opens toward both stair flights.
	beam("Middle overlook rail", V(-119.4, 25.4, -34.29), V(-111.2, 25.4, -34.29), 0.48, 0.45, pine, true)
	beam("Middle overlook rail", V(-139.38, 25.4, -34.29), V(-136.65, 25.4, -34.29), 0.48, 0.45, pine, true)
	for _, v in ipairs({ { -119.4, 23, -34.28 }, { -136.65, 23, -34.28 } }) do
		part("Guard post", V(v[1], v[2] + 1.22, v[3]), V(0.6, 2.66, 0.6), oak, "Wood", true)
	end
	for _, v in ipairs({ { -119, -96, 2, -7.5, 22 }, { -150, -137, 23, -53, 28 } }) do
		local west, east, y, z, h = table.unpack(v)
		part(
			"Timber shortcut approach",
			V((west + east) / 2, y - 0.32, z),
			V(east - west + 0.25, 0.66, 6.7),
			"B38556",
			"WoodPlanks",
			true
		)
		part("Ochre lattice ladder", V(west + 1, y + h / 2, z), V(2, h, 2), "CB8B39", "Wood", true, "TrussPart")
		for _, side in ipairs({ -1, 1 }) do
			part("Painted ladder trim", V(west + 0.43, y + h * 0.5, z + 1.25 * side), V(0.58, h, 0.28), pine, "Wood")
		end
	end
	-- Dark peppercorn trail crosses each sunny hillside to the next passage.
	for _, lane in ipairs({ { -90, 2, -6, 22, 8 }, { -122.6, 23, -34, 3, 10 }, { -155, 51, -46, 25, 18 } }) do
		for i = 0, lane[5] do
			local x, z = lane[1] + 0.72 * math.sin(i * 2.2), lane[3] + (lane[4] - lane[3]) * i / lane[5]
			disk(
				"Paving biscuit",
				x,
				lane[2] + 0.013,
				z,
				1.83 + 0.5 * math.sin(i * 5.1),
				0.094,
				i % 3 == 0 and "BF8B63" or "D59A61",
				"Sandstone"
			)
		end
	end
	local function panes(x, y, z, corner, wide, high)
		-- Front +X, or downhill side +Z; facade accents sit just proud of plaster.
		local cf = C(x, y, z) * R(0, corner and -math.pi / 2 or 0, 0)
		part("Oak window reveal", cf, V(0.3, high + 0.42, wide + 0.42), dark, "Wood")
		part("Honeyed window", cf * C(0.17, 0, 0), V(0.1, high, wide), "FFCC6E", "SmoothPlastic")
		part("Window stile", cf * C(0.254, 0, 0), V(0.09, high, 0.17), dark, "Wood")
		part("Window rail", cf * C(0.251, 0, 0), V(0.10, 0.18, wide), dark, "Wood")
		part("Limestone sill", cf * C(0.2, -high / 2 - 0.22, 0), V(0.75, 0.28, wide + 0.8), cream, "Limestone")
	end
	-- Stacked, hipped roofs with flared plinths. Deliberately stepped, not smooth cones.
	local function hip(x, y, z, w, d, col, shadow)
		part("Wide soffit", V(x, y + 0.1, z), V(w + 0.45, 0.65, d + 0.45), dark, "Wood")
		for i = 0, 4 do
			part(
				"Overlapping clay hips",
				V(x, y + 0.78 + i * 0.83, z),
				V(w - i * 2.17, 0.91, d - i * 2.17),
				i == 1 and shadow or col,
				"Slate",
				true
			)
		end
		part("Copper roof comb", V(x, y + 4.7, z), V(w - 9.6, 0.48, d - 9.6), shadow, "Metal")
	end
	local function cottage(x, y, z, col, shadow, plaster, tall)
		part("Bonded footing", V(x, y + 0.63, z), V(10.1, 1.36, 13.4), stone, "Cobblestone", true)
		part("Warm lower storey", V(x, y + 4.02, z), V(9.8, 5.6, 13), plaster, "Sandstone", true)
		for _, s in ipairs({ -1, 1 }) do
			part("Oak half-timber", V(x + 4.92, y + 4, z + 6.34 * s), V(0.53, 5.63, 0.51), dark, "Wood")
		end
		part("Low girt", V(x, y + 6.97, z), V(11.44, 0.56, 14.76), dark, "Wood")
		panes(x + 4.98, y + 4, z + 2.55, false, 4.65, 3.15)
		panes(x, y + 4, z + 6.55, true, 6.6, 3.18)
		part("Recessed painted shutter", V(x + 5, y + 3.63, z - 3.35), V(0.23, 4.76, 3.43), pine, "WoodPlanks")
		part("Shutter brace", V(x + 5.15, y + 3.63, z - 3.35), V(0.19, 0.38, 3.52), cream, "Wood")
		local eave = 7.46
		if tall then
			part("Jettied upper floor", V(x, y + 10.08, z), V(10.8, 5.87, 14.08), "F2B65A", "Sandstone", true)
			for _, s in ipairs({ -1, 1 }) do
				panes(x + 5.46, y + 10.1, z + 3.3 * s, false, 5.52, 3.76)
				panes(x + 0.26 + 2.6 * s, y + 10.1, z + 7.05, true, 4.03, 3.75)
				part("Upper corner", V(x + 5.46, y + 10.1, z + 6.94 * s), V(0.48, 5.83, 0.56), dark, "Wood")
				beam(
					"Jetty knee",
					V(x + 4.94, y + 5.06, z + 5.9 * s),
					V(x + 6.13, y + 6.85, z + 5.9 * s),
					0.44,
					0.49,
					dark
				)
			end
			eave = 13.16
		end
		hip(x, y + eave, z, 13.62, 16.4, col, shadow)
		part("Brick stove pipe", V(x - 2.86, y + eave + 3.73, z - 3.75), V(2.3, 6.9, 2.23), "8C4D3B", "Brick", true)
		part("Crown brick", V(x - 2.86, y + eave + 7.09, z - 3.75), V(2.8, 0.58, 2.78), cream, "Sandstone")
	end
	group("Juniper chalet")
	cottage(-131.1, 23, -21, "2C8078", "23595B", "BA693F", true)
	group("Blue kiln")
	cottage(-167.5, 51, -24.5, "3A6C9A", "29475C", "E7AA55", false)

	group("Cinnamon windmill")
	local x, y, z = -167.5, 51, 4
	-- Open four-way undercroft; the safe upper loop goes through or around it.
	for _, i in ipairs({ -1, 1 }) do
		for _, j in ipairs({ -1, 1 }) do
			local xx, zz = x + i * 6.36, z + j * 6.36
			part("Masonry pedestal", V(xx, y + 0.96, zz), V(2.64, 1.98, 2.64), stone, "Cobblestone", true)
			part("Cut support", V(xx, y + 5.22, zz), V(1.69, 6.68, 1.69), cream, "Sandstone", true)
			part("Windmill capital", V(xx, y + 8.21, zz), V(2.67, 0.98, 2.67), oak, "Wood", true)
			beam("Diagonal porch brace", V(xx, y + 5.52, zz), V(xx, y + 8.45, zz - 3 * j), 0.61, 0.57, dark)
		end
	end
	part("Overhead mill floor", V(x, y + 9, z), V(16.17, 0.98, 16.17), dark, "WoodPlanks", true)
	part("Apricot plaster mill", V(x, y + 15.5, z), V(14.45, 12.05, 14.45), "D48647", "Sandstone", true)
	for _, s in ipairs({ -1, 1 }) do
		part("Tall corner timber", V(x + 7.23, y + 15.5, z + s * 7.07), V(0.61, 12.12, 0.6), dark, "Wood")
		part("Tall corner timber", V(x - 7.05, y + 15.5, z + s * 7.07), V(0.61, 12.12, 0.6), dark, "Wood")
		panes(x + 7.28, y + 13.1, z + 3.51 * s, false, 4.8, 4.37)
		panes(x + s * 3.4, y + 15.62, z + 7.24, true, 4.55, 7.42)
	end
	part("Upper windmill lintel", V(x, y + 21.48, z), V(16, 1, 16), dark, "Wood", true)
	for i = 0, 6 do
		local d = 18 * math.sqrt(1 - (i / 7) ^ 2)
		disk(
			"Rose clay cupola",
			x,
			y + 22.62 + i * 1.02,
			z,
			d,
			1.14,
			i % 3 == 0 and "9C3937" or "BD4738",
			"Slate",
			true
		)
	end
	disk("Brass neck", x, y + 29.44, z, 2.45, 1.58, amber, "Metal")
	disk("Brass finial", x, y + 30.58, z, 0.89, 1.21, amber, "Metal")
	local center = V(-157.48, 70, 4)
	part("Iron axle", center - V(1.24, 0, 0), V(4.27, 1.16, 1.16), dark, "Metal", false).Shape = Enum.PartType.Cylinder
	part("Bronze hub", center + V(0.36, 0, 0), V(1.27, 2.71, 2.71), "DA8D37", "Metal", false).Shape =
		Enum.PartType.Cylinder
	local function sail(name, cf, size, col, mat)
		local p = part(name, cf, size, col, mat)
		p:SetAttribute("Center", center)
		p:SetAttribute("Axis", cf:VectorToObjectSpace(V(1, 0, 0)))
		p:SetAttribute("Period", 17.5)
		p:SetAttribute("Phase", 0)
		tags:AddTag(p, "CC05Spin")
	end
	for i = 0, 3 do
		local cf = C(center) * R(math.rad(31 + i * 90), 0, 0)
		sail("Cedar spar", cf * C(0, 5.38, 0), V(0.45, 10.97, 0.43), dark, "Wood")
		sail("Canvas wing", cf * C(-0.08, 7.28, 1.34), V(0.19, 6.81, 2.47), "FFE2A4", "Fabric")
		sail("Oxide tip", cf * C(0.04, 10.11, 1.34), V(0.2, 1.16, 2.47), red, "Fabric")
		sail("Canvas hoop", cf * C(0.05, 5.06, 1.33), V(0.18, 0.18, 2.6), oak, "Wood")
	end

	group("Sun chime rest")
	-- A breezy sheltered stop with an amber bell; not a locked interaction.
	local xc, zc = -86.6, -22
	for _, i in ipairs({ -1, 1 }) do
		for _, j in ipairs({ -1, 1 }) do
			local xx, zz = xc + i * 4.6, zc + j * 4.72
			part("Roundfoot", V(xx, 2.59, zz), V(1.68, 1.25, 1.68), stone, "Limestone", true)
			part("Kiosk post", V(xx, 6.84, zz), V(0.81, 8.43, 0.81), dark, "Wood", true)
			part("Post collar", V(xx, 10.48, zz), V(1.27, 0.82, 1.27), amber, "Wood")
		end
	end
	hip(xc, 11.12, zc, 13.7, 13.7, "AF4543", "7D3737")
	local bellPivot = V(xc, 10.8, zc)
	for i = 0, 3 do
		local p = disk(
			"Bellflower chime",
			xc,
			10.4 - i * 0.47,
			zc,
			1.31 + i * i * 0.18,
			0.5,
			i == 3 and "C9812C" or "E9A537",
			"Metal"
		)
		p:SetAttribute("Center", bellPivot)
		p:SetAttribute("Phase", 0.17)
		p:SetAttribute("Period", 4.1)
		p:SetAttribute("Amplitude", 0.15)
		tags:AddTag(p, "CC05Sway")
	end
	part("Long bench", V(xc - 3.73, 3.1, zc), V(1.8, 0.55, 7.37), oak, "Wood", true)
	for _, s in ipairs({ -1, 1 }) do
		part("Bench foot", V(xc - 3.73, 2.44, zc + s * 2.77), V(1.53, 0.9, 0.66), dark, "Wood", true)
	end
	assert(count <= 400, "Village over budget: " .. count)
	model:SetAttribute("CC05PartCount", count)
	model.Parent = parent
	return model
end
