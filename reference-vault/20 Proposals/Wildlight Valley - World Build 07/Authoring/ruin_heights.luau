local p=RaycastParams.new()
p.FilterType=Enum.RaycastFilterType.Include;p.FilterDescendantsInstances={workspace.Terrain};p.IgnoreWater=true
local records={}
for z=280,336,8 do
 local v={}
 for x=-228,-156,6 do
  local hit=workspace:Raycast(Vector3.new(x,230,z),Vector3.new(0,-245,0),p)
  table.insert(v,{x,hit and math.floor(hit.Position.Y*10+.5)/10 or -99})
 end
 records[tostring(z)]=v
end
return records
