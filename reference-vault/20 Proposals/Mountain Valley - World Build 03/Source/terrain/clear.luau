assert(game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning(),"Requires a stopped local development place")
local W=workspace
assert(W:GetAttribute("CCWorldBuild")==3,"Requires CCWorldBuild 3 branch")
assert(W:FindFirstChild("CCWorld02Signal") and W:FindFirstChild("CCWorld02Heritage") and W:FindFirstChild("CCWorld02Parasol"),"Requires existing settlement layers")
local T=W.Terrain
local V=Vector3.new
local M=Enum.Material
assert(W:GetAttribute("CC03ValleyField")=="Coldwater 03.1","Terrain required")
assert(not W:GetAttribute("CC03PierUndercut"),"Deck clearance applied")
-- Smooth voxels rise above numerical fill at the lower lip of a fresh 4-stud
-- cell. Cap the underlying ground by surveyed deck heights, not by flood fill.
local limits={
 {-16,40,-34,35,-1.8,6},
 {37,72,-29,25,-1.8,6},
 {50,67,23,67,-1.8,6},
 {85,138,41,87,-1.8,6},
 {135,172,51,85,-1.8,5},
 {117,165,-57,-11,-1.8,6},
 {163,234,-51,-38,-1.8,6},
 {149,198,-86,-67,-1.4,5},
 {174,186,-67,-49,-1.8,4},
 {40,52,-55,-29,-1.8,5},
 {-89,-29,-96,-57,-.20,5},
 {-7,51,-96,-54,-.20,5},
 {117,166,-152,-121,1.25,5},
 {205,241,-152,-93,12.5,6},
 {154,155,-121,-78,0,6}
}
local x0,z0=-104,-164
local reg=Region3.new(V(x0,-4,z0),V(252,100,100))
local a,b=T:ReadVoxels(reg,4)
local cut,columns=0,0
local function ceiling(x,z)
 local h=160
 for _,v in ipairs(limits) do
  local d=math.max(v[1]-x,x-v[2],v[3]-z,z-v[4])-v[6]
  if d<10 then
   local cap=v[5]+math.max(0,d)^2*.50
   h=math.min(h,cap)
  end
 end
 if x>=165 and x<=205 and z>=-143 and z<=-125 then
  h=math.min(h,1.18+.28*(x-166))
 end
 if x>=208 and x<=225 and z>=-98 and z<=-48 then
  h=math.min(h,-1.38+(-z-50)*.32)
 end
 return h
end
for i,row in ipairs(a) do
 for k in ipairs(row[1]) do
  local x,z=x0+i*4-2,z0+k*4-2
  local h=ceiling(x,z)
  if h<99 and not (x>=70 and x<=116 and z>=-58 and z<=-2) then
   local touched=false
   for j,line in ipairs(row) do
    local low=-4+(j-1)*4
    if line[k]~=M.Air and line[k]~=M.Water then
     local cap=math.clamp((h-low)*.25,0,1)
     if cap<b[i][j][k] then
      if cap<=.01 then line[k]=M.Air;cap=0 end
      b[i][j][k]=cap
      touched=true;cut+=1
     end
    end
   end
   if touched then columns+=1 end
  end
 end
end
T:WriteVoxels(reg,4,a,b)
W:SetAttribute("CC03PierUndercut","Deck seats 03.2")
return {cutCells=cut,columns=columns}

