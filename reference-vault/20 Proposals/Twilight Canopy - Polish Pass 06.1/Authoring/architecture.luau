-- Twilight Canopy 06.1 | fit existing joinery and give intersecting courses a shallow relief.
-- Edit only. No instance creation, parenting, new collisions, deleted surfaces, or loaded assets.
return function(parent)
	assert(game.PlaceId == 0 and game.GameId == 0 and not game:GetService("RunService"):IsRunning(), "local edit only")
	local V = Vector3.new
	local creek = workspace.CCWorld04LowerVillage
	local hall = workspace.CCWorld04EastHall
	local gallery = workspace.CCWorld04Gallery
	local inn = workspace["CC06 Twilight"].lodge
	local village = workspace["CC05 Expansion"].hamlet
	local todo = {}
	local stats = { joints = 0, seams = 0, relief = 0 }
	local function put(part, size, cf, kind)
		assert(part.Anchored and not todo[part], part.Name)
		cf = cf or part.CFrame
		if (part.Size - size).Magnitude > 0.0002 or (part.Position - cf.Position).Magnitude > 0.0002 then
			todo[part] = { size, cf }
			stats[kind] += 1
		end
	end
	local function parts(root, name, count, pick)
		local pool = {}
		for _, p in root:GetDescendants() do
			if p.Name == name and p:IsA("BasePart") and (not pick or pick(p)) then
				table.insert(pool, p)
			end
		end
		assert(#pool == count, name .. ": expected " .. count .. ", saw " .. #pool)
		return pool
	end
	local function fit(root, name, count, f, pick)
		for _, p in parts(root, name, count, pick) do
			local size, pos = f(p.Size, p.Position, p)
			put(p, size, pos and p.CFrame + (pos - p.Position), "joints")
		end
	end
	-- Well: carry posts to the ridge and fit both knee braces from their old lower joints.
	fit(inn, "Frame", 2, function(s, c)
		return V(s.X, 7.685, s.Z), V(c.X, 30.2575, c.Z)
	end)
	for _, p in parts(inn, "Brace", 2) do
		local d = math.sign(p.Position.X - 190)
		local a, b = V(190 + 3.48 * d, 31.06, 388.8), V(190 + 1.74 * d, 34.08, 388.8)
		put(p, V(0.49, 0.58, (b - a).Magnitude + 0.065), CFrame.lookAt((a + b) * 0.5, b), "joints")
	end
	-- The original timber ends stopped short of each shaft by .0975. Only inset the ends.
	fit(creek, "Visible oak lattice", 24, function(s)
		return V(s.X, s.Y, 7.51)
	end)
	fit(creek, "Dark timber eave", 2, function(s, c)
		return V(1.16, s.Y, s.Z), V(c.X, c.Y, 28 + math.sign(c.Z - 28) * 4.295)
	end)
	fit(creek, "Lamp cap", 3, function(s, c)
		local k = s.X / 0.6
		return V(s.X, 0.287 * k, s.Z), V(c.X, (c.X < -30 and 1 or 1.12) + 3.8635 * k, c.Z)
	end)
	fit(creek, "Round lookout tall pier", 6, function(s, c)
		return V(s.X, 6.18, s.Z), V(c.X, 10.725, c.Z)
	end)
	fit(gallery, "Rafter", 3, function(s)
		return V(s.X, s.Y, 9.12)
	end)
	fit(gallery, "Eave shadow", 2, function(s, c)
		return V(s.X, s.Y, 0.76), V(c.X, c.Y, -49 + math.sign(c.Z + 49) * 4.525)
	end)
	fit(hall, "Upper carved capital", 2, function(s, c)
		return V(1.43, s.Y, s.Z), V(43.125, c.Y, c.Z)
	end, function(p)
		return math.abs(p.Position.Z - 28) < 4
	end)
	fit(village, "Rose clay cupola", 1, function(s, c)
		return V(1.25, s.Y, s.Z), V(c.X, 73.565, c.Z)
	end, function(p)
		return p.Size.Y > 17.9
	end)
	fit(village, "Bellflower chime", 1, function(s, c)
		return V(0.90, s.Y, s.Z), V(c.X, 10.60, c.Z)
	end, function(p)
		return p.Position.Y > 10.3
	end)
	fit(inn, "Plate", 3, function(s, c)
		return V(0.24, s.Y, s.Z), V(c.X, 27.855, c.Z)
	end)
	fit(inn, "Log", 2, function(s, c)
		return s, V(c.X, 25.646, c.Z)
	end)
	-- Keep vertical deltas at the lodge thresholds below .05 stud; never alter route extents.
	local function seam(root, n, count, axis, target)
		for _, p in parts(root, n, count) do
			put(p, p.Size + axis * (target - p.Size:Dot(axis)), nil, "seams")
		end
	end
	local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
	seam(inn, "Loam lane", 1, Y, 4.75)
	seam(inn, "Second flight", 1, Y, 0.55)
	seam(inn, "West foot", 1, Y, 5.06)
	seam(inn, "Runners", 1, Y, 0.51)
	seam(village, "Chestnut stringer", 4, Y, 1.10)
	seam(hall, "Interior cream landing", 1, Y, 0.157)
	seam(hall, "Window horizontal muntin", 12, Z, 0.21)
	seam(inn, "Cross mullion", 7, Z, 0.60)
	seam(village, "Window stile", 12, X, 0.145)
	for _, p in parts(village, "Window rail", 12) do
		local pane = p.Parent:GetChildren()
		local width
		for _, g in pane do
			if g.Name == "Honeyed window" and (g.Position - p.Position).Magnitude < 0.3 then
				width = g.Size.Z
				break
			end
		end
		if width then
			put(p, V(0.10, 0.18, width + 0.064), nil, "seams")
		end
	end
	-- Intersecting edges of rotated arch blocks share an entire plane. Offset only those
	-- cuts by 0.03 stud a face, deterministic regardless of descendant order.
	local function relief(root, n, count, axis, base, accept)
		local q = parts(root, n, count, accept)
		table.sort(q, function(a, b)
			local u, v = a.Position, b.Position
			if u.X ~= v.X then
				return u.X < v.X
			end
			if u.Y ~= v.Y then
				return u.Y < v.Y
			end
			return u.Z < v.Z
		end)
		local done = {}
		for _, p in q do
			local used = {}
			local normal = p.CFrame:VectorToWorldSpace(axis)
			for t, rank in done do
				local delta = p.Position - t.Position
				if
					math.abs(delta:Dot(normal)) < 0.003
					and math.abs(normal:Dot(t.CFrame:VectorToWorldSpace(axis))) > 0.99999
					and delta.Magnitude <= (p.Size.Magnitude + t.Size.Magnitude) / 2
				then
					local overlap = true
					for _, o in { p, t } do
						for _, v in { o.CFrame.XVector, o.CFrame.YVector, o.CFrame.ZVector } do
							local function radius(w)
								local d = w.CFrame:VectorToObjectSpace(v)
								return V(math.abs(d.X), math.abs(d.Y), math.abs(d.Z)):Dot(w.Size) * 0.5
							end
							if math.abs(delta:Dot(v)) >= radius(p) + radius(t) - 0.001 then
								overlap = false
							end
						end
					end
					if overlap then
						used[rank] = true
					end
				end
			end
			local rank = 0
			while used[rank] do
				rank += 1
			end
			assert(rank <= 3, n)
			done[p] = rank
			put(p, p.Size + axis * (base + rank * 0.06 - axis:Dot(p.Size)), nil, "relief")
		end
	end
	relief(creek, "Arcade voussoir", 104, X, 0.89)
	relief(creek, "Sunken creek keystone", 24, X, 0.77)
	relief(creek, "Arc of the upper opening", 60, X, 0.70)
	relief(creek, "Raised rib on barrel roof", 60, X, 0.17)
	relief(creek, "Red barrel-roof clay course", 12, X, 37.68)
	relief(gallery, "Dressed voussoir", 40, X, 0.28)
	relief(gallery, "Folded drip edge", 22, X, 0.32)
	relief(hall, "Warm ring stones in entry arch", 26, X, 0.83)
	relief(inn, "Gable planks", 20, Z, 1.17)
	relief(inn, "Verge board", 4, Z, 1.15)
	relief(inn, "Golden fillet", 4, Z, 0.19)
	relief(inn, "Barrel tile roof", 5, X, 20.25)
	relief(inn, "Voussoir", 20, Z, 4.73, function(p)
		return p.Size.Z < 5.4
	end)
	relief(inn, "Well bond", 24, Y, 1.38)
	for p, edit in todo do
		p.Size = edit[1]
		p.CFrame = edit[2]
	end
	return stats
end
