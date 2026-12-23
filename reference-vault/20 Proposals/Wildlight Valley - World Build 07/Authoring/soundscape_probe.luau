-- Client execution only. Call during play, while looking across the valley.
local f = workspace:FindFirstChild("CC07 Soundscape")
if not f then
	return { error = "CC07 Soundscape not present on this client" }
end
local result = { stats = f:GetAttributes(), emitters = {} }
for _, s in f:GetDescendants() do
	if s:IsA("Sound") then
		local key = s.Parent.Name .. "/" .. s.Name
		result.emitters[key] = {
			loaded = s.IsLoaded,
			playing = s.IsPlaying,
			at = s.TimePosition,
			volume = s.Volume,
			length = s.TimeLength,
			stock = s.SoundId,
		}
	end
end
task.wait(0.33)
for _, s in f:GetDescendants() do
	if s:IsA("Sound") then
		local row = result.emitters[s.Parent.Name .. "/" .. s.Name]
		row.later = s.TimePosition
		row.moved = row.playing and row.later > row.at
	end
end
return result
