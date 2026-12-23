-- Two independent Play fixtures. Reposition to the *start* only, all subsequent motion is walked.
local w = workspace
local V, F = Vector3.new, CFrame.new
local c = game:GetService("Players").LocalPlayer.Character
local h, hrp = c.Humanoid, c.HumanoidRootPart
local district = w["CC10 Deepways"].village
local r = { ok = false, legs = {}, staged = 0 }
local function step(label, p)
	local from = os.clock()
	h:MoveTo(p)
	local function delta()
		return ((hrp.Position - p) * V(1, 0, 1)).Magnitude
	end
	repeat
		task.wait(0.05)
	until delta() < 1.12 or os.clock() - from > 3.65 or h.Health <= 0
	task.wait(0.16)
	table.insert(
		r.legs,
		{ name = label, distance = delta(), ground = h.FloorMaterial.Name, at = tostring(hrp.Position) }
	)
	if delta() > 1.9 or h.FloorMaterial == Enum.Material.Air or h.Health <= 0 then
		r.issue = label
		return false
	end
	return true
end
local function stage(v)
	c:PivotTo(F(v + V(0, 3.38, 0)))
	task.wait(0.43)
	r.staged += 1
end
local function untilYes(fn, t)
	local stop = os.clock() + t
	repeat
		task.wait(0.06)
	until fn() or os.clock() > stop
	return fn()
end
local reg = district:WaitForChild("Vesper Registry", 4)
if not reg then
	r.issue = "Library not streamed"
	return r
end
local y = reg:GetAttribute("Floor").Y
stage(V(-167, y - 0.8, -626.25))
r.wasOpen = reg:GetAttribute("BookcaseOpen") == true
if not step("Library", V(-167, y, -637.25)) or not step("Sun", reg.Sundial.Position) then
	return r
end
r.open = untilYes(function()
	return reg:GetAttribute("BookcaseOpen") == true
		and not reg.Dawn.Spine.CanCollide
		and math.abs(reg.Dawn.Spine.Position.Z + 637.25) > 4.68
end, 2.37)
if not r.open or not step("Bookcase passage", V(-187.8, y, -637.23)) or not step("Bell cord", reg.Cord.Position) then
	return r
end
local function swing()
	local cf = reg.Bell:GetAttribute("Rest")
	return (cf.UpVector - reg.Bell:GetPivot().UpVector).Magnitude
end
r.swing = untilYes(function()
	return swing() > 0.012
end, 0.68)
r.audioLoaded = false
for _, s in reg.Bell.Lip:GetChildren() do
	if s:IsA("Sound") and s.IsLoaded then
		r.audioLoaded = true
	end
end
r.rope = untilYes(function()
	return reg:GetAttribute("BelfryOpen") == true
		and not reg.Shutter["Ashwood gate"].CanCollide
		and reg.Shutter["Ashwood gate"].Position.Y > y + 12.06
end, 2.42)
if not r.rope or not step("Gate", V(-188, y, -632.5)) or not step("Street", V(-188, y - 0.8, -626)) then
	return r
end
local mill = district:WaitForChild("Tide Mill", 4)
if not mill then
	r.issue = "Mill not streamed"
	return r
end
local floor = mill:GetAttribute("Floor").Y
stage(V(148, floor - 0.8, -700))
local hub = mill.Wheel.Hub
local function speed(t)
	local a = hub.CFrame.UpVector
	task.wait(t)
	return (a - hub.CFrame.UpVector).Magnitude
end
r.motion = speed(0.5)
if not step("Sluice", mill.Switch.Position) then
	return r
end
r.stop = untilYes(function()
	return mill:GetAttribute("Running") == false and mill.Feed.Transparency > 0.97
end, 1.14)
if not step("Leave", V(148, floor - 0.8, -709.5)) then
	return r
end
task.wait(1.56)
r.settled = speed(0.35)
if not step("Reset", mill.Switch.Position) then
	return r
end
r.restart = untilYes(function()
	return mill:GetAttribute("Running") == true and mill.Feed.Transparency < 0.5
end, 1.14)
r.resumed = speed(0.43)
r.ok = r.open
	and r.swing
	and r.rope
	and r.motion > 0.01
	and r.stop
	and r.settled < 0.009
	and r.restart
	and r.resumed > 0.01
return r
