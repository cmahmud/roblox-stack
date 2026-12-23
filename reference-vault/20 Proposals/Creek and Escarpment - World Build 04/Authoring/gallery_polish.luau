-- Optional edit-only studio pass after the first playable preview.
-- Preserve every walkable part and its transform. Tone hot window panels down
-- and make the west climb read as a grass-and-pebble bench like the owner film.
local RS = game:GetService("RunService")
assert(RS:IsStudio() and not RS:IsRunning() and game.PlaceId == 0 and game.GameId == 0)
assert(workspace:GetAttribute("CCWorldBuild") == 4)
local g = assert(workspace:FindFirstChild("CCWorld04Gallery"))
assert(not g:FindFirstChild("Gallery daylight correction"))
local H, V, C, A = Color3.fromHex, Vector3.new, CFrame.new, CFrame.Angles
local set = Instance.new("Model")
set.Name = "Gallery daylight correction"
local function detail(name, cf, sz, col, mat)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Name = name
	p.Color = H(col)
	p.Material = Enum.Material[mat]
	p.Size = sz
	p.CFrame = cf
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = set
	return p
end
local panes, steps, shutters = {}, {}, {}
for _, p in g:GetDescendants() do
	if p:IsA("BasePart") then
		if p.Name == "Warm pane" then
			table.insert(panes, p)
		elseif p.Name == "Cut steps" and p.Position.X < 0 then
			table.insert(steps, p)
		elseif p.Name == "Wood shutter slat" then
			table.insert(shutters, p)
		end
	end
end
assert(#panes == 54 and #steps == 32 and #shutters == 162, "Original window or stair count changed")
local function disk(x, y, z, d, col)
	local p = detail("Trail fragment", C(x, y, z) * A(0, 0, math.pi / 2), V(0.038, d, d), col, "Limestone")
	p.Shape = Enum.PartType.Cylinder
end
-- Thin stone chips on selected stair treads and on approaches to west ladder.
for _, p in steps do
	local x, z, y = p.Position.X, p.Position.Z, p.Position.Y + p.Size.Y * 0.5
	local phase = math.floor(y * 2) % 7
	if phase ~= 1 and phase ~= 4 then
		disk(x + 0.89 * math.cos(z * 0.29), y + 0.009, z, 0.48 + phase * 0.017, phase % 2 == 0 and "DE9561" or "E6A172")
		disk(x + 0.89 * math.cos(z * 0.29) + 0.53, y + 0.009, z + 0.1, 0.24, "CA8357")
	end
end
for j = 0, 10 do
	local z = -30.7 - j * 0.91
	disk(-43.6 + 0.47 * math.sin(j), 9.02, z, 0.59 + 0.12 * math.cos(j), j % 2 == 0 and "C97951" or "DB9165")
end
local function grass(x, y, z, s)
	for i = 0, 5 do
		local a = i * 2.399
		detail(
			"Dune grass",
			C(x + 0.3 * s * math.cos(a), y + 0.51 * s, z + 0.34 * s * math.sin(a)) * A(math.sin(a) * 0.34, a, 0.26),
			V(0.125 * s, (1.08 + 0.31 * math.cos(a)) * s, 0.24 * s),
			i % 3 == 0 and "AD9A42" or "C4AD5F",
			"SmoothPlastic"
		)
	end
end
for _, t in
	{
		{ -46.65, 17, -45.7, 0.91 },
		{ -48, 17, -44.7, 0.75 },
		{ -24, 17, -59, 1.14 },
		{ -45, 9, -38.4, 0.76 },
		{ 42.26, 9, -32.9, 0.68 },
		{ 40, 17, -58, 1.22 },
		{ 39.1, 17, -57.1, 0.71 },
		{ 26.2, 17, -45, 0.67 },
		{ -35.8, 9, -29.3, 0.56 },
		{ 35.58, 9, -29.64, 0.84 },
	}
do
	grass(table.unpack(t))
end
-- Angled, uneven saffron crown counters the indigo to west. The whole bole sits well
-- behind the walk and creates no hard collision in the clear 6.56-stud corridor.
local function branch(a, b, l)
	detail("Amber fork", CFrame.lookAt((a + b) / 2, b), V(l, l, (b - a).Magnitude + 0.04), "8E572F", "Wood")
end
local h = V(40.6, 23.15, -59.8)
branch(V(41.12, 16.79, -60.26), h, 0.72)
for i = 0, 4 do
	local a = i * 2.399 + 0.52
	local e = h + V(3 * math.sin(a), 1.66 + 0.83 * math.cos(a), 2.76 * math.cos(a))
	branch(h - V(0, 0.83, 0), e, 0.38)
	detail(
		"Bronze leaves",
		C(e) * A(0.16, a, -0.22),
		V(4.8, 2.22, 4),
		i % 2 == 0 and "D78738" or "BA632D",
		"SmoothPlastic"
	)
end
detail("Gold leaves", C(h + V(0, 3.27, -0.4)) * A(0.09, 0.52, -0.14), V(5.9, 2.33, 5.88), "E1A645", "SmoothPlastic")
for _, p in panes do
	-- Sharpen the slat shadows by tinting the emitter, not by darkening global lighting.
	local c = p.Position.X < 0 and "DC995B" or "D5AA72"
	p.Color = H(c)
end
for _, p in shutters do
	p.Color = H("7E5032")
	p.Size = V(p.Size.X, 0.157, 0.152)
end
for _, p in steps do
	p.Material = Enum.Material.Ground
	p.Color = H("8D502D")
	detail(
		"Grass bench",
		p.CFrame * C(0, p.Size.Y / 2 - 0.064, 0),
		V(p.Size.X + 0.012, 0.144, p.Size.Z + 0.01),
		"3A753F",
		"Grass"
	)
end
set.Parent = g
return { panes = #panes, westSteps = #steps, details = #set:GetChildren(), collisionChanges = 0 }
