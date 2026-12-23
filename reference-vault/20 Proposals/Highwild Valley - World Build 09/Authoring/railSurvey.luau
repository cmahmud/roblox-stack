-- Edit-only height probe on existing lake. Read only.
local p=RaycastParams.new()
p.FilterType=Enum.RaycastFilterType.Include
p.FilterDescendantsInstances={workspace.Terrain}
p.IgnoreWater=true
local rows={}
for z=80,260,4 do
 local r={}
 for x=-68,180,4 do
 local s=workspace:Raycast(Vector3.new(x,315,z),Vector3.new(0,-380,0),p)
 table.insert(r,s and math.round(s.Position.Y*10) or -999)
 end
 table.insert(rows,r)
end
return game:GetService("HttpService"):JSONEncode(rows)
