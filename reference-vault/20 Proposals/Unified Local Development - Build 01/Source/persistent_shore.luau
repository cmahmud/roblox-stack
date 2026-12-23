-- Durable, locally authored interpretation of the otherwise session-only environment geometry.
assert(not root:FindFirstChild("10 | Durable world artwork"))
local V,C,A,H=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromHex
local m=Instance.new("Model");m.Name="10 | Durable world artwork";m.Parent=root
local function model(name)
 local f=Instance.new("Model");f.Name=name;f.Parent=m
 return f
end
local stone,wood,smooth,metal=Enum.Material.Concrete,Enum.Material.Wood,Enum.Material.SmoothPlastic,Enum.Material.Metal
local function p(g,n,s,at,col,mat,kind,shape)
 local o=Instance.new(kind or "Part");o.Name=n;o.Size=s;o.CFrame=at;o.Color=H(col);o.Material=mat or smooth
 o.Anchored=true;o.CanCollide=false;o.CanTouch=false;o.CanQuery=false
 if o:IsA("Part") then
  o.TopSurface=Enum.SurfaceType.Smooth;o.BottomSurface=Enum.SurfaceType.Smooth
  if shape then o.Shape=shape end
 end
 o.Parent=g;return o
end
local function disk(g,n,x,y,z,diam,h,col,mat)
 return p(g,n,V(h,diam,diam),C(x,y,z)*A(0,0,math.pi/2),col,mat,"Part",Enum.PartType.Cylinder)
end
local function rect(g,n,x,y,z,w,h,d,col,mat)
 return p(g,n,V(w,h,d),C(x,y,z),col,mat)
end
local faux=model("Fountain Runabout | local durable art")
local fx,fz=-9.40,-23.6
disk(faux,"Round base",fx,.935,fz,7.40,.26,"757A72",stone)
disk(faux,"Circular masonry apron",fx,1.19,fz,7.15,.40,"8A9388",stone)
disk(faux,"Water surface",fx,1.417,fz,6.91,.08,"267AA3")
for k=0,23 do
 local a=2*math.pi*k/24;local r=3.42
 local at=V(fx+r*math.cos(a),1.68,fz+r*math.sin(a))
 local tan=V(-math.sin(a),0,math.cos(a))
 p(faux,"Individual chamfer suggestion stone lip",V(.60,.27,.907),CFrame.lookAt(at,at+tan),(k%7==0 and "B5B4A1" or (k%4==0 and "A6AA9C" or "999F90")),stone)
end
for k=0,7 do
 local a=2*math.pi*k/8;local r=3.92
 p(faux,"Approach inset flagstone",V(.44,.10,.73),C(fx+math.cos(a)*r,.845,fz+math.sin(a)*r)*A(0,-a,0),"97988C",stone)
end
local skiff=C(fx+1.07,1.57,fz-1.1)*A(0,math.rad(-29),0)
p(faux,"Punt white bottom",V(.95,.14,1.54),skiff*C(0,.11,0),"E3E0C8")
p(faux,"Punt bow taper",V(.93,.31,.59),skiff*C(0,.12,-.98)*A(0,math.pi,0),"E3E0C8",smooth,"WedgePart")
for _,x in ipairs({-.48,.48}) do
 p(faux,"Punt sheer",V(.135,.31,1.61),skiff*C(x,.23,0)*A(0,0,-x*.19),"ECE4CC")
end
p(faux,"Punt transom",V(.95,.30,.12),skiff*C(0,.216,.80),"EEE9DA")
for _,z in ipairs({-.30,.34}) do p(faux,"Punt wooden thwart",V(.93,.08,.21),skiff*C(0,.31,z),"AD8052",wood) end
local cliffs=model("Distant grass shelves | locally saved scenery")
local function ledge(x,z,w,d,y,a,rock,turf)
 local cf=C(x,y,z)*A(0,a,0)
 p(cliffs,"Lower natural rock buttress",V(w,y*.96,d),cf*C(0,-y*.84,1),rock,stone)
 p(cliffs,"Raked seaward face",V(w,y*.71,d*.58),cf*C(0,-y*.47,d*.31)*A(0,math.pi,0),rock,stone,"WedgePart")
 p(cliffs,"Cut stone shelf",V(w*.91,.54,d*.80),cf*C(0,-.26,-.48),rock,stone)
 p(cliffs,"Thick green terrace cap",V(w*.91,.80,d*.78),cf*C(0,.08,-.42),turf,Enum.Material.Grass)
 for _,sgn in ipairs({-1,1}) do
  p(cliffs,"Broken gray face",V(w*.29,y*.45,d*.36),cf*C(w*.41*sgn,-y*.62,d*.35)*A(0,.42*sgn,0),rock,stone,"CornerWedgePart")
 end
 return cf
end
local turf={"567841","52723F","587A47","47663A"}
local rock={"646B66","747B71","636D69","73786C"}
for i=0,10 do
 local x=-105+i*11.35;local z=-112+math.sin(i*1.2)*5.8
 ledge(x,z,14.9,16.8,4.5+2.6*math.abs(math.sin(.54*i)),math.sin(i*1.3)*.31,rock[i%4+1],turf[i%4+1])
end
for i=0,8 do
 local x=-101+i*12.3;local z=-134+math.sin(i*.70)*4
 local y=9.1+4.8*math.abs(math.sin(i*.74+.31))
 ledge(x,z,18.2,19.9,y,math.sin(i*.9)*.28,rock[(i+1)%4+1],turf[(i+2)%4+1])
 if i%3~=1 then
  for j=-1,0 do
   local xx,zz=x+j*3.65+.28,z+(j+1)*2.5
   local height=3.05+(i%3)*.33
   rect(cliffs,"Tree trunk anchored to turf",xx,y+.47+height*.43,zz,.62,height,.68,"5A4934",wood)
   p(cliffs,"Tree clustered crown",V(3.72,3.35,3.62),C(xx,y+.45+height,zz),"3D6B41",nil,"Part",Enum.PartType.Ball)
   p(cliffs,"Tree crown offset",V(2.81,2.69,2.75),C(xx+.55,y+height+1.45,zz-.11),"487447",nil,"Part",Enum.PartType.Ball)
  end
 end
end
local rocks=model("Beacon footing and mooring | locally saved")
for k=0,8 do
 local a=k*2*math.pi/9;local r=8.3+math.sin(k)*.65
 local xx,zz=-47+r*math.cos(a),-46+r*math.sin(a)
 p(rocks,"Beacon tidal slate",V(4.8+(k%3),1.65,3.55),C(xx,-.26,zz)*A(0,-a+.2,(k%3-1)*.13),rock[k%4+1],stone,"WedgePart")
end
for i=0,6 do
 local a=i*math.pi/7
 p(rocks,"Mooring line laid on berth",V(.165,.115,.28),C(-20.02+.36*math.cos(a),.88,12.85+.46*math.sin(a))*A(0,-a+.6,0),"B19265",wood)
end
-- Dropping only unusable session placeholders on this branch; the original source remains in the craft archive.
local removed=0
for _,f in ipairs(root:GetChildren()) do
 if f.Name:find("^Craft mesh") then
  for _,a in ipairs(f:GetChildren()) do
   if a:IsA("MeshPart") and a.MeshContent.SourceType==Enum.ContentSourceType.None then a:Destroy();removed+=1 end
  end
 end
end
local oldFoliage=root:FindFirstChild("Contour planting | original shoreline")
if oldFoliage then oldFoliage:Destroy() end
root:SetAttribute("UnifiedDurableWorldV1",true)
return {nativeArt=#m:GetDescendants(),missingPreviewMeshesRemoved=removed}
