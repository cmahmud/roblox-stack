-- Re-seat a single decorative timber doorway as a rigid assembly.
-- First identify every component on the frozen Edit copy, validate both contact
-- points, then move once. New installs from depth.luau already include the shift.
assert(
	game.PlaceId == 0
		and game.GameId == 0
		and workspace:GetAttribute("CCWorldDeepways") == 10
		and not game:GetService("RunService"):IsRunning()
)
local m = workspace["CC10 Deepways"].depth["Pickman's alley"]
local v = Vector3.new
local offset = v(-0.71247, 0, -9.97459)
local row = {
	{ "Raked post", -396.8507, 13.3314, -585.23 },
	{ "Mortised shoe", -396.5415, 8.3125, -585.2521 },
	{ "Diagonal knee", -398.8357, 17.3403, -585.0883 },
	{ "Cast shoulder", -397.0901, 18.4103, -585.213 },
	{ "Raked post", -411.3937, 13.3223, -584.1911 },
	{ "Mortised shoe", -411.7029, 8.2944, -584.169 },
	{ "Diagonal knee", -409.4087, 17.3403, -584.3329 },
	{ "Cast shoulder", -411.1543, 18.4103, -584.2082 },
	{ "Crown beam", -404.1222, 19.1403, -584.7106 },
	{ "Miner's lantern", -404.1222, 17.7303, -584.7106 },
	{ "Smoke bell", -404.1222, 18.3103, -584.7106 },
}
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { workspace.Terrain }
local picked = {}
local floors = {}
for i, r in row do
	local target = v(r[2], r[3], r[4])
	for _, p in m:GetChildren() do
		if p.Name == r[1] and (p.Position - target).Magnitude < 0.02 then
			assert(p.Anchored and not p.CanCollide and not picked[i], "Assembly changed")
			picked[i] = p
			if p.Name == "Mortised shoe" then
				local hit = workspace:Raycast(p.Position + offset + v(0, 4, 0), v(0, -8, 0), params)
				assert(hit and math.abs(hit.Position.Y - p.Position.Y) < 0.94, "Missing sill")
				table.insert(floors, hit.Position.Y)
			end
		end
	end
	assert(picked[i], "Previous support not present " .. i)
end
for _, p in picked do
	p.CFrame += offset
end
return { moved = #picked, shoeFloors = floors, post = tostring(picked[5].Position), nonSolid = true }
