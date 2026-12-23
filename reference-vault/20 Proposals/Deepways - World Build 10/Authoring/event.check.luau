-- Play Client only. Does not move the player, start services or modify the saved place.
local W, cam, v = workspace, workspace.CurrentCamera, Vector3.new
assert(
	game:GetService("RunService"):IsStudio()
		and game:GetService("RunService"):IsClient()
		and W:GetAttribute("CCWorldDeepways") == 10
)
local g = W:WaitForChild("CC10 Earthsong", 4)
assert(g, "Earthsong missing from player")
local sel, phase, rm = "CC10PreviewEvent", "CC10PreviewSeek", "CCReducedMotion"
local was, now, old = W:GetAttribute(sel), W:GetAttribute(phase), W:GetAttribute(rm)
local ct, cf = cam.CameraType, cam.CFrame
local function snapshot(f)
	local a = { solid = 0, parts = 0, lit = 0, fog = 0, visible = 0, sounds = {}, audible = 0, trails = 0 }
	local sample = {}
	for _, p in f:GetDescendants() do
		if p:IsA("BasePart") then
			a.parts += 1
			if p.CanCollide or p.CanTouch or p.CanQuery or not p.Anchored then
				a.solid += 1
			end
			if p.Transparency < 0.995 then
				a.visible += 1
			end
			sample[p] = { p.Position, p.Transparency }
		elseif p:IsA("ParticleEmitter") and p.Enabled then
			a.fog += 1
		elseif p:IsA("Trail") and p.Enabled then
			a.trails += 1
		elseif p:IsA("PointLight") and p.Enabled then
			a.lit += 1
		elseif p:IsA("Sound") then
			a.sounds[p.Name] = {
				loaded = p.IsLoaded,
				playing = p.IsPlaying,
				offset = math.round(1000 * p.TimePosition),
				gain = math.round(p.Volume * 1000),
				length = math.round(p.TimeLength * 1000),
			}
			if p.IsLoaded and p.IsPlaying and p.Volume > 0 and p.TimePosition > 0 then
				a.audible += 1
			end
		end
	end
	return a, sample
end
local function test()
	local report = { descendants = #g:GetDescendants(), checks = {} }
	local cases = {
		{ "Eruption", 3.8, 5.8, v(-625, 326, -635), v(-544, 288, -730) },
		{ "Avalanche", 3.5, 6.2, v(425, 312, -637), v(555, 326, -560) },
		{ "Geyser", 3.36, 6.7, v(-387, 151, -581), v(-433, 128, -626) },
		{ "Storm", 0.63, 1.05, v(-254, 214, -225), v(-335, 188, -282) },
	}
	cam.CameraType = Enum.CameraType.Scriptable
	for _, d in cases do
		local f = g[d[1]]
		cam.CFrame = CFrame.lookAt(d[4], d[5])
		W:SetAttribute(sel, d[1])
		W:SetAttribute(phase, d[2])
		task.wait(0.43)
		local a, src = snapshot(f)
		W:SetAttribute(phase, d[3])
		task.wait(0.31)
		local b = snapshot(f)
		local changed = 0
		for p, x in src do
			if (p.Position - x[1]).Magnitude > 0.06 or math.abs(p.Transparency - x[2]) > 0.02 then
				changed += 1
			end
		end
		local advanced = 0
		for name, s in a.sounds do
			if s.playing and b.sounds[name].playing and b.sounds[name].offset ~= s.offset then
				advanced += 1
			end
		end
		report.checks[d[1]] =
			{ a = a, changed = changed, audioAdvanced = advanced, atSecond = b.visible, active = f:GetAttribute(
				"Active"
			) }
	end
	W:SetAttribute(sel, "Eruption")
	W:SetAttribute(phase, 8)
	cam.CFrame = CFrame.lookAt(cases[1][4], cases[1][5])
	task.wait(0.18)
	W:SetAttribute(rm, true)
	task.wait(0.21)
	local r = snapshot(g)
	report.reducedVisible = r.visible + r.lit + r.trails + r.fog
	W:SetAttribute(sel, "Off")
	task.wait(0.22)
	local q = snapshot(g)
	report.idleVisible = q.visible + q.lit + q.trails + q.fog
	report.idleAudio = q.audible
	report.solid = q.solid
	report.parts = q.parts
	report.populationDelta = #g:GetDescendants() - report.descendants
	return report
end
local ok, result = pcall(test)
cam.CFrame = cf
cam.CameraType = ct
W:SetAttribute(sel, was)
W:SetAttribute(phase, now)
W:SetAttribute(rm, old)
if not ok then
	error(result)
end
return result
