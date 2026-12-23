-- Noncommercial, positional play of documented Creator Store partner audio.
-- IDs listed in the accompanying source record; no uploads/caption/API calls.
local W = workspace
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local L = game:GetService("Lighting")
local player = Players.LocalPlayer
local ids = {
	waterfall = "rbxassetid://9120549564",
	fire = "rbxassetid://9112780462",
	birds = "rbxassetid://9114345047",
	timber = "rbxassetid://9120835880",
}
local SoundFolder = Instance.new("Folder", W)
SoundFolder.Name = "CC07 Verified shop ambience"
local voices = {}
local function emit(name, key, at, gain, far, close, repeatIt)
	local q = Instance.new("Part")
	q.Name = name
	q.Size = Vector3.new(0.2, 0.2, 0.2)
	q.Transparency = 1
	q.Anchored = true
	q.CanCollide = false
	q.CanTouch = false
	q.CanQuery = false
	q.CastShadow = false
	q.Position = at
	q.Parent = SoundFolder
	local s = Instance.new("Sound")
	s.Name = "Local Voice"
	s.SoundId = ids[key]
	s.Volume = 0
	s.Looped = repeatIt
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMaxDistance = far
	s.RollOffMinDistance = close
	s.Parent = q
	table.insert(
		voices,
		{ sound = s, label = q, at = at, gain = gain, far = far, kind = key, last = -1000, everStarted = false }
	)
end
local V = Vector3.new
emit("Falls - low rush", "waterfall", V(0, 4, -196), 0.19, 140, 25, true)
emit("Falls - high source", "waterfall", V(8, 26, -181), 0.10, 91, 17, true)
emit("Red Hart crackle", "fire", V(150, 26, 348), 0.20, 48, 7.5, true)
emit("Canopy dawn birds", "birds", V(-15, 27, 330), 0.125, 92, 13, true)
emit("Rainshadow birds", "birds", V(-179, 23, 357), 0.10, 83, 12, true)
emit("Oldbound span creak", "timber", V(0, 46.5, 356), 0.22, 48, 6, false)
local age = 0
Run.Heartbeat:Connect(function(dt)
	age += dt
	if age < 0.13 then
		return
	end
	local step = age
	age = 0
	local cam = W.CurrentCamera
	if not cam then
		return
	end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local eye = cam.CFrame.Position
	local t = W:GetServerTimeNow()
	local hour = L.ClockTime
	local rain = W:FindFirstChild("CC07 local light drizzle")
	local shower = rain and rain:GetAttribute("RainStrength") or 0
	local covered = rain and rain:GetAttribute("Sheltered")
	for _, a in ipairs(voices) do
		local s = a.sound
		local d = (eye - a.at).Magnitude
		local gain = a.gain
		if a.kind == "birds" then
			local light = math.clamp((hour - 5) / 2.7, 0, 1) * math.clamp((20.8 - hour) / 3, 0, 1)
			gain *= (0.17 + 0.83 * light) * (1 - shower * 0.74) * (covered and 0.54 or 1)
		end
		if a.kind == "timber" then
			local near = root
				and math.abs(root.Position.Y - 50) < 4.5
				and math.abs(root.Position.X) < 25
				and math.abs(root.Position.Z - (356 + root.Position.X * 0.25)) < 3.9
			if near and root.AssemblyLinearVelocity.Magnitude > 1.35 and t - a.last > 11.6 then
				a.last = t
				if s.IsLoaded then
					s.TimePosition = 0
				end
				s.Volume = gain
				s:Play()
			end
		else
			local active = d < a.far + 13
			if active and not s.Playing then
				s:Play()
			end
			if s.IsLoaded and not a.everStarted then
				a.everStarted = true
				local offset = if a.at.Z > 340 then 7.8 elseif a.kind == "waterfall" and a.at.Y > 8 then 5.8 else 2.2
				s.TimePosition = math.min(offset, math.max(0, s.TimeLength - 0.3))
			end
			local target = active and gain * math.clamp((a.far + 4 - d) / math.max(4, a.far * 0.20), 0, 1) or 0
			s.Volume += (target - s.Volume) * (1 - math.exp(-step * 2.7))
			if not active and s.Volume < 0.004 and s.Playing then
				s:Stop()
			end
		end
		a.label:SetAttribute("Loaded", s.IsLoaded)
		a.label:SetAttribute("Playing", s.Playing)
	end
end)
