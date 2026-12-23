local function blendNumber(a, b, t)
	return a + (b - a) * t
end
local W, L, R = workspace, game:GetService("Lighting"), game:GetService("RunService")
local P = game:GetService("Players").LocalPlayer
local V, RGB = Vector3.new, Color3.fromRGB
local Terrain = W.Terrain
local rng = Random.new(80820)
local world = Instance.new("Folder", W)
world.Name = "CC08 Local Atmosphere"
local gui = Instance.new("ScreenGui")
gui.Name = "CC08 Rain Glass"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 3
gui.Parent = P:WaitForChild("PlayerGui")
local droplets = {}
for i = 1, 13 do
	local f = Instance.new("Frame", gui)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0, 0)
	local size = rng:NextInteger(4, 10)
	f.Size = UDim2.fromOffset(size, math.floor(size * 1.5))
	f.BackgroundColor3 = RGB(153, 194, 231)
	f.BorderSizePixel = 0
	f.Visible = false
	local c = Instance.new("UICorner", f)
	c.CornerRadius = UDim.new(0.5, 0)
	local stroke = Instance.new("UIStroke", f)
	stroke.Color = RGB(220, 236, 246)
	stroke.Thickness = 1
	droplets[i] = {
		f,
		stroke,
		rng:NextNumber(0.045, 0.955),
		rng:NextNumber(-0.08, 0.68),
		rng:NextNumber(0, 1),
		rng:NextNumber(1.9, 4.5),
	}
end
local function part(name, form, size, position, color, mat, parent)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = form
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = mat
	p.Transparency = 1
	p.Color = color
	p.Size = size
	p.Position = position
	p.Parent = parent or world
	return p
end
local box, ball, neon = Enum.PartType.Block, Enum.PartType.Ball, Enum.Material.Neon
local ice, snow, fallBlossom, tide, meteor = {}, {}, {}, {}, {}
local function collectLocations(cx, cz, rx, rz, n, minY, maxY, water, noRoute)
	local list = {}
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Include
	p.FilterDescendantsInstances = { Terrain }
	p.IgnoreWater = not water
	for _ = 1, n * 8 do
		if #list >= n then
			break
		end
		local x, z = cx + rng:NextNumber(-rx, rx), cz + rng:NextNumber(-rz, rz)
		local h = W:Raycast(V(x, 330, z), V(0, -450, 0), p)
		if
			h
			and h.Position.Y >= minY
			and h.Position.Y <= maxY
			and (h.Material == Enum.Material.Water) == water
			and h.Normal.Y > 0.87
			and (not noRoute or x < 57 or x > 121)
		then
			table.insert(list, h.Position)
		end
	end
	return list
end
-- Thin, transparent shelf ice only; keep the ferry corridor and cave mouths physically and visually open.
for _, v in collectLocations(40, 150, 31, 57, 44, -4.85, -3.15, true, true) do
	if v.X < 52 then
		local p = part(
			"Shelf ice · visual",
			box,
			V(rng:NextInteger(3, 10), 0.11, rng:NextInteger(4, 12)),
			v + V(0, 0.1, 0),
			RGB(150, 207, 218),
			Enum.Material.Glass
		)
		p.CFrame *= CFrame.Angles(0, rng:NextNumber(-0.8, 0.8), 0)
		table.insert(ice, p)
	end
end
for _, sector in { { -128, 54, 61, 64 }, { 253, 77, 59, 44 }, { -171, 268, 55, 46 }, { -90, -160, 69, 42 } } do
	for _, v in collectLocations(sector[1], sector[2], sector[3], sector[4], 15, 19, 142, false) do
		local p = part(
			"Soft seasonal snow",
			ball,
			V(rng:NextNumber(2.5, 5.8), 0.43, rng:NextNumber(2, 5.1)),
			v + V(0, 0.05, 0),
			RGB(199, 212, 222),
			Enum.Material.Snow
		)
		table.insert(snow, p)
		local petals = {}
		for j = 1, 3 do
			local blot = part(
				"Spring blossom",
				ball,
				V(0.38, 0.25, 0.39),
				v + V(j * 0.61, 0.28, math.sin(j) * 0.8),
				j % 2 == 0 and RGB(220, 143, 183) or RGB(239, 207, 179),
				Enum.Material.SmoothPlastic
			)
			table.insert(petals, blot)
		end
		table.insert(fallBlossom, petals)
	end
end
local foliage = {}
for _, p in W:GetDescendants() do
	if #foliage >= 520 then
		break
	end
	if
		p:IsA("BasePart")
		and (
			p.Material == Enum.Material.Grass
			or p.Material == Enum.Material.LeafyGrass
			or p.Material == Enum.Material.SmoothPlastic
		)
	then
		local n = p.Name:lower()
		local h, s, b = p.Color:ToHSV()
		if
			p.Size.Magnitude < 40
			and s > 0.25
			and h > 0.19
			and h < 0.50
			and b > 0.16
			and (
				(n:match("leaf") or n:match("leaves") or n:match("frond"))
				or n:match("canopy")
				or (n:match("crown") and not n:match("outcrop") and not n:match("plate") and not n:match("mossy"))
				or n:match("foliage")
				or n:match("bough")
			)
		then
			table.insert(
				foliage,
				{ p, p.Color, RGB(158 + (#foliage % 4) * 12, 76 + (#foliage % 3) * 17, 33 + (#foliage % 4) * 8) }
			)
		end
	end
end
local tidePoints = collectLocations(87, 154, 23, 43, 31, -4.85, -3.15, true, false)
for i, v in tidePoints do
	local p = part(
		"Reedglass living tide",
		ball,
		V(2, 0.04, 0.20),
		v,
		i % 2 == 0 and RGB(56, 184, 168) or RGB(137, 218, 184),
		neon
	)
	tide[i] = { p, v, rng:NextNumber() }
end
local drifters = {}
for j = 1, 30 do
	local p =
		part("Seasonal drift", ball, V(0.2, 0.1, 0.3), V(0, -400, 0), RGB(230, 202, 160), Enum.Material.SmoothPlastic)
	drifters[j] = { p, rng:NextNumber(-26, 26), rng:NextNumber(-26, 26), rng:NextNumber() }
end
local function node()
	local p = part("Sky anchor", box, V(0.1, 0.1, 0.1), Vector3.zero, RGB(255, 255, 255), Enum.Material.SmoothPlastic)
	local a = Instance.new("Attachment", p)
	return p, a
end
local curtains = {}
-- Use split overlapping ribbons rather than a solid dome or an external sky asset.
for band = 1, 3 do
	for j = 1, 11 do
		local a, aa = node()
		local b, bb = node()
		local beam = Instance.new("Beam", a)
		beam.Attachment0, beam.Attachment1 = aa, bb
		beam.FaceCamera = true
		beam.Width0 = 31 + band * 12
		beam.Width1 = 31 + band * 12
		beam.Segments = 8
		beam.Color =
			ColorSequence.new(band == 1 and RGB(70, 195, 151) or band == 2 and RGB(96, 156, 211) or RGB(151, 113, 208))
		beam.LightEmission = 0.81
		beam.Enabled = false
		table.insert(curtains, { beam, a, b, band, j })
	end
end
for i = 1, 5 do
	local a, aa = node()
	local b, bb = node()
	local beam = Instance.new("Beam", a)
	beam.Attachment0, beam.Attachment1 = aa, bb
	beam.LightEmission = 1
	beam.FaceCamera = true
	beam.Width0 = 0.4
	beam.Width1 = 2.4
	beam.Color = ColorSequence.new(RGB(229, 213, 172), RGB(250, 230, 187))
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.98),
		NumberSequenceKeypoint.new(0.56, 0.61),
		NumberSequenceKeypoint.new(1, 0.05),
	})
	beam.Enabled = false
	meteor[i] = { beam, a, b }
end
local bolts = {}
for i = 1, 9 do
	bolts[i] = part("Far ridge lightning", box, V(0.22, 0.22, 0.22), V(0, -200, 0), RGB(183, 205, 253), neon)
end
local subwater = Instance.new("ColorCorrectionEffect", L)
subwater.Name = "CC08 Reedglass depth"
local immersion = 0
local grade = Instance.new("ColorCorrectionEffect", L)
grade.Name = "CC08 Soft thunder bloom"
local seasonLast, seasonTouched, shake = 0, 0, 0
local seasonFrom, seasonChange = 1, 0
local lastColorUpdate = -99
local function foliageColor(row, i, season)
	local base, warm = row[2], row[3]
	if season == 2 then
		return base:Lerp(warm, 0.47 + (i % 4) * 0.1)
	end
	if season == 3 then
		return base:Lerp(RGB(158, 179, 188), 0.32)
	end
	if season == 4 then
		return base:Lerp(RGB(133, 182, 79), 0.21)
	end
	return base
end
local epoch = W:GetServerTimeNow()
local frame = 0
local floor = math.floor
local sin = math.sin
local tau = 2 * math.pi
local function ease(x)
	return math.clamp(x, 0, 1)
end
world:SetAttribute("SeasonalTrees", #foliage)
world:SetAttribute("SnowPatches", #snow)
world:SetAttribute("IcePatches", #ice)
R.Heartbeat:Connect(function(dt)
	frame += dt
	if frame < 0.05 then
		return
	end
	frame %= 0.05
	local rain = W:FindFirstChild("CC07 local light drizzle")
	local sheltered = rain and rain:GetAttribute("Sheltered") == true
	local rainPower = rain and rain:GetAttribute("RainStrength") or 0
	local hour = rain and rain:GetAttribute("Hour") or L.ClockTime
	local night = math.max(ease((hour - 18.7) / 2), ease((6.1 - hour) / 2))
	local elapsed = math.max(0, W:GetServerTimeNow() - (W:GetAttribute("CC07WorldEpoch") or epoch))
	local reduced = W:GetAttribute("CCReducedMotion") == true or P:GetAttribute("CCReducedMotion") == true
	local phase = elapsed % 720
	local season = 1 + floor(elapsed / 900) % 4 -- autumn is second; initial summer stays the established baseline
	local event = phase >= 160 and phase < 218 and "Glowing tide"
		or phase >= 250 and phase < 335 and night > 0.15 and "Aurora"
		or phase >= 397 and phase < 449 and night > 0.15 and "Meteor shower"
		or phase >= 515 and phase < 573 and "Magical storm"
		or "None"
	if R:IsStudio() then
		local s = W:GetAttribute("CC08PreviewSeason")
		local valid = { Summer = 1, Autumn = 2, Winter = 3, Spring = 4 }
		if valid[s] then
			season = valid[s]
		end
		local e = W:GetAttribute("CC08PreviewEvent")
		if type(e) == "string" then
			event = e
		end
	end
	if season ~= seasonLast then
		seasonFrom = seasonLast == 0 and season or seasonLast
		seasonLast = season
		seasonTouched += 1
		seasonChange = elapsed
		world:SetAttribute("Season", ({ "Summer", "Autumn", "Winter", "Spring" })[season])
		world:SetAttribute("SeasonTransitions", seasonTouched)
		lastColorUpdate = -99
	end
	local duration = R:IsStudio() and W:GetAttribute("CC08PreviewSeason") and 1.55 or 35
	local blend = ease((elapsed - seasonChange) / duration)
	if seasonFrom == season then
		blend = 1
	end
	if elapsed - lastColorUpdate > 0.23 then
		local alpha = blend * blend * (3 - 2 * blend)
		local white = blendNumber(seasonFrom == 3 and 1 or 0, season == 3 and 1 or 0, alpha)
		local bloom = blendNumber(seasonFrom == 4 and 1 or 0, season == 4 and 1 or 0, alpha)
		world:SetAttribute("SeasonBlend", alpha)
		for _, p in ice do
			p.Transparency = 1 - white * 0.78
		end
		for _, p in snow do
			p.Transparency = 1 - white * 0.94
		end
		for _, petals in fallBlossom do
			for _, p in petals do
				p.Transparency = 1 - bloom * 0.95
			end
		end
		for i, row in foliage do
			if row[1].Parent then
				row[1].Color = foliageColor(row, i, seasonFrom):Lerp(foliageColor(row, i, season), alpha)
			end
		end
		lastColorUpdate = alpha < 1 and elapsed or math.huge
	end
	local storm = event == "Magical storm"
	local climate = W:FindFirstChild("CC09 Regional Climate")
	local snowing = climate and (climate:GetAttribute("Snow") or 0) > 0.48
	local beat = elapsed % 13
	local visibleFlash = storm and beat > 11.25 and beat < 11.64
	local eventSoft = (R:IsStudio() and W:GetAttribute("CC08PreviewEvent")) and 1
		or (
			event == "Aurora" and ease(math.min(phase - 250, 335 - phase) / 6) * ease((night - 0.15) / 0.30)
			or event == "Glowing tide" and ease(math.min(phase - 160, 218 - phase) / 6)
			or storm and ease(math.min(phase - 515, 573 - phase) / 6)
			or 1
		)
	local flare = visibleFlash and sin(math.pi * ease((beat - 11.25) / 0.39)) or 0
	grade.Brightness = (not sheltered and not reduced and flare or 0) * 0.075
	grade.TintColor =
		RGB(255, 255, 255):Lerp(RGB(199, 208, 247), storm and not reduced and not sheltered and 0.15 * eventSoft or 0)
	shake = (not sheltered and not reduced and flare or 0) * 0.019
	if reduced then
		shake = 0
	end
	local active = 0
	for i, d in droplets do
		local u = (elapsed / d[6] + d[5]) % 1
		local f = math.sin(math.pi * u)
		local show = not sheltered
			and not reduced
			and not snowing
			and (rainPower > 0.2 or storm)
			and i <= math.max(storm and 9 or 0, floor(rainPower * 13))
		d[1].Visible = show
		if show then
			d[1].Position = UDim2.fromScale(d[3] + u * 0.020, d[4] + u * 0.37)
			d[1].BackgroundTransparency = 1 - 0.27 * f
			d[2].Transparency = 1 - 0.39 * f
			active += 1
		end
	end
	for _, entry in curtains do
		local beam, a, b, k, j = table.unpack(entry)
		beam.Enabled = event == "Aurora" and not sheltered and not reduced
		if beam.Enabled then
			local function point(idx)
				local x = (idx - 6) * 93
				return V(
					x + 68,
					380 + 25 * sin(idx * 0.66 + k + elapsed * 0.37) + k * 15,
					-402 + 42 * sin(idx * 0.63 + k * 0.27 + elapsed * 0.19)
				)
			end
			a.Position = point(j)
			b.Position = point(j + 1.09)
			local alpha = eventSoft * (0.25 + 0.12 * sin(elapsed * 0.47 + (j + 0.5) * 0.39 + k))
			local alpha0 = j == 1 and 0 or 0.25 + 0.12 * sin(elapsed * 0.47 + j * 0.39 + k)
			local alpha1 = j == 11 and 0 or 0.25 + 0.12 * sin(elapsed * 0.47 + (j + 1) * 0.39 + k)
			beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1 - eventSoft * alpha0 * 0.83),
				NumberSequenceKeypoint.new(0.5, 1 - alpha),
				NumberSequenceKeypoint.new(1, 1 - eventSoft * alpha1 * 0.83),
			})
		end
	end
	for i, e in meteor do
		local u = (elapsed + i * 3.07) % 17.2
		e[1].Enabled = event == "Meteor shower" and not sheltered and not reduced and u < 0.89
		if e[1].Enabled then
			local q = V(-600 + i * 185 - u * 220, 445 + i * 13 - u * 107, -357 + (i % 2) * 70 + u * 57)
			e[2].Position = q + V(89, 45, -26)
			e[3].Position = q
		end
	end
	local q = V(-335, 344, -310)
	for i, p in bolts do
		p.Transparency = visibleFlash and not sheltered and not reduced and 0.32 + (1 - flare) * 0.57 or 1
		if p.Transparency < 1 then
			local to = V(-335 + (i % 3) * 5 + sin(i * 5.1) * 8, 344 - i * 19, -310 + i * 2)
			p.Size = V(0.29 * flare + 0.05, 0.32 * flare + 0.04, (to - q).Magnitude)
			p.CFrame = CFrame.lookAt((q + to) * 0.5, to)
			q = to
		end
	end
	for _, entry in tide do
		local p, v, d = table.unpack(entry)
		if event == "Glowing tide" and not reduced then
			p.CFrame = CFrame.new(
				v + V(0.22 * sin(elapsed * 0.3 + d * tau), 0.12 + sin(elapsed * 1.6 + d * tau) * 0.025, 0)
			) * CFrame.Angles(0, d * tau + elapsed * 0.06, 0)
			p.Size = V(2.3 + 3.7 * sin((elapsed * 0.15 + d) % 1 * math.pi), 0.045, 0.14)
			p.Transparency = 1 - eventSoft * (0.75 - 0.49 * (sin(elapsed * 2 + d * tau) + 1) * 0.5)
		else
			p.Transparency = 1
		end
	end
	local cam = W.CurrentCamera
	local eye = cam and cam.CFrame.Position or V(0, -400, 0)
	local onLake = eye.X >= -42 and eye.X <= 172 and eye.Z >= 88 and eye.Z <= 234 and eye.Y > -50
	local goal = onLake and math.clamp((-4.1 - eye.Y) / 8, 0, 1) or 0
	immersion += (goal - immersion) * 0.22
	subwater.Brightness = -0.048 * immersion
	subwater.Contrast = 0.065 * immersion
	subwater.Saturation = -0.17 * immersion
	subwater.TintColor = RGB(255, 255, 255):Lerp(RGB(154, 200, 224), immersion)
	world:SetAttribute("DepthGrade", immersion)

	for i, d in drifters do
		local p, dx, dz, seed = table.unpack(d)
		local drift = season ~= 1 and not reduced and not sheltered and not (season == 3 and snowing) and eye.Y > -2
		if drift then
			local u = (elapsed / (season == 3 and 9 or 13) + seed) % 1
			local rx = (dx + sin(u * 6 + seed * 7) * 3 + u * 5 - eye.X + 26) % 52 - 26
			local rz = (dz + sin(u * 5 + seed * 12) * 4 - eye.Z + 26) % 52 - 26
			local fade = ease((26 - math.max(math.abs(rx), math.abs(rz))) / 5)
			local q = eye + V(rx, 17 - u * 34, rz)
			p.CFrame = CFrame.new(q) * CFrame.Angles(u * 6 + seed, elapsed * 0.22 + seed * 12, i + u * 9)
			p.Size = season == 3 and V(0.10, 0.10, 0.10) or V(0.23, 0.06, 0.34)
			p.Color = season == 3 and RGB(233, 244, 252)
				or season == 2 and RGB(191 + i % 5 * 12, 88 + i % 4 * 9, 43)
				or RGB(231, 166, 194)
			p.Transparency = 1 - sin(math.pi * u) * 0.60 * fade * (seasonFrom == 1 and blend or 1)
		else
			p.Transparency = 1
		end
	end
	world:SetAttribute("Event", event)
	world:SetAttribute("Droplets", active)
	world:SetAttribute("Shake", shake)
	world:SetAttribute("Lightning", visibleFlash and not reduced and not sheltered)
end)
R:BindToRenderStep("CC08SubtleThunder", Enum.RenderPriority.Camera.Value + 1, function()
	local camera = W.CurrentCamera
	if camera and camera.CameraType ~= Enum.CameraType.Scriptable and shake > 0 then
		local t = os.clock()
		camera.CFrame *= CFrame.Angles(shake * math.noise(t * 30) * 0.7, shake * math.noise(52 + t * 32) * 0.6, 0)
	end
end)
