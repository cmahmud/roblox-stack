-- Edit-only 06.1. Lower the limb tops by 1/16 stud rather than moving either
-- landing. This also removes the thin coincident seams at Turn 5 and Turn 8.
return function(_parent)
	assert(not game:GetService("RunService"):IsRunning(), "Edit mode only")
	local pair = workspace["CC06 Twilight"].canopy["Oldbound Pair"]
	local drop, eps = 0.0625, 0.003
	local edits = {}
	local result = { corrected = 0, joins = 0, existing = 0, maxRise = 0 }
	local function top(p)
		return p.Position.Y + p.Size.Y / 2
	end
	local function single(tree, name)
		local found
		for _, child in tree:GetChildren() do
			if child.Name == name then
				assert(not found and child:IsA("Part"), "Non-unique canopy part: " .. name)
				found = child
			end
		end
		assert(
			found and found.Anchored and found.CanCollide and found.CFrame.UpVector.Y > 0.99999,
			"Unexpected deck: " .. name
		)
		return found
	end
	local function check(tree, limb, nearName, farName, y, depth)
		local p, near, far = single(tree, limb), single(tree, nearName), single(tree, farName)
		local delta = y - top(p)
		assert(math.abs(delta) < eps or math.abs(delta - drop) < eps, "Unexpected canopy plane")
		assert(math.abs(p.Size.Y + delta - depth) < eps and p.Size.X >= 6.99, "Unexpected limb profile")
		local a, b = p:GetAttribute("FloorA"), p:GetAttribute("FloorB")
		local function joined(deck, endpoint)
			assert(typeof(endpoint) == "Vector3" and math.abs(endpoint.Y - top(p)) < eps, "Stale limb marker")
			local q = deck.CFrame:PointToObjectSpace(endpoint)
			local r = p.CFrame:PointToObjectSpace(endpoint)
			assert(
				math.abs(top(deck) - y) < eps
					and math.abs(q.X) <= deck.Size.X / 2 - 0.12
					and math.abs(q.Z) <= deck.Size.Z / 2 - 0.12,
				"Deck no longer overlaps limb"
			)
			assert(math.abs(r.X) < eps and math.abs(r.Z) <= p.Size.Z / 2 - 0.06, "Detached limb endpoint")
			result.joins += 1
		end
		joined(near, a)
		joined(far, b)
		assert(math.abs((b - a).Magnitude + 0.16 - p.Size.Z) < eps, "Unexpected limb length")
		table.insert(edits, { p = p, a = a, b = b, bottom = p.Position.Y - p.Size.Y / 2, y = y, change = delta < eps })
	end
	for _, tree in pair:GetChildren() do
		if tree:IsA("Model") and tree:FindFirstChild("Heartwood stump") then
			check(tree, "Bough", "Turn 8", "Porch", 50, 3.8)
			check(tree, "Sugarbark branch", "Turn 5", "Elbow landing", 35, 3.4)
		end
	end
	assert(#edits == 4 and result.joins == 8, "Both Oldbound trees required")
	local offset = Vector3.new(0, drop, 0)
	for _, e in edits do
		local p = e.p
		if e.change then
			local frame = p.CFrame
			p.Size -= offset
			p.CFrame = frame - offset * 0.5
			p:SetAttribute("FloorA", e.a - offset)
			p:SetAttribute("FloorB", e.b - offset)
			result.corrected += 1
		else
			result.existing += 1
		end
		local rise = e.y - top(p)
		assert(math.abs(rise - drop) < eps and rise < 0.08, "Landing rise outside tolerance")
		assert(math.abs(p.Position.Y - p.Size.Y / 2 - e.bottom) < eps, "Limb underside moved")
		result.maxRise = math.max(result.maxRise, rise)
	end
	return result
end
