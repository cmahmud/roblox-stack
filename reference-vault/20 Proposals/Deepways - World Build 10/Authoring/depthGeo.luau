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
-- Native edit-only 128-stud strips, with per-block bounds computed from the mask.
assert(
	game.PlaceId == 0
		and game.GameId == 0
		and workspace:GetAttribute("CCWorldHighwild") == 9
		and workspace:GetAttribute("CCWorldDeepways") == 10
		and not game:GetService("RunService"):IsRunning(),
	"Deepways 10 local Edit only"
)
assert(
	AUTHOR_MODE == "init" or (AUTHOR_MODE == "voxels" and AUTHOR_X % 128 == 0 and AUTHOR_X >= -768 and AUTHOR_X <= 512),
	"Bad Deepways stage"
)
local segments = {}
for ri, route in routes do
	local chain = 0
	for j = 2, #route.p do
		local a, b = route.p[j - 1], route.p[j]
		local dx, dz = b.X - a.X, b.Z - a.Z
		local len = sqrt(dx * dx + dz * dz)
		local w = route.w + 6
		table.insert(
			segments,
			{
				a = a,
				b = b,
				dx = dx,
				dz = dz,
				len = len,
				ri = ri,
				kind = route.kind,
				chain = chain,
				left = min(a.X, b.X) - w,
				right = max(a.X, b.X) + w,
				north = min(a.Z, b.Z) - w,
				south = max(a.Z, b.Z) + w,
			}
		)
		chain += len
	end
end
local function clip(x, z, s)
	local q = clamp(((x - s.a.X) * s.dx + (z - s.a.Z) * s.dz) / (s.len * s.len), 0, 1)
	local d = sqrt((x - s.a.X - q * s.dx) ^ 2 + (z - s.a.Z - q * s.dz) ^ 2)
	return d, s.a.Y + q * (s.b.Y - s.a.Y), s.chain + q * s.len
end
local function plan(x, z, lines, rooms)
	local best, level, crown, kind, portal = 10000, 8, -100, nil, nil
	local n = 0.62 * math.noise((x - 13) / 31, z / 26) + 0.38 * math.noise(x / 9, z / 10)
	local u = math.noise(z / 17, (x + 31) / 22)
	for _, s in lines do
		if x >= s.left and x <= s.right and z >= s.north and z <= s.south then
			local d, h, q = clip(x, z, s)
			local r = routes[s.ri]
			local w = r.w + 3.8 * n
			local isPortal = s.kind == "portal" and q < 52
			if isPortal then
				w = r.w + 1
			end
			local behind = (isPortal and q <= 0.01)
			if d < w and not behind then
				local vault = 1 - 0.51 * max(0, (d / w - 0.42) / 0.58) ^ 1.7
				local rise = r.height * vault + u * 4
				crown = max(crown, h + max(14, rise))
				if d < best then
					best = d
					level = h
					kind = s.kind
					portal = if isPortal then q else nil
				end
			end
		end
	end
	for _, c in rooms do
		local a, b = abs(x - c[1]), abs(z - c[2])
		if a <= c[3] + c[5] + 5 and b <= c[4] + c[6] + 5 then
			local w = max(0, a - c[3]) / c[5]
			local d = max(0, b - c[4]) / c[6]
			local t = sqrt(w * w + d * d)
			if t < 1 + 0.24 * n then
				local dome = max(0, 1 - (a / (c[3] + c[5])) ^ 2 - (b / (c[4] + c[6])) ^ 2)
				crown = max(crown, 8 + max(15, c[7] * (1 - 0.48 * t ^ 1.7) + dome * c[8] + u * 5))
				kind = c[9]
				if not portal then
					level = 8
				end
			end
		end
	end
	if not kind then
		return nil
	end
	if cinder(x, z) then
		level = 2
		kind = "cinders"
	elseif spanTrough(x, z) then
		level = 6
		kind = "trough"
	end
	local floorMat = if kind == "fire" or kind == "cinders"
		then M.Basalt
		elseif kind == "vault" or kind == "secret" or kind == "trough" then M.Sandstone
		elseif kind == "station" or kind == "rail" then M.Pavement
		elseif kind == "village" then M.Cobblestone
		elseif kind == "gem" and u > 0.03 then M.Limestone
		elseif kind == "mine" and u > 0.15 then M.Ground
		else M.Slate
	return { ground = level - 2, top = crown + 2, entry = portal, mat = floorMat, near = best }
end
local function block(x0, z0)
	local lines, rooms = {}, {}
	for _, s in segments do
		if s.left < x0 + 128 and s.right > x0 and s.north < z0 + 96 and s.south > z0 then
			table.insert(lines, s)
		end
	end
	for _, c in chambers do
		if abs(c[1] - x0 - 64) < c[3] + c[5] + 70 and abs(c[2] - z0 - 48) < c[4] + c[6] + 54 then
			table.insert(rooms, c)
		end
	end
	if #lines == 0 and #rooms == 0 then
		return
	end
	local lo, hi = 1024, -1024
	local g = {}
	for i = 1, 32 do
		g[i] = {}
		for k = 1, 24 do
			local p = plan(x0 + 4 * i - 2, z0 + 4 * k - 2, lines, rooms)
			if p then
				lo = min(lo, math.floor((p.ground - 8) / 4) * 4)
				hi = max(hi, math.ceil((p.top + 24) / 4) * 4)
				g[i][k] = p
			end
		end
	end
	if lo > hi then
		return
	end
	local reg = Region3.new(V(x0, lo, z0), V(x0 + 128, hi, z0 + 96))
	local ch = T:ReadVoxelChannels(reg, 4, { "SolidMaterial", "SolidOccupancy", "LiquidOccupancy" })
	local ny = (hi - lo) / 4
	local count = 0
	for i = 1, 32 do
		local mat, solid, liq = ch.SolidMaterial[i], ch.SolidOccupancy[i], ch.LiquidOccupancy[i]
		for k, p in g[i] do
			local upper = lo
			for j = ny, 1, -1 do
				if solid[j][k] > 0.005 then
					upper = lo + 4 * (j - 1 + solid[j][k])
					break
				end
			end
			local bed, cap = p.ground, p.top
			local outlet = p.entry and upper <= cap + 12
			if outlet then
				cap = upper + 4
			else
				cap = min(cap, upper - 10)
			end
			-- Never excavate a lake, move a road shoulder up or punch a hole in a non-portal roof.
			if p.entry and p.entry < 13 and upper <= bed + 2 then
				continue
			end
			if (cap - bed < 11 and not outlet) or upper <= bed then
				continue
			end
			for j = max(1, math.floor((bed - lo) / 4)), min(ny, math.ceil((cap - lo) / 4)) do
				local base = lo + 4 * (j - 1)
				local a = clamp((bed - base) / 4, 0, 1)
				local b = clamp((base + 4 - cap) / 4, 0, 1)
				if liq[j][k] > 0.001 then
					error(("Wet shaft blocked %d %d %d"):format(x0 + i * 4 - 2, base, z0 + k * 4 - 2))
				end
				local f = min(solid[j][k], max(a, b))
				if f < 0.005 then
					solid[j][k] = 0
					mat[j][k] = M.Air
				elseif a > 0.001 then
					solid[j][k] = f
					mat[j][k] = p.mat
				else
					solid[j][k] = f
				end
				liq[j][k] = 0
			end
			count += 1
		end
	end
	if count > 0 then
		T:WriteVoxelChannels(
			reg,
			4,
			{ SolidMaterial = ch.SolidMaterial, SolidOccupancy = ch.SolidOccupancy, LiquidOccupancy = ch.LiquidOccupancy }
		)
	end
end
if AUTHOR_MODE == "voxels" then
	for z = -864, -384, 96 do
		block(AUTHOR_X, z)
	end
end
