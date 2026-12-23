-- Tiny local chamber exposure correction. No geometry, shadows or script changes.
-- Preserve the existing pulse envelope: scale the colour of the emitters only, not the glass.
assert(
	game.PlaceId == 0
		and game.GameId == 0
		and workspace:GetAttribute("CCWorldDeepways") == 10
		and not game:GetService("RunService"):IsRunning()
)
local depth = workspace["CC10 Deepways"].depth
local sets = { geode = {}, chain = {}, span = {}, bank = {} }
local function stage(tag, light, originalRange, originalPower, newRange, newPower, tint)
	assert(
		not light.Shadows
			and math.abs(light.Range - originalRange) < 0.01
			and math.abs(light.Brightness - originalPower) < 0.01,
		"Changed or already tuned light: " .. tag
	)
	table.insert(sets[tag], { light, newRange, newPower, tint })
end
for _, q in depth:GetDescendants() do
	if q:IsA("PointLight") and q.Parent:IsA("BasePart") then
		local p = q.Parent
		local r = p.Position
		if r.X > 280 and r.X < 407 and r.Z > -732 and r.Z < -605 and r.Y < 25 then
			if p.Name == "Luminous inclusion" and p:IsDescendantOf(depth["The Moonhollow geode"]) then
				stage("geode", q, 29, 1.52, 23.5, 1.52, 0.765)
			elseif p.Name == "Veil glass" then
				stage("chain", q, 35, 2.16, 31, 1.27)
			end
		elseif p:IsDescendantOf(depth["The slow furnace"]) then
			if p.Name == "Guide ember" then
				stage("span", q, 15, 1.36, 26, 1.97)
			elseif p.Name == "Magma vein" then
				stage("bank", q, 29, 2.3, 35, 2.3)
			end
		end
	end
end
local counts = { geode = 10, chain = 4, span = 8, bank = 6 }
for k, n in counts do
	assert(#sets[k] == n, "Expected " .. n .. " for " .. k .. ", saw " .. #sets[k])
end
for _, entries in sets do
	for _, entry in entries do
		local light, range, power, tint = table.unpack(entry)
		light.Range = range
		light.Brightness = power
		if tint then
			light.Color = light.Parent.Color:Lerp(Color3.new(), 1 - tint)
		end
	end
end
return counts
