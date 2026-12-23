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
-- Evaluate authored routes against live mesh collision, including camera shoulders.
local surface = RaycastParams.new()
surface.FilterType = Enum.RaycastFilterType.Include
surface.FilterDescendantsInstances = { T }
surface.IgnoreWater = false
local all = RaycastParams.new()
all.RespectCanCollide = true
all.IgnoreWater = false
local report = {
	routes = {},
	total = 0,
	dry = 0,
	range = 0,
	missing = 0,
	roof = 0,
	buried = 0,
	discontinuity = 0,
	obstacles = 0,
	exposure = 0,
	wet = 0,
	issues = {},
	endpoints = {},
	pads = {},
}
local function near(n)
	return math.round(n * 10) * 0.1
end
local function hit(q, p)
	return workspace:Raycast(q + V(0, 9, 0), V(0, -22, 0), p)
end
for i, r in routes do
	local a =
		{ id = i, name = r.name, samples = 0, range = 0, worst = 0, roof = 999, maxstep = 0, issues = 0, obstacles = 0, visible = 0 }
	local last, lastHit
	local function issue(pt, n, detail)
		report[n] += 1
		a.issues += 1
		if #report.issues >= 55 or a.issues > 7 then
			return
		end
		table.insert(report.issues, { i, n, near(pt.X), near(pt.Y), near(pt.Z), detail })
	end
	for j = 2, #r.p do
		local va, vb = r.p[j - 1], r.p[j]
		local d = vb - va
		local count = math.ceil(d.Magnitude / 3)
		local side = V(-d.Z, 0, d.X).Unit
		a.range += d.Magnitude
		report.range += d.Magnitude
		for k = (j == 2 and 0 or 1), count do
			local p = va:Lerp(vb, k / count)
			for l = -1, 1 do
				local q = p + side * (l * 2.25)
				report.total += 1
				a.samples += 1
				local f = hit(q, surface)
				if not f then
					issue(q, "missing", l)
					continue
				end
				if f.Material == M.Water then
					issue(q, "wet", l)
					continue
				end
				report.dry += 1
				local delta = abs(f.Position.Y - q.Y)
				local inFire = abs(q.X + 557) < 12 and abs(q.Z + 615) < 17
				if not inFire then
					a.worst = max(a.worst, delta)
					if delta > 3.8 then
						issue(q, "buried", near(f.Position.Y))
					end
				end
				local head = workspace:Raycast(f.Position + V(0, 1, 0), V(0, 150, 0), surface)
				if head then
					local free = head.Position.Y - f.Position.Y
					a.roof = min(free, a.roof)
					if free < 9 then
						issue(q, "roof", near(free))
					end
				elseif (q - r.p[1]).Magnitude > 48 or r.kind ~= "portal" then
					issue(q, "exposure", l)
				else
					a.visible += 1
				end
				if l == 0 then
					local h = hit(q, all)
					if h and lastHit and abs(h.Position.Y - lastHit) > 3.25 and not inFire then
						issue(q, "discontinuity", near(h.Position.Y - lastHit))
					end
					if h and lastHit and not inFire then
						a.maxstep = max(a.maxstep, abs(h.Position.Y - lastHit))
					end
					if h and last then
						for _, y in { 2, 4.65 } do
							local block = workspace:Raycast(last + V(0, y, 0), h.Position - last, all)
							if block or h.Position.Y - f.Position.Y > 2.4 then
								a.obstacles += 1
								issue(q, "obstacles", (block or h).Instance:GetFullName())
								break
							end
						end
					end
					last = h and h.Position or nil
					lastHit = last and last.Y
				end
			end
		end
	end
	if i <= 4 then
		table.insert(report.endpoints, { r.name, tostring(r.p[1]), tostring(r.p[#r.p]) })
	end
	a.range = near(a.range)
	a.maxstep = near(a.maxstep)
	a.worst = near(a.worst)
	a.roof = near(a.roof)
	table.insert(report.routes, a)
end
for i = 1, 6 do
	local c = chambers[i]
	local pad = { name = c[9], lo = 500, hi = -500, minair = 100, miss = 0, n = 0 }
	for x = c[1] - c[3], c[1] + c[3], 4 do
		for z = c[2] - c[4], c[2] + c[4], 4 do
			if spanTrough(x, z) then
				continue
			end
			local h = hit(V(x, 8, z), surface)
			local roof = workspace:Raycast(V(x, 16, z), V(0, 126, 0), surface)
			if h and roof then
				pad.lo = min(pad.lo, h.Position.Y)
				pad.hi = max(pad.hi, h.Position.Y)
				pad.minair = min(pad.minair, roof.Position.Y - h.Position.Y)
				pad.n += 1
			else
				pad.miss += 1
			end
		end
	end
	table.insert(report.pads, pad)
end
report.range = near(report.range)
return game:GetService("HttpService"):JSONEncode(report)
