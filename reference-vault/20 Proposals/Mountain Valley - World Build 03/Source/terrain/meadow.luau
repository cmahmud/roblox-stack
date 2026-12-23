assert(game.PlaceId==0 and game.GameId==0 and not game:GetService("RunService"):IsRunning(),"Requires a stopped local development place")
local W=workspace
assert(W:GetAttribute("CCWorldBuild")==3,"Requires CCWorldBuild 3 branch")
assert(W:FindFirstChild("CCWorld02Signal") and W:FindFirstChild("CCWorld02Heritage") and W:FindFirstChild("CCWorld02Parasol"),"Requires existing settlement layers")
local T=W.Terrain
local V=Vector3.new
local M=Enum.Material
assert(W:GetAttribute("CC03LodgeUndercut") and W:FindFirstChild("CCWorld03Treeline") and not W:GetAttribute("CC03MeadowColors"),"Requires completed valley")
-- Palette and skin only. Alter neither the occupancy nor a single lake voxel.
-- Grass caps follow the actual grade; thicker sod on the steep side makes the
-- ledges legible even at the renderer's distant terrain LOD.
local grass,face,changed,untouched=0,0,0,0
local function paint(x0,z0)
 local r=Region3.new(V(x0-4,-4,z0-4),V(x0+116,76,z0+132))
 local m,o=T:ReadVoxels(r,4)
 local sm={}
 for i,row in ipairs(m) do
  local H={}
  for k in ipairs(row[1]) do
   local h=-8
   for j=#row,1,-1 do
    local n=row[j][k]
    if n==M.Water then h=-1;break end
    if n~=M.Air and o[i][j][k]>.0001 then
     h=(j-1)*4-4+4*o[i][j][k]+2
     break
    end
   end
   H[k]=h
  end
  sm[i]=H
 end
 for i=2,#m-1 do
  local row=m[i]
  local x=x0+(i-2)*4+2
  for k=2,#row[1]-1 do
   local z=z0+(k-2)*4+2
   local h=sm[i][k]
   local plaza=x>=174 and x<=278 and z>=29 and z<=104
   if h>=1.1 and h<65 and not plaza and z<235 and z>-286 and x>-250 and x<394 then
    local gx=sm[i+1][k]-sm[i-1][k]
    local gz=sm[i][k+1]-sm[i][k-1]
    local grade=math.sqrt(gx*gx+gz*gz)/8
    local w=math.sin(.038*x+.068*z)+.57*math.cos(.068*x-.034*z)
    local band=math.sin(.022*x+.041*z)+.4*math.sin(.13*x-.05*z)
    local capLimit=h<38 and 1.56 or 1.12
    local topped=grade<capLimit+.25*band and h<59+4*w
    local crown=w>.16 and M.Grass or M.LeafyGrass
    local sod=6+1.1*math.cos(.15*x+.07*z)
    if topped then grass+=1 else face+=1 end
    for j=#row,1,-1 do
     local material=row[j][k]
     local depthBelow=h-2-(-4+(j-1)*4)
     if depthBelow>11 then break end
     if material~=M.Air and material~=M.Water and material~=M.Snow then
      local new
      if topped and depthBelow<=sod then
       new=crown
      elseif h>14 and h<44 and material==M.Limestone and w<-.07 then
       new=M.Sandstone
      end
      if new and new~=material then row[j][k]=new;changed+=1 else untouched+=1 end
     end
    end
   end
  end
 end
 T:WriteVoxels(r,4,m,o)
end
for x0=-308,364,112 do
 for z0=-340,172,128 do paint(x0,z0) end
end
T:SetMaterialColor(M.Grass,Color3.fromHex("589746"))
T:SetMaterialColor(M.LeafyGrass,Color3.fromHex("4A8549"))
T:SetMaterialColor(M.Limestone,Color3.fromHex("785956"))
T:SetMaterialColor(M.Sandstone,Color3.fromHex("99645D"))
W:SetAttribute("CC03MeadowColors","Turf and exposed stone")
return {changedMaterials=changed,retainedMaterials=untouched,greenCapColumns=grass,stoneColumns=face}

