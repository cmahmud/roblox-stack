local T,W=workspace.Terrain,workspace
local V,C,P,M=Vector3.new,CFrame.new,Color3.fromRGB,Enum.Material
local L=game:GetService("Lighting")
L.ClockTime=17.72; L.Brightness=2.18; L.ExposureCompensation=.32
L.Ambient=P(133,113,151);L.OutdoorAmbient=P(155,143,168)
local atmos=L:FindFirstChildOfClass("Atmosphere")
if atmos then atmos.Color=P(213,185,222);atmos.Decay=P(111,104,151);atmos.Haze=1.18 end
-- No ice in Twilight Canopy: mute residual inherited snow without replacing saved Build 05.
T:ReplaceMaterial(Region3.new(V(-208,68,-240),V(208,304,-88)),4,M.Snow,M.Sandstone)
for _,g in {W:FindFirstChild("CCWorld04EastHall"),W:FindFirstChild("CCWorld04LowerVillage")} do
 if g then
  for _,p in g:GetDescendants() do
   if p:IsA("BasePart") and p.Material==M.Neon and p.Color.R>.7 then
    p.Color=p.Color:Lerp(P(181,139,99),.37)
   end
  end
 end
end
return {dusk=L.ClockTime,solidSpace="local file only"}
