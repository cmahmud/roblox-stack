return function(parent)
	local L = game:GetService("Lighting")
	local T = workspace.Terrain
	local P = Color3.fromRGB
	L.ClockTime = 17.50
	L.Brightness = 2.53
	L.ExposureCompensation = 0.43
	L.Ambient = P(156, 137, 163)
	L.OutdoorAmbient = P(166, 155, 179)
	L.EnvironmentDiffuseScale = 0.35
	L.EnvironmentSpecularScale = 0.29
	L.GlobalShadows = true
	local a = L:FindFirstChildOfClass("Atmosphere")
	if not a then
		a = Instance.new("Atmosphere", L)
	end
	a.Color = P(216, 193, 218)
	a.Decay = P(121, 115, 156)
	a.Density = 0.205
	a.Offset = 0.12
	a.Haze = 0.88
	a.Glare = 0.025
	local sky = L:FindFirstChildOfClass("Sky")
	if not sky then
		sky = Instance.new("Sky", L)
	end
	sky.StarCount = 2320
	sky.SunAngularSize = 12
	sky.MoonAngularSize = 10
	local c = T:FindFirstChildOfClass("Clouds")
	if not c then
		c = Instance.new("Clouds", T)
	end
	c.Name = "Wildlight high cloud veil"
	c.Cover = 0.42
	c.Density = 0.39
	c.Color = P(229, 212, 219)
	c.Enabled = true
	T.WaterReflectance = .35
	T.WaterTransparency = .46
	T.WaterWaveSize = 0.135
	T.WaterWaveSpeed = 10
	T.WaterColor = P(47, 110, 119)
	return { clock = L.ClockTime, waterReflectance = T.WaterReflectance, cloudCover = c.Cover, cloudDensity = c.Density }
end
