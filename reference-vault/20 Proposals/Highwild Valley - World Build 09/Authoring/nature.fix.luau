-- Highwild-only Edit correction. Match the revised authoring dimensions without
-- regenerating any seeded stands or touching the footprint, upper crown, or weather.
assert(
	game.PlaceId == 0
		and game.GameId == 0
		and not game:GetService("RunService"):IsRunning()
		and workspace:GetAttribute("CCWorldHighwild") == 9
)
local g = workspace["CC09 Highwild"].nature["Fir line"]
local updates = {}
local trees, matched, already = 0, 0, 0
for _, m in g:GetChildren() do
	local trunk = m:FindFirstChild("Serrated cedar")
	if trunk then
		local s = trunk.Size.X / 2.25
		local count, caps = 0, 0
		trees += 1
		for _, p in m:GetChildren() do
			if p.Name == "Evergreen skirt" then
				assert(
					p:IsA("Part")
						and p.Shape == Enum.PartType.Wedge
						and p.Anchored
						and not p.CanCollide
						and not p.CanQuery
						and not p.CanTouch
				)
				local size = p.Size
				assert(math.abs(size.Z / s - 8.75) < 0.001 and math.abs(size.X / s - 10.85) < 0.001)
				count += 1
				matched += 1
				if math.abs(size.Y / s - 9.75) < 0.001 then
					already += 1
				else
					assert(math.abs(size.Y / s - 13) < 0.001, "Unexpected lower tier; no edits made")
					local h = 9.75 * s
					table.insert(
						updates,
						{
							p,
							Vector3.new(size.X, h, size.Z),
							p.CFrame - Vector3.yAxis * ((size.Y - h) / 2),
							p.Position - Vector3.yAxis * (size.Y / 2),
						}
					)
				end
			elseif p.Name == "Wind pennon" then
				assert(math.abs(p.Size.Y / s - 15) < 0.001 and p:GetAttribute("WindRoot"))
				caps += 1
			end
		end
		assert(count == 2 and caps == 2, "Not a paired crown")
	end
end
assert(trees == 79 and matched == 158, "World has changed. Don't regenerate.")
local err = 0
for _, q in updates do
	local p = q[1]
	p.Size = q[2]
	p.CFrame = q[3]
	err = math.max(err, (p.Position - Vector3.yAxis * (p.Size.Y * 0.5) - q[4]).Magnitude)
end
return { trees = trees, corrected = #updates, already = already, footprintError = err }
