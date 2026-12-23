-- Whitecap 03.2. Visual correction from the first real Play camera.
-- Only named non-colliding parts under CCWorld03Falls, with no new effects.
local W = workspace
local rs = game:GetService("RunService")
assert(
	game.PlaceId == 0
		and game.GameId == 0
		and W:GetAttribute("CCWorldBuild") == 3
		and rs:IsStudio()
		and not rs:IsRunning(),
	"Local Build 03 Edit"
)
local main = assert(W:FindFirstChild("CCWorld03Falls"))
assert(
	main:GetAttribute("WestTrim") == "Vertical 03.1" and not main:GetAttribute("CrownPolish"),
	"Requires west trim, first use only"
)
local trees = assert(main:FindFirstChild("06 | Ledge firs"))
local water = assert(main:FindFirstChild("05 | Whitecap Falls"))
local pool = assert(water:FindFirstChild("Hanging pool"))
local V, C, R, H = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex
local m = Enum.Material
local parts = 0
local ridge = Instance.new("Model")
ridge.Name = "07 | Talus and whitewater"
local function new(n, at, size, color, material, kind)
	local p = Instance.new(kind or "Part")
	p.Anchored = true
	p.Name = n
	p.CFrame = at
	p.Size = size
	p.Color = H(color)
	p.Material = material
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = material ~= m.SmoothPlastic
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.TopSurface = Enum.SurfaceType.Smooth
	p.Parent = ridge
	parts += 1
	return p
end
local toMove, foam, crests = {}, {}, {}
local function named(q, s)
	return q.Name == s and q:IsA("BasePart")
end
for _, p in trees:GetChildren() do
	if p:IsA("BasePart") then
		local q = p.Position
		assert(p.Anchored and not p.CanCollide)
		if math.abs(q.X + 146.86) < 3 and math.abs(q.Z + 82.9) < 3 then
			table.insert(toMove, { p, V(3.42, 1.38, 1.08) })
		elseif math.abs(q.X + 148.2) < 3 and math.abs(q.Z + 98.1) < 3 then
			table.insert(toMove, { p, V(3.12, 1.22, 1.18) })
		end
	end
end
for _, p in water:GetChildren() do
	if named(p, "Whitewater") and p.Position.Y < 0 then
		table.insert(foam, p)
	end
	if named(p, "Whitewater") and p.Position.Y > 32 then
		table.insert(crests, p)
	end
end
assert(#toMove == 14 and #foam == 9 and #crests == 30 and not pool.CanCollide, "Unexpected Whitecap inventory")
table.sort(foam, function(a, b)
	return a.Position.X < b.Position.X
end)
table.sort(crests, function(a, b)
	return a.Position.X < b.Position.X
end)
-- Buttressed ledges under the two trees whose bases were hidden in the terrain.
for _, a in
	{
		{ -144.65, 25.77, -82.04, 8.4, 8.24, 0.25, 11.2 },
		{ -145.93, 33.53, -97.8, 9.2, 10.93, -0.16, 16.1 },
	}
do
	local c = C(a[1], a[2], a[3]) * R(0, a[6], 0)
	new("Tapered shoulder", c * C(0, -a[7] * 0.5 + 0.11, 0) * R(0, 0, 0.035), V(a[4], a[7], a[5]), "606967", m.Slate)
	new("Felt turf", c, V(a[4] + 0.18, 0.72, a[5] + 0.28), "629344", m.Grass)
	new("Red pine rootstock", c * C(1.32, 0.93, 0.15) * R(0, 0.27, 0), V(1.55, 2.74, 1.48), "725039", m.Wood)
end
-- Asymmetric sloping faces interlock the strata and close the bare right flank.
for i, a in
	{
		{ -145.8, 13, -75.84, 8.4, 24, 11.8, -0.18, 0.12 },
		{ -146.7, 27, -89.65, 8.2, 28.9, 12.2, 0.26, -0.09 },
		{ -146, 36.44, -106.53, 10.77, 32.4, 13.45, -0.06, 0.11 },
		{ -138.3, 62, -120, 10.9, 39.8, 13.4, -0.27, -0.13 },
		{ -132, 51.3, -116.5, 7.14, 33.4, 9.93, 0.24, 0.09 },
		{ -133, 74.25, -125, 9.6, 16.2, 8.44, 0.25, 0.15 },
		{ -107.8, 56.4, -119.8, 8.99, 33.6, 10.44, -0.12, -0.1 },
		{ -101.7, 60.82, -124.8, 11.8, 31.8, 13.57, 0.2, -0.23 },
		{ -94.53, 48.75, -117.42, 10.46, 32.28, 14, -0.35, -0.22 },
		{ -88.9, 38, -115.4, 12.6, 39.3, 14.23, -0.37, 0.19 },
		{ -88.4, 13.72, -104.9, 10, 24.71, 12.29, -0.01, -0.11 },
		{ -101.36, 32.88, -111.19, 8.46, 16.14, 10.28, -0.34, -0.18 },
	}
do
	new(
		"Battered slate",
		C(a[1], a[2], a[3]) * R(0, math.pi + a[7], a[8]),
		V(a[4], a[5], a[6]),
		({ "6C7473", "56676B", "526266", "6D716D" })[i % 4 + 1],
		m.Slate,
		"WedgePart"
	)
end
for i, a in
	{
		{ -133.9, 35.2, -111.55, 7.1, 6, 7, 0.23, 0.23 },
		{ -130.9, 34.1, -110.49, 4.95, 3.87, 4.3, -0.44, -0.13 },
		{ -104.76, 33.68, -110.17, 5.6, 5.64, 6.52, -0.34, 0.08 },
		{ -107.72, 33.25, -109.46, 3.79, 2.97, 3.44, 0.22, -0.27 },
		{ -100.7, 44.24, -112.3, 7.8, 5, 7.2, -0.37, 0.07 },
		{ -96.8, 34.8, -110.8, 6, 4, 6, 0.05, -0.15 },
		{ -92.3, 55.35, -118.9, 10.2, 4.77, 7.6, 0.14, -0.13 },
		{ -135.42, 64.93, -118.58, 6.2, 4.3, 6.91, 0.21, 0.08 },
		{ -141.6, 36.13, -110.54, 7.63, 5.2, 7.2, 0.4, -0.14 },
		{ -132.5, 77.1, -123.4, 7.38, 4.7, 5.1, -0.22, 0.22 },
	}
do
	local t = C(a[1], a[2], a[3]) * R(0.02, a[7], a[8])
	new("Rain shelf", t, V(a[4], a[5], a[6]), i % 2 == 1 and "536367" or "5A6567", m.Slate)
	new(
		"Turf fringe",
		t * C(0, a[5] / 2, 0),
		V(a[4] + 0.17, 0.59, a[6] + 0.09),
		i % 3 == 0 and "689646" or "527B40",
		m.Grass
	)
end
-- A broken front lip. Reuse the original water; no new particle systems or lights.
local seed = Random.new(890032)
local function fr(a, b)
	return seed:NextNumber(a, b)
end
for i = 0, 15 do
	local x = -129 + i * 1.41
	local tip = new(
		"Spilling eddy",
		C(x, 33.74 + fr(-0.08, 0.24), -110.55 + fr(-0.31, 0.12)) * R(fr(-0.17, 0.17), fr(-0.35, 0.33), fr(-0.19, 0.19)),
		V(fr(1.73, 3.24), fr(0.38, 1.18), fr(1.65, 2.82)),
		i % 4 == 0 and "DFF2ED" or "8EDAD7",
		m.SmoothPlastic
	)
	tip.Shape = Enum.PartType.Ball
	tip.Transparency = fr(0.18, 0.39)
end
for _, a in
	{
		{ -129.5, -86.81, 4.2 },
		{ -126.21, -87.37, 6.8 },
		{ -125.7, -84.44, 3.49 },
		{ -122.4, -86.06, 3.12 },
		{ -113.6, -86.4, 2.37 },
		{ -109.65, -86.17, 6.12 },
		{ -107.13, -84.9, 3.83 },
	}
do
	local q = new(
		"Wash lines",
		C(a[1], -0.39 + fr(-0.13, 0.19), a[2]) * R(0.02, fr(-0.52, 0.31), fr(-0.038, 0.06)),
		V(a[3], fr(0.22, 0.54), fr(0.43, 1.68)),
		"A7E3D9",
		m.SmoothPlastic
	)
	q.Shape = Enum.PartType.Ball
	q.Transparency = fr(0.08, 0.37)
end
-- Commit once. Preserve the terrain, collision geometry, serial order and spray.
for _, q in toMove do
	local p = q[1]
	p.CFrame = p.CFrame + q[2]
	if p.Name == "Red cedar" then
		p.Size = p.Size + V(0.31, 0.64, 0.31)
	end
end
for _, p in trees:GetChildren() do
	if p.Name == "Tapered skirt" then
		local shade = p.Color.G
		p.Material = m.SmoothPlastic
		p.Color = H(shade < 0.4 and "23634D" or (shade < 0.51 and "337D45" or "5C9744"))
	end
end
pool.Size = V(23.1, 0.94, 16.18)
pool.CFrame = pool.CFrame - V(0, 0, 0.19)
for i, p in foam do
	p.CFrame = C(p.Position + V(fr(-0.71, 0.71), fr(0.06, 0.85), fr(1.14, 2.12)))
		* R(0.04, fr(-0.61, 0.52), fr(-0.11, 0.13))
	p.Size = V(fr(3.02, 6.95), fr(0.45, 1.24), fr(2.08, 3.61))
	p.Transparency = i % 3 == 0 and 0.25 or 0.14
end
for i, p in crests do
	if i % 3 == 0 then
		p.CFrame = p.CFrame + V(0, 0.68, 1.42)
		p.Size = p.Size + V(1.21, 0.91, 0.55)
	end
end
ridge.Parent = main
main:SetAttribute("CrownPolish", "Talus 03.2")
main:SetAttribute("Parts", main:GetAttribute("Parts") + parts)
return { newVisual = parts, movedTrees = 2, reworkedFoam = #foam, collidersAdded = 0 }
