return function(parent,groundAt)
 local V,C,M,P=Vector3.new,CFrame.new,Enum.Material,Color3.fromRGB
 local routes=workspace["CC06 Twilight"]["Grounded passages"]
 local t=workspace.Terrain
 local mask=RaycastParams.new()
 mask.FilterType=Enum.RaycastFilterType.Include; mask.FilterDescendantsInstances={t}
 mask.IgnoreWater=true
 local edges={}
 for _,p in routes:GetChildren() do
  if p:IsA("BasePart") and p.Name:match("^Graded woodland trail") then
   for a=-p.Size.Z/2+.36,p.Size.Z/2,2.4 do
    for _,b in {-3.6,0,3.6} do
     local top=p.CFrame:PointToWorldSpace(V(b,p.Size.Y/2,a))
     local hit=workspace:Raycast(top-V(0,1.75,0),V(0,-36,0),mask)
     if hit and top.Y-hit.Position.Y>3.6 then
      table.insert(edges,{top,hit.Position.Y})
     end
    end
   end
  end
 end
 local n=0
 for _,edge in edges do
  local top,y=edge[1],edge[2]
  local h=math.min(top.Y-y-.6,27)
  if h>2 then
   t:FillBlock(C(top.X,top.Y-1.7-h*.5,top.Z),V(5.1,h,5.1),M.Ground);n+=1
  end
 end
 return {toeVoxels=n}
end
