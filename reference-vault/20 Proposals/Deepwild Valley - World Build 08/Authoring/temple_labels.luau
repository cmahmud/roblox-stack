-- Edit-only, idempotent adjustment to printed stones and chime order.
assert(
	not game:GetService("RunService"):IsRunning()
		and game.PlaceId == 0
		and game.GameId == 0
		and workspace:GetAttribute("CCWorldDeepwild") == 8
)
local shrine = workspace["CC08 Deepwild"].temple.Rainbell
local targets = {}
for _, k in { "Rain", "Root", "Bloom", "Heartstone" } do
	local p = shrine.Pads[k]
	assert(p and p.Seal and p.Seal:FindFirstChild("Paint"))
	table.insert(targets, p)
end
local hall = shrine["Night garden"]
for _, p in targets do
	p.Seal.Size = Vector3.new(1.96, 0.062, p.Size.X - 0.83)
	p.Seal.CFrame = CFrame.new(p.Seal.Position) * CFrame.Angles(0, math.pi * 0.5, 0)
end
for i, x in { 102.15, 99, 95.85 } do
	local c = hall["Chime" .. i]
	c.CFrame = c.CFrame + Vector3.new(x - c.Position.X, 0, 0)
end
return { seals = #targets, first = hall.Chime1.Position.X, stamp = tostring(shrine.Pads.Rain.Seal.CFrame) }
