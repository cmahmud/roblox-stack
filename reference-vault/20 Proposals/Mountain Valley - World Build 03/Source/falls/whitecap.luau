-- Whitecap Gorge | original lakeside walk, Build 03 local branch only.
-- Edit-time construction. No scripts, remote ids, uploads, meshes, terrain cuts or gameplay.
local W = workspace
local run = game:GetService("RunService")
assert(
	run:IsStudio()
		and not run:IsRunning()
		and game.PlaceId == 0
		and game.GameId == 0
		and W:GetAttribute("CCWorldBuild") == 3,
	"Expected local Valley Build 03 Edit"
)
assert(not W:FindFirstChild("CCWorld03Falls"), "Already authored")
local old = assert(W:FindFirstChild("CCWorld02Signal"))
assert(old:GetAttribute("SignalAuthor") == "LanternSteps02")
local v, cf, rot, col = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex
local pi, m = math.pi, Enum.Material
local rock, wood, metal, grass, paint = m.Slate, m.Wood, m.Metal, m.Grass, m.SmoothPlastic
local bark, oak, fir, gold, iron, red = "49312B", "A96537", "1D5647", "DA9739", "1D3840", "9D3923"
local wall = { "536062", "47565C", "5C696A", "606E70", "4D5E62" }
local rng = Random.new(8906)
local function rand(a, b)
	return rng:NextNumber(a, b)
end
local function close(a, b)
	return math.abs(a - b) < 0.016
end
-- Existing 02 guards are continuous at two levels. Register the six affected parts
-- and a six-piece lamp. Park the wall only after replacement contact geometry exists.
local gate, lamp = {}, {}
local upper = { ["Edge guard"] = 1, ["Tenoned timber"] = 2, ["Square post"] = 1, ["Rain cap"] = 1 }
local light = {
	["Lower shoe"] = true,
	["Lamp standard"] = true,
	["Lamp foot"] = true,
	["Lamp amber lens"] = true,
	["Lantern crown"] = true,
	["Rain cap"] = true,
}
local function mark(p)
	table.insert(gate, { p, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.CastShadow })
end
for _, p in old:GetDescendants() do
	if p:IsA("Part") then
		local q = p.Position
		if close(q.X, -87.71) and close(q.Z, -91.04) and upper[p.Name] then
			assert(p.Anchored and upper[p.Name] > 0 and q.Y > 10 and q.Y < 17)
			upper[p.Name] = upper[p.Name] - 1
			mark(p)
		elseif close(q.X, -88.7) and close(q.Z, -76.375) and close(q.Y, 9.65) and p.Name == "Edge guard" then
			assert(p.CanCollide and close(p.Size.Z, 37.808))
			mark(p)
		elseif close(q.X, -85.93) and close(q.Z, -91.2) and light[p.Name] then
			assert(p.Anchored and not p.CanCollide)
			light[p.Name] = false
			table.insert(lamp, { p, p.CFrame })
		end
	end
end
assert(#gate == 6 and #lamp == 6, "Cliff-walk registration changed")
for name, left in upper do
	assert(left == 0, name)
end

local root = Instance.new("Folder")
root.Name = "CCWorld03Falls"
local function model(s)
	local g = Instance.new("Model")
	g.Name = s
	g.Parent = root
	return g
end
local bridge = model("01 | Bentwood Crossing")
local stairs = model("02 | Tern Steps and lookout")
local cave = model("03 | Underfall passage")
local ridge = model("04 | Whitecap Gorge")
local stream = model("05 | Whitecap Falls")
local trees = model("06 | Ledge firs")
local authored, solid = 0, 0
local function part(g, name, t, s, c, mat, collide, class)
	assert(s.X > 0 and s.Y > 0 and s.Z > 0, name)
	local b = Instance.new(class or "Part")
	b.Name = name
	b.Anchored = true
	b.Size = s
	b.CFrame = t
	b.Color = col(c)
	b.Material = mat or paint
	b.TopSurface = Enum.SurfaceType.Smooth
	b.BottomSurface = Enum.SurfaceType.Smooth
	b.CanCollide = collide == true
	b.CanQuery = collide == true
	b.CanTouch = false
	b.CastShadow = g ~= stream and s.X * s.Y * s.Z > 1
	b.Parent = g
	authored = authored + 1
	if b.CanCollide then
		solid = solid + 1
	end
	return b
end
local function block(g, n, x, y, z, w, h, d, c, mat, k)
	return part(g, n, cf(x, y, z), v(w, h, d), c, mat, k)
end
local function span(g, n, a, b, w, h, c, mat, k)
	local up = math.abs((b - a).Unit.Y) > 0.999 and v(0, 0, 1) or v(0, 1, 0)
	return part(g, n, CFrame.lookAt((a + b) / 2, b, up), v(w, h, (b - a).Magnitude + 0.026), c, mat, k)
end
local function floor(g, n, x1, x2, z1, z2, y, h, c, mat)
	return block(g, n, (x1 + x2) / 2, y - h / 2, (z1 + z2) / 2, x2 - x1, h, z2 - z1, c, mat, true)
end
local function hidden(q)
	q.Transparency = 1
	q.CastShadow = false
end
local function fence(g, a, b)
	-- Preserve clearance over the lower bridge. Center guard at vertical ground + 3,
	-- even on slopes: a true upright face instead of a tilted plate cutting off the landings.
	local flat = v(b.X, a.Y, b.Z)
	local divisions = math.max(1, math.ceil(math.abs(b.Y - a.Y) / 1.15))
	local height = 7.5 + math.abs(b.Y - a.Y) / divisions
	for i = 1, divisions do
		local center = a:Lerp(b, (i - 0.5) / divisions)
		hidden(
			part(
				g,
				"Rail backstop",
				CFrame.lookAt(center, center + (flat - a)) * cf(0, 3.1, 0),
				v(0.19, height, (flat - a).Magnitude / divisions + 0.085),
				iron,
				paint,
				true
			)
		)
	end
	local ct = math.ceil((flat - a).Magnitude / 5.7)
	for i = 0, ct do
		local q = a:Lerp(b, i / ct)
		block(g, "Tenoned post", q.X, q.Y + 0.75, q.Z, 0.5, 3.22, 0.5, bark, wood)
		block(g, "Post cap", q.X, q.Y + 2.44, q.Z, 0.67, 0.15, 0.67, i % 3 == 0 and gold or oak, wood)
	end
	for _, h in { 0.82, 2.13 } do
		span(
			g,
			"Hand-planed rail",
			a + v(0, h, 0),
			b + v(0, h, 0),
			0.31,
			0.29,
			h < 1 and "835135" or (g == bridge and "AA4126" or oak),
			wood
		)
	end
end
local function rim(g, x, z, xx, zz, y)
	fence(g, v(x, y, z), v(xx, y, zz))
end
local function deck(g, a, b, w)
	local length = (b - a).Magnitude
	local t = CFrame.lookAt((a + b) / 2, b)
	part(g, "Dry crossing", t * cf(0, -0.356, 0), v(w, 0.712, length + 0.075), bark, wood, true)
	local count = math.ceil(length / 1.38)
	for j = 1, count do
		part(
			g,
			"Heartwood plank",
			t * cf(0, 0.018, length * ((j - 0.5) / count - 0.5)),
			v(w + 0.15, 0.093, length / count - 0.027),
			({ "935534", "A7663C", "995E37", "995635" })[j % 4 + 1],
			wood
		)
	end
	for _, s in { -1, 1 } do
		part(g, "Edge stringer", t * cf(s * (w / 2 - 0.44), -0.74, 0), v(0.62, 0.86, length + 0.1), "5C3627", wood)
	end
end
local function lantern(g, x, y, z, on)
	block(g, "Square lamp tenon", x, y - 0.54, z, 0.87, 0.17, 0.86, iron, metal)
	local lens = block(g, "Lamp amber lens", x, y, z, 0.61, 0.92, 0.61, "FFC96C", paint)
	block(g, "Copper hat", x, y + 0.51, z, 0.99, 0.17, 0.99, fir, metal)
	block(g, "Hat pin", x, y + 0.73, z, 0.35, 0.32, 0.35, gold, metal)
	if on then
		local l = Instance.new("PointLight")
		l.Color = col("FFCB85")
		l.Brightness = 1.55
		l.Range = 15
		l.Shadows = false
		l.Parent = lens
	end
end
local y = 10.1
local crest = 12.32
local mid, high = 15.5, 24.95
hidden(block(bridge, "Bank gate retained below crossing", -88.7, 5.63, -91.225, 0.29, 7.1, 8.23, iron, paint, true))
hidden(block(bridge, "Bank gate retained along steps", -88.7, 9.65, -72.35, 0.29, 15, 29.8, iron, paint, true))
local zc = -91.04
deck(bridge, v(-87.89, y, zc), v(-103, y, zc), 8.08)
deck(bridge, v(-103, y, zc), v(-117.6, crest, zc), 8.08)
deck(bridge, v(-117.6, crest, zc), v(-132.5, y, zc), 8.08)
rim(bridge, -87.68, -94.88, -95.17, -94.88, y)
rim(bridge, -87.68, -87.21, -103, -87.21, y)
for _, z in { -94.88, -87.21 } do
	local a, b, c = v(-103, y, z), v(-117.6, crest, z), v(-132.5, y, z)
	fence(bridge, a, b)
	fence(bridge, b, c)
	for _, p in { a, b, c } do
		block(bridge, "Sheathed pier", p.X, (p.Y - 3) / 2, z, 0.9, p.Y + 2.1, 0.91, bark, wood)
		block(bridge, "Trestle band", p.X, p.Y - 2.41, z, 1.06, 0.53, 1.06, iron, metal)
	end
	span(bridge, "Bowed truss", a - v(0, 3.6, 0), b - v(0, 1.1, 0), 0.67, 0.79, oak, wood)
	span(bridge, "Bowed truss", b - v(0, 1.1, 0), c - v(0, 3.6, 0), 0.67, 0.79, oak, wood)
	for _, p in { a:Lerp(b, 0.52), b:Lerp(c, 0.48) } do
		block(bridge, "Truss key", p.X, p.Y - 1.73, z, 0.56, 2.41, 0.59, bark, wood)
	end
end

-- Lower choice: north into the gorge, southern switchback to a second level.
floor(bridge, "West landing", -140.55, -132.46, -95.09, -86.98, y, 1.02, "945F36", wood)
rim(bridge, -140.32, -95, -140.32, -87, y)
for _, x in { -140, -133 } do
	block(bridge, "Masonry bearing", x, 3.48, zc, 1.25, 11.55, 7.8, "49585B", rock)
end
local function flight(x, za, zb, base, count)
	local runStep = (zb - za) / count
	local dy = 0.45
	for i = 1, count do
		local z = za + (i - 0.5) * runStep
		block(
			stairs,
			"Tread " .. i,
			x,
			base + dy * i - 0.32,
			z,
			7.77,
			0.64,
			math.abs(runStep) + 0.008,
			i % 3 == 0 and "A76638" or "935530",
			wood,
			true
		)
	end
	for _, d in { -3.59, 3.59 } do
		local a, b = v(x + d, base, za), v(x + d, base + count * dy, zb)
		fence(stairs, a, b)
		span(stairs, "Stair stringer", a - v(0, 0.65, 0), b - v(0, 0.65, 0), 0.67, 1.04, bark, wood)
	end
end
flight(-136.5, -87, -73.2, y, 12)
floor(stairs, "Turn deck", -140.49, -124.12, -73.25, -65.15, mid, 0.89, "995B34", wood)
for j = 0, 11 do
	block(
		stairs,
		"Turn plank",
		-139.77 + j * 1.36,
		mid + 0.025,
		-69.2,
		1.328,
		0.08,
		8.05,
		j % 3 == 1 and "AF6C39" or "935330",
		wood
	)
end
rim(stairs, -140.12, -73.35, -140.12, -65.43, mid)
rim(stairs, -140.12, -65.43, -124.41, -65.43, mid)
rim(stairs, -124.41, -65.43, -124.41, -73.35, mid)
rim(stairs, -132.91, -73.25, -131.59, -73.25, mid)
flight(-128, -73.2, -98.4, mid, 21)
floor(stairs, "Upper balcony", -134, -120.8, -105.54, -98.35, high, 0.93, "865238", wood)
for j = 0, 9 do
	block(
		stairs,
		"Balcony plank",
		-133.34 + j * 1.32,
		high + 0.014,
		-101.95,
		1.282,
		0.1,
		7.22,
		j % 2 == 0 and "A05F37" or "AB6C3C",
		wood
	)
end
rim(stairs, -133.8, -98.6, -133.8, -105.26, high)
rim(stairs, -133.8, -105.26, -121.05, -105.26, high)
rim(stairs, -121.05, -105.26, -121.05, -98.6, high)
rim(stairs, -121.05, -98.6, -124.41, -98.6, high)
rim(stairs, -131.59, -98.6, -133.8, -98.6, high)
for _, row in
	{
		{ -140, -65.8, mid },
		{ -125, -65.8, mid },
		{ -140, -72.7, mid },
		{ -125, -72.7, mid },
		{ -131.59, -81, 18.3 },
		{ -124.41, -81, 18.3 },
		{ -131.59, -97.7, 24.3 },
		{ -124.41, -97.7, 24.3 },
		{ -131.59, -104.35, high },
		{ -124.41, -104.35, high },
	}
do
	local x, z, h = row[1], row[2], row[3]
	block(stairs, "Fir spar", x, h / 2 - 1, z, 0.82, h + 0.84, 0.79, bark, wood)
	block(stairs, "Stone foot", x, 1.82, z, 1.49, 5.97, 1.47, "667379", rock)
	block(stairs, "Hoop", x, h - 4.62, z, 0.95, 0.36, 0.93, iron, metal)
end
for _, x in { -131.59, -124.41 } do
	span(stairs, "High span strut", v(x, 13, -81), v(x, 20.4, -91.5), 0.63, 0.69, oak, wood)
	span(stairs, "High span strut", v(x, 16.85, -97.7), v(x, 20.4, -91.5), 0.63, 0.69, oak, wood)
end
for _, z in { -97.7, -104.35 } do
	span(stairs, "Trestle knee", v(-131.59, 18.2, z), v(-127.5, 23.8, z), 0.75, 0.69, oak, wood)
	span(stairs, "Trestle knee", v(-124.41, 18.2, z), v(-128.5, 23.8, z), 0.75, 0.69, oak, wood)
end
for _, p in { { -140.12, -65.43, mid }, { -121.05, -98.6, high }, { -133.8, -105.26, high } } do
	lantern(stairs, p[1], p[3] + 3.09, p[2], false)
end

-- A full through-cave, not a dark decal or blocked niche. Look back through
-- the wet arches. A worn handwheel and beams hint at an old wooden headrace.
floor(cave, "Wet flagstones", -140.52, -132.48, -112.82, -95.04, y, 2.27, "685F53", m.Cobblestone)
floor(cave, "Gallery floor", -140.52, -95, -120.98, -112.79, y, 2.27, "766455", m.Cobblestone)
deck(cave, v(-99, y, -112.83), v(-99, y, -95.04), 8)
for _, x in { -140.31, -132.72, -102.81, -95.19 } do
	rim(cave, x, -94.84, x, -112.97, y)
end
rim(cave, -140.31, -112.96, -140.31, -120.79, y)
rim(cave, -95.19, -112.96, -95.19, -120.79, y)
rim(cave, -140.31, -120.79, -95.19, -120.79, y)
rim(cave, -132.72, -112.97, -102.81, -112.97, y)
block(cave, "Worn causeway", -136.53, 3.04, -104.01, 7.89, 10.09, 18.12, "5F6664", rock)
block(cave, "Gallery stone plinth", -117.75, 3.1, -117, 44.88, 10, 7.98, "4F5959", rock)
block(cave, "North gallery fault", -117.5, 12.9, -126.68, 51, 32.5, 10.92, "32434D", rock, true)
block(cave, "West cut", -143.9, 14, -108, 6, 33, 29, "39474D", rock, true)
block(cave, "East cut", -90.5, 14, -116.29, 8.07, 34.5, 15.36, "465256", rock, true)
block(cave, "Undercut stone soffit", -117.7, 26.13, -121.35, 53.15, 11.02, 21.65, "38474D", rock, true)
for _, x in { -136.32, -127.41, -116.7, -106.01, -98.18 } do
	local t = cf(x, 14.53, -122.07) * rot(0.01, rand(-0.12, 0.12), rand(-0.08, 0.08))
	part(cave, "Broken plane", t, v(9.14, 20.3, 2.72), wall[rng:NextInteger(1, #wall)], rock)
end
for i = 0, 8 do
	local x = -140 + i * 5.48
	part(
		cave,
		"Limestone edge",
		cf(x, 21.16 + rand(-0.83, 0.62), -112.8) * rot(-0.1, rand(-0.19, 0.19), rand(-0.23, 0.23)),
		v(6.54, 4.11, 5.14),
		wall[i % #wall + 1],
		rock
	)
end
for _, x in { -140.16, -132.72, -122.74, -112.31, -102.81, -95.19 } do
	for _, z in { -113.22, -120.37 } do
		block(cave, "Gorge upright", x, 14.45, z, 0.81, 12.74, 0.78, "614330", wood)
		block(cave, "Iron shoe", x, 10.61, z, 1.03, 1.13, 1.03, iron, metal)
		block(cave, "Beam strap", x, 17.32, z, 0.94, 0.55, 0.91, "945927", metal)
		span(cave, "Top knee", v(x, 16.48, z), v(x, 19.49, z + (z < -116 and 2.32 or -2.32)), 0.53, 0.55, oak, wood)
	end
	block(cave, "Forebay joist", x, 19.76, -116.83, 1.09, 1.26, 8.74, bark, wood)
end
for _, x in { -132.72, -102.81 } do
	block(cave, "Bedded pier", x, 5.19, -111.9, 1.28, 16.91, 1.25, "4A565A", rock)
	block(cave, "Fissured pillar", x, 14, -111.78, 1.49, 15.42, 1.47, "5E6769", rock)
end
for _, x in { -102.33, -95.62 } do
	for _, z in { -110.75, -100.31 } do
		block(cave, "Return pier", x, 4, z, 0.72, 11.93, 0.76, bark, wood)
	end
end
for _, x in { -136.52, -117.55, -98.7 } do
	block(cave, "Drain lamp stem", x, 18.83, -116.8, 0.14, 3.61, 0.17, iron, metal)
	lantern(cave, x, 16.97, -116.8, true)
end
local function wheel()
	local o = v(-118.1, 14.57, -119.93)
	local function rimPoint(i, r)
		return o + v(math.cos(i * pi / 6) * r, math.sin(i * pi / 6) * r, 0)
	end
	for i = 0, 11 do
		span(cave, "Rim segment", rimPoint(i, 2.7), rimPoint(i + 1, 2.7), 0.42, 0.43, red, wood)
		if i % 2 == 1 then
			span(cave, "Wheel spoke", o, rimPoint(i, 2.67), 0.34, 0.34, "B4582B", wood)
		end
	end
	for _, a in { { 0.74, 0.53, 0.61, gold }, { 1.16, 0.96, 0.18, iron }, { 0.35, 0.27, 0.97, gold } } do
		local p = part(cave, "Wheel axle", cf(o + v(0, 0, a[3])) * rot(0, pi / 2, 0), v(a[2], a[1], a[1]), a[4], metal)
		p.Shape = Enum.PartType.Cylinder
	end
	block(cave, "Wheel spindle", -118.1, 14.57, -120.97, 0.61, 0.61, 2.17, oak, wood)
	block(cave, "Oxidized guide", -118.1, 14.57, -120.71, 0.39, 6.7, 0.3, "845335", metal)
end
wheel()

-- A stepped ravine formed by two different vertical shelves, not detached
-- platform islands. The crown, chute and banks bury into the host terrain.
local function cliff(x, z, w, d, b, t, angle, shade, green, tilt)
	local f = cf(x, (b + t) / 2, z) * rot(0, angle, tilt or 0)
	part(ridge, "Laminated crag", f, v(w, t - b, d), wall[shade], rock)
	if green then
		part(ridge, "Moss crown", f * cf(0, (t - b) * 0.5 + 0.22, 0), v(w + 0.22, 1.04, d + 0.19), green, grass)
	end
end
-- Southwest rock face and narrow shelf for the ascending stair.
for _, a in
	{
		{ -147.6, -72.2, 12.5, 18, -2, 10, 0.11, 3, "567B3A" },
		{ -149.7, -84, 13.6, 15.6, -3, 24.2, -0.09, 5, "528D42" },
		{ -147.9, -99.9, 12.1, 19, -3, 32.33, -0.04, 1, "649647" },
		{ -149, -111.24, 12.53, 15.9, 0, 54.89, 0.11, 2, "4D823A" },
		{ -144.18, -118.11, 8.56, 17, 22.28, 45.77, -0.22, 1, "598C41" },
		{ -144.24, -127.3, 16.44, 15.2, 0, 73.36, 0.07, 5, "46763F" },
		{ -138, -126.5, 13.84, 16.42, 25, 80, 0.18, 4, "6C9542" },
		{ -138.95, -118.54, 9.48, 11.12, 22.8, 58.62, -0.11, 3, "568340" },
		{ -136.08, -115.2, 9.38, 9.53, 23.6, 42, -0.24, 1, "578D49" },
		{ -132.7, -123.8, 7.3, 12.6, 32.1, 67.49, -0.16, 2, "4E843C" },
		{ -127.9, -130, 9.2, 9.68, 33, 83.24, -0.14, 4, nil },
		{ -120, -130, 9.66, 9.68, 33, 83.24, 0.04, 1, nil },
		{ -112.4, -130.8, 8.8, 9.68, 33, 83.24, 0.16, 2, nil },
		{ -109.1, -124.7, 6.24, 9.22, 33, 70.72, 0.03, 3, "5B8C40" },
		{ -105.31, -126, 7.24, 13.87, 25, 78.48, -0.11, 1, "709F44" },
		{ -103, -115.94, 8.19, 8.95, 25, 48.33, 0.24, 5, "569143" },
		{ -99.42, -123.6, 9.66, 13.32, 24, 55.89, -0.28, 2, "619943" },
		{ -91.47, -127, 10.83, 16.14, 6.1, 68.94, 0.19, 1, "579248" },
		{ -91.3, -115.72, 8.71, 12.77, 2, 40.81, -0.09, 3, "63943B" },
		{ -90.88, -107, 7.86, 10.77, 0, 22, -0.18, 5, "4F803E" },
	}
do
	cliff(table.unpack(a))
end
for _, a in
	{
		{ -147.7, 32.3, -108.3, 13, 21, 9, 0.17, -0.15 },
		{ -136.2, 41.5, -119.8, 9, 29, 9, 0.14, -0.04 },
		{ -105.8, 50.6, -121, 6.5, 38.2, 8, 0.16, 0.012 },
		{ -95.9, 37, -119, 11.9, 29, 9.5, 0.32, 0.087 },
		{ -91, 18.66, -107.76, 7.06, 24, 10.4, -0.14, 0.01 },
		{ -143.8, 18.2, -91.6, 6.18, 24.7, 10.3, 0.05, -0.1 },
	}
do
	part(
		ridge,
		"Glacial fracture",
		cf(a[1], a[2], a[3]) * rot(0, pi + a[7], a[8]),
		v(a[4], a[5], a[6]),
		"657277",
		rock,
		false,
		"WedgePart"
	)
end
local function cedar(x, y0, z, s, a)
	local t = cf(x, y0, z) * rot(0, a, 0)
	part(trees, "Red cedar", t * cf(0, s * 3.5, 0), v(s * 0.88, s * 7.77, s * 0.88), "65452E", wood)
	for i, c in { "245541", "327347", "599346" } do
		local r = (8.83 - i * 1.7) * s
		local f = t * cf(0, (i * 2.27 + 1.8) * s, 0) * rot(0, 0.24 * i, 0)
		part(
			trees,
			"Tapered skirt",
			f * cf(0, 0.6 * s, -r * 0.214) * rot(0, 0, 0),
			v(r, 3.4 * s, r * 0.48),
			c,
			grass,
			false,
			"WedgePart"
		)
		part(
			trees,
			"Tapered skirt",
			f * cf(0, 0.6 * s, r * 0.214) * rot(0, pi, 0),
			v(r, 3.4 * s, r * 0.48),
			c,
			grass,
			false,
			"WedgePart"
		)
	end
end
for _, a in
	{
		{ -144.82, 10.15, -73.12, 1.27, -0.45 },
		{ -146.86, 24.53, -82.9, 1.44, 0.51 },
		{ -148.2, 32.53, -98.1, 0.92, -0.76 },
		{ -148.76, 55.14, -109.1, 1.01, 0.51 },
		{ -141.1, 80.13, -127.52, 0.72, -0.61 },
		{ -139.5, 58.87, -115.23, 1.15, -0.25 },
		{ -135.2, 42.2, -113.3, 0.69, 0.42 },
		{ -103.6, 48.38, -115.9, 1.19, 0.47 },
		{ -100.3, 55.95, -122.7, 1.42, -0.69 },
		{ -91, 22.3, -106, 1.13, 0.33 },
		{ -92.2, 40.7, -115.4, 1.4, -0.13 },
		{ -106, 78.66, -126.1, 0.88, -0.81 },
	}
do
	cedar(table.unpack(a))
end

-- Silhouette cue only: the tiny public Waterfall badge suggests a russet
-- horizontal cap and dark arch openings over blue water. Original twin-span crossing.
for _, z in { -95.08, -86.97 } do
	for _, x in { -103, -117.6, -132.5 } do
		block(bridge, "Cutwater pier", x, 2.73, z, 2.52, 10.88, 1.53, "76614B", m.Brick)
		block(bridge, "Springer cap", x, 3.18, z, 3.11, 1.15, 1.99, "BD925D", m.Concrete)
		block(bridge, "Basal block", x, 0.18, z, 2.97, 3.21, 1.8, "544F44", rock)
	end
	for _, x in { -110.3, -125.05 } do
		local function at(j)
			local t = j * pi / 13
			return v(x + 6.48 * math.cos(t), 3.26 + 6.32 * math.sin(t), z)
		end
		for j = 0, 12 do
			local a, b = at(j), at(j + 1)
			local p = part(
				bridge,
				"Arch stone",
				CFrame.lookAt((a + b) / 2, b),
				v(1.36, j == 6 and 1.61 or 1.18, (b - a).Magnitude + 0.16),
				j == 6 and "CFAC6A" or (j % 3 == 1 and "B38B56" or "997443"),
				m.Concrete
			)
			p.CastShadow = true
		end
	end
end

-- Water is built as multiple unequal ribbons with arcing lips, pockets, and a
-- broken plunge edge. The grotto can be read through the lower veil. Lighting
-- is diffuse, never neon. Spray is the only animation; its two emitters are
-- also recognized by the Build 03 weather client for distance / reduced FX.
local function water(n, a, b, w, h, c, transparency)
	local back = (a - b).Unit
	local side = (v(1, 0, 0) - back * back.X).Unit
	local t = CFrame.fromMatrix((a + b) * 0.5, side, back:Cross(side), back)
	local q = part(stream, n, t, v(w, h, (b - a).Magnitude + 0.13), c, paint)
	q.Transparency = transparency or 0
	q.CastShadow = false
	return q
end
local function foam(x, h, z, s, c, a)
	local q = block(stream, "Whitewater", x, h, z, s.X, s.Y, s.Z, c, paint)
	q.Shape = Enum.PartType.Ball
	q.Transparency = a or 0.14
end
local function spray(p, width, rate)
	local anchor = block(stream, "Waterfall spray source", p.X, p.Y, p.Z, width, 0.17, 2.04, "ADDEDF", paint)
	anchor.Transparency = 1
	local em = Instance.new("ParticleEmitter")
	em.Name = "CCValleySpray"
	em:SetAttribute("CCValleySpray", true)
	em.Texture = "rbxasset://textures/particles/smoke_main.dds"
	em.Color = ColorSequence.new(col("B5E9E9"), col("DEEDE2"))
	em.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.90),
		NumberSequenceKeypoint.new(0.25, 0.68),
		NumberSequenceKeypoint.new(1, 1),
	})
	em.Size = NumberSequence.new(2.7, 7.1)
	em.Lifetime = NumberRange.new(0.95, 1.62)
	em.Rate = rate
	em.Speed = NumberRange.new(2.5, 5.8)
	em.Acceleration = v(1.4, -2.54, 2.1)
	em.EmissionDirection = Enum.NormalId.Top
	em.SpreadAngle = Vector2.new(27, 26)
	em.Rotation = NumberRange.new(-45, 45)
	em.RotSpeed = NumberRange.new(-12, 12)
	em.LightInfluence = 0.67
	em.LightEmission = 0.04
	em.Enabled = true
	em.Parent = anchor
end
local function cascade(x, z, h, w, lower, advance, skew, physicalLower)
	local shades = { "267E9E", "3BA5BE", "3195B2", "4FB4C4", "5FBECA", "388FAC", "479FBB", "58BCC4", "87D4D4" }
	local splits = { 0, 0.093, 0.138, 0.283, 0.407, 0.58, 0.635, 0.767, 0.84, 0.917, 1 }
	local endZ = z + advance
	for i = 1, #splits - 1 do
		local left, right = splits[i], splits[i + 1]
		local u = (left + right) / 2 - 0.5
		local width = (right - left) * w
		local xx = x + u * w
		local dev = math.cos(i * 3.53) * 0.41
		local a = v(xx, h - 0.08, z - 1.2)
		local b = v(xx, h - 0.44, z + 0.57 + dev)
		local c = v(xx + skew * 0.38, h - 3.82, z + advance * 0.52 + dev)
		local d = v(xx + skew, lower + 1.13, endZ + dev * 1.74)
		local e = v(d.X, lower - 0.27, d.Z + 1.43)
		local opacity = physicalLower and (0.2 + 0.048 * (i % 4)) or 0.09
		local tint = shades[(2 * i % 9) + 1]
		water("Combing lip", a, b, width + 0.24, 1.18, "6BBFCA", 0.08)
		water("Broken brow", b, c, width + 0.15, 1.08, tint, opacity)
		water("Falling ribbon", c, d, width + 0.22, 1.13, tint, opacity)
		water("Bottom curl", d, e, width + 0.31, 1.57, "8AD4D4", 0.15)
		if i % 2 == 1 or i == 6 then
			local j = v(-width * 0.2, 0.04, 0.63)
			water(
				"Froth edge",
				c:Lerp(d, rand(0.03, 0.18)) + j,
				c:Lerp(d, rand(0.25, 0.41)) + j,
				0.13 + width * 0.1,
				0.093,
				"D3EEE9",
				0.32
			)
			water(
				"Froth edge",
				c:Lerp(d, rand(0.66, 0.8)) + j,
				c:Lerp(d, 0.99) + j,
				width * 0.24 + 0.17,
				0.087,
				"A2E7E2",
				0.31
			)
		end
		for j = 0, 2 do
			local s = rand(1.4, 2.5)
			foam(
				d.X + rand(-1, 1),
				lower + rand(-0.02, 1.1),
				d.Z + rand(-0.18, 2),
				v(s * rand(1.08, 1.95), s * rand(0.55, 1.13), s * 1.52),
				j == 0 and "DFF3EC" or "A7DEDF",
				j == 0 and 0.17 or 0.32
			)
		end
	end
	spray(v(x + skew, lower + 0.28, endZ + 0.74), w * 0.94, physicalLower and 12 or 9)
end
block(stream, "Source pool", -120.2, 83.12, -129.72, 17.8, 1.28, 10.12, "2286AA", paint)
block(ridge, "Stream bed", -118, 32.05, -120, 28, 1.99, 19.3, "505D60", rock)
block(stream, "Hanging pool", -118, 33.43, -119.1, 27.33, 0.97, 17.86, "257F9A", paint)
cascade(-120.3, -125.22, 83.75, 16.47, 33.89, 7.61, 1.48, false)
cascade(-117.97, -110.69, 33.87, 23.56, 3.45, 7.18, -0.41, true)
block(ridge, "Hanging basin foot", -117.75, -0.53, -104.54, 30.39, 6.43, 19.74, "4A5E5F", rock)
block(stream, "Teal collecting pool", -117.75, 2.95, -104.51, 29.61, 1.13, 19.93, "247E94", paint)
for i = 1, 9 do
	local x = -132.67 + (i - 0.5) * 3.298
	local start = v(x, 3.16, -95.68)
	local midPoint = v(x, 2.78, -93.09 + rand(-0.27, 0.32))
	local endPoint = v(x, -1.2, -89.58 + rand(-0.41, 0.39))
	water("Rapids", start, midPoint, 3.41, 0.89, "358BA7", 0.06)
	water("Tailwater", midPoint, endPoint, 3.43, 0.95, i % 2 == 0 and "4CA6B5" or "31879F", 0.12)
	foam(endPoint.X, -0.68, endPoint.Z + 0.48, v(3.4, 0.81, 2.51), "B2E5D9", 0.23)
end
for i = 0, 12 do
	local u = rand(1.1, 2.67)
	local x = (i % 2 == 1 and -131.2 or -104.55) + rand(-0.67, 0.71)
	local z = -95.87 - i * 0.99
	part(
		ridge,
		"Rounded plunge margin",
		cf(x, 2.48, z) * rot(0.09, rand(-0.72, 0.68), rand(-0.31, 0.35)),
		v(u * 1.3, u * 1.33, u * 1.43),
		wall[i % 5 + 1],
		rock
	)
end

-- Verify surface continuity and a 5.85-stud body envelope at three tracks.
-- Not a substitute for running a real avatar. Any failed station restores the
-- old gate and lamp, then discards this one detached group only.
local points = {
	v(-83.37, y, zc),
	v(-103, y, zc),
	v(-117.6, crest, zc),
	v(-132.5, y, zc),
	v(-136.5, y, zc),
	v(-136.5, y, -87),
	v(-136.5, mid, -73.2),
	v(-136.5, mid, -69.2),
	v(-128, mid, -69.2),
	v(-128, mid, -73.2),
	v(-128, high, -98.4),
	v(-128, high, -102),
}
local tunnel = { v(-136.5, y, zc), v(-136.5, y, -116.8), v(-99, y, -116.8), v(-99, y, zc) }
local samples = 0
local function audit(route)
	local p = RaycastParams.new()
	p.RespectCanCollide = true
	p.IgnoreWater = false
	for i = 2, #route do
		local a, b = route[i - 1], route[i]
		local across = CFrame.lookAt(a, b).RightVector
		local count = math.ceil((b - a).Magnitude / 0.52)
		for j = 0, count do
			for _, dx in { -1.55, 0, 1.55 } do
				local q = a:Lerp(b, j / count) + across * dx
				local r = W:Raycast(q + v(0, 1.3, 0), v(0, -2.05, 0), p)
				assert(
					r and r.Position.Y - q.Y >= -0.17 and r.Position.Y - q.Y < 0.52,
					"Missing or obstructed floor at "
						.. tostring(q)
						.. " | "
						.. (r and r.Instance:GetFullName() or "nil")
				)
				local head = W:Raycast(r.Position + v(0, 0.11, 0), v(0, 5.85, 0), p)
				assert(not head, "Headroom at " .. tostring(q) .. " | " .. (head and head.Instance:GetFullName() or ""))
				samples = samples + 1
			end
		end
	end
end
local pass, err = pcall(function()
	root.Parent = W
	for _, r in gate do
		local p = r[1]
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Transparency = 1
		p.CastShadow = false
	end
	for _, r in lamp do
		r[1].CFrame = r[2] + v(-3.43, 0, 3.84)
	end
	audit(points)
	audit(tunnel)
end)
if not pass then
	for _, r in gate do
		local p = r[1]
		p.CanCollide = r[2]
		p.CanQuery = r[3]
		p.CanTouch = r[4]
		p.Transparency = r[5]
		p.CastShadow = r[6]
	end
	for _, r in lamp do
		r[1].CFrame = r[2]
	end
	root:Destroy()
	error(err)
end
root:SetAttribute("Author", "Whitecap03")
root:SetAttribute("DryStations", samples)
root:SetAttribute("Parts", authored)
root:SetAttribute("Solid", solid)
return {
	parts = authored,
	solid = solid,
	dry = samples,
	stairs = 33,
	emitters = 2,
	bridgeGate = #gate,
	lampMoved = #lamp,
}
