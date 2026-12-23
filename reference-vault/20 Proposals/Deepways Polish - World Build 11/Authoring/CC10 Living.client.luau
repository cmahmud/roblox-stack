-- Deepways 11 | movement pass
-- Deepways 10: Rootmoth Woods and Reedglass nursery. Clients move leaves and animal details,
-- never players, collision, roots, streaming focus, lighting, native water or camera controls.
local W, RS, Pl = workspace, game:GetService("RunService"), game:GetService("Players").LocalPlayer
local V, F, A, H = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromHex
local root = W:WaitForChild("CC10 Deepways", 40)
local scene = root and root:WaitForChild("living", 30)
if not scene then
	warn("Deepways living layer missing")
	return
end
local sin, cos, clamp, tau = math.sin, math.cos, math.clamp, 2 * math.pi
local leaves, actors, nearby, fauna = {}, {}, {}, {}
local function observe(o)
	if not o:IsA("BasePart") or o.CanCollide or not o.Anchored then
		return
	end
	local hinge = o:GetAttribute("Breeze10")
	if hinge and not leaves[o] then
		leaves[o] = {
			p = o,
			rest = o.CFrame,
			base = F(hinge),
			localCF = o.CFrame - hinge,
			phase = 0.12 * hinge.X - 0.04 * hinge.Z,
			dye = o.Color,
			kind = o:GetAttribute("Leaf10"),
		}
	elseif o.Parent and o.Parent:GetAttribute("Float10") then
		local m = o.Parent
		local a = actors[m]
		if not a then
			a = {
				center = m:GetAttribute("Center10"),
				phase = m:GetAttribute("Phase10"),
				kind = m:GetAttribute("Float10"),
				number = m:GetAttribute("Index10"),
				sign = m:GetAttribute("Turn10"),
				members = {},
				fear = 0,
				turn = 0,
			}
			-- The original 0.47 rad heading interval compressed five fish into one
			-- bend; they now share the whole pool in five evenly spaced lanes.
			if a.kind == "loach" then
				a.phase += (a.number - 3) * (tau / 5 - 0.47)
				local theta = a.phase
				local pos = a.center + V(4.55 * cos(theta), (a.number - 3) * 0.28, 2.80 * sin(theta))
				local heading = V(-4.55 * sin(theta), 0, 2.80 * cos(theta)) * a.sign
				local savedTheta = m:GetAttribute("Phase10")
				local oldBase = F(a.center + V(4.5 * cos(savedTheta), (a.number - 3) * 0.28, 2.47 * sin(savedTheta)))
				a.newRest = CFrame.lookAt(pos, pos + heading) * oldBase:Inverse()
			end
			actors[m] = a
		end
		local rest = if a.newRest then a.newRest * o.CFrame else o.CFrame
		if a.newRest then
			o.CFrame = rest
		end
		a.members[o.Name] = { p = o, rest = rest }
	end
end
local on = scene.DescendantAdded:Connect(observe)
local off = scene.DescendantRemoving:Connect(function(o)
	if actors[o] then
		actors[o] = nil
		fauna[o] = nil
	end
	if leaves[o] then
		leaves[o] = nil
		nearby[o] = nil
	end
end)
for _, p in scene:GetDescendants() do
	observe(p)
end
local parts, poses = {}, {}
local function move(p, cf)
	if p and p.Parent then
		parts[#parts + 1] = p
		poses[#poses + 1] = cf
	end
end
local function body(a, name, cf)
	local t = a.members[name]
	if t then
		move(t.p, cf)
	end
end
local function scatter(a, now, dt, player)
	-- A diver entering the pool briefly sends its shoal into a faster, tighter turn.
	local sign = a.sign
	local alarm = player and (a.center - player).Magnitude < 11
	a.fear += ((alarm and 1 or 0) - a.fear) * (1 - math.exp(-dt * (alarm and 4.5 or 1.28)))
	a.turn = (a.turn + dt * sign * 1.12 * a.fear) % tau
	local phase = a.phase + now * 0.69 * sign + a.turn
	local y = (a.number - 3) * 0.28 + 0.30 * sin(now * 2 + a.phase * 2) + 0.16 * a.fear
	local width = 4.55 + 0.18 * sin(1.74 * now + a.phase) - a.fear * 0.71
	local depth = 2.80 + 0.14 * cos(3 * a.phase) - a.fear * 0.38
	local pos = a.center + V(width * cos(phase), y, depth * sin(phase))
	local tangent = V(-width * sin(phase), 0, depth * cos(phase)) * sign
	local base = CFrame.lookAt(pos, pos + tangent) * A(0.07 * cos(now * 2 + a.phase * 2), 0, 0.09 * sign)
	local wag = 0.42 * sin(11 * now + a.phase) + 0.23 * a.fear * sin(16 * now + a.phase)
	body(a, "Flank", base)
	body(a, "Lateral stripe", base * F(0, 0.02, 0))
	body(a, "Crest", base * F(0, 0.43, 0.19) * A(0, math.pi, 0))
	body(a, "Mask", base * F(0, 0.12, -0.49))
	body(a, "Scull", base * F(0, 0, 0.765) * A(0, wag, 0) * F(0, 0, 0.435))
end
local function hover(a, now, rain, night)
	local phase = now * 1.46 + a.phase
	local radius = 0.57 + (1 - rain) * (1.74 + night * 0.69)
	local b = a.center
		+ V(sin(phase) * radius, 0.34 * sin(now * 3.79 + a.phase * 2) + 0.28 * night, cos(phase) * radius * 0.66)
	local pose = CFrame.lookAt(b, b + V(cos(phase), 0, -sin(phase) * 0.66)) * A(0.17 * cos(phase * 2), 0, -0.22)
	local flutter = 0.36 + 0.43 * rain + (0.79 - 0.55 * rain) * sin(now * 16 + 3 * a.phase)
	body(a, "Thorax", pose)
	body(a, "Left", pose * A(0, 0, -flutter) * F(-0.62, 0, 0))
	body(a, "Right", pose * A(0, 0, flutter) * F(0.62, 0, 0))
end
local function seasonal(a, season)
	local c = a.dye
	if a.kind == "water" then
		return c
	end
	if season == "Winter" then
		return c:Lerp(H("BAD3D9"), a.kind == "ice" and 0.35 or 0.46)
	end
	if season == "Autumn" then
		return c:Lerp(H("DB6D26"), a.kind == "ice" and 0.15 or 0.48)
	end
	if season == "Spring" and a.kind ~= "ice" then
		return c:Lerp(H("89B939"), 0.22)
	end
	return c
end
local elapsed, nextRefresh, clock, wind, rain, dusk = 0, 0, 0, 0, 0, 0
local boot = W:GetServerTimeNow()
local reduced = false
local beat
beat = RS.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 1 / 30 - 0.001 then
		return
	end
	local delta = math.min(elapsed, 0.2)
	elapsed = 0
	clock += delta
	local cam = W.CurrentCamera
	if not cam then
		return
	end
	local localTime = W:GetServerTimeNow()
	local t = math.max(localTime - (W:GetAttribute("CC07WorldEpoch") or boot), 0)
	local paused = Pl:GetAttribute("CCReducedMotion") == true or W:GetAttribute("CCReducedMotion") == true
	if paused ~= reduced then
		reduced = paused
		nextRefresh = 0
		if paused then
			for p, a in leaves do
				p.CFrame = a.rest
			end
			for _, a in actors do
				for _, entry in a.members do
					if entry.p.Parent then
						entry.p.CFrame = entry.rest
					end
				end
			end
		end
	end
	if clock >= nextRefresh then
		nextRefresh = clock + 0.33
		local rainFx = W:FindFirstChild("CC07 local light drizzle")
		local env = W:FindFirstChild("CC08 Local Atmosphere")
		local climate = W:FindFirstChild("CC09 Regional Climate")
		local season = env and env:GetAttribute("Season") or "Summer"
		local hour = game:GetService("Lighting").ClockTime
		dusk = clamp((math.abs(hour - 12) - 4.5) * 0.43, 0, 1)
		rain += ((rainFx and rainFx:GetAttribute("RainStrength") or 0) - rain) * 0.29
		local front = climate and math.max(climate:GetAttribute("Wind") or 0, climate:GetAttribute("Snow") or 0) or 0
		wind += (clamp(math.max(rain, front), 0, 1) - wind) * 0.37
		local eye = cam.CFrame.Position
		table.clear(nearby)
		table.clear(fauna)
		local ns, fs, ms = 0, 0, 0
		for p, a in leaves do
			if season ~= a.previous then
				a.previous = season
				a.want = seasonal(a, season)
				a.colorSteps = 14
			end
			if a.colorSteps > 0 then
				p.Color = p.Color:Lerp(a.want, 1 / a.colorSteps)
				a.colorSteps -= 1
			end
			local range = a.kind == "herb" and 93 or a.kind == "water" and 79 or 157
			if not reduced and (eye - a.rest.Position).Magnitude < range then
				nearby[p] = a
				ns += 1
			end
		end
		for m, a in actors do
			if not reduced and (eye - a.center).Magnitude < (a.kind == "moth" and 115 or 79) then
				fauna[m] = a
				if a.kind == "moth" then
					ms += 1
				else
					fs += 1
				end
			end
		end
		scene:SetAttribute("FishVisible10", fs)
		scene:SetAttribute("MothVisible10", ms)
		scene:SetAttribute("LeavesVisible10", ns)
		scene:SetAttribute("Reduced10", reduced)
		scene:SetAttribute("Squall10", wind)
		scene:SetAttribute("Season10", season)
	end
	if reduced then
		return
	end
	table.clear(parts)
	table.clear(poses)
	local hrp = Pl.Character and Pl.Character:FindFirstChild("HumanoidRootPart")
	for _, a in fauna do
		if a.kind == "moth" then
			hover(a, t, rain, dusk)
		else
			scatter(a, t, delta, hrp and hrp.Position)
		end
	end
	for p, a in nearby do
		local wave = 0.58 * sin(t * 2.12 + a.phase) + 0.31 * cos(t * 3.5 + a.phase * 0.75) + 0.11 * sin(t * 5.9)
		local amp = if a.kind == "water"
			then 0.12
			elseif a.kind == "herb" then 0.21 + 0.13 * wind
			else 0.034 + 0.062 * wind
		move(p, a.base * A(0.23 * amp * cos(t * 2 + a.phase), 0, amp * wave) * a.localCF)
	end
	if #parts > 0 then
		W:BulkMoveTo(parts, poses, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)
scene.Destroying:Connect(function()
	beat:Disconnect()
	on:Disconnect()
	off:Disconnect()
	table.clear(actors)
	table.clear(leaves)
	table.clear(nearby)
	table.clear(fauna)
end)
