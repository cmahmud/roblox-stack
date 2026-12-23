return function(parent)
 local w=workspace
 local V,C,M,P=Vector3.new,CFrame.new,Enum.Material,Color3.fromRGB
 local far=w["CC05 Expansion"]["Land routes"]
 local blue=w["CC06 Twilight"]:FindFirstChild("seams")
 local t=w.Terrain
 local r=RaycastParams.new();r.FilterType=Enum.RaycastFilterType.Include;r.FilterDescendantsInstances={t};r.IgnoreWater=true
 local nodes={
 {part=far:FindFirstChild("Lake shore circuit 10"),x=6,z=238,width=9,length=7},
 {part=far:FindFirstChild("Lake shore circuit 9"),x=53,z=251,width=8,length=8},
 {part=far:FindFirstChild("Lake shore circuit 8"),x=123,z=241,width=8,length=7}
 }
 if blue then
  for _,p in blue:GetChildren() do
   if p:IsA("BasePart") and p.Name=="Bluecap Saddle trail" and p.Position.X>201 and p.Position.X<209 then
    table.insert(nodes,{part=p,x=205.4,z=54.3,width=5.5,length=3.7})
   end
  end
 end
 local n={}
 for i,q in ipairs(nodes) do
  if q.part then
   local rPart=RaycastParams.new();rPart.FilterType=Enum.RaycastFilterType.Include;rPart.FilterDescendantsInstances={q.part}
   local x,z=q.x,q.z
   local y=w:Raycast(V(x,48,z),V(0,-73,0),rPart)
   local low=w:Raycast(V(x,48,z),V(0,-73,0),r)
   if y and low and y.Position.Y-low.Position.Y>3.2 then
    local bottom=low.Position.Y-2.5;local top=y.Position.Y-q.part.Size.Y*.65-.64
    local depth=math.min(top-bottom,13.8);bottom=top-depth
    local h=Instance.new("Part");h.Name="Weathered bank under existing trail";h.Size=V(q.width,depth,q.length)
    h.CFrame=C(x,(bottom+top)/2,z)*CFrame.Angles(0,math.rad(i*12-32),0)
    h.Anchored=true;h.CanCollide=true;h.CanQuery=true;h.CanTouch=false;h.Color=P(100+i*3,87+i*2,75+i*1)
    h.Material=M.Rock;h.TopSurface=Enum.SurfaceType.Smooth;h.BottomSurface=Enum.SurfaceType.Smooth;h.Parent=parent
    table.insert(n,{x=x,z=z,rawGap=y.Position.Y-low.Position.Y})
   end
  end
 end
 return n
end
