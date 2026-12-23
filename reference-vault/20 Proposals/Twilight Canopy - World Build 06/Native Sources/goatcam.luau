local h=assert(workspace:FindFirstChild("CC06Goatherd",true))
local c=workspace.CurrentCamera
local q=h.Alder.Torso.Withers.CFrame
local spots={Vector3.new(7,4,-8),Vector3.new(-7,4,-8),Vector3.new(-8,3.1,4),Vector3.new(2,5,-10)}
local opt
local r=RaycastParams.new();r.FilterDescendantsInstances={workspace.Terrain};r.FilterType=Enum.RaycastFilterType.Include;r.IgnoreWater=true
for _,o in ipairs(spots) do
 local at=q:PointToWorldSpace(o)
 local hit=workspace:Raycast(Vector3.new(at.X,100,at.Z),Vector3.new(0,-126,0),r)
 if hit then at=Vector3.new(at.X,math.max(at.Y,hit.Position.Y+4.2),at.Z) end
 local line=workspace:Raycast(at,q.Position-at,r)
 if not line then opt=at;break end
end
opt=opt or q.Position+Vector3.new(0,9,8)
c.CameraType=Enum.CameraType.Scriptable;c.FieldOfView=58
c.CFrame=CFrame.lookAt(opt,q.Position+Vector3.new(0,.55,0))
return {from=tostring(opt),to=tostring(q.Position)}
