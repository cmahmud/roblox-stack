-- Deepways 11 | movement pass
-- Reedglass Soundings. Client-only, one bounded animation pass, no character
-- transforms and no welds. All authored rest poses survive streaming.
local W, Run, Tags = workspace, game:GetService("RunService"), game:GetService("CollectionService")
local listener = game:GetService("Players").LocalPlayer
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos = math.sin, math.cos
local scene
local animals, seeds, pearls = {}, {}, {}
local parts, poses = {}, {}
local home = V(125, -19, 156)
local accumulator = 0
local running = false
local function remove(sceneRemoved)
	if sceneRemoved ~= scene then
		return
	end
	scene = nil
	table.clear(animals)
	table.clear(seeds)
	table.clear(pearls)
	table.clear(parts)
	table.clear(poses)
	accumulator = 0
	running = false
end
local function add(root)
	if scene or not root:IsDescendantOf(W) then
		return
	end
	scene = root
	for _, g in root:GetChildren() do
		if g:GetAttribute("Species") and g.PrimaryPart then
			local a = {
				ray = g:GetAttribute("Species") == "Ray",
				m = g,
				origin = g:GetPivot(),
				center = g:GetAttribute("Center"),
				r = g:GetAttribute("Radii"),
				phase = g:GetAttribute("Theta"),
				rate = math.pi * 2 / g:GetAttribute("Lap"),
				scale = g:GetAttribute("Scale08"),
				bones = {},
			}
			for _, p in g:GetChildren() do
				if not p:IsA("BasePart") then
					continue
				end
				local k = tonumber(string.match(p.Name, "(%-?%d+)$") or "0")
				table.insert(a.bones, {
					p = p,
					cf = a.origin:ToObjectSpace(p.CFrame),
					sign = k or 0,
					wing = string.match(p.Name, "^Wing") or string.match(p.Name, "^Tip"),
					tail = p.Name == "Tail" or p.Name == "Streamer",
					tendril = string.match(p.Name, "^Silk"),
					shade = p.Transparency,
					sz = p.Size,
				})
			end
			table.insert(animals, a)
		else
			for _, p in g:GetChildren() do
				local bubble = p:GetAttribute("Bubbles")
				local seed = p:GetAttribute("Pulse")
				if bubble then
					table.insert(pearls, { p = p, cf = p.CFrame, h = bubble, alpha = p.Transparency })
				elseif seed then
					local l = p:FindFirstChildOfClass("PointLight")
					table.insert(
						seeds,
						{ p = p, phase = seed, l = l, b = l and l.Brightness or 0, alpha = p.Transparency }
					)
				end
			end
		end
	end
	root:SetAttribute("LiveActors", #animals)
end
local function place(p, cf)
	local i = #parts + 1
	parts[i], poses[i] = p, cf
end
local function render(t, reset)
	table.clear(parts)
	table.clear(poses)
	for _, a in animals do
		local theta = a.phase + t * a.rate
		local base = a.origin
		local beat = sin(t * 2.33 + a.phase * 2)
		local s = a.scale
		if not reset then
			local offset =
				V(a.r.X * cos(theta), (a.ray and 0.83 or 1.28) * sin(theta * 2) + beat * 0.24, a.r.Z * sin(theta))
			local dir = V(-a.r.X * sin(theta), 0, a.r.Z * cos(theta)) * a.rate
			base = CFrame.lookAt(a.center + offset, a.center + offset + dir) * A(0.08 * beat, 0, 0.09 * cos(theta))
		end
		for _, b in a.bones do
			local bone = b.cf
			local p = b.p
			if reset then
				p.Size = b.sz
				p.Transparency = b.shade
			elseif b.wing then
				local k = b.sign
				local hinge = C(k * 0.94 * s, 0, 0)
				bone = hinge * A(0, 0, k * (0.055 + 0.35 * beat)) * hinge:Inverse() * bone
			elseif b.tail then
				local hinge = C(0, 0, 1.55 * s)
				bone = hinge * A(0.1 * cos(t * 2), 0.29 * cos(t * 2.8 + a.phase), 0) * hinge:Inverse() * bone
			elseif b.tendril then
				local hinge = C(b.cf.X, -0.27 * s, b.cf.Z)
				bone = hinge
					* A(0.24 * sin(t * 2 + b.sign) + 0.21, 0, 0.19 * cos(t * 2 + b.sign))
					* hinge:Inverse()
					* bone
			elseif p.Name == "Mantle" then
				p.Size = b.sz * V(1 + 0.09 * beat, 1 - 0.15 * beat, 1 + 0.09 * beat)
				p.Transparency = 0.42 - 0.108 * beat
			elseif p.Name == "Skirt" then
				p.Size = b.sz * V(1, 1 + 0.09 * beat, 1 + 0.09 * beat)
			end
			place(p, base * bone)
		end
	end
	for _, o in pearls do
		local x, y, z = o.h.X, o.h.Y, o.h.Z
		local h = (z + t * (0.157 + 0.014 * math.floor(z))) % 1
		local drift = V(0.57 * sin(z * 5 + h * 9), x + (y - x) * h - o.cf.Y, 0.42 * cos(z * 8 + h * 5))
		place(o.p, reset and o.cf or o.cf + drift)
		o.p.Transparency = reset and o.alpha or (1 - 0.84 * sin(math.pi * h))
	end
	for _, o in seeds do
		local u = sin(t * 1.6 - o.phase)
		o.p.Transparency = reset and o.alpha or 0.19 - 0.14 * u
		if o.l then
			o.l.Brightness = reset and o.b or o.b * (0.93 + 0.15 * u)
		end
	end
	if #parts > 0 then
		W:BulkMoveTo(parts, poses, Enum.BulkMoveMode.FireCFrameChanged)
	end
end
local tag = "CC08Soundings"
local added = Tags:GetInstanceAddedSignal(tag):Connect(add)
local removed = Tags:GetInstanceRemovedSignal(tag):Connect(remove)
for _, g in Tags:GetTagged(tag) do
	add(g)
end
local start = W:GetServerTimeNow()
local conn = Run.Heartbeat:Connect(function(dt)
	if not scene then
		return
	end
	accumulator += dt
	if accumulator < 1 / 30 - 0.001 then
		return
	end
	local cam = W.CurrentCamera
	local d = cam and (cam.CFrame.Position - home).Magnitude or math.huge
	if d > 154 or W:GetAttribute("CCReducedMotion") == true or listener:GetAttribute("CCReducedMotion") == true then
		if running then
			render(0, true)
			running = false
			scene:SetAttribute("Animating", false)
		end
		accumulator = 0
		return
	end
	if d > 95 and accumulator < 1 / 12 then
		return
	end
	accumulator = 0
	if not running then
		running = true
		scene:SetAttribute("Animating", true)
	end
	render(W:GetServerTimeNow() - (W:GetAttribute("CC07WorldEpoch") or start), false)
end)
script.Destroying:Connect(function()
	conn:Disconnect()
	added:Disconnect()
	removed:Disconnect()
	if scene and running and scene.Parent then
		render(0, true)
	end
	remove(scene)
end)
