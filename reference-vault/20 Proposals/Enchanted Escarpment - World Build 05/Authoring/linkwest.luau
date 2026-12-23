-- West link: no gate, trigger, mesh, or hidden collider. Five light catenary runs.
-- Original open upper loop from old west gallery apron (-38,17,-49) to
-- (-69,17,-49) -> (-119.3,23,-49) -> Bellflower middle terrace (-127,23,-49).
return function(parent)
	local C, V, H = CFrame.new, Vector3.new, Color3.fromHex
	local model = Instance.new("Model")
	model.Name = "Springline footbridge"
	assert(not parent:FindFirstChild(model.Name))
	local function join(n, a, b, w, h, s, c, m)
		local p = Instance.new("Part")
		p.Name = n
		p.Anchored = true
		local face = CFrame.lookAt((a + b) / 2, b)
		p.Size = V(w, h, (b - a).Magnitude + 0.076)
		p.CFrame = s and face * C(0, -h / 2, 0) or face
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CanCollide = s
		p.CanQuery = s
		p.CanTouch = false
		p.Color = H(c)
		p.Material = Enum.Material[m]
		p.Parent = model
		return p
	end
	local rope = "714638"
	local posts = "5D4238"
	local brass = "EEAC4E"
	local function pt(t)
		-- One stud of camber below the straight bearing line at midspan.
		return V(-69 - 50.28 * t, 17.05 + 6 * t - 4 * t * (1 - t), -49)
	end
	for i = 0, 4 do
		local a, b = pt(i / 5), pt((i + 1) / 5)
		join("Larch springbed", a, b, 7.65, 0.56, true, i % 2 == 0 and "A17851" or "966F4C", "WoodPlanks")
		for _, s in ipairs({ -1, 1 }) do
			local hand = V(0, 2.16, 3.55 * s)
			join("Braided handline", a + hand, b + hand, 0.21, 0.21, false, rope, "Wood")
		end
	end
	for i = 0, 5 do
		local anchor = i == 0 or i == 5
		for _, s in ipairs({ -1, 1 }) do
			local p = pt(i / 5) + V(0, 0, 3.55 * s)
			local width = anchor and 0.49 or 0.29
			-- Avoid a vertical lookAt singularity: these members have a fixed basis.
			local q = join("Bridge upright", p, p + V(1, 0, 0), width, anchor and 3.6 or 2.87, false, posts, "Wood")
			q.Size = V(width, q.Size.Y, width)
			q.CFrame = C(p + V(0, anchor and 1.2 or 0.915, 0))
			if anchor then
				local cap =
					join("Brass ferrule", p - V(0.31, 0, 0), p + V(0.31, 0, 0), 0.69, 0.34, false, brass, "Metal")
				cap.CFrame += V(0, 2.75, 0)
				local back = V(i == 0 and -0.8 or 0.8, -4.4, 0)
				local tip = V(i == 0 and -5.26 or 5.26, -0.53, 0)
				join("Arch spring knee", p + back, p + tip, 0.62, 0.48, false, posts, "Wood")
			end
		end
	end
	-- Interlock at the far side of the Bellflower switchback. Split only our rear rail;
	-- the deep sides stay edged while the flat terrace now has a proper through route.
	local steps =
		assert(parent:FindFirstChild("Bellflower Steps") or workspace:FindFirstChild("Bellflower Steps", true))
	local oldEdge
	for _, p in ipairs(steps:GetDescendants()) do
		if p.Name == "Landing edge" and p:IsA("Part") and math.abs(p.Position.Z + 43.73) < 0.1 and p.Size.Z > 42 then
			assert(oldEdge == nil, "Unexpected duplicate long rail")
			oldEdge = p
		end
	end
	if oldEdge then
		local edge1 = oldEdge:Clone()
		edge1.Size = V(0.51, 0.46, 10.9)
		edge1.CFrame = C(-142.45, 25.4, -43.73) * CFrame.Angles(0, math.pi / 2, 0)
		edge1.Parent = model
		local edge2 = oldEdge:Clone()
		edge2.Size = V(0.51, 0.46, 16.4)
		edge2.CFrame = C(-110.8, 25.4, -43.73) * CFrame.Angles(0, math.pi / 2, 0)
		edge2.Parent = model
		for _, xo in ipairs({ -137, -119 }) do
			join(
				"Turn post",
				V(xo - 0.23, 24.23, -43.73),
				V(xo + 0.23, 24.23, -43.73),
				0.52,
				2.84,
				false,
				posts,
				"Wood"
			)
		end
		oldEdge:Destroy()
	end
	-- Feather the approach onto the new shelf, covering the inherited .89 stud step.
	join("Lower path cut", V(-63.5, 1.04, 24), V(-70.4, 2.11, 24), 9.8, 0.64, true, "548040", "Grass")

	model.Parent = parent
	return model
end
