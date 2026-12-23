-- Sootwatch long span. East access on Ridge route 4, west access on Ridge route 11.
-- Grade is seated against measured Terrain, preserving the surface (and Scoria portal).
return function(parent)
	local W, V, F, M, H = workspace, Vector3.new, CFrame.new, Enum.Material, Color3.fromHex
	assert(
		game.PlaceId == 0
			and game.GameId == 0
			and W:GetAttribute("CCWorldDeepways") == 10
			and not game:GetService("RunService"):IsRunning()
	)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { W.Terrain }
	params.IgnoreWater = true
	local function surface(v)
		return assert(W:Raycast(V(v.X, 509, v.Z), V(0, -609, 0), params), "No abutment ground").Position
	end
	local a = surface(V(-500, 0, -338)) + V(0, 0.09, 0)
	local b = surface(V(-688, 0, -472)) + V(0, 0.09, 0)
	local av = V(a.X, 0, a.Z)
	local dir = V(b.X - a.X, 0, b.Z - a.Z)
	local len = dir.Magnitude
	dir = dir.Unit
	local side = dir:Cross(Vector3.yAxis)
	local rise = math.max(a.Y, b.Y) + 6.5
	local near = 27
	local far = len - near
	assert(math.abs(a.Y - b.Y) < 9, "Road interfaces shifted")
	local function at(t, h, s)
		return av + dir * t + V(0, h, 0) + side * (s or 0)
	end
	local function level(t)
		return if t < near
			then a.Y + (rise - a.Y) * t / near
			elseif t > far then b.Y + (rise - b.Y) * (len - t) / near
			else rise
	end
	local function top(t, s)
		return at(t, level(t), s)
	end
	local function v(t, h, s)
		return at(t, level(t) + h, s)
	end
	local steel, slate, spruce, cedar, ochre, oxide, copper, cream =
		"253743", "524B55", "503537", "905031", "D0A05A", "9E4328", "BB6C41", "FFD385"
	local group = Instance.new("Model")
	group.Name = "Sootwatch crossing"
	group.Parent = parent
	group:SetAttribute("East", a)
	group:SetAttribute("West", b)
	group:SetAttribute("EastTower", top(near))
	group:SetAttribute("WestTower", top(far))
	group:SetAttribute("ClearSpan", far - near)
	local count = 0
	local function block(n, cf, s, c, m, solid)
		local p = Instance.new("Part")
		p.Name = n
		p.Anchored = true
		p.CanCollide = solid == true
		p.CanTouch = false
		p.CanQuery = solid == true
		p.CastShadow = s.Magnitude > 2 and m ~= M.Neon
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CFrame = cf
		p.Size = s
		p.Color = H(c)
		p.Material = m or M.Wood
		p.Parent = group
		count += 1
		return p
	end
	local function cube(n, point, size, c, m, solid)
		return block(n, CFrame.lookAt(point, point + dir), size, c, m, solid)
	end
	local function beam(n, p, q, width, height, c, m, solid)
		local diff = q - p
		local up = math.abs(diff.Unit.Y) > 0.98 and side or Vector3.yAxis
		return block(n, CFrame.lookAt((p + q) / 2, q, up), V(width, height, diff.Magnitude + 0.12), c, m, solid)
	end
	local function oil(p)
		local o = cube("Amber lens", p, V(1.02, 1.59, 1.07), cream, M.Neon)
		local l = Instance.new("PointLight")
		l.Color = H("FFD594")
		l.Range = 17
		l.Brightness = 0.72
		l.Shadows = false
		l.Parent = o
		cube("Shoulder", p + V(0, 0.85, 0), V(1.49, 0.32, 1.45), steel, M.Metal)
		cube("Brass base", p - V(0, 0.88, 0), V(1.29, 0.34, 1.23), copper, M.Metal)
	end
	local function foot(t, sg, angle)
		local q = v(t, 0, sg * 5.82)
		local y0 = surface(q).Y - 3.8
		local y1 = q.Y - 0.86
		assert(y0 < y1, "Raised toe")
		cube("Abutment", V(q.X, (y0 + y1) * 0.5, q.Z), V(3.88, y1 - y0, 4.73), slate, M.Rock, true)
		cube("Capstone", q - V(0, 1.4, 0), V(4.83, 1.12, 5.19), "78625B", M.Cobblestone, true)
		if angle then
			cube("Larch pylon", q + V(0, 11.53, 0), V(1.98, 25.72, 2.22), spruce, M.Wood, true)
			for _, h in { 0.37, 7.22, 17.25, 22.93 } do
				cube("Shrunk collar", q + V(0, h, 0), V(2.19, 0.86, 2.44), h < 22 and steel or copper, M.Metal)
			end
			cube("Cable saddle", q + V(0, 24.45, 0), V(2.36, 1.97, 3.55), oxide, M.Metal)
			cube("Copper hood", q + V(0, 25.48, 0), V(2.94, 0.56, 3.82), ochre, M.Metal)
			beam("Buttress", q + V(0, 10.66, 0), q + V(0, 15.1, 0) - side * sg * 4.18, 0.92, 0.97, cedar, M.Wood, true)
			oil(q + V(0, 6, 0) - side * sg * 1.59)
			cube("Sconce", q + V(0, 5, 0) - side * sg * 0.98, V(2.08, 0.31, 0.45), steel, M.Metal)
		else
			cube("Tie iron", q + V(0, 0.44, 0), V(1.25, 2.34, 1.57), steel, M.Metal, true)
			cube("Anchor plate", q + V(0, 1.73, 0), V(1.87, 0.48, 2.26), copper, M.Metal)
		end
	end
	-- The approach slopes meet the existing roads without blocking the through paths.
	for _, leg in { { 0, near }, { near, far }, { far, len } } do
		local u, w = leg[1], leg[2]
		local p, q = top(u), top(w)
		local f = CFrame.lookAt((p + q) / 2, q)
		block(
			"Larch causeway",
			f * F(0, -0.60, 0),
			V(11.88, 1.20, (q - p).Magnitude + 0.18),
			"9F643D",
			M.WoodPlanks,
			true
		)
		for _, sg in { -1, 1 } do
			local off = sg * 5.54
			local start = math.max(u, 10.75)
			local stop = math.min(w, len - 10.75)
			beam("Deep stringer", v(u, -1.23, off), v(w, -1.23, off), 0.88, 1.66, spruce, M.Wood, true)
			beam("Side rail", v(start, 3.04, off), v(stop, 3.04, off), 0.51, 0.46, cedar, M.Wood, true)
			beam("Under rail", v(start, 1.48, off), v(stop, 1.48, off), 0.24, 0.31, copper, M.Metal, true)
		end
	end
	for i = 1, 46 do
		local t = len * i / 47
		local c = i % 4 == 0 and copper or "694037"
		cube("Plank joint", v(t, 0.013), V(10.72, 0.057, 0.102), c, M.Wood)
	end
	for _, t in { near, far } do
		cube("Cross tie", v(t, 15.38), V(15.84, 1.37, 2.05), cedar, M.Wood, true)
		cube("Lintel cap", v(t, 16.19), V(16.44, 0.39, 2.22), ochre, M.Metal)
		cube("King beam", v(t, -1.35), V(14.24, 1.25, 2.34), steel, M.Metal)
		for _, sg in { -1, 1 } do
			foot(t, sg, true)
			local dirOut = t == near and -1 or 1
			-- Distinct clasp discs facing each direction, not an instruction board.
			local pin = block(
				"Sun wheel",
				CFrame.fromMatrix(v(t + sg * 1.14, 15.06), dir, Vector3.yAxis),
				V(0.47, 3.27, 3.27),
				copper,
				M.Metal
			)
			pin.Shape = Enum.PartType.Cylinder
			local boss = block(
				"Burnished hub",
				CFrame.fromMatrix(v(t + sg * 1.43, 15.06), dir, Vector3.yAxis),
				V(0.33, 1.93, 1.93),
				ochre,
				M.Metal
			)
			boss.Shape = Enum.PartType.Cylinder
			local tie = t + dirOut * 15.38
			foot(tie, sg, false)
			beam("Backstay", v(tie, 1.66, sg * 5.82), v(t, 24.45, sg * 5.82), 0.58, 0.55, steel, M.Metal)
		end
	end
	local sections = 20
	for i = 0, sections do
		local f = i / sections
		local t = near + (far - near) * f
		local function cable(u, sg)
			return v(near + (far - near) * u, 6.28 + 18.17 * (2 * u - 1) ^ 2, sg * 5.82)
		end
		for _, sg in { -1, 1 } do
			if i > 0 then
				beam("Main cable", cable((i - 1) / sections, sg), cable(f, sg), 0.56, 0.54, steel, M.Metal)
				local t0 = near + (far - near) * (i - 1) / sections
				beam(
					"Under brace",
					v(t0, -1.3 - (i % 2) * 2.39, sg * 5.5),
					v(t, -1.3 - ((i + 1) % 2) * 2.39, sg * 5.5),
					0.52,
					0.61,
					spruce,
					M.Wood
				)
			end
			if i > 0 and i < sections then
				local high = cable(f, sg)
				beam("Rope hanger", v(t, -1.43, 5.82 * sg), high, 0.27, 0.29, "74533C", M.Fabric, true)
				cube("Keeper", high, V(0.74, 0.67, 0.84), copper, M.Metal)
				if i % 5 == 0 then
					oil(v(t, 4.27, sg * 5.74))
				end
			end
		end
		if i > 0 and i < sections and i % 2 == 1 then
			cube("Floor rib", v(t, -1.56), V(13.28, 0.88, 0.71), cedar, M.Wood)
		end
	end
	for _, sg in { -1, 1 } do
		beam("Tension chord", v(near, -3.69, sg * 5.5), v(far, -3.69, sg * 5.5), 0.74, 0.87, "603932", M.Wood)
	end
	assert(count < 355, "Long span budget")
	return { parts = count, east = tostring(a), west = tostring(b), length = len, crown = rise, clearSpan = far - near }
end
