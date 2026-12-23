-- Seat both rows against the existing floors; no new parts.
return function(parent)
	assert(game.PlaceId == 0 and game.GameId == 0 and not game:GetService("RunService"):IsRunning())
	local inn = workspace["CC06 Twilight"].lodge
	local porch = assert(inn:FindFirstChild("Runners", true))
	local well = assert(inn:FindFirstChild("Laid cobble", true))
	assert(
		porch.Anchored
			and well.Anchored
			and math.abs(porch.Position.Y - 24.3) < 0.002
			and math.abs(well.Position.Y - 24.48) < 0.002
	)
	-- Offset above rather than below the hall so all four bottom billets and both feet are bedded.
	porch.Size = Vector3.new(40, 0.69, 11.5)
	well.Size = Vector3.new(0.354, 14.86, 14.86)
	local seats = 0
	for _, p in workspace.CCWorld04EastHall:GetChildren() do
		if p.Name == "Interior laid ashlar" and p:IsA("Part") and not p.CanCollide and p.Anchored then
			p.Size = Vector3.new(3.2, 0.061, 3.2)
			p.Position = Vector3.new(p.Position.X, 1.561, p.Position.Z)
			seats += 1
		end
	end
	return { porchTop = porch.Position.Y + 0.345, cobbleTop = well.Position.Y + 0.177, ashlar = seats }
end
