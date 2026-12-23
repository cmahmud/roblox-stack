local t=workspace.Terrain
local rp=RaycastParams.new()
rp.FilterType=Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances={t}
local data={}
for _,z in ipairs({-278,-238,-198,-158,-122,-82,-42,-10,36,90,134,172}) do
 local r={}
 for _,x in ipairs({-182,-130,-80,-30,20,70,120,170,220,270,320,370,420}) do
  local a=workspace:Raycast(Vector3.new(x,152,z),Vector3.new(0,-177,0),rp)
  table.insert(r,a and {math.floor(a.Position.Y*10+.5)/10,a.Material.Name} or {"none"})
 end
 table.insert(data,r)
end
return {xs={-182,-130,-80,-30,20,70,120,170,220,270,320,370,420},zs={-278,-238,-198,-158,-122,-82,-42,-10,36,90,134,172},rays=data}
