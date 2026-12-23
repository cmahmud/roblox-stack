assert(game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning(),"Requires a stopped local development place")
local W=workspace
assert(W:GetAttribute("CCWorldBuild")==3,"Requires CCWorldBuild 3 branch")
assert(W:FindFirstChild("CCWorld02Signal") and W:FindFirstChild("CCWorld02Heritage") and W:FindFirstChild("CCWorld02Parasol"),"Requires existing settlement layers")
local T=W.Terrain
local V=Vector3.new
local M=Enum.Material
assert(W:GetAttribute("CC03PierUndercut") and not W:GetAttribute("CC03TarnMeadow"),"Expect cleared Build03 valley")
local group=assert(W:FindFirstChild("CCWorld03Treeline"),"Complete first forest pass first")
-- A small non-playable spur on the far shore splits the heavy horizontal rim.
-- No changes in the shipping lane, near old masonry, or at the cabin terraces.
local r=Region3.new(V(8,-12,-224),V(140,32,-164))
local a,b=T:ReadVoxels(r,4)
local strokes,meadow=0,0
local function shoulder(x,z,u,v,rx,rz,y)
 local d=math.sqrt(((x-u)/rx)^2+((z-v)/rz)^2)
 local lip=math.clamp((d-.41)/.69,0,1)
 return y-.95*d-(y+8)*lip^2*(3-2*lip)
end
for i,row in ipairs(a) do
 for k in ipairs(row[1]) do
  local x,z=8+i*4-2,-224+k*4-2
  local u=x+2.3*math.sin(.23*z+.13*x)
  local v=z+1.85*math.cos(.38*x-.14*z)
  local h=math.max(shoulder(u,v,38,-207,29,23,7.4),
   shoulder(u,v,54,-191,17,18,3.6),shoulder(u,v,67,-196,10,10,1.0),
   shoulder(u,v,121,-206,17,17,7),shoulder(u,v,115,-195,14,12,4.2))
  h+=.45*math.sin(.32*u-.12*v)
  if h>-.75 then
   local top=h>1.2 and ((x+z)%24>11 and M.Grass or M.LeafyGrass) or M.Limestone
   local old=-12
   for j,line in ipairs(row) do
    if line[k]~=M.Water and line[k]~=M.Air then old=math.max(old,-12+(j-1)*4+4*b[i][j][k]) end
   end
   if old<h then
    local touched=false
    for j,line in ipairs(row) do
     local y=-12+(j-1)*4
     if h>y then
      b[i][j][k]=math.clamp((h-y)*.25,0,1)
      line[k]=(h-y<3.95 and top or M.Limestone)
      touched=true
     elseif line[k]==M.Water then
      b[i][j][k]=0;line[k]=M.Air
     end
    end
    if touched then strokes+=1;if h>1.2 then meadow+=1 end end
   end
  end
 end
end
T:WriteVoxels(r,4,a,b)
W:SetAttribute("CC03TarnMeadow",true)
return {formed=strokes,meadow=meadow}

