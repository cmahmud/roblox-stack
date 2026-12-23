return function(parent)
 local V,C,P,M=Vector3.new,CFrame.new,Color3.fromRGB,Enum.Material
 local T=workspace.Terrain
 local R=RaycastParams.new();R.FilterType=Enum.RaycastFilterType.Include;R.FilterDescendantsInstances={T};R.IgnoreWater=true
 local function native(n,size,cf,color,material,solid,kind)
  local q=Instance.new(kind or "Part");q.Name=n;q.Size=size;q.CFrame=cf;q.Color=color;q.Material=material;q.Anchored=true;q.CanCollide=solid;q.CanQuery=solid;q.CanTouch=false;q.TopSurface=Enum.SurfaceType.Smooth;q.BottomSurface=Enum.SurfaceType.Smooth;q.Parent=parent;return q
 end
 local trail={V(122,4.58,56),V(137,5.0,57),V(150,5.23,55),V(168,4.8,52),V(176,5.7,52),V(187,7.2,52),V(198,6.2,52),V(206,5.4,55)}
 for i=2,#trail do
  local a,b=trail[i-1],trail[i]
  local cf=CFrame.lookAt((a+b)/2,b)
  native("Bluecap Saddle trail",V(6.5,1.5,(a-b).Magnitude+.5),cf*C(0,-.75,0),P(78,103,61),M.Grass,true)
  for j=1,math.ceil((a-b).Magnitude/3.2) do
   local p=a:Lerp(b,j/(math.ceil((a-b).Magnitude/3.2)+1))
   local q=native("Saddle cairn stone",V(.16,1.8,2.1),C(p+V(0,.095,0))*CFrame.Angles(0,0,math.pi/2),P(182,128,87),M.Cobblestone,false)
   q.Shape=Enum.PartType.Cylinder
   local hit=workspace:Raycast(p-V(0,1.65,0),V(0,-31,0),R)
   if hit and p.Y-hit.Position.Y>2.5 then
    local h=p.Y-hit.Position.Y+.8;native("Raised soil bank",V(6.23,h,4),C(p.X,p.Y-h*.5-.3,p.Z),P(104,89,72),M.Ground,true)
   end
  end
 end
 for _,o in {{-155,-118,14,18},{-175,-104,12,24},{-196,-103,16,20},{-139,-217,12,17}} do
  local x,z,w,d=table.unpack(o)
  local h=workspace:Raycast(V(x,314,z),V(0,-342,0),R)
  local low=workspace:Raycast(V(x+4,314,z+7),V(0,-342,0),R)
  if h and low then
   local t=h.Position.Y+16;local f=math.min(h.Position.Y,low.Position.Y)-14
   native("Deep rock shoulder",V(w,t-f,d),C(x,(t+f)/2,z)*CFrame.Angles(0,-.18,0),P(113,94,96),M.Slate,true)
  end
 end
 local geo=workspace["CC06 Twilight"]
 local actors={geo:FindFirstChild("caverns"),geo:FindFirstChild("canopy")}
 return {path=trail,rocks=4}
end
