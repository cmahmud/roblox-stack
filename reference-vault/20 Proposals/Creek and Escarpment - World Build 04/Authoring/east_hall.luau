-- Historic relationship, original build: hall and planted semicircle across from the well.
-- Reference: owner clip 07:33–07:57, 08:24 and 09:30–09:39.
assert(
	workspace:GetAttribute("CCWorldBuild") == 4 and game.PlaceId == 0 and not game:GetService("RunService"):IsRunning()
)
assert(not workspace:FindFirstChild("CCWorld04EastHall"))
local V, C, H = Vector3.new, CFrame.new, Color3.fromHex
local g = Instance.new("Model")
g.Name = "CCWorld04EastHall"
local function part(n, cf, s, col, m, solid)
	local a = Instance.new("Part")
	a.Name = n
	a.CFrame = typeof(cf) == "CFrame" and cf or C(cf)
	a.Size = s
	a.Color = H(col)
	a.Material = Enum.Material[m]
	a.Anchored = true
	a.CanCollide = solid == true
	a.CanQuery = true
	a.CanTouch = false
	a.TopSurface = Enum.SurfaceType.Smooth
	a.BottomSurface = Enum.SurfaceType.Smooth
	a.Parent = g
	return a
end
local function disc(n, x, y, z, d, h, col, m, solid)
	local a = part(n, C(x, y, z) * CFrame.Angles(0, 0, math.pi / 2), V(h, d, d), col, m, solid)
	a.Shape = Enum.PartType.Cylinder
	return a
end
local function line(n, a, b, w, h, col, m, solid)
	return part(n, CFrame.lookAt((a + b) / 2, b), V(w, h, (b - a).Magnitude + 0.02), col, m, solid)
end
local M = "Sandstone"
local L = "Limestone"
disc("Peach-shaped public forecourt", 39.2, 0.968, 28, 24.5, 0.22, "B99470", L, true)
disc("Cobbled order inside the forecourt", 39.2, 1.087, 28, 21.7, 0.10, "B68B67", "Cobblestone", true)
part("Dry raised hall interior", V(52, 1.29, 28), V(17.7, 0.52, 16.5), "BB9973", L, true)
part("Threshold riser", V(42.72, 1.216, 28), V(1.50, 0.35, 7.1), "CDAB83", L, true)
part("Interior cream landing", V(46.21, 1.56, 28), V(6.2, 0.04, 11.8), "CBAA82", L, false)
for i = 0, 4 do
	for j = 0, 4 do
		part(
			"Interior laid ashlar",
			V(44.85 + i * 3.25, 1.572, 21.5 + j * 3.25),
			V(3.2, 0.039, 3.2),
			(i + j) % 2 == 0 and "D2B88D" or "BFAA83",
			L,
			false
		)
	end
end
for _, z in ipairs({ 20.1, 35.9 }) do
	part("Ochre lateral wall", V(53.0, 5.94, z), V(15.65, 8.72, 0.83), "AC7849", M, true)
	part("Pale cut plinth", V(52.9, 1.83, z), V(16.6, 0.51, 1.03), "C4A17E", L, false)
	part("Wood cornice", V(52.9, 10.17, z), V(17.2, 0.51, 0.72), "79523D", "Wood", false)
	for i = 0, 2 do
		local x = 47.5 + i * 3.94
		for _, k in ipairs({ -1, 1 }) do
			local zz = z + 0.47 * k
			part("Quartered glazed window", V(x, 6.46, zz), V(2.99, 2.63, 0.16), "C29D61", "SmoothPlastic", false)
			part("Window vertical muntin", V(x, 6.46, z + 0.57 * k), V(0.14, 2.73, 0.13), "674D3D", "Wood", false)
			part("Window horizontal muntin", V(x, 6.46, z + 0.57 * k), V(3.0, 0.13, 0.13), "674D3D", "Wood", false)
			part("Stone window sill", V(x, 5.08, z + 0.55 * k), V(3.2, 0.16, 0.40), "D0AD84", L, false)
		end
	end
end
part("Eastern hall rear wall", V(60.55, 5.91, 28), V(0.72, 8.70, 16.2), "AE7C51", M, true)
part("Solid hall ceiling", V(52.0, 10.43, 28), V(18.4, 0.47, 17.5), "BE9569", "Wood", true)
-- Open west-facing arch with naturally open sightline; solid supports only on sides.
for _, z in ipairs({ 20.8, 24.2, 31.8, 35.2 }) do
	part("Porch stone shaft", V(43.05, 4.90, z), V(0.88, 6.72, 1.04), "B5824D", M, true)
	part("White column shoe", V(43.05, 1.80, z), V(1.16, 0.42, 1.26), "C2A181", L, false)
	part("Upper carved capital", V(43.05, 8.09, z), V(1.28, 0.36, 1.35), "D6B488", L, false)
end
for _, x in ipairs({ 43.05, 44.16 }) do
	for i = 0, 12 do
		local function pt(t)
			local a = math.pi * t / 13
			return V(x, 7.16 + 2.57 * math.sin(a), 28 + 3.54 * math.cos(a))
		end
		line(
			"Warm ring stones in entry arch",
			pt(i),
			pt(i + 1),
			0.83,
			0.62,
			i % 2 == 0 and "D2A471" or "DCB481",
			L,
			false
		)
	end
end
part("Portico painted wood frieze", V(42.64, 10.32, 28), V(0.77, 0.82, 17.72), "A76647", "Wood", false)
for i = 0, 8 do
	local h = 10.45 + i * 0.55
	local d = 18.0 * math.sqrt(math.max(0.045, 1 - (i / 8.55) ^ 2))
	disc("Red stepped hall dome", 52.05, h, 28, d, 0.60, i % 3 == 0 and "9A5341" or "A76049", "Slate", false)
end
disc("Roof patina finial", 52.05, 15.53, 28, 0.60, 0.80, "7B7858", "Metal", false)
for _, z in ipairs({ 21.6, 34.4 }) do
	part("Tall indoor lamp staff", V(49, 3.72, z), V(0.22, 4.44, 0.22), "654B38", "Wood", false)
	local a = part("Warm glass chamber lantern", V(49, 6.09, z), V(0.56, 0.67, 0.56), "F1C479", "SmoothPlastic", false)
	local l = Instance.new("PointLight")
	l.Color = H("FFE0A2")
	l.Range = 10
	l.Brightness = 0.46
	l.Shadows = false
	l.Parent = a
end
for _, z in ipairs({ 18.91, 37.10 }) do
	part("Raked dark planter soil", V(38.1, 1.34, z), V(6.4, 0.45, 2.22), "534839", "Ground", true)
	part("Crisp garden edge", V(38.1, 1.39, z + 1.13), V(6.47, 0.49, 0.17), "AF9673", L, true)
	for i = 0, 6 do
		local a = part(
			"Clipped low greenery",
			C(35.7 + i * 0.79, 1.83, z + math.sin(i * 2.8) * 0.23) * CFrame.Angles(0, 0.19 * i, -0.07),
			V(1.05, 0.78, 1.03),
			i % 3 == 0 and "698350" or "46693E",
			"Grass",
			false
		)
		a.Shape = Enum.PartType.Ball
	end
end
g.Parent = workspace
return { parts = #g:GetDescendants(), meaning = "east open forecourt and enterable hall", hiddenWalls = 0 }
