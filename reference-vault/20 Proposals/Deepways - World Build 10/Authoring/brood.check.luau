-- Studio Client only; bounded local clock probe. Simulates a visitor's position to
-- exercise the territorial thresholds without moving the avatar or changing the den.
local run = game:GetService("RunService")
assert(run:IsRunning() and run:IsStudio() and run:IsClient())
local b = workspace["CC10 Deepways"].brood
local d = workspace["CC09 Highwild"].dragons
local V = Vector3.new
local before, where, old =
	b:GetAttribute("BroodSecond"), b:GetAttribute("BroodWatcher"), d:GetAttribute("PreviewSecond")
local r = { parts = 0, unsafe = 0, eggs = 0, probes = {}, ok = false }
local function show(t, watch)
	b:SetAttribute("BroodWatcher", watch or V(0, 0, 0))
	b:SetAttribute("BroodSecond", t)
	run.Heartbeat:Wait()
	run.Heartbeat:Wait()
end
local function visible(g, channel)
	local n = 0
	for _, p in g:GetChildren() do
		if p:IsA("BasePart") and (not channel or p:GetAttribute("Joint") == channel) and p.Transparency < 0.92 then
			n += 1
		end
	end
	return n
end
local ok, err = pcall(function()
	for _, p in b:GetDescendants() do
		if p:IsA("BasePart") then
			r.parts += 1
			if p.Name == "Shell" then
				r.eggs += 1
			end
			if not p.Anchored or p.CanCollide or p.CanTouch or p.CanQuery then
				r.unsafe += 1
			end
		end
	end
	assert(r.unsafe == 0 and r.eggs == 6, "Geometry")
	d:SetAttribute("PreviewSecond", 26.84)
	for i, name in { "Flint", "Névé", "Chime" } do
		local g = b[name]
		local a = g:GetAttribute("Basis")
		local origin = 25 - (i - 1) * 7.13
		local q = {}
		r.probes[name] = q
		show(origin + 4.09)
		q.check = g:GetAttribute("Mood")
		q.eye = (g.Eye.Position - g.Crown.Position).Magnitude
		q.feet = (g.Paw.Position - a.Position).Magnitude
		local pos = g.Heart.Position
		show(origin + 8.5)
		q.hop = g:GetAttribute("Mood")
		q.lift = g.Heart.Position.Y - pos.Y
		show(origin + 18.31)
		q.sleep = g:GetAttribute("Mood")
		q.closed = g.Eye.Transparency
		local view = a * V(-1, 3, -10)
		show(origin + 18.32, view)
		q.posture = g:GetAttribute("Mood")
		show(origin + 19.1, view)
		q.warning = g:GetAttribute("Mood")
		q.puff = visible(g, "Puff")
		show(origin + 19.14, a * V(0, 3, -17))
		q.hysteresis = g:GetAttribute("OnGuard")
		show(origin + 19.18, a * V(0, 3, -21))
		q.released = g:GetAttribute("OnGuard") == false
		show(origin + 19.22, a * V(0, -3, -4))
		q.noUnderside = g:GetAttribute("OnGuard") == false
		assert(
			q.eye < 1.19 and q.feet < 1.96 and q.check == "Egg check" and q.hop == "First flight" and q.lift > 0.76,
			"Position: " .. name
		)
		assert(
			q.sleep == "Dozing"
				and q.closed > 0.96
				and q.posture == "Guarding"
				and q.warning == "Warning"
				and q.puff > 0
				and q.hysteresis
				and q.released
				and q.noUnderside,
			"Behaviour: " .. name
		)
	end
	r.flare = visible(b.Flint, "Flare") + visible(b["Névé"], "Flare")
	assert(r.flare > 0, "Missing elder breath enhancement")
	local v = b.Vesper
	show(233)
	r.hidden = visible(v)
	show(242)
	local x = v.Harness.Position.X
	r.cross = v:GetAttribute("State")
	show(258)
	r.active = visible(v)
	r.glide = v:GetAttribute("State")
	r.shift = v.Harness.Position.X - x
	r.y = v.Harness.Position.Y
	show(282)
	r.retired = visible(v)
	show(1038)
	r.recurrence = visible(v)
	assert(
		r.hidden == 0
			and r.cross == "Crossing"
			and r.glide == "Sailing"
			and r.active > 100
			and r.shift > 260
			and r.retired == 0
			and r.recurrence == r.active,
		"Passage"
	)
end)
b:SetAttribute("BroodSecond", before)
b:SetAttribute("BroodWatcher", where)
d:SetAttribute("PreviewSecond", old)
r.ok = ok
r.error = err
return r
