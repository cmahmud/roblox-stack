-- Build 04 only: read-only terrain continuity / headroom check. Not avatar movement.
assert(workspace:GetAttribute("CCWorldBuild") == 4 and game.PlaceId == 0)
local V = Vector3.new
local params = RaycastParams.new()
params.IgnoreWater = true
params.RespectCanCollide = true
local land = workspace:FindFirstChild("CC04Land")
assert(land, "Land missing")
local stats = { samples = 0, failures = 0, examples = {}, routes = {}, hidden = 0, parts = 0, ladders = 0 }
for _, p in land:GetDescendants() do
	if p:IsA("BasePart") then
		stats.parts += 1
		if p.Transparency >= 0.95 and p.CanCollide then
			stats.hidden += 1
		end
		if p:IsA("TrussPart") and p.CanCollide then
			stats.ladders += 1
		end
	end
end
local function check(n, path)
	local failures = 0
	for i = 2, #path do
		local a, b = path[i - 1], path[i]
		local side = V(a.Z - b.Z, 0, b.X - a.X).Unit * 0.95
		local t = math.ceil((b - a).Magnitude)
		for j = 0, t do
			for k = -1, 1 do
				local at = a:Lerp(b, j / t) + side * k
				local foot = workspace:Raycast(at + V(0, 1.15, 0), V(0, -2.28, 0), params)
				local roof = workspace:Raycast((foot and foot.Position or at) + V(0, 0.16, 0), V(0, 5.04, 0), params)
				stats.samples += 1
				if not foot or roof then
					failures += 1
					stats.failures += 1
					if #stats.examples < 8 then
						table.insert(
							stats.examples,
							{ route = n, x = at.X, z = at.Z, issue = roof and roof.Instance.Name or "grade" }
						)
					end
				end
			end
		end
	end
	stats.routes[n] = failures
end
check("ford", { V(-19, 1, 3), V(19, 1, 3) })
check("east climb", { V(81, 1, 59), V(81, 17, -44), V(81, 17, -51), V(68, 17, -51) })
check(
	"west ridge",
	{ V(-106, 33, 12), V(-106, 33, -10), V(-94, 33, -10), V(-94, 33, -14), V(-94, 17, -47), V(-94, 17, -51), V(
		-69,
		17,
		-51
	) }
)
check("arch climb", { V(-54, 1, 82), V(-53, 1, 82), V(-28, 11, 82), V(28, 11, 82), V(53, 1, 82), V(54, 1, 82) })
check(
	"under high gallery",
	{ V(-15, 1, -31), V(-15, 1, -63), V(-11, 1, -70), V(-11, 1, -84), V(11, 1, -84), V(11, 1, -70), V(15, 1, -63), V(
		15,
		1,
		-31
	) }
)
return stats
