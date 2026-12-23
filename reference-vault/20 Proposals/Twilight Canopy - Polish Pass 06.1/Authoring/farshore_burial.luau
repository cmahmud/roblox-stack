return function(parent)
 local W,T=workspace,workspace.Terrain
 local V,C,M,P=Vector3.new,CFrame.new,Enum.Material,Color3.fromRGB
 local far=assert(W["CC05 Expansion"].farshore)
 local region=Region3.new(V(52,4,244),V(130,48,284)):ExpandToGrid(4)
 local a,o=T:ReadVoxels(region,4)
 local set=0
 for i=1,#a do
  for k=1,#a[i][1] do
   local x,z=52+4*i-2,244+4*k-2
   local d1=math.max(math.abs(x-72)/10,math.abs(z-265)/7.7)
   local d2=math.max(math.abs(x-105)/10,math.abs(z-266)/7.7)
   local d=math.min(d1,d2)
   if d<2.10 then
    local yOld=4
    for j=#a[i],1,-1 do
     if o[i][j][k]>.05 and a[i][j][k]~=M.Water and a[i][j][k]~=M.Air then yOld=4+(j-1)*4+o[i][j][k]*4;break end
    end
    local target=d1<d2 and 13.95 or 14.85
    local edge=math.clamp((d-.98)/1.08,0,1)
    edge=edge*edge*(3-2*edge)
    local y=target+(yOld-target)*edge
    for j=1,#a[i] do
     local b=4+(j-1)*4
     local f=math.clamp((y-b)/4,0,1)
     if f<o[i][j][k] and a[i][j][k]~=M.Water then
      o[i][j][k]=f;if f==0 then a[i][j][k]=M.Air else a[i][j][k]=M.Grass end
      set+=1
     end
    end
   end
  end
 end
 T:WriteVoxels(region,4,a,o)
 local R=RaycastParams.new();R.FilterType=Enum.RaycastFilterType.Include;R.FilterDescendantsInstances={T};R.IgnoreWater=true
 local stem
 for _,p in far:GetChildren() do
  if p:IsA("BasePart") and p.Name=="Giant cream mushroom stalk" and math.abs(p.Position.X-123)<.15 and math.abs(p.Position.Z-244)<.15 then stem=p;break end
 end
 local shifted=0
 if stem then
  local h=W:Raycast(V(123,34,244),V(0,-64,0),R)
  if h then
   local from=stem.Position.Y-(math.abs(stem.CFrame.RightVector.Y)*stem.Size.X+math.abs(stem.CFrame.UpVector.Y)*stem.Size.Y+math.abs(stem.CFrame.LookVector.Y)*stem.Size.Z)*.5
   local delta=h.Position.Y-from-.16
   if math.abs(delta)>.35 and math.abs(delta)<15 then
    for _,q in far:GetChildren() do
     local xz=q:IsA("BasePart") and (Vector2.new(q.Position.X,q.Position.Z)-Vector2.new(123,244)).Magnitude or math.huge
     if xz<4.1 and (q.Name=="Giant cream mushroom stalk" or q.Name=="Spotted mushroom cap" or q.Name=="Cream scale on cap") then q.Position+=V(0,delta,0);shifted+=1 end
    end
   end
  end
 end
 return {voxels=set,mushroomPartsReseated=shifted}
end
