-- Narrow Rillgate seam, max 20 columns. Native terrain only; keep water.
local T,M,V=workspace.Terrain,Enum.Material,Vector3.new
assert(game.PlaceId==0 and game.GameId==0 and workspace:GetAttribute('CCWorldHighwild')==9 and not game:GetService('RunService'):IsRunning())
local reg=Region3.new(V(-36,64,-516),V(-20,208,-484))
local ch=T:ReadVoxelChannels(reg,4,{"SolidMaterial","SolidOccupancy","LiquidOccupancy"})
local count=0
for i=1,4 do for k=1,8 do
 local x,z=-38+4*i,-518+4*k
 local center=-26-math.max(0,z+509)*6/22
 if math.abs(center-x)<5 then
  local h=104+math.max(0,z+509)*2/22
  local y=h
  for j=36,1,-1 do
   if ch.SolidOccupancy[i][j][k]>.01 then y=64+(j-1+ch.SolidOccupancy[i][j][k])*4;break end
  end
  if math.abs(y-h)>.2 then
   for j=1,36 do
    local b=64+4*j-4
    assert(ch.LiquidOccupancy[i][j][k]==0,"Unexpected wet bank")
    local f=math.clamp((h-b)/4,0,1)
    ch.SolidOccupancy[i][j][k]=f
    ch.SolidMaterial[i][j][k]=if f==0 then M.Air elseif h-b<6 then M.Ground else M.Rock
   end
   count+=1
  end
 end
end end
T:WriteVoxelChannels(reg,4,{SolidMaterial=ch.SolidMaterial,SolidOccupancy=ch.SolidOccupancy,LiquidOccupancy=ch.LiquidOccupancy})
return {seamed=count}
