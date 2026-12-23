local W = workspace
local root = W["CC09 Highwild"]
local r = {
	v = W:GetAttribute("CCWorldHighwild"),
	place = game.PlaceId,
	game = game.GameId,
	parts = 0,
	hidden = 0,
	groups = {},
	newSeats = 0,
	lineCount = 0,
}
for _, o in W:GetDescendants() do
	if o:IsA("BasePart") and o ~= W.Terrain then
		r.parts += 1
		if o.CanCollide and o.Transparency >= 0.95 then
			r.hidden += 1
		end
	end
end
for _, m in root:GetChildren() do
	local n = { parts = 0, colliders = 0 }
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			n.parts += 1
			if p.CanCollide then
				n.colliders += 1
			end
		end
		if p:IsA("Seat") then
			r.newSeats += 1
		end
	end
	r.groups[m.Name] = n
end
for _, m in game:GetService("CollectionService"):GetTagged("CC08TransitLine") do
	if m:IsDescendantOf(W) then
		r.lineCount += 1
	end
end
return r
