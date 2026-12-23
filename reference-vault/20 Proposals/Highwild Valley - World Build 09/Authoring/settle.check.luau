-- Read-only Edit or Play geometry audit. Checks public approaches and clear headroom.
local floor = workspace["CC09 Highwild"].settle
local rp = RaycastParams.new()
rp.RespectCanCollide = true
local V = Vector3.new
local summary = { total = 0, solid = 0, errors = 0, routes = {}, lightCount = 0 }
for _, p in floor:GetDescendants() do
	if p:IsA("BasePart") then
		summary.total += 1
		if p.CanCollide then
			summary.solid += 1
		end
		if not p.Anchored or (p.CanCollide and p.Transparency >= 0.85) then
			summary.errors += 1
		end
	elseif p:IsA("PointLight") then
		summary.lightCount += 1
	end
end
local function trace(name, root, steps)
	local basis = floor[root]:GetAttribute("Foundation")
	local failures = {}
	local checked = 0
	local maxDelta = 0
	local highRise = 0
	local previous
	for index = 2, #steps do
		local a, b = steps[index - 1], steps[index]
		local dist = math.ceil((a - b).Magnitude)
		local shift = V(b.Z - a.Z, 0, a.X - b.X).Unit
		for i = 0, dist do
			local at = a:Lerp(b, i / dist)
			for _, l in { 0, 1.5, -1.5 } do
				local loc = basis * (at + shift * l)
				local hit = workspace:Raycast(loc + V(0, 2.11, 0), V(0, -4.1, 0), rp)
				local delta = hit and math.abs(hit.Position.Y - loc.Y) or 100
				maxDelta = math.max(maxDelta, delta)
				local blocked = hit and workspace:Raycast(hit.Position + V(0, 0.11, 0), V(0, 6.1, 0), rp)
				local rise = (l == 0 and previous and hit) and math.abs(hit.Position.Y - previous) or 0
				highRise = math.max(rise, highRise)
				if l == 0 and hit then
					previous = hit.Position.Y
				end
				if delta > 1.1 or blocked or rise > 1.15 then
					summary.errors += 1
					if #failures < 8 then
						table.insert(failures, {
							at = tostring(loc),
							floor = hit and hit.Instance.Name or "void",
							dy = delta,
							rise = rise,
							blocked = blocked and blocked.Instance.Name or "",
						})
					end
				end
				checked += 1
			end
		end
	end
	summary.routes[name] = { maxFloorError = maxDelta, stepChange = highRise, issues = failures, samples = checked }
end
trace("Inn", "Hushpine Lodge", { V(0, 0, 37), V(0, 0.4, 27), V(0, 2, 18), V(0, 2, -9) })
trace("Windmill", "Lastmill", { V(0, 0, 41), V(0, 0.16, 3), V(0, 0.7, -1), V(0, 0.7, -14) })
trace("Hall", "Crownrest", { V(0, 0, 59), V(0, 0.48, 47), V(0, 2, 36), V(0, 2, 20), V(4, 2, -8), V(4, 2.35, -18) })
trace(
	"Parapet",
	"Crownrest",
	{ V(0, 2, 19), V(-23, 2, 19), V(-23, 2, 16.5), V(-23, 16, -13.5), V(-23, 16, -18), V(-34, 16, -18), V(-34, 16, 16) }
)
return summary
