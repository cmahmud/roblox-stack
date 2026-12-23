-- Studio Play on local client only. QA warp to each independent foot once, walk the full access path.
assert(
	workspace:GetAttribute("CCWorldHighwild") == 9
		and game.GameId == 0
		and game.PlaceId == 0
		and game:GetService("RunService"):IsRunning()
)
local V = Vector3.new
local lines = workspace["CC09 Highwild"].rail
local function deck(n, k)
	return lines[n]:GetAttribute(k)
end
local function land(n, k)
	return deck(n, k) * V(0, 0, 9.65)
end
local function stair(n, k, sign)
	local f = deck(n, k)
	return { land(n, k), f * V(sign * 7.4, 0, 9.65), f * V(sign * 21.4, -12, 9.65) }
end
local v = V(0, 0.08, 0)
local lobby = V(304.8, 202.08, -529)
local hamlet = V(146, 158.08, -614.4)
local paths = {
	glass = stair("Summit", "From", 1),
	castle = stair("Castle", "To", -1),
	eastCaldera = stair("Caldera", "From", -1),
	westCaldera = stair("Caldera", "To", 1),
	lodge = { land("Summit", "To") + v, lobby, V(303.1, 202.08, -541.5), land("Pass", "From") + v },
	lodgeExit = { lobby, lobby + V(4, 0, 0), lobby + V(18, -12.08, 0) },
	snow = { land("Pass", "To") + v, hamlet, land("Castle", "From") + v },
	snowExit = { hamlet, hamlet + V(0, 0, 3.93), hamlet + V(0, -12.08, 17.93) },
	fern = { land("Scenic", "From"), land("Scenic", "From") + V(-3, 0.025, 0.48), V(-48.15, 5.58, 135), V(
		-56.5,
		3.73,
		135
	) },
	cedar = {
		land("Scenic", "To"),
		land("Scenic", "To") + V(-0.22, 0.025, 0.78),
		V(24.6, 17.56, 235.68),
		V(24.6, 17.56, 241.55),
		V(24.6, 14.56, 247.8),
	},
}

local char = assert(game:GetService("Players").LocalPlayer.Character)
local h = assert(char.Humanoid)
local root = assert(char.HumanoidRootPart)
local result = { done = false, routes = {}, succeeded = 0 }
local function flush()
	workspace:SetAttribute("HighwildAccess", game:GetService("HttpService"):JSONEncode(result))
end
local function here(p)
	return (root.Position - p - V(0, 3, 0)).Magnitude
end
local function run()
	for _, name in
		{ "glass", "lodgeExit", "snowExit", "castle", "eastCaldera", "westCaldera", "fern", "cedar", "lodge", "snow" }
	do
		local path = paths[name]
		local info = { start = tostring(path[#path]), legs = {} }
		result.routes[name] = info
		char:PivotTo(CFrame.new(path[#path] + V(0, 3.16, 0)))
		task.wait(0.36)
		for i = #path - 1, 1, -1 do
			local target = path[i]
			local deadline = os.clock() + 4.4
			h:MoveTo(target)
			repeat
				task.wait(0.075)
			until here(target) < 1.68 or os.clock() >= deadline or h.Health <= 0
			if i == 1 then
				task.wait(0.12)
			end
			table.insert(
				info.legs,
				{ distance = here(target), position = tostring(root.Position), floor = h.FloorMaterial.Name }
			)
			if here(target) > 2.6 or h.Health <= 0 then
				info.fail = i
				break
			end
		end
		if not info.fail then
			result.succeeded += 1
		end
		flush()
	end
	result.done = true
end
flush()
task.spawn(function()
	local ok, msg = pcall(run)
	if not ok then
		result.error = tostring(msg)
	end
	flush()
end)
return { started = true }
