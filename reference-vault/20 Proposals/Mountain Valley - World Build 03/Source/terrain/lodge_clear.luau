assert(game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning(),"Requires a stopped local development place")
local W=workspace
assert(W:GetAttribute("CCWorldBuild")==3,"Requires CCWorldBuild 3 branch")
assert(W:FindFirstChild("CCWorld02Signal") and W:FindFirstChild("CCWorld02Heritage") and W:FindFirstChild("CCWorld02Parasol"),"Requires existing settlement layers")
local T=W.Terrain
local V=Vector3.new
local M=Enum.Material
assert(W:GetAttribute("CC03PierUndercut") and not W:GetAttribute("CC03LodgeUndercut"),"Requires clear deck seats, lodge reset not already applied")
-- Measured offset +2.0 on flat terrain. Match the village's 177:212 slope;
-- the visible grass sits one stud below paving and meets structural footings.
local r=Region3.new(V(176,-4,28),V(280,60,108))
local a,b=T:ReadVoxels(r,4)
local n=0
for i,row in ipairs(a) do
 for k in ipairs(row[1]) do
  local x,z=176+i*4-2,28+k*4-2
  local h=math.clamp(1.8+(x-177)*.18,1.8,7.95)-2.06
  local d=math.max(0,x-274,z-103,31-z)
  h+=.22*d*d
  local skin=(math.sin(.111*x+.08*z)+math.sin(.046*x-.061*z)>.92) and M.LeafyGrass or M.Grass
  if row[1][k]~=M.Water then
   for j,line in ipairs(row) do
    local y0=-4+(j-1)*4
    local cap=math.clamp((h-y0)*.25,0,1)
    if line[k]~=M.Air and line[k]~=M.Water then
     if cap<b[i][j][k] then
      n+=1
      b[i][j][k]=cap
      if cap<=.001 then line[k]=M.Air end
     end
     if cap>0 and h-y0<5.5 then line[k]=skin end
    end
   end
  end
 end
end
T:WriteVoxels(r,4,a,b)
W:SetAttribute("CC03LodgeUndercut","1.8 to 7.95 minus 2.06-stud sample origin")
return {lowered=n}

