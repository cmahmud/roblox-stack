-- All moving mechanisms are server-owned; no arbitrary client channel or avatar relocation.
local W = workspace
local R = game:GetService("RunService")
local Players = game:GetService("Players")
local tween = game:GetService("TweenService")
local C, V = CFrame.new, Vector3.new
local cluster = W:WaitForChild("CC10 Deepways"):WaitForChild("cistern")
local root = cluster:WaitForChild("Ochre Cistern")
local assembly = root["Carved mechanisms"]
local gate = root["Bronze flood gate"]
local bridge = root["Sluice drawbridge"]
local lever = bridge["Sluice lever"]
local near = bridge["Near abutment"]
local hinge = bridge:GetAttribute("Hinge")
local targets = { 1, 2, 1 }
local cool = {}
local function authorized(p, part, dist)
	local c = p.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	return h and h.Health > 0 and r and (r.Position - part.Position).Magnitude <= dist and not h.Sit
end
local n = 0
local switches = {}
local function maybeReveal()
	if root:GetAttribute("Open") then
		return
	end
	for i, v in ipairs(targets) do
		if assembly["Dial " .. i]:GetAttribute("Value") ~= v then
			return
		end
	end
	root:SetAttribute("Open", true)
	for _, p in gate:GetChildren() do
		local c = p:GetAttribute("Home")
		if c then
			p.CanCollide = false
			p.CanQuery = false
			tween
				:Create(
					p,
					TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ CFrame = c + Vector3.xAxis * (-p:GetAttribute("Slide")) }
				)
				:Play()
		end
	end
end
for _, m in assembly:GetChildren() do
	local disc = m.Turntable
	local function touch(player)
		if root:GetAttribute("Open") or not authorized(player, disc, 8) then
			return
		end
		local now = os.clock()
		if now - (cool[player] or -10) < 0.22 then
			return
		end
		cool[player] = now
		local step = (m:GetAttribute("Value") + 1) % 3
		m:SetAttribute("Value", step)
		n += 1
		root:SetAttribute("Turns", n)
		local yaw = disc:GetAttribute("Home") * CFrame.Angles(0, step * math.pi * 2 / 3, 0)
		for _, q in m:GetChildren() do
			if q:IsA("BasePart") and q:GetAttribute("Home") then
				local nextCF = yaw * disc:GetAttribute("Home"):ToObjectSpace(q:GetAttribute("Home"))
				tween
					:Create(
						q,
						TweenInfo.new(0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						{ CFrame = nextCF }
					)
					:Play()
			end
		end
		maybeReveal()
	end
	disc.Turn.Triggered:Connect(touch)
	switches[#switches + 1] = { stone = m["Pressure tread"], activate = touch }
end
Players.PlayerRemoving:Connect(function(p)
	cool[p] = nil
end)
local parked = 0
local nextAt = 0
local tweening = false
local function clearDeck()
	for _, p in Players:GetPlayers() do
		local c = p.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		local rp = c and c:FindFirstChild("HumanoidRootPart")
		if h and h.Health > 0 and rp then
			local x = hinge:PointToObjectSpace(rp.Position)
			if math.abs(x.X) < 3.7 and x.Z > -0.55 and x.Z < 17.93 and x.Y > 0 and x.Y < 18.5 then
				return false
			end
		end
	end
	return true
end
local leaves = {}
for _, p in bridge:GetChildren() do
	if p:IsA("BasePart") and p:GetAttribute("Rest") then
		leaves[#leaves + 1] = p
	end
end
local function pose(angle)
	for _, p in leaves do
		p.CFrame = hinge * CFrame.Angles(-angle, 0, 0) * p:GetAttribute("Rest")
	end
	bridge:SetAttribute("Angle", angle)
end
local function workBridge(player)
	if not authorized(player, lever, 8) or tweening or os.clock() < nextAt then
		return
	end
	if not clearDeck() then
		bridge:SetAttribute("ClearanceHold", true)
		return
	end
	nextAt = os.clock() + 2.8
	bridge:SetAttribute("ClearanceHold", false)
	tweening = true
	local start, goal = parked, parked == 0 and math.rad(68) or 0
	local lastSafe = start
	local clock = os.clock()
	while os.clock() - clock < 2.2 do
		if not clearDeck() then
			bridge:SetAttribute("ClearanceHold", true)
			bridge:SetAttribute("Halted", true)
			parked = lastSafe
			tweening = false
			return
		end
		local u = math.clamp((os.clock() - clock) / 2.2, 0, 1)
		local s = u * u * (3 - 2 * u)
		lastSafe = start + (goal - start) * s
		pose(lastSafe)
		R.Heartbeat:Wait()
	end
	parked = goal
	pose(goal)
	bridge:SetAttribute("Raised", goal > 0)
	for _, p in bridge:GetChildren() do
		if p.Name == "Signal glass" then
			p.Color = goal > 0 and Color3.fromHex("D68C66") or Color3.fromHex("6CC9AD")
		end
	end
	bridge:SetAttribute("Halted", false)
	tweening = false
end
lever.Throw.Triggered:Connect(workBridge)
switches[#switches + 1] = { stone = bridge["Catch tread"], activate = workBridge }
local prev = {}
Players.PlayerRemoving:Connect(function(p)
	prev[p] = nil
end)
task.spawn(function()
	while root.Parent do
		for _, p in Players:GetPlayers() do
			local c = p.Character
			local rp = c and c:FindFirstChild("HumanoidRootPart")
			local latest
			if rp then
				for _, sw in switches do
					local v = sw.stone.CFrame:PointToObjectSpace(rp.Position)
					if
						math.abs(v.X) < sw.stone.Size.X * 0.5
						and math.abs(v.Z) < sw.stone.Size.Z * 0.5
						and v.Y > 0.75
						and v.Y < 4.7
					then
						latest = sw
						break
					end
				end
			end
			if prev[p] ~= latest then
				prev[p] = latest
				if latest then
					task.spawn(latest.activate, p)
				end
			end
		end
		task.wait(0.075)
	end
end)
pose(0)
bridge:SetAttribute("Raised", false)
