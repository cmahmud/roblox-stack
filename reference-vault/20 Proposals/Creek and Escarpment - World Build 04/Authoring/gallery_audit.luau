-- Read-only, independent of players; does not replace the traversal test.
assert(workspace:GetAttribute("CCWorldBuild") == 4 and workspace:FindFirstChild("CCWorld04Gallery"))
local V = Vector3.new
local rp = RaycastParams.new()
rp.RespectCanCollide = true
local checks = 0
local issues = {}
local worst = 0
local function point(label, x, y, z)
	local floor = workspace:Raycast(V(x, y + 1.5, z), V(0, -4, 0), rp)
	local deviation = floor and math.abs(floor.Position.Y - y) or 9999
	local nextBlock = workspace:Raycast(V(x, y + 0.68, z), V(0, 4.72, 0), rp)
	worst = math.max(deviation, worst)
	if (deviation > 0.28 or nextBlock) and #issues < 12 then
		table.insert(
			issues,
			{
				route = label,
				x = x,
				y = y,
				z = z,
				floor = floor and floor.Instance.Name or "-",
				delta = deviation,
				block = nextBlock and nextBlock.Instance.Name or "-",
			}
		)
	end
	checks += 1
end
for _, s in { -1, 1 } do
	for k = 0, 66 do
		local z = -15.5 - k * 0.5
		local d = -16 - z
		local y = 1 + math.clamp(d, 0, 12) * (8 / 12) + math.clamp(d - 15, 0, 12) * (8 / 12)
		for _, off in { -1.25, 0, 1.25 } do
			point("Grass approach", 38 * s + off, y, z)
		end
	end
	for k = 0, 1 do
		for j = 1, 16 do
			point("Cut steps", 32.56 * s, 1 + 8 * k + j * 0.5, -16 - 15 * k - j * 0.75 + 0.375)
		end
	end
	for j = 0, 34 do
		for _, off in { -1, 0, 1 } do
			point("Village hall", 56 * s + off, 17, -49 - j * 0.5)
		end
	end
	for j = 0, 49 do
		point("Dry path below span", 14.75 * s, 1, -36 - j * 0.5)
	end
end
for k = -112, 112 do
	for _, off in { -1.25, 0, 1.25 } do
		point("Upper gallery", k * 0.5, 17, -49 + off)
	end
end
return { floorAndHeadroomChecks = checks, worstFloorDelta = worst, firstIssues = issues }
