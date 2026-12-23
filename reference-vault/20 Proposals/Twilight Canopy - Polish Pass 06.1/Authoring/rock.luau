-- 06.1 edit only. Fit talus to the saved geology rather than to noise estimates.
return function(parent)
	assert(
		not game:GetService("RunService"):IsRunning()
			and game.PlaceId == 0
			and game.GameId == 0
			and workspace:GetAttribute("CCWorldPolish") == 1,
		"local polish copy only"
	)
	local V, C, P, M = Vector3.new, CFrame.new, Color3.fromRGB, Enum.Material
	local geo = workspace["CC06 Twilight"]
	local prm = RaycastParams.new()
	prm.FilterType = Enum.RaycastFilterType.Include
	prm.FilterDescendantsInstances = { workspace.Terrain }
	prm.IgnoreWater = true
	local count = {
		surveyed = 0,
		windward = 0,
		corners = 0,
		backed = 0,
		maxGap = 0,
		tones = 0,
		capSeams = 0,
		lipSeams = 0,
		roots = 0,
		heldLow = 0,
		missing = 0,
	}
	local function floorAt(pt)
		local hit = workspace:Raycast(V(pt.X, 350, pt.Z), V(0, -425, 0), prm)
		if hit then
			return hit.Position.Y
		end
		count.missing += 1
	end
	-- The two coldest slates read as black boxes above the mill at twilight.
	-- Fixed targets avoid cumulative tints if this pass is reinstalled.
	local warmer = {
		[0x5f5365] = P(125, 104, 110),
		[0x65535d] = P(124, 99, 102),
		[0x685866] = P(132, 111, 114),
		[0x6d5860] = P(133, 108, 108),
		[0x665968] = P(131, 111, 116),
		[0x6b5961] = P(132, 106, 105),
		[0x72626d] = P(140, 120, 120),
		[0x776267] = P(141, 117, 113),
	}
	local function key(col)
		return math.round(col.R * 255) * 65536 + math.round(col.G * 255) * 256 + math.round(col.B * 255)
	end
	local function stone(base, name, frame, w, d, top, low, color, material)
		assert(low < top and low > 30, "no rock over walkways")
		local q = Instance.new("Part")
		q.Name = name
		q.Anchored = true
		q.CanCollide = false
		q.CanTouch = false
		q.CanQuery = false
		q.TopSurface = Enum.SurfaceType.Smooth
		q.BottomSurface = Enum.SurfaceType.Smooth
		q.Size = V(w, top - low, d)
		q.CFrame = frame * C(0, (top + low) / 2, 0)
		q.Color = color
		q.Material = material
		local at = floorAt(q.Position)
		assert(at and at > low + 1, "unseated mountain toe")
		assert((base.CFrame:PointToObjectSpace(q.Position) * V(1, 0, 1)).Magnitude < base.Size.Magnitude, "detached")
		q.Parent = parent
		count.roots += 1
		return q
	end
	local function inspect(base)
		assert(base.Anchored and base.CFrame.UpVector.Y > 0.999)
		count.surveyed += 1
		local cf = base.CFrame
		local half = base.Size / 2
		local bottom = cf.Y - half.Y
		local planar = cf - V(0, cf.Y, 0)
		local mill = cf.X <= -150 and cf.X >= -220 and cf.Z >= -160 and cf.Z <= -100
		if mill then
			count.windward += 1
		end
		local corners = {}
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				local probe = planar * V(sx * (half.X - 0.8), 0, sz * (half.Z - 0.8))
				local y = floorAt(probe)
				if not y then
					continue
				end
				count.corners += 1
				local gap = bottom - y
				count.maxGap = math.max(count.maxGap, math.round(gap * 10) / 10)
				if gap > (mill and 3 or 10) then
					table.insert(corners, { gap = gap, sx = sx, sz = sz })
				end
			end
		end
		table.sort(corners, function(a, b)
			return a.gap > b.gap
		end)
		-- Only seat the exposed corners. Never mask a low cave, village or climbing route.
		for i, corner in ipairs(corners) do
			if i > 2 then
				break
			end
			if bottom < 74 then
				count.heldLow += 1
				continue
			end
			local sx, sz = corner.sx, corner.sz
			local w = half.X * (i == 1 and 1.05 or 0.86)
			local d = half.Z * (i == 1 and 0.93 or 0.82)
			local offset = planar * C(sx * (half.X - w * 0.46), 0, sz * (half.Z - d * 0.46))
			local frame = offset * CFrame.Angles(0, sx * sz * (i == 1 and 0.074 or -0.059), 0)
			local foot = floorAt(frame.Position)
			if not foot then
				continue
			end
			local low = math.min(foot, bottom - corner.gap)
			for _, u in { -1, 0, 1 } do
				for _, v in { -1, 0, 1 } do
					local y = floorAt(frame * V(u * w / 2, 0, v * d / 2))
					if y then
						low = math.min(low, y)
					end
				end
			end
			if low < 36 then
				count.heldLow += 1
				continue
			end
			local top = bottom + math.min(half.Y * 0.79, 5 + corner.gap * 0.26)
			local hue = base.Color:Lerp(P(142, 114, 106), i == 1 and 0.39 or 0.22)
			local q = stone(base, "Rooted strata • heel", frame, w, d, top, low - 4.25, hue, M.Rock)
			local heel = base.CFrame:PointToObjectSpace(V(q.Position.X, top, q.Position.Z))
			assert(
				math.abs(heel.X) < half.X and math.abs(heel.Z) < half.Z and math.abs(heel.Y) < half.Y,
				"missed shoulder"
			)
			count.backed += 1
			-- Two setbacks only on the most visible long drops. This breaks up
			-- the vertical seam while preserving the broad original crown.
			if mill and corner.gap > 16 and i == 1 and w > 12 and d > 10 then
				local toe = frame * C(w * 0.26 * sx, 0, d * 0.32 * sz) * CFrame.Angles(0, 0.19 * sx, 0)
				local ground = floorAt(toe.Position)
				local ledge = bottom - corner.gap * 0.27
				if ground and ground > 37 and ground + 4 < ledge and ledge > low then
					local minY = ground
					for _, u in { -1, 1 } do
						for _, v in { -1, 1 } do
							minY = math.min(minY, floorAt(toe * V(u * w * 0.375, 0, v * d * 0.34)) or ground)
						end
					end
					if minY > 36 then
						stone(
							q,
							"Rooted strata • split toe",
							toe,
							w * 0.75,
							d * 0.68,
							ledge,
							minY - 4.5,
							hue:Lerp(P(123, 100, 96), 0.41),
							M.Slate
						)
					end
				end
			end
		end
	end
	local peaks = {}
	local caps = {}
	for _, p in geo.classic_faces:GetChildren() do
		if not p:IsA("BasePart") or not p.Anchored then
			continue
		end
		local co = warmer[key(p.Color)]
		if co and p.Position.Y > 75 then
			p.Color = co
			count.tones += 1
		end
		if p.Name:match("higher split$") then
			table.insert(peaks, p)
		end
		if p.Name == "Thin heath cap" then
			table.insert(caps, p)
		end
		if p.Name:match("grounded fracture$") then
			inspect(p)
		end
	end
	for _, p in geo.seams:GetChildren() do
		if p:IsA("BasePart") and p.Name == "Deep rock shoulder" then
			-- Keep the existing footing. The mill shoulder crest was just .001
			-- above the lip; recess below both the lip and the underlying slab.
			if (p.Position - V(-155, 120.23455, -118)).Magnitude < 0.05 then
				local old = p.CFrame
				p.Size -= V(0, 1.21, 0)
				p.CFrame = old - V(0, 0.605, 0)
				count.lipSeams += 1
			end
			inspect(p)
		end
	end
	-- Lift only the top of a nearly coplanar turf cap. The buried face stays put.
	for _, cap in caps do
		for _, peak in peaks do
			local t = peak.CFrame:PointToObjectSpace(cap.Position)
			local offset = t.Y + (cap.Size.Y - peak.Size.Y) / 2
			if math.abs(t.X) < 4 and math.abs(t.Z) < 0.5 and math.abs(offset) < 0.18 and peak.Position.Y > 85 then
				local delta = 0.35 - offset
				local old = cap.CFrame
				cap.Size += V(0, delta, 0)
				cap.CFrame = old + V(0, delta * 0.5, 0)
				count.capSeams += 1
				break
			end
		end
	end
	return count
end
