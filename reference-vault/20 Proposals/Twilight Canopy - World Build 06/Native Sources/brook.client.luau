local tags=game:GetService("CollectionService")
local Run=game:GetService("RunService")
local origin={}
local function track(p)
 if p:IsA("BasePart") and p.Anchored and not p.CanCollide then origin[p]=p.CFrame end
end
for _,p in tags:GetTagged("CC06Brook") do track(p) end
tags:GetInstanceAddedSignal("CC06Brook"):Connect(track)
tags:GetInstanceRemovedSignal("CC06Brook"):Connect(function(p) origin[p]=nil end)
local age=0
Run.Heartbeat:Connect(function(dt)
 age+=dt;if age<1/20 then return end;age=0
 local eye=workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position
 if not eye or (eye-Vector3.new(218,2,54)).Magnitude>160 then return end
 local now=workspace:GetServerTimeNow()
 local reduced=workspace:GetAttribute("CCReducedMotion")==true
 for p,r in pairs(origin) do
  if reduced then p.CFrame=r;p.Transparency=.78
  else
   local u=(now/6.4+(p:GetAttribute("Phase") or .57))%1
   p.CFrame=r+Vector3.new(.17*math.sin(u*6.28),0,73-36*u-r.Z)
   p.Transparency=1-.49*math.sin(math.pi*u)
  end
 end
end)
