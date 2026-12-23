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
-- Native art: routes, timber adits, formation chambers, old haulage works, two bridges.
return function(parent)
	assert(
		workspace:GetAttribute("CCWorldDeepways") == 10
			and game.PlaceId == 0
			and game.GameId == 0
			and not game:GetService("RunService"):IsRunning()
	)
	local C, A, F, H = CFrame.new, CFrame.Angles, CFrame.lookAt, Color3.fromHex
	local U = V(0, 1, 0)
	local mat, foot, ash, iron, brass, wood, oak, ember, ice =
		"725441", "61616C", "473B43", "283445", "C89551", "5B3C31", "A3653E", "FFA747", "75E8DB"
	local rng = Random.new(982315)
	local function rr(a, b)
		return rng:NextNumber(a, b)
	end
	local native = RaycastParams.new()
	native.FilterType = Enum.RaycastFilterType.Include
	native.FilterDescendantsInstances = { T }
	local function floorAt(v)
		local h = workspace:Raycast(v + U * 7.5, -U * 14, native)
		return h and h.Position.Y or nil
	end
	local function ceiling(v)
		local h = workspace:Raycast(v + U * 4, U * 115, native)
		return h and h.Position.Y or nil
	end
	local count, lum, crystals, adits = 0, 0, 0, {}
	local function group(o, name)
		local m = Instance.new("Model")
		m.Name = name
		m.Parent = o
		return m
	end
	local function p(o, n, f, size, col, m, solid, class)
		local q = Instance.new(class or "Part")
		q.Name = n
		q.Anchored = true
		q.Color = H(col)
		q.Material = m or M.Wood
		q.Size = size
		q.CFrame = f
		q.TopSurface = Enum.SurfaceType.Smooth
		q.BottomSurface = Enum.SurfaceType.Smooth
		q.CanCollide = solid == true
		q.CanQuery = q.CanCollide
		q.CanTouch = false
		q.CastShadow = m ~= M.Neon and size.Magnitude >= 2.6
		q.Parent = o
		count += 1
		return q
	end
	local function bar(o, n, a, b, w, h, color, mt, solid)
		local d = b - a
		if d.Magnitude < 0.08 then
			return
		end
		return p(
			o,
			n,
			F((a + b) / 2, b, abs(d.Unit.Y) > 0.98 and V(0, 0, 1) or U),
			V(w, h, d.Magnitude + 0.04),
			color,
			mt,
			solid
		)
	end
	local function bulb(part, c, power, range)
		local l = Instance.new("PointLight")
		l.Color = H(c)
		l.Brightness = power
		l.Range = range
		l.Shadows = false
		l.Parent = part
		lum += 1
		return l
	end
	local function scatter(part, color, freq, velocity)
		local e = Instance.new("ParticleEmitter")
		e.Name = "Floating fines"
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.LightEmission = 0.68
		e.LightInfluence = 0
		e.Color = ColorSequence.new(H(color))
		e.Rate = freq
		e.SpreadAngle = Vector2.new(25, 25)
		e.Lifetime = NumberRange.new(1.1, 2.7)
		e.Speed = NumberRange.new(velocity * 0.6, velocity * 1.2)
		e.RotSpeed = NumberRange.new(-57, 35)
		e.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.27, 0.18),
			NumberSequenceKeypoint.new(0.9, 0.76),
			NumberSequenceKeypoint.new(1, 1),
		})
		e.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(0.25, 0.27),
			NumberSequenceKeypoint.new(1, 0.05),
		})
		e.Acceleration = V(0.25, 0.47, 0.35)
		e.Parent = part
	end
	local function plate(o, f, txt, shade)
		local board = p(o, "Enamel place name", f, V(12.5, 2.05, 0.34), shade, M.Metal)
		local s = Instance.new("SurfaceGui")
		s.Face = Enum.NormalId.Front
		s.CanvasSize = Vector2.new(540, 89)
		s.LightInfluence = 0.13
		s.MaxDistance = 110
		s.Parent = board
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Size = UDim2.fromScale(0.94, 0.9)
		l.Position = UDim2.fromScale(0.03, 0.05)
		l.Text = string.upper(txt)
		l.TextColor3 = H("FFEBBC")
		l.TextScaled = true
		l.Font = Enum.Font.SourceSansBold
		l.Parent = s
	end
	local function flat(v)
		return V(v.X, 0, v.Z)
	end
	local function adit(o, pt, dir, w, palette, txt)
		local g = floorAt(pt) or pt.Y
		local origin = V(pt.X, g, pt.Z)
		local f = F(origin, origin - dir)
		local hh = txt and 12.8 or 11.2
		local material = if palette == 3 then M.Slate else M.Wood
		local timber = ({ "674139", "80513F", "455870", "764734" })[palette]
		local trim = ({ "BC6039", "4F9E9F", "74ADC9", "D1A64F" })[palette]
		local rock = palette == 3 and "66788F" or "565165"
		for _, s in { -1, 1 } do
			local base = f * V(s * w, 0, 0)
			local y = floorAt(base) or g
			local a = V(base.X, y - 0.48, base.Z)
			local b = f * V(s * (w - 0.62), hh, 0)
			bar(o, "Raked post", a, b, 1.15, 1.22, timber, material)
			p(o, "Mortised shoe", C(a + U * 0.79) * f.Rotation, V(1.84, 2.2, 1.94), rock, M.Cobblestone)
			bar(
				o,
				"Diagonal knee",
				f * V(s * (w - 0.4), hh - 3.6, 0),
				f * V(s * (w - 4.2), hh, 0),
				0.77,
				0.75,
				timber,
				material
			)
			p(o, "Cast shoulder", f * C(s * (w - 0.55), hh - 0.73, 0), V(1.39, 0.68, 1.47), iron, M.Metal)
			if txt then
				p(o, "Quarry shoulder", f * C(s * (w - 0.56), hh - 2.3, -0.71), V(0.84, 1.8, 0.14), trim, M.Metal)
				for _, z in { -1, 1 } do
					p(
						o,
						"Round stud",
						f * C(s * (w - 0.56), hh - 2.3 + z * 0.61, -0.84),
						V(0.29, 0.29, 0.16),
						brass,
						M.Metal
					)
				end
			end
		end
		p(o, "Crown beam", f * C(0, hh, 0), V(2 * w + 2, 1.36, 1.6), timber, material)
		if txt then
			p(o, "Stone drip cap", f * C(0, hh + 1.1, 0), V(2 * w + 2.65, 0.98, 2.3), rock, M.Slate)
			plate(o, f * C(0, hh, -1.06), txt, ({ "743828", "175461", "335C7F", "604435" })[palette])
			for _, s in { -1, 1 } do
				local l = p(
					o,
					"Pilgrim beacon",
					f * C(s * (w - 1.25), hh - 3.6, -1.02),
					V(0.8, 1.28, 0.84),
					palette == 3 and ice or "FFCA67",
					M.Neon
				)
				p(o, "Pilgrim cowl", l.CFrame * C(0, 0.86, 0), V(1.32, 0.5, 1.27), iron, M.Metal)
				bulb(l, palette == 3 and "ABE9FF" or "FFB661", 1.4, 19)
			end
		else
			local lamp = p(o, "Miner's lantern", f * C(0, hh - 1.41, 0), V(0.99, 1.42, 0.99), "FFCD7B", M.Neon)
			p(o, "Smoke bell", f * C(0, hh - 0.83, 0), V(1.4, 0.39, 1.4), iron, M.Metal)
			bulb(lamp, "FFC981", 2.16, 33)
		end
	end
	local function lamp(o, at, side, col)
		local pt = at + side
		local top = ceiling(pt)
		local floor = floorAt(pt)
		if not top or not floor or top - floor < 13 then
			return
		end
		local height = math.min(11, (top - floor) * 0.56)
		local base = V(pt.X, floor + height, pt.Z)
		bar(o, "Suspension chain", base, V(pt.X, top + 0.28, pt.Z), 0.12, 0.12, iron, M.Metal)
		local b = p(o, "Veil glass", C(base) * A(0, 0.45, 0), V(1.13, 1.37, 1.13), col, M.Neon)
		p(o, "Lamp crown", b.CFrame * C(0, 0.83, 0), V(1.52, 0.35, 1.52), iron, M.Metal)
		p(o, "Brass grate", b.CFrame * C(0, -0.79, 0), V(1.25, 0.21, 1.25), brass, M.Metal)
		bulb(b, col, 2.16, 35)
	end
	local entrances = group(parent, "Four roadheads")
	local palette = { "FF915F", "FFCB83", "90DFFA", "F5BC76" }
	local colors =
		{ fire = "F5905D", gem = "87DDFC", secret = "91E4BB", mine = "F9BF79", vault = "FFC776", village = "FFDAA4" }
	local routeModels = {}
	local portalDistance = { 14, 6.5, 15.5, 14 }
	for i, r in routes do
		local model = group(i <= 4 and entrances or parent, r.name)
		routeModels[i] = model
		if i == 14 or i == 7 then
			continue
		end
		local along = 0
		local nextAt = if i <= 4 then portalDistance[i] else 25
		local k = 0
		for j = 2, #r.p do
			local a, b = r.p[j - 1], r.p[j]
			local dir = flat(b - a).Unit
			local d = flat(b - a).Magnitude
			while nextAt <= along + d do
				local pt = a:Lerp(b, (nextAt - along) / d)
				local side = V(-dir.Z, 0, dir.X)
				local reserved = (pt.X > -158 and pt.X < -17 and pt.Z <= -647 and pt.Z > -767)
					or (pt.X > 43 and pt.X < 199 and pt.Z < -641 and pt.Z > -763)
					or (pt.X > -340 and pt.X < 160 and abs(pt.Z + 612) < 32)
					or (pt.X > -664 and pt.X < -473 and abs(pt.Z + 615) < 49)
				if not reserved then
					if k == 0 and i <= 4 then
						local w = if i == 2 then 7 else 8.4
						adit(model, pt, dir, w, i, r.name)
						model:SetAttribute("Mouth", pt)
						table.insert(adits, r.name)
					elseif
						((i == 1 or i == 4) and k % 2 == 0 or i == 8 and k % 2 == 1 or i == 9 or i == 10 or i == 13)
						and nextAt > 23
					then
						if i == 8 and k == 1 then
							pt += dir * 10
						end -- Clear the western tee by a full arch bay.
						adit(model, pt, dir, 7.6, 4, nil)
					else
						lamp(model, pt, side * (k % 2 == 0 and -4.6 or 4.6), palette[i] or colors[r.kind] or "FFC681")
					end
				end
				nextAt += if i == 11 or i == 17 then 46 else 40
				k += 1
			end
			along += d
		end
	end
	parent:SetAttribute("Cistern", V(-86, 8, -715))
	parent:SetAttribute("Hearthbelow", V(120, 8, -700))
	-- The river cuts six studs below its banks. Both real crossings clear it entirely.
	local fire = group(parent, "The slow furnace")
	local function span(title, u, v, w, style)
		local q = group(fire, title)
		local center = (u + v) / 2
		local len = (u - v).Magnitude
		local basis = F(center, v)
		for _, s in { -1, 1 } do
			local side = s * (w / 2 - 0.36)
			p(q, "Flanged girder", basis * C(side, -0.7, 0), V(0.65, 1.15, len), iron, M.Metal)
			for i = 0, 4 do
				local z = -len * 0.5 + len * i / 4
				p(q, "Sooted rail pin", basis * C(side, 1.71, z), V(0.46, 4.45, 0.52), ash, M.Metal, true)
				if i == 0 or i == 4 then
					local lamp = p(q, "Guide ember", basis * C(side, 4.02, z), V(0.69, 0.94, 0.68), "FF9B42", M.Neon)
					bulb(lamp, "FFA244", 1.36, 15)
				end
			end
			p(q, "Raised parapet", basis * C(side, 3.22, 0), V(0.51, 0.48, len + 0.7), brass, M.Metal, true)
			p(q, "Flank rail", basis * C(side, 1.63, 0), V(0.28, 0.28, len + 0.4), iron, M.Metal)
		end
		local size = math.ceil(len / 3.3)
		for k = 1, size do
			local z = (k - 0.5) * len / size - len * 0.5
			p(
				q,
				"Heat-worn flagstone",
				basis * C(0, -0.16, z),
				V(w + 0.35, 0.65, len / size + 0.012),
				k % 2 == 0 and "65545B" or "55434B",
				M.Cobblestone,
				true
			)
		end
		if style then
			for _, s in { -1, 1 } do
				for i = 1, 8 do
					local a = (i - 1) * math.pi / 8
					local b = i * math.pi / 8
					local function node(t)
						return basis * V((w * 0.5) * s, 2.6 + 6 * math.sin(t), len * 0.45 * math.cos(t))
					end
					bar(q, "Bent truss", node(a), node(b), 0.55, 0.53, "9D603C", M.Metal)
					if i < 8 then
						bar(
							q,
							"Truss tie",
							node(b),
							basis * V((w * 0.5) * s, 2.95, len * 0.45 * math.cos(b)),
							0.19,
							0.19,
							iron,
							M.Metal
						)
					end
				end
			end
		end
	end
	span("Chimney crossing", V(-557, 8.31, -595), V(-557, 8.31, -637), 12, true)
	span("Assay crossing", V(-466, 8.31, -595), V(-482, 8.31, -630), 10, false)
	for i = 0, 17 do
		local x0 = -645 + i * 9.6
		local x1 = x0 + 9.6
		local a = V(x0, 4.82, lavaZ(x0))
		local b = V(x1, 4.82, lavaZ(x1))
		local side = flat(b - a).Unit:Cross(U)
		local core = bar(fire, "Magma vein", a, b, 19, 0.91, "D74B19", M.Neon)
		core.Size += V(0, 0, 3)
		local f = F((a + b) / 2, b)
		if i % 3 == 0 then
			bulb(core, "FF6328", 2.3, 29)
			scatter(core, "FFAB43", 4, 4.7)
		end
		for s = -1, 1, 2 do
			local z = rr(0.2, 2.2) + s * 3.7
			local ribbon = p(
				fire,
				"Current",
				f * C(z, 0.48, 0) * A(0, rr(-0.31, 0.31), 0),
				V(rr(0.54, 1.99), 0.18, rr(5, 9)),
				i % 2 == 0 and "FFAF31" or "FF7017",
				M.Neon
			)
			ribbon:SetAttribute("Seed", i * 2 + s * 0.27)
			p(
				fire,
				"Scoria raft",
				f * C(s * rr(5.4, 8.6), 0.85, rr(-2, 2)) * A(rr(-0.13, 0.13), rr(-0.5, 0.5), 0.09),
				V(rr(3.5, 6), 1.6, rr(5.5, 10.8)),
				"452F3C",
				M.Basalt
			)
		end
	end
	-- A tilted fall pours from a split in the wall, terminating in the pre-cut river.
	for _, v in { { -628, -628, -630, -613, 5 }, { -508, -646, -521, -612, 4.5 } } do
		local cx, cz, destX, destZ, diam = table.unpack(v)
		local outlet = V(cx, 8, cz)
		local roof = ceiling(outlet)
		if roof then
			local a = V(cx, roof + 1, cz)
			local b = V(cx + 1.25, 15, cz + 2)
			local c = V(destX, 5.1, lavaZ(destX))
			for s = -1, 1 do
				local u = V(s * diam * 0.76, 0, 0)
				local lava =
					bar(fire, "Glass cascade", a + u, b + u, diam, 2.7, s == 0 and "FF7A26" or "A7341D", M.Neon)
				bar(fire, "Lava fan", b + u, c + u, diam, 2.4, s == 0 and "F57524" or "973327", M.Neon)
				if s == 0 then
					bulb(lava, "FF722D", 2.6, 31)
					scatter(lava, "FF8533", 3, 2)
				end
			end
			p(fire, "Scoria lip", C(b - U * 5.7) * A(0, 0.45, 0.12), V(20, 14, 17), "47303A", M.Basalt)
		end
	end
	local geode = group(parent, "The Moonhollow geode")
	local jewelset = {
		{ "21639C", "42CFED", "96EEF5" },
		{ "5F44A4", "AA75F6", "DBB5FF" },
		{ "137F88", "5DE7BD", "AAFFDE" },
		{ "53529D", "8D9DF0", "C5E7FF" },
		{ "8C5365", "EB8962", "FFCC86" },
	}
	local function crystal(model, frame, h, w, c, lit)
		local mid = frame * C(0, h * 0.35 - 0.23, 0)
		p(model, "Prismatic shaft", mid, V(w, h * 0.72, w * 0.86), c[1], M.Glass).Transparency = 0.1
		local a =
			p(model, "Luminous inclusion", mid * C(w * 0.15, 0.1, -w * 0.43), V(w * 0.32, h * 0.66, 0.07), c[2], M.Neon)
		a.Transparency = 0.28
		if lit then
			a:SetAttribute("Seed", rr(0.01, 6.28))
			bulb(a, c[2], 1.52, 29)
		end
		for _, s in { -1, 1 } do
			p(
				model,
				"Split crown",
				frame * C(0, h * 0.84 - 0.34, s * w * 0.215) * A(0, s == -1 and 0 or math.pi, 0),
				V(w, h * 0.33, w * 0.43),
				s == 1 and c[3] or c[2],
				M.SmoothPlastic,
				false,
				"WedgePart"
			)
		end
		crystals += 1
	end
	local function growth(o, x, z, ht, tone, top)
		local pos = V(x, 8, z)
		local y = top and ceiling(pos) or floorAt(pos)
		if not y then
			return
		end
		local m = group(o, top and "Pendant crystal" or "Coalescent cluster")
		local f = C(x, y, z) * A(top and math.pi or 0, rr(0, 6.2), 0)
		local c = jewelset[tone]
		local matrix = p(
			m,
			"Banded matrix",
			f * C(0, -0.25, 0) * A(-0.1, rr(-0.65, 0.65), 0.13),
			V(ht * 0.55, ht * 0.25, ht * 0.46),
			"41435E",
			M.Slate
		)
		if ht >= 16 and not top then
			scatter(matrix, c[3], 1.15, 2.3)
		end
		crystal(m, f * A(rr(-0.18, 0.18), rr(0, 3), rr(-0.24, 0.24)), ht, ht * 0.216, c, ht >= 12)
		if ht >= 9 then
			for _, s in { -1, 1 } do
				local flank = f * C(s * ht * 0.156, 0.08, ht * 0.084) * A(rr(-0.12, 0.27), rr(-0.3, 0.3), s * -0.45)
				crystal(m, flank, ht * rr(0.45, 0.71), ht * 0.137, s == 1 and c or jewelset[1], false)
			end
		end
	end
	for _, h in
		{
			{ 292, -629, 22, 3 },
			{ 301, -688, 14, 2 },
			{ 314, -702, 26, 2 },
			{ 343, -707, 18, 1 },
			{ 362, -691, 30, 1 },
			{ 379, -677, 19, 3 },
			{ 390, -632, 23, 4 },
			{ 360, -607, 16, 2 },
			{ 328, -615, 18, 3 },
			{ 311, -631, 11, 4 },
			{ 282, -664, 10, 1 },
			{ 338, -684, 12, 3 },
			{ 312, -665, 18, 3, true },
			{ 340, -640, 22, 4, true },
			{ 366, -660, 13, 1, true },
			{ 288, -685, 13, 1, true },
			{ 249, -553, 16, 1 },
			{ 237, -534, 9, 3 },
			{ 174, -827, 15, 2 },
			{ 198, -805, 12, 1 },
			{ 40, -803, 6, 2 },
			{ -274, -524, 7, 5 },
			{ -344, -463, 11, 5 },
			{ -362, -724, 11, 5 },
		}
	do
		growth(geode, table.unpack(h))
	end
	-- North and south rim columns tie floor to roof; slight inclines, stone feet.
	for _, v in
		{
			{ -617, -595 },
			{ -591, -637 },
			{ -478, -650 },
			{ -441, -518 },
			{ -367, -517 },
			{ -345, -721 },
			{ 289, -645 },
			{ 335, -696 },
			{ 381, -634 },
			{ 258, -529 },
		}
	do
		local x, z = table.unpack(v)
		local y = floorAt(V(x, 8, z))
		local top = ceiling(V(x, 8, z))
		if y and top and top - y > 18 then
			local owner = x < 0 and fire or geode
			local q = V(x, y - 1.5, z)
			local r = V(x + rr(-2, 2), top + 3, z + rr(-2, 2))
			local col = x < 0 and "4D3C48" or "424E68"
			bar(owner, "Basalt pipe", q, r, 6.6, 7.65, col, M.Basalt)
			for _, t in { 0, 0.84 } do
				bar(owner, "Natural buttress", q:Lerp(r, t), q:Lerp(r, t + 0.17), 10, 10, col, M.Rock)
			end
		end
	end
	-- A dead haulage siding, snapped trestles and tipped tubs distinguish the working
	-- passage from Stonecutters' vault. Keep every through route at least one avatar clear.
	local pit = group(parent, "Wedged ore sidings")
	local function cart(x, z, yaw, tilt)
		local ground = floorAt(V(x, 8, z))
		if not ground then
			return
		end
		local f = C(x, ground, z) * A(0, yaw, 0)
		local cart = group(pit, "Derailed ore tub")
		for s = -1, 1, 2 do
			p(cart, "Broken flat rail", f * C(s * 2.13, 0.14, 0), V(0.31, 0.47, 13.2), iron, M.Metal)
			p(cart, "Oxidised bearing", f * C(s * 2.13, 0.42, 0), V(0.57, 0.16, 13.16), brass, M.Metal)
		end
		for j = -2, 2 do
			p(cart, "Sleeper", f * C(0, 0.07, j * 2.8), V(6.13, 0.33, 1.13), wood, M.Wood)
		end
		local b = f * C(0, 1.36, 0) * A(0, 0, tilt)
		for _, s in { -1, 1 } do
			for _, t in { -1, 1 } do
				local wheel =
					p(cart, "Forged wheel", b * C(s * 2.13, 0.13, t * 2.2), V(0.48, 1.84, 1.84), iron, M.Metal)
				wheel.Shape = Enum.PartType.Cylinder
				p(cart, "Hub", b * C(s * 2.38, 0.13, t * 2.2), V(0.31, 0.78, 0.78), brass, M.Metal).Shape =
					Enum.PartType.Cylinder
			end
			p(
				cart,
				"Splayed cheek",
				b * C(s * 2.21, 2.4, 0) * A(0, 0, -s * 0.24),
				V(0.27, 2.56, 6.44),
				"805541",
				M.DiamondPlate
			)
			p(cart, "Tub lip", b * C(s * 2.48, 3.67, 0), V(0.41, 0.29, 6.8), iron, M.Metal)
			p(cart, "Splayed head", b * C(0, 2.38, s * 3.1), V(4.56, 2.5, 0.28), "704637", M.DiamondPlate)
		end
		p(cart, "Sole plate", b * C(0, 0.92, 0), V(4.2, 0.51, 6.43), iron, M.Metal)
		for _ = 1, 7 do
			p(
				cart,
				"Pyrites",
				b * C(rr(-1.31, 1.31), rr(2.6, 3.5), rr(-2.37, 2.37)) * A(rr(0, 1.25), rr(0, 1), 0),
				V(1.84, 1.58, 1.77),
				rr(0, 1) > 0.68 and "D6934C" or "3E3946",
				M.Basalt
			)
		end
	end
	cart(-426, -540, 0.35, 0.045)
	cart(-329, -462, 1.32, -0.31)
	cart(-352, -721, -1.28, 0.14)
	for _, a in { { -413, -496 }, { -378, -525 }, { -425, -549 }, { -356, -464 }, { -377, -683 }, { -477, -584 } } do
		local x, z = a[1], a[2]
		local y = floorAt(V(x, 8, z))
		if y then
			for i = 1, 6 do
				p(
					pit,
					"Discarded prop timber",
					C(x + rr(-2.6, 2.6), y + (i - 1) * 0.29, z) * A(rr(-0.07, 0.1), rr(-0.21, 0.43), rr(-0.1, 0.1)),
					V(0.72, 0.88, rr(5.87, 9.4)),
					i % 2 == 0 and oak or wood,
					M.Wood
				)
			end
		end
	end
	-- Luminous marker in the hidden ore-cut, not a text solution.
	for _, a in { { -290, -530 }, { -347, -462 }, { -402, -496 }, { -370, -718 }, { -308, -496 } } do
		local x, z = table.unpack(a)
		local y = floorAt(V(x, 8, z))
		if y then
			for j = 1, 6 do
				local footPos = V(x + rr(-3.2, 3.2), y - 0.38, z + rr(-2.8, 2.8))
				local height = rr(1.4, 3.9)
				p(pit, "Twilight stem", C(footPos + U * height * 0.5), V(0.31, height, 0.32), "E1BF91", M.Wood)
				local cap = p(
					pit,
					"Honey fungus",
					C(footPos + U * height) * A(0, rr(-1.4, 1.4), rr(-0.26, 0.26)),
					V(height * 0.7, 0.48, height * 0.68),
					j % 2 == 0 and "E5864D" or "F7BA63",
					M.Neon
				)
				if j == 3 then
					scatter(cap, "FFC274", 2, 1)
					bulb(cap, "FFB658", 0.94, 15)
				end
			end
		end
	end
	parent:SetAttribute("LiveLamps", lum)
	parent:SetAttribute("SpanCount", 2)
	parent:SetAttribute("FormationCount", crystals)
	parent:SetAttribute("SurfaceExits", #adits)
	return { partCount = count, lamps = lum, crystals = crystals, doors = adits, stoneSpans = 2 }
end
