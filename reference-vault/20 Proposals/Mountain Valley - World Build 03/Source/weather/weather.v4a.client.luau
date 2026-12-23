-- Valley 03 | Signal Pier weather, same CCWeather02 epoch and single local owner. Original scene assets only; no HTTP or external IDs.
local Rep = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Gui = game:GetService("GuiService")
local Touch = game:GetService("UserInputService")
local L = game:GetService("Lighting")
local T = workspace.Terrain
local clock = Rep:WaitForChild("CCWeather02", 30)
if not clock then
	warn("Signal Pier weather: sky clock unavailable; using saved daylight")
	return
end
local isStudio = Run:IsStudio()
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local period = clock:GetAttribute("PeriodSeconds")
local epoch = clock:GetAttribute("Epoch")
local startHour = clock:GetAttribute("StartHour")
local V = Vector3.new
local H = Color3.fromHex
local max, sin, cos, pi = math.max, math.sin, math.cos, math.pi
local function lerp(a, b, k)
	return a + (b - a) * k
end
local function ease(a, b, t)
	local x = math.clamp((t - a) / (b - a), 0, 1)
	return x * x * (3 - 2 * x)
end
local function window(t, a, b, inset)
	return ease(a, a + inset, t) * (1 - ease(b - inset, b, t))
end
local function add(class, p, n, params)
	local o = Instance.new(class)
	if class == "Part" then
		o.CanCollide = false
	end
	o.Name = n
	for k, v in pairs(params or {}) do
		o[k] = v
	end
	o.Parent = p
	return o
end
local old = workspace:FindFirstChild("CCLocalWeather02")
if old then
	old:Destroy()
end
local fx = add("Folder", workspace, "CCLocalWeather02")
local function host(n, size)
	return add("Part", fx, n, {
		Anchored = true,
		CanCollide = false,
		CanTouch = false,
		CanQuery = false,
		CastShadow = false,
		Transparency = 1,
		Size = size or V(1, 1, 1),
	})
end
local atmo = L:FindFirstChildOfClass("Atmosphere") or add("Atmosphere", L, "CCMaritimeAir")
local clouds = T:FindFirstChildOfClass("Clouds") or add("Clouds", T, "CCSeaClouds")
local function numeric(k0, k1, k2, k3)
	local pt = NumberSequenceKeypoint.new
	return NumberSequence.new({ pt(0, k0), pt(0.18, k1), pt(0.73, k2), pt(1, k3) })
end

-- One short-lived particle sheet. Shut it off and clear outstanding particles on entry into shelter.
local shower = host("Local rain front", V(29, 0.08, 26))
local rain = add("ParticleEmitter", shower, "Slant rain", {
	Texture = "rbxasset://textures/particles/SquareParticle.png",
	LightInfluence = 0.24,
	-- VelocityParallel aligns texture X. Our stretched Y needs this quarter turn.
	Orientation = Enum.ParticleOrientation.VelocityParallel,
	Rotation = NumberRange.new(90),
	Color = ColorSequence.new(H("CEE4EF")),
	Size = NumberSequence.new(0.113),
	Squash = NumberSequence.new(3.6),
	Transparency = numeric(1, 0.42, 0.45, 1),
	Speed = NumberRange.new(44, 48),
	Acceleration = V(18, -8, 4),
	SpreadAngle = Vector2.new(2, 2),
	Lifetime = NumberRange.new(0.46, 0.51),
	EmissionDirection = Enum.NormalId.Bottom,
	Enabled = false,
	Rate = 0,
})
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.IgnoreWater = true
local function underRoof(pos)
	-- A cave can have more than 75 studs of headroom. Invisible markers or
	-- perimeter guards in front of the roof must not let rain into the cave.
	local finish = pos + V(0, 224, 0)
	for _ = 1, 4 do
		local hit = workspace:Raycast(pos, finish - pos, params)
		if not hit then
			return false
		end
		if hit.Instance == T or hit.Instance.Transparency < 0.92 then
			return true
		end
		pos = hit.Position + V(0, 0.05, 0)
		if pos.Y >= finish.Y then
			break
		end
	end
	return false
end
local sheltered = false
local roofIn = 0
local function precipitation(dt, cam, intensity, quiet)
	local eligible = intensity > 0.02 and not quiet
	local chr = player.Character
	local head = chr and chr:FindFirstChild("Head")
	if not eligible or not head then
		roofIn = 0
		sheltered = false
	else
		roofIn -= dt
		if roofIn <= 0 then
			params.FilterDescendantsInstances = { chr, fx }
			sheltered = (underRoof(head.Position) or underRoof(cam.CFrame.Position)) and true or false
			roofIn = 0.13
		end
	end
	local active = eligible and head ~= nil and not sheltered
	if not active and rain.Enabled then
		rain.Enabled = false
		rain.Rate = 0
		rain:Clear()
	end
	if active then
		local dir = cam.CFrame.LookVector
		shower.Position = cam.CFrame.Position + V(dir.X * 8 - 1, 12, dir.Z * 8)
		rain.Rate = math.round((Touch.TouchEnabled and 96 or 245) * intensity)
		rain.Enabled = true
	end
end

-- Find only authored beacons / practical lenses; no new server geometry or per-part loops each frame.
local lenses, lit = {}, {}
local beacon = nil
-- Authored waterfall impact plumes only; never create a second spray system.
local plumes = {}
local function consider(p)
	if p:IsA("ParticleEmitter") and (p.Name == "CCValleySpray" or p:GetAttribute("CCValleySpray") == true) then
		if not plumes[p] then
			plumes[p] = p.Rate
		end
		return
	end
	if not p:IsA("BasePart") then
		return
	end
	if p.Name == "Classic abstract sky block" and not p.CanCollide then
		-- Leave Build 01 geometry intact, but avoid hard white strips through moving clouds and false shelter.
		p.LocalTransparencyModifier = 1
		p.CanQuery = false
		return
	end
	if p.Name == "Warm glazed cell core" or p:GetAttribute("CCSignalLens") == true then
		if not beacon or p:GetAttribute("CCSignalLens") == true then
			beacon = p
		end
	elseif p.Name == "Lamp amber lens" and not lit[p] then
		local lamp = add(
			"PointLight",
			p,
			"CCWeatherPractical",
			{ Enabled = false, Range = 12, Shadows = false, Color = H("FFD584"), Brightness = 0 }
		)
		lit[p] = { part = p, light = lamp, distance = math.huge }
		table.insert(lenses, lit[p])
	end
end
for _, p in ipairs(workspace:GetDescendants()) do
	consider(p)
end
workspace.DescendantAdded:Connect(consider)
workspace.DescendantRemoving:Connect(function(p)
	plumes[p] = nil
	if p == beacon then
		beacon = nil
	end
	local lamp = lit[p]
	if lamp then
		local i = table.find(lenses, lamp)
		if i then
			table.remove(lenses, i)
		end
		lit[p] = nil
	end
end)
-- Up to eight shadowless practicals. Fade through the ninth-nearest boundary so
-- streaming or crossing district lines does not hard-switch entire rows of lights.
local function nearer(a, b)
	return a.distance < b.distance
end
local function practicals(cam, shine)
	local eye = cam.CFrame.Position
	if shine > 0.035 then
		for _, entry in ipairs(lenses) do
			entry.distance = (entry.part.Position - eye).Magnitude
		end
		table.sort(lenses, nearer)
	end
	local limit = lenses[9] and math.min(100, lenses[9].distance) or 100
	for i, entry in ipairs(lenses) do
		local brightness = 0
		if shine > 0.035 and i <= 8 and entry.distance < limit then
			brightness = 1.25 * shine * (1 - ease(math.max(0, limit - 12), limit, entry.distance))
		end
		local lamp = entry.light
		lamp.Enabled = brightness > 0.025
		lamp.Brightness = brightness
	end
end
local function spray(cam, quiet)
	for emitter, original in pairs(plumes) do
		local base = emitter.Parent
		if base and base:IsA("BasePart") then
			local distance = (cam.CFrame.Position - base.Position).Magnitude
			local rate = quiet and 0 or original * (1 - ease(140, 225, distance))
			if rate < 0.1 then
				if emitter.Enabled then
					emitter.Enabled = false
					emitter:Clear()
				end
			else
				emitter.Rate = rate
				emitter.Enabled = true
			end
		end
	end
end
local groundOnly = RaycastParams.new()
groundOnly.FilterType = Enum.RaycastFilterType.Include
groundOnly.FilterDescendantsInstances = { T }
groundOnly.IgnoreWater = true
local station = host("Signal sweep")
local lensLight =
	add("PointLight", station, "Fresnel glow", { Range = 18, Color = H("FFD67E"), Shadows = false, Enabled = false })
local mouth = add("Attachment", station, "Lens")
local tip = add("Attachment", station, "Leeward edge")
local sweep = add("Beam", station, "Sea beam", {
	Attachment0 = mouth,
	Attachment1 = tip,
	FaceCamera = true,
	Color = ColorSequence.new(H("FFDEA0"), H("FFEDCF")),
	Width0 = 0.7,
	Width1 = 5.4,
	Transparency = numeric(0.65, 0.77, 0.94, 1),
	LightInfluence = 0,
	LightEmission = 0.27,
	TextureSpeed = 0,
	Enabled = false,
})
-- Integral of a smooth speed ramp. The Lost Signal sweep loses exactly two full
-- revolutions, so normal service resumes phase-continuously without a jump.
local function travelTime(t, start)
	local a = t - start
	if a <= 0 then
		return 0
	end
	if a >= 14 then
		return a - 7
	end
	local x = a / 14
	return 14 * x * x * x * (1 - 0.5 * x)
end
local fadeQ = -1
local function beaconLight(t, night, lost, quiet)
	local strength = max(night, lost)
	local valid = beacon and beacon:IsDescendantOf(workspace)
	lensLight.Enabled = valid and strength > 0.03 or false
	sweep.Enabled = valid and strength > 0.03 and not quiet or false
	if not lensLight.Enabled then
		return
	end
	-- As the fog closes the keeper's lens changes from a full sweep to a slow, searching double arc.
	station.Position = beacon.Position
	local moving = t - travelTime(t, 188) + travelTime(t, 236)
	local phase = (t - 221) * pi / 9
	local a = moving * pi / 12 + 0.65 * lost * sin(phase + 0.6 * sin(phase))
	local step = math.floor(strength * 32 + 0.5)
	if step ~= fadeQ then
		fadeQ = step
		local u = step / 32
		sweep.Transparency = numeric(1 - 0.29 * u, 1 - 0.18 * u, 1 - 0.045 * u, 1)
	end
	-- Stop the sweep at the near face of a cliff, not inside the mountain.
	if sweep.Enabled then
		local reach = V(cos(a) * 82, -5, sin(a) * 82)
		local wall = workspace:Raycast(station.Position, reach, groundOnly)
		tip.Position = wall and reach.Unit * math.max(0.1, wall.Distance - 0.45) or reach
	end
	lensLight.Color = H("FFD67E"):Lerp(H("A3EBD3"), lost)
	lensLight.Brightness = strength * (quiet and 0.67 or 0.82 + 0.15 * lost)
end

-- The aurora is a pair of curved, tapering coloured curtains on a distant horizon.
-- It follows the viewer's translation, never camera yaw. Geometry: one support, six beams.
-- Keep the curtains behind distant ridges, lifting the fold into visible
-- sky rather than drawing a ribbon through the forest at the old 120 studs.
local polarScale, polarLift = 4, 40
local sky = host("Polar horizon")
local ribbons = {}
local function band(name, across, altitude, depth, slant, color, fade, offset)
	local left = add("Attachment", sky, name .. " west")
	local right = add("Attachment", sky, name .. " east")
	local b = add("Beam", sky, name, {
		Attachment0 = left,
		Attachment1 = right,
		FaceCamera = true,
		Segments = 32,
		Color = ColorSequence.new(H(color), H(fade)),
		Width0 = 14 * polarScale,
		Width1 = 27 * polarScale,
		LightEmission = 0.38,
		Brightness = 1.55,
		Texture = "rbxasset://textures/particles/smoke_main.dds",
		TextureMode = Enum.TextureMode.Stretch,
		TextureSpeed = 0,
		LightInfluence = 0,
		Enabled = false,
	})
	table.insert(ribbons, { left, right, b, across, altitude, depth, slant, offset })
end
for _, d in ipairs({ -1, 1 }) do
	band("Northlight", 175, 63, 141 * d, 23, "8ACFBF", "649CC3", 0)
	band("Fold", 135, 53, 120 * d, -18, "9FD49E", "70D8D8", 0.66)
	band("Crest", 145, 70, 128 * d, 29, "7ABBE2", "B09DBE", 1.26)
end
-- Both banks drift across lake water, below the forest and north of the ferry turn.
-- These are the existing two local beams, not a second weather controller.
local mist = host("Sea mist")
local veils = {}
for _, bank in ipairs({
	{ V(69, 1.5, -76), V(105, 1.1, -88), 6.8, 5.2 },
	{ V(103, 2.4, -104), V(164, 1.5, -102), 8.2, 5.9 },
}) do
	local a = add("Attachment", mist, "West", { Position = bank[1] })
	local b = add("Attachment", mist, "East", { Position = bank[2] })
	local sheet = add("Beam", mist, "Fog bank", {
		Attachment0 = a,
		Attachment1 = b,
		FaceCamera = true,
		LightInfluence = 0,
		LightEmission = 0.05,
		Color = ColorSequence.new(H("9BBDBA"), H("AAC1C1")),
		Segments = 16,
		Width0 = bank[3],
		Width1 = bank[4],
		Texture = "rbxasset://textures/particles/smoke_main.dds",
		TextureMode = Enum.TextureMode.Stretch,
		TextureSpeed = 0,
		Enabled = false,
	})
	table.insert(veils, sheet)
end
local mistStep = -1
local function fogBank(t, k, quiet)
	-- A trace of cold air at first light; full banks only at Lost Signal.
	local low = max(k, 0.21 * window(t, 544, 635, 30))
	local q = quiet and 0 or math.floor(low * 24 + 0.5)
	if q > 0 then
		mist.Position = V(2.1 * sin(t * 0.105), 0, 1.45 * sin(t * 0.13))
	end
	if q ~= mistStep then
		for _, b in ipairs(veils) do
			b.Enabled = q > 0
			b.Transparency = numeric(1, 1 - 0.5 * q / 24, 1 - 0.41 * q / 24, 1)
		end
	end
	mistStep = q
end
local lastOpacity = -1
local function polar(cam, t, k, quiet)
	local q = quiet and 0 or math.floor(k * 32 + 0.5)
	local opacity = q / 32
	if q > 0 then
		sky.Position = cam.CFrame.Position
	end
	for _, r in ipairs(ribbons) do
		local b = r[3]
		if q ~= lastOpacity then
			b.Enabled = q > 0
			if q > 0 then
				b.Transparency = numeric(1, 1 - 0.8 * opacity, 1 - 0.91 * opacity, 1)
			end
		end
		if q > 0 then
			local x, y, z, h, p = r[4], r[5], r[6], r[7], r[8]
			local drift = sin(t * 0.14 + p)
			local start = V(-x, y + polarLift + drift * 6, z) * polarScale
			local finish = V(x, y + polarLift + h - drift * 4, z - 20) * polarScale
			r[1].CFrame = CFrame.new(start) * CFrame.Angles(0, 0, 0.37 + 0.13 * drift)
			r[2].CFrame = CFrame.new(finish) * CFrame.Angles(0, 0, -0.81 + 0.18 * drift)
			b.CurveSize0 = (102 + 24 * drift) * polarScale
			b.CurveSize1 = (76 - 12 * drift) * polarScale
		end
	end
	lastOpacity = q
end

-- Keep the dedicated switch out of the journal/return area, purchase pages, and movement controls.
local oldGui = pg:FindFirstChild("CCSkyHUD")
if oldGui then
	oldGui:Destroy()
end
local hud = add("ScreenGui", pg, "CCSkyHUD", {
	DisplayOrder = 3,
	ResetOnSpawn = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	ClipToDeviceSafeArea = true,
})
local key = add("TextButton", hud, "Effects", {
	BackgroundColor3 = H("262C31"),
	TextColor3 = H("C9E9E7"),
	BorderSizePixel = 0,
	Font = Enum.Font.SourceSansBold,
	TextSize = 15,
	Text = "",
	TextWrapped = true,
	Visible = false,
	Selectable = true,
})
local systemReduced = false
local localReduced = false
local function refreshPref()
	pcall(function()
		systemReduced = Gui.ReducedMotionEnabled
	end)
end
refreshPref()
pcall(function()
	Gui:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(refreshPref)
end)
key.Activated:Connect(function()
	if not systemReduced then
		localReduced = not localReduced
	end
end)
local function switchUI(name, quiet)
	local screen = pg:FindFirstChild("SignalPierGame")
	local root = screen and screen:FindFirstChild("ConceptA")
	local layer = root and root:FindFirstChild("Interface")
	local overlay = root and root:FindFirstChild("Confirmation")
	local available = root
		and screen.Enabled
		and root.Visible
		and layer
		and #layer:GetChildren() == 0
		and overlay
		and #overlay:GetChildren() == 0
	key.Visible = available and true or false
	if not available then
		return
	end
	local size = root.AbsoluteSize
	local small = Touch.TouchEnabled or size.X < 635
	local short = small and size.X > size.Y and size.Y < 445
	local w = short and math.max(78, math.clamp(math.floor(size.X * 0.156), 90, 116) - 15) or (small and 135 or 160)
	local x = short and 7 or small and 10 or math.clamp(math.round(size.X * 0.041), 24, 68)
	local tipText = systemReduced and "Low FX" or quiet and "Full FX" or "Reduce FX"
	key.Size = UDim2.fromOffset(w, small and 48 or 33)
	key.Position = UDim2.fromOffset(x, small and 60 or 8)
	key.AutoButtonColor = not systemReduced
	key.Selectable = not systemReduced
	key.TextSize = short and 14 or 15
	key.Text = name .. (small and "\n" or "  ·  ") .. tipText
end

local function skyAt(t, h, quiet, cam)
	local daylight = window(h, 5.22, 19.28, 1.96)
	local night = 1 - daylight
	local amber = max(window(h, 5.23, 7.34, 0.92), window(h, 16.6, 19.2, 1.1))
	local wet = window(t, 55, 111, 12)
	local fog = window(t, 185, 264, 19)
	local aurora = window(t, 310, 403, 20)
	local cover = max(window(t, 34, 123, 20), window(t, 645, 731, 25))
	local name = fog > 0.04 and "Lost Signal"
		or aurora > 0.04 and "Aurora"
		or wet > 0.04 and "Rain"
		or cover > 0.2 and "Cloudy"
		or amber > 0.24 and (h > 12 and "Sunset" or "Sunrise")
		or night > 0.51 and "Night"
		or "Clear"
	-- Climbing out of the low layer reveals the silhouette across the lake.
	local above = ease(9, 86, cam.CFrame.Position.Y)
	local air = fog * (quiet and 0.35 or 0.75) * (1 - 0.78 * above)
	local shine = max(night, wet * 0.42)
	L.ClockTime = h
	L.Brightness = lerp(1.88, 2.82, daylight) - 0.48 * wet - 0.38 * fog
	L.Ambient = H("4C5471"):Lerp(H("7D8C9B"), daylight):Lerp(H("A97E66"), 0.25 * amber):Lerp(H("526574"), 0.29 * fog)
	L.OutdoorAmbient =
		H("607294"):Lerp(H("9EB8CB"), daylight):Lerp(H("FFBE88"), 0.38 * amber):Lerp(H("819A9E"), 0.38 * fog)
	L.ColorShift_Top = H("8FADDC"):Lerp(H("FFE0B8"), daylight):Lerp(H("FFAE65"), amber):Lerp(H("BBC9D7"), wet)
	L.ExposureCompensation = 0.04 + 0.12 * night - 0.13 * wet
	atmo.Density = 0.10 + 0.09 * cover + 0.11 * wet + 0.29 * air + 0.034 * night
	atmo.Color = H("788CAB")
		:Lerp(H("BCD7F6"), daylight)
		:Lerp(H("FFBB88"), 0.34 * amber)
		:Lerp(H("B4C5CB"), wet)
		:Lerp(H("ADC2BD"), fog)
		:Lerp(H("72BBA8"), 0.29 * aurora)
	atmo.Decay = H("6B77A4"):Lerp(H("9EB9D5"), daylight):Lerp(H("EE976B"), 0.35 * amber):Lerp(H("719BA2"), 0.6 * fog)
	atmo.Haze = 0.14 + 0.4 * amber + 0.67 * wet + 1.47 * air
	clouds.Cover = 0.184 + 0.42 * cover + 0.16 * wet + 0.29 * fog - 0.13 * aurora
	clouds.Density = 0.35 + 0.26 * cover + 0.19 * wet + 0.25 * fog
	clouds.Color = H("F9F8F1"):Lerp(H("94A4B7"), wet):Lerp(H("CAD1CA"), fog):Lerp(H("FFE1B1"), amber)
	-- Blue-green lake; overcast reflects a little more sky, with less
	-- colour loss in rain and at the fogged north shore.
	local lake = H("0F6368"):Lerp(H("24586B"), cover)
	T.WaterColor = H("12384C")
		:Lerp(lake, daylight)
		:Lerp(H("356476"), 0.54 * wet)
		:Lerp(H("266068"), 0.74 * fog)
		:Lerp(H("136060"), 0.84 * aurora)
	T.WaterWaveSize = quiet and 0.04 or 0.065 + 0.084 * wet + 0.018 * cover
	T.WaterWaveSpeed = quiet and 5 or 8 + 5 * wet + 2 * cover
	workspace.GlobalWind = quiet and V(0, 0, 0) or V(4 + 18 * wet, 0, 1 + 7 * wet)
	practicals(cam, shine)
	spray(cam, quiet)
	return name, wet, fog, aurora, night
end

local nextSky = 0
local nextFX = 0
local lastFX = 0
local wet, fog, aurora, night = 0, 0, 0, 0
local t = 0
local previousQuiet = nil
Run.Heartbeat:Connect(function(dt)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local quiet = systemReduced or localReduced
	local now = workspace:GetServerTimeNow() - epoch
	local sample = isStudio and clock:GetAttribute("StudioPhaseSeconds")
	if type(sample) == "number" and sample >= 0 and sample < math.huge then
		now = sample
	end
	t = now % period
	local h = (startHour + 24 * t / period) % 24
	nextSky -= dt
	if nextSky <= 0 or previousQuiet ~= quiet then
		nextSky = 0.2
		local name
		name, wet, fog, aurora, night = skyAt(t, h, quiet, cam)
		switchUI(name, quiet)
		if isStudio then
			fx:SetAttribute("Weather", name)
			fx:SetAttribute("Quiet", quiet)
			fx:SetAttribute("ClockHour", h)
			fx:SetAttribute("Phase", t)
		end
		previousQuiet = quiet
	end
	nextFX -= dt
	lastFX += dt
	if nextFX <= 0 then
		local delta = lastFX
		lastFX = 0
		nextFX = 1 / 20
		precipitation(delta, cam, wet, quiet)
		beaconLight(t, night, fog, quiet)
		polar(cam, t, aurora, quiet)
		fogBank(t, fog, quiet)
		if isStudio and fx:GetAttribute("Shelter") ~= sheltered then
			fx:SetAttribute("Shelter", sheltered)
		end
	end
end)
