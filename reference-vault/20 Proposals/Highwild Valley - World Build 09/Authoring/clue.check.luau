-- Edit-only structural acceptance. Does not move the camera or trigger a puzzle.
assert(not game:GetService("RunService"):IsRunning() and workspace:GetAttribute("CCWorldHighwild") == 9)
local t = workspace["CC08 Deepwild"].temple.Rainbell
local p, h, relief = t.Pads, t["Night garden"], t["Orchard relief"]
assert(relief:GetAttribute("Edition") == 9 and not t:GetAttribute("Open"))
local stats = {
	parts = 0,
	solids = 0,
	lights = 0,
	carvings = 0,
	stamps = {},
	riddle = h["Carved clue"].Paint.Legend.Text,
	verse = h.Whisper.Paint.Legend.Text,
}
for _, v in t:GetDescendants() do
	if v:IsA("BasePart") then
		assert(v.Anchored)
		stats.parts += 1
		if v.CanCollide then
			stats.solids += 1
		end
		if v:IsDescendantOf(relief) then
			stats.carvings += 1
			assert(not (v.CanCollide or v.CanTouch or v.CanQuery), v.Name)
		end
	elseif v:IsA("Light") then
		stats.lights += 1
	elseif v:IsA("TextLabel") then
		local msg = string.lower(v.Text)
		assert(not (msg:find("step on") or msg:find("start") or msg:find("catch four") or msg:find(">")))
	end
end
assert(#p:GetChildren() == 8 and stats.lights == 5 and stats.carvings == 95)
assert(
	t.Gate.Left.CanCollide
		and t.Gate.Right.CanCollide
		and t.Gate.Left:GetAttribute("Delta") < 0
		and t.Gate.Right:GetAttribute("Delta") > 0
)
for i, n in { "Rain", "Root", "Bloom", "Heartstone" } do
	local pad = p[n]
	assert(pad.CanCollide and not pad.Seal.Paint.Enabled and pad.Seal.Transparency == 1)
	stats.stamps[n] = #relief[n]:GetChildren()
	assert(stats.stamps[n] >= 7)
	if i < 4 then
		local bolt = relief["Tongue" .. i]
		assert(#relief["Die" .. i]:GetChildren() == stats.stamps[n] and typeof(bolt:GetAttribute("Origin")) == "CFrame")
		assert(math.abs(bolt.Position.X - h["Chime" .. i].Position.X) < 0.01)
	end
	assert(relief.Runnels["Flow" .. i] and p["Wisp" .. i].Glint)
end
for _, s in { -1, 1 } do
	assert(typeof(relief["Leaf" .. s]:GetAttribute("Origin")) == "CFrame")
end
assert(typeof(relief.Heartstone["Sun die"]:GetAttribute("Origin")) == "CFrame")
assert(stats.riddle:find("Clouds") and stats.verse:find("sun"))
return stats
