-- Deepways 11 | movement pass
-- Highwild 09 | Wildwood. Keep the original models and their saved hinges.
-- Weather reacts to the local display without changing any wildlife on the server.
-- Hart: alert then brace; owl: tuck; swallow: close formation; butterfly: settle & fold.
local W = workspace
local Run = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
local root = W:WaitForChild("CC07 Wildlight", 15)
local module = root and root:WaitForChild("wildlife", 10)
local wild = module and module:WaitForChild("WildwoodFauna07", 10)
if not wild then
	warn("WildwoodFauna07 is missing")
	return
end
local V, F, A = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, clamp = math.sin, math.cos, math.clamp
local active = {}
local function ease(x)
	x = clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
local function add(m)
	local kind = m:GetAttribute("Species")
	if not kind or m.Parent ~= wild or active[m] then
		return
	end
	local a = { kind = kind, home = m:GetAttribute("Home"), phase = m:GetAttribute("Phase") }
	if kind == "Hart" or kind == "Owl" then
		a.head = m:FindFirstChild("Head")
		if not a.head then
			return
		end
		a.neck = a.head:GetAttribute("Rest")
		if kind == "Hart" then
			a.tail = m:FindFirstChild("Flag")
			if not a.tail then
				return
			end
			a.rump = a.tail:GetAttribute("Rest")
			a.graze = m:GetAttribute("Graze")
		end
	elseif kind == "Swift" or kind == "Butterfly" then
		a.left = m:FindFirstChild("Left")
		a.right = m:FindFirstChild("Right")
		a.body = {}
		if not (a.left and a.right) then
			return
		end
		for _, piece in ipairs(m:GetChildren()) do
			if piece:IsA("BasePart") then
				table.insert(a.body, { piece, a.home:ToObjectSpace(piece.CFrame) })
			end
		end
		a.path = m:GetAttribute("Wheeling")
	else
		return
	end
	active[m] = a
end
local function fly(a, pose, fold)
	for _, piece in ipairs(a.body) do
		piece[1].CFrame = pose * piece[2]
	end
	a.left:PivotTo(pose * A(0, 0, -fold))
	a.right:PivotTo(pose * A(0, 0, fold))
end
local rain, wintry, pressure = 0, 0, 0
local function pose(a, t)
	local ph = a.phase
	-- A short stagger prevents every individual reacting on the same frame.
	local alarm = ease((pressure - 0.13 - 0.07 * sin(ph)) / 0.63)
	if a.kind == "Hart" then
		local feed = ease((sin(t * 0.58 + ph) + 0.16) * 1.85) * (1 - alarm)
		local lift = (0.046 * sin(t * 1.92 + ph) + 0.073 * sin(t * 0.84 + ph)) * (1 - feed)
		local pitch = lift - feed * (a.graze + 0.034 * sin(4.35 * t + ph))
		local turn = 0.44 * sin(0.76 * t + ph) * (1 - 0.87 * feed)
		pitch += alarm * (0.11 + 0.045 * sin(1.9 * t + ph))
		turn = turn * (1 - alarm) + alarm * (-0.36 + 0.22 * sin(t * 1.27 + ph))
		a.head:PivotTo(a.neck * A(0, turn, 0) * A(pitch, 0, 0.035 * cos(1.21 * t + ph)))
		local twitch = ease((cos(t * 1.44 + ph) - 0.53) * 2.4)
		a.tail:PivotTo(a.rump * A(-0.09 * cos(t * 1.8 + ph), (0.74 - 0.44 * alarm) * twitch * sin(t * 11.4 + ph), 0))
	elseif a.kind == "Owl" then
		-- Hold the gaze, snap to a second bearing and cock the head.
		local turn = ease(0.5 + 1.84 * sin(0.74 * t)) * 2 - 1
		a.head:PivotTo(
			a.neck
				* F(0, -0.17 * alarm, 0)
				* A(
					0.071 * sin(1.62 * t) - 0.26 * alarm,
					(turn * 0.94 + 0.27 * sin(0.39 * t)) * (1 - 0.84 * alarm),
					0.19 * sin(1.07 * t)
				)
		)
	elseif a.kind == "Swift" then
		local path = a.path
		local u = t * 0.433 - path.Y
		local span = path.X * (1 - 0.29 * alarm)
		local rx, rz = 26 + span - 4 * alarm, 18 + span - 3 * alarm
		local p = V(
			-114 + rx * sin(u),
			path.Z - 2.2 * alarm + 2.7 * sin(u * 2.0 + ph * 0.18) + 0.27 * sin(t * 3.36 + ph),
			232 + rz * cos(u)
		)
		local heading = V(rx * cos(u), 5.4 * cos(u * 2 + ph * 0.18), -rz * sin(u))
		local bank = -0.28 + 0.16 * cos(2 * u)
		-- The flock beats in loose formation then glides around the meadow.
		local beat = math.max(0.65 * alarm, ease((sin(t * 1.81 + ph * 0.24) + 0.22) * 2.16))
		fly(a, CFrame.lookAt(p, p + heading) * A(0, 0, bank), 0.12 + 0.76 * beat * sin(14.6 * t + ph))
	else
		local u = t * (0.83 + 0.015 * ph) + ph
		local p = a.home.Position
			+ V(2.92 * sin(u), 0.56 * sin(2.6 * u + ph) + 0.32 * sin(3.15 * t + ph), 1.85 * sin(2 * u))
		-- Home is sampled exactly 3.35 studs over the meadow at author time.
		local settle = ease((math.max(rain, wintry) - 0.08 - 0.06 * cos(ph)) / 0.6)
		local heading = V(2.92 * cos(u), 0.43 * cos(2.6 * u + ph), 3.70 * cos(2 * u))
		local landing = a.home * F(0, -3.08, 0)
		local flight = CFrame.lookAt(p, p + heading) * A(0, 0, 0.17 * sin(u))
		local fold = (0.49 + 0.71 * sin(21.65 * t + ph)) * (1 - settle) + (1.28 + 0.05 * sin(t * 1.7 + ph)) * settle
		fly(a, flight:Lerp(landing, settle), fold)
	end
end
local added = wild.ChildAdded:Connect(function(m)
	task.defer(add, m)
end)
local removed = wild.ChildRemoved:Connect(function(m)
	active[m] = nil
end)
for _, m in ipairs(wild:GetChildren()) do
	add(m)
end
local clock, elapsed, sample = 0, 0, 0
local wetTarget, coldTarget = 0, 0
local ticks
ticks = Run.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 1 / 30 - 0.001 then
		return
	end
	local camera = W.CurrentCamera
	if not camera or W:GetAttribute("CCReducedMotion") == true or player:GetAttribute("CCReducedMotion") == true then
		elapsed = 0
		return
	end
	local delta = math.min(elapsed, 0.12)
	clock += delta
	if clock >= sample then
		sample = clock + 0.28
		local weather = W:FindFirstChild("CC07 local light drizzle")
		local season = W:FindFirstChild("CC08 Local Atmosphere")
		wetTarget = weather and weather:GetAttribute("RainStrength") or 0
		if season and season:GetAttribute("Event") == "Magical storm" then
			wetTarget = 1
		end
		coldTarget = (season and season:GetAttribute("Season") == "Winter") and 1 or 0
		wild:SetAttribute("Response09", pressure > 0.64 and "Brace" or (wintry > 0.68 and "Roost" or "Graze"))
		wild:SetAttribute("Shelter09", math.max(rain, wintry))
	end
	local mix = 1 - math.exp(-delta * 1.25)
	rain += (wetTarget - rain) * mix
	wintry += (coldTarget - wintry) * mix * 0.42
	pressure = math.max(rain, 0.32 * wintry)
	elapsed = 0
	local eye = camera.CFrame.Position
	for m, a in pairs(active) do
		if m.Parent ~= wild then
			active[m] = nil
		else
			local d = (a.home.Position - eye).Magnitude
			local radius = a.kind == "Swift" and 315 or a.kind == "Butterfly" and 116 or 205
			if
				d < radius
				and (
					d < 97
					or clock >= (a.nextPose or 0)
					or (a.home.Position - eye):Dot(camera.CFrame.LookVector) > -48
				)
			then
				a.nextPose = clock + (d > 170 and 0.092 or 0.055)
				pose(a, clock)
			end
		end
	end
end)
wild.Destroying:Connect(function()
	added:Disconnect()
	removed:Disconnect()
	ticks:Disconnect()
	table.clear(active)
end)
