local t=workspace.Terrain
local sample=Region3.new(Vector3.new(88,-12,-32),Vector3.new(92,4,-28))
local mats,occ=t:ReadVoxels(sample,4)
local recipe={}
for j,sl in ipairs(mats[1]) do recipe[j]={m=sl[1],o=occ[1][j][1]} end
assert(recipe[3].m==Enum.Material.Water and recipe[3].o>=.5 and recipe[4].m==Enum.Material.Air,"Unexpected water baseline")
local rect=Region3.new(Vector3.new(-192,-12,-240),Vector3.new(324,4,164))
local a,b=t:ReadVoxels(rect,4)
local patches=0
for i,levels in ipairs(a) do
 for k,_ in ipairs(levels[1]) do
  local occupied=false
  for j,line in ipairs(levels) do
   if line[k]~=Enum.Material.Air and b[i][j][k]>.001 then occupied=true;break end
  end
  if not occupied then
   for j,level in ipairs(recipe) do
    a[i][j][k]=level.m;b[i][j][k]=level.o
   end
   patches+=1
  end
 end
end
assert(patches>1000,"Expected currently unfilled coastal columns")
t:WriteVoxels(rect,4,a,b)
workspace:SetAttribute("CCWorld02CoastalCoverage",patches)
return {columnsFilled=patches,waterOccupancyAtTop=recipe[3].o}
