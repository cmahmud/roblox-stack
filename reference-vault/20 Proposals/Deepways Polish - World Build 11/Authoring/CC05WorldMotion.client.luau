local cc11Player = game:GetService("Players").LocalPlayer
-- Enchanted Escarpment · authored scenery only. Put in StarterPlayerScripts.
-- Positions and timings are absolute. Streaming in or changing distance never resets a cycle.
local tags = game:GetService("CollectionService")
local run = game:GetService("RunService")
local tau = 2 * math.pi
local sin, cos, clamp = math.sin, math.cos, math.clamp
local vec, angles = Vector3.new, CFrame.Angles
local records = {}
local connections = {}

-- Durations in seconds and camera cull radii in studs.
local effects = {
	CC05Sway = { 5.7, 228 },
	CC05Glow = { 4.8, 148 },
	CC05Fall = { 2.15, 430 },
	CC05Spin = { 19, 340 },
	CC05Ripple = { 3.4, 202 },
	CC05Bob = { 4.3, 156 },
}

local function number(part, name, default, lo, hi)
	local n = part:GetAttribute(name)
	return if type(n) == "number" and n == n then clamp(n, lo, hi) else default
end

local function track(p, kind)
	if records[p] or not p:IsA("BasePart") or not p.Anchored or p.CanCollide then
		return
	end
	local rest = p.CFrame
	local center = p:GetAttribute("Center")
	if typeof(center) ~= "Vector3" then
		center = rest.Position
	end
	local base, range = table.unpack(effects[kind])
	local phase = (center.X * 0.061 + center.Y * 0.019 - center.Z * 0.087) % 1
	local state = {
		kind = kind,
		rest = rest,
		size = p.Size,
		alpha = p.Transparency,
		pivot = CFrame.new(center),
		offset = rest - center,
		center = center,
		period = number(p, "Period", base, 0.3, 3600),
		phase = number(p, "Phase", phase, -1000, 1000) % 1,
		range = range,
		range2 = range * range,
		due = 0,
	}
	if kind == "CC05Fall" then
		state.bottom = number(p, "Bottom", rest.Y - 5, -10000, 10000)
		state.top = number(p, "Top", rest.Y + 5, -10000, 10000)
		if state.top <= state.bottom then
			return
		end
		state.center = vec(rest.X, (state.top + state.bottom) * 0.5, rest.Z)
	elseif kind == "CC05Spin" then
		local axis = p:GetAttribute("Axis")
		if typeof(axis) ~= "Vector3" or axis.Magnitude < 0.001 then
			axis = Vector3.yAxis
		end
		state.axis = rest:VectorToWorldSpace(axis.Unit)
	elseif kind == "CC05Ripple" then
		-- Keep the vertical thickness unchanged on both flat planks and rolled cylinders.
		local up = rest:VectorToObjectSpace(Vector3.yAxis)
		state.flat = p.Size * vec(1 - up.X ^ 2, 1 - up.Y ^ 2, 1 - up.Z ^ 2)
		local delta = rest.Position - center
		state.radial = vec(delta.X, 0, delta.Z)
	elseif kind == "CC05Glow" then
		state.radius = number(p, "Radius", 1.15, 0, 12)
	elseif kind == "CC05Bob" then
		state.amp = number(p, "Amplitude", 0.12, 0, 1.5)
	else
		state.amp = number(p, "Amplitude", 0.037, 0, 0.45)
	end
	records[p] = state
end

local function restore(p, s)
	if not p.Parent or not p.Anchored or p.CanCollide then
		return
	end
	p.CFrame = s.rest
	if s.kind == "CC05Ripple" then
		p.Size = s.size
	end
	if s.kind == "CC05Glow" or s.kind == "CC05Fall" or s.kind == "CC05Ripple" then
		p.Transparency = s.alpha
	end
end
local function animate(p, s, now, weight)
	local u = ((now % s.period) / s.period + s.phase) % 1
	local a = tau * u
	if s.kind == "CC05Fall" then
		local y = s.top - (s.top - s.bottom) * u * (0.18 + 0.82 * u)
		p.CFrame = s.rest + vec(0, y - s.rest.Y, 0)
		p.Transparency = 1 - (1 - s.alpha) * math.min(1, 14 * u, 19 * (1 - u)) * weight
	elseif s.kind == "CC05Sway" then
		local gust = sin(tau * ((now % 11) / 11) + 0.025 * s.center.X)
		local tilt = weight * s.amp * (0.68 * sin(a) + 0.32 * gust)
		p.CFrame = s.pivot * angles(weight * s.amp * 0.38 * cos(a), 0, tilt) * s.offset
	elseif s.kind == "CC05Glow" then
		local x = 0.81 * sin(a) + 0.19 * sin(3 * a)
		local z = 0.69 * cos(a)
		local y = 0.36 * sin(2 * a) + 0.16 * cos(3 * a)
		p.CFrame = s.rest + weight * s.radius * vec(x, y, z)
		p.Transparency = s.alpha + weight * (1 - s.alpha) * (0.17 + 0.14 * cos(2 * a) + 0.03 * sin(5 * a))
	elseif s.kind == "CC05Ripple" then
		local expansion = 0.74 * u * (2 - u) - 0.53
		p.Size = s.size + s.flat * expansion
		p.CFrame = s.rest + s.radial * expansion
		p.Transparency = 1 - (1 - s.alpha) * sin(math.pi * u) ^ 1.4 * weight
	elseif s.kind == "CC05Bob" then
		local height = weight * s.amp * (0.79 * sin(a) + 0.21 * sin(2 * a))
		local slope = weight * math.min(0.012, s.amp * 0.1)
		p.CFrame = (s.pivot + vec(0, height, 0)) * angles(slope * cos(a), 0, 0.61 * slope * sin(a)) * s.offset
	else
		p.CFrame = s.pivot * CFrame.fromAxisAngle(s.axis, a) * s.offset
	end
end

for kind in pairs(effects) do
	table.insert(
		connections,
		tags:GetInstanceAddedSignal(kind):Connect(function(p)
			track(p, kind)
		end)
	)
	table.insert(
		connections,
		tags:GetInstanceRemovedSignal(kind):Connect(function(p)
			if records[p] and records[p].kind == kind then
				restore(p, records[p])
				records[p] = nil
			end
		end)
	)
	for _, p in ipairs(tags:GetTagged(kind)) do
		track(p, kind)
	end
end

local active = {}
local nextCull = 0
local lastEye
local function cull(eye)
	table.clear(active)
	for p, s in pairs(records) do
		local delta = s.center - eye
		-- Build the short active list at a lower cadence. The buffer is wider
		-- than walking movement between checks and does not reduce the near effect.
		local range = s.range + (if s.kind == "CC05Spin" then 135 else 28)
		if delta:Dot(delta) < range * range then
			table.insert(active, { p, s })
		elseif not s.culled and p:IsDescendantOf(workspace) and p.Anchored and not p.CanCollide then
			if s.kind == "CC05Fall" or s.kind == "CC05Ripple" then
				p.Transparency = 1
			elseif s.kind ~= "CC05Spin" then
				restore(p, s)
			end
			s.culled = true
		end
	end
end
local quiet = false
local nextTick = 0
local elapsed = 0
table.insert(
	connections,
	run.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed + 1e-6 < nextTick then
			return
		end
		local camera = workspace.CurrentCamera
		if
			not camera
			or (
				workspace:GetAttribute("CCReducedMotion") == true
				or (cc11Player and cc11Player:GetAttribute("CCReducedMotion") == true)
			)
		then
			if not quiet then
				for p, s in pairs(records) do
					restore(p, s)
					s.due = 0
					s.culled = false
				end
				quiet = true
				lastEye = nil
			end
			nextTick = elapsed + 0.25
			return
		end
		-- One clock read, at most 30 updates/s up close. All parts sharing a pivot stay together.
		quiet = false
		nextTick += 1 / 30
		if nextTick <= elapsed + 1e-6 then
			nextTick = elapsed + 1 / 30
		end
		local eye = camera.CFrame.Position
		if elapsed >= nextCull or not lastEye or (eye - lastEye).Magnitude > 24 then
			cull(eye)
			lastEye = eye
			nextCull = elapsed + 0.20
		end
		local now = workspace:GetServerTimeNow()
		for _, row in active do
			local p, s = row[1], row[2]
			if records[p] == s and elapsed >= s.due then
				local delta = s.center - eye
				local d2 = delta:Dot(delta)
				local falling = s.kind == "CC05Fall"
				if not p.Anchored or p.CanCollide then
					records[p] = nil
				elseif not p:IsDescendantOf(workspace) then
					s.due = elapsed + 0.22
				elseif d2 > s.range2 and s.kind ~= "CC05Spin" then
					-- Hide only the travelling spray and expanding rings. Other
					-- scenery fades back to rest, not a stale off-centre pose.
					if not s.culled then
						if s.kind == "CC05Fall" or s.kind == "CC05Ripple" then
							p.Transparency = 1
						else
							restore(p, s)
						end
						s.culled = true
					end
					s.due = elapsed + 0.18
				else
					s.culled = false
					-- Keep the windmill turning at low rate beyond its old stop
					-- line, so approaching never jumps the blades to a new angle.
					s.due = elapsed + (if d2 < 110 ^ 2 then 0 elseif d2 < 220 ^ 2 or falling then 0.056 else 0.115)
					local weight = clamp((s.range - math.sqrt(d2)) / 24, 0, 1)
					animate(p, s, now, weight)
				end
			end
		end
	end)
)

script.Destroying:Connect(function()
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	for p, s in pairs(records) do
		restore(p, s)
	end
	table.clear(records)
end)
