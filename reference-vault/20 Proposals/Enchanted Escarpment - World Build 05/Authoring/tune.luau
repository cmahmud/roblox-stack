local land=workspace.CC04Land
for _,f in land:GetChildren() do
 local prefix=f.Name:sub(1,2)
 if prefix=="05" or prefix=="07" then
  for _,p in f:GetChildren() do
   if p:IsA("BasePart") and p.Position.X< -69 and p.Position.Z>=-66 and p.Position.Z<=45 then p:Destroy() end
  end
 end
end
local l=game:GetService("Lighting")
l.ClockTime=15.1; l.Brightness=2.15; l.ExposureCompensation=0.05
local a=l:FindFirstChildOfClass("Atmosphere"); if a then a.Color=Color3.fromRGB(214,221,208);a.Decay=Color3.fromRGB(129,118,126);a.Density=.22;a.Haze=1.0 end
local cam=workspace.CurrentCamera;cam.CameraType=Enum.CameraType.Scriptable
cam.CFrame=CFrame.lookAt(Vector3.new(300,243,310),Vector3.new(-4,16,-43))
local s=game:GetService("StarterPlayer").StarterPlayerScripts
for _,o in s:GetChildren() do
 if o:IsA("LocalScript") and string.find(o.Source,'CCWorld04Mill',1,true) then o.Source=o.Source:gsub('~= 4','~= 5',1) end
end
return true

