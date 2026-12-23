-- Deepways / Build 10. Shared geographic centerlines: coordinates in studs, ordered X,Y,Z.
-- Stored in the local place as native Terrain on edit, not rebuilt at runtime.
local V, M, T = Vector3.new, Enum.Material, workspace.Terrain
local sqrt, abs, min, max, clamp = math.sqrt, math.abs, math.min, math.max, math.clamp
local routes = {}
local function corridor(name, rise, width, kind, points)
	local a = { name = name, height = rise, w = width / 2, kind = kind, p = {} }
	for _, node in points do
		table.insert(a.p, V(table.unpack(node)))
	end
	table.insert(routes, a)
end
-- First four routes are surface adits. The first few studs match the existing road;
-- the actual descending cut begins in the uphill bank, not the footpath.
corridor("Scoria drift", 23, 26, "portal", {
	{ -655, 114, -430 },
	{ -666, 114, -426 },
	{ -693, 104, -412 },
	{ -710, 84, -374 },
	{ -677, 64, -345 },
	{ -627, 42, -354 },
	{ -591, 24, -396 },
	{ -580, 8, -448 },
	{ -577, 8, -506 },
	{ -557, 8, -572 },
})
corridor("Rillgate sluice", 20, 21, "portal", {
	{ -28, 106, -512 },
	{ -38, 106, -512 },
	{ -72, 91, -527 },
	{ -125, 72, -540 },
	{ -171, 51, -521 },
	{ -209, 34, -526 },
	{ -246, 17, -550 },
	{ -277, 8, -552 },
	{ -300, 8, -590 },
})
corridor("Glacier stair", 27, 28, "portal", {
	{ 430, 190, -664 },
	{ 438, 190, -672 },
	{ 455, 177, -706 },
	{ 496, 153, -748 },
	{ 554, 128, -748 },
	{ 587, 99, -691 },
	{ 564, 74, -628 },
	{ 518, 50, -594 },
	{ 466, 30, -628 },
	{ 416, 10, -654 },
	{ 388, 8, -651 },
	{ 335, 8, -656 },
})
corridor("Pinion pit", 22, 23, "portal", {
	{ -382, 94, -406 },
	{ -394, 94, -406 },
	{ -425, 83, -404 },
	{ -464, 67, -391 },
	{ -508, 46, -422 },
	{ -496, 23, -482 },
	{ -446, 9, -499 },
	{ -410, 8, -520 },
	{ -375, 8, -556 },
	{ -325, 8, -592 },
})
corridor("Furnace walk", 30, 33, "fire", { { -557, 8, -572 }, { -500, 8, -569 }, { -454, 8, -546 }, { -410, 8, -520 } })
corridor("Cinder mews", 24, 28, "fire", {
	{ -557, 8, -572 },
	{ -612, 8, -580 },
	{ -651, 8, -589 },
	{ -681, 8, -620 },
	{ -666, 8, -674 },
	{ -622, 8, -698 },
	{ -562, 8, -685 },
	{ -523, 8, -659 },
	{ -466, 8, -675 },
	{ -407, 8, -680 },
	{ -374, 8, -649 },
	{ -325, 8, -638 },
	{ -325, 8, -592 },
})
corridor("Smelter span", 34, 38, "span", { { -557, 8, -572 }, { -557, 8, -646 }, { -523, 8, -659 } })
corridor(
	"Pickman's alley",
	25,
	27,
	"mine",
	{ { -410, 8, -520 }, { -404, 8, -583 }, { -407, 8, -625 }, { -407, 8, -680 } }
)
corridor("Dead end works", 21, 22, "mine", { { -404, 8, -583 }, { -466, 8, -595 }, { -482, 8, -630 } })
corridor(
	"Collapsed assay",
	22,
	24,
	"mine",
	{ { -410, 8, -520 }, { -365, 8, -492 }, { -328, 8, -476 }, { -303, 8, -485 } }
)
corridor("Whispercut", 17, 19, "secret", { { -303, 8, -485 }, { -284, 8, -504 }, { -277, 8, -552 } })
corridor(
	"Stonecutters vault",
	31,
	31,
	"mine",
	{
		{ -407, 8, -680 },
		{ -336, 8, -712 },
		{ -291, 8, -692 },
		{ -221, 8, -675 },
		{ -167, 8, -700 },
		{ -133, 8, -700 },
		{ -129, 8, -684 },
		{ -35, 8, -684 },
		{ -29, 8, -700 },
		{ 16, 8, -700 },
		{ 120, 8, -700 },
	}
)
corridor("Old weighing room", 23, 26, "mine", { { -325, 8, -638 }, { -291, 8, -692 } })
corridor("Foundry rail", 31, 20, "rail", { { -325, 8, -600 }, { 145, 8, -600 } })
corridor(
	"Hearthbelow link",
	29,
	30,
	"village",
	{ { 145, 8, -590 }, { 145, 8, -637 }, { 120, 8, -653 }, { 120, 8, -700 }, { 120, 8, -804 } }
)
corridor("Crystal colonnade", 32, 35, "gem", { { 120, 8, -700 }, { 206, 8, -700 }, { 266, 8, -691 }, { 335, 8, -656 } })
corridor(
	"Veiled north door",
	21,
	24,
	"secret",
	{ { -86, 8, -737 }, { -86, 8, -791 }, { -52, 8, -803 }, { -18, 8, -828 }, { 52, 8, -813 }, { 120, 8, -804 } }
)
corridor(
	"Feldspar shoal",
	26,
	28,
	"gem",
	{ { 120, 8, -804 }, { 197, 8, -819 }, { 259, 8, -793 }, { 276, 8, -738 }, { 266, 8, -691 } }
)
corridor(
	"Rainstone gallery",
	27,
	31,
	"gem",
	{ { 145, 8, -590 }, { 187, 8, -562 }, { 248, 8, -540 }, { 291, 8, -570 }, { 335, 8, -656 } }
)
corridor("Worn choir", 23, 25, "vault", { { -86, 8, -684 }, { -86, 8, -638 } })
corridor("Below the bells", 21, 22, "vault", { { -86, 8, -638 }, { -143, 8, -651 }, { -221, 8, -675 } })
local chambers = {
	-- Ground is eight studs above sea datum. Rectangles are guaranteed inner clearances,
	-- followed by a rough blended outer shell. Arches have separate widths and reaches.
	-- cx, cz, inner half extents XZ, taper XZ, minimum height, peak lift, type
	{ -300, -612, 35, 31, 10, 10, 38, 10, "station" },
	{ 120, -612, 35, 31, 10, 10, 38, 10, "station" },
	{ -90, -612, 213, 17, 7, 6, 31, 7, "rail" },
	{ 122, -703, 70, 45, 19, 22, 56, 19, "village" },
	{ -86, -701, 62, 49, 12, 13, 61, 18, "vault" },
	{ -86, -791, 25, 22, 9, 10, 34, 13, "secret" },
	{ -410, -525, 20, 13, 35, 30, 29, 15, "mine" },
	{ -336, -479, 7, 6, 23, 21, 23, 15, "mine" },
	{ -350, -710, 10, 9, 32, 20, 30, 7, "mine" },
	{ -558, -615, 66, 31, 40, 26, 36, 15, "fire" },
	{ -656, -650, 12, 11, 16, 27, 28, 11, "fire" },
	{ 335, -656, 32, 26, 49, 43, 48, 29, "gem" },
	{ 246, -542, 8, 7, 27, 19, 33, 16, "gem" },
	{ 185, -814, 16, 4, 23, 19, 31, 17, "gem" },
}
local function lavaZ(x)
	return -616 + 5 * math.sin((x + 559) / 25) - 3 * math.sin((x + 555) / 10)
end
local function cinder(x, z)
	return x >= -646 and x <= -475 and abs(z - lavaZ(x)) <= 9.5
end
local function spanTrough(x, z)
	return x >= -114 and x <= -106 and z >= -714 and z <= -706
end

-- Coordinates for assembled geometry: avoid the outside buffer of each station,
-- climb each railway ramp, use both built smelter bridges and pass *east* of
-- the intentionally sealed archive. The physical puzzle remains optional.
routes[14].p = {
	V(-325, 8, -592),
	V(-325, 8, -588),
	V(-300, 8, -588),
	V(-300, 8, -592.15),
	V(-300, 12, -597.92),
	V(-300, 12, -600.75),
	V(120, 12, -600.75),
	V(120, 12, -597.92),
	V(120, 8, -592.15),
	V(120, 8, -588),
	V(145, 8, -588),
	V(145, 8, -590),
}
routes[17].p = {
	V(-35, 8, -684),
	V(-56, 8, -698),
	V(-56, 8, -733),
	V(-72, 8, -747),
	V(-86, 8, -754),
	V(-86, 8, -791),
	V(-52, 8, -803),
	V(-18, 8, -828),
	V(52, 8, -813),
	V(120, 8, -804),
}
local all = RaycastParams.new()
all.RespectCanCollide = true
all.IgnoreWater = false
local terrain = RaycastParams.new()
terrain.FilterType = Enum.RaycastFilterType.Include
terrain.FilterDescendantsInstances = { T }
local function round(v)
	return math.round(v * 100) / 100
end
local report = {
	total = 0,
	dry = 0,
	length = 0,
	missing = 0,
	steep = 0,
	wall = 0,
	shallow = 0,
	incorrect = 0,
	damp = 0,
	visual = 0,
	issues = {},
	routes = {},
	interference = {},
	forest = {},
	walkable = 0,
}
local grid = {}
local function key(x, z)
	return math.floor(x / 32) * 4096 + math.floor(z / 32)
end
local function visual(n)
	if not n:IsA("BasePart") or n.CanCollide or n.Size.Magnitude < 1 then
		return
	end
	local r = n.Size.Magnitude / 2 + 1.25
	for x = math.floor((n.Position.X - r) / 32), math.floor((n.Position.X + r) / 32) do
		for z = math.floor((n.Position.Z - r) / 32), math.floor((n.Position.Z + r) / 32) do
			local b = x * 4096 + z
			grid[b] = grid[b] or {}
			table.insert(grid[b], n)
		end
	end
end
for _, n in workspace["CC10 Deepways"].depth:GetDescendants() do
	visual(n)
end
local seen = {}
local function visualProbe(q, idx)
	for _, n in grid[key(q.X, q.Z)] or {} do
		if not seen[n] then
			local p = n.CFrame:PointToObjectSpace(q):Abs() - n.Size * 0.5
			if p.X < 0.97 and p.Y < 0.97 and p.Z < 0.97 then
				seen[n] = true
				report.visual += 1
				table.insert(report.interference, { idx, n.Name, tostring(n.Position), tostring(q) })
			end
		end
	end
end
for i, r in routes do
	local a = { id = i, name = r.name, errors = 0, points = 0, worstStep = 0, minHeadroom = 99, length = 0, rows = 3 }
	local last = {}
	local function issue(n, q, detail)
		report[n] += 1
		a.errors += 1
		if #report.issues >= 100 or a.errors > 9 then
			return
		end
		table.insert(report.issues, { i, n, round(q.X), round(q.Y), round(q.Z), detail })
	end
	for j = 2, #r.p do
		local start, finish = r.p[j - 1], r.p[j]
		local d = finish - start
		local count = math.ceil(d.Magnitude / 2.5)
		local side = V(-d.Z, 0, d.X).Unit
		a.length += d.Magnitude
		report.length += d.Magnitude
		for k = (j == 2 and 0 or 1), count do
			local pt = start:Lerp(finish, k / count)
			for l = -1, 1 do
				local q = pt + side * (l * 1.36)
				report.total += 1
				a.points += 1
				local f = workspace:Raycast(q + V(0, 6.35, 0), V(0, -17.35, 0), all)
				if not f then
					issue("missing", q, l)
					continue
				end
				if f.Material == M.Water then
					issue("damp", q, l)
					continue
				end
				report.dry += 1
				if abs(f.Position.Y - q.Y) > 3.75 then
					issue("incorrect", q, f.Instance:GetFullName() .. ":" .. tostring(round(f.Position.Y)))
				end
				local roof = workspace:Raycast(f.Position + V(0, 0.45, 0), V(0, 80, 0), all)
				if roof then
					local free = roof.Position.Y - f.Position.Y
					a.minHeadroom = min(a.minHeadroom, free)
					if free < 6 then
						issue("shallow", q, roof.Instance:GetFullName())
					end
				end
				local lastPt = last[l]
				if lastPt then
					local dif = f.Position - lastPt
					local step = abs(dif.Y)
					a.worstStep = max(a.worstStep, step)
					if step > 3.1 then
						issue("steep", q, round(step))
					end
					if dif.Magnitude > 0.01 then
						for _, n in { 1.65, 4.8 } do
							local obstruction = workspace:Raycast(lastPt + V(0, n, 0), dif, all)
							if obstruction then
								issue("wall", q, obstruction.Instance:GetFullName())
								break
							end
						end
					end
				end
				if l == 0 then
					visualProbe(f.Position + V(0, 1.8, 0), i)
					visualProbe(f.Position + V(0, 3.2, 0), i)
					visualProbe(f.Position + V(0, 4.5, 0), i)
				end
				last[l] = f.Position
			end
		end
	end
	if a.errors == 0 then
		report.walkable += 1
	end
	a.length = round(a.length)
	a.worstStep = round(a.worstStep)
	a.minHeadroom = round(a.minHeadroom)
	table.insert(report.routes, a)
end
report.length = round(report.length)
return game:GetService("HttpService"):JSONEncode(report)
