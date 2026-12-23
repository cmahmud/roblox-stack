-- Physical, server-owned carriers. Only real seats make SeatWelds.
-- A standing player is free to walk, jump and disembark; never weld, teleport
-- or set a character state to transport it. No client messages move the ride.
local run = game:GetService("RunService")
local collection = game:GetService("CollectionService")
local V, F, H = Vector3.new, CFrame.new, Color3.fromHex
local active, known = {}, {}
local players = game:GetService("Players")
local function crossing(d)
	for _, player in ipairs(players:GetPlayers()) do
		local model = player.Character
		local root = model and model:FindFirstChild("HumanoidRootPart")
		local h = model and model:FindFirstChildOfClass("Humanoid")
		if root and h and h.Health > 0 and not h.SeatPart then
			local q = d.deck.CFrame:PointToObjectSpace(root.Position)
			if math.abs(q.X) < 4.55 and q.Y > 0 and q.Y < 7.7 and q.Z > 3.0 and q.Z < 7.25 then
				return true
			end
		end
	end
	return false
end
local function fixedOwner(base)
	if base.Parent and not base.Anchored and base:CanSetNetworkOwnership() then
		base:SetNetworkOwner(nil)
	end
end
local function train(m)
	if known[m] or not m:IsDescendantOf(workspace) then
		return
	end
	local car = m:FindFirstChild("Vehicle")
	if not car or not car.PrimaryPart then
		return
	end
	local deck = car.PrimaryPart
	local origin = m:GetAttribute("From")
	local destination = m:GetAttribute("To")
	local seatList, leaves = {}, {}

	for _, p in ipairs(car:GetChildren()) do
		if p:IsA("BasePart") and p ~= deck then
			p.Massless = true
			local k = Instance.new("WeldConstraint")
			k.Name = "Join"
			k.Part0 = deck
			k.Part1 = p
			k.Parent = p
			if p:IsA("Seat") then
				table.insert(seatList, p)
				p:GetPropertyChangedSignal("Occupant"):Connect(function()
					task.defer(fixedOwner, deck)
				end)
			elseif p.Name == "Sash" or p.Name == "SashWindow" then
				table.insert(leaves, p)
			end
			p.Anchored = false
		end
	end
	local pin = Instance.new("Attachment")
	pin.Name = "Track"
	pin.Parent = deck
	local servo = Instance.new("AlignPosition")
	servo.Mode = Enum.PositionAlignmentMode.OneAttachment
	servo.Attachment0 = pin
	servo.ApplyAtCenterOfMass = true
	servo.Position = deck.Position
	servo.RigidityEnabled = true
	servo.Parent = deck
	local orientation = Instance.new("AlignOrientation")
	orientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
	orientation.Attachment0 = pin
	orientation.CFrame = deck.CFrame.Rotation
	orientation.RigidityEnabled = true
	orientation.Parent = deck
	deck.Anchored = false
	fixedOwner(deck)
	local data = {
		model = m,
		line = m.Name,
		deck = deck,
		leaves = leaves,
		seats = seatList,
		at = origin.Position - V(0, 0.46, 0),
		to = destination.Position - V(0, 0.46, 0),
		servo = servo,
		dwell = m:GetAttribute("Dwell"),
		travel = m:GetAttribute("Travel"),
		elapsed = 0,
		trips = 0,
		station = "A",
		gates = {},
		lastPhase = "",
		rope = m:FindFirstChild("Haul"),
	}
	for _, label in ipairs({ "A", "B" }) do
		local station = m:FindFirstChild(label)
		local lamps = {}
		for _, p in ipairs(station:GetChildren()) do
			if p.Name == "Signal" then
				table.insert(lamps, p)
			end
		end
		data.gates[label] = { rail = station:FindFirstChild("Rail gate"), lamps = lamps }
	end
	known[m] = data
	table.insert(active, data)
	m:SetAttribute("Trips", 0)
	m:SetAttribute("Ready", true)
end
local board, finalCall, closed = H("7DFFE0"), H("FFC55F"), H("D44C30")
local function state(d, label, final)
	-- Amber is advance warning while the doorway is physically passable.
	-- A held doorway stays amber; only solid gates carry the red signal.
	if d.lastPhase == label then
		if d.final ~= final then
			d.final = final
			for _, p in ipairs(d.gates[label].lamps) do
				p.Color = final and finalCall or board
			end
		end
		return
	end
	d.lastPhase = label
	d.final = final
	local open = label == "A" or label == "B"
	d.model:SetAttribute("Phase", label)
	for _, p in ipairs(d.leaves) do
		p.Transparency = open and 1 or (p.Name == "Sash" and 0 or 0.63)
		p.CanCollide = not open
		p.CanQuery = not open
	end
	for side, gate in pairs(d.gates) do
		local ready = side == label
		local rail = gate.rail
		rail.Transparency = ready and 1 or 0
		rail.CanCollide = not ready
		rail.CanQuery = not ready
		for _, p in ipairs(gate.lamps) do
			p.Color = ready and (final and finalCall or board) or closed
		end
	end
end
local function tickLine(d, dt)
	local m = d.model
	if not m:IsDescendantOf(workspace) then
		return
	end
	d.elapsed += math.min(dt, 0.075)
	-- Reopen dispatch margin rather than popping two rails into a late boarder.
	if d.elapsed >= d.dwell - 1.05 and d.elapsed < d.dwell and d.lastPhase == d.station then
		if crossing(d) then
			d.elapsed = d.dwell - 1.86
			m:SetAttribute("EntryHold", true)
		elseif m:GetAttribute("EntryHold") then
			m:SetAttribute("EntryHold", nil)
		end
	end
	local t = d.elapsed
	local forward = d.station == "A"
	local u = math.clamp((t - d.dwell) / d.travel, 0, 1)
	local progress = 0.5 - 0.5 * math.cos(math.pi * u)
	if not forward then
		progress = 1 - progress
	end
	local goal = d.at:Lerp(d.to, progress)
	local heave = d.line == "Boat" and 0.078 * math.sin(t * 1.74) * math.sin(u * math.pi) or 0
	-- A seated passenger changes the assembly's center of mass. Learn the
	-- actual repeatable servo offset at rest rather than assuming avatar mass.
	local trim = d.trim or Vector3.zero
	if (u == 0 or u == 1) and d.deck.AssemblyLinearVelocity.Magnitude < 0.85 then
		local bias = d.servo.Position - d.deck.Position
		if bias.Magnitude < 1.25 and (d.servo.Position - goal - trim).Magnitude < 0.2 then
			trim = trim:Lerp(bias, math.min(1, dt * 15))
		end
	end
	d.trim = trim
	local target = goal + trim + V(0, heave, 0)
	if d.servo.Position ~= target then
		d.servo.Position = target
	end
	if d.rope then
		local top = 75
		local low = d.deck.Position.Y + 10.56
		local size = math.max(0.25, top - low)
		if math.abs(d.rope.Size.Y - size) > 0.001 then
			d.rope.Size = V(0.29, size, 0.29)
			d.rope.CFrame = F(245, top - size / 2, -31)
		end
	end
	if t < d.dwell - 1.05 then
		state(d, d.station, t >= d.dwell - 3.05)
	elseif t < d.dwell then
		state(d, "Last" .. d.station)
	elseif u < 1 then
		state(d, forward and "Outbound" or "Inbound")
	elseif
		d.deck.AssemblyLinearVelocity.Magnitude < 0.85
		and (
			(goal - d.deck.Position).Magnitude < 0.12
			or (t > d.dwell + d.travel + 0.55 and (goal - d.deck.Position).Magnitude < 0.4)
		)
	then
		d.elapsed = 0
		d.station = forward and "B" or "A"
		d.trips += 1
		m:SetAttribute("Trips", d.trips)
		state(d, d.station)
	else
		state(d, "Aligning")
	end
end
for _, m in ipairs(collection:GetTagged("CC08TransitLine")) do
	train(m)
end
collection:GetInstanceAddedSignal("CC08TransitLine"):Connect(train)
run.PreSimulation:Connect(function(dt)
	for _, line in ipairs(active) do
		tickLine(line, dt)
	end
end)
