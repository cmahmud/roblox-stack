-- Build 03 Studio Play, Client: read-only sample after weather and streaming settle.
local fx = assert(workspace:FindFirstChild("CCLocalWeather02"), "No weather client")
local a = assert(game.Lighting:FindFirstChildOfClass("Atmosphere"))
local state = fx:GetAttributes()
local sky = game.Players.LocalPlayer.PlayerGui.CCSkyHUD.Effects
local rain = fx["Local rain front"]["Slant rain"]
state.HUD = sky.Text
state.visible = sky.Visible
state.fits = sky.TextFits
state.actualHour = game.Lighting.ClockTime
state.haze = a.Haze
state.density = a.Density
state.rain = rain.Enabled
state.rate = rain.Rate
state.lens = fx["Signal sweep"]["Fresnel glow"].Enabled
state.sweep = fx["Signal sweep"]["Sea beam"].Enabled
state.water = workspace.Terrain.WaterWaveSize
state.waterHex = workspace.Terrain.WaterColor:ToHex()
state.reflectance = workspace.Terrain.WaterReflectance
state.sweepReach = fx["Signal sweep"]["Leeward edge"].Position.Magnitude
state.alt = workspace.CurrentCamera.CFrame.Position.Y
local function beamCount(parent)
	local n = 0
	for _, b in ipairs(parent:GetChildren()) do
		if b:IsA("Beam") and b.Enabled then
			n += 1
		end
	end
	return n
end
state.polar = beamCount(fx["Polar horizon"])
state.banks = beamCount(fx["Sea mist"])
state.practicals = 0
state.plumes = {}
for _, obj in ipairs(workspace:GetDescendants()) do
	if obj.Name == "CCWeatherPractical" and obj:IsA("PointLight") and obj.Enabled then
		state.practicals += 1
	end
	if obj.Name == "CCValleySpray" and obj:IsA("ParticleEmitter") and obj.Parent:IsA("BasePart") then
		table.insert(state.plumes, {
			enabled = obj.Enabled,
			rate = obj.Enabled and obj.Rate or 0,
			distance = (obj.Parent.Position - workspace.CurrentCamera.CFrame.Position).Magnitude,
		})
	end
end
state.clockCount = 0
for _, folder in ipairs(game.ReplicatedStorage:GetChildren()) do
	if folder.Name == "CCWeather02" then
		state.clockCount += 1
	end
end
return state
