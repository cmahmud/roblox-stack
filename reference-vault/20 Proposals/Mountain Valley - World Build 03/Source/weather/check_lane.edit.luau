-- Build 03 Studio Edit only. Geometry query, no writes or playtest start.
-- Not a multiplayer boarding, avatar locomotion or artist sign-off.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
assert(game.PlaceId == 0 and game.GameId == 0 and workspace:GetAttribute("CCWorldBuild") == 3)
local W, T, V = workspace, workspace.Terrain, Vector3.new
local line = assert(W["CC Expansion"]:FindFirstChild("TidalLine"))
local boat = assert(line:FindFirstChild("Greenfinch"))
local keel = assert(boat.PrimaryPart)
assert(keel.Name == "KeelRoot" and keel.Anchored)
for i = 1, 4 do
	assert(boat["Seat" .. i]:IsA("Seat") and not boat["Seat" .. i].Disabled)
end
local out = {
	sampledPoses = 0,
	waterRays = 0,
	missingWater = 0,
	shallow = 0,
	waterMinY = math.huge,
	waterMaxY = -math.huge,
	blockers = 0,
	landings = {},
	fogRays = 0,
	fogOffWater = 0,
	examples = {},
}
local function note(tag, pos)
	if #out.examples < 6 then
		table.insert(out.examples, string.format("%s @ %.2f,%.2f", tag, pos.X, pos.Z))
	end
end
local function onlyTerrain(omit)
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Include
	p.FilterDescendantsInstances = { T }
	p.IgnoreWater = omit
	return p
end
local top, bottom = onlyTerrain(false), onlyTerrain(true)
local solids = OverlapParams.new()
solids.FilterType = Enum.RaycastFilterType.Exclude
solids.FilterDescendantsInstances = { boat }
solids.RespectCanCollide = true
-- Match the existing Greenfinch rail exactly (CCTravelServer.track).
local function pose(f)
	local r = 10.9
	local arc = math.pi * r
	local d = (18 + arc + 12) * f * f * (3 - 2 * f)
	local x, z, angle
	if d < 18 then
		x = 83.2
		z = -15 - d
		angle = 0
	elseif d < 18 + arc then
		angle = (d - 18) / r
		x = 94.1 - r * math.cos(angle)
		z = -33 - r * math.sin(angle)
	else
		x = 105
		z = -33 + (d - 18 - arc)
		angle = math.pi
	end
	return CFrame.new(x, 0, z) * CFrame.Angles(0, -angle, 0)
end
local function water(pos)
	local hit = W:Raycast(pos, V(0, -14, 0), top)
	return hit and hit.Material == Enum.Material.Water and hit.Position.Y
end
local offsets = { V(0, 9, 0) }
for _, sign in ipairs({ -1, 1 }) do
	for _, x in ipairs({ -3.19, 0, 3.19 }) do
		table.insert(offsets, V(x, 9, sign * 9.61))
	end
	for _, z in ipairs({ -6.9, 0, 6.9 }) do
		table.insert(offsets, V(sign * 5.34, 9, z))
	end
end
local seen = {}
for i = 0, 128 do
	local cf = pose(i / 128)
	out.sampledPoses += 1
	for _, v in ipairs(offsets) do
		local p = cf * v
		out.waterRays += 1
		local y = water(p)
		if not y then
			out.missingWater += 1
			note("no surface", p)
		else
			out.waterMinY = math.min(y, out.waterMinY)
			out.waterMaxY = math.max(y, out.waterMaxY)
		end
		-- Last solid point is 0.3 below the submerged keel at Y=-2.30.
		if W:Raycast(p, V(0, -11.60, 0), bottom) then
			out.shallow += 1
			note("terrain", p)
		end
	end
	-- Conservative box includes bows, fenders and pennant.
	for _, p in ipairs(W:GetPartBoundsInBox(cf * CFrame.new(0, 3.15, 0), V(10.94, 10.9, 19.24), solids)) do
		if p ~= T and p.CanCollide and not seen[p] then
			seen[p] = true
			out.blockers += 1
			note("broadphase " .. p:GetFullName(), p.Position)
		end
	end
end
if out.waterMinY == math.huge then
	out.waterMinY = nil
	out.waterMaxY = nil
end
-- Four candidate disembarkation offsets per stop, with one typical avatar.
local walk = RaycastParams.new()
walk.RespectCanCollide = true
walk.FilterDescendantsInstances = { boat }
local function ground(p)
	local r = W:Raycast(p + V(0, 3, 0), V(0, -12, 0), walk)
	if not r or r.Normal.Y < 0.82 or r.Material == Enum.Material.Water then
		return
	end
	if r.Instance ~= T and not (r.Instance.CanCollide and r.Instance.Anchored) then
		return
	end
	if math.abs(r.Position.Y - p.Y) > 8 then
		return
	end
	return r.Position.Y
end
local function dry(p)
	local y = ground(p)
	if not y then
		return false
	end
	for _, x in ipairs({ -0.75, 0.75 }) do
		for _, z in ipairs({ -0.75, 0.75 }) do
			local h = ground(p + V(x, 0, z))
			if not h or math.abs(y - h) > 0.45 then
				return false
			end
		end
	end
	local b = CFrame.new(p.X, y + 5.25 / 2 + 0.18, p.Z)
	for _, o in ipairs(W:GetPartBoundsInBox(b, V(2.65, 5.25, 2.65), solids)) do
		if o ~= T and o.CanCollide then
			return false
		end
	end
	return true
end
for name, row in pairs({ PierExit = -3.45, CrossingExit = 3.45 }) do
	local marker = assert(line:FindFirstChild(name, true))
	local count = 0
	for _, x in ipairs({ 0, row }) do
		for _, z in ipairs({ -1.65, 1.65 }) do
			local p = marker.Position + V(x, 0, z)
			if marker:GetAttribute("CCBlockLanding") ~= true and dry(p) then
				count += 1
			else
				note(name .. " blocked", p)
			end
		end
	end
	out.landings[name] = count
end
-- Fog banks: make sure authored center lines and drift extremes still sit over water.
for _, bank in ipairs({ { V(69, 9, -76), V(105, 9, -88) }, { V(103, 9, -104), V(164, 9, -102) } }) do
	for i = 0, 12 do
		for _, dx in ipairs({ -2.1, 2.1 }) do
			for _, dz in ipairs({ -1.45, 1.45 }) do
				local p = bank[1]:Lerp(bank[2], i / 12) + V(dx, 0, dz)
				out.fogRays += 1
				if not water(p) then
					out.fogOffWater += 1
					note("fog off lake", p)
				end
			end
		end
	end
end
out.clear = out.missingWater == 0
	and out.shallow == 0
	and out.blockers == 0
	and out.landings.PierExit == 4
	and out.landings.CrossingExit == 4
	and out.fogOffWater == 0
return out
