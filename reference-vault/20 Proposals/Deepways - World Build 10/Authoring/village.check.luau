-- Local Edit: sample the real colliders at three offsets, respecting all prior geometry.
local g = workspace["CC10 Deepways"].village
local V = Vector3.new
local rp = RaycastParams.new()
rp.RespectCanCollide = true
local r = { parts = 0, seats = 0, obstructions = 0, unsafe = 0, samples = 0, routes = {}, lights = 0, issues = {} }
local function audit(name, y, points)
	local total, prev, step = 0, nil, 0
	for i = 2, #points do
		local a, b = points[i - 1], points[i]
		local n = math.ceil((b - a).Magnitude)
		local shift = V(b.Z - a.Z, 0, a.X - b.X).Unit
		for j = 0, n do
			local p = a:Lerp(b, j / n)
			for _, dx in { 0, 1.33, -1.33 } do
				local loc = p + dx * shift + V(0, y, 0)
				local floor = workspace:Raycast(loc + V(0, 2.1, 0), V(0, -4.21, 0), rp)
				local error = floor and math.abs(floor.Position.Y - y) or 1e3
				local head = floor and workspace:Raycast(floor.Position + V(0, 0.10, 0), V(0, 6.2, 0), rp)
				local dy = dx == 0 and floor and prev and math.abs(floor.Position.Y - prev) or 0
				if dx == 0 and floor then
					prev = floor.Position.Y
				end
				step = math.max(step, dy)
				if error > 1.12 or head or dy > 1.12 then
					r.obstructions += 1
					if #r.issues < 16 then
						table.insert(
							r.issues,
							{
								name,
								tostring(loc),
								floor and floor.Instance.Name or "void",
								error,
								dy,
								head and head.Instance.Name or "-",
							}
						)
					end
				end
				total += 1
			end
		end
	end
	r.samples += total
	r.routes[name] = { samples = total, maxStep = step }
end
local function P(x, z)
	return V(x, 0, z)
end
local function height(n)
	return g[n]:GetAttribute("Floor").Y
end
local below = height("Lampwick Lanes")
audit("Library", height("Vesper Registry"), { P(-167, -626), P(-167, -637.25), P(-174.72, -637.25) })
audit("Gateside", height("Saffron Arcade"), { P(-120, -626), P(-120, -639.1) })
audit("Outfitters", height("Hushpine Outfitters"), { P(355, -540), P(355, -518.9) })
audit("Bakery", height("Lastmill Bakery"), { P(104, -545.4), P(134, -545.4) })
audit("Tavern to rooms", below, { P(71, -700), P(71, -726), P(98, -726), P(98, -700) })
audit("Glazier", below, { P(76, -700), P(76, -675) })
audit("Mill", below, { P(169, -700), P(169, -729) })
audit("Sluice", below, { P(148, -700), P(148, -717.98) })
audit("Rest", below, { P(163, -700), P(163, -679) })
audit("Haul E/W", below, { P(54, -700), P(190, -700) })
audit("Haul N/S", below, { P(120, -746), P(120, -660) })
for _, a in g:GetDescendants() do
	if a:IsA("BasePart") then
		r.parts += 1
		if a:IsA("Seat") then
			r.seats += 1
		end
		if not a.Anchored or a.CanCollide and a.Transparency > 0.84 then
			r.unsafe += 1
		end
	elseif a:IsA("PointLight") then
		r.lights += 1
	end
end
r.ok = r.parts <= 950 and r.obstructions == 0 and r.unsafe == 0
return r
