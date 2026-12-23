-- World Build 06 / native blocky terrain, rocky faces and grounded connections.
local W,T=workspace,workspace.Terrain
local V,C,P,M=Vector3.new,CFrame.new,Color3.fromRGB,Enum.Material
local new=W:FindFirstChild("CC06 Twilight") or Instance.new("Folder",W)
new.Name="CC06 Twilight"
local R={
 {V(127,17,250),V(139,18.4,261),V(127,20.5,275),V(136,22.4,291),V(150,24.6,307)},
 {V(64,15.75,252.4),V(48,15.1,274),V(23,15,283),V(-8,15,289),V(-26,15,304),V(-54,15,324.8)},
 {V(-59,3.4,146),V(-83,6.3,160),V(-102,9,177),V(-122,11.6,202),V(-155,15.3,239),V(-165,16,267),V(-160,16,301),V(-133,17.3,337),V(-111,17,364),V(-82,15,397),V(-53,15,411),V(-15,15,424),V(33,17.6,433),V(82,21.4,413),V(113,24.6,392),V(157,24.6,389)},
 {V(-8,15,289),V(22,15.2,302),V(57,16.4,304),V(91,18.25,283),V(127,20.5,275)}
}
local function dist(x,z,a,b)
 local u,v=b.X-a.X,b.Z-a.Z
 local f=math.clamp(((x-a.X)*u+(z-a.Z)*v)/(u*u+v*v),0,1)
 return (x-a.X-u*f)^2+(z-a.Z-v*f)^2,a.Y+(b.Y-a.Y)*f
end
local function grade(x,z)
 local m,h=math.huge,nil
 for _,r in R do for i=2,#r do
  local d,y=dist(x,z,r[i-1],r[i]);if d<m then m,h=d,y end
 end end
 return math.sqrt(m),h
end
-- Ordered, asymmetric shoulder spines. Flat stepped bands give the far
-- silhouette early Roblox proportions; lower faces retain broken rock.
local spines={
 {-265,-184,310,190,136,.17},{-122,-283,198,184,113,-.18},{27,-300,237,163,118,.1},{158,-275,280,170,147,.15},
 {294,-226,277,179,131,-.17},{376,-96,260,133,148,.14},{343,56,190,125,137,-.17},{327,203,227,124,148,.14},
 {345,372,236,153,170,.26},{232,452,166,167,99,.17},{112,478,205,160,101,.20},{-11,491,156,169,104,-.21},
 {-180,435,228,150,145,.18},{-313,394,251,151,141,.1},{-325,253,250,138,170,-.19},{-339,129,256,143,117,.10},
 {-350,19,226,144,118,-.12},{-349,-73,200,126,117,.25},{-408,-287,260,130,120,.34},{430,257,184,112,144,.22}
}
local function ellipse(x,z,a,b,c,d)
 return math.sqrt(((x-a)/c)^2+((z-b)/d)^2)
end
local function terrain(x,z)
 local n=math.noise(x/48+28,z/57+44);local sw=math.noise(x/91-33,z/66+32)
 local q=4+6*n+4*sw
 local shell=0
 for _,p in spines do
  local u=x-p[1]+16*n
  local v=z-p[2]+10*sw
  local d=math.max(math.abs(u+p[6]*v)/p[4],math.abs(v-p[6]*u)/p[5],(math.abs(u)/p[4]+math.abs(v)/p[5])*.62)
  if d<1 then shell=math.max(shell,p[3]*math.clamp(1-d,0,.83)^.79) end
 end
 local cut=shell/22 + .30*n
 local band=math.floor(cut)
 local layer=(band+math.clamp((cut-band-.65)*2.86,0,1))*22 + 4.8*n
 local y=q+layer
 local rim=ellipse(x,z,0,80,443,455)
 y-=math.max(0,rim-1)*115
 local low=x>=-225 and x<=220 and z>=274 and z<=430
 if low then
  local clearance=math.min(x+225,220-x,z-274,430-z)
  local floor=15+3.8*n+2*sw
  if x>=121 then floor=23.25+1.4*n end
  y=math.min(y+(math.max(0,15-y)*.99),floor+math.max(0,14-clearance)*.69)
 end
 if x>=-81 and x<=81 and z>=286 and z<=407 then y=14.25 + 0.6*n end
 if x>=118 and x<=172 and z>=248 and z<306 then y=math.min(y,16.85+(z-250)*.138) end
 if x>=120 and x<=204 and z>=301 and z<=408 then y=23.35 + .35*n end
 if x>=-170 and x<=-87 and z>=168 and z<=274 then y=11.3+4.8*(z-168)/106+3*n end
 if x>=177 and x<=274 and z>=-40 and z<=74 then y=math.min(y,6+5*n+3*sw) end
 if x>=48 and x<=155 and z>=-261 and z<=-191 then y=-23 + 1*n end
 local d,h=grade(x,z)
 if d<14 then
  y=(h-1.3)*(1-math.clamp((d-5)/10,0,.95))+y*math.clamp((d-5)/10,0,.95)
 end
 -- Existing heartland and lake is as saved, including historical footpaths.
 return y
end
local function changeCell(x,z)
 local d=grade(x,z)
 if x>=48 and x<=154 and z>=-260 and z<=-192 then return true end
 if z>=250 or (z>=157 and x>=-170 and x<=-87) then return true end
 if z< -232 or math.abs(x)>174 then return true end
 if d<13 and z>150 and math.abs(x)>52 and (x< -78 or z>=240) then return true end
 return false
end
local function voxelBlock(x0,z0)
 local y0,nx,nz,ny=-48,24,24,88
 local reg=Region3.new(V(x0,y0,z0),V(x0+nx*4,y0+ny*4,z0+nz*4))
 local ma,oc=T:ReadVoxels(reg,4)
 for i=1,nx do for k=1,nz do
  local x,z=x0+4*i-2,z0+4*k-2
  if changeCell(x,z) then
   local y=terrain(x,z)
   -- Short feather band along the inherited native terrain. Sample its
   -- current height from this slab, not by creating collider masks.
   local old=0
   for j=ny,1,-1 do if ma[i][j][k]~=M.Air and ma[i][j][k]~=M.Water and oc[i][j][k]>.05 then old=y0+(j-1)*4+oc[i][j][k]*4;break end end
   local nearCave=x>=48 and x<=154 and z>=-260 and z<=-192
   local d=grade(x,z)
   if not nearCave and d>=10 then
    local blend=math.clamp(math.max(z-250,-z-232,math.abs(x)-174)/27,0,1)
    if x>=-170 and x<=-87 and z>=168 and z<271 then blend=math.max(blend,.88) end
    if old<4 or old>110 then blend=math.max(blend,.55) end
    if z< -250 or x>193 or x< -195 or z>277 then blend=math.max(.88,blend) end
    y=old+(y-old)*blend
   end
   local grad=math.max(math.abs(y-terrain(x+6,z)),math.abs(y-terrain(x,z+6)))
   local level=math.min(y,299)
   for j=1,ny do
    local bottom=y0+(j-1)*4;local f=math.clamp((level-bottom)/4,0,1)
    local m=M.Air
    if f>0 then
     local margin=y-bottom
     if y<75 and not nearCave and grad<9 and margin<5.4 then m=M.Grass
     elseif margin<8 and grad<18 then m=(y<75 and M.Ground or M.Mud)
     else m=(math.noise(x/26,bottom/46,z/31)>.23 and M.Slate or M.Rock) end
    end
    if nearCave and z < -219 and old>=48 and bottom>=32 then
     local cap=math.min(terrain(x,z+64)+math.max(old*.56,34),old)
     if cap<38 then cap=math.min(old,58) end
     if bottom<cap then m=M.Rock;f=math.min((cap-bottom)/4,1) end
    end
    ma[i][j][k]=m;oc[i][j][k]=f
   end
  end
 end end
 T:WriteVoxels(reg,4,ma,oc)
end
if AUTHOR_MODE=="voxels" then
 assert(AUTHOR_X%96==0 and AUTHOR_X>=-480 and AUTHOR_X<=384)
 for z=-384,576,96 do voxelBlock(AUTHOR_X,z) end
end
local function part(parent,n,size,cf,c,m,solid)
 local p=Instance.new("Part");p.Name=n;p.Anchored=true;p.Size=size;p.CFrame=cf;p.Color=c;p.Material=m
 p.CanCollide=solid;p.CanTouch=false;p.CanQuery=solid;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent;return p
end
local function groundAt(x,z)
 local d=grade(x,z);if d<7.4 then return nil end
 local params=RaycastParams.new();params.IgnoreWater=false
 local h=W:Raycast(V(x,305,z),V(0,-350,0),params)
 if not h or h.Material==M.Water or h.Position.Y<0 or h.Position.Y>36 then return nil end
 return h.Position.Y
end
if AUTHOR_MODE=="init" then
 local old=new:FindFirstChild("Grounded passages"); if old then old:Destroy() end
 local g=Instance.new("Folder",new);g.Name="Grounded passages"
 local rng=Random.new(680750021)
 for k,route in R do
  for j=2,#route do
   local a,b=route[j-1],route[j]
   local cf=CFrame.lookAt((a+b)/2,b)
   part(g,"Graded woodland trail "..k,V(9.4,2.1,(a-b).Magnitude+.7),cf*C(0,-1.07,0),P(76,105,62),M.Grass,true)
   local slots=math.ceil((a-b).Magnitude/4.8)
   for i=1,slots do
    local at=a:Lerp(b,i/(slots+1))
    local s=rng:NextNumber(1.35,2.7)
    local p=part(g,"Ochre trail stone",V(.14,s,s*.93),C(at+V(rng:NextNumber(-.75,.75),.067,rng:NextNumber(-.4,.4)))*CFrame.Angles(0,0,math.pi/2),P(170+rng:NextInteger(0,42),124+rng:NextInteger(0,31),88),M.Cobblestone,false)
    p.Shape=Enum.PartType.Cylinder
   end
  end
 end
 part(g,"Old Lakeglass sill to cavern",V(7.0,1.65,10.1),C(49.6,1.173,-205.5),P(124,108,102),M.Cobblestone,true)
 local src=game:GetService("StarterPlayer").StarterPlayerScripts
 for _,p in src:GetChildren() do
  if p:IsA("LocalScript") and p.Name=="CCWorld04Mill" then p.Source=p.Source:gsub("~= 5","~= 6",1) end
 end
 -- Siltstone talus and settled grassy benches meet the trail flanks.
 for k=1,33 do
  local z=rng:NextNumber(265,465);local x=rng:NextNumber(-221,219);local d=grade(x,z)
  if d>11 and not (x>=-88 and x<=91 and z>=284 and z<=423) and not (x>=113 and x<=216 and z>=300 and z<=410) then
   local mat=groundAt(x,z)
   if mat then
    local sh=rng:NextNumber(2.3,8.9);local sl=rng:NextNumber(1.8,4.8)
    part(g,"Rock ledge toe",V(sh,sl,sh*.7),C(x,mat+(sl*.21),z)*CFrame.Angles(.14,rng:NextNumber(-3,3),.13),P(112,91,88),M.Rock,true)
   end
  end
 end
 T:SetMaterialColor(M.Rock,P(117,93,91));T:SetMaterialColor(M.Grass,P(53,90,62))
 T:SetMaterialColor(M.Mud,P(127,100,83));T:SetMaterialColor(M.Slate,P(99,93,113));T:SetMaterialColor(M.Ground,P(125,92,67))
 T.WaterColor=P(45,105,116);T.WaterTransparency=.24;T.WaterReflectance=.37
 local L=game:GetService("Lighting")
 L.ClockTime=17.82;L.GeographicLatitude=32;L.Brightness=2.12;L.ExposureCompensation=.17
 L.Ambient=P(112,92,122);L.OutdoorAmbient=P(136,121,150);L.GlobalShadows=true
 L.EnvironmentDiffuseScale=.25;L.EnvironmentSpecularScale=.25
 local atmosphere=L:FindFirstChildOfClass("Atmosphere")
 if atmosphere then atmosphere.Color=P(220,192,219);atmosphere.Decay=P(111,100,129);atmosphere.Density=.23;atmosphere.Offset=.08;atmosphere.Haze=1.03;atmosphere.Glare=.02 end
end

