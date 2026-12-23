-- Build 02 visual horizon. Fill only empty voxels outside the verified navigable center.
local t=workspace.Terrain
local c=Region3.new(Vector3.new(88,-12,-32),Vector3.new(92,4,-28))
local m,o=t:ReadVoxels(c,4)
assert(m[1][3][1]==Enum.Material.Water and o[1][3][1]>=.5)
local count=0
for _,r in ipairs({{-800,-192,-720,640},{324,784,-720,640},{-192,324,-720,-240},{-192,324,164,640}}) do
 local rgn=Region3.new(Vector3.new(r[1],-12,r[3]),Vector3.new(r[2],4,r[4]))
 local a,b=t:ReadVoxels(rgn,4)
 for i,ys in ipairs(a) do
  for k in ipairs(ys[1]) do
   local air=true
   for j,line in ipairs(ys) do if line[k]~=Enum.Material.Air and b[i][j][k]>.001 then air=false;break end end
   if air then
    for j=1,#ys do a[i][j][k]=m[1][j][1];b[i][j][k]=o[1][j][1] end
    count+=1
   end
  end
 end
 t:WriteVoxels(rgn,4,a,b)
end
workspace:SetAttribute("CCWorld02HorizonColumns",count)
return {expandedOceanColumns=count,nonwaterUntouched=true}
