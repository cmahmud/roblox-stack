-- Play-only real movement. Position at adjacent public trail ONCE, then MoveTo throughout.
local player = game:GetService("Players").LocalPlayer
local c = player.Character
local h, hrp = c.Humanoid, c.HumanoidRootPart
local t = workspace["CC08 Deepwild"].temple.Rainbell
local pads = t.Pads
local function a(k)
	return player:GetAttribute("Rainbell" .. k)
end
local V = Vector3.new
local r = { wasOpen = t:GetAttribute("Open"), oldWins = a("Wins") or 0, legs = {}, ok = false }
c:PivotTo(CFrame.new(99, 22.63, 281.4))
task.wait(0.37)
local function step(name, pos)
	local goal = pos or pads[name].Position
	local start = os.clock()
	h:MoveTo(goal)
	local function residual()
		return ((hrp.Position - goal) * V(1, 0, 1)).Magnitude
	end
	repeat
		task.wait(0.043)
	until residual() < 1.16 or os.clock() - start > 2.68
	task.wait(0.173)
	table.insert(
		r.legs,
		{
			n = name,
			d = math.round(residual() * 100) / 100,
			y = hrp.Position.Y,
			f = h.FloorMaterial.Name,
			p = a("Step"),
			score = a("Score"),
			target = a("Target"),
			note = a("Note"),
		}
	)
	if residual() > 2.1 or h.FloorMaterial == Enum.Material.Air then
		r.failed = name
		return false
	end
	return true
end
if not step("Path", V(99, 16, 295)) or not step("Stairs", V(99, 20, 310)) then
	return r
end
if not r.wasOpen then
	if not step("Root") or not step("Rain") or not step("Root") or not step("Bloom") then
		return r
	end
	task.wait(0.95)
end
r.open = t:GetAttribute("Open")
r.gate = t.Gate.Left.Position.X
if not r.open then
	return r
end
if not step("Heartstone") then
	return r
end
for i = 1, 4 do
	local j = a("Target")
	if not j or j == 0 then
		return r
	end
	local px = pads["Wisp" .. j]
	if not r.lit then
		r.lit = px.Glint.Transparency < 0.5
	end
	if not step("Wisp" .. j) then
		return r
	end
end
r.wins = a("Wins")
r.score = a("Score")
r.clue = t["Night garden"].Whisper.Paint.Legend.Text
if not step("First exit", V(99, 20, 333.6)) or not step("Outside", V(99, 20, 318)) then
	return r
end
r.ok = r.wins > r.oldWins and r.score == 4 and r.open and r.lit and r.gate < 93
return r
