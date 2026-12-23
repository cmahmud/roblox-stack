-- Fresh creek stage. Video anchors 01:38–01:53 and 09:18–09:39.
assert(
	workspace:GetAttribute("CCWorldBuild") == 4
		and game.PlaceId == 0
		and game.GameId == 0
		and not game:GetService("RunService"):IsRunning()
)
assert(not workspace:FindFirstChild("CCWorld04LowerVillage"))
local root = Instance.new("Model")
root.Name = "CCWorld04LowerVillage"
local V, C, H = Vector3.new, CFrame.new, Color3.fromHex
local function model(n)
	local g = Instance.new("Model")
	g.Name = n
	g.Parent = root
	return g
end
local function p(g, n, cf, sz, color, mat, solid, k)
	local a = Instance.new(k or "Part")
	a.Name = n
	a.CFrame = typeof(cf) == "CFrame" and cf or C(cf)
	a.Size = sz
	a.Color = H(color)
	a.Material = Enum.Material[mat]
	a.Anchored = true
	a.CanCollide = solid == true
	a.CanQuery = true
	a.CanTouch = false
	a.TopSurface = Enum.SurfaceType.Smooth
	a.BottomSurface = Enum.SurfaceType.Smooth
	a.Parent = g
	return a
end
local function len(g, n, a, b, w, h, col, mat, solid)
	return p(g, n, CFrame.lookAt((a + b) / 2, b), V(w, h, (a - b).Magnitude + 0.035), col, mat, solid)
end
local function disk(g, n, x, y, z, d, th, col, mat, solid)
	local a = p(g, n, C(x, y, z) * CFrame.Angles(0, 0, math.pi / 2), V(th, d, d), col, mat, solid)
	a.Shape = Enum.PartType.Cylinder
	return a
end
local bridge = model("Old Creek Crossing")
local x0, x1, z0, z1, y = -22.4, 22.4, 23.6, 32.4, 1.12
p(bridge, "Flagstone floor, uninterrupted", V(0, y - 0.24, 28), V(44.8, 0.48, 8.8), "CEB287", "Limestone", true)
for i = 0, 11 do
	local x = -20.55 + i * 3.71
	for j = 0, 1 do
		p(
			bridge,
			"Dressed flagstones",
			V(x, y + 0.013, 25.86 + j * 4.29),
			V(3.67, 0.036, 4.23),
			(i + j) % 2 == 0 and "DCC296" or "D0B383",
			"Limestone",
			false
		)
	end
end
local mortar = { "AE804F", "B48856", "C6955E", "BD8C56" }
for _, z in ipairs({ z0 + 0.42, z1 - 0.42 }) do
	for i = 0, 4 do
		local x = -17 + i * 8.50
		p(bridge, "Ochre arcade shaft", V(x, 3.43, z), V(1.07, 4.64, 1.03), mortar[1 + i % 4], "Sandstone", true)
		p(bridge, "Carved pale springer", V(x, 5.73, z), V(1.27, 0.29, 1.30), "C9A779", "Limestone", false)
		p(bridge, "Plaster pier shoe", V(x, 1.40, z), V(1.34, 0.47, 1.31), "C5A172", "Limestone", false)
		if i < 4 then
			for j = 0, 12 do
				local function point(t)
					local u = t / 13
					return V(x + 8.5 * u, 4.76 + 2.43 * math.sqrt(math.max(0, 1 - (u * 2 - 1) ^ 2)), z)
				end
				len(
					bridge,
					"Arcade voussoir",
					point(j),
					point(j + 1),
					0.89,
					0.52,
					j % 2 == 0 and "D5AE7A" or "D9B988",
					"Limestone",
					false
				)
			end
			for _, h in ipairs({ 1.76, 2.41, 3.03 }) do
				len(
					bridge,
					"Visible oak lattice",
					V(x + 0.65, h, z),
					V(x + 7.85, h, z),
					0.18,
					0.18,
					"765139",
					"Wood",
					true
				)
			end
			for k = 1, 5 do
				p(
					bridge,
					"Lattice baluster",
					V(x + 1.20 + k * 1.07, 2.39, z),
					V(0.125, 1.42, 0.15),
					"815A3D",
					"Wood",
					false
				)
			end
		end
	end
	len(bridge, "Dark timber eave", V(-18.85, 7.56, z), V(18.85, 7.56, z), 0.53, 0.36, "774638", "Wood", false)
end
for i = 0, 11 do
	local a, b = math.pi * i / 12, math.pi * (i + 1) / 12
	local r = 4.82
	local q0, q1 =
		V(0, 7.56 + 2.63 * math.sin(a), 28 + r * math.cos(a)), V(0, 7.56 + 2.63 * math.sin(b), 28 + r * math.cos(b))
	local edge = (q1 - q0)
	p(
		bridge,
		"Red barrel-roof clay course",
		CFrame.fromMatrix((q0 + q1) * 0.5, V(1, 0, 0), edge.Unit:Cross(V(1, 0, 0)), edge.Unit),
		V(37.68, 0.19, edge.Magnitude + 0.045),
		i % 3 == 0 and "9B5140" or "AD6049",
		"Slate",
		false
	)
	for _, x in ipairs({ -17.7, -8.7, 0, 8.7, 17.7 }) do
		len(
			bridge,
			"Raised rib on barrel roof",
			q0 + V(x, 0.107, 0),
			q1 + V(x, 0.107, 0),
			0.17,
			0.112,
			"784637",
			"Wood",
			false
		)
	end
end
for i = 0, 5 do
	local r = 2.45 * math.sqrt(1 - (i / 5.85) ^ 2)
	disk(
		bridge,
		"Small roof cupola faceted course",
		0,
		10.15 + i * 0.385,
		28,
		r * 2,
		0.42,
		i % 2 == 0 and "95574A" or "A66350",
		"Slate",
		false
	)
end
disk(bridge, "Cupola copper finial", 0, 12.55, 28, 0.38, 0.73, "807D58", "Metal", false)
-- Low open water bay below the pedestrian deck, kept separate from path collision.
for _, z in ipairs({ 23.66, 32.34 }) do
	for _, sg in ipairs({ -1, 1 }) do
		p(bridge, "Masonry bank wing", V(sg * 10, -0.60, z), V(7.0, 3.0, 0.98), "AE885E", "Sandstone", false)
	end
	for i = 0, 11 do
		local function pt(t)
			local a = math.pi * t / 12
			return V(6.9 * math.cos(a), -1.75 + 2.62 * math.sin(a), z)
		end
		len(
			bridge,
			"Sunken creek keystone",
			pt(i),
			pt(i + 1),
			0.77,
			0.61,
			i % 2 == 0 and "B78C62" or "C09969",
			"Limestone",
			false
		)
	end
end
local function lantern(g, x, z, y, scale)
	scale = scale or 1
	p(g, "Oak lamp upright", V(x, y + 2.09 * scale, z), V(0.23, 4.18, 0.26) * scale, "624638", "Wood", false)
	p(
		g,
		"Pegged lamp crossbar",
		V(x + 0.45 * scale, y + 4.06 * scale, z),
		V(1.25, 0.18, 0.20) * scale,
		"6A4B36",
		"Wood",
		false
	)
	p(g, "Lamp cap", V(x + 0.82 * scale, y + 3.80 * scale, z), V(0.6, 0.16, 0.57) * scale, "3C483D", "Metal", false)
	local a = p(
		g,
		"Warm glazed lantern",
		V(x + 0.82 * scale, y + 3.49 * scale, z),
		V(0.43, 0.52, 0.41) * scale,
		"F2C578",
		"SmoothPlastic",
		false
	)
	local l = Instance.new("PointLight")
	l.Brightness = 0.63
	l.Range = 9 * scale
	l.Shadows = false
	l.Color = H("FFE1A1")
	l.Parent = a
end
for _, x in ipairs({ -21.0, 21.0 }) do
	lantern(bridge, x, 24.05, 1.12, 0.9)
end
local well = model("Well Green")
local x, z = -33.5, 36.0
disk(well, "Broad pale circle beneath the well", x, 1.09, z, 12.25, 0.26, "D2B48A", "Cobblestone", true)
disk(well, "Inner circle stone", x, 1.24, z, 9.29, 0.21, "B4A887", "Cobblestone", true)
disk(well, "Round deep well shaft", x, 2.04, z, 4.25, 1.54, "A0805E", "Cobblestone", true)
disk(well, "Rim carved from limestone", x, 2.93, z, 4.54, 0.33, "C3A47B", "Limestone", true)
disk(well, "Cool center of well", x, 3.11, z, 3.28, 0.07, "38696A", "SmoothPlastic", false)
for _, a in ipairs({ -1, 1 }) do
	p(well, "Joist anchored in well rim", V(x + a * 1.94, 4.0, z), V(0.24, 3.92, 0.27), "755238", "Wood", false)
	p(
		well,
		"Well roof gable",
		C(x, 5.68, z + a * 0.85) * CFrame.Angles(a * math.rad(25), 0, 0),
		V(4.5, 0.23, 1.96),
		"98533D",
		"Wood",
		false
	)
end
p(well, "Gable ridge", V(x, 6.08, z), V(4.55, 0.20, 0.24), "71442E", "Wood", false)
p(well, "Axle under the well roof", V(x, 3.91, z), V(4.02, 0.21, 0.20), "664533", "Wood", false)
lantern(well, -39.0, 27.7, 1, 0.92)
local tower = model("Old Ring lookout")
local cx, cz = -41, 51
disk(tower, "Old Ring lower stone", cx, 1.15, cz, 13.1, 0.30, "B08162", "Limestone", true)
local function rad(i, r, h)
	local t = math.rad(i)
	return V(cx + math.cos(t) * r, h, cz + math.sin(t) * r)
end
for i = 0, 17 do
	local a, b = i * 20, (i + 1) * 20
	if i ~= 0 and i ~= 17 then
		len(
			tower,
			"Rust-colored fieldstone",
			rad(a, 6.2, 4.32),
			rad(b, 6.2, 4.32),
			0.74,
			6.18,
			({ "9E594A", "AD694F", "A85D4B" })[1 + i % 3],
			"Cobblestone",
			true
		)
	end
end
-- Ring-shaped upper platform with a real interior ladder well; no collision in the opening.
for j = 0, 19 do
	local a, b = j * 18, (j + 1) * 18
	local va, vb = rad(a, 4.49, 7.54), rad(b, 4.49, 7.54)
	len(tower, "Plum lookout ring flags", va, vb, 3.32, 0.37, j % 2 == 0 and "745B84" or "80648B", "Cobblestone", true)
end
local ladder =
	p(tower, "Interior ladder", C(cx, 4.21, cz + 0.52), V(1.76, 6.63, 1.40), "795635", "Wood", true, "TrussPart")
ladder.Transparency = 0.32
-- The short landing spur faces the truss; leave all other sides of the opening visible.
p(tower, "Upper ladder exit", V(cx, 7.54, cz - 1.90), V(2.62, 0.37, 2.94), "775D89", "Cobblestone", true)
for j = 0, 5 do
	local a, b = j * 60 + 30, (j + 1) * 60 + 30
	p(tower, "Round lookout tall pier", rad(a, 5.88, 10.78), V(1.27, 6.07, 1.30), "A56850", "Cobblestone", true)
	for i = 1, 10 do
		local aa, bb = rad(a, 5.88, 0), rad(b, 5.88, 0)
		local f = function(t)
			return aa:Lerp(bb, t) + V(0, 10.76 + 2.65 * math.sqrt(math.max(0, 1 - (2 * t - 1) ^ 2)), 0)
		end
		len(tower, "Arc of the upper opening", f((i - 1) / 10), f(i / 10), 0.70, 0.48, "BE8768", "Limestone", false)
	end
	for _, h in ipairs({ 8.53, 9.47 }) do
		len(tower, "Visible outlook rail", rad(a, 5.86, h), rad(b, 5.86, h), 0.32, 0.26, "785740", "Wood", true)
	end
end
local trail = model("Peach stepping stones")
for i = 0, 28 do
	local t = i / 28
	local xx = -24 - 14 * t + 2.0 * math.sin(t * 6.8)
	local zz = 31 + 20 * t
	disk(
		trail,
		"Small original peach path stone",
		xx,
		1.035,
		zz,
		0.63 + (i % 5) * 0.29,
		0.064,
		i % 3 == 0 and "D39170" or "CCA083",
		"Cobblestone",
		false
	)
	if i % 2 == 0 then
		disk(
			trail,
			"Scattered warm path stones",
			xx + 1.2,
			1.031,
			zz + 0.63,
			0.48,
			0.057,
			"BF8467",
			"Cobblestone",
			false
		)
	end
end
local spawn =
	p(trail, "Creek Trail Spawn", V(-23.7, 1.10, 49.2), V(5, 0.22, 5), "726346", "Grass", true, "SpawnLocation")
spawn.Transparency = 1
spawn.CanCollide = false
spawn.CanQuery = false
spawn.Duration = 0
spawn.Neutral = true
spawn.AllowTeamChangeOnTouch = false
root.Parent = workspace
return {
	parts = #root:GetDescendants(),
	bridgeBays = 4,
	landFirst = true,
	boatCount = 0,
	visibleRails = true,
	towerHasInternalLadderWell = true,
}
