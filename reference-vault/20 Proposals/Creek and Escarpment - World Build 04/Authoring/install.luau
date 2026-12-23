-- World04: native shape reconstruction from mill.py and Bearing.sculta. No imports.
assert(
	game.PlaceId == 0
		and game.GameId == 0
		and workspace:GetAttribute("CCWorldBuild") == 4
		and not game:GetService("RunService"):IsRunning(),
	"World04 local edit only"
)
local players = game:GetService("StarterPlayer").StarterPlayerScripts
local label = "CCWorld04Mill"
assert(not workspace:FindFirstChild(label) and not players:FindFirstChild(label), "Mill already present")
local V, C, A, M = Vector3.new, CFrame.new, CFrame.Angles, Enum.Material
local hub = V(-4.5, 2.75, 39)
local function group(name, parent)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end
local rig = group(label)
rig.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
rig:SetAttribute("Spindle", hub)
rig:SetAttribute("SecondsPerTurn", 18)
local rotor = group("Rotor", rig)
local bed = group("AxleWalk", rig)
local falls = group("NorthFalls", rig)
local function block(parent, name, col, size, cf, mat, solid, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = solid == true
	p.CanTouch = false
	p.CanQuery = solid == true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Color = col
	p.Material = mat or M.SmoothPlastic
	p.CastShadow = parent ~= falls
	if shape then
		p.Shape = shape
	end
	p.Size = size
	p.CFrame = cf
	p.Parent = parent
	return p
end
-- Native rows: named shape, color, xyz, size, x rotation, cylinder, fixed.
local palette = {
	RedOak = Color3.fromHex("97441d"),
	Sapwood = Color3.fromHex("b75c26"),
	EndGrain = Color3.fromHex("cb7633"),
	Heartwood = Color3.fromHex("6a331c"),
	Pitch = Color3.fromHex("532a20"),
	Iron = Color3.fromHex("3f4950"),
	Brass = Color3.fromHex("c58b40"),
	Footing = Color3.fromHex("82796a"),
}
local members = {
	{ "Spindle", "Heartwood", 0, 0, 0, 5.9, 0.65, 0.65, 0, 1, 0 },
	{ "Core", "Pitch", 0, 0, 0, 1.86, 4.79, 4.79, 0, 1, 0 },
	{ "Stave", "RedOak", 0, 2.425, 0, 2.18, 0.25, 0.756, 0, 0, 0 },
	{ "Stave", "Sapwood", 0, 2.306312, 0.749366, 2.18, 0.25, 0.756, 0.314159, 0, 0 },
	{ "Stave", "RedOak", 0, 1.961866, 1.425379, 2.18, 0.25, 0.756, 0.628319, 0, 0 },
	{ "Stave", "RedOak", 0, 1.425379, 1.961866, 2.18, 0.25, 0.756, 0.942478, 0, 0 },
	{ "Stave", "RedOak", 0, 0.749366, 2.306312, 2.18, 0.25, 0.756, 1.256637, 0, 0 },
	{ "Stave", "Sapwood", 0, 0, 2.425, 2.18, 0.25, 0.756, 1.570796, 0, 0 },
	{ "Stave", "RedOak", 0, -0.749366, 2.306312, 2.18, 0.25, 0.756, 1.884956, 0, 0 },
	{ "Stave", "RedOak", 0, -1.425379, 1.961866, 2.18, 0.25, 0.756, 2.199115, 0, 0 },
	{ "Stave", "RedOak", 0, -1.961866, 1.425379, 2.18, 0.25, 0.756, 2.513274, 0, 0 },
	{ "Stave", "Sapwood", 0, -2.306312, 0.749366, 2.18, 0.25, 0.756, 2.827433, 0, 0 },
	{ "Stave", "RedOak", 0, -2.425, 0, 2.18, 0.25, 0.756, 3.141593, 0, 0 },
	{ "Stave", "RedOak", 0, -2.306312, -0.749366, 2.18, 0.25, 0.756, 3.455752, 0, 0 },
	{ "Stave", "RedOak", 0, -1.961866, -1.425379, 2.18, 0.25, 0.756, 3.769911, 0, 0 },
	{ "Stave", "Sapwood", 0, -1.425379, -1.961866, 2.18, 0.25, 0.756, 4.084071, 0, 0 },
	{ "Stave", "RedOak", 0, -0.749366, -2.306312, 2.18, 0.25, 0.756, 4.39823, 0, 0 },
	{ "Stave", "RedOak", 0, 0, -2.425, 2.18, 0.25, 0.756, 4.712389, 0, 0 },
	{ "Stave", "RedOak", 0, 0.749366, -2.306312, 2.18, 0.25, 0.756, 5.026548, 0, 0 },
	{ "Stave", "Sapwood", 0, 1.425379, -1.961866, 2.18, 0.25, 0.756, 5.340707, 0, 0 },
	{ "Stave", "RedOak", 0, 1.961866, -1.425379, 2.18, 0.25, 0.756, 5.654867, 0, 0 },
	{ "Stave", "RedOak", 0, 2.306312, -0.749366, 2.18, 0.25, 0.756, 5.969026, 0, 0 },
	{ "Float", "Sapwood", 0, 2.798121, 0.443179, 2.26, 0.79, 0.17, 0.15708, 0, 0 },
	{ "Float", "Sapwood", 0, 2.003233, 2.003233, 2.26, 0.79, 0.17, 0.785398, 0, 0 },
	{ "Float", "Sapwood", 0, 0.443179, 2.798121, 2.26, 0.79, 0.17, 1.413717, 0, 0 },
	{ "Float", "Sapwood", 0, -1.286155, 2.524221, 2.26, 0.79, 0.17, 2.042035, 0, 0 },
	{ "Float", "Sapwood", 0, -2.524221, 1.286155, 2.26, 0.79, 0.17, 2.670354, 0, 0 },
	{ "Float", "Sapwood", 0, -2.798121, -0.443179, 2.26, 0.79, 0.17, 3.298672, 0, 0 },
	{ "Float", "Sapwood", 0, -2.003233, -2.003233, 2.26, 0.79, 0.17, 3.926991, 0, 0 },
	{ "Float", "Sapwood", 0, -0.443179, -2.798121, 2.26, 0.79, 0.17, 4.555309, 0, 0 },
	{ "Float", "Sapwood", 0, 1.286155, -2.524221, 2.26, 0.79, 0.17, 5.183628, 0, 0 },
	{ "Float", "Sapwood", 0, 2.524221, -1.286155, 2.26, 0.79, 0.17, 5.811946, 0, 0 },
	{ "WornLip", "EndGrain", 0, 3.219864, 0.509976, 2.32, 0.136, 0.216, 0.15708, 0, 0 },
	{ "WornLip", "EndGrain", 0, 2.305168, 2.305168, 2.32, 0.136, 0.216, 0.785398, 0, 0 },
	{ "WornLip", "EndGrain", 0, 0.509976, 3.219864, 2.32, 0.136, 0.216, 1.413717, 0, 0 },
	{ "WornLip", "EndGrain", 0, -1.480009, 2.904681, 2.32, 0.136, 0.216, 2.042035, 0, 0 },
	{ "WornLip", "EndGrain", 0, -2.904681, 1.480009, 2.32, 0.136, 0.216, 2.670354, 0, 0 },
	{ "WornLip", "EndGrain", 0, -3.219864, -0.509976, 2.32, 0.136, 0.216, 3.298672, 0, 0 },
	{ "WornLip", "EndGrain", 0, -2.305168, -2.305168, 2.32, 0.136, 0.216, 3.926991, 0, 0 },
	{ "WornLip", "EndGrain", 0, -0.509976, -3.219864, 2.32, 0.136, 0.216, 4.555309, 0, 0 },
	{ "WornLip", "EndGrain", 0, 1.480009, -2.904681, 2.32, 0.136, 0.216, 5.183628, 0, 0 },
	{ "WornLip", "EndGrain", 0, 2.904681, -1.480009, 2.32, 0.136, 0.216, 5.811946, 0, 0 },
	{ "Cheek", "Heartwood", -0.951, 0, 0, 0.145, 4.89, 4.89, 0, 1, 0 },
	{ "Cross", "Sapwood", -1.1, 0, 0, 0.18, 5.53, 0.48, 0, 0, 0 },
	{ "Cross", "Sapwood", -1.1, 0, 0, 0.18, 5.53, 0.48, 1.570796, 0, 0 },
	{ "Felloe", "RedOak", -1.12, 2.587312, 0.514648, 0.31, 0.51, 1.07, 0.19635, 0, 0 },
	{ "Felloe", "Sapwood", -1.12, 2.193417, 1.465594, 0.31, 0.51, 1.07, 0.589049, 0, 0 },
	{ "Felloe", "RedOak", -1.12, 1.465594, 2.193417, 0.31, 0.51, 1.07, 0.981748, 0, 0 },
	{ "Felloe", "RedOak", -1.12, 0.514648, 2.587312, 0.31, 0.51, 1.07, 1.374447, 0, 0 },
	{ "Felloe", "RedOak", -1.12, -0.514648, 2.587312, 0.31, 0.51, 1.07, 1.767146, 0, 0 },
	{ "Felloe", "Sapwood", -1.12, -1.465594, 2.193417, 0.31, 0.51, 1.07, 2.159845, 0, 0 },
	{ "Felloe", "RedOak", -1.12, -2.193417, 1.465594, 0.31, 0.51, 1.07, 2.552544, 0, 0 },
	{ "Felloe", "RedOak", -1.12, -2.587312, 0.514648, 0.31, 0.51, 1.07, 2.945243, 0, 0 },
	{ "Felloe", "RedOak", -1.12, -2.587312, -0.514648, 0.31, 0.51, 1.07, 3.337942, 0, 0 },
	{ "Felloe", "Sapwood", -1.12, -2.193417, -1.465594, 0.31, 0.51, 1.07, 3.730641, 0, 0 },
	{ "Felloe", "RedOak", -1.12, -1.465594, -2.193417, 0.31, 0.51, 1.07, 4.12334, 0, 0 },
	{ "Felloe", "RedOak", -1.12, -0.514648, -2.587312, 0.31, 0.51, 1.07, 4.516039, 0, 0 },
	{ "Felloe", "RedOak", -1.12, 0.514648, -2.587312, 0.31, 0.51, 1.07, 4.908739, 0, 0 },
	{ "Felloe", "Sapwood", -1.12, 1.465594, -2.193417, 0.31, 0.51, 1.07, 5.301437, 0, 0 },
	{ "Felloe", "RedOak", -1.12, 2.193417, -1.465594, 0.31, 0.51, 1.07, 5.694137, 0, 0 },
	{ "Felloe", "RedOak", -1.12, 2.587312, -0.514648, 0.31, 0.51, 1.07, 6.086836, 0, 0 },
	{ "Peg", "Iron", -1.306, 2.573, 0, 0.105, 0.23, 0.23, 0, 1, 0 },
	{ "Peg", "Iron", -1.306, 0, 2.573, 0.105, 0.23, 0.23, 1.570796, 1, 0 },
	{ "Peg", "Iron", -1.306, -2.573, 0, 0.105, 0.23, 0.23, 3.141593, 1, 0 },
	{ "Peg", "Iron", -1.306, 0, -2.573, 0.105, 0.23, 0.23, 4.712389, 1, 0 },
	{ "Boss", "Heartwood", -1.27, 0, 0, 0.38, 2.31, 2.31, 0, 1, 0 },
	{ "Boss", "Sapwood", -1.504, 0, 0, 0.21, 1.89, 1.89, 0, 1, 0 },
	{ "Boss", "Pitch", -1.76, 0, 0, 0.385, 1.32, 1.32, 0, 1, 0 },
	{ "Boss", "Iron", -1.972, 0, 0, 0.15, 1.34, 1.34, 0, 1, 0 },
	{ "Boss", "EndGrain", -2.133, 0, 0, 0.23, 0.91, 0.91, 0, 1, 0 },
	{ "Pier", "Footing", -2.644, -2.92, 0, 0.995, 1.92, 2.45, 0, 0, 1 },
	{ "Post", "Heartwood", -2.644, -1.16, 0, 0.579, 2.31, 0.635, 0, 0, 1 },
	{ "Pillow", "Iron", -2.644, 0, 0, 0.592, 1.04, 1.04, 0, 1, 1 },
	{ "Cap", "Brass", -2.969, 0, 0, 0.14, 0.726, 0.726, 0, 1, 1 },
	{ "Brace", "RedOak", -2.644, -1.266, -0.481, 0.377, 1.86, 0.316, 0.508, 0, 1 },
	{ "Brace", "RedOak", -2.644, -1.266, 0.481, 0.377, 1.86, 0.316, -0.508, 0, 1 },
	{ "Cheek", "Heartwood", 0.951, 0, 0, 0.145, 4.89, 4.89, 0, 1, 0 },
	{ "Cross", "Sapwood", 1.1, 0, 0, 0.18, 5.53, 0.48, 0, 0, 0 },
	{ "Cross", "Sapwood", 1.1, 0, 0, 0.18, 5.53, 0.48, 1.570796, 0, 0 },
	{ "Felloe", "RedOak", 1.12, 2.587312, 0.514648, 0.31, 0.51, 1.07, 0.19635, 0, 0 },
	{ "Felloe", "Sapwood", 1.12, 2.193417, 1.465594, 0.31, 0.51, 1.07, 0.589049, 0, 0 },
	{ "Felloe", "RedOak", 1.12, 1.465594, 2.193417, 0.31, 0.51, 1.07, 0.981748, 0, 0 },
	{ "Felloe", "RedOak", 1.12, 0.514648, 2.587312, 0.31, 0.51, 1.07, 1.374447, 0, 0 },
	{ "Felloe", "RedOak", 1.12, -0.514648, 2.587312, 0.31, 0.51, 1.07, 1.767146, 0, 0 },
	{ "Felloe", "Sapwood", 1.12, -1.465594, 2.193417, 0.31, 0.51, 1.07, 2.159845, 0, 0 },
	{ "Felloe", "RedOak", 1.12, -2.193417, 1.465594, 0.31, 0.51, 1.07, 2.552544, 0, 0 },
	{ "Felloe", "RedOak", 1.12, -2.587312, 0.514648, 0.31, 0.51, 1.07, 2.945243, 0, 0 },
	{ "Felloe", "RedOak", 1.12, -2.587312, -0.514648, 0.31, 0.51, 1.07, 3.337942, 0, 0 },
	{ "Felloe", "Sapwood", 1.12, -2.193417, -1.465594, 0.31, 0.51, 1.07, 3.730641, 0, 0 },
	{ "Felloe", "RedOak", 1.12, -1.465594, -2.193417, 0.31, 0.51, 1.07, 4.12334, 0, 0 },
	{ "Felloe", "RedOak", 1.12, -0.514648, -2.587312, 0.31, 0.51, 1.07, 4.516039, 0, 0 },
	{ "Felloe", "RedOak", 1.12, 0.514648, -2.587312, 0.31, 0.51, 1.07, 4.908739, 0, 0 },
	{ "Felloe", "Sapwood", 1.12, 1.465594, -2.193417, 0.31, 0.51, 1.07, 5.301437, 0, 0 },
	{ "Felloe", "RedOak", 1.12, 2.193417, -1.465594, 0.31, 0.51, 1.07, 5.694137, 0, 0 },
	{ "Felloe", "RedOak", 1.12, 2.587312, -0.514648, 0.31, 0.51, 1.07, 6.086836, 0, 0 },
	{ "Peg", "Iron", 1.306, 2.573, 0, 0.105, 0.23, 0.23, 0, 1, 0 },
	{ "Peg", "Iron", 1.306, 0, 2.573, 0.105, 0.23, 0.23, 1.570796, 1, 0 },
	{ "Peg", "Iron", 1.306, -2.573, 0, 0.105, 0.23, 0.23, 3.141593, 1, 0 },
	{ "Peg", "Iron", 1.306, 0, -2.573, 0.105, 0.23, 0.23, 4.712389, 1, 0 },
	{ "Boss", "Heartwood", 1.27, 0, 0, 0.38, 2.31, 2.31, 0, 1, 0 },
	{ "Boss", "Sapwood", 1.504, 0, 0, 0.21, 1.89, 1.89, 0, 1, 0 },
	{ "Boss", "Pitch", 1.76, 0, 0, 0.385, 1.32, 1.32, 0, 1, 0 },
	{ "Boss", "Iron", 1.972, 0, 0, 0.15, 1.34, 1.34, 0, 1, 0 },
	{ "Boss", "EndGrain", 2.133, 0, 0, 0.23, 0.91, 0.91, 0, 1, 0 },
	{ "Pier", "Footing", 2.644, -2.92, 0, 0.995, 1.92, 2.45, 0, 0, 1 },
	{ "Post", "Heartwood", 2.644, -1.16, 0, 0.579, 2.31, 0.635, 0, 0, 1 },
	{ "Pillow", "Iron", 2.644, 0, 0, 0.592, 1.04, 1.04, 0, 1, 1 },
	{ "Cap", "Brass", 2.969, 0, 0, 0.14, 0.726, 0.726, 0, 1, 1 },
	{ "Brace", "RedOak", 2.644, -1.266, -0.481, 0.377, 1.86, 0.316, 0.508, 0, 1 },
	{ "Brace", "RedOak", 2.644, -1.266, 0.481, 0.377, 1.86, 0.316, -0.508, 0, 1 },
}

local bearing = {
	{ "shaft", "Heartwood", 3.22, 0, 6.55, 0.868, 0 },
	{ "bandA", "Iron", 0.38, 0, 0.18, 1.02, 0 },
	{ "bandB", "Iron", 6.09, 0, 0.18, 1.02, 0 },
	{ "flangeA", "Sapwood", 6.4, 0, 0.38, 1.48, 0 },
	{ "bearingA", "Iron", 6.61, 0, 0.19, 1.56, 0 },
	{ "plug", "Brass", 6.74, 0, 0.21, 0.96, 0 },
	{ "postS", "Heartwood", 6.38, -1.12, 1.55, 1.64, 1 },
	{ "skirtS", "Sapwood", 6.38, -1.67, 0.41, 2.18, 1 },
	{ "bootS", "Footing", 6.38, -2.71, 1.7, 2.84, 1 },
}
local materials = { Footing = M.Slate, Iron = M.Metal, Brass = M.Metal }
for _, r in ipairs(members) do
	local name, color = r[1], r[2]
	local fixed = r[11] == 1 or name == "Core" or name == "Boss" or name == "Spindle"
	local parent = fixed and bed or rotor
	local shape = r[10] == 1 and Enum.PartType.Cylinder or nil
	block(
		parent,
		name,
		palette[color],
		V(r[6], r[7], r[8]),
		C(hub) * C(r[3], r[4], r[5]) * A(r[9], 0, 0),
		materials[color] or M.Wood,
		fixed,
		shape
	)
end
rotor.WorldPivot = C(hub)
for _, r in ipairs(bearing) do
	local name, color, x, h, w, d, up = table.unpack(r)
	local at = C(hub + V(3.02 + x, h, 0)) * A(0, 0, up == 1 and math.pi * 0.5 or 0)
	block(bed, name, palette[color], V(w, d, d), at, materials[color] or M.Wood, true, Enum.PartType.Cylinder)
end
-- Off-axis approach. Three solid rocks and a continuous visible drum/core, no hidden platform.
for i, r in ipairs({ { 7.64, 1.19, 42.6, 2.31, 2.27 }, { 6.76, 1.44, 40.95, 2.13, 1.87 }, { 5.87, 1.88, 39.93, 1.49, 1.7 } }) do
	block(
		bed,
		"Millstone",
		Color3.fromRGB(134 - i * 7, 126 - i * 6, 106 - i * 5),
		V(r[4], r[2] + 1.55, r[5]),
		C(r[1], (r[2] - 1.55) / 2, r[3]) * A(0, -i * 0.35, 0),
		M.Slate,
		true
	)
end
local rgba = Color3.fromHex
local function flow(p, i, loop, tr)
	p:SetAttribute("Index", i)
	p:SetAttribute("Loop", loop)
	p.Transparency = tr
end
-- Seven stud spill at the north cliff. Broad backing broken into uneven cool threads.
local function path(x, t, dz)
	return V(x, 38 - 38 * t * t, -79 + 7 * t + dz)
end
local function sheet(x, width, thick, dz, col, steps)
	for j = 1, steps do
		local a, b = path(x, (j - 1) / steps, dz), path(x, j / steps, dz)
		local dy, dz2 = a.Y - b.Y, b.Z - a.Z
		local cf = C((a + b) * 0.5) * A(-math.atan2(dz2, dy), 0, 0)
		local p = block(falls, "Flow", rgba(col), V(width, (a - b).Magnitude + 0.11, thick), cf, M.SmoothPlastic, false)
		p.Reflectance = 0.035
	end
end
sheet(0, 8.97, 1.36, 0, "388F9C", 8)
for _, r in ipairs({
	{ -3.81, 1.29, 0.19, 0.64, "5CBAC2" },
	{ -2.68, 0.82, 0.26, 0.597, "54ADB9" },
	{ -1.88, 0.81, 0.18, 0.68, "67BDC0" },
	{ -0.45, 1.76, 0.19, 0.655, "51B4C3" },
	{ 0.96, 0.96, 0.18, 0.698, "56A7B6" },
	{ 2.66, 1.31, 0.16, 0.668, "61BCC4" },
	{ 3.82, 0.811, 0.15, 0.642, "51ADBA" },
}) do
	sheet(r[1], r[2], r[3], r[4], r[5], 8)
end
block(falls, "Crest", rgba("76C8CA"), V(9, 0.63, 3.17), C(0, 37.65, -79.95))
local rng = Random.new(704039)
for i = 1, 18 do
	local t = 0.14 + 0.8 * (i * 0.617 % 1)
	local p = block(
		falls,
		"Streak",
		rgba("CEEDE6"),
		V(rng:NextNumber(0.082, 0.27), rng:NextNumber(1.1, 3.22), 0.067),
		C(path(rng:NextNumber(-4.17, 4.17), t, 1.05)) * A(-math.atan2(7, 76 * t), 0, 0)
	)
	flow(p, i, rng:NextNumber(1.68, 2.13), 0.54)
end
for i = 1, 26 do
	local d = rng:NextNumber(0.36, 1.17)
	local p = block(
		falls,
		"Foam",
		rgba(i % 3 == 0 and "A0DBD7" or "D4EEE4"),
		V(d, d, d),
		C(rng:NextNumber(-4.89, 4.89), 0.08, rng:NextNumber(-72.35, -70.38)),
		nil,
		false,
		Enum.PartType.Ball
	)
	p.Transparency = 0.22
end
for i = 1, 18 do
	local d = rng:NextNumber(0.085, 0.24)
	local p = block(
		falls,
		"Spray",
		rgba("E0FFF5"),
		V(d, d, d),
		C(rng:NextNumber(-4.67, 4.67), 0.05, rng:NextNumber(-71.85, -70.63)),
		nil,
		false,
		Enum.PartType.Ball
	)
	flow(p, i, rng:NextNumber(0.655, 0.955), 0.12)
end
for i = 1, 9 do
	local p = block(
		falls,
		"Ripple",
		rgba("D1F7DF"),
		V(rng:NextNumber(0.16, 0.49), 0.055, rng:NextNumber(0.33, 0.66)),
		C(rng:NextNumber(-5.81, -3.27), 0.096 + i * 0.004, rng:NextNumber(40.41, 41.32))
	)
	flow(p, i, rng:NextNumber(1.15, 1.64), 0.6)
end
local driver = Instance.new("LocalScript")
driver.Name = label
driver.Source = [==[
-- Local display only. Clock-driven absolute transforms avoid accumulated drift.
local rig=workspace:WaitForChild("CCWorld04Mill",45)
if not rig or workspace:GetAttribute("CCWorldBuild")~=4 then return end
local rotor=rig:WaitForChild("Rotor")
local falls=rig:WaitForChild("NorthFalls")
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local hub=rig:GetAttribute("Spindle")
local rate=rig:GetAttribute("SecondsPerTurn")
local streams={}
for _,p in ipairs(falls:GetChildren()) do
 if p.Name=="Streak" or p.Name=="Spray" or p.Name=="Ripple" then
   streams[#streams+1]={p,p.CFrame,p:GetAttribute("Index"),p:GetAttribute("Loop")}
 end
end
local clock=0
local nextUpdate=0
local step
step=game:GetService("RunService").Heartbeat:Connect(function(dt)
 if not rig.Parent or not script.Parent then step:Disconnect();return end
 clock+=dt
 if clock<nextUpdate then return end
 local camera=workspace.CurrentCamera
 if not camera or workspace:GetAttribute("CCReducedMotion")==true then nextUpdate=clock+.4;return end
 local eye=camera.CFrame.Position
 local wd=(eye-hub).Magnitude
 local fd=(eye-V(0,18,-74)).Magnitude
 local d=math.min(wd,fd)
 nextUpdate=clock+(d<85 and 1/30 or d<165 and 1/15 or d<280 and 1/9 or .4)
 if d>280 then return end
 local now=workspace:GetServerTimeNow()
 -- This is an undershot wheel. At bottom the float travels downstream (+Z).
 if wd<185 then rotor:PivotTo(C(hub)*A(-math.pi*2*((now%rate)/rate),0,0)) end
 for _,s in ipairs(streams) do
  local p,rest,i,period=s[1],s[2],s[3],s[4]
  local u=(now/period+i*.617)%1
  if p.Name=="Streak" and fd<280 then
   local t=.13+.838*u
   p.CFrame=C(rest.X,38-38*t*t,-79+7*t+1.05+(.035*(i%3)))*A(-math.atan2(7,76*t),0,0)
   p.Transparency=.43+.54*math.abs(2*u-1)^5
  elseif p.Name=="Spray" and fd<156 then
   p.CFrame=rest+V(.55*math.sin(i)*u,(4.25+i%5)*u*(1-u),u*(1.1+.29*(i%4)))
  elseif p.Name=="Ripple" and wd<95 then
   p.CFrame=rest+V(.12*math.sin(i+u*2.6),0,1.66*u)
   p.Transparency=.98-.55*math.sin(u*math.pi)
  end
 end
end)


]==]
assert(#rotor:GetChildren() == 86 and #bed:GetChildren() == 36, "Geometry count changed")
rig.Parent = workspace
driver.Parent = players
return { label = label, rotating = #rotor:GetChildren(), fixed = #bed:GetChildren(), water = #falls:GetChildren() }
