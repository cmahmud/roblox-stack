-- Earthsong | Four local, non-physical spectacles at authored landmarks.
-- Same epoch as the weather and rail service. No UI, player motion, terrain
-- edits, remotes, health changes, global Lighting writes or server emitters.
local W, R, P = workspace, game:GetService("RunService"), game:GetService("Players").LocalPlayer
local v, cf, rot, col = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex
local mat, clamp, sin, cos, tau = Enum.Material, math.clamp, math.sin, math.cos, 2 * math.pi
local root = W:WaitForChild("CC10 Deepways", 24)
local geo = root and root:WaitForChild("event", 24)
if not geo then
	return
end
local vent, pool = geo:GetAttribute("Caldera"), geo:GetAttribute("Spring")
local bolt = v(-335 + sin(9 * 5.1) * 8, 173, -292) -- existing CC08's 9th and last segment
local paths = {}
for lane = 1, 5 do
	local src = geo:WaitForChild("Cornice" .. lane, 10)
	if not src then
		return
	end
	local a, len = {}, 0
	for j = 0, 24 do
		local p = src:GetAttribute("K" .. j)
		if j > 0 then
			len += (p - a[j].pos).Magnitude
		end
		a[j + 1] = { pos = p, d = len }
	end
	paths[lane] = a
end
local function sample(lane, n)
	local a = paths[lane]
	local d = clamp(n, 0, 1) * a[25].d
	local lo, hi = 1, 25
	while hi - lo > 1 do
		local mid = math.floor((lo + hi) / 2)
		if d < a[mid].d then
			hi = mid
		else
			lo = mid
		end
	end
	return a[lo].pos:Lerp(a[hi].pos, (d - a[lo].d) / (a[hi].d - a[lo].d))
end
local group = Instance.new("Folder")
group.Name = "CC10 Earthsong"
group.Parent = W
local studio = R:IsStudio()
local function smooth(n)
	n = clamp(n, 0, 1)
	return n * n * (3 - 2 * n)
end
local function swell(n, a, b, c, d)
	return smooth((n - a) / (b - a)) * smooth((d - n) / (d - c))
end
local function actor(name, pos, range, first, period, duration)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = group
	return {
		f = f,
		p = pos,
		r = range,
		first = first,
		period = period,
		duration = duration,
		bits = {},
		sounds = {},
		fog = {},
		trails = {},
		glow = {},
		on = false,
	}
end
local function part(e, name, hue, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = v(0.1, 0.1, 0.1)
	p.Position = e.p
	p.Color = col(hue or "FFFFFF")
	p.Material = material or mat.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = e.f
	table.insert(e.bits, p)
	return p
end
local function span(p, a, b, w, h, opacity)
	local d = b - a
	if d.Magnitude < 0.05 or opacity < 0.02 then
		p.Transparency = 1
		return
	end
	p.CFrame = CFrame.lookAt((a + b) * 0.5, b, math.abs(d.Unit.Y) > 0.975 and v(1, 0, 0) or v(0, 1, 0))
	p.Size = v(w, h, d.Magnitude + 0.06)
	p.Transparency = 1 - opacity
end
local function lamp(e, p, hue, radius)
	local q = Instance.new("PointLight")
	q.Color = col(hue)
	q.Shadows = false
	q.Range = radius
	q.Brightness = 0
	q.Enabled = false
	q.Parent = p
	table.insert(e.glow, q)
	return q
end
local function dust(e, p, h1, h2, scale, drift, lifetime, opacity)
	local m = Instance.new("ParticleEmitter")
	m.Name = "Suspended haze"
	m.Enabled = false
	m.Rate = 0
	m.Texture = "rbxasset://textures/particles/smoke_main.dds"
	m.Color = ColorSequence.new(col(h1), col(h2))
	m.Rotation = NumberRange.new(-180, 180)
	m.RotSpeed = NumberRange.new(-50, 50)
	m.SpreadAngle = Vector2.new(36, 36)
	m.Speed = NumberRange.new(scale * 0.29, scale * 0.59)
	m.Acceleration = drift
	m.Lifetime = NumberRange.new(lifetime * 0.59, lifetime)
	m.Size = NumberSequence.new(scale * 0.31, scale)
	m.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.18, 1 - opacity),
		NumberSequenceKeypoint.new(1, 1),
	})
	m.LightInfluence = 0.49
	m.Parent = p
	table.insert(e.fog, m)
	return m
end
local function emit(m, rate)
	m.Rate = math.max(0, rate)
	m.Enabled = rate > 0.05
end
local function streak(e, p, width, life, h1, h2)
	local a, b = Instance.new("Attachment", p), Instance.new("Attachment", p)
	a.Position = v(-width * 0.5, 0, 0)
	b.Position = v(width * 0.5, 0, 0)
	local trail = Instance.new("Trail")
	trail.Attachment0 = a
	trail.Attachment1 = b
	trail.Enabled = false
	trail.FaceCamera = true
	trail.Color = ColorSequence.new(col(h1), col(h2))
	trail.LightEmission = 0.47
	trail.Lifetime = life
	trail.WidthScale = NumberSequence.new(1, 0.15)
	trail.Transparency = NumberSequence.new(0.17, 1)
	trail.Parent = p
	table.insert(e.trails, trail)
	return trail
end
local function voice(e, p, key, gain, rate, far, loop, thick)
	local s = Instance.new("Sound")
	s.Name = loop and "Weather bed" or "Transient"
	s.Volume = 0
	s.PlaybackSpeed = rate
	s.Looped = loop
	s.RollOffMode = Enum.RollOffMode.LinearSquare
	s.RollOffMaxDistance = far
	s.RollOffMinDistance = math.min(62, far * 0.22)
	s.SoundId = "rbxasset://sounds/" .. key
	local fx = Instance.new("EqualizerSoundEffect")
	fx.HighGain, fx.MidGain, fx.LowGain = thick and -18 or -5, thick and -8 or -1, thick and 4 or 1
	fx.Parent = s
	s.Parent = p
	local obj = { s = s, at = p, gain = gain, far = far, fired = false }
	table.insert(e.sounds, obj)
	return obj
end
local function mix(obj, level)
	local s = obj.s
	if level > 0 and (obj.at.Position - obj.eye).Magnitude < obj.far then
		s.Volume = level * obj.env * obj.gain
		if s.Looped then
			if not s.IsPlaying then
				s:Play()
			end
		elseif not obj.fired then
			obj.fired = true
			s:Play()
		end
	elseif s.IsPlaying then
		s:Stop()
		s.Volume = 0
	end
end
local function clear(e)
	if not e.on then
		return
	end
	e.on = false
	for _, p in e.bits do
		p.Transparency = 1
	end
	for _, s in e.sounds do
		s.s:Stop()
		s.s.Volume = 0
		s.fired = false
	end
	for _, m in e.fog do
		m.Enabled = false
		m:Clear()
	end
	for _, t in e.trails do
		t.Enabled = false
		if t:IsA("Trail") then t:Clear() end
	end
	for _, l in e.glow do
		l.Enabled = false
		l.Brightness = 0
	end
end
local rumble = "impact_explosion_03.mp3"
local rush = "action_falling.ogg"
local splash = "impact_water.mp3"
local eruption = actor("Eruption", vent, 940, 23, 178, 25)
do
	local e = eruption
	local core = part(e, "Flue")
	core.Position = vent + v(0, 15, 0)
	local blast = voice(e, core, rumble, 0.31, 0.54, 510, false, true)
	local churn = voice(e, core, rush, 0.34, 0.43, 395, true, true)
	local glow = lamp(e, core, "FF732B", 53)
	local fire = dust(e, core, "FFA74D", "BC4024", 28, v(1, 24, 0), 1.75, 0.78)
	local plume = part(e, "Leeward column")
	local cloud = dust(e, plume, "674149", "9A7E83", 64, v(5, 13, 1), 4.2, 0.72)
	-- Molten curtains stay legible beyond the Sootwatch rim, including at low quality.
    local curtains={}
    for i=1,6 do
        local a,b=Instance.new("Attachment",core),Instance.new("Attachment",core)
        a.Position=v(7*cos(i*2.4),-15,7*sin(i*2.4))
        local beam=Instance.new("Beam")
        beam.Name="Lava fountain";beam.Enabled=false
        beam.Attachment0=a;beam.Attachment1=b;beam.FaceCamera=true
        beam.Color=ColorSequence.new(col(i%2==0 and "FFC463" or "FF8633"),col("AC3824"))
        beam.LightEmission=.27;beam.LightInfluence=.15;beam.Segments=12
        beam.Width0=6+i%3*2.1;beam.Width1=1.4
        beam.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.13),NumberSequenceKeypoint.new(.68,.31),NumberSequenceKeypoint.new(1,1)})
        beam.CurveSize0=32;beam.CurveSize1=29;beam.Parent=core
        a.Axis=v(.12*cos(i*2.4),1,.12*sin(i*2.4)).Unit
        b.Axis=v(.76*cos(i*2.4),.65,.76*sin(i*2.4)).Unit
        table.insert(e.trails,beam)
        curtains[i]={beam,b}
    end
    local pieces = {}
	for i = 1, 29 do
		local coal = i % 5 == 0
		local p = part(
			e,
			coal and "Cooling scoria" or "Thrown clinker",
			coal and "683837" or (i % 2 == 0 and "FFB14C" or "E7642B"),
			coal and mat.Basalt or mat.Neon
		)
		local width = coal and 4.2 or 1.25 + (i % 5) * 0.43
		p.Size = v(width, width * 0.82, width * 1.22)
		pieces[i] = {
			p = p,
			trail = streak(e, p, width * 0.8, coal and 0.31 or 0.47, "FFC253", "A3241F"),
			a = i * 2.4,
			r = 19 + (i * 19) % 64,
			h = 82 + (i * 31) % 103,
			d = 2.82 + (i % 5) * 0.36,
		}
	end
	e.draw = function(t, visible)
		local pulse = swell(t, 1.4, 4.1, 13, 18.7)
		local body = swell(t, 0.3, 2.2, 14, 22)
		mix(blast, t > 1.88 and t < 9 and 1 or 0)
		mix(churn, body * (0.9 + 0.1 * sin(t * 3.1)))
		if not visible then
			return
		end
		glow.Enabled = body > 0
		glow.Brightness = body * (2.6 + 0.35 * sin(t * 4.1))
		emit(fire, body * 15)
        for i,pair in curtains do
            local angle=i*2.4+.14*sin(t*2.1+i)
            local spread=(11+i%3*3.6)*pulse
            local height=(126+17*sin(i+t*2.7)+10*cos(i*3-t*3.2))*pulse
            pair[2].Position=v(spread*cos(angle),height-15,spread*sin(angle))
            pair[1].Enabled=height>22
            pair[1].CurveSize0=height*.34
            pair[1].CurveSize1=height*.26
        end
		plume.Position = vent + v(7 * sin(t * 0.8), 12 + pulse * (78 + 10 * sin(3 * t)), 5 * cos(t))
		emit(cloud, swell(t, 1.3, 3, 15, 20.4) * 14)
		for i, b in pieces do
			local u = ((t - 1.6) / b.d + i * 0.618) % 1
			local a = b.a + sin(t * 0.48) * 0.14
			local r = b.r * (0.045 + u * 0.95)
			local h = (b.h + 12 * sin(t * 2 + i)) * pulse * 4 * u * (1 - u)
			local p = b.p
			local at = vent + v(cos(a) * r, 2 + h, sin(a) * r * 0.81)
			local show = swell(u, 0, 0.09, 0.68, 0.98) * pulse
			if pulse > 0 and not (u > 0.55 and (at - vent).Y < 8) and show > 0.04 then
				if b.prev and b.prev > u then
					b.trail:Clear()
				end
				p.CFrame = cf(at) * rot(i + t * 3, i, u * 10)
				p.Transparency = 1 - show
				b.trail.Enabled = show > 0.22
			else
				p.Transparency = 1
				b.trail.Enabled = false
			end
			b.prev = u
		end
	end
end
local snow = actor("Avalanche", sample(3, 0.47), 710, 58, 148, 16)
do
	local e = snow
	local slab = part(e, "Fracture")
	slab.Position = sample(3, 0.09)
	local crack = voice(e, slab, rumble, 0.22, 0.94, 399, false, true)
	local mover = part(e, "Pressure wave")
	local roar = voice(e, mover, rush, 0.42, 0.59, 340, true, true)
	local blocks, puffs = {}, {}
	for lane = 1, 5 do
		local src = part(e, "Dry snow")
		local fog = dust(e, src, "9CB1C4", "91A3BE", 24, v(-5.2, 5, 1), 1.82, 0.37)
		puffs[lane] = { src, fog }
		for layer = 1, 5 do
			local n = 5 * (lane - 1) + layer
			local p = part(
				e,
				layer == 1 and "Blue ice" or "Packed powder",
				({ "A2BED0", "EBF7FB", "CCDFF1", "BED7E7", "EBF5FC" })[layer],
				layer == 1 and mat.Glacier or mat.Snow
			)
			local k = layer == 1 and 0.55 or (1 + 0.14 * sin(n))
			p.Size = v(8.5 * k, 7.7 * k, 9.6 * k)
			blocks[n] =
				{ p = p, lane = lane, lag = (layer - 1) * 0.54 + 0.38 * math.abs(lane - 3) + 0.24 * sin(n), spin = 1.45
					+ 0.6 * cos(n) }
		end
	end
	local function runout(x)
		return smooth((x - 1.3) / 6.7)
	end
	e.draw = function(t, visible)
		mover.Position = sample(3, runout(t - 0.95)) + v(0, 5, 0)
		mix(crack, t > 0.8 and t < 4.6 and 1 or 0)
		mix(roar, swell(t, 0.5, 3.4, 8.4, 13.9))
		if not visible then
			return
		end
		for lane, pair in puffs do
			local t0 = t - math.abs(lane - 3) * 0.43
			pair[1].Position = sample(lane, runout(t0 - 0.28)) + v(0, 5, 0)
			emit(pair[2], swell(t0, 0.78, 2, 8.6, 11.35) * 6)
		end
		for n, b in blocks do
			local f = t - b.lag
			local u = runout(f)
			local a = tau * u * b.spin
			local h = 1.2 + 4.3 * math.abs(sin(n + a * 2)) * sin(u * math.pi)
			local pt = sample(b.lane, u) + v(2.7 * sin(n), h, 2.8 * cos(n))
			b.p.CFrame = cf(pt) * rot(n + a * 0.52, 1.2 * n + 0.38 * a, n + a)
			b.p.Transparency = 1 - swell(f, 0.32, 1.38, 8.4, 12.3) * 0.92
		end
	end
end
local spring = actor("Geyser", pool, 480, 7, 61, 17)
do
	local e = spring
	local throat = part(e, "Thermal fissure")
	local crest = part(e, "Mineral plume")
	local hiss = voice(e, throat, rush, 0.27, 1.16, 173, true, false)
	local rushOut = voice(e, throat, splash, 0.26, 0.74, 183, false, false)
	local steam = dust(e, crest, "A5C9D0", "718FA2", 13, v(2, 3, 0), 1.91, 0.38)
	local boil = dust(e, throat, "8ABCBF", "ABAE99", 7, v(-2, 5, 0), 1.78, 0.41)
	local water, spume = {}, {}
	for i = 1, 6 do
		water[i] = part(e, "Sinter spout", ({ "5CCAD6", "7CE1EB", "B6F2F8" })[1 + i % 3], mat.SmoothPlastic)
	end
	for i = 1, 20 do
		local p = part(e, "Falling spray", i % 2 == 0 and "B5ECF4" or "87D5E8")
		spume[i] = { p, streak(e, p, 0.32, 0.18, "B0E9F3", "53A8BE") }
	end
	e.draw = function(t, visible)
		local open = swell(t, 1.9, 3.3, 9.25, 13.5)
		local hot = swell(t, 0, 1.8, 11, 14.95)
		mix(hiss, hot * (0.55 + 0.45 * open))
		mix(rushOut, t > 2.05 and t < 5 and 1 or 0)
		if not visible then
			return
		end
		local rise = open * (42 + 5.5 * sin(t * 2.4) + 2 * sin(t * 4.96))
		local wind = rise * 0.059
		crest.Position = pool + v(wind, rise, 1.2 * sin(t * 1.52) * open)
		emit(steam, open * 13)
		emit(boil, hot * 10)
		for i, p in water do
			local a = i * 2.4
			local dir = v(cos(a), 0, sin(a))
			local h = rise * (0.83 + 0.14 * sin(t * 3.7 + i))
			local q = pool + dir * (1.9 + 0.72 * cos(i + t * 4)) + v(wind, h, 0)
			local width = i == 1 and 2.22 or 0.79 + sin(i) * 0.27
			span(p, pool + dir * 0.67, q, width, width * 0.85, open * 0.72)
		end
		for i, row in spume do
			local u = (t / (1.56 + i % 3 * 0.3) + i * 0.382) % 1
			local a = i * 2.4
			local dir = v(cos(a), 0, sin(a))
			local pt = pool
				+ v(wind, 0, 0)
				+ dir * (0.75 + u * (6 + i % 7))
				+ v(0, rise * (0.85 + 0.16 * sin(i)) * (1 - u * u) + 9 * sin(u * math.pi) * open, 0)
			local drop = row[1]
			span(drop, pt, pt + dir * 0.45 + v(0, 0.23 - u * 1.6, 0), 0.42, 0.42, open * swell(u, 0, 0.08, 0.7, 1))
			if row[3] and row[3] > u then
				row[2]:Clear()
			end
			row[3] = u
			row[2].Enabled = drop.Transparency < 0.93
		end
	end
end
-- The cold streamer is an afterglow, not a second flash. The source position
-- and beat are the original weather controller's. No new camera shakes.
local thunder = actor("Storm", bolt, 1150, 0, 13, 7.55)
do
	local e = thunder
	local src = part(e, "Resonant ridge")
	local voiceA = voice(e, src, rumble, 0.27, 0.52, 1150, false, true)
	local voiceB = voice(e, src, rush, 0.18, 0.40, 901, true, true)
	local glow = lamp(e, src, "9988FF", 45)
	local branches = {}
	for i = 1, 12 do
		branches[i] = part(e, "Violet streamer", i % 2 == 0 and "8386EB" or "A7DAF6", mat.Neon)
	end
	e.draw = function(t, visible, dist)
		local delay = 0.19 + dist / 565
		mix(voiceA, t >= delay and 1 or 0)
		mix(voiceB, swell(t, delay, delay + 0.5, delay + 1.4, delay + 3.65))
		if not visible then
			return
		end
		local a = swell(t, 0, 0.18, 0.4, 1.25)
		glow.Enabled = a > 0
		glow.Brightness = 1.3 * a
		for sign = 0, 1 do
			local from = bolt
			for j = 1, 6 do
				local b = (2 * sign - 1)
				local to = bolt + v(
					b * (6 * j + 4 * sin(j * 3.8)),
					j * (4.8 + sign) + sin(j * 2) * 3,
					6 * sin(j) + 7 * j
				)
				local k = swell(t, 0.045 * j, 0.12 + 0.045 * j, 0.39 + 0.045 * j, 1.3 + 0.045 * j)
				span(branches[sign * 6 + j], from, to, 0.35, 0.31, k * 0.7)
				from = to
			end
		end
	end
end
local actors = { eruption, snow, spring, thunder }
local epoch = W:GetServerTimeNow()
local accum = 0
local function step(dt)
	accum += dt
	if accum < 0.041 or not W.CurrentCamera then
		return
	end
	accum %= 0.041
	local now = W:GetServerTimeNow()
	local elapsed = math.max(0, now - (W:GetAttribute("CC07WorldEpoch") or epoch))
	local eye = W.CurrentCamera.CFrame.Position
	local reduced = W:GetAttribute("CCReducedMotion") == true or P:GetAttribute("CCReducedMotion") == true
	local base = W:FindFirstChild("CC08 Local Atmosphere")
	local rain = W:FindFirstChild("CC07 local light drizzle")
	local cover = rain and rain:GetAttribute("Sheltered") == true
	local preview = studio and W:GetAttribute("CC10PreviewEvent")
	for _, e in actors do
		local dist = (e.p - eye).Magnitude
		local t = (elapsed - e.first) % e.period
		if e == thunder then
			t = if base and base:GetAttribute("Event") == "Magical storm" then (elapsed - 11.25) % 13 else -1
		end
		if type(preview) == "string" then
			local seek = W:GetAttribute("CC10PreviewSeek")
			local live = W:GetAttribute("CC10PreviewStartTime")
            local after = if type(live)=="number" then math.max(0,now-live) else 0
            t = if preview == e.f.Name then (type(seek) == "number" and seek+after or (now - epoch) % e.duration) else -1
		end
		local active = t >= 0 and t < e.duration and dist < e.r
		if not active or reduced ~= e.reduced or (e.last and t < e.last - 0.05) then
			clear(e)
		end
		if active then
			e.on = true
			for _, obj in e.sounds do
				obj.eye = eye
				obj.env = (cover and 0.29 or 1) * (reduced and 0.4 or 1)
			end
			e.draw(t, not reduced, dist)
		end
		e.last = t
		e.reduced = reduced
		if studio then
			e.f:SetAttribute("Active", active)
			e.f:SetAttribute("Reduced", reduced)
			if active then
				e.f:SetAttribute("Phase", t)
			end
		end
	end
end
local heartbeat = R.Heartbeat:Connect(step)
script.Destroying:Connect(function()
	heartbeat:Disconnect()
	group:Destroy()
end)
