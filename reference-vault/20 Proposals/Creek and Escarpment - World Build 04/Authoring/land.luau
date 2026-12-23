-- Build 04 / Knuckle Creek. Edit-time only. No imported library, mesh, runtime
-- geometry, hidden colliders, overlap with another build or world boundary planes.
-- Negative Z = headwater. All distances original working dimensions in studs.
local W = workspace
assert(
	game.PlaceId == 0 and game.GameId == 0 and not game:GetService("RunService"):IsRunning(),
	"Requires stopped local place"
)
assert(W:GetAttribute("CCWorldBuild") == 4, "Requires fresh Build04 branch")
local stamp = "CC04Land"
local old = W:FindFirstChild(stamp)
assert(not old or old:GetAttribute("LocalField") == "Knuckle04", "Name collision")
local body = Instance.new("Folder")
body.Name = stamp
body:SetAttribute("LocalField", "Knuckle04")
local group
local function layer(n)
	group = Instance.new("Folder")
	group.Name = n
	group.Parent = body
end
local V, C, A, P, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB, Enum.Material
local sin, cos, rad = math.sin, math.cos, math.rad
local rng = Random.new(20170504)
local function r(a, b)
	return rng:NextNumber(a, b)
end
local function pick(t)
	return t[rng:NextInteger(1, #t)]
end
local grass = { P(61, 121, 46), P(57, 112, 47), P(66, 124, 46), P(60, 118, 50) }
local soil = { P(144, 77, 46), P(156, 86, 55), P(135, 72, 49), P(147, 78, 48) }
local rock = { P(120, 94, 77), P(140, 113, 94), P(117, 100, 92), P(131, 104, 82) }
local slate = { P(146, 128, 98), P(117, 105, 83), P(177, 150, 111), P(136, 120, 95) }
local stone = { P(242, 155, 100), P(220, 135, 87), P(232, 152, 99), P(252, 177, 115) }
local wood, oak, bark = P(145, 80, 45), P(179, 117, 65), P(98, 64, 43)
local nPart, solids = 0, 0
local function put(n, s, cf, c, m, solid, kind)
	local p = Instance.new(kind or "Part")
	p.Name = n
	p.Anchored = true
	p.Size = s
	p.CFrame = cf
	p.Color = c
	p.Material = m or M.SmoothPlastic
	p.CanCollide = solid == true
	p.CanQuery = p.CanCollide
	p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CastShadow = solid == true or s.X + s.Y + s.Z > 3.2
	p.Parent = group
	nPart += 1
	if solid then
		solids += 1
	end
	return p
end
local function disc(n, x, y, z, h, d, c, m)
	local p = put(n, V(h, d, d), C(x, y, z) * A(0, 0, math.pi * 0.5), c, m, false)
	p.Shape = Enum.PartType.Cylinder
	return p
end
local function slab(n, x1, x2, z1, z2, base, y, c, m, solid)
	assert(y > base and x2 > x1 and z2 > z1, n)
	return put(n, V(x2 - x1, y - base, z2 - z1), C((x1 + x2) / 2, (y + base) / 2, (z1 + z2) / 2), c, m, solid ~= false)
end
local function bench(n, x1, x2, z1, z2, y, b, cap)
	local g = cap or pick(grass)
	slab(n .. " bank", x1, x2, z1, z2, b or -6, y - 0.63, pick(soil), M.Ground)
	slab(n .. " turf", x1 - 0.035, x2 + 0.035, z1 - 0.035, z2 + 0.035, y - 0.67, y, g, M.Grass)
end
local function ramp(n, a, b, width, thickness, color, mat, solid)
	local delta = b - a
	local cf = CFrame.lookAt((a + b) / 2, b)
	return put(n, V(width, thickness, delta.Magnitude + 0.17), cf * C(0, -thickness / 2, 0), color, mat, solid)
end
local function tilted(n, x, z, w, d, y, b, yaw)
	local base = C(x, 0, z) * A(0, rad(yaw), 0)
	put(n .. " cut", V(w, y - b - 0.55, d), base * C(0, (y + b - 0.55) / 2, 0), pick(soil), M.Ground, true)
	put(n .. " crown", V(w + 0.12, 0.59, d + 0.12), base * C(0, y - 0.295, 0), pick(grass), M.Grass, true)
end
local function pebble(x, y, z, scale)
	local o = r(0, math.pi)
	disc("Clay roadstone", x, y + 0.037, z, 0.108, scale, pick(stone), M.Cobblestone)
	if r(0, 1) > 0.21 then
		disc(
			"Chipped edge",
			x + cos(o) * scale * 0.86,
			y + 0.024,
			z + sin(o) * scale * 0.86,
			0.088,
			scale * r(0.23, 0.47),
			pick(stone),
			M.Pebble
		)
	end
end
local function trail(points, y)
	local rem = 0.6
	for i = 2, #points do
		local x, z = points[i - 1][1], points[i - 1][2]
		local dx, dz = points[i][1] - x, points[i][2] - z
		local len = math.sqrt(dx * dx + dz * dz)
		while rem < len do
			local side = r(-0.94, 0.94)
			pebble(x + (dx * rem - dz * side) / len, y, z + (dz * rem + dx * side) / len, r(1.15, 2.38))
			rem += r(2.0, 3.19)
		end
		rem -= len
	end
end
layer("01 • Meadow and headwater")
-- Entire valley floor and creek bed are reachable, even when leaving the marked
-- road or walking off a ford. Water occupies only the narrow thalweg.
slab("Creek gravel", -125, 125, -108, 119, -13, -1.22, P(123, 125, 95), M.Pebble)
for _, side in { -1, 1 } do
	local function shelf(n, a, b, z1, z2, y, base, cap)
		bench(n, side < 0 and -b or a, side < 0 and -a or b, z1, z2, y, base, cap)
	end
	shelf("Village sward", 8, 73, -43, 72, 1, -6, side < 0 and grass[1] or grass[4])
	shelf("Passage", 8, 22, -63, -43, 0.99)
	shelf("Gallery foot", 22, 70, -69, -43, 17)
	shelf("Cress bed", 12, 22, -80, -63, 0.94)
	shelf("Behind falls", 22, 32, -80, -69, 1)
	shelf("River bend", 12, 74, 72, 91, 0.98)
	shelf("Rough bank", 8, 12, 72, 76, 0.92)
	shelf("Gorge foot", 9, 12, 76, 86, 0.83)
	-- Low grass shelves wash down to water; short fourths articulate a crooked edge.
	for _, q in
		{
			{ -63, -54, 6.8 },
			{ -40, -32, 6.9 },
			{ -32, -25, 5.8 },
			{ -25, -17, 6.55 },
			{ -17, -12, 7.33 },
			{ -6, -2, 7.05 },
			{ 9, 15, 5.7 },
			{ 15, 19, 6.8 },
			{ 45, 52, 7 },
			{ 52, 64, 6.12 },
			{ 64, 72, 7.3 },
		}
	do
		local z1, z2 = q[1], q[2]
		local w = q[3] + r(-0.52, 0.4)
		shelf("Low bank", w, 8, z1, z2, r(0.13, 0.57))
	end
	for _, z in { -59, -36, -21, -9, 7, 18, 47, 60, 69 } do
		local x = side * r(4.6, 6.6)
		put(
			"Riffle",
			V(r(1.8, 3), 1.53, r(2, 4)),
			C(x, -0.46, z + r(-0.6, 0.6)) * A(r(-0.15, 0.19), r(0, 3), r(-0.16, 0.15)),
			pick(slate),
			M.Slate,
			true
		)
	end
end
-- A third, informal crossing. Tops differ by under a quarter stud, no hidden ramp.
for _, q in
	{
		{ -7.8, 3.14, 0.88, 4.7, -4 },
		{ -4.26, 2.8, 0.73, 4.3, 6 },
		{ -0.62, 3.38, 0.56, 4.31, -7 },
		{ 3.12, 3.05, 0.70, 4.34, 2 },
		{ 6.96, 2.95, 0.86, 4.83, 7 },
	}
do
	put("Ford block", V(q[4], 2.44, 5.46), C(q[1], q[3] - 1.22, q[2]) * A(0, rad(q[5]), 0), pick(slate), M.Slate, true)
end
trail({ { -19, -39 }, { -17, -32 }, { -18, -18 }, { -22, -9 }, { -18, 3 }, { -17, 17 }, { -20, 21 } }, 1)
trail({ { -18, 35 }, { -21, 44 }, { -17, 51 }, { -17, 61 }, { -23, 71 }, { -19, 77 } }, 1)
trail({ { 19, -38 }, { 17, -28 }, { 21, -14 }, { 18, 3 }, { 22, 13 }, { 19, 22 } }, 1)
trail({ { 20, 34 }, { 16, 42 }, { 19, 51 }, { 15, 60 }, { 20, 70 }, { 19, 77 } }, 1)
for _, k in { -1, 1 } do
	trail({ { 18 * k, 3 }, { 12 * k, 2.3 }, { 10 * k, 3 } }, 1)
	trail({ { 18 * k, -7 }, { 28 * k, -10 }, { 37 * k, -12 }, { 38 * k, -15 } }, 1)
end
-- Two big flanks with the covered crossing reaching both. An open path behind
-- the curtain at eye level, not a teleport or an unlocked scripted event.
slab("North split wall", -25, 25, -96, -88, -7, 39.4, rock[1], M.Rock)
bench("Spray path", -22, 22, -88, -80, 1)
for _, k in { -1, 1 } do
	local x = k * 26.5
	put("Spillway cheek", V(25, 43, 14), C(x, 15.2, -84.0), rock[2], M.Rock, true)
	put("Upper notch", V(13, 32, 5.7), C(k * 14, 26, -80.2) * A(0, rad(-13 * k), 0), rock[4], M.Rock, true)
	put("Side ledge", V(6.4, 2, 9), C(k * 10.7, 7.75, -83.7), rock[2], M.Rock, true)
	put("Forbidding fin", V(9, 44, 12.8), C(k * 21, 23.4, -77.2) * A(0, rad(14 * k), 0), rock[1], M.Rock, true)
end
slab("Water curtain overhang", -8.3, 8.3, -88, -79, 8.05, 37.79, rock[3], M.Rock)
slab("Dark sill", -8, 8, -92, -79, 37.73, 38.03, P(84, 174, 178), M.SmoothPlastic, false)
slab("Apron path west", -15, -7.9, -88, -68, -4, 1.08, grass[2], M.Grass)
slab("Apron path east", 7.9, 15, -88, -68, -4, 1.09, grass[3], M.Grass)
trail({ { -11, -68 }, { -10, -76 }, { -6, -83 }, { 1, -84 }, { 6, -84 }, { 10, -76 }, { 10, -68 } }, 1.1)

layer("02 • Ladder village and east hillside")
-- Optional escarpment ascent. Four actual climbables, fully visible. The long
-- ramp on the other side and the round trip back down avoid a mandatory climb.
local function ladder(x, z, y)
	local climb = put("Oak rung ladder", V(2, 8, 2), C(x + 1.1, y + 4, z), oak, M.Wood, true, "TrussPart")
	for _, k in { -1, 1 } do
		put("Handhold", V(0.29, 9.04, 0.29), C(x + 1.93, y + 4.48, z + k * 1.12), wood, M.Wood, false)
	end
	for i = 1, 8 do
		put("Hewn rung", V(0.30, 0.17, 2.27), C(x + 2, y + i - 0.15, z), oak, M.Wood, false)
	end
end
for j = 0, 3 do
	local edge = -70 - j * 10
	local y = 1 + 8 * j
	local z = j % 2 == 0 and 32 or 12
	local front = (-1) ^ j
	local width = j == 3 and 15 or 10
	bench("Madder stair " .. (j + 1), edge - width, edge, 4 - j * 3, 41 + j * 1.3, y + 8)
	ladder(edge, z, y)
	if j < 3 then
		trail(
			{ { edge - 1.65, z }, { edge - 5, z - front * 4 }, { edge - 6, z - front * 14 }, { edge - 8, z - front * 20 } },
			y + 8
		)
	else
		trail({ { edge - 2, z }, { edge - 6, z - 1 }, { edge - 7, 1 }, { edge - 6, -4 } }, y + 8)
	end
end
trail({ { -44, 39 }, { -49, 36 }, { -56, 33 }, { -63, 36 }, { -68, 32 } }, 1)
bench("Ladder top", -116, -86, -14, -5, 33.02)
-- Solid terraced embankment and parallel exposed turf paths in the spirit of
-- the 03:39 path. Each is wide enough to reverse direction on the slope.
local function runbank(n, x, z0, z1, y0, y1, w)
	local f = V(x, y0, z0)
	local t = V(x, y1, z1)
	local yd = (f - t).Magnitude
	local count = math.ceil(yd / 4)
	ramp(n .. " red seam", f - V(0, 0.36, 0), t - V(0, 0.36, 0), w - 0.12, 2.9, soil[2], M.Ground, true)
	ramp(n .. " greenway", f, t, w, 0.45, grass[3], M.Grass, true)
	for i = 1, count do
		local a, b = f:Lerp(t, (i - 1) / count), f:Lerp(t, i / count)
		local h = math.min(a.Y, b.Y) - 0.66
		slab(
			n .. " buttress",
			x - w / 2 + 0.1,
			x + w / 2 - 0.1,
			math.min(a.Z, b.Z),
			math.max(a.Z, b.Z),
			-6,
			h,
			soil[2],
			M.Ground
		)
		if i % 2 == 1 then
			local m = a:Lerp(b, 0.48)
			local cf = CFrame.lookAt(m, b)
			local disk = put(
				"Inlaid cart stone",
				V(0.11, 1.5, 1.5),
				cf * C(r(-1, 1), 0.03, 0) * A(0, 0, math.pi * 0.5),
				pick(stone),
				M.Cobblestone,
				false
			)
			disk.Shape = Enum.PartType.Cylinder
		end
	end
end
runbank("West ridge", -94, -14, -47, 33, 17, 13)
bench("West headwall", -112, -69, -66, -47, 17.03)
bench("West gallery turn", -88, -68, -47, -43, 17.04)
bench("West foot", -86, -73, -47, 4, 0.97)
bench("West grass", -114, -73, 36, 92, 0.96)
bench("West shelf", -107, -88, 46, 85, 6.95)
runbank("West grove", -81, 79, 55, 1, 6.95, 10)
bench("Grove turn", -90, -75, 47, 55, 6.97)
bench("East gallery turn", 69, 107, -68, -44, 17.05)
bench("East foothill", 73, 119, -44, 95, 0.98)
runbank("Eastern ridge", 81, 59, -44, 1, 17, 12)
bench("East north bench", 87, 110, -44, -19, 18.12)
bench("East red shelf", 88, 111, -19, 9, 14.52)
bench("East sun shelf", 87, 109, 9, 27, 10.76)
bench("East orchard", 87, 110, 27, 46, 7)
bench("East apron", 87, 111, 46, 58, 4.12)
trail({ { 67, 55 }, { 76, 59 }, { 81, 59 } }, 1)
trail({ { 70, -50 }, { 79, -54 }, { 82, -46 } }, 17.05)
trail({ { -97, -50 }, { -90, -55 }, { -80, -51 }, { -69, -53 } }, 17.03)
-- South, the creek disappears into visible rock below a broad walkable natural
-- arch. The trail crosses above, but players can still wade through below.
layer("03 • Southern natural arch")
bench("Dappled foot", -92, 98, 91, 105, 1)
bench("Low gravel ledge", -9, 9, 86, 91, 0.06)
for _, s in { -1, 1 } do
	local x = s * 19.5
	put("Arch shoulder", V(17, 10, 19), C(x, 3.4, 82.8) * A(0, rad(s * 3), 0), pick(rock), M.Rock, true)
	put("Arch haunch", V(9, 6, 16), C(11 * s, 6.86, 83.26) * A(0, 0, s * 0.39), pick(rock), M.Sandstone, true)
end
put("Stone lintel", V(26, 2.28, 16), C(0, 9.09, 83.3), rock[1], M.Sandstone, true)
bench("Arch walk", -28, 28, 76, 90, 11, 8.26)
for _, s in { -1, 1 } do
	local f = V(53 * s, 1, 82)
	local t = V(28 * s, 11, 82)
	ramp("Arch climb", f, t, 11, 0.62, grass[2], M.Grass, true)
	for j = 1, 8 do
		local a, b = f:Lerp(t, (j - 1) / 8), f:Lerp(t, j / 8)
		slab("Arch spur", math.min(a.X, b.X), math.max(a.X, b.X), 76.68, 87.4, -4, a.Y - 0.18, pick(soil), M.Ground)
	end
end
trail({ { -26, 82 }, { -10, 84 }, { 4, 81 }, { 16, 80 }, { 26, 82 } }, 11)
trail({ { -22, 60 }, { -33, 64 }, { -49, 67 }, { -55, 77 }, { -54, 82 } }, 1)
trail({ { 21, 59 }, { 36, 63 }, { 51, 67 }, { 56, 77 }, { 54, 82 } }, 1)

layer("04 • Broken amphitheatre")
-- Buttresses are actual solid mountains and rim benches. No invisible collision
-- either in the basin or on flanks. Work from offsets, never mirrored rocks.
local function crag(x, z, w, d, y, yaw)
	local cf = C(x, 0, z) * A(0, rad(yaw), 0)
	local h = y * 0.78 + r(-2, 2)
	put("Old red sandstone", V(w, h + 11, d), cf * C(0, (h - 11) / 2, 0), pick(rock), M.Rock, true)
	local dx, dz = w * r(0.63, 0.97), d * r(0.62, 0.93)
	local q = cf * C(r(-0.07, 0.07) * w, 0, r(-0.09, 0.09) * d) * A(0, rad(r(-6, 6)), 0)
	put("Tilted cap", V(dx, y - h + 0.55, dz), q * C(0, (h + y - 0.55) / 2, 0), pick(rock), M.Rock, true)
	if y > 60 then
		put("Crown frost", V(dx * 0.89, 1.55, dz * 0.92), q * C(0, y + 0.67, 0), P(221, 223, 208), M.Snow, true)
	elseif y < 34 then
		put("Heather cap", V(dx + 0.05, 0.73, dz + 0.05), q * C(0, y + 0.28, 0), grass[2], M.Grass, true)
	end
end
for _, q in
	{
		{ -116, -88, 44, 51, 73, -9 },
		{ -87, -99, 36, 58, 58, -8 },
		{ -64, -96, 35, 43, 46, -7 },
		{ -44, -103, 27, 49, 64, 2 },
		{ -27, -100, 23, 47, 50, 9 },
		{ -14, -104, 16, 25, 57, -6 },
		{ 11, -109, 22, 29, 43, -3 },
		{ 26, -104, 27, 50, 60, 9 },
		{ 47, -97, 32, 48, 48, 14 },
		{ 74, -102, 48, 48, 77, -9 },
		{ 98, -92, 32, 39, 52, -7 },
		{ 127, -84, 45, 49, 67, 14 },
		{ -132, -57, 34, 39, 63, 10 },
		{ -123, -31, 32, 40, 43, -5 },
		{ -130, -3, 32, 37, 59, 0 },
		{ -137, 20, 38, 42, 62, -3 },
		{ -130, 52, 34, 41, 45, 4 },
		{ -119, 76, 31, 37, 52, 7 },
		{ -113, 98, 35, 42, 29, -6 },
		{ 122, -50, 26, 46, 52, -11 },
		{ 129, -21, 33, 43, 62, 6 },
		{ 123, 7, 26, 38, 44, -4 },
		{ 128, 27, 39, 30, 56, 7 },
		{ 126, 51, 37, 38, 27, 3 },
		{ 111, 88, 38, 47, 44, 8 },
		{ 95, 103, 43, 31, 28, -4 },
		{ -86, 117, 42, 44, 32, 8 },
		{ -56, 116, 35, 29, 39, 7 },
		{ -33, 123, 31, 35, 28, -7 },
		{ -7, 120, 44, 27, 14, 1 },
		{ 24, 124, 37, 41, 37, -6 },
		{ 56, 119, 42, 39, 25, -4 },
		{ 77, 117, 33, 42, 46, 0 },
	}
do
	crag(table.unpack(q))
end
for _, s in { -1, 1 } do
	for i = -4, 4 do
		crag(s * r(151, 164), i * 32, 46, 56, r(44, 103), r(-19, 19))
		crag(i * 31, s * r(149, 164), 52, 41, r(38, 88), r(-12, 12))
	end
end
bench("Upper grass lawn east", 31, 102, -82, -66, 17.09)
bench("Upper grass lawn west", -114, -31, -82, -66, 17.07)
-- Counter-shelves, not garden borders. Edge stone, thin grass and mineral earth.
for _, q in
	{
		{ -65, -28, 20, 20, 6, -4 },
		{ -69, -40, 24, 9, 10, 8 },
		{ -67, -15, 16, 11, 4, 19 },
		{ -66, 2, 20, 12, 3.9, -10 },
		{ -60, 55, 17, 15, 3, 4 },
		{ -65, 65, 16, 14, 4.38, 14 },
		{ 65, -30, 14, 21, 5.4, 7 },
		{ 65, -39, 18, 8, 10, -7 },
		{ 70, -15, 9, 11, 3.9, 8 },
		{ 67, 50, 11, 10, 2.7, -8 },
		{ 64, 66, 15, 13, 5.1, 12 },
		{ -62, 87, 15, 15, 4.3, 19 },
		{ 66, 91, 23, 16, 7.9, -9 },
	}
do
	tilted("Outcrop", q[1], q[2], q[3], q[4], q[5], -5, q[6])
end
layer("05 • Bluff flora")
local foliage = {
	{ P(45, 136, 96), P(59, 158, 113), P(33, 99, 77) },
	{ P(218, 133, 43), P(239, 167, 59), P(184, 91, 35) },
	{ P(171, 47, 99), P(202, 60, 118), P(129, 48, 82) },
	{ P(35, 94, 140), P(66, 132, 169), P(41, 73, 125) },
	{ P(71, 135, 53), P(105, 153, 59), P(56, 97, 46) },
}
local function tree(x, y, z, h, pal)
	local function L(a, b, w, col)
		put("Fork", V(w, w, (b - a).Magnitude + 0.2), CFrame.lookAt((a + b) / 2, b), col, M.Wood, false)
	end
	local function cap(v, scale)
		local f = scale * h
		local a = r(0, math.pi)
		for i = 1, 3 do
			local m = ({ 0.82, 1, 0.67 })[i]
			local k = ({ -0.055, 0.022, 0.1 })[i]
			put(
				"Paper leaves",
				V(f * m, f * 0.27, f * m * 0.79),
				C(v) * C(0, f * k, 0) * A(r(-0.09, 0.09), a + i * 0.64, r(-0.06, 0.06)),
				pal[({ 3, 1, 2 })[i]],
				M.Grass,
				false
			)
		end
	end
	local trunk = V(x, y - 0.16, z)
	local fork = trunk + V(r(-0.7, 0.7), h * 0.46, r(-0.5, 0.5))
	L(trunk, fork, h * 0.095, bark)
	local yaw = r(0, math.pi)
	for i = 1, 3 do
		local t = yaw + i * math.pi * 2 / 3
		local p = fork + V(h * cos(t) * 0.16, r(0.1, 0.3) * h, h * sin(t) * 0.15)
		local v = p + V(cos(t) * h * 0.09, h * (i == 1 and 0.28 or 0.14), sin(t) * h * 0.09)
		L(fork, p, h * 0.057, wood)
		L(p, v, h * 0.042, wood)
		cap(v, i == 1 and 0.59 or 0.44)
	end
end
local function tuft(x, y, z, s)
	for j = 1, 5 do
		put(
			"Dry grass",
			V(0.17 * s, r(0.69, 1.31) * s, 0.2 * s),
			C(x + r(-0.44, 0.44) * s, y + s * 0.4, z + r(-0.38, 0.38) * s) * A(r(-0.44, 0.44), r(0, 3), r(-0.48, 0.48)),
			pick({ P(191, 140, 52), P(209, 168, 73), P(124, 143, 52) }),
			M.Grass,
			false
		)
	end
end
local function mossRock(x, y, z, s)
	for j = 1, 3 do
		put(
			"Lichen",
			V(r(0.65, 1) * s, r(0.5, 0.81) * s, r(0.56, 0.89) * s),
			C(x + r(-0.44, 0.44) * s, y + 0.1 * s, z + r(-0.44, 0.44) * s) * A(r(-0.3, 0.3), r(0, 3), r(-0.37, 0.36)),
			pick(slate),
			M.Slate,
			false
		)
	end
end
for _, q in
	{
		{ -71, 10, -40, 13, 1 },
		{ -68, 6, -28, 10, 2 },
		{ -67, 4, -15, 12, 1 },
		{ -65, 3.9, 2, 11, 4 },
		{ -88, 17, 38, 9, 4 },
		{ -99, 25, 3, 10, 2 },
		{ -109, 33, 33, 13, 3 },
		{ -108, 33, 6, 10, 1 },
		{ -82, 17, -62, 12, 3 },
		{ -64, 4.38, 65, 14, 3 },
		{ -60, 3, 55, 9, 5 },
		{ -81, 1, 87, 14, 4 },
		{ -95, 6.95, 70, 15, 1 },
		{ -99, 6.95, 60, 12, 2 },
		{ -62, 4.3, 87, 12, 4 },
		{ -44, 1, 93, 11, 1 },
		{ -19, 1, 97, 14, 5 },
		{ 4, 1, 100, 12, 2 },
		{ 24, 1, 98, 10, 5 },
		{ 47, 1, 93, 16, 4 },
		{ 59, 7.9, 91, 12, 1 },
		{ 82, 1, 81, 13, 5 },
		{ 97, 1, 67, 13, 1 },
		{ 98, 7, 40, 12, 5 },
		{ 94, 10.76, 22, 14, 1 },
		{ 101, 14.52, 1, 11, 4 },
		{ 94, 18.12, -31, 13, 2 },
		{ 65, 5.4, -30, 12, 3 },
		{ 65, 10, -39, 9, 1 },
		{ 66, 2.7, 50, 10, 2 },
		{ 64, 5.1, 66, 13, 5 },
		{ 70, 3.9, -15, 11, 1 },
		{ 83, 17, -60, 14, 5 },
		{ 97, 17, -50, 12, 2 },
	}
do
	tree(q[1], q[2], q[3], q[4], foliage[q[5]])
	if r(0, 1) > 0.47 then
		tuft(q[1] - 1, q[2], q[3] - 1, r(0.6, 1.17))
	end
end
for _, q in
	{
		{ -71, 9, 9 },
		{ -74, 9, 21 },
		{ -87, 17, 2 },
		{ -95, 25, 37 },
		{ -111, 33, 14 },
		{ -60, 1, 27 },
		{ 77, 1, 85 },
		{ 91, 10.76, 14 },
		{ -60, 1, 76 },
		{ -10, 1, -63 },
		{ -13, 1, -40 },
		{ 12, 1, 59 },
		{ 11, 1, -25 },
		{ -30, 1, 73 },
		{ -55, 1, 91 },
		{ 65, 1, 76 },
		{ 32, 1, 92 },
	}
do
	mossRock(q[1], q[2], q[3], r(1.76, 3.65))
	tuft(q[1] - 1.6, q[2], q[3] - 0.9, r(0.65, 1.63))
end
-- Narrow native water, one shallow connected run. The gravel remains a real
-- physical floor; these are not colliding translucent water-imitation blocks.
local T = W.Terrain
T:FillBlock(C(0, -2, 6), V(16, 4, 140), M.Water)
T:FillBlock(C(0, -2, -72), V(24, 4, 16), M.Water)
T:FillBlock(C(0, -2, 82), V(16, 4, 12), M.Water)
if old then
	old:Destroy()
end
body.Parent = W
return { parts = nPart, solids = solids, version = 4, land = stamp }
