assert(workspace:GetAttribute("CCWorldBuild")==3 and game.PlaceId==0 and not game:GetService("RunService"):IsRunning())
local t=workspace.Terrain
t.WaterColor=Color3.fromHex("0F6368")
t.WaterReflectance=.24
t.WaterTransparency=.32
t.WaterWaveSize=.072
t.WaterWaveSpeed=8
return {scope="Build 03 saved lake surface",water=t.WaterColor:ToHex()}
