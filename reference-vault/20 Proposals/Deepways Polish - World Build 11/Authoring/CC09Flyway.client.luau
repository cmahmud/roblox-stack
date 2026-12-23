-- Deepways 11 | movement pass
-- Highwild 09 | twin ridgetop flyways, reed tips & meltwater.
-- All birds are client-only, nonphysical shapes. No uploaded assets, controllers,
-- raycasts in an update loop, particles accumulating over time, or player cameras.
local W, Run = workspace, game:GetService("RunService")
local P = game:GetService("Players").LocalPlayer
local V, F, A, H = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex
local sin, cos, clamp, tau = math.sin, math.cos, math.clamp, math.pi * 2
local root = W:WaitForChild("CC09 Highwild", 30)
local nature = root and root:WaitForChild("nature", 20)
local routes = nature and nature:WaitForChild("Highwild crossings", 20)
if not routes then
	warn("CC09: missing migration profiles")
	return
end
local boot = W:GetServerTimeNow()
local JSON = game:GetService("HttpService")
local function profile(index)
	local q = {}
	for i, n in ipairs(string.split(routes:GetAttribute("Track" .. index), ",")) do
		q[i] = tonumber(n)
	end
	return { x = q[1], z = q[2], w = q[3], d = q[4], caps = JSON:JSONDecode(routes:GetAttribute("Heights" .. index)) }
end
local function shape(o, name, sz, col)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	p.Size = sz
	p.Color = H(col)
	p.CFrame = F(0, -800, 0)
	p.Parent = o
	return p
end
local flights = {}
for k = 1, 2 do
	local f = profile(k)
	f.list = {}
	f.group = Instance.new("Folder")
	f.group.Name = k == 1 and "Inkcap geese" or "Snowcap geese"
	f.group.Parent = routes
	-- Two offset Vs, seven blocks per bird; high contrast tips & russet bills
	-- retain their character when seen from underneath against the cloud deck.
	for i = 1, (k == 1 and 5 or 4) do
		local o = Instance.new("Model")
		o.Name = "Migrant " .. i
		o.Parent = f.group
		local back = k == 1 and "EEE4C4" or "385868"
		local cap = k == 1 and "26374C" or "F1EACC"
		local vane = k == 1 and "CBAD89" or "86A2AB"
		local dark = k == 1 and "243247" or "2F3948"
		table.insert(f.list, {
			back = shape(o, "Saddle", V(1.34, 1.03, 3.84), back),
			neck = shape(o, "Longneck", V(0.81, 0.88, 2.25), cap),
			bill = shape(o, "Bill", V(0.56, 0.43, 1.06), "D8903A"),
			left = shape(o, "Port", V(3.35, 0.34, 1.96), vane),
			right = shape(o, "Starboard", V(3.35, 0.34, 1.96), vane),
			lt = shape(o, "Primaries L", V(2.68, 0.22, 1.26), dark),
			rt = shape(o, "Primaries R", V(2.68, 0.22, 1.26), dark),
			phase = i * 1.923 + k,
			side = i % 2 == 0 and -1 or 1,
			rank = math.floor(i * 0.5),
		})
	end
	flights[k] = f
end
local function center(f, a)
	-- Between two samples, the terrain guard is already raised to the higher
	-- neighbor on both sides. Interpolate continuously without dipping below it.
	local s = (a % tau) * 64 / tau
	local i = math.floor(s)
	local u = s - i
	-- Smooth the altitude derivative at ridge samples. A convex blend
	-- of adjacent linear heights cannot overshoot; never lower the authored clearance.
	local function h(k)
		return f.caps[k % 64 + 1]
	end
	local linear = h(i) * (1 - u) + h(i + 1) * u
	local v = 1 - u
	local cubic = (
		h(i - 1) * v ^ 3
		+ h(i) * (4 - 6 * u * u + 3 * u ^ 3)
		+ h(i + 1) * (4 - 6 * v * v + 3 * v ^ 3)
		+ h(i + 2) * u ^ 3
	) / 6
	local y = math.max(linear, cubic)
	return V(f.x + f.w * sin(a), y + 4 * sin(a * 3), f.z + f.d * cos(a))
end
local parts, frames = {}, {}
local function move(p, cf)
	parts[#parts + 1] = p
	frames[#frames + 1] = cf
end
local function flight(f, k, a, t, gust, eye)
	local c = center(f, a)
	local following = if k == 1 then 1 else -1
	local step = center(f, a + 0.046 * following) - center(f, a - 0.046 * following)
	local heading = V(step.X, 0, step.Z)

	local p = CFrame.lookAt(c, c + heading) * A(clamp(math.atan2(step.Y, heading.Magnitude), -0.43, 0.43), 0, 0)
	local dist = (c - eye).Magnitude
	if dist > 730 then
		if f.group.Parent then
			f.group.Parent = nil
		end
		return c
	end
	if not f.group.Parent then
		f.group.Parent = routes
	end
	if dist > 345 and t < f.nextMove then
		return c
	end
	f.nextMove = t + 1 / 13
	local lean = 0.23 * following * cos(a) ^ 4
	for _, b in f.list do
		local ph = b.phase
		local shake = sin(t * 1.75 + ph)
		local x = b.side * b.rank * (12.1 - 2.99 * gust) + 1.66 * shake
		local y = 0.72 * math.cos(t * 2.55 + ph) + b.rank * 0.52
		local z = b.rank * (11.6 + 1.43 * sin(a + ph)) + 1.14 * sin(0.78 * t + ph)
		local frame = p * F(x, y, z) * A(0.038 * shake, 0.061 * sin(t * 1.6 + ph), lean + 0.046 * cos(ph + t))
		local beat = clamp((0.48 + sin(t * 0.83 + ph * 0.16)) * 1.48 + gust * 0.7, 0.0, 1)
		local flap = 0.119 + beat * 0.58 * sin(t * 7.38 + ph)
		local tip = 0.14 + beat * 0.48 * sin(t * 7.38 + ph - 0.84)
		move(b.back, frame)
		move(b.neck, frame * F(0, 0.23, -2.22) * A(0.19, 0, 0))
		move(b.bill, frame * F(0, 0.40, -3.59))
		local l = frame * F(-0.42, 0.1, -0.07) * A(0, -0.093, -flap)
		local r = frame * F(0.42, 0.1, -0.07) * A(0, 0.093, flap)
		move(b.left, l * F(-1.6, 0, 0))
		move(b.right, r * F(1.6, 0, 0))
		move(b.lt, l * F(-3.10, 0, 0) * A(0, 0.51, -tip) * F(-1.21, 0, 0.15))
		move(b.rt, r * F(3.10, 0, 0) * A(0, -0.51, tip) * F(1.21, 0, 0.15))
	end
	return c
end
for _, f in flights do
	f.nextMove = 0
end
local stems = {}
local function add(p)
	if not p:IsA("BasePart") or stems[p] or p.CanCollide or not p.Anchored then
		return
	end
	local pivot = p:GetAttribute("WindRoot")
	local reach = p:GetAttribute("Reach")
	if pivot then
		stems[p] = {
			rest = p.CFrame,
			pivot = F(pivot),
			delta = p.CFrame - pivot,
			phase = pivot.X * 0.12 - pivot.Z * 0.05,
			reed = p.Name == "Rock sedge",
			base = p.Color,
			lerp = p.Color,
		}
	elseif reach then
		stems[p] = { rest = p.CFrame, reach = reach, offset = p:GetAttribute("Offset") }
	end
end
local added = nature.DescendantAdded:Connect(add)
local removed = nature.DescendantRemoving:Connect(function(p)
	stems[p] = nil
end)
for _, p in ipairs(nature:GetDescendants()) do
	add(p)
end
local function colorFor(p, item, season)
	if item.reed and season == "Winter" then
		return item.base:Lerp(H("A0B7AD"), 0.80)
	end
	if item.reed and season == "Autumn" then
		return item.base:Lerp(H("C66933"), 0.54)
	end
	if not item.reed and season == "Winter" then
		return item.base:Lerp(H("D3E3E4"), 0.66)
	end
	if not item.reed and season == "Autumn" and item.base.G < 0.72 then
		return item.base:Lerp(H("DD7F31"), 0.27)
	end
	if season == "Spring" and item.base.G < 0.66 then
		return item.base:Lerp(H("7ABA52"), 0.24)
	end
	return item.base
end
local age, elapsed, weather, nextReport = 0, 0, 0, 0
local gust, wet, localStorm = 0, 0, 0
local season = "Summer"
local reducedPrev = false
local visible = {}
local lead1, lead2
local conn
conn = Run.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 1 / 30 - 0.001 then
		return
	end
	local cam = W.CurrentCamera
	if not cam then
		elapsed = 0
		return
	end
	local delta = math.min(elapsed, 0.2)
	elapsed = 0
	age += delta
	local eye = cam.CFrame.Position
	local reduced = P:GetAttribute("CCReducedMotion") == true or W:GetAttribute("CCReducedMotion") == true
	if reduced ~= reducedPrev then
		for _, f in flights do
			f.nextMove = 0
		end
		if reduced then
			for p, item in pairs(stems) do
				if p.Parent then
					p.CFrame = item.rest
					if item.reach then
						p.Transparency = 0.54
					end
				end
			end
			for _, f in flights do
				f.group.Parent = nil
			end
		end
		reducedPrev = reduced
	end
	if age >= weather then
		weather = age + 0.35
		local rain = W:FindFirstChild("CC07 local light drizzle")
		local wx = W:FindFirstChild("CC09 Regional Climate")
		local year = W:FindFirstChild("CC08 Local Atmosphere")
		season = year and year:GetAttribute("Season") or season
		wet = rain and rain:GetAttribute("RainStrength") or 0
		localStorm = wx
				and math.max(wx:GetAttribute("Wind") or 0, wx:GetAttribute("Snow") or 0, wx:GetAttribute("Ash") or 0)
			or 0
		table.clear(visible)
		for p, item in pairs(stems) do
			local d = (item.rest.Position - eye).Magnitude
			if not item.reach then
				if item.season ~= season then
					item.color = colorFor(p, item, season)
					item.season = season
				end
				if item.lerp ~= item.color then
					local r, g, b = item.lerp.R - item.color.R, item.lerp.G - item.color.G, item.lerp.B - item.color.B
					item.lerp = if math.abs(r) + math.abs(g) + math.abs(b) < 0.02
						then item.color
						else item.lerp:Lerp(item.color, 0.18)
					p.Color = item.lerp
				end
			end
			if d < (item.reed and 128 or item.reach and 268 or 212) then
				visible[p] = item
			end
		end
	end
	if reduced then
		return
	end
	local t = math.max(0, W:GetServerTimeNow() - (W:GetAttribute("CC07WorldEpoch") or boot))
	gust += (math.max(wet, localStorm) - gust) * math.min(1, delta * 0.97)
	table.clear(parts)
	table.clear(frames)
	lead1 = flight(flights[1], 1, t * tau / 92 + 0.41, age, gust, eye)
	lead2 = flight(flights[2], 2, 3.06 - t * tau / 106, age, gust, eye)
	local n, foam = 0, 0
	for p, item in pairs(visible) do
		if not p.Parent then
			visible[p] = nil
		elseif item.reach then
			-- A staggered train of white flecks: each phase is measured from the spring.
			local u = ((t * 10.94 - item.offset) / item.reach + 0.5) % 1
			local ripple = sin(u * math.pi)
			p.Transparency = 1 - (0.62 + 0.25 * wet) * ripple
			move(p, item.rest * F(0.24 * sin(u * tau + item.offset), 0, (0.5 - u) * item.reach * 0.82))
			foam += 1
		else
			local phase = item.phase
			local wave = 0.52 * sin(t * 2.91 + phase)
				+ 0.29 * sin(t * 1.37 - 0.3 * phase)
				+ 0.19 * sin(t * 5.26 + 0.73 * phase)
			local amp = (item.reed and 0.205 or 0.039) * (1 + gust * 1.41)
			move(p, item.pivot * A(0.37 * amp * cos(t * 2 + phase), 0, amp * (wave - gust * 0.5)) * item.delta)
			n += 1
		end
	end
	if #parts > 0 then
		W:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	if age >= nextReport then
		nextReport = age + 0.45
		routes:SetAttribute("Inkcap", lead1)
		routes:SetAttribute("Snowcap", lead2)
		routes:SetAttribute("MigrantCount", 9)
		routes:SetAttribute("MovedFoliage", n)
		routes:SetAttribute("MovingFoam", foam)
		routes:SetAttribute("Wind", gust)
		routes:SetAttribute("Season", season)
	end
end)
nature.Destroying:Connect(function()
	conn:Disconnect()
	added:Disconnect()
	removed:Disconnect()
	for _, f in flights do
		f.group:Destroy()
	end
	table.clear(visible)
	table.clear(stems)
end)
