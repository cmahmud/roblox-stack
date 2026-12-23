assert(workspace:GetAttribute("CCWorldBuild")==4 and game.PlaceId==0 and not game:GetService("RunService"):IsRunning())
assert(not workspace:FindFirstChild("CCWorld04BankPlanting"))
local W=workspace
local g=Instance.new("Model");g.Name="CCWorld04BankPlanting"
local V,C,H=Vector3.new,CFrame.new,Color3.fromHex
local function p(n,cf,size,color,mat,collide,shape)
 local a=Instance.new("Part");a.Name=n;a.CFrame=cf;a.Size=size;a.Color=H(color);a.Material=Enum.Material[mat];a.Anchored=true;a.CanCollide=collide==true;a.CanQuery=true;a.CanTouch=false;a.TopSurface=Enum.SurfaceType.Smooth;a.BottomSurface=Enum.SurfaceType.Smooth
 if shape then a.Shape=Enum.PartType[shape] end
 a.Parent=g;return a
end
local function limb(n,a,b,w,c)
 return p(n,CFrame.lookAt((a+b)*.5,b),V(w,w,(a-b).Magnitude+.03),c,"Wood",false)
end
local req=RaycastParams.new();req.FilterType=Enum.RaycastFilterType.Include;req.FilterDescendantsInstances={W.Terrain};req.IgnoreWater=true
local function y(x,z)
 local q=W:Raycast(V(x,28,z),V(0,-38,0),req)
 return q and math.max(.85,q.Position.Y) or 1
end
local set={{-28,22,"BA513E","8D443C",1.04},{-47,29,"517A46","3E6844",1.12},{-32,57,"3E7773","2B5F5D",1.04},{-17,61,"B37D39","AA5437",.93},{12.3,54,"AA5340","874144",.93},{31,55,"4D7963","3A6463",1.08},{31,-1,"B5683E","A44E36",.88},{-27,-15,"427D71","31645C",.90},{13,-25,"B7823D","A45838",.86},{43,19,"42715C","375C4F",.95}}
for i,t in ipairs(set) do
 local x,z,lit,dark,s=t[1],t[2],t[3],t[4],t[5];local ground=y(x,z);assert(ground<6,"Inner bank needs dry low terrain")
 p("Rooted timber trunk",C(x,ground+2.96*s,z)*CFrame.Angles(0,i*.53,.04),V(.68,5.98,.67)*s,"68503E","Wood",true)
 for j=0,2 do
  local a=i*.83+j*math.pi*.66
  local dx,dz=math.cos(a),math.sin(a)
  limb("Bracing tree limb",V(x,ground+3.76*s,z),V(x+1.39*dx*s,ground+6.14*s,z+1.39*dz*s),.31*s,"71503D")
  local cf=C(x+1.22*dx*s,ground+(6.2+.29*j)*s,z+1.13*dz*s)*CFrame.Angles(.03,a,.07)
  p("Low angular canopy",cf,V(4.95,1.50,3.67)*s,j%2==0 and lit or dark,"SmoothPlastic",false)
 end
end
for i,set in ipairs({{-43.5,44},{-29,49},{31,44},{-12.2,47},{14,-17},{-12.4,-23},{35,15},{-45,32}}) do
 local x,z=set[1],set[2]
 for j=0,3 do
  local a=i*.63+j*1.86
  local xx,zz=x+.44*j*math.cos(a),z+.49*j*math.sin(a);local ground=y(xx,zz);local s=.55+(i+j)%4*.106
  p("Mushroom slender stem",C(xx,ground+.26*s,zz),V(.22,.53,.20)*s,"C7AD82","SmoothPlastic",false)
  p("Chestnut and clay mushroom cap",C(xx,ground+.60*s,zz),V(.81,.40,.78)*s,i%2==0 and "AD5433" or "956843","SmoothPlastic",false,"Ball")
 end
end
g.Parent=W
return {trees=10,mushroomClusters=8,decorations=#g:GetChildren(),hiddenColliders=0}
