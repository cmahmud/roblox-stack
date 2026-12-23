-- Deepways 11 | movement pass
-- Wildlight 07 • purely local environmental drakes. The same server clock drives all views.
-- The only targets are an ellipse, its tangent and a fixed set of roost coordinates.
local Run = game:GetService("RunService")
local group = workspace:WaitForChild("CC07 Wildlight"):WaitForChild("dragons"):WaitForChild("CC07Dragons")
local V, F, A = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, clamp = math.sin, math.cos, math.pi, math.clamp
local tau = 2 * pi
local function ease(n)
	n = clamp(n, 0, 1)
	return n * n * (3 - 2 * n)
end
local roster = {}
local epoch = workspace:GetAttribute("CC07WorldEpoch") or workspace:GetServerTimeNow()
local function register(actor)
	local a = actor:GetAttributes()
	a.model = actor
	a.next = 0
	a.joints = {}
	a.fx = {}
	a.scores = {}
	a.period = 0
	local clock = Random.new(a.Seed + 775)
	for i = 1, 7 do
		local flight = i == 1 and a.Duration or a.Duration + clock:NextNumber(-2.75, 4)
		local rest = clock:NextNumber(5.6, 11.8)
		table.insert(a.scores, { flight = flight, length = flight + rest, phase = clock:NextNumber(0.68, 0.82) })
		a.period += flight + rest
	end
	a.forward = a.Tangent.Unit
	for _, j in actor:GetChildren() do
		if not j:IsA("Folder") then
			continue
		end
		local rest = j:GetAttribute("Rest")
		local items = {}
		a.joints[j.Name] = items
		for _, part in j:GetChildren() do
			if not part:IsA("BasePart") then
				continue
			end
			if j.Name == "Breath" then
				a.fx[tonumber(string.match(part.Name, "%d+$"))] = part
			else
				table.insert(items, { part, rest:ToObjectSpace(part.CFrame) })
			end
		end
	end
	table.insert(roster, a)
end
for _, name in { "Ember", "Rime", "Tempest" } do
	register(group:WaitForChild(name))
end
local moving, frames = {}, {}
local function pose(a, n, cf)
	for _, item in a.joints[n] do
		moving[#moving + 1] = item[1]
		frames[#frames + 1] = cf * item[2]
	end
end
local function state(a, key, value)
	if a[key] ~= value then
		a[key] = value
		a.model:SetAttribute(key, value)
	end
end
local function sigh(a, t, mouth, strength)
	if strength < 0.04 then
		if a.Exhaling ~= false then
			for _, bit in a.fx do
				bit.Transparency = 1
			end
			state(a, "Exhaling", false)
		end
		return
	end
	if not a.Exhaling then
		state(a, "Sighs", (a.Sighs or 0) + 1)
	end
	state(a, "Exhaling", true)
	local prev = V(0, 0, 0)
	for i, p in a.fx do
		local n = i / 7
		local w = (0.23 + 0.92 * sin(n * pi)) * strength
		local bend = sin(5 * t - 4 * n)
		local point = V(0.7 * n * bend, 2.9 * n * n + 0.25 * n * sin(6 * t + 3 * n), -5.7 * n) * strength
		if a.Element == "Storm" then
			point += V((i % 2 == 0 and 0.43 or -0.43) * strength, (i % 2 == 0 and 0.24 or -0.24) * strength, 0)
			w = 0.15 + 0.12 * strength
		elseif a.Element == "Ice" then
			point += V(0.13 * cos(10 * n + t * 3), i % 2 * 0.24, 0) * strength
			w *= 0.66
		end
		local mid = CFrame.lookAt((prev + point) * 0.5, point)
		p.Size = V(math.max(w, 0.055), math.max(w * 0.76, 0.055), (point - prev).Magnitude + 0.09)
		p.Transparency = clamp(0.10 + 0.37 * n ^ 3 + (1 - strength) * 0.76, 0, 1)
		moving[#moving + 1] = p
		frames[#frames + 1] = mouth * mid * A(0, 0, t * 0.84 + i * 0.38)
		prev = point
	end
end
local function update(a, t, camera, forward)
	local k = t + a.Phase
	local score = a.scores[1]
	if k >= 0 then
		k %= a.period
		for _, segment in a.scores do
			score = segment
			if k < segment.length then
				break
			end
			k -= segment.length
		end
	end
	local f = clamp(k / score.flight, 0, 1)
	local edge = math.min(f, 1 - f)
	local flight = ease(edge * 7.5)
	local fan = ease(edge * 13.7)
	local legs = ease(edge * 10.8)
	local turn = tau * f - 0.78 * sin(tau * f)
	local h = a.Cruise + 7.4 * sin(turn * 2 + a.Seed) + 4.3 * cos(turn * 3) - 7 * sin(turn)
	local p = a.Home + a.Tangent * sin(turn) + a.Inward * (1 - cos(turn))
	local beat = t * (4.63 + 0.043 * a.Seed) + a.Seed * 0.71
	local glide = ease((sin(t * 0.86 + a.Seed) - 0.14) * 2.2) * flight
	local flap = (1 - glide) * sin(beat)
	p += V(0, (h - a.Home.Y + flap * 0.49) * flight, 0)
	local delta = (p - camera).Magnitude
	a.next = t + (delta < 150 and 1 / 35 or delta < 325 and 1 / 24 or 1 / 15) - 0.002
	if delta > 450 or (delta > 140 and (p - camera):Dot(forward) < -36) then
		a.next = t + (f == 1 and 0.29 or 0.115)
	end
	local dir = (a.Tangent * cos(turn) + a.Inward * sin(turn)).Unit
	local pitch = sin(tau * clamp(f * 2.1, 0, 1)) * 0.14 * flight + 0.065 * cos(turn * 2) * flight
	local landing = ease(edge * 29) * (1 - flight) * (f < 0.5 and 1 or -1)
	local bank = flight * (0.16 + 0.095 * sin(turn * 3)) * a.forward:Cross(a.Inward.Unit).Y
	local base = CFrame.lookAt(p, p + dir) * A(pitch + 0.29 * landing, 0, bank)
	local flying = k >= 0 and k < score.flight
	local status = not flying and "Perched"
		or (f < 0.133 and "TakingOff" or (f > 0.867 and "Landing" or (glide > 0.72 and "Gliding" or "Flying")))
	if status == "Perched" and a.State ~= "Perched" then
		state(a, "Landings", (a.Landings or 0) + 1)
	end
	state(a, "State", status)
	-- Two short wakes in the air and a single curled yawn several seconds after touchdown.
	local strength = 0
	if flying then
		local first = a.Element == "Fire" and 0.50 or 0.34
		local from = math.min(math.abs(k - score.flight * first), math.abs(k - score.flight * score.phase))
		strength = ease(1 - from / 1.38)
	else
		strength = ease(1 - math.abs((k < 0 and k + 4.6 or k - score.flight) - 2.7) / 1.32)
	end
	local settle = ease(1 - math.abs(k - score.flight - 0.12) / 0.46)
		- 0.31 * ease(1 - math.abs(k - score.flight - 0.55) / 0.37)
	local head = base
		* F(0, 1.14 + 0.085 * sin(t * 2.67 + a.Seed), -3.04)
		* A(
			0.11 + 0.51 * strength + 0.09 * sin(beat * 0.51) - 0.12 * settle,
			0.28 * sin(t * 1.5 + a.Seed) * (1 - flight),
			0
		)
	pose(a, "Body", base)
	pose(a, "Head", head)
	sigh(a, t, head * F(0, -0.35, -2.14), strength)
	for _, s in { -1, 1 } do
		local side = s == 1 and "Right" or "Left"
		local shoulder = base * F(s * 0.86, 0.52, -0.96)
		local folded = A(0, -1.28 * s, 0) * A(0, 0, (0.31 + 0.032 * sin(t * 2.3)) * s) * A(-1.7, 0, 0)
		local spread = A(0, -0.075 * s * cos(beat), s * (0.08 + 0.52 * flap + 0.09 * glide))
		pose(a, side .. "Wing", shoulder * folded:Lerp(spread, fan))
		pose(a, side .. "Fore", base * F(s * 0.84, -0.5, -1.14) * A(-legs * (0.98 + 0.056 * sin(beat)), 0, 0))
		pose(a, side .. "Hind", base * F(s * 0.84, -0.5, 1.47) * A(-legs * (1.15 + 0.061 * sin(beat - 0.8)), 0, 0))
	end
	local tail = base * F(0, -0.06, 2.1)
	for i = 1, 4 do
		local wave = 0.17 * sin(t * 2.12 + a.Seed - 0.77 * i)
		tail *= A(0.086 * sin(t * 2.35 - 0.75 * i) - 0.045 * (1 - flight), wave, 0)
		pose(a, "Tail" .. i, tail)
		tail *= F(0, 0, 1.41)
	end
end
local localWatcher = game:GetService("Players").LocalPlayer
local reducedLast = false
local function prefersStill()
	return workspace:GetAttribute("CCReducedMotion") == true or localWatcher:GetAttribute("CCReducedMotion") == true
end
local connection
connection = Run.Heartbeat:Connect(function()
	if not group.Parent then
		connection:Disconnect()
		return
	end
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local quiet = prefersStill()
	if quiet and reducedLast then
		return
	end
	local changed = quiet ~= reducedLast
	if changed then
		group:SetAttribute("AtRest11", quiet)
	end
	reducedLast = quiet
	local t = math.max(0, workspace:GetServerTimeNow() - (workspace:GetAttribute("CC07WorldEpoch") or epoch))
	table.clear(moving)
	table.clear(frames)
	for _, a in roster do
		if (changed or t >= a.next) and a.model.Parent then
			update(a, quiet and (-a.Phase - 0.05) or t, camera.CFrame.Position, camera.CFrame.LookVector)
		end
	end
	if #moving > 0 then
		workspace:BulkMoveTo(moving, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)
