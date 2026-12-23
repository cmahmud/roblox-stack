-- The Oldbound Pair / Build 06. Run once in Edit, not a runtime generator.
-- Portals remain open; only the stair slabs and the static bridge carry the avatar.
return function(parent)
	local V, C, A, rgb, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB, Enum.Material
	local tag = game:GetService("CollectionService")
	local http = game:GetService("HttpService")
	local ex, ez = V(4, 0, 1).Unit, V(-1, 0, 4).Unit
	local yAxis = V(0, 1, 0)
	local root = Instance.new("Model")
	root.Name = "Oldbound Pair"
	root.Parent = parent
	local count, moving = 0, 0
	local bark, furrow, sunwood = rgb(104, 61, 47), rgb(68, 41, 37), rgb(138, 77, 49)
	local grain, rail, step = rgb(139, 85, 57), rgb(78, 51, 39), rgb(182, 122, 75)
	local green = { rgb(25, 78, 66), rgb(28, 104, 78), rgb(56, 130, 85), rgb(77, 154, 91), rgb(45, 115, 104) }
	local stars = rgb(255, 196, 86)
	local function part(group, name, cf, size, col, mat, solid)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = solid == true
		p.CanQuery = p.CanCollide
		p.CanTouch = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Material = mat or M.Wood
		p.Color = col
		p.Size = size
		p.CFrame = cf
		p.Parent = group
		count += 1
		return p
	end
	local function beam(group, name, a, b, width, h, col, mat, solid)
		local up = if math.abs((a - b).Unit.Y) > 0.995 then ex else yAxis
		return part(
			group,
			name,
			CFrame.lookAt((a + b) * 0.5, b, up),
			V(width, h, (b - a).Magnitude + 0.09),
			col,
			mat,
			solid
		)
	end
	local function tread(group, name, a, b, width, h, col, mat)
		local p = part(
			group,
			name,
			CFrame.lookAt((a + b) * 0.5, b) * C(0, -h * 0.5, 0),
			V(width, h, (b - a).Magnitude + 0.16),
			col,
			mat,
			true
		)
		p:SetAttribute("FloorA", a)
		p:SetAttribute("FloorB", b)
		return p
	end
	local function sway(p, pivot, amp, phase)
		p:SetAttribute("Center", pivot)
		p:SetAttribute("Period", 6.2)
		p:SetAttribute("Phase", phase or 0)
		p:SetAttribute("Amplitude", amp)
		tag:AddTag(p, "CC05Sway")
		moving += 1
	end
	local function glow(p, phase)
		p:SetAttribute("Radius", 0.63)
		p:SetAttribute("Period", 4.8)
		p:SetAttribute("Phase", phase)
		tag:AddTag(p, "CC05Glow")
		moving += 1
	end
	local function light(p, r, brightness)
		local l = Instance.new("PointLight")
		l.Color = rgb(255, 181, 103)
		l.Range = r
		l.Brightness = brightness
		l.Shadows = false
		l.Parent = p
	end
	local function mark(list, p)
		table.insert(list, { math.round(p.X * 100) / 100, math.round(p.Y * 100) / 100, math.round(p.Z * 100) / 100 })
	end
	local bridgeEnds, landings, route = {}, {}, {}
	local rise = {
		{ -9.5, 15, -9.5 },
		{ -9.5, 20, 9.5 },
		{ 9.5, 25, 9.5 },
		{ 9.5, 30, -9.5 },
		{ -9.5, 35, -9.5 },
		{ -9.5, 40, 9.5 },
		{ 9.5, 45, 9.5 },
		{ 9.5, 50, -9.5 },
	}
	for t = 1, 2 do
		local west = t == 1
		local sign = if west then 1 else -1
		local center = if west then V(-48, 0, 344) else V(48, 0, 368)
		local group = Instance.new("Model")
		group.Name = if west then "Bellwood · Kettle Room" else "Larchmother · Survey Loft"
		group.Parent = root
		local Q = CFrame.fromMatrix(center, ex, yAxis, ez)
		local function pos(x, y, z)
			return center + ex * (x * sign) + ez * z + yAxis * y
		end
		local function box(name, x, y, z, w, h, d, col, mat, solid, yaw)
			return part(group, name, Q * C(x * sign, y, z) * A(0, (yaw or 0) * sign, 0), V(w, h, d), col, mat, solid)
		end
		local function limb(name, x, y, z, xx, yy, zz, w, h, color, solid)
			return beam(group, name, pos(x, y, z), pos(xx, yy, zz), w, h, color, M.Wood, solid)
		end
		local routeName = if west then "West" else "East"
		local routeList = {}
		route[routeName] = routeList
		local path = if west
			then { V(-52, 15, 316), pos(-9.5, 15, -23), pos(-9.5, 15, -9.5) }
			else {
				V(57, 16.4, 304),
				V(59.45, 16.4, 309.6),
				V(64, 15, 320),
				pos(-9.5, 15, -28),
				pos(-9.5, 15, -9.5),
			}
		for i, p in path do
			if i == #path then
				break
			end
			mark(routeList, p)
			local q = path[i + 1]
			tread(group, "Rootwalk", p, q, 8, 2.4, rgb(102, 119, 65), M.Grass)
			local n = math.floor((q - p).Magnitude / 3.6)
			for j = 1, n do
				local spot = p:Lerp(q, j / (n + 1))
				local stone = part(
					group,
					"Old round paver",
					C(spot + V((j % 2 - 0.5) * 0.68, 0.085, 0)) * A(0, 0, math.pi / 2),
					V(0.19, 2.25, 1.78),
					rgb(188, 147, 105),
					M.Cobblestone,
					false
				)
				stone.Shape = Enum.PartType.Cylinder
			end
		end
		-- The interior, cut through a square-fluted trunk. Three openings per tree:
		-- ground, outward elbow, and crown walk. No center pole in the stairwell.
		box("Heartwood stump", 0, 11.9, 0, 32.2, 6.2, 32.2, grain, M.Wood, true)
		local cap = if west then 71 else 77
		local function wall(axis, side, lo, hi, base, top)
			local a = (lo + hi) / 2
			if axis == "z" then
				box("Trunk", a, (base + top) / 2, side * 17, hi - lo, top - base, 3, bark, M.Wood, true)
			else
				box("Trunk", side * 17, (base + top) / 2, a, 3, top - base, hi - lo, bark, M.Wood, true)
			end
		end
		wall("z", 1, -14, 14, 9, cap)
		for _, spec in { { "z", -1, 15 }, { "x", -1, 35 }, { "x", 1, 50 } } do
			local axis, side, h = table.unpack(spec)
			wall(axis, side, -5, 14, 9, cap)
			wall(axis, side, -14, -5, 9, h - 0.15)
			wall(axis, side, -14, -5, h + 10, cap)
			local function frame(name, u, y, width, ht, col)
				if axis == "z" then
					return box(name, u, y, side * 18.58, width, ht, 1, col)
				else
					return box(name, side * 18.58, y, u, 1, ht, width, col)
				end
			end
			for _, u in { -13.9, -5.1 } do
				frame("Portal post", u, h + 4.8, 0.65, 9.8, rail)
			end
			frame("Lintel", -9.5, h + 9.8, 10.9, 1.2, grain)
			frame("Brass lintel band", -9.5, h + 9.85, 2.1, 1.36, stars).Material = M.Metal
			local lamp = frame("Amber doorway", -9.5, h + 8.75, 1.24, 1.14, stars)
			lamp.Material = M.Neon
			light(lamp, 12, 1)
		end
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				box(
					"Chamfer",
					sx * 15.1,
					(cap + 9) / 2,
					sz * 15.1,
					7,
					cap - 9,
					3.8,
					sunwood,
					M.Wood,
					true,
					sx * sz * math.pi / 4
				)
				limb("Bark ridge", sx * 16.5, 12, sz * 16.5, sx * 16.4, cap - 4, sz * 15.5, 3.2, 3.6, furrow)
			end
		end
		for i, data in
			{ { -4, -18.7 }, { 3.2, -18.3 }, { 9, -18.5 }, { -18.8, 4 }, { 18.65, 7.8 }, { -6.5, 18.4 }, { 8.5, 18.6 } }
		do
			local x, z = data[1], data[2]
			local vertical = math.abs(x) > 17
			local high = cap - (i * 7) % 19
			box(
				"Fluted bark",
				x,
				(high + 10) / 2,
				z,
				if vertical then 2.5 else 3.5,
				high - 10,
				if vertical then 3.5 else 2.5,
				if i % 2 == 0 then sunwood else furrow
			)
		end
		for i, v in
			{
				{ -16, 2, -35, 5 },
				{ -12, 15, -29, 28 },
				{ 4, 17, 9, 33 },
				{ 15, 13, 29, 21 },
				{ 17, -3, 33, -12 },
				{
					7,
					-17,
					17,
					-31,
				},
			}
		do
			local x, z, x2, z2 = table.unpack(v)
			local xm, zm = x * 0.64 + x2 * 0.36, z * 0.64 + z2 * 0.36
			limb("Buttress", x, 30 + (i % 3) * 3, z, xm, 17, zm, 7, 6, i % 2 == 0 and sunwood or bark, true)
			limb("Root", xm, 17, zm, x2, 12, z2, 5.7, 5, i % 2 == 0 and bark or furrow, true)
			box(
				"Moss saddle",
				xm * 0.6 + x2 * 0.4,
				17.8,
				zm * 0.6 + z2 * 0.4,
				6.3,
				1.85,
				5,
				green[2 + i % 3],
				M.Grass,
				false,
				i * 0.75
			)
		end
		-- Continuous playable sloped steps with visible timber risers. Stairs alternate
		-- with flat corner landings so there are no invisible collision wedges.
		for i, q in rise do
			local x, y, z = table.unpack(q)
			local p = pos(x, y, z)
			mark(routeList, p)
			local pad = box("Turn " .. i, x, y - 0.55, z, 7.1, 1.1, 7.1, step, M.WoodPlanks, true)
			pad:SetAttribute("Floor", p)
			if i > 1 then
				local a = pos(table.unpack(rise[i - 1]))
				local d = (p - a) * V(1, 0, 1)
				d = d.Unit
				local s, f = a + d * 3.5, p - d * 3.5
				tread(group, "Heartwood climb " .. (i - 1), s, f, 7.1, 1.12, grain, M.WoodPlanks)
				local stair = CFrame.lookAt((s + f) / 2, f)
				for j = -2, 2 do
					part(group, "Step lip", stair * C(0, 0.015, j * 2.55), V(7.06, 0.12, 0.42), step, M.Wood, false)
				end
				local inside = -(s + f - 2 * center) * V(1, 0, 1)
				inside = inside.Unit * 3.42
				beam(
					group,
					"Inner banister",
					s + inside + yAxis * 2.4,
					f + inside + yAxis * 2.4,
					0.39,
					0.46,
					step,
					M.Wood,
					true
				)
				beam(
					group,
					"Carved newel",
					s + inside - yAxis * 0.35,
					s + inside + yAxis * 2.56,
					0.53,
					0.53,
					rail,
					M.Wood,
					true
				)
			end
		end
		box("Hollow ceiling", 0, cap - 1, 0, 32, 3, 32, furrow, M.Wood, true)
		limb("Lantern cord", 0, cap - 1, 0, 0, 21, 0.02, 0.25, 0.25, rail)
		for _, h in { 21, 38, 55 } do
			box("Lantern hat", 0, h + 1.6, 0, 3.6, 0.56, 3.6, rail, M.Wood, false, 0.62)
			light(box("Hearthlight", 0, h, 0, 2.4, 2.9, 2.4, stars, M.Neon, false, 0.62), 23, 1.7)
			box("Lantern heel", 0, h - 1.6, 0, 2.8, 0.48, 2.8, rail, M.Wood, false, 0.62)
		end
		-- The outward fork is a real walk on a broad living limb, not a floating ledge.
		local outside = pos(-26, 35, -9.5)
		local lookout = pos(-42, 38, -16)
		local direction = ((lookout - outside) * V(1, 0, 1)).Unit
		local toe, crest = outside + direction * 3, lookout - direction * 5.5
		tread(group, "Sugarbark branch", pos(-12.9, 35, -9.5), outside, 7, 3.4, sunwood, M.Wood)
		tread(group, "Gnarled elbow", toe, crest, 7, 3.4, grain, M.Wood)
		limb("Branch heart", -15, 25, -8, -29, 33, -10, 6, 5, bark)
		limb("Underfork", -27, 32, -10, -43, 36, -16, 4.7, 4.2, bark)
		box("Elbow landing", -26, 34.35, -9.5, 7, 1.3, 7, grain, M.Wood, true)
		box("Owls' rest", -42, 37.25, -16, 11, 1.5, 10, step, M.WoodPlanks, true, -math.atan(6.5 / 16))
		box("Mossy bench", -45, 38.85, -15.7, 2, 1.7, 7, green[3], M.Grass, true)
		limb("Fork", -38, 36, -14, -39, 46, -9, 2.1, 1.9, bark)
		box("Sprig", -39, 47, -9, 10, 4.2, 8, green[2], M.Grass, false, 0.4)
		box("Leaf buds", -37.8, 49, -8, 7, 2.1, 6, green[4], M.Grass, false, 0.22)
		route[routeName .. "Branch"] = {}
		for _, pt in { pos(-9.5, 35, -9.5), outside, toe, crest, lookout } do
			mark(route[routeName .. "Branch"], pt)
		end
		-- Bridge landing with a roofed, furnished room on its sheltered side.
		local porch = pos(23.6, 50, -9.5)
		local stop = pos(23.6, 50, 0)
		local door = pos(23.6, 50, 6.8)
		local room = pos(23.6, 50, 13)
		for _, p in { porch, stop, door, room } do
			mark(routeList, p)
		end
		bridgeEnds[t] = pos(28, 50, 0)
		landings[t] = stop
		tread(group, "Bough", pos(12.9, 50, -9.5), porch, 7.15, 3.8, grain, M.Wood)
		box("Porch", 23.6, 49.38, -4.85, 9.1, 1.24, 18.9, step, M.WoodPlanks, true)
		box("House floor", 25.7, 49.38, 12.7, 14.1, 1.24, 16.35, grain, M.WoodPlanks, true)
		for _, z in { -10, 5.8, 17 } do
			limb("Girth brace", 15, 35, z * 0.8, 25.8, 48.45, z, 3.2, 3.25, bark)
			limb("Carrying bough", 15.6, 47.7, z * 0.82, z > 0 and 32 or 28.1, 48, z, 2.1, 2.35, rail)
		end
		limb("Balcony handrail", 27.95, 52.6, -13.3, 27.95, 52.6, -4, 0.47, 0.55, grain, true)
		for _, z in { -13.3, -4 } do
			box("Post", 27.95, 51.38, z, 0.72, 2.85, 0.72, rail, M.Wood, true)
		end
		local house = if west then rgb(172, 75, 46) else rgb(67, 121, 118)
		local roof = if west then rgb(43, 87, 77) else rgb(123, 54, 49)
		local trim = rgb(225, 171, 100)
		for _, x in { 19.5, 32 } do
			for _, z in { 5.5, 20.1 } do
				box("Corner oak", x, 54.5, z, 0.92, 9.2, 0.92, rail, M.Wood, true)
			end
			box("Sill", x, 51.55, 12.8, 0.55, 3.1, 14.4, house, M.WoodPlanks, true)
			box("Beam", x, 58.4, 12.8, 0.7, 1.35, 14.6, rail, M.Wood, true)
			box("Mullion", x, 55.4, 12.8, 0.68, 5, 0.85, trim, M.Wood, true)
		end
		box("Back", 25.75, 54.5, 20.1, 12.6, 9, 0.8, house, M.WoodPlanks, true)
		box("Door jamb", 19.9, 54.5, 5.5, 1.35, 9, 0.8, house, M.WoodPlanks, true)
		box("Leeward wall", 29.05, 54.5, 5.5, 5.9, 9, 0.8, house, M.WoodPlanks, true)
		box("Door beam", 23.36, 58.65, 5.5, 6.7, 0.85, 1.05, trim, M.Wood, true)
		for _, side in { -1, 1 } do
			local a = pos(25.75, 63.5, 12.8)
			local b = pos(25.75 + 8.4 * side, 58.7, 12.8)
			beam(group, "Shingle roof", a, b, 17.9, 1.05, roof, M.WoodPlanks, true)
			beam(group, "Eave", b - ez * 9, b + ez * 9, 0.65, 0.9, trim, M.Wood)
			beam(group, "Gable trim", a - ez * 9, b - ez * 9, 0.64, 1.22, rail, M.Wood)
		end
		box("Ridge cap", 25.75, 63.55, 12.8, 1.3, 0.89, 18.9, rail, M.Wood)
		for _, z in { 5.55, 20.05 } do
			for k = 1, 3 do
				box("Gable", 25.75, 58.45 + k * 1.23, z, 13.6 - 3.3 * k, 1.4, 0.6, house, M.WoodPlanks, true)
			end
		end
		box("Window bench", 30.4, 50.86, 13.55, 2.2, 1.72, 8, step, M.Wood, true)
		box(
			"Plaid cushion",
			30.3,
			51.87,
			14.8,
			2.05,
			0.43,
			4.8,
			if west then rgb(164, 57, 40) else rgb(31, 82, 84),
			M.Fabric
		)
		box("Slab desk", 25.65, 52.65, 18.23, 8.2, 0.58, 2.75, step, M.Wood, true)
		for _, x in { 22.45, 28.85 } do
			box("Trestle", x, 51.25, 18.3, 0.62, 2.5, 2.21, rail, M.Wood, true)
		end
		box(
			"Door rug",
			24.25,
			50.04,
			11.7,
			5.68,
			0.08,
			7.65,
			if west then rgb(40, 111, 107) else rgb(178, 79, 52),
			M.Fabric
		)
		if west then
			box("Camp stove", 27.52, 53.42, 18.1, 2.35, 1, 1.94, furrow, M.Metal)
			box("Kettle", 27.52, 54.42, 18.12, 1.5, 1.24, 1.46, rgb(200, 113, 44), M.Metal)
			limb("Spout", 26.9, 54.2, 18.12, 26.3, 54.83, 18.12, 0.38, 0.42, sunwood)
			box("Tea tin", 23.7, 53.54, 18.12, 1, 1.16, 1, green[3], M.Metal)
		else
			box("Map", 25.6, 52.99, 18.2, 4.6, 0.13, 2, rgb(227, 183, 122), M.Fabric, false, 0.09)
			for j = 1, 3 do
				box("Logbook", 22.95, 52.78 + 0.32 * j, 18.2, 1.9, 0.32, 1.27, green[j + 1], M.Fabric, false, 0.13 * j)
			end
			limb("Brass telescope", 30.4, 54, 11, 33, 55.4, 9, 0.6, 0.6, trim)
			limb("Telescope stand", 30.4, 51.5, 11, 30.4, 54.3, 11, 0.42, 0.42, rail)
		end
		box("Pendant", 25.75, 60.3, 14, 0.2, 6, 0.2, rail)
		light(box("Paper lantern", 25.75, 57, 14, 1.28, 1.74, 1.28, stars, M.Neon, false, 0.7), 17, 1.5)
		box("Shutter window", 29.09, 55.22, 5.05, 3.35, 3.55, 0.15, rgb(255, 172, 75), M.Neon)
		box("Window rail", 29.09, 55.22, 4.93, 3.65, 0.32, 0.29, rail)
		box("Window stile", 29.09, 55.22, 4.93, 0.32, 3.83, 0.29, rail)
		-- Rising boughs overlap the trunk. Unequal fans and layered stepped crowns,
		-- room for the skyline between trees. Crown tips and moths alone move.
		local rng = Random.new(51431 + t)
		for i = 1, 7 do
			local a = i * math.pi * 2 / 7 + t * 0.45
			local cx = math.cos(a)
			local cz = math.sin(a)
			local reach = rng:NextNumber(27, 37)
			local x, z = cx * reach, cz * reach
			local h = cap + 13 + rng:NextNumber(-6, 12)
			if cz > 0 and cx > 0 then
				h += 7
			end
			local elbow = pos(cx * 25, cap + 3, cz * 25)
			beam(group, "Crown limb", pos(cx * 12, cap - 8, cz * 12), elbow, 8.72, 9.6, bark, M.Wood)
			beam(group, "Crown fork", elbow, pos(x, h, z), 5.65, 5.85, if i % 2 == 0 then bark else sunwood, M.Wood)
			local angle = rng:NextNumber(-0.83, 0.83)
			box("Canopy underside", x, h, z, 28, 9.7, 24, green[1], M.Grass, false, angle)
			box("Canopy fan", x + 1, h + 5, z, 32, 8, 27, green[i % 2 + 2], M.Grass, false, angle + 0.17)
			local tip =
				box("Sunlit leaves", x - 2, h + 9, z - 1, 21, 6, 19, green[i % 3 + 3], M.Grass, false, angle - 0.26)
			sway(tip, pos(x, h, z), 0.026, i / 7)
			if i % 2 == 0 then
				for d = 1, 2 do
					local anchor = pos(x - d * 3, h - 3, z - 4)
					local vine = beam(
						group,
						"Pendant ivy",
						anchor,
						anchor + V(0, -6 - d * 3, 1.2),
						0.8,
						1,
						green[2 + d],
						M.Grass
					)
					sway(vine, anchor, 0.054, d * 0.22)
				end
			end
		end
		box("Hollow crown", 0, cap + 8, 0, 24, 22, 25, bark, M.Wood, false, 0.28)
		box("Matriarch", 0, cap + 20, 0, 42, 15, 38, green[2], M.Grass, false, -0.4)
		box("Heart crown", 3, cap + 28, 3, 35, 10, 31, green[3], M.Grass, false, 0.13)
		box("Crest", -4, cap + 34, 6, 21, 7, 22, green[4], M.Grass, false, 0.4)
		for i = 1, 4 do
			local p = pos(-12 + i * 4, 17 + i % 3, -21 - i % 2 * 3)
			glow(part(group, "Amber moth", C(p) * A(0.45, i, 0.72), V(0.29, 0.36, 0.25), stars, M.Neon), i * 0.18)
		end
	end
	local a, b = table.unpack(bridgeEnds)
	local function point(i)
		local t = i / 10
		return a:Lerp(b, t) - yAxis * (14 * t * (1 - t))
	end
	local line = {}
	route.Span = line
	mark(line, landings[1])
	mark(line, a)
	for i = 0, 10 do
		local p = point(i)
		if i > 0 then
			tread(
				root,
				"Suspended plank " .. i,
				point(i - 1),
				p,
				7.6,
				0.92,
				if i % 2 == 0 then step else grain,
				M.WoodPlanks
			)
			mark(line, p)
		end
		for _, side in { -1, 1 } do
			local edge = ez * (3.54 * side)
			if i % 2 == 0 then
				local height = (i == 0 or i == 10) and 6 or 3.67
				beam(
					root,
					"Bridge stanchion",
					p + edge - yAxis * 0.93,
					p + edge + yAxis * height,
					0.56,
					0.56,
					rail,
					M.Wood,
					true
				)
				if height > 5 then
					local peg = p + edge + yAxis * height
					local orb = part(root, "Pendant beacon", C(peg + yAxis * 0.61), V(1.12, 1.36, 1.12), stars, M.Neon)
					sway(orb, peg, 0.11, 0)
				end
			end
			if i > 0 then
				local q = point(i - 1)
				local rope = beam(
					root,
					"Swinging handrope",
					q + edge + yAxis * 3.2,
					p + edge + yAxis * 3.2,
					0.27,
					0.27,
					rgb(217, 167, 103),
					M.Fabric
				)
				sway(rope, V(0, 46.5, 356), 0.014, 0.1)
				if i % 2 == 0 then
					beam(
						root,
						"Load cable",
						point(i - 2) + edge - yAxis * 0.75,
						p + edge - yAxis * 0.75,
						0.45,
						0.5,
						rail,
						M.Fabric
					)
				end
			end
		end
	end
	mark(line, landings[2])
	for k, v in route do
		root:SetAttribute("Route" .. k, http:JSONEncode(v))
	end
	root:SetAttribute("PartCount", count)
	root:SetAttribute("Animated", moving)
	return {
		parts = count,
		moving = moving,
		routeKeys = "West / East / WestBranch / EastBranch / Span",
		bridgeFloor = 46.5,
	}
end
