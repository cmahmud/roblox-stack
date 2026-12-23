-- Solo Studio Play verification. Stage once on the entrance to each independent path.
local W = workspace
local P = game:GetService("Players").LocalPlayer
local c = P.Character
local h = c.Humanoid
local r = c.HumanoidRootPart
local V = Vector3.new
local root = W["CC10 Deepways"].cistern["Ochre Cistern"]
local result = { pass = false, walk = {}, dials = {}, bridge = {} }
local function walk(p, lim)
	local t = os.clock()
	h:MoveTo(p)
	local function residual()
		return ((r.Position - p) * V(1, 0, 1)).Magnitude
	end
	repeat
		task.wait(0.075)
	until residual() < 1.35 or os.clock() - t > (lim or 3.6)
	local row = { d = residual(), ground = h.FloorMaterial.Name, at = tostring(r.Position) }
	table.insert(result.walk, row)
	return row.d < 2.15 and row.ground ~= "Air"
end
local function push(prompt)
	prompt:InputHoldBegin()
	task.wait(math.max(0.12, prompt.HoldDuration + 0.12))
	prompt:InputHoldEnd()
end
local function untilDo(pred, max)
	local at = os.clock()
	repeat
		task.wait(0.045)
	until pred() or os.clock() - at > max
	return pred()
end
c:PivotTo(CFrame.new(-82.1, 11.15, -696))
task.wait(0.35)
if not walk(V(-82, 8.4, -707)) then
	result.block = "Approach"
	return result
end
for i, turns in { 1, 2, 1 } do
	local d = root["Carved mechanisms"]["Dial " .. i]
	local q = d["Pressure tread"]
	local entry = { d = d.Name, before = d:GetAttribute("Value") }
	for k = 1, turns do
		local old = d:GetAttribute("Value")
		if not walk(q.Position) then
			result.block = "Dial lane " .. i
			return result
		end
		if not untilDo(function()
			return d:GetAttribute("Value") ~= old
		end, 1.7) then
			result.block = "Pressure not counted " .. i
			return result
		end
		if k < turns then
			if not walk(q.Position + V(0, 0, 3.0)) then
				result.block = "Release lane " .. i
				return result
			end
			task.wait(0.30)
		end
	end
	entry.after = d:GetAttribute("Value")
	result.dials[i] = entry
end
result.open = root:GetAttribute("Open")
task.wait(0.8)
local b = root["Bronze flood gate"]
result.clear = not b.Left.CanCollide and not b.Right.CanCollide
if result.open and result.clear then
	result.recess = walk(V(-89.5, 8.4, -717))
		and walk(V(-89.5, 8.4, -726.5))
		and walk(V(-88, 8.4, -730))
		and walk(V(-86, 8.4, -735))
		and walk(V(-86, 8.4, -742))
end
-- Use the public approach for the second independent bridge test.
c:PivotTo(CFrame.new(-119.75, 11.15, -698))
task.wait(0.4)
local bridge = root["Sluice drawbridge"]
local plate = bridge["Catch tread"]
if not walk(plate.Position) then
	result.block = "Lever path"
	return result
end
result.bridge.up = untilDo(function()
	return bridge:GetAttribute("Raised") == true
end, 4.2)
result.bridge.angle = bridge:GetAttribute("Angle")
if not walk(plate.Position + V(-3.0, 0, 2.1)) then
	result.block = "Lever release"
	return result
end
task.wait(0.85)
if not walk(plate.Position) then
	result.block = "Lever return"
	return result
end
result.bridge.down = untilDo(function()
	return bridge:GetAttribute("Raised") == false and (bridge:GetAttribute("Angle") or 1) < 0.01
end, 4.8)
result.pass = result.open and result.clear and result.recess and result.bridge.up and result.bridge.down
return result
