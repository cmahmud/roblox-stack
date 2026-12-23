assert(workspace:GetAttribute("CCWorldBuild")==4 and game.PlaceId==0 and not game:GetService("RunService"):IsRunning())
local l=game:GetService("Lighting")
l.ClockTime=15.35;l.GeographicLatitude=36;l.Brightness=2.1;l.ExposureCompensation=.02;l.GlobalShadows=true
l.Ambient=Color3.fromRGB(111,103,98);l.OutdoorAmbient=Color3.fromRGB(144,136,121);l.EnvironmentDiffuseScale=.22;l.EnvironmentSpecularScale=.28
local a=Instance.new("Atmosphere");a.Name="Creek warm-air depth";a.Density=.20;a.Offset=.13;a.Color=Color3.fromRGB(222,220,205);a.Decay=Color3.fromRGB(132,123,111);a.Haze=.90;a.Glare=0;a.Parent=l
local t=workspace.Terrain;t.WaterColor=Color3.fromRGB(39,107,104);t.WaterTransparency=.32;t.WaterReflectance=.29;t.WaterWaveSize=.073;t.WaterWaveSpeed=8
return {season="Warm terrace daylight",air="subtle neutral warm",water="narrow creek palette"}
