-- Wildlight Valley | local wind and water. No server replication or downloaded sounds.
-- Only the stock Roblox client files checked in Player and Studio; no audio copied into this place.
local run = game:GetService("RunService")
local V = Vector3.new
local folder = Instance.new("Folder")
folder.Name = "CC07 Soundscape"
folder.Parent = workspace
local wind = "rbxasset://sounds/action_falling.ogg"
local spray = "rbxasset://sounds/impact_water.mp3"
local rng = Random.new()
local sources = {}
local elapsed = 0

-- Compact anchors give a fixed acoustic centre. No collision, streaming dependency or light leaks.
local function anchor(name, position)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = V(0.28, 0.28, 0.28)
	p.Anchored, p.Transparency = true, 1
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	p.Position = position
	p.Parent = folder
	return p
end
local function voice(p, name, isWind, near, far, gain, rate, eq, gap, speedRange)
	local s = Instance.new("Sound")
	s.Name = name
	s.Volume = 0
	s.Looped = isWind
	s.RollOffMode = Enum.RollOffMode.LinearSquare
	s.RollOffMinDistance, s.RollOffMaxDistance = near, far
	s.PlaybackSpeed = rate
	local fx = Instance.new("EqualizerSoundEffect")
	fx.LowGain, fx.MidGain, fx.HighGain = eq[1], eq[2], eq[3]
	fx.Parent = s
	s.SoundId = if isWind then wind else spray
	s.Parent = p
	table.insert(sources, {
		sound = s,
		point = p.Position,
		wind = isWind,
		radius = far,
		gain = gain,
		rate = rate,
		gap = gap,
		nextHit = 0,
		speedRange = speedRange,
		phase = rng:NextNumber(0, 6.28),
		active = false,
		pulse = 0,
		level = 0,
		started = false,
	})
end

-- At the falls the low layer is air moving with the descent; shorter, offset tails
-- supply the splash. Never loop a full impact transient or the stock swimming action.
local falls = anchor("North waterfall", V(4, 13, -195))
voice(falls, "Downdraft", true, 31, 145, 0.245, 0.72, { 1, 0, -5 })
voice(falls, "East spray", false, 18, 101, 0.154, 0.79, { -6, 0, -3 }, { 0.04, 0.36 }, 0.08)
voice(
	anchor("West cascade", V(-24, 4, -195)),
	"West spray",
	false,
	20,
	94,
	0.122,
	0.65,
	{ -4, -1, -6 },
	{ 0.28, 1.06 },
	0.06
)
voice(
	anchor("Old falls", V(0, 5, -78)),
	"Water at rocks",
	false,
	11,
	77,
	0.085,
	0.83,
	{ -7, -2, -4 },
	{ 0.8, 2.2 },
	0.06
)
voice(
	anchor("Bluecap burn", V(218, -2.8, 54)),
	"Rill",
	false,
	12,
	48,
	0.078,
	1.13,
	{ -10, -1, -4 },
	{ 0.32, 1.47 },
	0.07
)
voice(
	anchor("Reedglass", V(37, -3.1, 112)),
	"Pier wash",
	false,
	22,
	92,
	0.095,
	0.84,
	{ -4, -1, -6 },
	{ 1.4, 4.2 },
	0.09
)
voice(
	anchor("Lake skerries", V(106, -3.1, 191)),
	"Pebble wash",
	false,
	28,
	106,
	0.074,
	0.89,
	{ -7, -2, -4 },
	{ 2.3, 5.8 },
	0.11
)
voice(anchor("West shore", V(-25, -3.1, 153)), "Reeds", false, 20, 83, 0.078, 0.71, { -6, 0, -7 }, { 1.9, 4.8 }, 0.07)
voice(anchor("Windmill ridge", V(-156, 51, 28)), "Warm updraft", true, 18, 139, 0.108, 0.91, { -5, -1, -5 })
voice(anchor("North cliff", V(48, 88, -201)), "High current", true, 12, 99, 0.109, 1.04, { -8, -2, -4 })
voice(anchor("Canopy saddle", V(0, 62, 355)), "Oak wind", true, 14, 135, 0.088, 0.84, { -6, 0, -6 })
voice(anchor("Hart ridge", V(188, 64, 314)), "Bough wind", true, 10, 119, 0.076, 0.97, { -7, -1, -6 })
voice(anchor("Bluecap ridge", V(240, 52, 34)), "East wind", true, 12, 114, 0.082, 0.86, { -6, -1, -4 })

-- If the optional Creator Store recording is actually playing, use only a faint air/spray layer.
-- In an offline session or a missing asset, the two stock Roblox sources keep the zone alive.
local function waterfallGain()
	local partner = workspace:FindFirstChild("CC07 Verified shop ambience")
	if partner then
		for _, name in { "Falls - low rush", "Falls - high source" } do
			local p = partner:FindFirstChild(name)
			local s = p and p:FindFirstChildOfClass("Sound")
			if s and s.IsLoaded and s.IsPlaying and s.Volume > 0.006 then
				return 0.16
			end
		end
	end
	return 1
end
local function tickVoice(src, eye, dt, rain, shelter, fallMix)
	local sound = src.sound
	local dist = (src.point - eye).Magnitude
	if dist >= src.radius or not sound.IsLoaded or sound.TimeLength < 0.35 then
		if src.active then
			sound.Volume = 0
			sound:Stop()
			src.active, src.started, src.level = false, false, 0
		end
		return false
	end
	if not src.active then
		src.active = true
		src.nextHit = elapsed + (if sound.Name == "West spray" then 0.85 else rng:NextNumber(0.06, 0.39))
	end
	local target = 0
	if src.wind then
		if not src.started then
			sound:Play()
			sound.TimePosition = rng:NextNumber(0, sound.TimeLength * 0.74)
			src.started = true
		end
		local windShape = 0.75
			+ 0.13 * math.sin(elapsed * 0.51 + src.phase)
			+ 0.10 * math.sin(elapsed * 0.146 - src.phase)
		target = src.gain * windShape * (1 + 0.33 * rain)
		if shelter then
			target *= if sound.Name == "Downdraft" then 0.58 else 0.15
		end
	else
		if src.started and not sound.IsPlaying then
			src.started = false
			src.nextHit = elapsed + rng:NextNumber(src.gap[1], src.gap[2])
		end
		if not src.started and elapsed >= src.nextHit then
			local pitch = src.rate + rng:NextNumber(-src.speedRange, src.speedRange)
			src.pulse = src.gain * rng:NextNumber(0.72, 1)
			src.offset = math.min(sound.TimeLength * 0.25, rng:NextNumber(0.18, 0.36))
			sound.Volume = 0
			src.level = 0
			sound.PlaybackSpeed = pitch
			sound:Play()
			sound.TimePosition = src.offset
			src.started = true
		end
		if src.started then
			local t = sound.TimePosition
			local env = math.clamp(math.min((t - src.offset) / 0.15, (sound.TimeLength - t) / 0.35), 0, 1)
			target = src.pulse * env * (if shelter then 0.67 else 1) * (1 + 0.13 * rain)
		end
	end
	if sound.Name == "Downdraft" or sound.Name == "East spray" or sound.Name == "West spray" then
		target *= fallMix
	end
	target *= math.clamp((src.radius - dist) / math.max(4, src.radius * 0.12), 0, 1)
	src.level += (target - src.level) * (1 - math.exp(-dt * (if src.wind then 2.9 else 15)))
	sound.Volume = src.level
	return true
end

local acc, meter = 0, 0
local connection = run.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 1 / 16 or not workspace.CurrentCamera then
		return
	end
	local step = acc
	acc = 0
	elapsed += step
	local mood = workspace:FindFirstChild("CC07 local light drizzle")
	local rain = (mood and mood:GetAttribute("RainStrength")) or 0
	local shelter = mood and mood:GetAttribute("Sheltered")
	local eye = workspace.CurrentCamera.CFrame.Position
	local active, loaded, playing = 0, 0, 0
	local fallMix = waterfallGain()
	for _, src in sources do
		if tickVoice(src, eye, step, rain, shelter, fallMix) then
			active += 1
		end
		if src.sound.IsLoaded then
			loaded += 1
		end
		if src.sound.IsPlaying then
			playing += 1
		end
	end
	if run:IsStudio() and elapsed >= meter then
		meter = elapsed + 0.4
		folder:SetAttribute("Loaded", loaded)
		folder:SetAttribute("Active", active)
		folder:SetAttribute("Playing", playing)
		folder:SetAttribute("Total", #sources)
		folder:SetAttribute("StockFallsMix", fallMix)
	end
end)
script.Destroying:Connect(function()
	connection:Disconnect()
	folder:Destroy()
end)
