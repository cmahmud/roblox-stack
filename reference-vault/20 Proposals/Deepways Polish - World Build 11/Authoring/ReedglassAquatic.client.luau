-- Deepways 11 | movement pass
-- Wildlight 07 | fixed native models; no colliders, remotes or spawned loops.
local Tags = game:GetService("CollectionService")
local listener = game:GetService("Players").LocalPlayer
local Run = game:GetService("RunService")
local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, clamp, TAU = math.sin, math.cos, math.clamp, 2 * math.pi
local tag = "CC07Reedglass"
local home = V(48, -4, 155)
local scene, lead, fern
local fish, rings = {}, {}
local elapsed, tickDebt, active = 0, 0, false
local function release()
	for _, r in ipairs(rings) do
		for _, p in ipairs(r.parts) do
			p:Destroy()
		end
	end
	table.clear(fish)
	table.clear(rings)
	scene, lead, fern = nil, nil, nil
	elapsed, tickDebt, active = 0, 0, false
end
local function ring()
	local r = { parts = {}, visible = false }
	for n = 1, 11 do
		local p = Instance.new("Part")
		p.Name = "Reedglass ripple"
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.fromHex("CCF4D8")
		p.Transparency = 1
		p.CFrame = C(home)
		p.Parent = scene
		r.parts[n] = p
	end
	return r
end
local function hide(r)
	if not r.visible then
		return
	end
	for _, p in ipairs(r.parts) do
		p.Transparency = 1
	end
	r.visible = false
end
local function wave(r, origin, u, outer)
	if u < 0 or u > 1 then
		hide(r)
		return
	end
	local rad = 0.45 + outer * (1 - (1 - u) ^ 2)
	local surface = C(origin + V(0, 0.148, 0))
	for n, p in ipairs(r.parts) do
		p.CFrame = surface * R(0, TAU * n / #r.parts + 0.08 * u, 0) * C(0, 0, -rad)
		p.Size = V(rad * (n % 3 == 0 and 0.32 or 0.56), 0.045, 0.13 - 0.069 * u)
		p.Transparency = 0.29 + 0.71 * u
	end
	r.visible = true
end
local function bind(m)
	if scene or not m:IsDescendantOf(workspace) then
		return
	end
	scene = m
	for _, a in ipairs(scene:GetChildren()) do
		if not a:IsA("Model") or not a:GetAttribute("Track") then
			continue
		end
		local o = {
			m = a,
			base = a:GetPivot(),
			center = a:GetAttribute("Track"),
			r = a:GetAttribute("Radii"),
			s = a:GetAttribute("LengthScale"),
			lap = a:GetAttribute("Lap"),
			phase = a:GetAttribute("Phase"),
			depth = a:GetAttribute("Dip"),
			jump = a:GetAttribute("Breach"),
			fin = a:FindFirstChild("Fan"),
		}
		if a:GetAttribute("Terrapin") then
			fern = o
			o.left, o.right = a:FindFirstChild("Left"), a:FindFirstChild("Right")
		else
			table.insert(fish, o)
			if o.jump then
				lead = o
			end
		end
	end
	for i = 1, 3 do
		rings[i] = ring()
	end
	scene:SetAttribute("AquaticReady", true)
end
local function at(o, t)
	local a = o.phase + TAU * t / o.lap
	return o.center + V(o.r.X * cos(a), 0, o.r.Z * sin(a))
end
local function stroke(o, frame, swing)
	if o.fin then
		o.fin:PivotTo(frame * C(0, 0, 1.15 * o.s) * R(0, swing, 0))
	end
	if o.left then
		o.left:PivotTo(frame * C(-0.99, 0.051, -0.84) * R(0, -swing, 0))
	end
	if o.right then
		o.right:PivotTo(frame * C(0.99, 0.051, -0.84) * R(0, swing, 0))
	end
end
local function rest(o)
	o.m:PivotTo(o.base)
	stroke(o, o.base, 0)
end
local function reset()
	for _, o in ipairs(fish) do
		rest(o)
	end
	if fern then
		rest(fern)
	end
	for _, r in ipairs(rings) do
		hide(r)
	end
	scene:SetAttribute("SurfaceEvent", "Rest")
	active = false
end
local function advance(t, close)
	local event = "Cruise"
	for _, o in ipairs(fish) do
		local p = at(o, t)
		local beat = sin(9.8 * t + o.phase * 4)
		local y = -o.depth + 0.15 * sin(2.46 * t + o.phase)
		local pitch = 0.055 * cos(2.46 * t + o.phase)
		if o == lead then
			local d = t % o.lap - o.jump
			local u = clamp(d / 0.65, -1, 1)
			local arc = 1 - u * u
			y += 3.91 * arc
			pitch += -1.14 * u * math.min(1, arc * 5)
			if arc > 0 then
				event = "Breach"
			end
			wave(rings[1], at(o, o.jump - 0.58), (d + 0.58) / 1.18, 2.25)
			wave(rings[2], at(o, o.jump + 0.58), (d - 0.58) / 1.77, 3.48)
		end
		local frame = CFrame.lookAt(p, at(o, t + 0.035)) * C(0, y, 0) * R(pitch, 0.108 * beat, 0.043 * beat)
		o.m:PivotTo(frame)
		if close then
			stroke(o, frame, 0.43 * beat)
		end
	end
	if fern then
		local p = at(fern, t)
		local breath = t % 23
		local dive = clamp((breath - 13) / 3, 0, 1) - clamp((breath - 17) / 3, 0, 1)
		local y = -fern.depth + 0.068 * sin(3 * t) - 2.9 * (0.5 - 0.5 * cos(dive * math.pi))
		local tip = if breath < 16 then -0.39 * sin(dive * math.pi) else 0.39 * sin(dive * math.pi)
		local frame = CFrame.lookAt(p, at(fern, t + 0.1)) * C(0, y, 0) * R(tip, 0, 0.038 * sin(2.86 * t))
		fern.m:PivotTo(frame)
		stroke(fern, frame, 0.48 * sin(t * 2.86))
		if dive < 0.12 then
			local age = t % 3.5
			wave(rings[3], at(fern, t - age), (age / 2.68), 2.65)
		else
			hide(rings[3])
			if event == "Cruise" then
				event = "Dive"
			end
		end
	end
	if scene:GetAttribute("SurfaceEvent") ~= event then
		scene:SetAttribute("SurfaceEvent", event)
	end
end
local added = Tags:GetInstanceAddedSignal(tag):Connect(bind)
local removed = Tags:GetInstanceRemovedSignal(tag):Connect(function(m)
	if m == scene then
		release()
	end
end)
for _, m in ipairs(Tags:GetTagged(tag)) do
	bind(m)
end
local loop = Run.Heartbeat:Connect(function(dt)
	if not scene then
		return
	end
	tickDebt += dt
	if tickDebt < 1 / 30 - 0.001 then
		return
	end
	local cam = workspace.CurrentCamera
	local range = cam and (cam.CFrame.Position - home).Magnitude or math.huge
	if
		range > 198
		or workspace:GetAttribute("CCReducedMotion") == true
		or listener:GetAttribute("CCReducedMotion") == true
	then
		if active then
			reset()
		end
		tickDebt = 0
		return
	end
	local close = range < 102
	if not close and tickDebt < 1 / 12 then
		return
	end
	active = true
	elapsed += math.min(0.19, tickDebt)
	tickDebt = 0
	advance(elapsed, close)
end)
script.Destroying:Connect(function()
	added:Disconnect()
	removed:Disconnect()
	loop:Disconnect()
	if scene and active and scene.Parent then
		reset()
	end
	release()
end)
