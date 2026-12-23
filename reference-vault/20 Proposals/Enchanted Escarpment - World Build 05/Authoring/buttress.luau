-- Soil buttresses and windblown ivy at the exposed southern shelf edges.
-- Underlying solid terraces and walking routes remain unchanged.
return function(parent)
	local m = Instance.new("Model")
	m.Name = "South-facing colonnade"
	assert(not parent:FindFirstChild(m.Name))
	local V, H, C, A = Vector3.new, Color3.fromHex, CFrame.new, CFrame.Angles
	local tags = game:GetService("CollectionService")
	local function p(n, cf, size, color, mat, solid)
		local a = Instance.new("Part")
		a.Anchored = true
		a.Name = n
		a.Size = size
		a.CFrame = cf
		a.CanQuery = solid
		a.CanCollide = solid
		a.CanTouch = false
		a.TopSurface = Enum.SurfaceType.Smooth
		a.BottomSurface = Enum.SurfaceType.Smooth
		a.Material = Enum.Material[mat]
		a.Color = H(color)
		a.Parent = m
		return a
	end
	-- Each foot is embedded in the earth to y=-11; aspect and spacing deliberately vary.
	local ridges = {
		{ -172, 43, 9, 6.1, -0.14, "85553C" },
		{ -166, 29, 7.8, 10, 0.16, "714942" },
		{ -161, 20, 6, 8.2, -0.11, "9E6549" },
		{ -155, 34, 7.2, 6.9, 0.21, "884831" },
		{ -134, 13, 6.2, 7.2, -0.22, "814534" },
		{ -128, 20, 8, 4.7, 0.09, "8E5136" },
		{ -122, 8, 6, 8.8, -0.17, "815741" },
	}
	for i, r in ipairs(ridges) do
		local x, y, w, d, yaw, col = table.unpack(r)
		local foot = C(x, 0, 39.7) * A(0, yaw, 0)
		p("Cut strata", foot * C(0, (y - 11) / 2, 0), V(w, y + 11, d), col, "Ground", true)
		p(
			"Mossy crown",
			foot * C(0, y + 0.1, 0),
			V(w + 0.27, 0.76, d + 0.27),
			i % 2 == 0 and "4B7C3D" or "60903F",
			"Grass",
			true
		)
	end
	for i, v in ipairs({ { -174, 51 }, { -165, 51 }, { -157, 51 }, { -134, 23 }, { -121.4, 23 } }) do
		local x, y = table.unpack(v)
		local pivot = V(x, y, 40.7)
		local chain = 3.7 + i % 3 * 1.35
		p(
			"Thyme",
			C(x, y + 0.38, 39.43) * A(0.13, i * 0.39, 0.02),
			V(3.64, 1.17, 3.04),
			i % 2 == 1 and "589544" or "417B49",
			"Grass",
			false
		)
		for j = 1, 3 do
			local scale = 1.18 - j * 0.17
			local leaf = p(
				"Trailing ivy",
				C(pivot + V((j % 2 - 0.5) * 0.67, -chain * j * 0.49 + 0.81, 0.37)) * A(0, 0.32 * j, 0.19 * (-1) ^ j),
				V(2.52 * scale, chain * 0.63, 1.2 * scale),
				j == 1 and "357C50" or j == 2 and "357258" or "62A543",
				"SmoothPlastic",
				false
			)
			leaf:SetAttribute("Center", pivot)
			leaf:SetAttribute("Period", 4.7 + i * 0.39)
			leaf:SetAttribute("Phase", i * 0.153)
			leaf:SetAttribute("Amplitude", 0.041)
			tags:AddTag(leaf, "CC05Sway")
		end
	end
	m.Parent = parent
	return m
end
