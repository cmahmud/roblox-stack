-- Play-mode local proof only. Authoring file, never installed as a place script.
-- One initial spawn placement per independent route. All transfers, boarding,
-- riding, and exits thereafter use normal movement and unmodified Transit08.
assert(
	game:GetService("RunService"):IsRunning() and game.PlaceId == 0 and workspace:GetAttribute("CCWorldDeepways") == 10
)
local V, F = Vector3.new, CFrame.new
local rootFolder = workspace["CC10 Deepways"]
local line = rootFolder.rail.Undercroft
local deck = line.Vehicle.Deck
local player = game:GetService("Players").LocalPlayer
local c = assert(player.Character)
local root = c.HumanoidRootPart
local hum = c.Humanoid
local a, b = line:GetAttribute("From"), line:GetAttribute("To")
local report = { name = CHECK or "seat", walk = {}, rides = {}, finished = false, passed = false, positioned = 0 }
local function flush()
	workspace:SetAttribute("DeepwaysRailQA", game:GetService("HttpService"):JSONEncode(report))
end
local function setup(p)
	assert(not hum.SeatPart and report.positioned == 0)
	c:PivotTo(F(p + V(0, 3.14, 0)))
	report.positioned += 1
	task.wait(0.24)
end
local function approach(p)
	return (root.Position - p - V(0, 3, 0)).Magnitude
end
local function move(p, limit, tag)
	assert(c == player.Character and hum.Health > 0, "lost player before " .. tag)
	local untilDone = os.clock() + limit
	hum:MoveTo(p)
	repeat
		task.wait(0.06)
	until approach(p) < 1.17 or os.clock() > untilDone or hum.Health <= 0
	local remain = approach(p)
	table.insert(
		report.walk,
		{ to = tag, remaining = remain, pos = tostring(root.Position), floor = hum.FloorMaterial.Name }
	)
	flush()
	assert(
		remain < 2.27 and hum.Health > 0 and hum.FloorMaterial ~= Enum.Material.Air,
		"walk failed " .. tag .. " " .. tostring(root.Position)
	)
end
local function ramp(term, upper)
	local platform = term == "A" and a or b
	local toe = line[term]:GetAttribute("Toe")
	if upper then
		move(platform * V(0, 0, 11.25), 3.0, "up " .. term)
	else
		move(platform * V(0, 0, 14.07), 1.8, "off " .. term)
		move(toe + V(0, 0, 2.45), 3.0, "down " .. term)
	end
end
local function snapshot()
	local offset = deck.CFrame:PointToObjectSpace(root.Position)
	return {
		x = offset.X,
		y = offset.Y,
		z = offset.Z,
		cart = deck.Position.X,
		ground = hum.FloorMaterial.Name,
		seat = hum.SeatPart and hum.SeatPart.Name or "-",
		phase = line:GetAttribute("Phase"),
	}
end
local function ride(start, wantsSeat)
	local target = start == "A" and "B" or "A"
	local src = start == "A" and a or b
	local dst = start == "A" and b or a
	local state = {
		seat = wantsSeat,
		start = start,
		target = target,
		count = 0,
		maximum = 0,
		minimum = 100,
		air = 0,
		seated = 0,
		stage = "waiting",
		checkpoints = {},
	}
	table.insert(report.rides, state)
	ramp(start, true)
	local limit = os.clock() + 90
	while line:GetAttribute("Phase") ~= start and os.clock() < limit do
		task.wait(0.12)
	end
	assert(line:GetAttribute("Phase") == start, "wait expired")
	move(src * V(0, 0, 0.17), 2, "walk aboard " .. start)
	task.wait(0.15)
	if wantsSeat then
		hum:MoveTo(line.Vehicle.SeatR.Position)
		local sitUntil = os.clock() + 1.96
		repeat
			task.wait(0.083)
		until hum.SeatPart or os.clock() > sitUntil
		assert(hum.SeatPart == line.Vehicle.SeatR, "native seat contact absent")
	end
	state.board = snapshot()
	state.stage = "aboard"
	flush()
	while line:GetAttribute("Phase") == start and os.clock() < limit do
		task.wait(0.12)
	end
	limit = os.clock() + line:GetAttribute("Travel") + 9
	state.stage = "moving"
	while line:GetAttribute("Phase") ~= target and os.clock() < limit do
		task.wait(0.14)
		local r = snapshot()
		state.count += 1
		state.maximum = math.max(state.maximum, math.abs(r.x), math.abs(r.z))
		state.minimum = math.min(state.minimum, r.y)
		if r.ground == "Air" then
			state.air += 1
		end
		if r.seat ~= "-" then
			state.seated += 1
		end
		if state.count % 10 == 0 then
			table.insert(state.checkpoints, r)
			flush()
		end
	end
	state.arrival = snapshot()
	state.modeVerified = state.count > 20
		and (wantsSeat and state.count == state.seated or not wantsSeat and state.seated == 0)
	state.arrived = state.minimum > 0
		and state.maximum < 5.8
		and state.arrival.phase == target
		and math.abs(state.arrival.cart - dst.Position.X) < 0.5
	assert(state.arrived and state.modeVerified, "motion or seat verification failed")
	state.stage = "exit"
	if hum.SeatPart then
		hum.Jump = true
		task.wait(0.18)
	end
	move(dst * V(0, 0, 0.21), 2.7, "center aisle " .. target)
	move(dst * V(0, 0, 10.3), 2.7, "disembark " .. target)
	state.disembarked = hum.FloorMaterial ~= Enum.Material.Air and not hum.SeatPart
	state.exit = snapshot()
	ramp(target, false)
	assert(state.disembarked, "not on platform")
	state.stage = "done"
	flush()
end
local function walkSpan()
	local span = rootFolder.railSpan["Sootwatch crossing"]
	local start = span:GetAttribute("East")
	local stop = span:GetAttribute("West")
	local p = span:GetAttribute("EastTower")
	local q = span:GetAttribute("WestTower")
	setup(start)
	move(p, 4, "east ascent")
	for i = 1, 4 do
		move(p:Lerp(q, i / 4), 5, "span " .. i)
	end
	move(stop, 4, "west descent")
end
local function haul()
	setup(line.A:GetAttribute("Toe") + V(0, 0, 2.45))
	ramp("A", true)
	for i = 1, 7 do
		move(a:Lerp(b, i / 7) * V(0, 0, 11.25), 6.8, "bypass " .. i)
	end
	ramp("B", false)
end
local function run()
	if CHECK == "span" then
		walkSpan()
	elseif CHECK == "walk" then
		haul()
	else
		setup(line.A:GetAttribute("Toe") + V(0, 0, 2.45))
		ride("A", CHECK ~= "stand")
		if CHECK == "both" then
			ride("B", false)
		end
	end
	report.passed = true
end
flush()
task.spawn(function()
	local ok, reason = pcall(run)
	if not ok then
		report.error = tostring(reason)
	end
	report.finished = true
	flush()
end)
return { started = report.name, phase = line:GetAttribute("Phase"), position = tostring(root.Position) }
