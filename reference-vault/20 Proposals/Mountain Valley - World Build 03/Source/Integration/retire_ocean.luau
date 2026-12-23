-- Only legacy water outside the surveyed native valley. Connectivity inside
-- x=-308..476,z=-340..300 and all other materials are unchanged.
local W=workspace
assert(W:GetAttribute("CCWorldBuild")==3 and game.PlaceId==0 and not game:GetService("RunService"):IsRunning())
assert(W:GetAttribute("CC03ValleyField")=="Coldwater 03.1" and not W:GetAttribute("CC03OldOceanRetired"))
local t=W.Terrain
local count=0
for _,r in ipairs({{-800,-308,-720,640},{476,784,-720,640},{-308,476,-720,-340},{-308,476,300,640}}) do
 local region=Region3.new(Vector3.new(r[1],-12,r[3]),Vector3.new(r[2],4,r[4]))
 local m,o=t:ReadVoxels(region,4)
 for i,ys in ipairs(m) do
  for j,xs in ipairs(ys) do
   for k,w in ipairs(xs) do
    if w==Enum.Material.Water and o[i][j][k]>.0001 then xs[k]=Enum.Material.Air;o[i][j][k]=0;count+=1 end
   end
  end
 end
 t:WriteVoxels(region,4,m,o)
end
assert(count>10000)
W:SetAttribute("CC03OldOceanRetired",count)
return {retiredOutsideBasin=count,valleyWaterUntouched=true}
