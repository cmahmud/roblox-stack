-- Deepwild • elders. Read-only of the island and of the original drakes.
-- Independent authored paths, never pointed at players. Nothing collidable is moved.
local run = game:GetService("RunService")
local root = workspace:WaitForChild("CC08 Deepwild"):WaitForChild("elder"):WaitForChild("Elders")
local V, F, A = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, clamp = math.sin, math.cos, math.pi, math.clamp
local function ease(t)
	t = clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
local origin = workspace:GetAttribute("CC07WorldEpoch") or workspace:GetServerTimeNow()
local ensemble = {}
local function register(animal)
	local a = animal:GetAttributes()
	a.actor = animal
	a.p = a.Home.Position
	a.front = a.Home.LookVector
	a.lip = a.p + a.front * 84 + V(0, 34, 0)
	a.joints = {}
	a.next = 0
	a.breath = {}
	a.period = 0
	a.cycles = {}
	for _, j in animal:GetChildren() do
		if not j:IsA("Folder") then
			continue
		end
		local frame = j:GetAttribute("Rest")
		local parts = {}
		a.joints[j.Name] = parts
		for _, p in j:GetChildren() do
			if not p:IsA("BasePart") then
				continue
			end
			if j.Name == "Mist" then
				a.breath[tonumber(string.match(p.Name, "%d+$"))] = p
			else
				parts[#parts + 1] = { p, frame:ToObjectSpace(p.CFrame) }
			end
		end
	end
	local rng = Random.new(a.Seed)
	for i = 1, 8 do
		local flight = i == 1 and a.Duration or a.Duration + rng:NextNumber(-3, 6)
		local rest = rng:NextNumber(13.5, 21)
		local side = rng:NextNumber(-10, 10)
		local depth = rng:NextNumber(-6, 6)
		local bump = V(side, depth, -side * 0.6)
		local path = { a.lip, a.Flight1 - bump, a.Flight2 + bump, a.Flight3 + V(-side, depth, side * 0.2), a.lip }
		local tangent = {
			a.front * 126,
			(path[3] - path[1]) * 0.38,
			(path[4] - path[2]) * 0.48,
			(path[5] - path[3]) * 0.38,
			-a.front * 126,
		}
		a.cycles[i] = {
			flight = flight,
			period = flight + rest,
			path = path,
			tangent = tangent,
			wake = rng:NextNumber(0.63, 0.72),
		}
		a.period += flight + rest
	end
	ensemble[#ensemble + 1] = a
end
for _, n in { "Caldera", "Hoarfrost", "Cumulon" } do
	register(root:WaitForChild(n))
end
local moved, poses = {}, {}
local function pose(a, n, cf)
	for _, q in a.joints[n] do
		moved[#moved + 1] = q[1]
		poses[#poses + 1] = cf * q[2]
	end
end
local function set(a, k, v)
	if a[k] ~= v then
		a[k] = v
		a.actor:SetAttribute(k, v)
	end
end
-- Hermite loop and straight approach travel: wings stay tucked until the tail clears the entrance.
local function curve(a, c, f)
	local edge = math.min(f, 1 - f)
	if edge <= 0.14 then
		local s = edge / 0.14
		return a.p + a.front * (84 * s * s * (2 - s)) + V(0, 2.25 * ease(s / 0.48) + 31.75 * ease((s - 0.63) / 0.37), 0)
	end
	local stage = (f - 0.14) * 4 / 0.72
	local j = math.min(math.floor(stage) + 1, 4)
	local u = stage - j + 1
	return c.path[j] * (1 - ease(u))
		+ c.path[j + 1] * ease(u)
		+ c.tangent[j] * (u * (1 - u) ^ 2)
		- c.tangent[j + 1] * (u * u * (1 - u))
end
local function exhale(a, t, mouth, strength)
	if strength < 0.055 then
		if a.Exhaling then
			for _, p in a.breath do
				p.Transparency = 1
			end
			set(a, "Exhaling", false)
		end
		return
	end
	if not a.Exhaling then
		set(a, "Exhalations", a.Exhalations + 1)
	end
	set(a, "Exhaling", true)
	local from = V(0, 0, 0)
	for i, p in a.breath do
		local k = i / #a.breath
		local wobble = sin(3.62 * t - 7.8 * k)
		local width = (1.25 + 2.69 * sin(k * pi)) * (1 - 0.55 * k)
		local to = V(wobble * k * 1.65, 6 * k * k + 0.77 * k * cos(4 * t - 6 * k), -21 * k)
		if a.Element == "Storm" then
			local alt = (i % 2 == 1 and 1 or -1)
			to += V(alt * (0.58 + wobble * 0.67), alt * 0.92, 0)
			width = 0.68 - 0.3 * k
		elseif a.Element == "Ice" then
			to += V(0.37 * cos(3 * t + i), i % 2 * 0.63, 0)
			width *= i % 2 == 1 and 0.47 or 0.82
		end
		to *= strength
		width = math.max(0.07, width * strength)
		p.Size = V(width, width * 0.85, (to - from).Magnitude + 0.14)
		p.Transparency = clamp(0.14 + 0.56 * k ^ 3 + (1 - strength) * 0.64, 0, 1)
		moved[#moved + 1] = p
		poses[#poses + 1] = mouth * CFrame.lookAt((from + to) * 0.5, to) * A(0, 0, t * 0.84 + k * 3)
		from = to
	end
end
local function tickElder(a, t, cam)
	local k = t + a.Phase
	local index = 1
	if k >= 0 then
		k %= a.period
		for i, c in a.cycles do
			index = i
			if k < c.period then
				break
			end
			k -= c.period
		end
	end
	local c = a.cycles[index]
	local fly = k >= 0 and k < c.flight
	local f = clamp(k / c.flight, 0, 1)
	local edge = math.min(f, 1 - f)
	local p = curve(a, c, f)
	local dist = (p - cam).Magnitude
	a.next = t + (dist < 150 and 1 / 39 or dist < 300 and 1 / 26 or dist < 490 and 1 / 19 or 1 / 13) - 0.002
	local tangent = curve(a, c, clamp(f + 0.00075, 0, 1)) - curve(a, c, clamp(f - 0.00075, 0, 1))
	local dir = tangent * V(1, 0, 1)
	if dir.Magnitude < 0.01 then
		dir = f < 0.5 and a.front or -a.front
	else
		dir = dir.Unit
	end
	local flight = ease(edge * 11.85)
	local fan = ease((edge - 0.091) / 0.039)
	local beat = t * (2.56 + 0.001 * a.Seed) + a.Seed * 0.26
	local glide = ease(2.2 * sin(0.71 * t + a.Seed) - 0.33) * ease((edge - 0.13) * 12)
	local flap = (1 - glide) * sin(beat)
	local pitch = 0.115 * sin(f * pi * 4) * flight + flight * 0.047 * (1 - fan)
	local bank = fan * (0.22 + 0.094 * sin(f * pi * 5)) * (a.Element == "Ice" and 1 or -1)
	local d = sin(t * 1.46 + a.Seed)
	local base = CFrame.lookAt(p, p + dir)
		* A(0, pi * ease((f - 0.80) / 0.09), 0)
		* F(0, (flap * 0.66 + 0.27 * d) * fan, 0)
		* A(pitch, 0, bank)
	local state = not fly and "Perched"
		or (f < 0.14 and "TakingOff" or f > 0.86 and "Landing" or glide > 0.7 and "Gliding" or "Flying")
	if state == "Perched" and a.State ~= "Perched" then
		set(a, "Landings", a.Landings + 1)
	end
	if a.State == "Perched" and state ~= "Perched" then
		set(a, "Departures", a.Departures + 1)
	end
	if a.State ~= state then
		set(a, "State", state)
		set(a, "LastTransition", t)
	end
	set(a, "Cycle", index)
	set(a, "CircuitSeconds", c.flight)
	set(a, "RoostSeconds", c.period - c.flight)
	local puff = fly and math.min(math.abs(k - c.flight * 0.47), math.abs(k - c.flight * c.wake))
		or math.abs((k < 0 and k + 10 or k - c.flight) - 5.5)
	local energy = ease(1 - puff / 2.13)
	local head = base
		* F(0, 3.03 + 0.19 * d, -8.38)
		* A(0.08 + 0.46 * energy + 0.08 * sin(t * 1.28), 0.28 * sin(t * 0.71 + a.Seed) * (1 - flight), 0)
	pose(a, "Chest", base)
	pose(a, "Skull", head)
	pose(a, "Jaw", head * F(0, -1.26, -2.45) * A(-0.39 * energy - 0.027 * (1 + d), 0, 0))
	exhale(a, t, head * F(0, -1.17, -7.35), energy)
	for _, s in { -1, 1 } do
		local side = s == 1 and "Right" or "Left"
		local fold = A(0, -1.32 * s, 0) * A(0, 0, (0.17 + 0.013 * d) * s) * A(-1.36, 0, 0)
		local spread = A(0, -0.064 * s * cos(beat), s * (0.06 + 0.46 * flap + 0.13 * glide))
		pose(a, side .. "Wing", base * F(s * 2.44, 1.58, -3.21) * fold:Lerp(spread, fan))
		pose(a, side .. "Fore", base * F(s * 2.62, -1.22, -3.65) * A(-flight * (1 + 0.07 * sin(beat)), 0, 0))
		pose(a, side .. "Hind", base * F(s * 2.62, -1.22, 4.21) * A(-flight * (1.13 + 0.024 * sin(beat + 0.75)), 0, 0))
	end
	local tail = base * F(0, -0.02, 6.50)
	for i = 1, 6 do
		tail *= A(
			0.055 * sin(t * 1.56 - 0.68 * i) - 0.029 * (1 - flight),
			(0.084 + 0.079 * fan) * sin(t * 1.24 + a.Seed - 0.63 * i),
			0
		)
		pose(a, "Caudal" .. i, tail)
		tail *= F(0, 0, 3.21)
	end
end
local connection
connection = run.Heartbeat:Connect(function()
	if not root.Parent then
		connection:Disconnect()
		return
	end
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local t = math.max(0, workspace:GetServerTimeNow() - (workspace:GetAttribute("CC07WorldEpoch") or origin))
	table.clear(moved)
	table.clear(poses)
	for _, a in ensemble do
		if t >= a.next and a.actor.Parent then
			tickElder(a, t, cam.CFrame.Position)
		end
	end
	if #moved > 0 then
		workspace:BulkMoveTo(moved, poses, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)
