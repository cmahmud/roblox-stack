-- Deepways 11 | movement pass
-- Highwild 09 • the three wardens. Local scenery only, one clock for every player.
-- This replaces CC08Elders in place. CC07 drakes, routes, dens and wildlife remain independent.
local Run = game:GetService("RunService")
local W = workspace
local elders = W:WaitForChild("CC08 Deepwild"):WaitForChild("elder"):WaitForChild("Elders")
local rig = W:WaitForChild("CC09 Highwild"):WaitForChild("dragons")
local fx = rig:WaitForChild("Reedglass")
local pool = fx:GetAttribute("Pool")
local V, F, A = Vector3.new, CFrame.new, CFrame.Angles
local pi, sin, cos, clamp, abs = math.pi, math.sin, math.cos, math.clamp, math.abs
local UP, flat = V(0, 1, 0), V(1, 0, 1)
local origin = W:GetServerTimeNow()
local function ramp(x)
	x = clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
local function window(t, a, b, c, d)
	return ramp((t - a) / (b - a)) * ramp((d - t) / (d - c))
end
local function pulse(t, c, w)
	return ramp(1 - abs(t - c) / w)
end
local function unit(v, fallback)
	local h = v * flat
	return h.Magnitude > 0.0001 and h.Unit or fallback
end
local function arc(a, b, x)
	local yaw = math.atan2(a:Cross(b).Y, a:Dot(b))
	return A(0, yaw * x, 0):VectorToWorldSpace(a)
end
local moved, poses, cast = {}, {}, {}
local function place(p, cf)
	moved[#moved + 1] = p
	poses[#poses + 1] = cf
end
local function put(a, k, v)
	if a[k] ~= v then
		a[k] = v
		a.actor:SetAttribute(k, v)
	end
end
local function count(a, k)
	put(a, k, (a[k] or 0) + 1)
end
local function pose(a, j, cf)
	for _, r in a.groups[j] do
		place(r[1], cf * r[2])
	end
end
local function tag(a, p, j, cf)
	local v = cf.Position
	if j == "LeftWing" or j == "RightWing" then
		local s = j == "LeftWing" and -1 or 1
		-- Split the original sail ONLY along alar fingers. All wedge halves of a panel
		-- share a transform. The two hinge axes are the shared membrane edges.
		-- A right wedge's box centre can lie exactly on its hypotenuse.
		-- Use the actual triangle centroid so the ice wyvern's split outer sail
		-- moves together rather than tearing beside the third spar.
		if p.Name == "Sail" then
			v = cf * V(0, -p.Size.Y / 6, p.Size.Z / 6)
		end
		local dx, dz = v.X * s - 12.8, v.Z + 4.45
		local out = dx + 4.6 / 17.61 * dz
		local tip = dx - 8.8 / (a.Element == "Fire" and 16.45 or 13.96) * dz
		if
			p.Name == "Forked pinion"
			or p.Name == "Leading edge"
			or p.Name == "Fulminite tip"
			or (p.Name == "Sail" and tip > 0.02)
		then
			j = j .. "Tip"
		elseif p.Name == "Alar finger" or p.Name == "Storm finger" or (p.Name == "Sail" and out > 0.02) then
			j = j .. "Wrist"
		end
	elseif
		j == "Chest"
		and (p.Name == "Gorget" or p.Name == "Bell" or p.Name == "Collar scale" or (p.Name == "Spine" and v.Z < -2))
	then
		j = "Throat"
	elseif p.Name == "Lid" then
		j = "Lids"
	elseif p.Name == "Iris" or p.Name == "Slit" then
		table.insert(a.eyes, p)
	end
	if not a.groups[j] then
		a.groups[j] = {}
	end
	table.insert(a.groups[j], { p, cf })
end
for i, name in { "Caldera", "Hoarfrost", "Cumulon" } do
	local m = elders:WaitForChild(name)
	local g = rig:WaitForChild(name)
	local a = m:GetAttributes()
	a.actor = m
	a.p = a.Home.Position
	a.front = a.Home.LookVector
	a.lip = a.p + a.front * 84 + V(0, 34, 0)
	a.groups, a.eyes, a.breath = {}, {}, {}
	a.nextFrame = -math.huge
	a.index = i
	for _, j in m:GetChildren() do
		if not j:IsA("Folder") then
			continue
		end
		local rest = j:GetAttribute("Rest")
		for _, p in j:GetChildren() do
			if not p:IsA("BasePart") then
				continue
			end
			if j.Name == "Mist" then
				a.breath[tonumber(string.match(p.Name, "%d+$"))] = p
			else
				tag(a, p, j.Name, rest:ToObjectSpace(p.CFrame))
			end
		end
	end
	for _, q in g:GetChildren() do
		tag(a, q, q:GetAttribute("Joint"), q:GetAttribute("Offset"))
	end
	a.wings = {}
	for _, s in { -1, 1 } do
		local n = s == 1 and "Right" or "Left"
		local w = V(12.8 * s, 4.3, -4.45)
		local inner = V(8.2 * s, -0.18, 13.16)
		local bar = V(21.6 * s, 0.48, a.Element == "Fire" and 12 or 9.51)
		local j = n .. "Wing"
		a.wings[s] = {
			name = n,
			j = j,
			tip = j .. "Tip",
			wrist = j .. "Wrist",
			off = F(w),
			back = F(-w),
			inner = (inner - w).Unit,
			outer = (bar - w).Unit,
			root = F(2.44 * s, 1.58, -3.21),
			fold = A(0, -1.32 * s, 0) * A(0, 0, 0.17 * s) * A(-1.36, 0, 0),
		}
		assert(a.groups[j .. "Tip"] and a.groups[j .. "Wrist"], "Distal vane missing")
	end
	put(a, "Species", g:GetAttribute("Species"))
	put(a, "WingJoints", 6)
	for _, k in { "Sleeps", "Hunts", "Clashes", "Counters", "Disengages" } do
		put(a, k, 0)
	end
	cast[i] = a
end

-- Three permutations of one ensemble performance. The pair above the village
-- confront, feint, exchange breaths, parry and peel away. The free elder fishes.
-- Endpoints and tangents are authored in studs / seconds, including den entries.
local period = 76
local start, stop = { -8, 0, 8 }, { 47, 52, 67 }
local function nextRole(r)
	return (r + 1) % 3 + 1
end
local function previousRole(r)
	return r % 3 + 1
end
local center = V(14, 145, 18)
local function stem(a, s)
	return a.p + a.front * (84 * s * s * (2 - s)) + UP * (2.25 * ramp(s / 0.48) + 31.75 * ramp((s - 0.63) / 0.37))
end
local function path(a, role, opponent)
	local first, last = start[role] + 7.5, stop[role] - 7.5
	local knots = {}
	local function node(t, p, d)
		table.insert(knots, { t, p, d })
	end
	node(first, a.lip, a.front * 11.2)
	if role == 3 then
		local inner = a.lip * 0.57 + V(104, 210, 30) * 0.43 + UP * 27
		node(21, inner)
		node(26, V(104, 199, 39), V(0, -11, 13))
		node(31, V(104, 84, 83), V(0, -22, 12))
		node(34, V(104, 26, 117), V(0, -14, 13))
		node(36, pool + V(0, 12.1, -13.7), V(0, 0, 13))
		node(38.2, V(104, 30, 169), V(0, 17, 12))
		node(42.5, V(103, 119, 221), V(-2, 16, 11))
		node(47, a.index == 1 and V(63, 192, 245) or V(150, 192, 251), a.index == 1 and V(-24, 12, -8) or V(15, 12, -5))
		node(
			52.5,
			a.index == 3 and V(174, 234, 211) or a.lip * 0.60 + V(12, 235, 235) * 0.4 + UP * 30,
			a.index == 3 and V(0, 8, -10) or nil
		)
		node(56.3, a.lip + a.front * 56 + UP * 20)
	else
		local axis = unit(a.lip - opponent.lip, a.front)
		local cross = UP:Cross(axis)
		local function lead(t, r, h, side)
			node(t, center + axis * r + UP * h + cross * side)
		end
		node(first + (16 - first) * 0.53, a.lip * 0.49 + center * 0.51 + axis * 29 - cross * 56 + UP * 15)
		lead(16, 82, 19, -39)
		lead(19, 52, 8, -9)
		lead(21.2, 36, 1, -1)
		lead(22.4, role == 1 and 34 or 47, role == 1 and 0 or 6, 0)
		lead(24.1, role == 1 and 47 or 35, role == 1 and 4 or 0, 1)
		lead(25.5, 37, 0, 0)
		lead(27.6, 31, 0, 0)
		lead(28.7, 39, 5, 8)
		lead(31, 45, 18, 65)
		local edge = center + axis * 45 + UP * 18 + cross * 65
		local approach = a.lip + a.front * 58 + cross * 24 + UP * 17
		local entry = last - 3.22
		node(31 + (entry - 31) * 0.46, edge * 0.54 + approach * 0.46 + cross * 16 + UP * 11)
		node(entry, approach)
	end
	node(last, a.lip, -a.front * 11.2)
	for i, k in knots do
		if not k[3] then
			local prev, nxt = knots[i - 1], knots[i + 1]
			k[3] = (nxt[2] - prev[2]) * (0.83 / (nxt[1] - prev[1]))
		end
	end
	return {
		knots = knots,
		first = first,
		last = last,
		open = start[role],
		close = stop[role],
		role = role,
		other = opponent,
	}
end
for i, a in cast do
	a.scores = { path(a, 1, cast[i % 3 + 1]), path(a, 2, cast[(i + 1) % 3 + 1]), path(a, 3, nil) }
end
local function curve(a, b, k)
	if k <= b.first then
		return stem(a, clamp((k - b.open) / 7.5, 0, 1))
	end
	if k >= b.last then
		return stem(a, clamp((b.close - k) / 7.5, 0, 1))
	end
	local knots = b.knots
	for i = 2, #knots do
		local x, y = knots[i - 1], knots[i]
		if k <= y[1] then
			local dt = y[1] - x[1]
			local u = (k - x[1]) / dt
			return x[2]:Lerp(y[2], ramp(u)) + dt * (x[3] * (u * (1 - u) ^ 2) - y[3] * (u * u * (1 - u)))
		end
	end
	return a.lip
end
local function breath(a, t, mouth, power, target)
	if power < 0.055 then
		if a.Exhaling then
			for _, p in a.breath do
				p.Transparency = 1
			end
			put(a, "Exhaling", false)
		end
		return
	end
	if not a.Exhaling then
		count(a, "Exhalations")
	end
	put(a, "Exhaling", true)
	local from = Vector3.zero
	local aim = target and mouth:PointToObjectSpace(target)
	for i, p in a.breath do
		local u = i / #a.breath
		local wobble = sin(3.62 * t - 7.8 * u)
		local width = (1.35 + 2.86 * sin(u * pi)) * (1 - 0.55 * u)
		-- One wave moves from the throat to the pressure front, not simultaneous resizing.
		local crest = sin(9.2 * t - 10.5 * u)
		width *= 1 + 0.12 * crest * sin(pi * u)
		local to = aim and aim * u + V(wobble * 0.84, 0.55 * cos(4 * t - 6 * u), 0) * sin(pi * u)
			or V(wobble * u * 1.65, 6 * u * u + 0.77 * u * cos(4 * t - 6 * u), -21 * u)
		local jag = aim and sin(pi * u) or 1
		if a.Element == "Storm" then
			local sign = i % 2 == 1 and 1 or -1
			to += V(sign * (0.65 + wobble * 0.67), sign * 0.98, 0) * jag
			width = (0.92 - 0.4 * u) * (1 + 0.11 * crest)
		elseif a.Element == "Ice" then
			to += V(0.4 * cos(3 * t + i), i % 2 * 0.78, 0) * jag
			width *= i % 2 == 1 and 0.55 or 0.9
		end
		to *= power
		width = math.max(0.07, width * power)
		p.Size = V(width, width * 0.85, (to - from).Magnitude + 0.14)
		p.Transparency = clamp(0.10 + (aim and 0.22 or 0.56) * u ^ 3 + (1 - power) * 0.64, 0, 1)
		place(p, mouth * CFrame.lookAt((from + to) * 0.5, to) * A(0, 0, t * 0.84 + u * 3))
		from = to
	end
end
-- Offscreen poses only: no suppression of the choreography, combat,
-- roost transitions or exhalations used by the nursery controllers.
local view, tx, ty, sx, sy, validView
local function lens(camera)
	view = camera.CFrame
	local size = camera.ViewportSize
	validView = size.Y >= 2 and size.X >= 2
	if not validView then
		return
	end
	ty = math.tan(math.rad(camera.FieldOfView) * 0.5)
	tx = ty * size.X / size.Y
	sx = math.sqrt(1 + tx * tx)
	sy = math.sqrt(1 + ty * ty)
end
local function outside(p)
	if not validView then
		return false
	end
	local q = view:PointToObjectSpace(p)
	-- More than twice the wing and tail reach plus a lead band for a camera pan.
	local r = 70 + 0.09 * math.max(0, -q.Z)
	return q.Z > r or abs(q.X) + tx * q.Z > r * sx or abs(q.Y) + ty * q.Z > r * sy
end
-- A local Studio-only readout on demand. No instance writes during normal play.
local tracing, checks, omitted, avoided, early = false, 0, 0, 0, 0
if Run:IsStudio() then
	for _, a in cast do
		a.nParts = 0
		for _, joints in a.groups do
			a.nParts += #joints
		end
	end
	script:GetAttributeChangedSignal("BudgetProbe11"):Connect(function()
		tracing = script:GetAttribute("BudgetProbe11") == true
		if tracing then
			checks, omitted, avoided, early = 0, 0, 0, 0
		else
			script:SetAttribute("DrawChecks11", checks)
			script:SetAttribute("SkippedDraws11", omitted)
			script:SetAttribute("SkippedPartWrites11", avoided)
			script:SetAttribute("CameraWakes11", early)
		end
	end)
end
local function animate(a, t, k, scene, cam, direction, preview)
	local r = (a.index - 1 - scene) % 3 + 1
	local b = a.scores[r]
	local rival = b.other
	local open, close = b.open, b.close
	local fly = k >= open and k < close
	local edge = math.min(k - open, close - k)
	local lead = k < open and k + period - stop[previousRole(r)] or k - close
	local remain = k < open and open - k or period + start[nextRole(r)] - k
	local rest = lead + remain
	local asleep = not fly and ramp((lead - 0.88) / 1.9) * ramp((remain - 1.1) / 2) or 0
	local p = curve(a, b, k)
	local dist = (p - cam).Magnitude
	local sceneActive = (r < 3 and k >= 18 and k < 31) or (r == 3 and k > 32 and k < 40)
	a.nextFrame = t
		+ (
			dist < 145 and 0
			or dist < 270 and 0.022
			or (sceneActive or dist < 400) and 0.030
			or dist < 535 and 0.047
			or 0.065
		)
	-- Below the horizon or behind the player, sample the distant pose sparsely.
	-- Never clock-skip a visible close encounter or a phase inspection.
	if not preview and dist > 145 then
		if not fly and dist > 260 then
			a.nextFrame = t + 0.23
		elseif (p - cam):Dot(direction) < -60 then
			a.nextFrame = t + 0.135
		elseif dist > 700 then
			a.nextFrame = t + 0.090
		end
	end
	local heading = a.front
	local tilt = 0
	if fly then
		-- Symmetric look-ahead stops the short reversal at a tight turn from
		-- spinning the dragon. The velocity filter is frame-rate independent.
		local tangent = curve(a, b, k + 1.35) - curve(a, b, k - 1.35)
		heading = unit(tangent, k < b.first and a.front or -a.front)
		tilt = math.atan2(tangent.Y, math.max(0.01, (tangent * flat).Magnitude))
		if k > b.last - 2.8 then
			-- A turn over open air before the folded, backwards descent. Never turn in the doorway.
			local ahead = unit(curve(a, b, b.last - 1.45) - curve(a, b, b.last - 4.15), -a.front)
			heading = arc(ahead, a.front, ramp((k - b.last + 2.8) / 2.77))
		elseif rival and k > 15 and k < 31.5 then
			if k > 28.25 then
				-- Interpolate between two FIXED headings during the peel. A moving
				-- opponent crossing behind the kite must not flip the shortest arc.
				local before = unit(curve(rival, rival.scores[3 - r], 28.25) - curve(a, b, 28.25), a.front)
				local after = unit(curve(a, b, 32.85) - curve(a, b, 30.15), a.front)
				heading = arc(before, after, ramp((k - 28.25) / 3.25))
			else
				local face = unit(curve(rival, rival.scores[3 - r], k) - p, heading)
				heading = arc(heading, face, ramp((k - 15) / 3.5))
			end
		end
	end
	-- Catch the body with an overlapping head dip as the toes settle.
	local settle = pulse(k, close - 0.10, 0.66) - 0.32 * pulse(k, close + 0.57, 0.57)
	local rise = ramp(edge / 4.1)
	local fan = ramp((edge - 4.85) / 2.28)
	local lock = rival and window(k, 16, 19, 28.5, 32.5) or 0
	local recoil = r == 1 and pulse(k, 24.1, 0.76) or r == 2 and pulse(k, 22.32, 0.85) or 0
	local breakaway = rival and pulse(k, 29.75, 1.86) or 0
	local hunt = r == 3 and window(k, 31, 34.8, 36.3, 40) or 0
	local snap = r == 3 and pulse(k, 35.98, 1.43) or 0
	local clash = rival and window(k, 25.2, 25.96, 27.7, 28.19) or 0
	local call = r == 1 and window(k, 20.76, 21.63, 22.1, 22.54) or r == 2 and window(k, 22.7, 23.44, 23.9, 24.4) or 0
	local power, target = 0, nil
	if clash > 0 then
		power, target = clash, center + UP * 2
	elseif call > 0 then
		local other = curve(rival, rival.scores[3 - r], k)
		power, target = call, other + UP * 2 + unit(p - other, a.front) * 15.25
	elseif fly then
		power = math.max(pulse(k, open + 10.1, 1.52), pulse(k, close - 10.05, 1.84))
	end
	local state = not fly and (asleep > 0.63 and "Sleeping" or "Perched")
		or k < b.first and "TakingOff"
		or k > b.last and "Landing"
		or snap > 0.38 and "Snap"
		or hunt > 0.1 and "Hunting"
		or clash > 0.12 and "Clashing"
		or call > 0.12 and (r == 1 and "Challenge" or "Counter")
		or recoil > 0.16 and "Recoil"
		or breakaway > 0.1 and "Disengage"
		or lock > 0.25 and "Circling"
		or "Flying"
	local beat = t * (a.Element == "Fire" and 2.39 or a.Element == "Ice" and 2.83 or 3.15) + a.Seed * 0.47
	local glide = window(sin(0.57 * t + a.Seed), 0.23, 0.85, 1.01, 1.1)
		* ramp((edge - 6.5) / 2.5)
		* (1 - lock)
		* (1 - hunt)
	if state == "Flying" and glide > 0.68 then
		state = "Gliding"
	end
	if a.flying ~= fly then
		if fly then
			count(a, "Departures")
		elseif a.flying then
			count(a, "Landings")
		end
		a.flying = fly
	end
	if a.State ~= state then
		local counter = ({
			Sleeping = "Sleeps",
			Snap = "Hunts",
			Clashing = "Clashes",
			Counter = "Counters",
			Disengage = "Disengages",
		})[state]
		if counter then
			count(a, counter)
		end
		put(a, "State", state)
		put(a, "LastTransition", t)
	end
	put(a, "Cycle", scene % 3 + 1)
	put(a, "CircuitSeconds", close - open)
	put(a, "RoostSeconds", fly and period + start[nextRole(r)] - close or rest)
	put(a, "Rival", lock > 0.01 and rival.actor.Name or "")
	put(a, "Hunting", hunt > 0.1)
	-- Touchdown, takeoff, attack/hunt cues and Studio inspections stay at their normal rate.
	-- Both last displayed and true positions must clear the padded frustum; the
	-- max hold caps drift in shadow/reflection views even if the camera never turns.
	if tracing then
		checks += 1
	end
	if
		not preview
		and edge > 1.65
		and dist > 155
		and not sceneActive
		and not a.Exhaling
		and power <= 0
		and a.drawn
		and t >= a.drawTime
		and t - a.drawTime < 0.22
		and outside(p)
		and outside(a.drawn)
	then
		a.pending = p
		if tracing then
			omitted += 1
			avoided += a.nParts
		end
		return
	end
	a.drawn, a.drawTime, a.pending = p, t, nil
	local breathe = (1 - asleep) * sin(t * 1.42 + a.Seed) + asleep * sin(t * 0.91 + a.Seed)
	local strength = (1 - glide) * (1 - 0.88 * hunt)
	local flap = strength * (sin(beat) + 0.12 * sin(beat * 2 - 0.36))
	local rollSign = a.Element == "Ice" and 1 or -1
	local bank = fan
		* (
			(0.21 * sin(0.59 * t + a.Seed) + 0.126 * rollSign) * (1 - lock) * (1 - hunt)
			+ breakaway * 0.66
			+ recoil * 0.21
		)
	local pitch = fan
		* (
			clamp(tilt * 0.46, -0.36, 0.38) * (1 - lock) * (1 - snap)
			+ 0.054 * flap
			+ 0.072 * lock
			+ 0.30 * recoil
			- 0.51 * snap
		)
	local base = CFrame.lookAt(p, p + heading)
		* F(0, (0.63 * flap + 0.23 * breathe) * fan * (1 - snap), 0)
		* A(pitch, 0, bank)
	local neck = base
		* F(0, 0, -3.75)
		* A(
			-0.66 * asleep - 0.18 * snap + 0.074 * recoil - 0.070 * settle,
			(0.11 * sin(t * 0.79 + a.Seed) * (1 - rise) + 0.22 * asleep),
			0
		)
		* F(0, 0, 3.75)
	local head = neck
		* F(0, 3.03 + 0.15 * breathe * (1 - 0.62 * asleep), -8.38)
		* A(
			0.055
				+ 0.23 * asleep
				+ 0.055 * sin(t * 1.28) * (1 - asleep)
				+ 0.39 * power * (1 - lock)
				- 0.115 * snap
				+ 0.16 * recoil
				- 0.095 * lock,
			0.17 * sin(t * 0.71 + a.Seed) * (1 - rise) * (1 - asleep),
			-0.43 * bank
		)
	local mouth = head * F(0, -1.17, -7.35)
	pose(a, "Chest", base)
	pose(a, "Throat", neck)
	pose(a, "Skull", head)
	pose(a, "Jaw", head * F(0, -1.26, -2.45) * A(-0.39 * power - 0.53 * snap - 0.021 * (1 + breathe), 0, 0))
	local shut = math.max(asleep, pulse((t + a.index * 0.73) % 6.45, 2.8, 0.16))
	pose(a, "Lids", head * F(0, -0.52 * shut, 0))
	if shut > 0.02 or a.blink then
		for _, pupil in a.eyes do
			pupil.Transparency = shut
		end
		a.blink = shut > 0.02
	end
	breath(a, t, mouth, power, target)
	for _, s in { -1, 1 } do
		local w = a.wings[s]
		local spread = A(0, -0.073 * s * cos(beat) - 0.18 * s * breakaway, 0)
			* A(0, 0, s * (0.062 + 0.44 * flap + 0.095 * glide + 0.37 * hunt + 0.14 * recoil))
		local wing = base * w.root * w.fold:Lerp(spread, fan)
		local lag = fan * s * (-0.28 * strength * cos(beat - 0.18) - 0.075 * glide + 0.06 * hunt)
		local curl = fan * s * (-0.22 * strength * cos(beat - 0.87) - 0.047 * glide + 0.087 * hunt)
		local wrist = wing * w.off * CFrame.fromAxisAngle(w.inner, lag) * w.back
		local tip = wrist * w.off * CFrame.fromAxisAngle(w.outer, curl) * w.back
		pose(a, w.j, wing)
		pose(a, w.wrist, wrist)
		pose(a, w.tip, tip)
		pose(
			a,
			w.name .. "Fore",
			base * F(s * 2.62, -1.22, -3.65) * A(-rise * (1 + 0.087 * sin(beat) - 0.65 * lock - 0.87 * hunt), 0, 0)
		)
		pose(
			a,
			w.name .. "Hind",
			base * F(s * 2.62, -1.22, 4.21) * A(-rise * (1.13 + 0.04 * sin(beat + 0.75) - 0.18 * lock), 0, 0)
		)
	end
	local tail = base * F(0, -0.02, 6.50)
	for i = 1, 6 do
		tail *= A(
			0.053 * sin(t * 1.56 - 0.68 * i) * (1 - 0.84 * asleep) - 0.029 * (1 - rise) - 0.067 * snap,
			(0.077 + 0.069 * fan) * sin(t * 1.24 + a.Seed - 0.63 * i) * (1 - 0.72 * asleep)
				+ 0.099 * asleep
				+ 0.066 * breakaway,
			0
		)
		pose(a, "Caudal" .. i, tail)
		tail *= F(0, 0, 3.21)
	end
end

-- All effects are in a fixed-size pool. No new instances on a beat, pass or bite.
local fish = { fx.Fish, fx.Belly, fx.Fin, fx.Eye1, fx.Eye2 }
local spray, shards = {}, {}
for i = 1, 10 do
	spray[i], shards[i] = fx["Spray" .. i], fx["Break" .. i]
end
local fishLive, clashLive = false, false
local function spectacle(k, attacker, guard)
	if k > 34.62 and k < 37.73 then
		-- A bright trout breaches, dodges the open jaw and dives away on the far side.
		local t = clamp((k - 34.69) / 2.69, 0, 1)
		local air = sin(t * pi)
		local p = pool + V(7.2 - 16.5 * t, -1.95 + 6.48 * air, -3 + 7 * ramp(t))
		local leap = CFrame.lookAt(p, p + V(-16.5, 20.36 * cos(pi * t), 7 * 6 * t * (1 - t)))
		local alpha = 1 - window(k, 34.69, 34.93, 36.99, 37.38)
		for _, piece in fish do
			piece.Transparency = alpha
		end
		place(fish[1], leap)
		place(fish[2], leap * F(0, -0.39, 0))
		place(fish[3], leap * F(0, 0.12, 1.71) * A(0, 0.53 * sin(k * 16), 0) * F(0, 0, 0.54))
		place(fish[4], leap * F(-0.526, 0.22, -1.17))
		place(fish[5], leap * F(0.526, 0.22, -1.17))
		for i, q in spray do
			local ang = i * 2.4
			local u = clamp((k - 35.83 - i * 0.026) / 1.41, 0, 1)
			local d = u * (4 + i % 3)
			place(q, F(pool + V(d * cos(ang), 0.02 + sin(u * pi) * (2.5 + i % 4), d * sin(ang))) * A(u * 3, ang, ang))
			q.Transparency = 1 - 0.85 * sin(pi * u)
		end
		fishLive = true
	elseif fishLive then
		for _, q in fish do
			q.Transparency = 1
		end
		for _, q in spray do
			q.Transparency = 1
		end
		fishLive = false
	end
	if k > 25.82 and k < 28.86 then
		-- A single pressure bloom where the two contrasting colour streams meet.
		for i, q in shards do
			local u = clamp((k - 25.82 - i * 0.05) / 2.50, 0, 1)
			local angle = i * pi / 5 + 0.9 * u
			local aim = V(cos(angle), sin(angle), 0.76 * sin(i * 7.85)).Unit
			local p = center + UP * 2 + aim * (1 + (1 - (1 - u) ^ 2) * (10 + 2 * (i % 3))) - UP * (u * u * 5)
			place(q, CFrame.lookAt(p, p + aim) * A(0.04, 0, u * 4))
			q.Transparency = 1 - 0.93 * window(u, 0, 0.12, 0.46, 1)
			if not clashLive then
				q.Color = (i % 2 == 1 and attacker or guard).breath[1].Color
			end
		end
		clashLive = true
	elseif clashLive then
		for _, q in shards do
			q.Transparency = 1
		end
		clashLive = false
	end
end
local localWatcher = game:GetService("Players").LocalPlayer
local reducedLast = false
local function prefersStill()
	return workspace:GetAttribute("CCReducedMotion") == true or localWatcher:GetAttribute("CCReducedMotion") == true
end
local previousOverride, previousBeat, connection
local studio = Run:IsStudio()
connection = Run.Heartbeat:Connect(function()
	if not rig.Parent or not elders.Parent then
		connection:Disconnect()
		return
	end
	local camera = W.CurrentCamera
	if not camera then
		return
	end
	-- A local Studio-only camera inspection aid; no remote, datastore, publish or global clock change.
	local override = studio and rig:GetAttribute("PreviewSecond") or nil
	local quiet = prefersStill()
	if quiet and reducedLast then
		return
	end
	local force = override ~= previousOverride or quiet ~= reducedLast
	if quiet ~= reducedLast then
		rig:SetAttribute("AtRest11", quiet)
	end
	reducedLast = quiet
	previousOverride = override
	local t = typeof(override) == "number" and override
		or 15 + math.max(0, W:GetServerTimeNow() - (W:GetAttribute("CC07WorldEpoch") or origin))
	-- 67.5: all three adults are roosting, none in a duel or diving.
	if quiet then
		t = 67.5
	end
	local scene = math.floor((t + 8) / period)
	local k = t - period * scene
	if previousBeat and t < previousBeat then
		force = true
	end
	previousBeat = t
	table.clear(moved)
	table.clear(poses)
	lens(camera)
	for _, a in cast do
		-- Wake at the first padded boundary crossing, independent of the old distance schedule.
		local wake = a.pending and (not outside(a.pending) or not outside(a.drawn))
		if (force or wake or t >= a.nextFrame) and a.actor.Parent then
			if tracing and wake and t < a.nextFrame then
				early += 1
			end
			animate(a, t, k, scene, view.Position, view.LookVector, override ~= nil or quiet or force)
		end
	end
	spectacle(k, cast[scene % 3 + 1], cast[(scene + 1) % 3 + 1])
	if #moved > 0 then
		W:BulkMoveTo(moved, poses, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)
