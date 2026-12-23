-- Companion to check_lane.edit.luau: distinguish conservative bounding-box touches
-- at the TrestleSteps wharf from actual swept hull intersections. Studio Edit, read only.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
assert(game.PlaceId == 0 and game.GameId == 0 and workspace:GetAttribute("CCWorldBuild") == 3)
local V = Vector3.new
local line = workspace["CC Expansion"].TidalLine
local boat = line.Greenfinch
local keel = assert(boat.PrimaryPart)
local out = {
	parts = 0,
	wedges = 0,
	radius = 0,
	halfWidth = 0,
	halfLength = 0,
	maxY = -math.huge,
	minY = math.huge,
	nearby = 0,
	broadphase = 0,
	unresolved = 0,
	checks = {},
	nearestTurn = math.huge,
	nearestStraight = math.huge,
}
local function corners(p, callback)
	local half = p.Size / 2
	for ix = -1, 1, 2 do
		for iy = -1, 1, 2 do
			for iz = -1, 1, 2 do
				callback(p.CFrame * V(ix * half.X, iy * half.Y, iz * half.Z))
			end
		end
	end
end
local function radius(x, z)
	return math.sqrt(x * x + z * z)
end
for _, p in ipairs(boat:GetDescendants()) do
	if p:IsA("BasePart") then
		out.parts += 1
		local isWedge = p:IsA("WedgePart")
		if isWedge then
			out.wedges += 1
		end
		local accepted = 0
		corners(p, function(world)
			-- Query the native surface, not a presumed orientation of the triangle.
			if isWedge and (p:GetClosestPointOnSurface(world) - world).Magnitude > 0.025 then
				return
			end
			accepted += 1
			local a = keel.CFrame:PointToObjectSpace(world)
			out.radius = math.max(out.radius, radius(a.X - 10.9, a.Z))
			out.halfWidth = math.max(out.halfWidth, math.abs(a.X))
			out.halfLength = math.max(out.halfLength, math.abs(a.Z))
			out.maxY = math.max(out.maxY, a.Y)
			out.minY = math.min(out.minY, a.Y)
		end)
		-- A triangular prism has six vertices; fail rather than silently losing one.
		assert(accepted == (isWedge and 6 or 8), p.Name .. " corner count " .. accepted)
	end
end
assert(out.parts > 0 and out.wedges > 0 and out.halfWidth < 5.5 and out.halfLength < 9.7 and out.radius < 19.1)
local overlaps = OverlapParams.new()
overlaps.RespectCanCollide = true
overlaps.FilterType = Enum.RaycastFilterType.Exclude
overlaps.FilterDescendantsInstances = { boat }
local function gap(lo, hi, lo2, hi2)
	return math.max(0, lo2 - hi, lo - hi2)
end
-- Cover all possible poses including bounds of the two straight segments.
-- Convexity means the greatest turning radius lies on a measured hull vertex
-- (conservative boxes are retained for cylinders). Each static solid is
-- overestimated by its world-aligned box. Positive separation guarantees no hit.
local range = CFrame.new(94.1, (out.maxY + out.minY) * 0.5, -29)
for _, p in ipairs(workspace:GetPartBoundsInBox(range, V(42, out.maxY - out.minY + 0.2, 54), overlaps)) do
	if p ~= workspace.Terrain and p.CanCollide then
		out.nearby += 1
		local x1, x2, z1, z2 = math.huge, -math.huge, math.huge, -math.huge
		corners(p, function(a)
			x1 = math.min(x1, a.X)
			x2 = math.max(x2, a.X)
			z1 = math.min(z1, a.Z)
			z2 = math.max(z2, a.Z)
		end)
		local radial = radius(gap(x1, x2, 94.1, 94.1), gap(z1, z2, -33, -33)) - out.radius
		local function alongside(x, dockZ)
			local xx = gap(x1, x2, x - out.halfWidth, x + out.halfWidth)
			local zz = gap(z1, z2, -33 - out.halfLength, dockZ + out.halfLength)
			return radius(xx, zz)
		end
		local straight = math.min(alongside(83.2, -15), alongside(105, -21))
		out.nearestStraight = math.min(straight, out.nearestStraight)
		out.nearestTurn = math.min(radial, out.nearestTurn)
		if radial <= 0 or straight <= 0 then
			out.unresolved += 1
		end
		-- Log colliders within the radius of the old square-corner probe.
		if radial + out.radius <= radius(10.9 + 5.47, 9.62) or straight <= 0 then
			out.broadphase += 1
			table.insert(
				out.checks,
				{ part = p:GetFullName(), x = p.Position.X, z = p.Position.Z, turn = radial, straight = straight }
			)
		end
	end
end
assert(out.nearby > 0, "Empty channel, no existing dock solids in view")
out.clear = out.unresolved == 0
return out
