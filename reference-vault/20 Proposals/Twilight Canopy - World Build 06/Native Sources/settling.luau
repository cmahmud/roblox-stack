return function(parent)
 local T=workspace.Terrain
 local v,c,p,m=Vector3.new,CFrame.new,Color3.fromRGB,Enum.Material
 local function trim(x0,x1,z0,z1,zone)
  local baseY,topY=8,44
  local region=Region3.new(v(x0,baseY,z0),v(x1,topY,z1))
  local mat,occ=T:ReadVoxels(region,4)
  local count=0
  for x=1,#mat do
   for z=1,#mat[x][1] do
    local xx,zz=x0+4*x-2,z0+4*z-2
    local ceiling=zone(xx,zz)
    if ceiling then for y=1,#mat[x] do
     local floor=baseY+4*(y-1)
     local cap=math.clamp((ceiling-floor)/4,0,1)
     if occ[x][y][z]>cap then
      occ[x][y][z]=cap;if cap<=0 then mat[x][y][z]=m.Air end;count+=1
     end
    end end
   end
  end
  T:WriteVoxels(region,4,mat,occ)
  return count
 end
 local court=trim(116,204,296,408,function(x,z)
  if x>124 and x<175 and z>305 and z<353 then return 21.9 end
  if x>157 and x<197 and z>363 and z<399 then return 21.9 end
  if x>177 and x<188 and z>317 and z<388 then return 22.2 end
  if x>165 and x<184 and z>325 and z<337 then return 22.2 end
 end)
 local roots=trim(-76,76,312,392,function(x,z)
  if ((x+48)^2+(z-344)^2)^.5<19 or ((x-48)^2+(z-368)^2)^.5<19 then return 12.7 end
 end)
 local prm=RaycastParams.new();prm.FilterType=Enum.RaycastFilterType.Include;prm.FilterDescendantsInstances={T};prm.IgnoreWater=true
 local spots={ {-6,336},{3,325},{12,337},{-12,381},{-5,391},{11,390},{16,379},{-4,368} }
 local function box(n,size,cf,co,mat)
  local q=Instance.new("Part");q.Name=n;q.Size=size;q.CFrame=cf;q.Color=co;q.Material=mat;q.Anchored=true;q.CanCollide=false;q.CanQuery=false;q.CanTouch=false;q.TopSurface=Enum.SurfaceType.Smooth;q.BottomSurface=Enum.SurfaceType.Smooth;q.Parent=parent;return q
 end
 for i,q in ipairs(spots) do
  local x,z=q[1],q[2]
  local h=workspace:Raycast(v(x,27,z),v(0,-30,0),prm)
  if h then
   local g=h.Position.Y
   for k=1,5 do
    local a=k*2.19+i*.63
    local pos=v(x+math.cos(a)*k*.76,g+.54,z+math.sin(a)*k*.76)
    local t=box("Understory frond",v(.22,1.45+k*.19,.38),c(pos)*CFrame.Angles(.64,a,.37),p(65+k*7,99+k*5,58+k*3),m.Grass)
   end
   if i%3~=0 then
    local ax=x+1.5;local az=z-.6
    local t=box("Moss shelf stem",v(.44,1.0,.44),c(ax,g+.5,az),p(174,141,105),m.SmoothPlastic);t.Shape=Enum.PartType.Cylinder;t.Size=v(t.Size.Y,t.Size.X,t.Size.Z);t.CFrame*=CFrame.Angles(0,0,math.pi/2)
    local b=box("Moss shelf cap",v(.42,1.32,1.32),c(ax,g+1.14,az)*CFrame.Angles(0,0,math.pi/2),p(188,106+5*i,72),m.SmoothPlastic);b.Shape=Enum.PartType.Cylinder
   end
  end
 end
 return {trimmedMosswell= court,trimmedTreeFloor=roots,foliage=#parent:GetChildren()}
end
