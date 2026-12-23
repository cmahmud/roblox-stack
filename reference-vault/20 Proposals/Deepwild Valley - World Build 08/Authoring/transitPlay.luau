-- Play Client only. Position once at the start; use normal humanoid movement and seat contact thereafter.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsRunning())
local zone = workspace["CC08 Deepwild"].transit
local line = zone[LINE or "Cable"]
local car = line.Vehicle
local deck = car.Deck
local start = START or "A"
local seat = WANTSEAT == true
local origin = line:GetAttribute(start == "A" and "From" or "To")
local destination = line:GetAttribute(start == "A" and "To" or "From")
local dest = start == "A" and "B" or "A"
local V, F = Vector3.new, CFrame.new
local player = game:GetService("Players").LocalPlayer
local char = player.Character
local root = char.HumanoidRootPart
local h = char.Humanoid
local report = {
	route = line.Name,
	from = start,
	seat = seat,
	positioned = 1,
	stages = {},
	sampleCount = 0,
	maxXZ = 0,
	minY = 999,
	maxY = -999,
	seatedSamples = 0,
	airSamples = 0,
}
local function snap()
	local r = deck.CFrame:PointToObjectSpace(root.Position)
	local p = deck.Position
	return {
		at = { p.X, p.Y, p.Z },
		phase = line:GetAttribute("Phase"),
		seat = h.SeatPart and h.SeatPart.Name or "-",
		y = r.Y,
		x = r.X,
		z = r.Z,
		state = h:GetState().Name,
		ground = h.FloorMaterial.Name,
	}
end
local function flush()
	workspace:SetAttribute("CC08RideReport", game:GetService("HttpService"):JSONEncode(report))
end
if h.SeatPart then
	return { blocked = "Seated; dismount before testing" }
end
local function run()
	char:PivotTo(origin * F(0, 3.2, 9.65))
	task.wait(0.28)
	local timeout = os.clock() + 55
	while line:GetAttribute("Phase") ~= start and os.clock() < timeout do
		task.wait(0.10)
	end
	if line:GetAttribute("Phase") ~= start then
		report.error = "Boarding timeout"
		flush()
		return
	end
	h:MoveTo(origin * V(0, 0, 0.15))
	task.wait(0.84)
	if seat then
		h:MoveTo(car.SeatR.Position)
		task.wait(0.78)
	end
	table.insert(report.stages, snap())
	flush()
	while line:GetAttribute("Phase") == start and os.clock() < timeout do
		task.wait(0.10)
	end
	report.boarded = snap()
	timeout = os.clock() + line:GetAttribute("Travel") + 5
	while line:GetAttribute("Phase") ~= dest and os.clock() < timeout do
		task.wait(0.16)
		local s = snap()
		report.sampleCount += 1
		report.minY = math.min(report.minY, s.y)
		report.maxY = math.max(report.maxY, s.y)
		report.maxXZ = math.max(report.maxXZ, math.abs(s.x), math.abs(s.z))
		if s.seat ~= "-" then
			report.seatedSamples += 1
		end
		if s.ground == "Air" then
			report.airSamples += 1
		end
		if report.sampleCount % 12 == 0 then
			table.insert(report.stages, s)
			flush()
		end
	end
	report.arrival = snap()
	report.modeVerified = report.sampleCount > 0
		and (seat and report.seatedSamples == report.sampleCount or not seat and report.seatedSamples == 0)
	report.arrived = report.sampleCount > 0
		and line:GetAttribute("Phase") == dest
		and report.maxXZ < 5.75
		and report.minY > 0
	if report.arrived then
		if h.SeatPart then
			h.Jump = true
			task.wait(0.18)
		end
		h:MoveTo(destination * V(0, 0, 0.2))
		task.wait(0.53)
		h:MoveTo(destination * V(0, 0, 9.65))
		task.wait(0.92)
		report.exit = snap()
		report.disembarked = (root.Position - destination * V(0, 3, 9.65)).Magnitude < 2.75
			and h.FloorMaterial ~= Enum.Material.Air
	end
	report.finished = true
	flush()
end
flush()
task.spawn(function()
	local ok, e = pcall(run)
	if not ok then
		report.error = tostring(e)
		flush()
	end
end)
return { started = line.Name, at = snap() }
