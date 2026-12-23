-- Original re-authored 2017 motifs, not copied game geometry. Warm watch tower,
-- red-roofed low arcade and waterwheel. Primary evidence: owner's isotoxic.mp4.
local W = workspace
local rs = game:GetService("RunService")
assert(W:GetAttribute("CCWorldBuild") == 3 and game.PlaceId == 0 and not rs:IsRunning())
local road = assert(W:FindFirstChild("CCWorld03LowerShore"))
assert(not W:FindFirstChild("CCWorld03OldCreek"))
local G = Instance.new("Model")
G.Name = "CCWorld03OldCreek"
local V, C, H = Vector3.new, CFrame.new, Color3.fromHex
local function add(n, c, s, color, material, solid, class)
	local p = Instance.new(class or "Part")
	p.Name = n
	p.CFrame = typeof(c) == "CFrame" and c or C(c)
	p.Size = s
	p.Color = H(color)
	p.Material = Enum.Material[material]
	p.Anchored = true
	p.CanCollide = solid == true
	p.CanQuery = solid == true
	p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = G
	return p
end
local function span(n, a, b, w, d, color, material, solid)
	return add(n, CFrame.lookAt((a + b) * 0.5, b), V(w, d, (b - a).Magnitude + 0.044), color, material, solid)
end
local function disk(n, x, y, z, d, th, color, mat, solid, rot)
	local p = add(n, C(x, y, z) * (rot or CFrame.Angles(0, 0, math.pi / 2)), V(th, d, d), color, mat, solid)
	p.Shape = Enum.PartType.Cylinder
	return p
end
local function rail(n, a, b)
	local v = b - a
	local d = v.Magnitude
	local count = math.ceil(d / 4.15)
	local a0 = span(n .. " safety", a + V(0, 5.8, 0), b + V(0, 5.8, 0), 0.20, 12, "523A31", "Wood", true)
	a0.Transparency = 1
	a0.CastShadow = false
	for _, h in ipairs({ 1.04, 2.28 }) do
		span(n .. " rail", a + V(0, h, 0), b + V(0, h, 0), 0.22, 0.23, "866044", "Wood", false)
	end
	for j = 0, count do
		add(n .. " pegged post", a:Lerp(b, j / count) + V(0, 1.30, 0), V(0.52, 2.65, 0.52), "5E4132", "Wood", false)
	end
end
local c = V(47.0, 1.12, 48.6)
local pt = function(deg, r, h)
	local a = math.rad(deg)
	return c + V(r * math.cos(a), h, r * math.sin(a))
end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = { W.Terrain }
-- Pull the traversable terrace above native terrain, never add a platform cliff.
local top = 1.12
local maxFloor = -1e3
for x = 41, 56, 1.5 do
	for z = 43, 55, 1.5 do
		local h = W:Raycast(V(x, 20, z), V(0, -32, 0), rp)
		if h then
			maxFloor = math.max(maxFloor, h.Position.Y)
		end
	end
end
assert(maxFloor < 3.25, "Expected low terrace; do not bury the landmark")
local shift = math.max(0, maxFloor + 0.55 - top)
top += shift
c += V(0, shift, 0)
disk("Weathered round tower footing", c.X, top - 0.66, c.Z, 13.65, 1.12, "846451", "Limestone", true)
disk("Pale stone ground floor", c.X, top - 0.16, c.Z, 13.0, 0.32, "B18A68", "Limestone", true)
disk("Plum second-floor stone", c.X, top + 6.85, c.Z, 12.2, 0.49, "714D83", "Cobblestone", true)
disk("Rust curb at the upper lookout", c.X, top + 6.60, c.Z, 13.25, 0.19, "A44E3B", "Brick", false)
disk("Colored upper landing cap", c.X, top + 7.05, c.Z, 12.1, 0.12, "806195", "Cobblestone", false)
local colors = { "B7644C", "A35241", "AC604D", "B56950" }
for j = 0, 17 do
	local a, b = j * 20, (j + 1) * 20
	if j ~= 0 and j ~= 17 then
		span(
			"Rust fieldstone tower ring",
			pt(a, 6.0, 2.85),
			pt(b, 6.0, 2.85),
			0.72,
			5.70,
			colors[1 + j % 4],
			"Cobblestone",
			true
		)
		span("Tower stone tie course", pt(a, 6.15, 5.68), pt(b, 6.15, 5.68), 0.34, 0.24, "CE8465", "Limestone", false)
	end
end
for j = 0, 5 do
	local deg = j * 60 + 30
	local p = pt(deg, 5.85, 9.93)
	add(
		"Wide tower upper pier",
		C(p) * CFrame.Angles(0, math.rad(-deg), 0),
		V(0.97, 5.88, 1.45),
		colors[1 + j % 4],
		"Cobblestone",
		true
	)
	add(
		"Cut stone springer block",
		C(p + V(0, 0.99, 0)) * CFrame.Angles(0, math.rad(-deg), 0),
		V(1.04, 0.36, 1.60),
		"D3976E",
		"Limestone",
		false
	)
end
for j = 0, 5 do
	local a, b = pt(j * 60 + 30, 5.83, 0), pt((j + 1) * 60 + 30, 5.83, 0)
	local chord = b - a
	if j ~= 5 then
		rail("Upper window", a + V(0, 7.1, 0), b + V(0, 7.1, 0))
		for i = 1, 8 do
			local function ap(t)
				local u = (t - 0.5) * 2
				return a + chord * t + V(0, 8.95 + 3.07 * math.sqrt(math.max(0, 1 - u * u)), 0)
			end
			span(
				"Ochre tower voussoir",
				ap((i - 1) / 8),
				ap(i / 8),
				0.72,
				0.63,
				i % 2 == 0 and "C37B58" or "CD8A66",
				"Limestone",
				false
			)
		end
	end
	span("Rust tower rim", a + V(0, 13, 0), b + V(0, 13, 0), 0.88, 0.80, colors[1 + j % 4], "Cobblestone", false)
end
local rim =
	span("Footpath spur", V(53.06, top - 0.19, 48.6), V(56.52, 0.62, 48.6), 8.64, 0.37, "A47B5D", "Limestone", true)
-- Real climbable truss, with wood casing/round rungs and a broad flat landing.
local tr = add(
	"Climb to the old tower",
	C(53.40, top + 3.64, 48.55) * CFrame.Angles(0, math.pi / 2, 0),
	V(2.0, 7.2, 2.0),
	"67462F",
	"Wood",
	true,
	"TrussPart"
)
tr.Transparency = 1
tr.CastShadow = false
for _, z in ipairs({ 47.72, 49.38 }) do
	add("Varnished ladder stile", V(53.12, top + 3.80, z), V(0.19, 7.65, 0.20), "855632", "Wood", false)
end
for i = 0, 10 do
	add("Round ladder rung", V(53.04, top + 0.51 + i * 0.62, 48.55), V(0.18, 0.15, 1.74), "BD864E", "Wood", false)
end
for i = 0, 11 do
	local t = i / 11
	local x = 55.2 - 8.6 * t
	local z = 47.0 + 2.2 * math.sin(t * 4.3)
	local y = top + 0.027
	disk(
		"Peach heritage path stone",
		x,
		y,
		z,
		0.63 + (i % 4) * 0.35,
		0.095,
		({ "C88160", "CB8E6B", "D79772" })[1 + i % 3],
		"Cobblestone",
		false
	)
	disk(
		"Small path pebble",
		x + 0.05,
		y - 0.005,
		z + (0.74 + (i % 3) * 0.18) * (i % 2 == 0 and -1 or 1),
		0.33 + (i % 3) * 0.18,
		0.080,
		"BD8062",
		"Cobblestone",
		false
	)
end
local old = {}
for _, p in ipairs(road:GetChildren()) do
	if p:IsA("BasePart") and p.Name:find("Railline west of stone road", 1, true) == 1 then
		table.insert(old, p)
	end
end
assert(#old >= 13, "Expected only the south road west guard")
rail("Lower road before tower", V(55.6, 0.8, 24), V(55.6, 0.8, 44.3))
rail("Lower road after tower", V(55.6, 0.8, 52.9), V(55.6, 0.8, 64.8))
-- Four-bay ochre creek arcade over the existing dry walk, and readable red crest.
-- Keep collider-free openings across the repair; only pillars outside the central lane.
local north, south = 56.70, 64.30
for _, z in ipairs({ north, south }) do
	for i = 0, 4 do
		local x = 69.5 + i * 3.55
		add("Golden arcade pier", V(x, 3.16, z), V(0.68, 4.73, 0.84), "AE7747", "Sandstone", true)
		add("Cream arcade abacus", V(x, 5.58, z), V(0.88, 0.19, 1.02), "D7B184", "Limestone", false)
		if i < 4 then
			for j = 1, 8 do
				local function ap(u)
					return V(x + 3.55 * u, 4.33 + 2.20 * math.sqrt(math.max(0, 1 - (u * 2 - 1) ^ 2)), z)
				end
				span(
					"Re-authored ochre arch",
					ap((j - 1) / 8),
					ap(j / 8),
					0.79,
					0.38,
					j % 2 == 0 and "C09360" or "D6A773",
					"Limestone",
					false
				)
			end
		end
	end
	span("Deep eaves", V(68.6, 6.78, z), V(84.55, 6.78, z), 0.52, 0.44, "7D4133", "Wood", false)
end
for i = 0, 7 do
	local a, b = math.pi * i / 8, math.pi * (i + 1) / 8
	local q0 = V(75.9, 6.70 + 2.28 * math.sin(a), 60.5 + 4.19 * math.cos(a))
	local q1 = V(75.9, 6.70 + 2.28 * math.sin(b), 60.5 + 4.19 * math.cos(b))
	local k = (q1 - q0)
	local part = add(
		"Red barrel roof course",
		CFrame.fromMatrix((q0 + q1) * 0.5, V(1, 0, 0), k.Unit:Cross(V(1, 0, 0)), k.Unit),
		V(16.10, 0.18, k.Magnitude + 0.03),
		i % 2 == 0 and "AC5442" or "B96249",
		"SmoothPlastic",
		false
	)
	part.CastShadow = true
end
for _, j in ipairs({ 69.45, 76.61, 83.8 }) do
	for i = 0, 7 do
		local a, b = math.pi * i / 8, math.pi * (i + 1) / 8
		span(
			"Red roof standing seams",
			V(j, 6.80 + 2.28 * math.sin(a), 60.5 + 4.20 * math.cos(a)),
			V(j, 6.80 + 2.28 * math.sin(b), 60.5 + 4.20 * math.cos(b)),
			0.15,
			0.15,
			"843F32",
			"Wood",
			false
		)
	end
end
-- Large original cross-braced waterwheel next to the near rock sill, outside the walk and ferry.
local wheel = V(66.6, 2.03, 55.45)
local M = CFrame.Angles(0, math.pi / 2, 0)
disk("Wood waterwheel hub", wheel.X, wheel.Y, wheel.Z, 1.05, 3.66, "79503A", "Wood", false, M)
for _, x in ipairs({ 65.53, 67.67 }) do
	for j = 0, 13 do
		local function pin(i)
			local a = math.pi * i / 7
			return V(x, wheel.Y + 2.75 * math.sin(a), wheel.Z + 2.75 * math.cos(a))
		end
		span("Sewn oak wheel rim", pin(j), pin(j + 1), 0.29, 0.33, j % 2 == 0 and "885034" or "A46E47", "Wood", false)
		if x < 66 then
			span("Bucket stave", pin(j), pin(j) + V(2.14, 0, 0), 0.37, 0.36, "A66940", "Wood", false)
		end
	end
	span(
		"Cross-braced spoke",
		V(x, wheel.Y - 2.60, wheel.Z),
		V(x, wheel.Y + 2.60, wheel.Z),
		0.30,
		0.40,
		"785138",
		"Wood",
		false
	)
	span(
		"Cross-braced spoke",
		V(x, wheel.Y, wheel.Z - 2.60),
		V(x, wheel.Y, wheel.Z + 2.60),
		0.30,
		0.40,
		"8D5E41",
		"Wood",
		false
	)
end
for _, x in ipairs({ 64.83, 68.41 }) do
	add("Waterwheel fieldstone footing", V(x, 0.09, 55.45), V(0.78, 2.86, 1.52), "8B765E", "Rock", false)
	add("Wheel block bearing", V(x, 1.65, 55.45), V(0.76, 0.60, 0.96), "66503F", "Wood", false)
end
G.Parent = W
for _, p in ipairs(old) do
	p.Transparency = 1
	p.CanQuery = false
	p.CanCollide = false
	p.CastShadow = false
end
return {
	authored = #G:GetChildren(),
	towerFloor = top,
	towerLadder = true,
	arcade = 4,
	reference = "owner's actual 2017 walkthrough 00:00–01:47 and 08:24–09:24",
}
