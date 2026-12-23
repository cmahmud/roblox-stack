local r=RaycastParams.new();r.FilterType=Enum.RaycastFilterType.Include;r.FilterDescendantsInstances={workspace.Terrain};r.IgnoreWater=true
local rows={}
for z=-758,-602,4 do
 local a={}
 for x=-642,-430,4 do
 local h=workspace:Raycast(Vector3.new(x,550,z),Vector3.new(0,-700,0),r)
 table.insert(a,math.floor((h and h.Position.Y or -99)+.5))
 end
 table.insert(rows,a)
end
return rows
