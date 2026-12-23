-- Highwild 09 • Ashwood seam, fir snowline, Stag's Leap meltwater and two migration flyways.
-- Author once, AFTER the new landscape. Dynamic scenery never owns terrain, collision
-- on an access route, server bodies, the camera or lighting.
return function(parent)
	assert(not game:GetService("RunService"):IsRunning(), "Edit mode only")
	assert(not parent:FindFirstChild("Fir line"), "Already built")
	local V, F, A, H, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex, Enum.Material
	local rng = Random.new(9109870)
	local function random(a, b)
		return rng:NextNumber(a, b)
	end
	local stats = {
		parts = 0,
		pines = 0,
		snow = 0,
		ashes = 0,
		understory = 0,
		channel = 0,
		foam = 0,
		knuckles = 0,
		rejected = 0,
		stations = {},
	}
	local function model(o, n)
		local q = Instance.new("Model")
		q.Name = n
		q.Parent = o
		return q
	end
	local wood = model(parent, "Fir line")
	local stream = model(parent, "Stag's Leap")
	local function make(o, n, size, cf, c, m, solid, sh)
		local p = Instance.new("Part")
		p.Name = n
		p.Anchored = true
		p.CanCollide = solid == true
		p.CanQuery = solid == true
		p.CanTouch = false
		p.Material = m or M.SmoothPlastic
		p.Color = H(c)
		p.CastShadow = size.Magnitude > 3
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Shape = sh or Enum.PartType.Block
		p.Size = size
		p.CFrame = cf
		p.Parent = o
		stats.parts += 1
		return p
	end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { workspace.Terrain }
	local function ground(x, z)
		return workspace:Raycast(V(x, 580, z), V(0, -760, 0), rp)
	end

	-- Bed coordinates shared with the terrain owner. Interpolated sample points keep the
	-- high stream physically inside the graded gully rather than painting a flat blue strip.
	local anchors = { V(0, 204, -410), V(12, 182, -446), V(-7, 142, -477), V(-15, 125, -498), V(6, 100, -534) }
	local vertices = {}
	local function point(p)
		local hit = ground(p.X, p.Z)
		assert(
			hit and math.abs(hit.Position.Y - p.Y) < 14,
			("Check meltwater bed at %.1f %.1f %.1f"):format(p.X, p.Y, p.Z)
		)
		local h = hit.Position.Y
		-- Intersect terrain to hide ends. A spring emerges from and dissolves back into the snow.
		if #vertices == 0 then
			h -= 1.15
		elseif hit.Material == M.Water then
			h -= 0.62
		else
			h += 1.42
		end
		local last = vertices[#vertices]
		if last then
			h = math.min(h, last.Y - 0.14)
		end
		table.insert(vertices, V(p.X, h, p.Z))
		return hit.Material == M.Water
	end
	point(anchors[1])
	local done = false
	for j = 1, #anchors - 1 do
		local a, b = anchors[j], anchors[j + 1]
		local count = math.ceil((a - b).Magnitude / 7.8)
		for k = 1, count do
			if point(a:Lerp(b, k / count)) then
				done = true
				break
			end
		end
		if done then
			break
		end
	end
	assert(#vertices >= 16, "Channel reached water earlier than expected")
	local running = 0
	for j = 2, #vertices do
		local a, b = vertices[j - 1], vertices[j]
		local len = (a - b).Magnitude
		local cf = CFrame.lookAt((a + b) / 2, b)
		local w = 7.7 + 1.08 * math.sin(j * 0.53)
		local ch = make(
			stream,
			"Mineral run",
			V(w, 2.9, len + 0.68),
			cf * F(0, -1.45, 0),
			j % 4 == 0 and "3D95AF" or "348B9F",
			M.SmoothPlastic
		)
		ch.Transparency = 0.19
		ch.CastShadow = false
		stats.channel += 1
		-- A shallow current ribbon and a line of pearl white streaks move downhill on the same clock.
		local lane = random(-1.8, 1.8)
		local fleck = make(
			stream,
			"Whitewater",
			V(random(0.22, 0.78), 0.087, math.min(len * 0.38, 2.4)),
			cf * F(lane, 0.09, 0),
			j % 3 == 0 and "E2F9FF" or "9EE9EF"
		)
		fleck.CastShadow = false
		fleck.Transparency = 0.32
		fleck:SetAttribute("Reach", len)
		fleck:SetAttribute("Offset", running + len * 0.5)
		stats.foam += 1
		running += len
		if j % 2 == 0 or j == 3 or j == #vertices then
			for _, sign in { -1, 1 } do
				local bank = cf * V(sign * (w * 0.5 + random(0.1, 0.95)), 0, random(-1.2, 1.2))
				local h = ground(bank.X, bank.Z)
				if h and h.Material ~= M.Water and math.abs(h.Position.Y - bank.Y) < 7.1 then
					local s = random(1.2, 2.5)
					local stoneCF = F(h.Position)
						* A(0, random(-0.5, 0.5), random(-0.37, 0.37))
						* A(random(-0.42, 0.42), 0, 0)
					local p = make(
						stream,
						"Waterworn lip",
						V(1.45, 1.02, 1.66) * s,
						stoneCF,
						j % 4 == 0 and "56626C" or "6B7678",
						M.Slate
					)
					p.CastShadow = true
					stats.knuckles += 1
				end
			end
		end
	end
	stats.length = math.round(running * 10) / 10
	stats.mouth = tostring(vertices[#vertices])
	stats.nativeMouth = done

	-- Static exclusion contract: graded roads, village aprons, minecart lines & sky station.
	-- injected path guard:
	-- Highwild 09. Coordinates are absolute X, ground Y, Z. Do not duplicate local identifiers downstream.
	local rhV = Vector3.new
	local rhRoads = {
		-- 1 eastern ice escarpment upper route, toward Stag Lodge
		{
			rhV(336, 252, -205),
			rhV(365, 252, -209),
			rhV(400, 245, -253),
			rhV(392, 230, -309),
			rhV(446, 212, -364),
			rhV(493, 203, -388),
			rhV(500, 188, -446),
			rhV(468, 188, -488),
			rhV(456, 188, -540),
			rhV(315, 188, -540),
		},
		-- 2 snowy foot route, kept on south flank of railway before dropping under it
		{
			rhV(315, 188, -540),
			rhV(290, 188, -538),
			rhV(260, 174, -511),
			rhV(225, 158, -512),
			rhV(195, 144, -544),
			rhV(170, 144, -581),
			rhV(147, 144, -612),
			rhV(36, 144, -612),
		},
		-- 3 high pass hamlet to castle. Stay to south of overhead rail.
		{
			rhV(36, 144, -612),
			rhV(16, 144, -595),
			rhV(-25, 156, -583),
			rhV(-53, 168, -580),
			rhV(-87, 184, -595),
			rhV(-109, 184, -626),
			rhV(-206, 184, -626),
		},
		-- 4 western valley trail, slopes of obsidian and scoria
		{
			rhV(-206, 184, -626),
			rhV(-253, 177, -648),
			rhV(-302, 164, -648),
			rhV(-362, 140, -616),
			rhV(-404, 135, -574),
			rhV(-472, 147, -573),
			rhV(-514, 153, -605),
			rhV(-577, 140, -592),
			rhV(-600, 132, -533),
			rhV(-645, 120, -495),
			rhV(-655, 112, -430),
			rhV(-607, 108, -362),
			rhV(-547, 120, -339),
			rhV(-500, 136, -338),
			rhV(-447, 146, -300),
		},
		-- 5 Coalheart Kiln southwest gallery from den apron to cinder highway
		{
			rhV(-242, 274.5, -151),
			rhV(-252, 274, -135),
			rhV(-286, 263, -124),
			rhV(-327, 243, -130),
			rhV(-346, 226, -165),
			rhV(-379, 207, -188),
			rhV(-418, 191, -182),
			rhV(-464, 176, -199),
			rhV(-473, 160, -240),
			rhV(-447, 146, -300),
		},
		-- 6 lower highland road to Build06 Rainshadow trail. Zero reliance on vehicles/truss stops.
		{
			rhV(-155, 15.3, 239),
			rhV(-180, 16, 238),
			rhV(-220, 23, 219),
			rhV(-267, 32, 221),
			rhV(-307, 44, 185),
			rhV(-355, 55, 167),
			rhV(-411, 68, 181),
			rhV(-458, 79, 149),
			rhV(-478, 82, 108),
			rhV(-452, 80, 77),
			rhV(-460, 92, 23),
			rhV(-498, 105, -24),
			rhV(-534, 115, -59),
			rhV(-560, 123, -104),
			rhV(-555, 126, -168),
			rhV(-518, 140, -215),
			rhV(-473, 160, -240),
		},
		-- 7 river ravine south of castle. Timber crossing X−42..34 at Y176
		{
			rhV(-206, 184, -626),
			rhV(-218, 179, -588),
			rhV(-189, 162, -545),
			rhV(-147, 153, -532),
			rhV(-103, 158, -545),
			rhV(-72, 176, -518),
			rhV(-42, 176, -510),
			rhV(34, 176, -510),
			rhV(84, 161, -483),
			rhV(136, 139, -475),
			rhV(166, 135, -503),
			rhV(195, 144, -544),
		},
		-- 8 lower pass across wooded gorge to red crags
		{
			rhV(-189, 162, -545),
			rhV(-207, 140, -501),
			rhV(-259, 119, -470),
			rhV(-310, 103, -457),
			rhV(-336, 87, -422),
			rhV(-384, 92, -406),
			rhV(-403, 110, -373),
			rhV(-395, 128, -328),
			rhV(-447, 146, -300),
		},
		-- 9 through gully, climbs to the north on the lee of Pinion Wood
		{
			rhV(-310, 103, -457),
			rhV(-294, 109, -499),
			rhV(-315, 129, -553),
			rhV(-349, 130, -566),
			rhV(-362, 140, -616),
		},
		-- 10 snowy high lake route behind rail: join hamlet from north and lodge from east.
		{
			rhV(36, 144, -612),
			rhV(36, 144, -654),
			rhV(57, 146, -689),
			rhV(120, 158, -725),
			rhV(197, 160, -696),
			rhV(254, 165, -702),
			rhV(314, 179, -680),
			rhV(372, 179, -692),
			rhV(430, 188, -664),
			rhV(462, 185, -618),
			rhV(456, 188, -540),
		},
		-- 11 west vent summit lookout
		{
			rhV(-655, 112, -430),
			rhV(-688, 130, -463),
			rhV(-689, 153, -520),
			rhV(-673, 181, -582),
			rhV(-634, 201, -619),
			rhV(-579, 219, -653),
			rhV(-535, 223, -655),
		},
		-- 12 lower ravine and crossing below the river bridge
		{
			rhV(-147, 153, -532),
			rhV(-126, 134, -495),
			rhV(-91, 119, -482),
			rhV(-59, 103, -504),
			rhV(-31, 103, -543),
			rhV(-4, 101, -564),
			rhV(20, 105, -561),
			rhV(41, 113, -555),
			rhV(54, 124, -529),
			rhV(71, 139, -519),
			rhV(84, 161, -483),
		},
	}
	-- Endpoint platforms plus shoulders. [left, right, north, south, level].
	local rhPads = {
		{ 350, 418, -552, -471, 188 },
		{ 44, 141, -624, -535, 144 },
		{ -196, -88, -738, -614, 184 },
		{ 293, 337, -569, -497, 188 },
		{ 107, 186, -643, -598, 144 },
		{ -98, -56, -642, -606, 184 },
		{ -245, -203, -612, -576, 184 },
		{ -519, -477, -588, -552, 148 },
		{ 320, 352, -222, -181, 252 },
		{ -551, -518, -669, -642, 223 },
	}
	local rhTransit = {
		{ rhV(336, 252, -205), rhV(315, 188, -517) },
		{ rhV(315, 188, -552), rhV(164, 144, -624) },
		{ rhV(130, 144, -624), rhV(-78, 184, -624) },
		{ rhV(-224, 184, -594), rhV(-498, 148, -570) },
	}
	local rhRill = { rhV(0, 204, -410), rhV(12, 182, -446), rhV(-7, 142, -477), rhV(-15, 125, -498), rhV(6, 100, -534) }
	local function rhProject(x, z, a, b)
		local vx, vz = b.X - a.X, b.Z - a.Z
		local u = math.clamp(((x - a.X) * vx + (z - a.Z) * vz) / (vx * vx + vz * vz), 0, 1)
		local dx, dz = x - a.X - u * vx, z - a.Z - u * vz
		return dx * dx + dz * dz, a.Y + (b.Y - a.Y) * u, u
	end
	local function rhGap(x, z, p)
		return math.max(0, p[1] - x, x - p[2], p[3] - z, z - p[4])
	end
	local function ridgeAvoid(x, z, margin)
		local m = margin or 3
		for _, p in rhPads do
			if rhGap(x, z, p) < m + 4 then
				return true
			end
		end
		for _, r in rhRoads do
			for i = 2, #r do
				if rhProject(x, z, r[i - 1], r[i]) < (m + 9) ^ 2 then
					return true
				end
			end
		end
		for _, r in rhTransit do
			if rhProject(x, z, r[1], r[2]) < (m + 17) ^ 2 then
				return true
			end
		end
		for i = 2, #rhRill do
			if rhProject(x, z, rhRill[i - 1], rhRill[i]) < (m + 10) ^ 2 then
				return true
			end
		end
		return (x - 6) ^ 2 + (z + 534) ^ 2 < (m + 21) ^ 2 or (x + 544) ^ 2 + (z + 730) ^ 2 < (m + 52) ^ 2
	end

	local rail = { { 307, -209 }, { 315, -517 }, { 315, -552 }, { 164, -624 }, { 130, -624 }, { -78, -624 } }
	local function excluded(x, z)
		if x >= -41 and x <= 47 and z >= -560 and z <= -395 then
			return true
		end
		if
			(x >= 343 and x <= 425 and z >= -553 and z <= -464)
			or (x >= 41 and x <= 147 and z >= -625 and z <= -528)
			or (x >= -203 and x <= -81 and z >= -745 and z <= -613)
		then
			return true
		end
		for i = 2, #rail do
			local a, b = rail[i - 1], rail[i]
			local dx, dz = b[1] - a[1], b[2] - a[2]
			local s = math.clamp(((x - a[1]) * dx + (z - a[2]) * dz) / (dx * dx + dz * dz), 0, 1)
			if (x - a[1] - dx * s) ^ 2 + (z - a[2] - dz * s) ^ 2 < 34 ^ 2 then
				return true
			end
		end
		return ridgeAvoid(x, z, 10)
	end
	local occupied = {}
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	local branch = workspace:FindFirstChild("CC09 Highwild")
	local old = branch and branch:FindFirstChild("nature")
	overlap.FilterDescendantsInstances = { parent, workspace.Terrain, old }
	overlap.MaxParts = 1
	local function canGrow(x, z, r)
		if excluded(x, z) then
			return nil
		end
		for _, o in occupied do
			if (x - o[1]) ^ 2 + (z - o[2]) ^ 2 < (r + o[3]) ^ 2 then
				return nil
			end
		end
		local g = ground(x, z)
		if
			not g
			or g.Material == M.Water
			or g.Material == M.CrackedLava
			or g.Normal.Y < 0.704
			or g.Position.Y < 55
			or g.Position.Y > 343
		then
			return nil
		end
		local y = g.Position.Y
		if #workspace:GetPartBoundsInBox(F(x, y + 18, z), V(11, 37, 11), overlap) > 0 then
			return nil
		end
		table.insert(occupied, { x, z, r })
		return g.Position
	end
	local colors = {
		{ "204B4A", "32725F", "4C8860" },
		{ "183750", "226064", "419080" },
		{ "273E41", "436248", "6F8D53" },
		{ "543734", "9D4B25", "DF8D36" },
		{ "244256", "3B696E", "B7DDE0" },
		{ "193949", "305667", "DBEDE9" },
	}
	local function tip(p, r)
		p:SetAttribute("WindRoot", r)
	end
	local function pine(base, s, icy)
		stats.pines += 1
		if icy then
			stats.snow += 1
		end
		local o = model(wood, (icy and "Rime fir " or "Flame larch ") .. stats.pines)
		local cf = F(base) * A(0, random(0, math.pi), 0)
		local palette = colors[icy and rng:NextInteger(5, 6) or rng:NextInteger(1, 4)]
		make(
			o,
			"Serrated cedar",
			V(2.25 * s, 22 * s + 3.4, 2.12 * s),
			cf * F(0, 11 * s - 1.7, 0),
			"614130",
			M.Wood,
			true
		)
		-- Wedges meet on their thick edge. The upper tier crosses the lower, so even
		-- seen from below there is no hollow/floating cap or gap around the wooden stem.
		for i = 1, 2 do
			local r = (i == 1 and 8.75 or 6.75) * s
			local height = (i == 1 and 9.75 or 15) * s
			local pcf = cf * F(0, (i == 1 and 12.875 or 23.65) * s, 0) * A(0, i == 1 and 0 or 1.34, 0)
			local pivot = pcf.Position - V(0, height * 0.5, 0)
			for _, side in { 0, 1 } do
				local b = make(
					o,
					i == 1 and "Evergreen skirt" or "Wind pennon",
					V(r * 1.24, height, r),
					pcf * A(0, math.pi * side, 0) * F(0, 0, -r * 0.5),
					palette[i == 2 and 3 or 1 + side],
					M.SmoothPlastic,
					false,
					Enum.PartType.Wedge
				)
				if i == 2 then
					tip(b, pivot)
				end
			end
		end
	end
	local function snag(base, s)
		stats.ashes += 1
		local o = model(wood, "Fire-scarred snag " .. stats.ashes)
		local cf = F(base) * A(0, random(0, math.pi), 0)
		make(o, "Burned heart", V(1.85 * s, 14 * s + 2.5, 1.87 * s), cf * F(0, 7 * s - 1.25, 0), "483533", M.Wood, true)
		for _, k in { -1, 1 } do
			local branch = cf * F(0, (k == 1 and 10 or 5.4) * s, 0) * A(0.11, 0, k * 0.78) * F(0, 3.3 * s, 0)
			make(o, "Charcoal arm", V(0.98, 7.4, 1.09) * s, branch, k == 1 and "5A4032" or "322B33", M.Wood)
		end
	end
	local function herb(p, s, kind)
		local g = ground(p.X, p.Z)
		if not g or g.Material == M.Water or g.Material == M.CrackedLava or g.Normal.Y < 0.68 or excluded(p.X, p.Z) then
			return
		end
		stats.understory += 1
		local base = g.Position - V(0, 0.27, 0)
		local cf = F(base) * A(0, random(0, math.pi), 0)
		local palette = kind == "snag" and { "BC612E", "B28963", "9B3822" }
			or kind == "fir" and { "36797A", "67A597", "AFD8A4" }
			or { "347053", "509646", "94AC48" }
		for j = 1, 3 do
			local h = ({ 2.2, 3.6, 2.7 })[j] * s
			local leaf = cf * A(0.08, j * 0.68, (j - 2) * 0.67) * F(0, 0.38 * h, 0)
			local p = make(wood, "Rock sedge", V(0.78 * s, h, 0.42 * s), leaf, palette[j])
			tip(p, base)
		end
	end
	local stands = {
		-- position / cluster radius / desired count are deliberately irregular.
		{ "Ember lace", -478, -592, 60, 3, "snag" },
		{ "Cinder saddle", -423, -380, 79, 4, "snag" },
		{ "Scree ash", -522, -123, 80, 4, "snag" },
		{ "Hollow entrance", -158, -454, 67, 11, "larch" },
		{ "Dawn notch", -235, -539, 65, 11, "larch" },
		{ "Saffron turn", -64, -679, 68, 9, "larch" },
		{ "Blackneedle pass", -247, -728, 59, 7, "larch" },
		{ "Rime ford", 101, -464, 59, 10, "fir" },
		{ "Snowline", 222, -531, 78, 11, "fir" },
		{ "Pass fire", 425, -590, 70, 9, "fir" },
		{ "East rock", 497, -465, 63, 7, "fir" },
		{ "North lee", 96, -702, 62, 8, "fir" },
	}
	for _, stand in stands do
		local label, cx, cz, r, limit, kind = table.unpack(stand)
		local n = 0
		for i = 1, limit * 19 do
			if n == limit then
				break
			end
			local theta = random(0, 2 * math.pi)
			local dist = r * math.sqrt(random(0, 1))
			local x, z = cx + dist * math.cos(theta), cz + dist * math.sin(theta)
			local s = random(0.61, 1.43)
			local at = canGrow(x, z, kind == "snag" and 5 or s * 7.18)
			if at then
				n += 1
				if kind == "snag" then
					snag(at, s)
				else
					pine(at, s, kind == "fir")
				end
				if n == 1 then
					stats.stations[label] = tostring(at)
				end
				if n % 3 == 1 and stats.understory < 23 then
					herb(at + V(5.75 * math.cos(theta), 0, 5.75 * math.sin(theta)), random(0.7, 1.16), kind)
				end
			else
				stats.rejected += 1
			end
		end
	end
	-- Flyway clearance: sample a broad corridor with local terrain rays once, while in Edit.
	-- Store profiles on the module; streaming clients never have to guess mountain heights.
	local routeFolder = Instance.new("Folder")
	routeFolder.Name = "Highwild crossings"
	local routes = { { -59, -146, 146, 429 }, { 127, -186, 151, 468 } }
	for ri, entry in routes do
		local x, z, w, d = table.unpack(entry)
		local row = {}
		for i = 0, 63 do
			local a = i * math.pi / 32
			local maxY = 84
			for _, side in { -31, 0, 31 } do
				local g = ground(x + (w + side) * math.sin(a), z + (d + side) * math.cos(a))
				if g then
					maxY = math.max(maxY, g.Position.Y + 74)
				end
			end
			row[i + 1] = math.ceil(maxY)
		end
		local caps = {}
		for i = 0, 63 do
			local h = 0
			for k = -5, 5 do
				h = math.max(h, row[(i + k) % 64 + 1] - math.max(0, math.abs(k) - 1) * 31)
			end
			caps[i + 1] = h + (ri - 1) * 14
		end
		routeFolder:SetAttribute("Heights" .. ri, game:GetService("HttpService"):JSONEncode(caps))
		routeFolder:SetAttribute("Track" .. ri, table.concat(entry, ","))
	end
	routeFolder.Parent = parent
	assert(stats.parts <= 620, "Nature budget exceeded")
	return stats
end
