-- Naturally occurring landmarks inspired by 05:24 and 07:48. Low negative space
-- between colored clumps is intentional. Every piece is visible and non-solid.
local W = workspace
assert(game.PlaceId == 0 and game.GameId == 0 and not game:GetService("RunService"):IsRunning())
assert(W:GetAttribute("CCWorldBuild") == 4)
local land = assert(W:FindFirstChild("CC04Land"))
assert(land:GetAttribute("LocalField") == "Knuckle04" and not land:FindFirstChild("07 • Bell caps"))
local g = Instance.new("Folder")
g.Name = "07 • Bell caps"
local V, C, A, P, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex, Enum.Material
local R = Random.new(524)
local n = 0
local function p(name, cf, size, color, mat, shape)
	local a = Instance.new("Part")
	a.Name = name
	a.Anchored = true
	a.CanCollide = false
	a.CanTouch = false
	a.CanQuery = false
	a.TopSurface = Enum.SurfaceType.Smooth
	a.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		a.Shape = shape
	end
	a.Size = size
	a.CFrame = cf
	a.Color = P(color)
	a.Material = mat
	a.CastShadow = size.X + size.Y + size.Z > 1.4
	a.Parent = g
	n += 1
end
local function disk(name, cf, d, h, c)
	p(name, cf * A(0, 0, math.pi * 0.5), V(h, d, d), c, M.SmoothPlastic, Enum.PartType.Cylinder)
end
local function mushroom(x, y, z, size, a)
	local cf = C(x, y, z) * A(0, a, 0) * A(0, 0, -0.13)
	disk("Amber stalk", cf * C(0, 0.49 * size, 0), 0.39 * size, 1.16 * size, "EAB473")
	disk("Gill", cf * C(0, 1.01 * size, 0), 1.29 * size, 0.20 * size, "F2BF69")
	disk("Red bell", cf * C(0, 1.16 * size, 0), 1.49 * size, 0.255 * size, "C53321")
	disk("Firecap", cf * C(0, 1.35 * size, 0), 1.21 * size, 0.216 * size, "E4431C")
	disk("Bonnet", cf * C(0, 1.50 * size, 0), 0.77 * size, 0.126 * size, "F06027")
end
local function reeds(x, y, z, s)
	for i = 1, 9 do
		local a = i * 2.4
		local h = R:NextNumber(0.9, 1.95) * s
		local d = R:NextNumber(0.07, 0.89) * s
		local cf = C(x + math.cos(a) * d, y - 0.12, z + math.sin(a) * d)
			* A(0, -a, 0)
			* A(0, 0, R:NextNumber(-0.47, 0.14))
		p(
			"Straw reed",
			cf * C(0, h * 0.5, 0),
			V(0.17 * s, h, 0.23 * s),
			({ "CF9740", "AD752B", "E4C16A", "86A346" })[i % 4 + 1],
			M.Grass
		)
	end
end
local function daisies(x, y, z)
	for i = 1, 3 do
		local a = i * 2.1
		local h = R:NextNumber(0.4, 0.71)
		local cf = C(x + 0.62 * math.cos(a), y + h, z + 0.60 * math.sin(a))
		p("Wild stem", cf * C(0, -h * 0.5, 0), V(0.086, h + 0.09, 0.081), "619241", M.Grass)
		local ring = cf * A(0.24, a, 0.33)
		for f = 1, 3 do
			p("Ivory petals", ring * A(0, f * math.pi / 3, 0), V(0.84, 0.098, 0.23), "FFF4CF", M.SmoothPlastic)
		end
		disk("Pollen", ring * C(0, 0.087, 0), 0.33, 0.13, "EFA52F")
	end
end
for i, t in
	{ { -11.9, 1, -19 }, { 9.8, 1, 15 }, { -10.8, 1, 11.3 }, { 11.9, 1, -33 }, { -10.6, 1, 56 }, { 12.1, 1, 45 }, {
		-73,
		9,
		25,
	}, {
		-95,
		25,
		25,
	}, {
		-22.4,
		1,
		62,
	} }
do
	local x, y, z = t[1], t[2], t[3]
	local size = R:NextNumber(0.89, 1.40)
	mushroom(x, y, z, size, i * 0.77)
	mushroom(x + 0.94, y, z + 0.45, size * 0.58, i * 1.8)
end
for _, t in
	{
		{ -9, 1, -26 },
		{ 8.8, 1, -18 },
		{ -8.7, 1, 14 },
		{ 9.3, 1, 19 },
		{ -9.1, 1, 49 },
		{ 8.9, 1, 58 },
		{ -8.95, 1, 63 },
		{ 8.9, 1, -4 },
		{ -9, 1, -3 },
		{ -107, 33, 25 },
		{ -23.8, 1, 59 },
	}
do
	reeds(t[1], t[2], t[3], R:NextNumber(0.82, 1.47))
end
for _, t in
	{ { -10.5, 1, 18 }, { 12.3, 1, 9.5 }, { -10.8, 1, -9 }, { 10.2, 1, 48 }, { -12.7, 1, 55 }, { -21.8, 1, 59 }, {
		-74,
		9,
		14,
	}, {
		-87,
		17,
		28,
	}, {
		-105,
		33,
		18,
	} }
do
	daisies(t[1], t[2], t[3])
end
g.Parent = land
return { parts = n, solid = 0 }
