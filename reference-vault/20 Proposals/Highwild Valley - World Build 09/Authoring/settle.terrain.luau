-- Native-only terrain survey, no modification.
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = { workspace.Terrain }
local V = Vector3.new
local out = {}
for _, v in
	{ { "Hushpine Lodge", 384, 188, -502, 23, 20, -37 }, { "Lastmill", 94, 144, -570, 36, 27, -41 }, {
		"Crownrest",
		-142,
		184,
		-686,
		42,
		41,
		59,
	} }
do
	local t, x, y, z, u, d, road = table.unpack(v)
	local data = { min = 1e4, max = -1e4, count = 0 }
	local function sample(xx, zz)
		local hit = workspace:Raycast(V(x + xx, y + 24, z + zz), V(0, -40, 0), rp)
		if not hit then
			return nil
		end
		data.min = math.min(data.min, hit.Position.Y)
		data.max = math.max(data.max, hit.Position.Y)
		data.count += 1
		return hit.Position.Y
	end
	data.center = sample(0, 0)
	data.road = sample(0, road)
	for a = -u, u, 2 do
		for b = -d, d, 2 do
			sample(a, b)
		end
	end
	out[t] = data
end
return out
