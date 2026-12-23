local p=RaycastParams.new()
p.FilterType=Enum.RaycastFilterType.Include
p.FilterDescendantsInstances={workspace.Terrain}
local a={}
for _,xy in {{74,124},{74,155},{74,191},{50,109},{122,130},{72,95},{74,230}} do
 local hit=workspace:Raycast(Vector3.new(xy[1],90,xy[2]),Vector3.new(0,-120,0),p)
 table.insert(a,{x=xy[1],z=xy[2],hit=hit and hit.Position.Y,mat=hit and hit.Material.Name})
end
return {readings=a, place=workspace:GetAttribute("CCWorldDeepwild"),old=workspace:GetAttribute("CCWorldWildlight")}
