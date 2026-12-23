-- All geometry anchored. Only three actors; no physics bodies, per-part loops or navigation jobs.
local W = game:GetService("Workspace")
local herd = W:FindFirstChild("CC06Goatherd", true)
if not herd then
	for _ = 1, 30 do
		task.wait(0.15)
		herd = W:FindFirstChild("CC06Goatherd", true)
		if herd then
			break
		end
	end
end
if not herd then
	warn("No CC06Goatherd; idle")
	return
end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = { W.Terrain }
rp.RespectCanCollide = true
local V, F, R, sin, cos = Vector3.new, CFrame.new, CFrame.Angles, math.sin, math.cos
local function ground(point)
	local hit = W:Raycast(V(point.X, 32, point.Z), V(0, -54, 0), rp)
	if hit and hit.Material ~= Enum.Material.Water then
		return hit.Position.Y
	end
	return nil
end
local function smooth(t)
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
local animals = {}
local function load(name, offset, speed, walk, graze)
	local model = herd:WaitForChild(name, 5)
	if not model then
		return
	end
	local legs = {}
	for i = 1, 4 do
		local leg = model:FindFirstChild("Leg" .. i)
		legs[i] = { m = leg, base = leg:GetAttribute("Offset"), pair = (i == 1 or i == 4) and 1 or -1 }
	end
	table.insert(animals, {
		m = model,
		legs = legs,
		body = model.Torso,
		head = model.Head,
		center = model:GetAttribute("Center"),
		s = model:GetAttribute("ScaleFactor"),
		angle = model:GetAttribute("Phase"),
		stride = 0,
		clock = offset,
		t = offset,
		walk = walk,
		graze = graze,
		speed = speed,
	})
end
load("Alder", 0.95, 2.85, 5.4, 5.8)
load("Juniper", 5.8, 2.45, 4.4, 6.1)
load("Pip", 2.4, 2.71, 3.6, 4.0)
local function pose(a, dt)
	local t = (a.t + dt) % (a.walk + a.graze)
	-- The state timer wraps every lap, but the head should never snap back to zero.
	local clock = a.clock + dt
	local isMoving = t < a.walk
	local blend = smooth(math.min(t, a.walk - t) / 0.54)
	local graze = smooth(math.min(t - a.walk, a.walk + a.graze - t) / 0.82)
	local ds = blend * dt * a.speed
	local angle = a.angle + ds / math.sqrt(36 * cos(a.angle) ^ 2 + 64 * sin(a.angle) ^ 2)
	local stride = a.stride + ds / (0.32 * a.s)
	local center = a.center + V(6 * sin(angle), 0, 8 * cos(angle))
	local frame = CFrame.lookAt(center, center + V(6 * cos(angle), 0, -8 * sin(angle)))
	local highest, lowest, total = -math.huge, math.huge, 0
	for _, leg in ipairs(a.legs) do
		local off = leg.base + V(0, 0, leg.pair * 0.32 * sin(stride) * blend)
		local foot = frame * F(off * a.s)
		local y = ground(foot.Position)
		if not y then
			return
		end
		highest, lowest, total = math.max(y, highest), math.min(y, lowest), total + y
		local lift = math.max(0, -leg.pair * cos(stride)) * 0.23 * blend
		leg.nextPose = foot + V(0, y + a.s * lift, 0)
	end
	local y = total / 4
	if highest - lowest > 1.1 * a.s then
		return
	end
	local bob = a.s * (0.055 * blend * math.abs(cos(stride)) + 0.015 * blend * sin(a.angle + clock * 2.6))
	local root = frame + V(0, y + bob, 0)
	local mount = root * F(0, 1.92 * a.s, -0.96 * a.s)
	local bite = ground((mount * F(0, 0, -0.96 * a.s)).Position) or y
	-- Rotate around the shoulder. Target the grass at the muzzle's lowered projection.
	local drop = (mount.Y - bite) / a.s - 0.32 - 0.055 * sin(6 * clock)
	local pitch = math.atan2(0.51, 1.84) + math.asin(math.clamp(drop / 1.9095, 0, 0.966))
	local nod = (0.035 * sin(clock * 3.6) + 0.045 * blend * cos(stride * 2)) * (1 - graze)
	local turn = 0.09 * sin(2.5 * clock + a.angle) * (1 - 0.7 * graze)
	if blend > 0 or not a.lastRoot or a.lastRoot.Position ~= root.Position then
		a.body:PivotTo(root)
		a.lastRoot = root
	end
	a.head:PivotTo(mount * R(0, turn, 0) * R(nod - pitch * graze, 0, 0))
	if isMoving or a.m:GetAttribute("State") ~= "Grazing" then
		for _, leg in ipairs(a.legs) do
			leg.m:PivotTo(leg.nextPose)
		end
	end
	local state = isMoving and "Walking" or "Grazing"
	if a.m:GetAttribute("State") ~= state then
		a.m:SetAttribute("State", state)
	end
	a.angle, a.stride, a.t, a.clock = angle, stride, t, clock
end
while herd:IsDescendantOf(W) do
	local dt = math.min(task.wait(0.095), 0.16)
	for _, a in ipairs(animals) do
		if a.m.Parent == herd then
			pose(a, dt)
		end
	end
end
