-- Deepways 11 | movement pass
-- Deepways: near-field brood animation and shared rare visitor. No gameplay effects.
-- Existing drakes and elder rig poses remain the sole responsibility of their own scripts.
local Run = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
local W = workspace
local root = W:WaitForChild("CC10 Deepways"):WaitForChild("brood")
local elders = W:WaitForChild("CC08 Deepwild"):WaitForChild("elder"):WaitForChild("Elders")
local V, F, A = Vector3.new, CFrame.new, CFrame.Angles
local abs, sin, cos, pi, clamp = math.abs, math.sin, math.cos, math.pi, math.clamp
local studio = Run:IsStudio()
local start = W:GetServerTimeNow()
local moved, poses = {}, {}
local function move(p, f)
	moved[#moved + 1] = p
	poses[#poses + 1] = f
end
local function attr(a, k, v)
	if a[k] ~= v then
		a[k] = v
		a.g:SetAttribute(k, v)
	end
end
local function ramp(t)
	t = clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
local function window(t, a, b, c, d)
	return ramp((t - a) / (b - a)) * ramp((d - t) / (d - c))
end
local function pulse(t, a, w)
	return ramp(1 - abs(t - a) / w)
end
local function bind(name)
	local g = root:WaitForChild(name)
	local a = g:GetAttributes()
	a.g = g
	a.parts = {}
	a.units = {}
	a.joints = {}
	a.effects = { Puff = {}, Flare = {} }
	a.nextFrame = -1
	for _, p in g:GetChildren() do
		local j = p:GetAttribute("Joint")
		if not j then
			continue
		end
		if a.effects[j] then
			a.effects[j][tonumber(p.Name:match("%d+$"))] = p
			continue
		end
		a.parts[#a.parts + 1] = p
		if not a.units[j] then
			a.units[j] = {}
			a.joints[j] = (j == "Eye" and a.Head) or (j == "Paws" and a.Chest) or a[j] or F()
		end
		if (j == "Egg1" or j == "Egg2") and p.Name == "Shell" then
			a.joints[j] = a.Basis:ToObjectSpace(p.CFrame) * F(0, -p.Size.Y * 0.48, 0)
		end
	end
	for _, p in a.parts do
		local j = p:GetAttribute("Joint")
		table.insert(a.units[j], { p, (a.Basis * a.joints[j]):ToObjectSpace(p.CFrame) })
	end
	if a.Keeper then
		a.adult = elders:WaitForChild(a.Keeper)
		a.light = g.Down.Warmth
		a.signals = {}
		local steam = a.adult:WaitForChild("Mist")
		for k = 1, 11 do
			a.signals[k] = steam:WaitForChild("Sigh" .. k)
		end
		a.onGuard = false
		a.alert = 0
		a.yaw = 0
		a.pitch = 0
	end
	return a
end
local function place(a, j, frame)
	for _, p in a.units[j] do
		move(p[1], frame * p[2])
	end
end
local function hide(effects)
	for _, p in effects do
		p.Transparency = 1
	end
end
local babies = { bind("Flint"), bind("Névé"), bind("Chime") }
local visitor = bind("Vesper")
-- CC08Elders remains authoritative. Drift existing exhalation colours outwards as
-- cinders, frost flakes or sparks. Do not move the adult, alter a duel or change a hitbox.
local function dust(a, now)
	if a.adult:GetAttribute("Exhaling") then
		a.flareLive = true
		for k, p in a.effects.Flare do
			local u = (now * (a.Index == 2 and 1.54 or 2.42) + k * 0.39) % 1
			local n = 2 + math.floor(u * 8)
			local point = a.signals[n]
			local q = point.Position:Lerp(a.signals[n + 1].Position, u * 8 % 1)
			local phase = k * 2.4 + now * 0.6
			local r = point.Size.X * 0.53 + u * (a.Index == 3 and 3.2 or 2.4)
			local y = a.Index == 1 and 2.35 * u * u or a.Index == 2 and -2.51 * u * u or 0.51 * sin(k * 5 + u * 14)
			local v = V(cos(phase) * r, y + sin(phase) * r, sin(phase * 1.24) * r)
			move(p, F(q + v) * A(u * 4, k, phase + u * 4))
			p.Transparency = 1 - (1 - point.Transparency) * sin(pi * u)
		end
	elseif a.flareLive then
		hide(a.effects.Flare)
		a.flareLive = false
	end
end
local function nest(a, now, eye, watcher, force)
	local base = a.Basis
	local camDist = (base.Position - eye).Magnitude
	local localSight = watcher and base:PointToObjectSpace(watcher)
	local close = localSight and localSight.Magnitude or math.huge
	if not force and now < a.nextFrame then
		return
	end
	local dt = clamp(now - (a.prev or now), 0, 0.4)
	a.prev = now
	if camDist > 230 and close > 32 and not force then
		if a.puffLive then
			hide(a.effects.Puff)
			a.puffLive = false
		end
		a.nextFrame = now + 0.55
		return
	end
	a.nextFrame = now + ((camDist < 80 or close < 25) and 0 or camDist < 120 and 0.047 or 0.12)
	local i = a.Index
	local t = now + (i - 1) * 7.13
	local k = t % 25
	-- Only an avatar at the summit triggers a local display. A player under the
	-- nursery, an orbit camera, or another client's position is not an intruder.
	local guard = close < (a.onGuard and 20 or 15.3) and localSight.Y > -0.4 and localSight.Y < 10
	if guard ~= a.onGuard then
		a.onGuard = guard
		a.startGuard = now
		if guard then
			attr(a, "Warnings", (a.Warnings or 0) + 1)
		end
	end
	local alpha = force and 1 or 1 - math.exp(-5 * dt)
	local yaw, pitch = 0, 0
	if guard then
		yaw = clamp(math.atan2(0.73 - localSight.X, math.max(1, -localSight.Z - 0.57)), -0.98, 0.98)
		pitch = clamp(math.atan2(localSight.Y - 1.9, math.max(close, 1)), -0.28, 0.51)
	end
	a.alert += ((guard and 1 or 0) - a.alert) * alpha
	a.yaw += (yaw - a.yaw) * alpha
	a.pitch += (pitch - a.pitch) * alpha
	local alarm = a.alert
	local calm = 1 - alarm
	local sleep = window(k, 14.65, 16.21, 21.85, 23.68) * calm
	local peck = (pulse(k, 4.1, 0.73) + pulse(k, 5.28, 0.44)) * calm
	local hop = window(k, 8, 8.47, 8.53, 9.08) * calm
	local wing = window(k, 7.24, 8, 10.55, 12.4) * calm
	local exhale = math.max(
		window(k, 11.8, 12.25, 12.68, 13.33) * calm,
		guard and alarm * window((now - a.startGuard) % 6.81, 0.29, 0.58, 1.34, 1.97) or 0
	)
	local lookout = window(k, 2.21, 3.88, 5.57, 6.85) * calm
	-- Blend amplitudes of continuous phases. Multiplying the lifetime by an
	-- evolving frequency caused large jumps during sleep and territory responses.
	local breath = 0.058 * ((1 - sleep) * sin(t * 2.65) + sleep * sin(t * 1.14))
	local blink = math.max(sleep, pulse(t % 5.33, 2.52, 0.125))
	local chest = base
		* a.Chest
		* F(-0.08 * lookout, breath + 1.03 * hop - 0.19 * sleep + 0.23 * alarm, -0.24 * alarm)
		* A(0.078 * alarm - 0.087 * sleep - 0.119 * peck, 0.17 * lookout + 0.42 * a.yaw, 0)
	local relative = chest * a.Chest:Inverse()
	local head = relative
		* a.Head
		* F(-0.17 * lookout, -0.29 * sleep - 0.19 * peck, 0)
		* A(
			0.11 + 0.64 * exhale - 0.39 * sleep - 0.55 * peck + a.pitch,
			0.64 * lookout + 0.076 * calm * sin(1.79 * t) + 0.58 * a.yaw,
			0.11 * sin(t * 1.41) * calm + 0.29 * sleep
		)
	place(a, "Chest", chest)
	place(a, "Head", head)
	place(a, "Eye", head)
	place(a, "Jaw", head * a.Head:ToObjectSpace(a.Jaw) * A(-0.04 - 0.53 * exhale, 0, 0))
	for _, couple in a.units.Eye do
		couple[1].Transparency = blink
	end
	place(a, "Paws", base * a.Chest * F(0, 1.03 * hop, 0))
	for _, s in { -1, 1 } do
		local j = s < 0 and "L" or "R"
		local fan = math.max(wing, alarm * 0.92)
		local flutter = wing * 0.46 * sin(13.64 * t) + alarm * 0.11 * sin(t * 7.24)
		place(
			a,
			j,
			relative * a[j] * A(-0.09, -s * (1 - fan) * 0.96, s * (flutter + 0.08 * fan + 0.07 * sin(3.25 * t)))
		)
	end
	local tail = relative * a.Tail1
	for q = 1, 3 do
		tail *= A(
			-0.057 + 0.106 * sin(t * 3.09 - 0.92 * q),
			0.24 + 0.19 * (calm * sin(t * 2.27 - 0.71 * q) + alarm * sin(t * 4.37 - 0.71 * q)) * (1 - 0.75 * sleep),
			0
		)
		place(a, "Tail" .. q, tail)
		tail *= F(0, 0, 0.56)
	end
	for q = 1, 2 do
		local j = "Egg" .. q
		local rock = pulse(k, 2.2 + q * 1.04, 0.8) + pulse(k, 19 + q * 0.85, 0.46)
		place(a, j, base * a.joints[j] * A(0.053 * rock, 0.0, 0.107 * rock * sin(t * 19)))
	end
	a.light.Brightness = 0.68 + 0.065 * cos(t * 2.62) + 0.59 * exhale
	if exhale > 0.015 then
		a.puffLive = true
		local mouth = head * F(0, -0.34, -1.26)
		for q, p in a.effects.Puff do
			local u = (t * (i == 3 and 3.06 or 1.76) + q * 0.53) % 1
			local curve = i == 1 and u * u * 1.41 or i == 2 and -0.39 * u * u or 0.31 * (q % 2 - 0.5)
			local v = V(u * 0.49 * sin(q * 2.4), curve + u * 0.52 * cos(q * 2.4), -u * 3.32)
			move(p, mouth * F(v) * A(1.04 * u, q, t * 4.1 + 0.45 * q))
			p.Transparency = 1 - exhale * sin(pi * u)
		end
	elseif a.puffLive then
		hide(a.effects.Puff)
		a.puffLive = false
	end
	local mood = guard and (exhale > 0.16 and "Warning" or "Guarding")
		or sleep > 0.54 and "Dozing"
		or wing > 0.14 and "First flight"
		or lookout > 0.34 and "Egg check"
		or exhale > 0.15 and "Practice"
		or "Listening"
	attr(a, "Mood", mood)
	attr(a, "OnGuard", guard)
end
-- A visible west-to-east passage, not a teleport. No spawning or allocation on each flyby.
-- Begins at 03:55 into the server's run and repeats every 13 minutes.
local function soar(a, t, eye, force)
	local k = (t - 235) % a.Period
	if k >= a.Duration then
		if a.live then
			hide(a.parts)
			a.live = false
			a.fade = nil
			attr(a, "State", "Beyond the pass")
		end
		return
	end
	if not force and t < a.nextFrame then
		return
	end
	local u = k / a.Duration
	local p = V(14 + 920 * (u - 0.5), 391 - 100 * sin(pi * u) ^ 2, 18 + 103 * sin(2 * pi * u))
	local course = V(920, -100 * pi * sin(2 * pi * u), 206 * pi * cos(2 * pi * u))
	local bank = 0.39 * sin(2 * pi * u)
	local glide = window(k, 12, 16, 26, 31)
	local beat = t * 2.34
	local flap = sin(beat) * (1 - glide)
	local base = CFrame.lookAt(p, p + course) * F(0, 0.87 * flap, 0) * A(0.043 * flap, 0, bank)
	a.nextFrame = t + ((eye - p).Magnitude < 200 and 0 or 0.03)
	if not a.live then
		a.live = true
		attr(a, "Sightings", (a.Sightings or 0) + 1)
	end
	local fade = 1 - window(k, 0, 4.5, 41.5, 46)
	if a.fade ~= fade then
		for _, pt in a.parts do
			pt.Transparency = fade
		end
		a.fade = fade
	end
	attr(a, "State", glide > 0.62 and "Sailing" or "Crossing")
	place(a, "Root", base)
	place(a, "Head", base * a.Head * A(-0.24 * glide + 0.047 * sin(t), 0.15 * sin(t * 0.72), -0.6 * bank))
	for _, s in { -1, 1 } do
		for j = 1, 2 do
			local n = (s < 0 and "L" or "R") .. j
			local flex = sin(beat - 0.63 * (j - 1)) * (1 - glide)
			place(
				a,
				n,
				base * a[n] * A(-0.031, -s * 0.052 * cos(beat) * (1 - glide), s * (0.084 + 0.33 * flex + 0.11 * glide))
			)
		end
	end
	local tail = base * a.Fin1
	for n = 1, 9 do
		tail *= A(0.063 * sin(t * 1.6 - n * 0.54), 0.091 * cos(t * 1.23 - n * 0.48) - bank * 0.11, 0.009)
		place(a, "Fin" .. n, tail)
		tail *= F(0, 0, 4.6)
	end
end
local quietLast = false
local before, prior, priorWatcher, connection
connection = Run.Heartbeat:Connect(function()
	if not root.Parent then
		connection:Disconnect()
		return
	end
	local cam = W.CurrentCamera
	if not cam then
		return
	end
	local preview = studio and root:GetAttribute("BroodSecond")
	local testView = studio and root:GetAttribute("BroodWatcher")
	local simulated = typeof(preview) == "number"
	local quiet = W:GetAttribute("CCReducedMotion") == true or player:GetAttribute("CCReducedMotion") == true
	if quiet and quietLast then
		return
	end
	local force = preview ~= prior or testView ~= priorWatcher or quiet ~= quietLast
	if quiet ~= quietLast then
		root:SetAttribute("AtRest11", quiet)
	end
	quietLast = quiet
	local clock = simulated and preview
		or math.max(0, W:GetServerTimeNow() - (W:GetAttribute("CC07WorldEpoch") or start))
	if quiet then
		clock = 0
	end
	if before and before > clock then
		force = true
	end
	prior, priorWatcher, before = preview, testView, clock
	local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local watcher = (simulated and typeof(testView) == "Vector3" and testView) or (body and body.Position)
	table.clear(moved)
	table.clear(poses)
	for _, a in babies do
		-- Select each nest's own listening pose in reduced-motion mode.
		if quiet then
			nest(a, 25 - (a.Index - 1) * 7.13, cam.CFrame.Position, nil, true)
			hide(a.effects.Flare)
			a.flareLive = false
		else
			nest(a, clock, cam.CFrame.Position, watcher, force)
			dust(a, clock)
		end
	end
	soar(visitor, clock, cam.CFrame.Position, force)
	if #moved > 0 then
		W:BulkMoveTo(moved, poses, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)
