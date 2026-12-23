local R=RaycastParams.new();R.IgnoreWater=true
local t={}
for _,z in {12,35,58,75,92,105} do
 local q={}
 for x=120,258,9 do
  local h=workspace:Raycast(Vector3.new(x,290,z),Vector3.new(0,-325,0),R)
  table.insert(q,{x, h and math.round(h.Position.Y*10)/10 or -50,h and h.Instance.Name or "none"})
 end
 t[tostring(z)]=q
end
return t
