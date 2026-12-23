-- Build 06.1: settle only the two dry one-cell cuts. Editor use, no runtime code.
return function(parent)
 local W,T,V,M=workspace,workspace.Terrain,Vector3.new,Enum.Material
 assert(not game:GetService("RunService"):IsRunning(),"Edit only")
 local C=W:FindFirstChild("CC05 Expansion")
 local H=C and C:FindFirstChild("Stratified foothills")
 local cap=H and H:FindFirstChild("Hamlet loft terrace emerald top")
 assert(cap and cap:IsA("BasePart") and (cap.Position-V(-163,50.7,-10)).Magnitude<.2 and math.abs(cap.Size.X-26)<.1,"Unexpected terrace")
 local rp=RaycastParams.new()
 rp.FilterType=Enum.RaycastFilterType.Include;rp.FilterDescendantsInstances={T};rp.IgnoreWater=false
 local function yRay(x,z)
  local h=W:Raycast(V(x,150,z),V(0,-186,0),rp)
  if h and h.Material~=M.Water then return math.round(100*h.Position.Y)/100 end
 end
 local reports={}
 local function fill(label,x,z0,z1,low,high,limit,goal)
  local region=Region3.new(V(x-2,low,z0-2),V(x+2,high,z1+2))
  local mat,occ=T:ReadVoxels(region,4)
  local rows={}
  local stats={name=label,columns=0,raisedVoxels=0}
  reports[#reports+1]=stats
  local nY=#mat[1]
  for k=1,#mat[1][1] do
   local z=z0+4*(k-1)
   local prior=low
   for j=1,nY do
    if mat[1][j][k]==M.Water then stats.reason="water";return end
    if mat[1][j][k]~=M.Air and occ[1][j][k]>.001 then prior=low+4*(j-1)+4*occ[1][j][k] end
   end
   -- Never bridge unmeasured ground, undercuts, or open air.
   if prior<=low or prior>limit or occ[1][1][k]<.98 then stats.reason="outside expected dry profile";return end
   rows[k]={z=z,raw=prior}
  end
  local probeZ=(label=="hamlet") and 18 or 310
  local r=yRay(x,probeZ)
  local side=yRay(x-4,probeZ)
  local other=(label=="hamlet") and 51 or yRay(x+4,probeZ)
  stats.before=r;stats.side=side;stats.opposite=other
  if not (r and side and other and r+2<math.min(side,other)) then stats.reason="no distinct depression in ray";return end
  for k,row in ipairs(rows) do
   local target=goal(row.z)
   if target>row.raw+.04 then
    for j=1,nY do
     local base=low+4*(j-1)
     local f=math.clamp((target-base)/4,0,1)
     if f>occ[1][j][k]+.001 then
      occ[1][j][k]=f
      mat[1][j][k]=(target-base<=5 and (label=="hamlet" and M.Slate or M.Grass)) or M.Rock
      stats.raisedVoxels+=1
     end
    end
    stats.columns+=1
   end
  end
  if stats.columns==0 then stats.reason="already filled";return end
  T:WriteVoxels(region,4,mat,occ)
  local _,verify=T:ReadVoxels(region,4)
  local bad=0
  for k,row in ipairs(rows) do
   for j=1,nY do
    if math.abs(verify[1][j][k]-occ[1][j][k])>.012 then bad+=1 end
   end
  end
  stats.readbackErrors=bad;stats.after=yRay(x,probeZ)
 end
 -- Both are outside the cavern, dock and routes. No changes to the terrace or loft colliders.
 fill("hamlet",-178,-54,42,-12,56,32,function(z)
  return 46.7-math.max(0,z-34)*.75-math.max(0,-46-z)*.32
 end)
 fill("eastLodge",222,302,318,-8,28,14,function(z)
  return 13.45+.06*(z-310)
 end)
 return reports
end
