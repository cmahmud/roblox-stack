local T=workspace.Terrain
local v,m=Vector3.new,Enum.Material
local g=Region3.new(v(48,20,-260),v(156,68,-220)):ExpandToGrid(4)
local a,o=T:ReadVoxels(g,4)
local ct=0
for i=1,#a do for k=1,#a[i][1] do
 local summit
 for j=#a[i],1,-1 do if o[i][j][k]>.2 and a[i][j][k]~=m.Air then summit=j;break end end
 if summit and summit>=7 then
  for j=1,math.min(summit-2,4) do if o[i][j][k]<.78 then a[i][j][k]=m.Rock;o[i][j][k]=.97;ct+=1 end end
 end
end end
T:WriteVoxels(g,4,a,o)
return {groundedLidVoxels=ct}
