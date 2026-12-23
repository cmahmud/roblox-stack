-- Author once in the local 09 place. Only unify names on physical trail labels.
assert(
	workspace:GetAttribute("CCWorldHighwild") == 9
		and game.PlaceId == 0
		and game.GameId == 0
		and not game:GetService("RunService"):IsRunning()
)
local root = workspace["CC09 Highwild"]
local count = 0
local replacements = {
	["STAG LODGE"] = "HUSHPINE LODGE",
	["STAG"] = "HUSHPINE",
	["SNOW HAMLET"] = "LASTMILL",
	["BELLWETHER"] = "LASTMILL",
	["CASTLE GATE"] = "CROWNREST",
}
for _, tree in { root.waystones, root.rail } do
	for _, o in tree:GetDescendants() do
		if o:IsA("TextLabel") then
			local text = o.Text
			for old, new in replacements do
				text = string.gsub(text, old, new)
			end
			if text ~= o.Text then
				count += 1
				o.Text = text
			end
		end
	end
end
return { labels = count }
