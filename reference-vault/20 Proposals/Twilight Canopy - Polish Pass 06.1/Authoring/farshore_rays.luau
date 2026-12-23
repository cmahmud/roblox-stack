local W,T=workspace,workspace.Terrain
local r=RaycastParams.new();r.FilterType=Enum.RaycastFilterType.Include;r.FilterDescendantsInstances={T};r.IgnoreWater=true
local res={}
for _,p in {{72,260},{72,265},{78,262},{105,259},{105,266},{108,269},{123,244}} do
 local h=W:Raycast(Vector3.new(p[1],90,p[2]),Vector3.new(0,-110,0),r)
 table.insert(res,{x=p[1],z=p[2],height=h and h.Position.Y or -40})
end
return res
